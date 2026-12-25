-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 7 · Example 7.3: Alert when “other” grows
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE ALERT AI_DB.EVAL.REVIEW_OTHER_SHARE
  WAREHOUSE = AI_WH
  SCHEDULE  = 'USING CRON 0 7 * * MON Asia/Kolkata'
  IF (EXISTS (
        SELECT 1
        FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED
        WHERE review_date >= DATEADD(day, -7, CURRENT_DATE)
        HAVING COUNT_IF(topic = 'other') / NULLIF(COUNT(*), 0) > 0.12))
  THEN
    CALL SYSTEM$SEND_EMAIL(
      'AI_OPS_EMAIL',
      'ai-ops@meridian.example',
      'Review tagging: "other" above 12% last week',
      'Compare recent reviews with the category list and descriptions.');

ALTER ALERT AI_DB.EVAL.REVIEW_OTHER_SHARE RESUME;
