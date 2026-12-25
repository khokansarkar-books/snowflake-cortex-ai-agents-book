-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 4 · Section 4.2 Classify, score and filter
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT review_id, review_text
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
WHERE topic = 'product quality'
  AND review_date >= DATEADD(day, -7, CURRENT_DATE)
  AND AI_FILTER(PROMPT('Does this review describe a possible safety hazard? {0}', review_text));
