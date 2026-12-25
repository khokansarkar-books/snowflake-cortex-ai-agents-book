-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 10 · Example 10.1: Test that policies, not prompts, limit the answer
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- Session 1: manager of store 118
SELECT SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
  'AI_DB.AGENTS.SALES_AGENT',
  '{"messages": [{"role": "user", "content": [{"type": "text",
     "text": "What were net sales by store last week?"}]}]}'
) AS answer;

-- Session 2: manager of store 204, same statement
