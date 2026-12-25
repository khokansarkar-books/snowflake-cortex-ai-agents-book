-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 2 · Example 2.1: Price a backfill before you start it
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT
  COUNT(*)                                                         AS sample_rows,
  AVG(AI_COUNT_TOKENS('ai_complete', '<model>', review_text))      AS avg_input_tokens,
  AVG(AI_COUNT_TOKENS('ai_complete', '<model>', review_text))
    * 2000000                                                      AS est_monthly_input_tokens
FROM (SELECT review_text
      FROM RETAIL_DB.BRONZE.REVIEWS_RAW SAMPLE (1000 ROWS));
