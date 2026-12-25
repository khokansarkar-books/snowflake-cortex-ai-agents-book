-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 1 · Example 1.2: Three building blocks in one query
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT
  review_id,
  AI_SENTIMENT(review_text)                                        AS sentiment,
  AI_CLASSIFY(review_text,
    ['delivery', 'product quality', 'price', 'other']):labels[0]::STRING AS topic,
  AI_TRANSLATE(review_text, '', 'en')                              AS review_en
FROM RETAIL_DB.BRONZE.REVIEWS_RAW
LIMIT 10;
