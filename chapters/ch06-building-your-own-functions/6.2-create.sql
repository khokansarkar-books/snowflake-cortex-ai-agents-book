-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 6 · Section 6.2 Create
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE AI FUNCTION AI_DB.CONFIG.REVIEW_ISSUE_CODE(review_text VARCHAR)
  RETURNS VARCHAR
  AS $$
    SELECT AI_COMPLETE(
      model => '<small model>',
      prompt => 'Map this customer review to one Meridian issue code: '
             || 'DEF (defect), WRG (wrong item), MSP (missing part), FIT (size or fit), '
             || 'LTD (late delivery), NONE. Reply with the code only. Review: ' || review_text,
      response_format => {'type': 'json', 'schema': {'type': 'object',
        'properties': {'code': {'type': 'string', 'enum': ['DEF','WRG','MSP','FIT','LTD','NONE']}},
        'required': ['code']}}
    ):code::VARCHAR
  $$;

GRANT USAGE ON FUNCTION AI_DB.CONFIG.REVIEW_ISSUE_CODE(VARCHAR) TO ROLE AI_PIPELINE_SVC;
