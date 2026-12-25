-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 6 · Example 6.2: Run old and new side by side on live data
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE TABLE AI_DB.EVAL.ISSUE_CODE_V1_V2 AS
SELECT review_id, review_text,
       AI_DB.CONFIG.REVIEW_ISSUE_CODE(review_text)    AS v1,
       AI_DB.CONFIG.REVIEW_ISSUE_CODE_V2(review_text) AS v2
FROM RETAIL_DB.SILVER.REVIEWS_ENRICHED SAMPLE (500 ROWS);

SELECT COUNT(*)                         AS reviews,
       AVG(IFF(v1 = v2, 1, 0))          AS agreement,
       COUNT_IF(v1 = 'NONE' AND v2 <> 'NONE') AS newly_coded
FROM AI_DB.EVAL.ISSUE_CODE_V1_V2;
