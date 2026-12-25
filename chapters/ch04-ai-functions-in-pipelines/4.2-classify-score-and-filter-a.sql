-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 4 · Section 4.2 Classify, score and filter
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT
  review_id,
  AI_CLASSIFY(
    review_text,
    ['delivery', 'product quality', 'price', 'store experience', 'returns and refunds', 'other']
  ):labels[0]::STRING                AS topic,
  AI_SENTIMENT(review_text)          AS sentiment
FROM RETAIL_DB.BRONZE.REVIEWS_RAW
LIMIT 100;
