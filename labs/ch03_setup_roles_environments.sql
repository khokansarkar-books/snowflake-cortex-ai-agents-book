-- Snowflake Cortex AI & Agents · Lab for Chapter 3: Setup — roles, privileges and environments
-- Listings: 3.2, Example 3.1, 3.3, 3.4, 3.5, Example 3.2, Example 3.3, hands-on lab steps 1-5
--
-- ch00_setup.sql already created the roles, databases, warehouse and MODEL_CHOICE
-- table from Sections 3.1, 3.4 and 3.5. This lab runs the rest.
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- Example 3.1: Find current AI users before you revoke from PUBLIC.
-- @optional
SELECT user_name, role_name,
       COUNT(*)        AS ai_queries,
       MAX(start_time) AS last_used
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= DATEADD(day, -90, CURRENT_TIMESTAMP())
  AND REGEXP_LIKE(query_text, '.*(AI_[A-Z_]+|SNOWFLAKE\\.CORTEX\\.[A-Z_]+)\\s*\\(.*', 'is')
GROUP BY user_name, role_name
ORDER BY ai_queries DESC;

-- 3.2 Take Cortex away from PUBLIC. This changes access for EVERY user in the
-- account, so it only runs with --admin. Read Example 3.1's result first.
-- @admin
REVOKE USE AI FUNCTIONS ON ACCOUNT FROM ROLE PUBLIC;
-- @admin
REVOKE DATABASE ROLE SNOWFLAKE.CORTEX_USER FROM ROLE PUBLIC;

-- 3.3 Production pipelines get named models only (the sandbox grant of
-- CORTEX-MODEL-ROLE-ALL to AI_DEVELOPER ran in ch00_setup.sql).
-- @admin
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-{{SMALL_MODEL_ROLE}}" TO ROLE AI_PIPELINE_SVC;

-- 3.5 The model choices seeded by setup
-- @check rows>=2
SELECT * FROM AI_DB.CONFIG.MODEL_CHOICE ORDER BY use_case, environment;

-- Example 3.2: Read the model choice from one function.
CREATE OR REPLACE FUNCTION AI_DB.CONFIG.MODEL_FOR(p_use_case STRING, p_env STRING)
  RETURNS STRING
  AS
  $$
    SELECT model_name
    FROM AI_DB.CONFIG.MODEL_CHOICE
    WHERE use_case = p_use_case AND environment = p_env
  $$;

-- @check rows=1
SELECT AI_DB.CONFIG.MODEL_FOR('review_issue', 'PROD');

-- Example 3.3: Promote a model the controlled way.
-- The grant needs ACCOUNTADMIN in a fresh account, so it runs with --admin;
-- the config update runs either way.
-- @admin
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-{{SMALL_MODEL_ROLE}}" TO ROLE AI_PIPELINE_SVC;

UPDATE AI_DB.CONFIG.MODEL_CHOICE
SET model_name  = '{{SMALL_MODEL}}',
    approved_by = CURRENT_USER(),
    approved_on = CURRENT_DATE(),
    eval_run_id = 'lab-ch03'
WHERE use_case = 'review_issue' AND environment = 'PROD';

-- Hands-on lab, step 1: Check access as a developer.
USE ROLE AI_DEVELOPER;
-- @check rows>=1
SHOW CORTEX BASE MODELS IN DATABASE SNOWFLAKE;

-- Step 2: Make a call.
-- @check rows=1
SELECT AI_COMPLETE('{{SMALL_MODEL}}', 'In one sentence, what is a semantic view in Snowflake?') AS answer;

-- Step 3 (prove the denial) needs a role without Cortex access. After you run the
-- --admin steps above, try Step 2 as PUBLIC in a worksheet: it should fail.

-- Step 4: Count tokens before a batch.
-- @check rows>=1
SELECT AI_COUNT_TOKENS('ai_complete', '{{SMALL_MODEL}}', review_text) AS tokens
FROM RETAIL_DB.BRONZE.REVIEWS_RAW
LIMIT 100;

-- Step 5: Record the model choice for review_tagging in DEV.
USE ROLE AI_PLATFORM_ADMIN;
MERGE INTO AI_DB.CONFIG.MODEL_CHOICE t
USING (SELECT 'review_tagging' AS use_case, 'DEV' AS environment, '{{SMALL_MODEL}}' AS model_name) s
ON t.use_case = s.use_case AND t.environment = s.environment
WHEN MATCHED THEN UPDATE SET model_name = s.model_name, approved_by = CURRENT_USER(), approved_on = CURRENT_DATE()
WHEN NOT MATCHED THEN INSERT (use_case, environment, model_name, approved_by, approved_on)
  VALUES (s.use_case, s.environment, s.model_name, CURRENT_USER(), CURRENT_DATE());
