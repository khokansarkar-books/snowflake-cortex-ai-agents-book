-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 20 · Example 20.1: Is fine-tuning even on the table?
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT
  (SELECT COUNT(*) FROM AI_DB.EVAL.REVIEW_ISSUES_LABELS_RAW
   WHERE reviewed_by IS NOT NULL)                         AS expert_labels,
  (SELECT COUNT(*) FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
   WHERE enriched_at >= DATEADD(month, -1, CURRENT_DATE)) AS monthly_volume,
  (SELECT MAX(accuracy) FROM AI_DB.EVAL.ISSUE_CODE_RUNS
   WHERE run_date >= DATEADD(month, -1, CURRENT_DATE))    AS best_current_accuracy;
