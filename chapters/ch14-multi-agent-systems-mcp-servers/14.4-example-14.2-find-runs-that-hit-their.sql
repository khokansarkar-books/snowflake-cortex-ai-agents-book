-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 14 · Example 14.2: Find runs that hit their budget
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT DATE_TRUNC('day', timestamp)                        AS day,
       record_attributes:"snow.ai.observability.agent.name"::STRING AS agent,
       COUNT(*)                                            AS budget_hits
FROM SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS
WHERE timestamp >= DATEADD(day, -7, CURRENT_TIMESTAMP())
  AND record:status:message::STRING ILIKE '%budget%'
GROUP BY 1, 2
ORDER BY budget_hits DESC;
