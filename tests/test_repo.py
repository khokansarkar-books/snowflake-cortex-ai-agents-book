"""Offline checks for the companion code. No Snowflake account needed.

    pip install -r labs/requirements-dev.txt
    pytest

What this proves: every listing and lab file parses, the agent and MCP
specifications are valid YAML whose tools all have resources, the lab runner
splits and marks statements as intended, and the sample data supports what the
book and the labs say about it. What it cannot prove: that Snowflake accepts and
runs each statement. See ERRATA.md, "What has been tested".
"""
from __future__ import annotations

import ast
import csv
import json
import logging
import re
import sys
from pathlib import Path

import pytest
import sqlglot
import yaml

ROOT = Path(__file__).resolve().parents[1]
LABS = ROOT / "labs"
CHAPTERS = ROOT / "chapters"
DATA = LABS / "data"
sys.path.insert(0, str(LABS))
import run_all  # noqa: E402

logging.getLogger("sqlglot").setLevel(logging.CRITICAL)

LAB_SQL = sorted(LABS.glob("ch[0-9][0-9]_*.sql"))
DUMMY = {"SMALL_MODEL": "llama3.1-8b", "MID_MODEL": "llama3.1-70b", "FRONTIER_MODEL": "claude-sonnet-4-5",
         "SMALL_MODEL_ROLE": "LLAMA3.1-8B", "DATA_DIR": "/tmp/data", "DEMO_USER": "lab_test_user",
         "COCO_DAILY_CREDITS": "5"}

# Statements that must parse as real SQL, not as an opaque command
STRICT = re.compile(r"^(SELECT|WITH|INSERT|UPDATE|MERGE|DELETE|CREATE( OR REPLACE)? TABLE)\b", re.I)
# New Snowflake syntax the parser does not know yet; checked by Snowflake only
NEW_SYNTAX = re.compile(r"^CREATE( OR REPLACE)? SEMANTIC VIEW\b|^AI_VERIFIED_QUERIES\b", re.I)


def lab_statements():
    for f in LAB_SQL:
        for st in run_all.split_statements(f.read_text(encoding="utf-8")):
            yield f, st


def chapter_files(ext: str):
    return sorted(CHAPTERS.rglob(f"*.{ext}"))


# --------------------------------------------------------------------------
# Repository layout
# --------------------------------------------------------------------------
def test_one_lab_per_chapter():
    numbers = {f.name[2:4] for f in LABS.glob("ch[0-9][0-9]_*")}
    assert numbers == {f"{n:02d}" for n in range(0, 21)}


def test_chapter_index_lists_every_listing():
    index = (CHAPTERS / "README.md").read_text(encoding="utf-8")
    files = [p for p in CHAPTERS.rglob("*") if p.is_file() and p.name != "README.md"]
    assert len(files) == 105
    for p in files:
        assert p.name in index, f"{p.name} missing from chapters/README.md"


def test_no_secrets_or_real_endpoints():
    pattern = re.compile(r"(password\s*=\s*['\"][^'\"<]|BEGIN (RSA|OPENSSH) PRIVATE KEY|"
                         r"[a-z0-9-]+\.snowflakecomputing\.com(?!</)|ghp_[A-Za-z0-9]{20})", re.I)
    for p in ROOT.rglob("*"):
        if p.is_file() and ".git" not in p.parts and p.suffix in {".sql", ".py", ".md", ".toml", ".yaml", ".json", ".csv"}:
            for hit in pattern.findall(p.read_text(encoding="utf-8", errors="ignore")):
                host = hit[0] if isinstance(hit, tuple) else hit
                assert "<account>" in host or host == "", f"{p}: {hit}"


# --------------------------------------------------------------------------
# Listings in chapters/
# --------------------------------------------------------------------------
@pytest.mark.parametrize("path", chapter_files("py"), ids=lambda p: p.name)
def test_chapter_python_parses(path):
    ast.parse(path.read_text(encoding="utf-8"))


