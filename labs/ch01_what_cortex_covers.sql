-- Snowflake Cortex AI & Agents · Lab for Chapter 1: What Cortex covers in 2026
-- Listings: Example 1.1, Example 1.2
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- Example 1.1: Find old names in your own code.
-- Account usage can lag by up to 45 minutes; an empty result in a new account is normal.
-- @optional
SELECT user_name, role_name, start_time, LEFT(query_text, 120) AS query_start
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= DATEADD(day, -30, CURRENT_TIMESTAMP())
  AND (   query_text ILIKE '%SNOWFLAKE.CORTEX.COMPLETE(%'
       OR query_text ILIKE '%SNOWFLAKE.CORTEX.SUMMARIZE(%'
       OR query_text ILIKE '%CORTEX_MODELS_ALLOWLIST%')
ORDER BY start_time DESC;

-- Example 1.2: Three building blocks in one query.
-- @check rows=10
SELECT
  review_id,
  AI_SENTIMENT(review_text)                                        AS sentiment,
  AI_CLASSIFY(review_text,
    ['delivery', 'product quality', 'price', 'other']):labels[0]::STRING AS topic,
  AI_TRANSLATE(review_text, '', 'en')                              AS review_en
FROM RETAIL_DB.BRONZE.REVIEWS_RAW
LIMIT 10;
