# Labs

One runnable file per chapter of *Snowflake Cortex AI & Agents*, plus a setup script and fictional sample data for Meridian Retail Group. Each lab runs the chapter's listings in order, with the pieces the book leaves out filled in and the corrections from [ERRATA.md](../ERRATA.md) applied.

## Before you start

1. **A Snowflake account** where Cortex AI Functions, Cortex Search and Cortex Agents are available in your region, or with cross-region inference turned on (Section 2.3). A 30-day trial account works.
2. **A user who can use `ACCOUNTADMIN`**, for the one-time setup. Use a sandbox or trial account, not production.
3. **Python 3.10 or later**:
   ```bash
   pip install -r labs/requirements.txt
   ```
4. **A named connection** in `~/.snowflake/connections.toml` (the Snowflake CLI's file), for example:
   ```toml
   [cortex_labs]
   account = "<your account identifier>"
   user = "<your user>"
   authenticator = "externalbrowser"
   ```
5. **Your settings:** copy `config.example.toml` to `config.toml`, set `connection.name`, and choose three models your account offers (`SHOW CORTEX BASE MODELS IN DATABASE SNOWFLAKE`).

## Run

```bash
python labs/run_all.py --only 00        # setup: roles, databases, stages, sample data
python labs/run_all.py --from 01        # all chapters
python labs/run_all.py --only 08 09     # just Chapters 8 and 9
python labs/run_all.py --dry-run        # print the statements without connecting
```

You can also open any `chNN_*.sql` file in a Snowsight worksheet and run it there. Replace `{{SMALL_MODEL}}`, `{{MID_MODEL}}` and `{{FRONTIER_MODEL}}` with model names first, and run `ch00_setup.sql` with `run_all.py`, because it uploads the sample files with `PUT`.

Run the labs in order: later chapters use objects that earlier ones create (`REVIEWS_ENRICHED` in Chapter 4, the invoices table in Chapter 5, the `_V2` function in Chapter 6, the search service in Chapter 8, the semantic view in Chapter 9, the agents in Chapters 11 and 12).

## The labs

| File | Chapter | What runs |
| --- | --- | --- |
| `ch00_setup.sql` | Setup | Roles, warehouse `AI_WH`, `RETAIL_DB`, `AI_DB`, `SECURITY_DB`, stages, sample tables and PDFs, model choices |
| `ch01_what_cortex_covers.sql` | 1 | Old-name audit, three AI Functions on reviews |
| `ch02_models_credits_regions.sql` | 2 | Model catalog, token estimate, model grants, model comparison |
| `ch03_setup_roles_environments.sql` | 3 | AI users audit, `MODEL_FOR`, model promotion, hands-on lab |
| `ch04_ai_functions_in_pipelines.sql` | 4 | The incremental pipeline (corrected), classify, filter, structured output, aggregates, defect matching, digest |
| `ch05_documents_images_audio_video.sql` | 5 | Parse and extract from the sample PDFs, invoice checks |
| `ch06_building_your_own_functions.sql` | 6 | Custom AI function, dataset, evaluation and optimisation experiments, v1 versus v2 |
| `ch07_cost_and_quality.sql` | 7 | Usage cost, routing rule, drift, alert |
| `ch08_cortex_search_and_rag.sql` | 8 | Chunks, search service, filtered search, per-audience grants, grounded answer |
| `ch09_semantic_views.sql` | 9 | The sales semantic view, queries, the stock fix |
| `ch10_natural_language_analytics.sql` | 10 | Scoring an evaluation run by question type |
| `ch11_cortex_agent.sql` | 11 | The sales agent, grants, calls from SQL |
| `ch12_tools_and_actions.sql` | 12 | Order lookup tool, support agent, propose-approve-execute |
| `ch13_agent_app.py` | 13 | Streaming REST client with threads and a background run |
| `ch14_multi_agent_mcp.sql` | 14 | Managed MCP servers, budget-hit query |
| `ch15_cowork.sql` | 15 | Default role and warehouse for a wave, wave gate |
| `ch16_coco.sql` | 16 | Restricted session scope, CoCo credit limits (all `--admin`) |
| `ch17_security.sql` | 17 | Guardrails in log mode, masking policy for agents, read-only ceiling |
| `ch18_evaluation_observability.sql` | 18 | Thumbs-down report, lineage |
| `ch19_cost_governance.sql` | 19 | Quota calls (manual), blocked requests, unit cost per invoice |
| `ch20_fine_tuning.sql` | 20 | Fine-tuning readiness check, swapping in a tuned model (manual) |

### Chapter 13

`ch13_agent_app.py` calls the support agent over REST. Create a programmatic access token for your user in Snowsight, then:

```bash
export SNOWFLAKE_ACCOUNT_URL="https://<account>.snowflakecomputing.com"
export SNOWFLAKE_PAT="<token>"
python labs/ch13_agent_app.py
python labs/ch13_agent_app.py --background
```

## Markers

A comment line just before a statement tells `run_all.py` how to treat it:

| Marker | Meaning |
| --- | --- |
| `-- @admin` | Changes the whole account or a real user. Runs only with `--admin`. |
| `-- @optional` | May fail in some accounts: preview features, usage views that lag by hours, or files you must supply. A failure is reported as SKIPPED. |
| `-- @manual` | Never run automatically: it needs a value only you have, such as an optimisation run ID or a tuned model name. |
| `-- @standin` | A lab stand-in for something the book builds another way (the `_V2` function, when you have no optimisation run). `--skip-standins` leaves it out. |
| `-- @check rows=N` | The statement must return N rows (or `rows>=N`). |

### Using `--admin`

`--admin` runs steps that affect everyone in the account: taking Cortex away from `PUBLIC` (Section 3.2), cross-region inference (2.3), the agent sandbox default (12.3), guardrails (17.2) and CoCo limits (16.3). Steps that change a user also need `labs.demo_user` in `config.toml`: use a **test user**, never your own, because a read-only session policy on your own user limits what agents can do for you. Read each `@admin` step in the lab file before you run it.

## Sample data

Everything in `data/` is fictional: Meridian Retail Group, its 11 stores plus the online channel, 26 products, about 13,900 sales lines (April to December 2026), daily stock for October 2026, 40 customer reviews (some in Hindi and Spanish), 20 orders and customers, three policy PDFs and three supplier invoices. Review dates are set relative to the day you run setup, so "last 7 days" queries find rows.

`tools/make_sample_data.py` regenerates the files; it is deterministic.

## Cost

On the 40-review sample, one full run uses a small number of AI credits, mostly in Chapters 4 to 8 (AI Functions on every review, document parsing and extraction, search indexing) and in the agent calls. Suspend or drop the search services when you finish (see Clean up in the main README). They refresh daily and keep a small amount of serving cost while they exist.

## Offline checks

No account needed:

```bash
pip install -r labs/requirements-dev.txt
pytest
```

See "What has been tested" in [ERRATA.md](../ERRATA.md).
