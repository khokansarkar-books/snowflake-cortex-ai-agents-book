-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 19 · Example 19.1: Who hit their quota this week?
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT user_name,
       COUNT(*)        AS blocked_requests,
       MIN(start_time) AS first_block
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= DATEADD(day, -7, CURRENT_TIMESTAMP())
  AND error_message ILIKE '%quota%'
GROUP BY user_name
ORDER BY blocked_requests DESC;
