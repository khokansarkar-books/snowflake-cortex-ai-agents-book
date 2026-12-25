-- Snowflake Cortex AI & Agents · Lab for Chapter 20: Fine-tuning with Cortex Training
-- Listings: Example 20.1, Example 20.2
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- Example 20.1: Is fine-tuning even on the table? ISSUE_CODE_RUNS comes from Chapter 6.
-- @check rows=1
SELECT
  (SELECT COUNT(*) FROM AI_DB.EVAL.REVIEW_ISSUES_LABELS_RAW
   WHERE reviewed_by IS NOT NULL)                         AS expert_labels,
  (SELECT COUNT(*) FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
   WHERE enriched_at >= DATEADD(month, -1, CURRENT_DATE)) AS monthly_volume,
  (SELECT MAX(accuracy) FROM AI_DB.EVAL.ISSUE_CODE_RUNS
   WHERE run_date >= DATEADD(month, -1, CURRENT_DATE))    AS best_current_accuracy;

-- Example 20.2: Swap in a tuned model without touching callers.
-- Needs a model you trained with Cortex Training: put its name in place of the placeholder.
-- @manual
CREATE OR REPLACE AI FUNCTION AI_DB.CONFIG.REVIEW_ISSUE_CODE_V3(review_text VARCHAR)
  RETURNS VARCHAR
  AS $$
    SELECT AI_COMPLETE(
      model  => '<tuned model endpoint name>',
      prompt => 'Map this customer review to one Meridian issue code. Review: ' || review_text
    )::VARCHAR
  $$;
