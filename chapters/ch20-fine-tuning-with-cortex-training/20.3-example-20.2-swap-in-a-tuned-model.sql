-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 20 · Example 20.2: Swap in a tuned model without touching callers
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE AI FUNCTION AI_DB.CONFIG.REVIEW_ISSUE_CODE_V3(review_text VARCHAR)
  RETURNS VARCHAR
  AS $$
    SELECT AI_COMPLETE(
      model  => '<tuned model endpoint name>',
      prompt => 'Map this customer review to one Meridian issue code. Review: ' || review_text
    )::VARCHAR
  $$;
