-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 7 · Example 7.2: The routing rule in SQL
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT
  review_id,
  issue_code_small,
  IFF(issue_code_small = 'NONE' AND sentiment_label = 'negative',
      AI_DB.CONFIG.REVIEW_ISSUE_CODE_STRONG(review_text),
      issue_code_small)                                   AS issue_code,
  issue_code_small = 'NONE' AND sentiment_label = 'negative' AS escalated
FROM (
  SELECT review_id, review_text, sentiment_label,
         AI_DB.CONFIG.REVIEW_ISSUE_CODE_V2(review_text) AS issue_code_small
  FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
  WHERE enriched_at >= DATEADD(hour, -1, CURRENT_TIMESTAMP())
);
