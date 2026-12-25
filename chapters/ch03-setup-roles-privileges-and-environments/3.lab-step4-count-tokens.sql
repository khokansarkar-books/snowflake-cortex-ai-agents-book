-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 3 · Hands-on lab, step 4: Count tokens before a batch
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT AI_COUNT_TOKENS('ai_complete', '<model>', review_text) AS tokens
FROM RETAIL_DB.BRONZE.REVIEWS_RAW
LIMIT 100;
