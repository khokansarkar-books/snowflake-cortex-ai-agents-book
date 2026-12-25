-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 4 · Section 4.4 Answers across many rows
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT
  store_id,
  AI_AGG(review_text, 'List the three most common complaints, each with an example, in English.') AS top_complaints
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
WHERE sentiment_label = 'negative'
  AND review_date >= DATEADD(day, -30, CURRENT_DATE)
GROUP BY store_id;
