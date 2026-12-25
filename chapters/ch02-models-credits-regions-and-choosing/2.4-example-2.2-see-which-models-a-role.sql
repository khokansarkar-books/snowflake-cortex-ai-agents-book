-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 2 · Example 2.2: See which models a role can call
-- Listing as printed in the book. See ERRATA.md for any corrections.

SHOW GRANTS TO ROLE AI_PIPELINE_SVC;

SELECT "name" AS granted, "granted_on", "privilege"
FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()))
WHERE "name" ILIKE '%CORTEX-MODEL-ROLE%';
