-- Snowflake Cortex AI & Agents · Lab for Chapter 2: Models, credits, regions and choosing a model
-- Listings: 2.1, Example 2.1, 2.3, 2.4, Example 2.2, Example 2.3
-- Model names come from labs/config.toml: {{SMALL_MODEL}} and {{MID_MODEL}}.
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- 2.1 The model catalog
-- @check rows>=1
SHOW CORTEX BASE MODELS IN DATABASE SNOWFLAKE;

-- Example 2.1: Price a backfill before you start it.
-- The sample has 40 reviews, so the book's SAMPLE (1000 ROWS) returns all of them.
-- @check rows=1
SELECT
  COUNT(*)                                                                AS sample_rows,
  AVG(AI_COUNT_TOKENS('ai_complete', '{{SMALL_MODEL}}', review_text))     AS avg_input_tokens,
  AVG(AI_COUNT_TOKENS('ai_complete', '{{SMALL_MODEL}}', review_text))
    * 2000000                                                             AS est_monthly_input_tokens
FROM (SELECT review_text
      FROM RETAIL_DB.BRONZE.REVIEWS_RAW SAMPLE (1000 ROWS));

-- 2.3 Regions and cross-region inference: look, do not change.
-- @optional
SHOW PARAMETERS LIKE 'CORTEX_ENABLED_CROSS_REGION' IN ACCOUNT;

-- Changing it affects the whole account, so it only runs with --admin.
-- Pick the region group that suits your account; AWS_APJ is Meridian's choice (AIDR-002).
-- @admin
ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION = 'AWS_APJ';

-- 2.4 Model RBAC. The book grants a named model to AI_DEV, a role the book never
-- creates (ERRATA.md, item 13); the lab grants the model from config.toml to
-- AI_PIPELINE_SVC. Run with --admin.
-- @admin
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-{{SMALL_MODEL_ROLE}}" TO ROLE AI_PIPELINE_SVC;

-- Example 2.2: See which models a role can call.
-- @optional
SHOW GRANTS TO ROLE AI_DEVELOPER;
-- @optional
SELECT "name" AS granted, "granted_on", "privilege"
FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()))
WHERE "name" ILIKE '%CORTEX-MODEL-ROLE%';

-- Example 2.3: Compare two models on a labelled sample.
-- @check rows=2
WITH runs AS (
  SELECT s.review_id, s.true_topic, m.model,
         AI_COMPLETE(
           model  => m.model,
           prompt => 'Classify this review as one of: delivery, product quality, price, '
                  || 'store experience, returns and refunds, other. '
                  || 'Reply with the category only.\n\n' || s.review_text) AS predicted
  FROM AI_DB.EVAL.REVIEW_TOPIC_SAMPLE s
  CROSS JOIN (SELECT column1 AS model
              FROM VALUES ('{{SMALL_MODEL}}'), ('{{MID_MODEL}}')) m
)
SELECT model,
       COUNT(*)                                               AS items,
       AVG(IFF(LOWER(TRIM(predicted)) = true_topic, 1, 0))    AS accuracy
FROM runs
GROUP BY model
ORDER BY accuracy DESC;
