-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 6 · Section 6.4 Optimise
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE AI FUNCTION AI_DB.CONFIG.REVIEW_ISSUE_CODE_V2(review_text VARCHAR)
  RETURNS VARCHAR
  FROM EXPERIMENT AI_DB.EVAL.ISSUE_CODE_OPT
  RUN <winning run>;
