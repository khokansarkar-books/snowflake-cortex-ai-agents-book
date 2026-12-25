-- Snowflake Cortex AI & Agents · Lab for Chapter 11: How a Cortex Agent works
-- Listings: 11.3, 11.4, Example 11.1, Example 10.1, Example 11.2
-- (11.6 is a REST call: see ch13_agent_app.py.)
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- The agent's PromoSearch tool needs a search service the book does not print.
-- ADDED (ERRATA.md, item 8): built from the sample promotion briefs.
ALTER TABLE AI_DB.SEARCH.PROMO_BRIEFS SET CHANGE_TRACKING = TRUE;
CREATE OR REPLACE CORTEX SEARCH SERVICE AI_DB.SEARCH.PROMO_SEARCH
  ON brief_text
  ATTRIBUTES promo_name
  WAREHOUSE = AI_WH
  TARGET_LAG = '1 day'
  AS (SELECT brief_text, promo_name, promo_id FROM AI_DB.SEARCH.PROMO_BRIEFS);

-- 11.3 Meridian's sales agent. The book switches to AI_DEVELOPER; the lab stays in
-- AI_PLATFORM_ADMIN, which holds AI_DEVELOPER, so later chapters own the same objects.
-- USE ROLE AI_DEVELOPER;  (as printed)

CREATE OR REPLACE AGENT AI_DB.AGENTS.SALES_AGENT
  COMMENT = 'Answers store and regional managers about sales, margin, stock and promotions'
  PROFILE = '{"display_name": "Meridian Sales Assistant"}'
  FROM SPECIFICATION
$$
models:
  orchestration: auto

orchestration:
  budget:
    seconds: 60
    tokens: 32000

instructions:
  response: >
    Answer in short, plain sentences for busy store managers. Lead with the number.
    State the time period and currency (INR, excluding GST) for every figure.
    If a question is ambiguous, state the assumption you made.
  orchestration: >
    Use SalesData for any question about sales, margin, units or stock.
    Use PromoSearch for questions about promotion rules, dates or eligibility.
    For why-questions, compare the period with the same period last year and
    break the change down by category before answering.
  sample_questions:
    - question: "What were my store's net sales last week?"
    - question: "Which categories grew fastest this quarter?"
    - question: "Which bestsellers are low on stock?"

tools:
  - tool_spec:
      type: "cortex_analyst_text_to_sql"
      name: "SalesData"
      description: >
        Net sales, gross margin, units sold and stock on hand by store, region,
        product, category and day for Meridian's 420 stores and online channel.
        Use for any question about numbers.
  - tool_spec:
      type: "cortex_search"
      name: "PromoSearch"
      description: >
        Promotion briefs and rules: dates, eligible products, discount levels and
        store participation. Use for questions about how a promotion works.

tool_resources:
  SalesData:
    semantic_view: "AI_DB.SEMANTIC.RETAIL_SALES"
  PromoSearch:
    search_service: "AI_DB.SEARCH.PROMO_SEARCH"
    max_results: "5"
$$;

-- 11.4 Grants and who sees what
GRANT USAGE ON AGENT AI_DB.AGENTS.SALES_AGENT TO ROLE STORE_MANAGER;
GRANT USAGE ON AGENT AI_DB.AGENTS.SALES_AGENT TO ROLE REGIONAL_MANAGER;

-- Example 11.1: Check who can use an agent.
-- @check rows>=2
SHOW GRANTS ON AGENT AI_DB.AGENTS.SALES_AGENT;
-- @check rows>=1
SHOW AGENTS IN SCHEMA AI_DB.AGENTS;

-- Example 10.1: Test that policies, not prompts, limit the answer.
-- The lab runs it once as you; the book runs it as two store managers. To repeat the
-- test, create two users with STORE_MANAGER and a row access policy on FACT_SALES_LINE.
-- @check rows=1
SELECT SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
  'AI_DB.AGENTS.SALES_AGENT',
  '{"messages": [{"role": "user", "content": [{"type": "text",
     "text": "What were net sales by store last week?"}]}]}'
) AS answer;

-- Example 11.2: Call the agent from SQL in a scheduled job.
CREATE OR REPLACE TABLE AI_DB.AGENTS.MONDAY_BRIEFS (
  run_at TIMESTAMP_LTZ, question STRING, response VARIANT);

INSERT INTO AI_DB.AGENTS.MONDAY_BRIEFS
SELECT CURRENT_TIMESTAMP(),
       'Top five categories by net sales growth last week vs the same week last year',
       PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
         'AI_DB.AGENTS.SALES_AGENT',
         '{"messages": [{"role": "user", "content": [{"type": "text",
            "text": "Top five categories by net sales growth last week vs the same week last year"}]}]}'));

-- @check rows=1
SELECT run_at, question, response FROM AI_DB.AGENTS.MONDAY_BRIEFS;
