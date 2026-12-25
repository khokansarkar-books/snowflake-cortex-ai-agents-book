-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 7 · Example 7.1: Credits per 1,000 reviews
-- Listing as printed in the book. See ERRATA.md for any corrections.

WITH credits AS (
  SELECT DATE_TRUNC('day', start_time) AS usage_day, SUM(token_credits) AS credits
  FROM SNOWFLAKE.ACCOUNT_USAGE.CORTEX_AI_FUNCTIONS_USAGE_HISTORY
  WHERE start_time >= DATEADD(day, -30, CURRENT_TIMESTAMP())
    AND function_name IN ('AI_CLASSIFY', 'AI_SENTIMENT', 'AI_TRANSLATE')
  GROUP BY 1
),
items AS (
  SELECT DATE_TRUNC('day', enriched_at) AS usage_day, COUNT(*) AS reviews
  FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
  GROUP BY 1
)
SELECT c.usage_day, c.credits, i.reviews,
       ROUND(c.credits / NULLIF(i.reviews, 0) * 1000, 4) AS credits_per_1000
FROM credits c
JOIN items i USING (usage_day)
ORDER BY c.usage_day;
