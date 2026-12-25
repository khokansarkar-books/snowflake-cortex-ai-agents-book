-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 7 · Section 7.4 Watching for drift
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- Share of each topic per week; a sudden jump deserves a look
SELECT
  DATE_TRUNC('week', review_date)                                   AS wk,
  topic,
  COUNT(*)                                                          AS reviews,
  RATIO_TO_REPORT(COUNT(*)) OVER (PARTITION BY DATE_TRUNC('week', review_date)) AS share
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
GROUP BY 1, 2
ORDER BY 1, 2;
