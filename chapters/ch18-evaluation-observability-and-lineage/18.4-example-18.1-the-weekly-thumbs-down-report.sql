-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 18 · Example 18.1: The weekly thumbs-down report
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT DATE_TRUNC('week', timestamp)                                 AS week_start,
       record_attributes:"snow.ai.observability.agent.name"::STRING  AS agent,
       COUNT_IF(record:name::STRING = 'CORTEX_AGENT_FEEDBACK'
                AND value:positive::BOOLEAN = FALSE)                 AS thumbs_down,
       COUNT_IF(record:name::STRING = 'CORTEX_AGENT_FEEDBACK')       AS feedback_total
FROM SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS
WHERE timestamp >= DATEADD(week, -8, CURRENT_TIMESTAMP())
GROUP BY 1, 2
ORDER BY 1, 2;
