-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 4 · Example 4.4: A weekly digest table instead of a live call
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE TABLE RETAIL_DB.GOLD.STORE_REVIEW_DIGEST AS
SELECT store_id,
       DATE_TRUNC('week', review_date)        AS week_start,
       COUNT(*)                               AS reviews,
       AI_SUMMARIZE_AGG(review_text_en)       AS digest
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
WHERE review_date >= DATEADD(day, -7, CURRENT_DATE)
GROUP BY store_id, DATE_TRUNC('week', review_date);
