# Errata and notes

For *Snowflake Cortex AI & Agents*, January 2027 Edition.

The files in [`chapters/`](chapters/) always match the printed book. Corrections live in the runnable [`labs/`](labs/) and are listed here. Item numbers match the `ERRATA.md, item N` comments in the lab files. When a later printing fixes a listing, `chapters/` is updated and the item below stays, marked with the printing that fixed it, for readers with earlier copies.

## Corrections to printed listings

Items 1, 2 and 13 were fixed in the book's files on 27 December 2026, and `chapters/` now matches the corrected text. If your copy shows the old code, use the labs or the fix below.

| # | Where | Problem | What the labs do |
| --- | --- | --- | --- |
| 1 | Section 4.5, the incremental AI pipeline (fixed in the book, 27 Dec 2026) | The dynamic table uses `CURRENT_TIMESTAMP() AS enriched_at` in its SELECT list with `REFRESH_MODE = INCREMENTAL`. Snowflake allows `CURRENT_TIMESTAMP` in an incremental dynamic table only inside WHERE, HAVING or QUALIFY, so the CREATE fails. | `ch04` uses `r.METADATA$ROW_LAST_COMMIT_TIME AS enriched_at` (the time the review row was committed), and setup creates `REVIEWS_RAW` with `ROW_TIMESTAMP = TRUE`, which that column needs. |
| 2 | Section 4.4 and Example 7.2 (fixed in Section 4.5, 27 Dec 2026) | Both filter on `sentiment_label = 'negative'`, but the dynamic table in Section 4.5 has no `sentiment_label` column. Its `sentiment` column holds `AI_SENTIMENT`'s whole result object. | `ch04` adds `sentiment:categories[0]:sentiment::STRING AS sentiment_label`. The first category is always `overall`. |
| 13 | Section 2.4, model RBAC (fixed in the book, 27 Dec 2026) | The first grant goes `TO ROLE AI_DEV`. The book never creates that role; Chapter 3's developer role is `AI_DEVELOPER`. | Read it as `AI_DEVELOPER`. `ch02` grants the configured model to `AI_PIPELINE_SVC`, as Section 3.3 does. |

## Pieces the labs add

The book describes these objects and uses them in listings, but does not print the statements that create them. The labs create them so every chapter runs end to end.

