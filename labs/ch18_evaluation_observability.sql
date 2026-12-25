-- Snowflake Cortex AI & Agents · Lab for Chapter 18: Evaluation, observability and lineage
-- Listings: Example 18.1, Example 18.2 (18.2's YAML is an evaluation config file: chapters/ch18-evaluation-observability-and-lineage/)
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- Example 18.1: The weekly thumbs-down report.
-- The observability attribute paths in this query are illustrative (the book says so).
-- Look at a few raw rows first:  SELECT * FROM SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS LIMIT 20;
-- @optional
SELECT DATE_TRUNC('week', timestamp)                                 AS week_start,
       record_attributes:"snow.ai.observability.agent.name"::STRING  AS agent,
       COUNT_IF(record:name::STRING = 'CORTEX_AGENT_FEEDBACK'
                AND value:positive::BOOLEAN = FALSE)                 AS thumbs_down,
       COUNT_IF(record:name::STRING = 'CORTEX_AGENT_FEEDBACK')       AS feedback_total
FROM SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS
WHERE timestamp >= DATEADD(week, -8, CURRENT_TIMESTAMP())
GROUP BY 1, 2
ORDER BY 1, 2;

-- Example 18.2: Can the support agent reach payroll? (Expect the policy docs stage
-- upstream of the chunks, and no payroll tables.)
-- @optional
SELECT source_object_database, source_object_schema, source_object_name, distance
FROM TABLE(SNOWFLAKE.CORE.GET_LINEAGE(
       'AI_DB.SEARCH.POLICY_CHUNKS', 'TABLE', 'UPSTREAM', 3))
ORDER BY distance;