@pytest.mark.parametrize("path", chapter_files("yaml"), ids=lambda p: p.name)
def test_chapter_yaml_parses(path):
    assert yaml.safe_load(path.read_text(encoding="utf-8")) is not None


@pytest.mark.parametrize("path", chapter_files("json"), ids=lambda p: p.name)
def test_chapter_json_parses(path):
    json.loads(path.read_text(encoding="utf-8"))


@pytest.mark.parametrize("path", chapter_files("sql"), ids=lambda p: p.name)
def test_chapter_sql_splits_and_query_statements_parse(path):
    stmts = run_all.split_statements(path.read_text(encoding="utf-8"))
    assert stmts, "no statements"
    for st in stmts:
        sql = st.sql
        if "<" in sql and ">" in sql and re.search(r"<[a-z][^>]*>", sql, re.I):
            continue  # placeholders such as <model> are for the reader to fill in
        if STRICT.match(sql):
            tree = sqlglot.parse_one(sql, read="snowflake")
            assert type(tree).__name__ != "Command", f"line {st.line} not understood"


# --------------------------------------------------------------------------
# Lab files
# --------------------------------------------------------------------------
def test_template_values_are_all_known():
    for f, st in lab_statements():
        for key in re.findall(r"\{\{([A-Za-z_]+)\}\}", st.sql):
            assert key in DUMMY, f"{f.name}:{st.line} unknown template {key}"


@pytest.mark.parametrize("path", LAB_SQL, ids=lambda p: p.name)
def test_lab_sql_parses(path):
    for st in run_all.split_statements(path.read_text(encoding="utf-8")):
        sql = run_all.fill(st.sql, DUMMY)
        if "manual" in st.markers:
            continue
        if NEW_SYNTAX.match(sql):
            continue
        tree = sqlglot.parse_one(sql, read="snowflake")  # raises on a syntax error
        if STRICT.match(sql):
            assert type(tree).__name__ != "Command", f"{path.name}:{st.line} not understood"


def test_every_check_rule_is_valid():
    for f, st in lab_statements():
        if st.check:
            run_all.check_rows(st.check, 0)  # raises ValueError on a bad rule


def test_each_lab_sets_role_and_warehouse():
    for f in LAB_SQL:
        if f.name.startswith("ch00"):
            continue
        first = [s.sql.upper() for s in run_all.split_statements(f.read_text(encoding="utf-8"))[:2]]
        assert first == ["USE ROLE AI_PLATFORM_ADMIN", "USE WAREHOUSE AI_WH"], f.name


def test_account_changes_are_admin_or_manual():
    risky = re.compile(r"^(ALTER ACCOUNT|ALTER USER|REVOKE .* FROM ROLE PUBLIC)", re.I)
    for f, st in lab_statements():
        if risky.match(st.sql):
            assert st.markers & {"admin", "manual"}, f"{f.name}:{st.line} changes the account without --admin"


def spec_blocks():
    """YAML specifications inside $$ for agents, MCP servers and experiments."""
    for f, st in lab_statements():
        m = re.match(r"CREATE OR REPLACE (AGENT|MCP SERVER|EXPERIMENT)\s+(\S+).*?\$\$(.*)\$\$", st.sql, re.S | re.I)
        if m:
            yield f.name, m.group(1).upper(), m.group(2), run_all.fill(m.group(3), DUMMY)


def test_specifications_are_valid_yaml():
    names = []
    for fname, kind, name, body in spec_blocks():
        spec = yaml.safe_load(body)
        assert isinstance(spec, dict), f"{fname} {name}"
        names.append(name)
        if kind == "AGENT":
            tools = [t["tool_spec"]["name"] for t in spec["tools"]]
            assert set(tools) == set(spec["tool_resources"]), f"{name}: every tool needs a resource"
            for t in spec["tools"]:
                assert t["tool_spec"]["description"].strip(), f"{name}: tool without a description"
        if kind == "MCP SERVER":
            for t in spec["tools"]:
                assert {"name", "type", "identifier", "description"} <= set(t)
    assert {"AI_DB.AGENTS.SALES_AGENT", "AI_DB.AGENTS.SUPPORT_AGENT", "AI_DB.AGENTS.MERIDIAN_MCP"} <= set(names)


