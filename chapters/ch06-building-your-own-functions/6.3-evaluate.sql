-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 6 · Section 6.3 Evaluate
-- Listing as printed in the book. See ERRATA.md for any corrections.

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

EXECUTE EXPERIMENT AI_DB.EVAL.ISSUE_CODE_EVAL;

SHOW RUNS IN EXPERIMENT AI_DB.EVAL.ISSUE_CODE_EVAL;
