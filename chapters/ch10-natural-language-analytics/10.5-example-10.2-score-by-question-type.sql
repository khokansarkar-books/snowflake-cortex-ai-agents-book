-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 10 · Example 10.2: Score by question type
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT question_type,
       COUNT(*)                                  AS questions,
       AVG(IFF(answer_correct, 1, 0))            AS accuracy,
       MAX(bar)                                  AS bar,
       AVG(IFF(answer_correct, 1, 0)) >= MAX(bar) AS passes
FROM AI_DB.EVAL.SALES_AGENT_RESULTS r
JOIN AI_DB.EVAL.QUESTION_TYPE_BARS b USING (question_type)
WHERE run_id = '<latest run>'
GROUP BY question_type
ORDER BY accuracy;
