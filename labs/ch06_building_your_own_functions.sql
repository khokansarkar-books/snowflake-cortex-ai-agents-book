-- Snowflake Cortex AI & Agents · Lab for Chapter 6: Building your own functions with AI Function Studio
-- Listings: 6.2, 6.3, Example 6.1, 6.4 (both), Example 6.2
--
-- Evaluation and optimisation experiments are marked @optional: they need the
-- AI Function Studio features to be available in your region and edition.
-- The lab also measures exact match with plain SQL, so later chapters always have a result.
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- 6.2 Create
CREATE OR REPLACE AI FUNCTION AI_DB.CONFIG.REVIEW_ISSUE_CODE(review_text VARCHAR)
  RETURNS VARCHAR
  AS $$
    SELECT AI_COMPLETE(
      model => '{{SMALL_MODEL}}',
      prompt => 'Map this customer review to one Meridian issue code: '
             || 'DEF (defect), WRG (wrong item), MSP (missing part), FIT (size or fit), '
             || 'LTD (late delivery), NONE. Reply with the code only. Review: ' || review_text,
      response_format => {'type': 'json', 'schema': {'type': 'object',
        'properties': {'code': {'type': 'string', 'enum': ['DEF','WRG','MSP','FIT','LTD','NONE']}},
        'required': ['code']}}
    ):code::VARCHAR
  $$;

GRANT USAGE ON FUNCTION AI_DB.CONFIG.REVIEW_ISSUE_CODE(VARCHAR) TO ROLE AI_PIPELINE_SVC;

-- @check rows=1
SELECT AI_DB.CONFIG.REVIEW_ISSUE_CODE('The TV arrived with a cracked screen.') AS code;

-- Example 6.1: Create the versioned dataset.
-- @optional
CREATE OR REPLACE DATASET AI_DB.EVAL.REVIEW_ISSUES_LABELLED;

-- @optional
ALTER DATASET AI_DB.EVAL.REVIEW_ISSUES_LABELLED
  ADD VERSION 'v1' FROM (
    SELECT review_text, expected_code
    FROM AI_DB.EVAL.REVIEW_ISSUES_LABELS_RAW
    WHERE reviewed_by IS NOT NULL       -- only rows an expert has checked
  );

-- 6.3 Evaluate
-- @optional
CREATE OR REPLACE EXPERIMENT AI_DB.EVAL.ISSUE_CODE_EVAL
  TYPE = 'AI_FUNCTION_EVALUATION'
  FROM SPECIFICATION $$
query_text: "AI_DB.CONFIG.REVIEW_ISSUE_CODE(review_text)"
metrics:
  - name: exact_match
dataset:
  name: AI_DB.EVAL.REVIEW_ISSUES_LABELLED
  version: v1
  ground_truth: expected_code
evaluation:
  num_eval_runs: 3
$$;

-- @optional
EXECUTE EXPERIMENT AI_DB.EVAL.ISSUE_CODE_EVAL;

-- @optional
SHOW RUNS IN EXPERIMENT AI_DB.EVAL.ISSUE_CODE_EVAL;

-- The same measurement in plain SQL, kept for Chapter 20. ADDED (ERRATA.md, item 5).
CREATE TABLE IF NOT EXISTS AI_DB.EVAL.ISSUE_CODE_RUNS (
  run_date DATE, function_name STRING, items NUMBER, accuracy NUMBER(5, 4));

INSERT INTO AI_DB.EVAL.ISSUE_CODE_RUNS
SELECT CURRENT_DATE(), 'REVIEW_ISSUE_CODE', COUNT(*),
       AVG(IFF(AI_DB.CONFIG.REVIEW_ISSUE_CODE(review_text) = expected_code, 1, 0))
FROM AI_DB.EVAL.REVIEW_ISSUES_LABELS_RAW
WHERE reviewed_by IS NOT NULL;

-- 6.4 Optimise
-- @optional
CREATE OR REPLACE EXPERIMENT AI_DB.EVAL.ISSUE_CODE_OPT
  TYPE = 'AI_FUNCTION_OPTIMIZATION'
  FROM SPECIFICATION $$
