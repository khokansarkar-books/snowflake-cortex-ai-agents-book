-- Snowflake Cortex AI & Agents · Lab for Chapter 15: CoWork for business users
-- Listings: Example 15.1, Example 15.2
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- Example 15.1: Set default role and warehouse before a wave.
-- It changes a real user, so it runs only with --admin and a user named in
-- labs/config.toml (demo_user). The book's user is store118_manager.
-- @admin
ALTER USER {{DEMO_USER}} SET
  DEFAULT_ROLE = STORE_MANAGER
  DEFAULT_WAREHOUSE = AI_WH
  DEFAULT_SECONDARY_ROLES = ();

-- @admin
SHOW USERS LIKE 'store%_manager';

-- Example 15.2: Measure a wave gate. Setup loaded 30 sample names into WAVE1_USERS.
-- The observability attribute paths in this query are illustrative (the book says so).
-- Look at a few raw rows first:  SELECT * FROM SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS LIMIT 20;
-- @optional
SELECT DATE_TRUNC('week', e.timestamp)                    AS week_start,
       COUNT(DISTINCT e.record_attributes:"snow.ai.observability.user.name"::STRING)
         / (SELECT COUNT(*) FROM AI_DB.AGENTS.WAVE1_USERS) AS active_share
FROM SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS e
WHERE e.record_attributes:"snow.ai.observability.agent.name"::STRING = 'SALES_AGENT'
  AND e.timestamp >= DATEADD(week, -4, CURRENT_TIMESTAMP())
GROUP BY 1
ORDER BY 1;
