#!/usr/bin/env python3
"""Run the Snowflake Cortex AI & Agents labs in order.

    python labs/run_all.py                 # every lab, safe steps only
    python labs/run_all.py --only 00 04    # setup and Chapter 4
    python labs/run_all.py --from 08       # Chapter 8 onwards
    python labs/run_all.py --admin         # also run the account-changing steps
    python labs/run_all.py --dry-run       # print what would run; no connection needed

Configuration comes from labs/config.toml (copy config.example.toml). The connection
uses a named connection from ~/.snowflake/connections.toml, the same file the
Snowflake CLI uses.

Each SQL file is split into statements. A comment line just before a statement can
mark it:

    -- @admin       changes the account or real users: runs only with --admin
    -- @optional    a failure is reported as SKIPPED, not FAILED (preview features,
                    usage views that lag, objects you must supply)
    -- @manual      never run: needs a value only you have (a run ID, a tuned model)
    -- @standin     a lab stand-in for something the book builds another way;
                    --skip-standins leaves it out
    -- @check rows=N | rows>=N   the result must have that many rows
"""
from __future__ import annotations

import argparse
import re
import sys
import time
from dataclasses import dataclass, field
from pathlib import Path

try:
    import tomllib  # Python 3.11+
except ModuleNotFoundError:  # pragma: no cover
    import tomli as tomllib  # type: ignore

LABS = Path(__file__).resolve().parent
DATA = LABS / "data"
MARKERS = {"admin", "optional", "manual", "standin"}


# --------------------------------------------------------------------------
# Splitting SQL into statements
# --------------------------------------------------------------------------
@dataclass
class Statement:
    sql: str
    line: int
    markers: set[str] = field(default_factory=set)
    check: str | None = None


def split_statements(text: str) -> list[Statement]:
    """Split on semicolons outside quotes, $$ blocks and comments.

    Comment lines starting with '-- @' since the previous statement become markers
    for the next statement.
    """
    stmts: list[Statement] = []
    buf: list[str] = []
    markers: set[str] = set()
    check: str | None = None
    start_line = 1
    i, n, line = 0, len(text), 1
    in_single = in_double = in_dollar = in_block = False

    def flush() -> None:
        nonlocal buf, markers, check
        sql = "".join(buf).strip()
        if sql:
            stmts.append(Statement(sql=sql, line=start_line, markers=markers, check=check))
        buf, markers, check = [], set(), None

    while i < n:
        c = text[i]
        two = text[i:i + 2]
        if in_single:
            buf.append(c)
            if c == "\\" and i + 1 < n:
                buf.append(text[i + 1]); i += 2; continue
            if c == "'":
                if text[i + 1:i + 2] == "'":
                    buf.append("'"); i += 2; continue
                in_single = False
        elif in_double:
            buf.append(c)
            if c == '"':
                in_double = False
        elif in_dollar:
            if two == "$$":
                buf.append(two); i += 2; in_dollar = False; continue
            buf.append(c)
        elif in_block:
            if two == "*/":
                i += 2; in_block = False; continue
        elif two == "--":
            end = text.find("\n", i)
            end = n if end == -1 else end
            comment = text[i + 2:end].strip()
            if comment.startswith("@"):
                word = comment[1:].split()[0] if comment[1:].split() else ""
                if word in MARKERS:
                    markers.add(word)
                elif word == "check":
                    check = comment[len("@check"):].strip()
            elif "".join(buf).strip():
                buf.append(" ")
            i = end; continue
        elif two == "/*":
            in_block = True; i += 2; continue
        elif two == "$$":
            if not "".join(buf).strip():
                start_line = line
            buf.append(two); i += 2; in_dollar = True; continue
        elif c == "'":
            in_single = True; buf.append(c)
        elif c == '"':
            in_double = True; buf.append(c)
        elif c == ";":
            flush(); i += 1; continue
        else:
            if not "".join(buf).strip() and not c.isspace():
                start_line = line
            buf.append(c)
        if c == "\n":
            line += 1
        i += 1
    flush()
    return stmts


# --------------------------------------------------------------------------
# Configuration and template values
# --------------------------------------------------------------------------
def load_config(path: Path) -> dict:
    if not path.exists():
        example = LABS / "config.example.toml"
        sys.exit(f"No {path.name}. Copy {example.name} to {path.name} and edit it.")
    with open(path, "rb") as f:
        return tomllib.load(f)


def template_values(cfg: dict) -> dict[str, str]:
    m = cfg.get("models", {})
    small = m.get("small", "llama3.1-8b")
    values = {
        "SMALL_MODEL": small,
        "MID_MODEL": m.get("mid", "llama3.1-70b"),
        "FRONTIER_MODEL": m.get("frontier", "claude-sonnet-4-5"),
        "SMALL_MODEL_ROLE": small.upper(),
        "DATA_DIR": DATA.as_posix(),
        "DEMO_USER": cfg.get("labs", {}).get("demo_user", ""),
        "COCO_DAILY_CREDITS": str(cfg.get("labs", {}).get("coco_daily_credits", 5)),
    }
    return values


