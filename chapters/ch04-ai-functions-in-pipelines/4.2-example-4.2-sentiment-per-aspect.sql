-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 4 · Example 4.2: Sentiment per aspect
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT r.review_id,
       a.value:name::STRING      AS aspect,
       a.value:sentiment::STRING AS sentiment
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED r,
     LATERAL FLATTEN(input => AI_SENTIMENT(r.review_text,
                       ['delivery', 'price', 'staff']):categories) a
WHERE r.review_date >= DATEADD(day, -7, CURRENT_DATE);
