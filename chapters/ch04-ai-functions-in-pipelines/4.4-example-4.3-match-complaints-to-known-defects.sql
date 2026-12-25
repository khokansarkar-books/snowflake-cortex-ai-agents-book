-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 4 · Example 4.3: Match complaints to known defects with AI_FILTER in a join
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT r.review_id, d.defect_id, d.product_id
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED r
JOIN RETAIL_DB.GOLD.OPEN_DEFECTS d
  ON r.product_id = d.product_id                       -- cheap join key first
WHERE r.review_date >= DATEADD(day, -7, CURRENT_DATE)
  AND r.topic = 'product quality'
  AND AI_FILTER(PROMPT('Does this review: {0} describe this defect: {1}?',
                       r.review_text, d.defect_description));