def test_objects_used_are_created_earlier():
    """Every AI_DB/RETAIL_DB table a lab reads is created by setup or an earlier lab."""
    created: set[str] = set()
    create = re.compile(r"CREATE (?:OR REPLACE )?(?:DYNAMIC )?TABLE (?:IF NOT EXISTS )?((?:AI|RETAIL)_DB\.\w+\.\w+)", re.I)
    read = re.compile(r"(?:FROM|JOIN|INTO|UPDATE)\s+((?:AI|RETAIL)_DB\.\w+\.\w+)", re.I)
    services = re.compile(r"CORTEX SEARCH SERVICE ((?:AI)_DB\.\w+\.\w+)", re.I)
    for f, st in lab_statements():
        if st.markers & {"manual"}:
            continue
        sql = st.sql.upper()
        for name in create.findall(sql):
            created.add(name)
        for name in services.findall(sql):
            if sql.startswith("CREATE"):
                created.add(name)
        if sql.startswith(("CREATE", "INSERT", "SELECT", "WITH", "UPDATE", "MERGE")):
            for name in read.findall(sql):
                if name in {"AI_DB.EVAL.REVIEW_ISSUES_LABELLED"}:  # a dataset, not a table
                    continue
                assert name in created or sql.startswith(f"CREATE OR REPLACE TABLE {name}"), \
                    f"{f.name}:{st.line} reads {name} before it exists"


# --------------------------------------------------------------------------
# The lab runner
# --------------------------------------------------------------------------
def test_splitter_handles_quotes_dollars_and_markers():
    text = """
-- plain comment
SELECT 'a;b' AS x, "c;d" AS y;
-- @optional
-- @check rows>=1
CREATE PROCEDURE p() RETURNS STRING LANGUAGE SQL AS
$$
BEGIN
  RETURN 'x;y';
END;
$$;
SELECT 'it''s; fine', '\\n;' /* not ; here */ FROM t; -- trailing
"""
    stmts = run_all.split_statements(text)
    assert len(stmts) == 3
    assert stmts[0].sql.startswith("SELECT 'a;b'")
    assert stmts[1].markers == {"optional"} and stmts[1].check == "rows>=1"
    assert stmts[1].sql.rstrip().endswith("$$")
    assert "it''s; fine" in stmts[2].sql


def test_check_rows():
    assert run_all.check_rows("rows=3", 3)
    assert not run_all.check_rows("rows=3", 2)
    assert run_all.check_rows("rows>=1", 5)
    with pytest.raises(ValueError):
        run_all.check_rows("rows<3", 1)


def test_fill_rejects_unknown_values():
    with pytest.raises(KeyError):
        run_all.fill("SELECT '{{NOPE}}'", DUMMY)


def test_dry_run(capsys):
    args = run_all.argparse.Namespace(config="does-not-exist.toml", dry_run=True, admin=False, only=None,
                                      start=None, skip_standins=False, stop_on_error=False, show_rows=0,
                                      verbose=False)
    assert run_all.run(args) == 0
    out = capsys.readouterr().out
    assert "ch00_setup.sql" in out and "ch20_fine_tuning.sql" in out


# --------------------------------------------------------------------------
# Sample data supports what the book and labs say
# --------------------------------------------------------------------------
def rows(name):
    with open(DATA / name, encoding="utf-8") as f:
        return list(csv.DictReader(f))


def test_row_counts_match_setup_checks():
    assert len(rows("reviews_raw.csv")) == 40
    assert len(rows("dim_store.csv")) == 12
    assert len(list((DATA / "docs" / "policies").rglob("*.pdf"))) == 3
    assert len(list((DATA / "docs" / "supplier").rglob("*.pdf"))) == 3


