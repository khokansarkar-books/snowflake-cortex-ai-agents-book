-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 3 · Section 3.5 Keep model choices in config
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE TABLE IF NOT EXISTS AI_DB.CONFIG.MODEL_CHOICE (
  use_case      STRING  NOT NULL,
  environment   STRING  NOT NULL,   -- DEV, TEST, PROD
  model_name    STRING  NOT NULL,
  approved_by   STRING,
  approved_on   DATE,
  eval_run_id   STRING,             -- link to AI_DB.EVAL results
  PRIMARY KEY (use_case, environment)
);
