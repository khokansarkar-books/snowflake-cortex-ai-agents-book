-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 4 · Example 4.1: Describe confusing categories
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT
  review_id,
  AI_CLASSIFY(
    review_text,
    [ {'label': 'delivery',
       'description': 'late, missing or damaged on the way to the customer'},
      {'label': 'returns and refunds',
       'description': 'sending an item back, refund status or refund amount'},
      {'label': 'product quality',
       'description': 'defects, poor build, not as described'},
      {'label': 'other', 'description': 'anything else'} ],
    {'task_description': 'Classify the main complaint in a retail product review'}
  ):labels[0]::STRING AS topic
FROM RETAIL_DB.BRONZE.REVIEWS_RAW
LIMIT 100;