def fill(sql: str, values: dict[str, str]) -> str:
    def sub(mt: re.Match) -> str:
        key = mt.group(1)
        if key not in values:
            raise KeyError(f"Unknown template value {{{{{key}}}}}")
        return values[key]
    return re.sub(r"\{\{([A-Z_]+)\}\}", sub, sql)


def check_rows(rule: str, count: int) -> bool:
    mt = re.fullmatch(r"rows\s*(>=|=|==)\s*(\d+)", rule.replace(" ", ""))
    if not mt:
        raise ValueError(f"Bad @check rule: {rule}")
    op, want = mt.group(1), int(mt.group(2))
    return count >= want if op == ">=" else count == want


# --------------------------------------------------------------------------
# Running
# --------------------------------------------------------------------------
def lab_files(only: list[str] | None, start: str | None) -> list[Path]:
    files = sorted(LABS.glob("ch[0-9][0-9]_*.sql"))
    if only:
        files = [f for f in files if f.name[2:4] in only]
    if start:
        files = [f for f in files if f.name[2:4] >= start]
    return files


def short(value: object, width: int = 70) -> str:
    s = " ".join(str(value).split())
    return s if len(s) <= width else s[: width - 1] + "…"


def run(args: argparse.Namespace) -> int:
    cfg = {} if args.dry_run and not (LABS / args.config).exists() else load_config(LABS / args.config)
    values = template_values(cfg)
    if args.admin and not values["DEMO_USER"]:
        print("Note: labs.demo_user is empty in config.toml, so steps that change a user are skipped.")

    conn = None
    if not args.dry_run:
        import snowflake.connector  # imported here so --dry-run works without it
        conn = snowflake.connector.connect(connection_name=cfg.get("connection", {}).get("name", "default"))

    totals = {"ok": 0, "failed": 0, "skipped": 0, "not run": 0}
    failures: list[str] = []
    for path in lab_files(args.only, args.start):
        print(f"\n=== {path.name}")
        for st in split_statements(path.read_text(encoding="utf-8")):
            label = f"{path.name}:{st.line}"
            reason = None
            if "manual" in st.markers:
                reason = "manual step"
            elif "admin" in st.markers and not args.admin:
                reason = "needs --admin"
            elif "standin" in st.markers and args.skip_standins:
                reason = "--skip-standins"
            elif "{{DEMO_USER}}" in st.sql and not values["DEMO_USER"]:
                reason = "no demo_user in config.toml"
            if reason:
                totals["not run"] += 1
                if args.verbose:
                    print(f"  -  {label}  not run ({reason})")
                continue
            sql = fill(st.sql, values)
            if args.dry_run:
                print(f"  >  {label}  {short(sql)}")
                totals["ok"] += 1
                continue
            t0 = time.time()
            cur = conn.cursor()
            try:
                cur.execute(sql)
                rows = cur.fetchall() if cur.description else []
                if st.check and not check_rows(st.check, len(rows)):
                    raise AssertionError(f"expected {st.check}, got {len(rows)} row(s)")
                totals["ok"] += 1
                print(f"  ok {label}  {short(sql, 50)}  ({len(rows)} rows, {time.time() - t0:.1f}s)")
                for r in rows[: args.show_rows]:
                    print(f"       {short(r, 110)}")
            except Exception as e:  # noqa: BLE001 - report every kind of failure the same way
                msg = short(e, 160)
                if "optional" in st.markers:
                    totals["skipped"] += 1
                    print(f"  ~  {label}  SKIPPED (optional): {msg}")
                else:
                    totals["failed"] += 1
                    failures.append(f"{label}: {msg}")
                    print(f"  !! {label}  FAILED: {msg}")
                    if args.stop_on_error:
                        break
            finally:
                cur.close()
        else:
            continue
        break

    if conn:
        conn.close()
    print("\nSummary: " + ", ".join(f"{v} {k}" for k, v in totals.items()))
    if failures:
        print("\nFailed statements:")
        for f in failures:
            print(f"  {f}")
        print("\nSee ERRATA.md and the labs README for known differences between accounts and regions.")
    return 1 if failures else 0


def main() -> None:
    p = argparse.ArgumentParser(description="Run the Snowflake Cortex AI & Agents labs.")
    p.add_argument("--only", nargs="+", metavar="NN", help="run only these chapters, e.g. --only 00 04")
    p.add_argument("--from", dest="start", metavar="NN", help="start at this chapter, e.g. --from 08")
    p.add_argument("--admin", action="store_true", help="also run @admin steps that change the account")
    p.add_argument("--skip-standins", action="store_true", help="leave out @standin statements")
    p.add_argument("--dry-run", action="store_true", help="print the statements; do not connect")
    p.add_argument("--stop-on-error", action="store_true", help="stop at the first failure")
    p.add_argument("--show-rows", type=int, default=3, metavar="N", help="rows of output to print (default 3)")
    p.add_argument("--config", default="config.toml", help="config file in labs/ (default config.toml)")
    p.add_argument("-v", "--verbose", action="store_true", help="also list the steps that were not run")
    sys.exit(run(p.parse_args()))


if __name__ == "__main__":
    main()
