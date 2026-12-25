-- Snowflake Cortex AI & Agents · Lab for Chapter 4: AI Functions in pipelines
-- Listings: 4.5 (built first, because the other queries read its output), 4.2,
-- Example 4.1, Example 4.2, 4.3, 4.4, Example 4.3, Example 4.4
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- 4.5 The incremental AI pipeline pattern — CORRECTED (see ERRATA.md, items 1 and 2).
--  * CURRENT_TIMESTAMP() is not allowed in the SELECT list of an INCREMENTAL
--    dynamic table, so enriched_at uses METADATA$ROW_LAST_COMMIT_TIME: the time
--    the review row was committed. ch00_setup.sql created REVIEWS_RAW with
--    ROW_TIMESTAMP = TRUE, which this column needs.
--  * sentiment_label is added: later queries (4.4, 7.2) filter on it.
CREATE OR REPLACE DYNAMIC TABLE RETAIL_DB.SILVER.REVIEWS_ENRICHED
  TARGET_LAG = '1 hour'
  WAREHOUSE = AI_WH
  REFRESH_MODE = INCREMENTAL
AS
SELECT
  r.review_id,
  r.store_id,
  r.product_id,
  r.review_date,
  r.review_text,
  AI_CLASSIFY(r.review_text,
    ['delivery', 'product quality', 'price', 'store experience', 'returns and refunds', 'other']
  ):labels[0]::STRING                                    AS topic,
  AI_SENTIMENT(r.review_text)                            AS sentiment,
  sentiment:categories[0]:sentiment::STRING              AS sentiment_label,
  AI_TRANSLATE(r.review_text, '', 'en')                  AS review_text_en,
  'ai_classify+ai_sentiment+ai_translate'                AS ai_method,
  r.METADATA$ROW_LAST_COMMIT_TIME                        AS enriched_at
FROM RETAIL_DB.BRONZE.REVIEWS_RAW r;

ALTER DYNAMIC TABLE RETAIL_DB.SILVER.REVIEWS_ENRICHED REFRESH;

-- Check the refresh mode really is incremental
-- @optional
SHOW DYNAMIC TABLES LIKE 'REVIEWS_ENRICHED' IN SCHEMA RETAIL_DB.SILVER;

-- @check rows=40
SELECT review_id, topic, sentiment_label, LEFT(review_text_en, 60) AS review_start
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED;

-- 4.2 Classify, score and filter
-- @check rows=40
SELECT
  review_id,
  AI_CLASSIFY(
    review_text,
    ['delivery', 'product quality', 'price', 'store experience', 'returns and refunds', 'other']
  ):labels[0]::STRING                AS topic,
  AI_SENTIMENT(review_text)          AS sentiment
FROM RETAIL_DB.BRONZE.REVIEWS_RAW
LIMIT 100;

-- 4.2 AI_FILTER on rows already narrowed by cheap filters
SELECT review_id, review_text
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
WHERE topic = 'product quality'
  AND review_date >= DATEADD(day, -7, CURRENT_DATE)
  AND AI_FILTER(PROMPT('Does this review describe a possible safety hazard? {0}', review_text));

-- Example 4.1: Describe confusing categories.
-- @check rows=40
SELECT
  review_id,
  AI_CLASSIFY(
    review_text,
    [ {'label': 'delivery',
       'description': 'late, missing or damaged on the way to the customer'},
      {'label': 'returns and refunds',
       'description': 'sending an item back, refund status or refund amount'},
      {'label': 'product quality',
       'description': 'defects, poor build, not as described'},
      {'label': 'other', 'description': 'anything else'} ],
    {'task_description': 'Classify the main complaint in a retail product review'}
  ):labels[0]::STRING AS topic
FROM RETAIL_DB.BRONZE.REVIEWS_RAW
LIMIT 100;

-- Example 4.2: Sentiment per aspect.
-- @check rows>=1
SELECT r.review_id,
       a.value:name::STRING      AS aspect,
       a.value:sentiment::STRING AS sentiment
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED r,
     LATERAL FLATTEN(input => AI_SENTIMENT(r.review_text,
                       ['delivery', 'price', 'staff']):categories) a
WHERE r.review_date >= DATEADD(day, -7, CURRENT_DATE);

-- 4.3 Structured output from AI_COMPLETE
-- @check rows=40
SELECT
  review_id,
  AI_COMPLETE(
    model => (SELECT model_name FROM AI_DB.CONFIG.MODEL_CHOICE
              WHERE use_case = 'review_issue' AND environment = 'PROD'),
    prompt => PROMPT('Read this customer review and report any product issue. Review: {0}', review_text),
    response_format => {
      'type': 'json',
      'schema': {
        'type': 'object',
        'properties': {
          'has_issue':     {'type': 'boolean'},
          'issue_type':    {'type': 'string', 'enum': ['defect', 'wrong item', 'missing part', 'size or fit', 'none']},
          'summary_en':    {'type': 'string'}
        },
        'required': ['has_issue', 'issue_type', 'summary_en']
      }
    }
  ) AS issue
FROM RETAIL_DB.BRONZE.REVIEWS_RAW
LIMIT 100;

-- 4.4 Answers across many rows
-- @check rows>=1
SELECT
  store_id,
  AI_AGG(review_text, 'List the three most common complaints, each with an example, in English.') AS top_complaints
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
WHERE sentiment_label = 'negative'
  AND review_date >= DATEADD(day, -30, CURRENT_DATE)
GROUP BY store_id;

-- Example 4.3: Match complaints to known defects with AI_FILTER in a join.
-- Expect the pressure cooker, mixer grinder and power bank reviews to match.
SELECT r.review_id, d.defect_id, d.product_id
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED r
JOIN RETAIL_DB.GOLD.OPEN_DEFECTS d
  ON r.product_id = d.product_id                       -- cheap join key first
WHERE r.review_date >= DATEADD(day, -7, CURRENT_DATE)
  AND r.topic = 'product quality'
  AND AI_FILTER(PROMPT('Does this review: {0} describe this defect: {1}?',
                       r.review_text, d.defect_description));

-- Example 4.4: A weekly digest table instead of a live call.
CREATE OR REPLACE TABLE RETAIL_DB.GOLD.STORE_REVIEW_DIGEST AS
SELECT store_id,
       DATE_TRUNC('week', review_date)        AS week_start,
       COUNT(*)                               AS reviews,
       AI_SUMMARIZE_AGG(review_text_en)       AS digest
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
WHERE review_date >= DATEADD(day, -7, CURRENT_DATE)
GROUP BY store_id, DATE_TRUNC('week', review_date);

-- @check rows>=1
SELECT * FROM RETAIL_DB.GOLD.STORE_REVIEW_DIGEST ORDER BY store_id;
