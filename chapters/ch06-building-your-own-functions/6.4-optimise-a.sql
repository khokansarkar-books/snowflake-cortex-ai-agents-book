-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 6 · Section 6.4 Optimise
-- Listing as printed in the book. See ERRATA.md for any corrections.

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
    - <small model>
    - <mid-size model>
  reflection_model: <frontier model>
  strategy: balanced
  budget: light
$$;

EXECUTE EXPERIMENT AI_DB.EVAL.ISSUE_CODE_OPT;
SHOW RUN METRICS IN EXPERIMENT AI_DB.EVAL.ISSUE_CODE_OPT;
