-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 11 · Example 11.2: Call the agent from SQL in a scheduled job
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE TABLE AI_DB.AGENTS.MONDAY_BRIEFS (
  run_at TIMESTAMP_LTZ, question STRING, response VARIANT);

INSERT INTO AI_DB.AGENTS.MONDAY_BRIEFS
SELECT CURRENT_TIMESTAMP(),
       'Top five categories by net sales growth last week vs the same week last year',
       PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
         'AI_DB.AGENTS.SALES_AGENT',
         '{"messages": [{"role": "user", "content": [{"type": "text",
            "text": "Top five categories by net sales growth last week vs the same week last year"}]}]}'));
