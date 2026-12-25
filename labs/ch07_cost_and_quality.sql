-- Snowflake Cortex AI & Agents · Lab for Chapter 7: Cost and quality at scale
-- Listings: 7.1, Example 7.1, Example 7.2, 7.4, Example 7.3
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- 7.1 Cost per thousand items. Usage views lag by up to a few hours, so a new
-- account may show no rows yet; run it again tomorrow.
-- @optional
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

-- Example 7.1: Credits per 1,000 reviews.
-- @optional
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

-- Example 7.2 calls a stronger function the book does not print. ADDED (ERRATA.md, item 4):
-- the same prompt as _V2 on the frontier model from config.toml.
CREATE OR REPLACE AI FUNCTION AI_DB.CONFIG.REVIEW_ISSUE_CODE_STRONG(review_text VARCHAR)
  RETURNS VARCHAR
  AS $$
    SELECT AI_COMPLETE(
      model => '{{FRONTIER_MODEL}}',
      prompt => 'You label customer reviews for Meridian Retail Group with one issue code.\n'
             || 'DEF = the product is faulty, broken or poorly made. '
             || 'WRG = the customer received a different item, colour or size than ordered. '
             || 'MSP = a part, accessory or item is missing. '
             || 'FIT = clothing or footwear size or fit is wrong. '
             || 'LTD = delivery was late. '
             || 'NONE = no product issue (praise, price or store comments).\n'
             || 'Review: ' || review_text,
      response_format => {'type': 'json', 'schema': {'type': 'object',
        'properties': {'code': {'type': 'string', 'enum': ['DEF','WRG','MSP','FIT','LTD','NONE']}},
        'required': ['code']}}
    ):code::VARCHAR
  $$;

-- Example 7.2: The routing rule in SQL. The book filters on the last hour; the lab
-- data was loaded earlier, so the lab widens the window to 30 days.
-- @check rows>=1
SELECT
  review_id,
  issue_code_small,
  IFF(issue_code_small = 'NONE' AND sentiment_label = 'negative',
      AI_DB.CONFIG.REVIEW_ISSUE_CODE_STRONG(review_text),
      issue_code_small)                                   AS issue_code,
  issue_code_small = 'NONE' AND sentiment_label = 'negative' AS escalated
FROM (
  SELECT review_id, review_text, sentiment_label,
         AI_DB.CONFIG.REVIEW_ISSUE_CODE_V2(review_text) AS issue_code_small
  FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
  WHERE enriched_at >= DATEADD(day, -30, CURRENT_TIMESTAMP())
);

-- 7.4 Watching for drift
-- @check rows>=1
SELECT
  DATE_TRUNC('week', review_date)                                   AS wk,
  topic,
  COUNT(*)                                                          AS reviews,
  RATIO_TO_REPORT(COUNT(*)) OVER (PARTITION BY DATE_TRUNC('week', review_date)) AS share
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
GROUP BY 1, 2
ORDER BY 1, 2;

-- Example 7.3: Alert when "other" grows. It needs an email notification
-- integration named AI_OPS_EMAIL and a verified address, so it runs with --admin
-- and is left SUSPENDED. Resume it yourself once the integration exists.
-- @admin
CREATE OR REPLACE ALERT AI_DB.EVAL.REVIEW_OTHER_SHARE
  WAREHOUSE = AI_WH
  SCHEDULE  = 'USING CRON 0 7 * * MON Asia/Kolkata'
  IF (EXISTS (
        SELECT 1
        FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
        WHERE review_date >= DATEADD(day, -7, CURRENT_DATE)
        HAVING COUNT_IF(topic = 'other') / NULLIF(COUNT(*), 0) > 0.12))
  THEN
    CALL SYSTEM$SEND_EMAIL(
      'AI_OPS_EMAIL',
      'ai-ops@meridian.example',
      'Review tagging: "other" above 12% last week',
      'Compare recent reviews with the category list and descriptions.');

-- @manual
ALTER ALERT AI_DB.EVAL.REVIEW_OTHER_SHARE RESUME;
