-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 7 · Section 7.1 Cost per thousand items
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT
  DATE_TRUNC('day', start_time)          AS usage_day,
  function_name,
  model_name,
  SUM(tokens)                            AS tokens,
  SUM(token_credits)                     AS credits
FROM SNOWFLAKE.ACCOUNT_USAGE.CORTEX_AI_FUNCTIONS_USAGE_HISTORY
WHERE start_time >= DATEADD(day, -30, CURRENT_TIMESTAMP())
GROUP BY 1, 2, 3
ORDER BY usage_day, credits DESC;
