-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 15 · Example 15.2: Measure a wave gate
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT DATE_TRUNC('week', e.timestamp)                    AS week_start,
       COUNT(DISTINCT e.record_attributes:"snow.ai.observability.user.name"::STRING)
         / (SELECT COUNT(*) FROM AI_DB.AGENTS.WAVE1_USERS) AS active_share
FROM SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS e
WHERE e.record_attributes:"snow.ai.observability.agent.name"::STRING = 'SALES_AGENT'
  AND e.timestamp >= DATEADD(week, -4, CURRENT_TIMESTAMP())
GROUP BY 1
ORDER BY 1;
