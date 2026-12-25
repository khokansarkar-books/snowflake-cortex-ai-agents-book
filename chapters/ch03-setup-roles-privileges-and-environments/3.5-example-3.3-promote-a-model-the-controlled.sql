-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 3 · Example 3.3: Promote a model the controlled way
-- Listing as printed in the book. See ERRATA.md for any corrections.

USE ROLE AI_PLATFORM_ADMIN;
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-<MODEL>" TO ROLE AI_PIPELINE_SVC;

UPDATE AI_DB.CONFIG.MODEL_CHOICE
SET model_name  = '<model>',
    approved_by = CURRENT_USER(),
    approved_on = CURRENT_DATE(),
    eval_run_id = '<run id from AI_DB.EVAL>'
WHERE use_case = 'review_issue' AND environment = 'PROD';