function:
  function_name: "AI_DB.CONFIG.REVIEW_ISSUE_CODE(VARCHAR)"
metrics:
  - name: exact_match
dataset:
  name: AI_DB.EVAL.REVIEW_ISSUES_LABELLED
  version: v1
  column_mapping:
    argument_mapping:
      review_text: review_text
    ground_truth: expected_code
optimization:
  models:
    - {{SMALL_MODEL}}
    - {{MID_MODEL}}
  reflection_model: {{FRONTIER_MODEL}}
  strategy: balanced
  budget: light
$$;

-- @optional
EXECUTE EXPERIMENT AI_DB.EVAL.ISSUE_CODE_OPT;
-- @optional
SHOW RUN METRICS IN EXPERIMENT AI_DB.EVAL.ISSUE_CODE_OPT;

-- 6.4 Promote the winning run. Needs the run name from the output above,
-- so run it yourself in a worksheet:
-- @manual
CREATE OR REPLACE AI FUNCTION AI_DB.CONFIG.REVIEW_ISSUE_CODE_V2(review_text VARCHAR)
  RETURNS VARCHAR
  FROM EXPERIMENT AI_DB.EVAL.ISSUE_CODE_OPT
  RUN <winning run>;

-- Lab stand-in for _V2, so Example 6.2 and Chapter 7 run without an optimisation
-- run: the same instruction with code descriptions, on the mid-size model.
-- If you promoted a real run above, skip this statement (run_all.py --skip-standins).
-- @standin
CREATE OR REPLACE AI FUNCTION AI_DB.CONFIG.REVIEW_ISSUE_CODE_V2(review_text VARCHAR)
  RETURNS VARCHAR
  AS $$
    SELECT AI_COMPLETE(
      model => '{{MID_MODEL}}',
      prompt => 'You label customer reviews for Meridian Retail Group with one issue code.\n'
             || 'DEF = the product is faulty, broken or poorly made. '
             || 'WRG = the customer received a different item, colour or size than ordered. '
             || 'MSP = a part, accessory or item is missing. '
             || 'FIT = clothing or footwear size or fit is wrong. '
             || 'LTD = delivery was late. '
             || 'NONE = no product issue (praise, price or store comments).\n'
             || 'Review: ' || review_text,
      response_format => {'type': 'json', 'schema': {'type': 'object',
        'properties': {'code': {'type': 'string', 'enum': ['DEF','WRG','MSP','FIT','LTD','NONE']}},
        'required': ['code']}}
    ):code::VARCHAR
  $$;

-- Example 6.2: Run old and new side by side on live data.
-- (The sample has 40 reviews, so SAMPLE (500 ROWS) takes all of them.)
CREATE OR REPLACE TABLE AI_DB.EVAL.ISSUE_CODE_V1_V2 AS
SELECT review_id, review_text,
       AI_DB.CONFIG.REVIEW_ISSUE_CODE(review_text)    AS v1,
       AI_DB.CONFIG.REVIEW_ISSUE_CODE_V2(review_text) AS v2
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED SAMPLE (500 ROWS);

-- @check rows=1
SELECT COUNT(*)                         AS reviews,
       AVG(IFF(v1 = v2, 1, 0))          AS agreement,
       COUNT_IF(v1 = 'NONE' AND v2 <> 'NONE') AS newly_coded
FROM AI_DB.EVAL.ISSUE_CODE_V1_V2;

INSERT INTO AI_DB.EVAL.ISSUE_CODE_RUNS
SELECT CURRENT_DATE(), 'REVIEW_ISSUE_CODE_V2', COUNT(*),
       AVG(IFF(AI_DB.CONFIG.REVIEW_ISSUE_CODE_V2(review_text) = expected_code, 1, 0))
FROM AI_DB.EVAL.REVIEW_ISSUES_LABELS_RAW
WHERE reviewed_by IS NOT NULL;

-- @check rows>=2
SELECT * FROM AI_DB.EVAL.ISSUE_CODE_RUNS ORDER BY run_date, function_name;
