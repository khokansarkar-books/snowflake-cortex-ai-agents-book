-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 3 · Section 3.3 Model access by role
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- Sandbox: everything, including future models
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-ALL" TO ROLE AI_DEVELOPER;

-- Production pipelines: named models only
-- Replace <model> with the exact model names your evaluation approved
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-<model>" TO ROLE AI_PIPELINE_SVC;
