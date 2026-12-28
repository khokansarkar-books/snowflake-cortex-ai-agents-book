-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 4 · Section 4.5 The incremental AI pipeline pattern
-- Listing as printed in the book. See ERRATA.md for any corrections.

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
