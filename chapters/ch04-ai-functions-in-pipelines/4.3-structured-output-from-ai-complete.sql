-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 4 · Section 4.3 Structured output from AI_COMPLETE
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT
  review_id,
  AI_COMPLETE(
    model => (SELECT model_name FROM AI_DB.CONFIG.MODEL_CHOICE
              WHERE use_case = 'review_issue' AND environment = 'PROD'),
    prompt => PROMPT('Read this customer review and report any product issue. Review: {0}', review_text),
    response_format => {
      'type': 'json',
      'schema': {
        'type': 'object',
        'properties': {
          'has_issue':     {'type': 'boolean'},
          'issue_type':    {'type': 'string', 'enum': ['defect', 'wrong item', 'missing part', 'size or fit', 'none']},
          'summary_en':    {'type': 'string'}
        },
        'required': ['has_issue', 'issue_type', 'summary_en']
      }
    }
  ) AS issue
FROM RETAIL_DB.BRONZE.REVIEWS_RAW
LIMIT 100;
