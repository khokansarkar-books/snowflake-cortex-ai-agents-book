-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 6 · Example 6.1: Create the versioned dataset
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE DATASET AI_DB.EVAL.REVIEW_ISSUES_LABELLED;

ALTER DATASET AI_DB.EVAL.REVIEW_ISSUES_LABELLED
  ADD VERSION 'v1' FROM (
    SELECT review_text, expected_code
    FROM AI_DB.EVAL.REVIEW_ISSUES_LABELS_RAW
    WHERE reviewed_by IS NOT NULL       -- only rows an expert has checked
  );