| # | Where used | Added in | What it is |
| --- | --- | --- | --- |
| 3 | Example 5.4, Example 19.2 | `ch05` | `RETAIL_DB.SILVER.INVOICES_EXTRACTED`: one row per invoice with `fields` (AI_EXTRACT's `response`), `citations`, `extracted_at` and `passed_all_checks`. Example 5.4 reads `fields:subtotal`, which Section 5.3's extraction does not ask for, so the lab's extraction adds `subtotal` and asks for line items with numeric amounts. |
| 4 | Example 7.2 | `ch07` | `AI_DB.CONFIG.REVIEW_ISSUE_CODE_STRONG`: the `_V2` instruction on the frontier model. |
| 5 | Example 20.1 | `ch06` | `AI_DB.EVAL.ISSUE_CODE_RUNS`: exact-match accuracy per function version, measured with plain SQL on the labelled set. |
| 6 | Example 8.2 | `ch08` | The three per-audience search services `POLICY_SEARCH_STAFF`, `_CONTACT` and `_HR`, built over the sample policies so the grants run. In practice each indexes a different set of documents. |
| 7 | Section 8.6 | `ch08` | The listing calls `CORTEX_SEARCH_RETRIEVE`, and the book asks you to check its name in the current reference. The lab runs it as optional and also builds the same grounded answer from `SNOWFLAKE.CORTEX.SEARCH_PREVIEW`, which the chapter already uses. |
| 8 | Section 9.2, Section 11.3 | `ch09`, `ch11` | The search services `AI_DB.SEARCH.PRODUCT_NAME_SEARCH` (product names, for the semantic view) and `AI_DB.SEARCH.PROMO_SEARCH` (promotion briefs, for the sales agent's PromoSearch tool). |
| 10 | Section 12.2 | `ch12` | The book prints the OrderLookup tool block only. The lab puts it in a complete `SUPPORT_AGENT` specification with a PolicySearch tool, following Appendix B.2. Chapter 13's app calls this agent. |
| 11 | Section 12.5, Example 12.2 | `ch12` | The table `AI_DB.AGENTS.REPLEN_REQUESTS` and a stand-in `SEND_APPROVED_TO_ERP` procedure that marks approved rows `SENT` instead of calling an ERP. The lab approves the request it just created rather than request 4711. |
| 12 | Section 13.2, Examples 13.1 and 13.2 | `ch13_agent_app.py` | The three listings are fragments that rely on each other (`token`, `ask`, `URL`, `headers`, `thread_id`). The lab joins them into one program that reads the account URL and a token from environment variables. Example 13.2's question changes to suit the support agent. |

## Other differences in the labs

- **Model names.** Placeholders such as `<model>`, `<small model>` and `<mid-size model>` come from `labs/config.toml`.
- **Section 9.3 (item 9).** The composable semantic view imports `SV_STORES` and `SV_SALES` from `RETAIL_DB.SEMANTIC`. The book describes those shared views but does not print them, and Section 3.4 puts semantic views in `AI_DB.SEMANTIC`. The lab leaves this listing as a manual step.
- **Section 5.2.** The book reads `returns-policy-2026.pdf` from the root of the stage; the lab keeps it in `returns/`, the folder layout that Section 8.2's `doc_type` column relies on.
- **Example 7.2** filters on the last hour; the lab widens it to 30 days because the sample data was loaded earlier.
- **Example 10.1** calls the sales agent, which Chapter 11 builds, so the lab runs it in `ch11`. It runs once as you; the book's two-manager test needs two users and a row access policy.
- **Account-wide steps** (taking Cortex from `PUBLIC`, cross-region inference, guardrails, sandbox default, session policies, CoCo limits) run only with `--admin`. Steps that need something only you have (an optimisation run ID, a quota object, a tuned model, an email integration) are marked manual.

## What is not included

- The book's text, diagrams and any long excerpts. Code only.
- Audio and image files for Sections 5.4 and 5.5: upload your own to the empty stages.
- A Jira or other external MCP connection (Section 12.4) and the Slack and CoWork set-up (Chapter 15), which need your own tenant.
- The per-user quota object (Section 19.2): the book prints the calls on it but not its CREATE statement.

## What has been tested

**Tested, offline, on every change (GitHub Actions):**

- Every Python file in `chapters/` and `labs/` parses.
- Every YAML and JSON listing parses.
- Every query statement (SELECT, WITH, INSERT, UPDATE, MERGE, CREATE TABLE) in `chapters/` and `labs/` parses with the Snowflake dialect of `sqlglot`. Other statements are split and checked for template values and markers.
- The agent, MCP server and experiment specifications inside the labs are valid YAML, and every agent tool has a matching resource.
- Every table a lab reads is created by setup or an earlier lab.
- Every statement that changes the account or a user is marked `--admin` or manual.
- `run_all.py` splits statements correctly around quotes, `$$` blocks and comments, and runs end to end in `--dry-run` mode.
- The sample data is reproducible and supports what the labs say: 40 reviews, keys that line up, a plain stock sum about 31 times the last-day stock, exactly one invoice that fails the Example 5.4 checks, and exactly one failing question type in Example 10.2.

**Checked against Snowflake's documentation (December 2026):** item 1 (dynamic table rules and row timestamps), item 2 (`AI_SENTIMENT`'s return shape) and the shape of `AI_EXTRACT`'s result used in item 3.

**Not yet tested on a live Snowflake account.** No statement in this repository has been run against Snowflake by the author's build process. Preview features (AI Function Studio experiments, composable and caller's-rights semantic views, sandbox settings, guardrail modes, the managed MCP server's agent tool type) and the observability attribute names in Examples 14.2, 15.2 and 18.1 are the most likely to differ in your account. If something fails, please [open an issue](../../issues) with the lab file, line number and error message.
