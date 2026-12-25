-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 3 · Example 3.2: Read the model choice from one function
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE FUNCTION AI_DB.CONFIG.MODEL_FOR(p_use_case STRING, p_env STRING)
  RETURNS STRING
  AS
  $$
    SELECT model_name
    FROM AI_DB.CONFIG.MODEL_CHOICE
    WHERE use_case = p_use_case AND environment = p_env
  $$;

SELECT AI_DB.CONFIG.MODEL_FOR('review_issue', 'PROD');