def test_keys_line_up():
    stores = {r["store_id"] for r in rows("dim_store.csv")}
    products = {r["product_id"] for r in rows("dim_product.csv")}
    for r in rows("reviews_raw.csv") + rows("fact_sales_line.csv"):
        assert r["store_id"] in stores and r["product_id"] in products
    assert {"118", "204", "0"} <= stores  # stores named in the book
    assert "MR-2026-0012345" in {r["order_id"] for r in rows("orders.csv")}
    defects = {r["product_id"] for r in rows("open_defects.csv")}
    assert defects <= products


def test_some_reviews_fall_in_the_last_7_days():
    days = [int(r["days_ago"]) for r in rows("reviews_raw.csv")]
    assert sum(d <= 7 for d in days) >= 20 and max(days) <= 30


def test_stock_sum_is_about_31_times_the_last_day():
    stock = rows("fact_stock_daily.csv")
    total = sum(int(r["quantity_on_hand"]) for r in stock)
    last = sum(int(r["quantity_on_hand"]) for r in stock if r["snapshot_date"] == "2026-10-31")
    assert 25 <= total / last <= 37  # Example 9.3: a plain sum over-counts about 31 times


def test_labels_use_the_books_codes_and_topics():
    assert {r["expected_code"] for r in rows("review_issues_labels_raw.csv")} <= {"DEF", "WRG", "MSP", "FIT", "LTD", "NONE"}
    topics = {"delivery", "product quality", "price", "store experience", "returns and refunds", "other"}
    assert {r["true_topic"] for r in rows("review_topic_sample.csv")} <= topics
    assert any(not r["reviewed_by"] for r in rows("review_issues_labels_raw.csv"))  # Example 6.1 filters these out


def test_example_10_2_sample_has_exactly_one_failing_type():
    bars = {r["question_type"]: float(r["bar"]) for r in rows("question_type_bars.csv")}
    res = rows("sales_agent_results.csv")
    failing = []
    for qt, bar in bars.items():
        sub = [r["answer_correct"] == "True" for r in res if r["question_type"] == qt]
        if sum(sub) / len(sub) < bar:
            failing.append(qt)
    assert failing == ["trend"]


def test_example_5_4_flags_only_the_kitchenpro_invoice():
    sys.path.insert(0, str(LABS / "tools"))
    import make_sample_data as gen
    gstin = re.compile(r"[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]")
    flagged = []
    for path, _, _, g, _, lines, declared in gen.INVOICES:
        subtotal = declared if declared is not None else sum(q * u for _, q, u in lines)
        if abs(subtotal - sum(q * u for _, q, u in lines)) > 1 or not gstin.fullmatch(g):
            flagged.append(path)
    assert flagged == ["invoices/kitchenpro/KP-2026-118.pdf"]


def test_sample_data_is_reproducible(tmp_path, monkeypatch):
    sys.path.insert(0, str(LABS / "tools"))
    import make_sample_data as gen
    monkeypatch.setattr(gen, "DATA", tmp_path)
    monkeypatch.setattr(gen, "DOCS", tmp_path / "docs")
    gen.main()
    for p in DATA.glob("*.csv"):
        assert (tmp_path / p.name).read_bytes() == p.read_bytes(), p.name
    # PDF bytes vary between reportlab versions, so compare the text on each page
    from pypdf import PdfReader

    def pages(path):
        return [page.extract_text() for page in PdfReader(path).pages]

    for p in (DATA / "docs").rglob("*.pdf"):
        assert pages(tmp_path / "docs" / p.relative_to(DATA / "docs")) == pages(p), p.name


@pytest.mark.parametrize("path", sorted(LABS.rglob("*.py")), ids=lambda p: p.name)
def test_lab_python_parses(path):
    ast.parse(path.read_text(encoding="utf-8"))
