-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 1 · Example 1.1: Find old names in your own code
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT user_name, role_name, start_time, LEFT(query_text, 120) AS query_start
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= DATEADD(day, -30, CURRENT_TIMESTAMP())
  AND (   query_text ILIKE '%SNOWFLAKE.CORTEX.COMPLETE(%'
       OR query_text ILIKE '%SNOWFLAKE.CORTEX.SUMMARIZE(%'
       OR query_text ILIKE '%CORTEX_MODELS_ALLOWLIST%')
ORDER BY start_time DESC;
