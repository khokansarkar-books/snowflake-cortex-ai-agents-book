-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 2 · Example 2.3: Compare two models on a labelled sample
-- Listing as printed in the book. See ERRATA.md for any corrections.

WITH runs AS (
  SELECT s.review_id, s.true_topic, m.model,
         AI_COMPLETE(
           model  => m.model,
           prompt => 'Classify this review as one of: delivery, product quality, price, '
                  || 'store experience, returns and refunds, other. '
                  || 'Reply with the category only.\n\n' || s.review_text) AS predicted
  FROM AI_DB.EVAL.REVIEW_TOPIC_SAMPLE s
  CROSS JOIN (SELECT column1 AS model
              FROM VALUES ('<small model>'), ('<mid-size model>')) m
)
SELECT model,
       COUNT(*)                                               AS items,
       AVG(IFF(LOWER(TRIM(predicted)) = true_topic, 1, 0))    AS accuracy
FROM runs
GROUP BY model
ORDER BY accuracy DESC;
