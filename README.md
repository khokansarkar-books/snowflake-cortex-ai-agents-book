<p align="center">
  <a href="https://www.amazon.com/dp/B0H3QMHLD4"><img src="docs/images/cover.jpg" width="240" alt="Snowflake Cortex AI & Agents book cover"></a>
</p>

<h1 align="center">Snowflake Cortex AI &amp; Agents</h1>
<p align="center"><b>Building Governed AI Applications on the AI Data Cloud</b></p>
<p align="center">Companion code for the book by <b>Khokan Sarkar</b><br>
January 2027 Edition · Book 4 of <i>The Snowflake Data and AI Engineering</i> series</p>

<p align="center">
  <a href="https://www.amazon.com/dp/B0H3QMHLD4"><b>Kindle eBook</b></a> ·
  <a href="https://www.amazon.com/dp/B0HVVBLHHT"><b>Paperback</b></a>
</p>

---

## About the book

Snowflake's AI platform changed fast in 2026. Snowflake Intelligence became CoWork, Cortex Code became CoCo, and new controls arrived for guardrails, quotas, sandboxes and model access. The book shows you how to build AI that runs on governed data, gives correct answers and stays within budget. You follow one fictional retailer, Meridian Retail Group, from its first AI Function call to agents that propose actions for people to approve.

## What you will build

- **AI Functions in SQL pipelines:** classify, score, translate and summarise reviews in an incremental dynamic table
- **Documents:** parse policy PDFs and extract invoice fields, with checks that decide what a person reviews
- **Your own AI functions:** create, evaluate and compare versions of a review-coding function
- **Cortex Search and RAG:** chunk and index policies, then answer with citations
- **A semantic view** for sales, margin and stock, including the stock metric that must not be summed over days
- **Two Cortex Agents:** a sales assistant and a support assistant with a custom order-lookup tool
- **Actions with approval:** the agent proposes, a planner approves, a service role executes
- **MCP servers, guardrails, masking policies and cost queries** for production

## What is in this repository

| Folder | What it holds |
| --- | --- |
| [`chapters/`](chapters/) | All 105 listings exactly as printed, one file each, named by section number. [Index](chapters/README.md) |
| [`labs/`](labs/) | One runnable lab per chapter, sample data for Meridian, and `run_all.py` to run them in order. [How to run](labs/README.md) |
| [`tests/`](tests/) | Offline checks that run without a Snowflake account (also in GitHub Actions) |
| [`ERRATA.md`](ERRATA.md) | Corrections to printed listings, pieces the labs add, and what has and has not been tested |

## Requirements

- A Snowflake account in a region where Cortex AI Functions, Cortex Search and Cortex Agents are available, or with cross-region inference turned on (Section 2.3). A 30-day trial works.
- A user who can use `ACCOUNTADMIN` for the one-time setup.
- Python 3.10 or later, for `run_all.py` and the Chapter 13 app.
- A few credits: running every lab once on the 40-review sample uses a small amount of AI credits, mostly in Chapters 4 to 8.

## Run the labs

```bash
git clone https://github.com/khokansarkar-books/snowflake-cortex-ai-agents-book.git
cd snowflake-cortex-ai-agents-book
pip install -r labs/requirements.txt
cp labs/config.example.toml labs/config.toml   # set your connection name and models

python labs/run_all.py --only 00               # setup: roles, databases, sample data
python labs/run_all.py --from 01               # every chapter, safe steps only
```

Steps that change the whole account or a real user (taking Cortex away from `PUBLIC`, guardrails, session policies) only run with `--admin`. Read [labs/README.md](labs/README.md) before you use it.

**Expected results:** setup loads 40 reviews, 12 stores, 26 products, about 13,900 sales lines and six sample PDFs. Chapter 4 builds `REVIEWS_ENRICHED` with 40 rows. Example 5.4 flags one invoice (`KP-2026-118`). Example 9.3 shows a plain stock sum about 31 times the semantic view's answer. Example 10.2 shows one failing question type (trend).

## Clean up

```sql
USE ROLE ACCOUNTADMIN;
DROP DATABASE IF EXISTS AI_DB;
DROP DATABASE IF EXISTS RETAIL_DB;
DROP DATABASE IF EXISTS SECURITY_DB;
DROP WAREHOUSE IF EXISTS AI_WH;
-- Roles: AI_PLATFORM_ADMIN, AI_DEVELOPER, AI_PIPELINE_SVC, AI_CONSUMER, STORE_MANAGER,
-- REGIONAL_MANAGER, STORE_STAFF, CONTACT_CENTRE, HR_TEAM, SUPPLY_PLANNER,
-- REPLEN_EXECUTOR_SVC, FINANCE_ANALYST — drop them if nothing else uses them.
```

If you ran with `--admin`, also undo what you changed: grant Cortex back to `PUBLIC` if you need to, reset `AI_SETTINGS` and `CORTEX_ENABLED_CROSS_REGION`, and remove the session policy from your test user.

## From the book

<p align="center"><img src="docs/images/figure-1-1-cortex-stack.png" width="760" alt="The Cortex stack"><br>
<i>Figure 1.1: The Cortex stack. Each layer depends on the ones below it; the control plane governs them all.</i></p>

<p align="center"><img src="docs/images/figure-11-1-agent-loop.png" width="760" alt="The Cortex Agent loop"><br>
<i>Figure 11.1: The agent repeats plan, act and observe until it has enough to answer or reaches its budget.</i></p>

<p align="center"><img src="docs/images/figure-12-3-approval-flow.png" width="760" alt="Propose, approve, execute"><br>
<i>Figure 12.3: The agent can only write a proposal. A planner decides, and a separate service role carries out approved orders.</i></p>

<p align="center">
  Get the book: <a href="https://www.amazon.com/dp/B0H3QMHLD4"><b>Kindle eBook</b></a> ·
  <a href="https://www.amazon.com/dp/B0HVVBLHHT"><b>Paperback</b></a>
</p>

## Enjoying the book?

If this book or its code helped you, please consider leaving a short, honest review on Amazon. Reviews help other engineers find the book and help keep the series up to date.

**[Write a review on Amazon](https://www.amazon.com/review/create-review?asin=B0H3QMHLD4)** · ⭐ Star this repository on GitHub

## On the website

- [Posts from this book](https://khokansarkar-books.github.io/books/snowflake-cortex-ai-agents/#posts): short, practical fixes for real problems

## Also in The Snowflake Data and AI Engineering series

- **Snowflake for Data Engineers** — [Kindle](https://www.amazon.com/dp/B0HSCW2N4N) · [Paperback](https://www.amazon.com/dp/B0HSLN3RTG)
- **The Data Architect's Guide to Snowflake** — coming 2027
- **SnowPro Core (COF-C03) Study Guide** — coming 2027
- **Snowpark for Python** — coming 2027

[All of Khokan Sarkar's Snowflake books on Amazon](https://www.amazon.com/s?k=Khokan+Sarkar+Snowflake)

## Questions and corrections

Found a problem? [Open an issue](../../issues) with the section or example number and the error message. Corrections are listed in [ERRATA.md](ERRATA.md).

## Licence

The code in this repository is under the [MIT licence](LICENSE). The book's text, diagrams, cover and the images in `docs/images` are © Khokan Sarkar, all rights reserved.

Snowflake is a trademark of its owner. This is an independent project, not affiliated with or endorsed by Snowflake Inc. Meridian Retail Group and everything in the sample data are fictional.
