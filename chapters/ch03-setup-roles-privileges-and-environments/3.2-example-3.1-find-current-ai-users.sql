-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 3 · Example 3.1: Find current AI users before you revoke from PUBLIC
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT user_name, role_name,
       COUNT(*)        AS ai_queries,
       MAX(start_time) AS last_used
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= DATEADD(day, -90, CURRENT_TIMESTAMP())
  AND REGEXP_LIKE(query_text, '.*(AI_[A-Z_]+|SNOWFLAKE\\.CORTEX\\.[A-Z_]+)\\s*\\(.*', 'is')
GROUP BY user_name, role_name
ORDER BY ai_queries DESC;
