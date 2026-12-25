-- Snowflake Cortex AI & Agents · Lab for Chapter 10: Natural-language analytics
-- Listings: Example 10.2 here. Example 10.1 calls the sales agent, which is built in
-- Chapter 11, so it runs at the end of ch11_cortex_agent.sql.
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- Example 10.2: Score by question type. Setup loaded a sample run of 50 questions.
-- Expect trend questions first, at 0.70 against a bar of 0.85: that is where to add
-- verified queries. The other three question types pass.
-- @check rows=4
SELECT question_type,
       COUNT(*)                                  AS questions,
       AVG(IFF(answer_correct, 1, 0))            AS accuracy,
       MAX(bar)                                  AS bar,
       AVG(IFF(answer_correct, 1, 0)) >= MAX(bar) AS passes
FROM AI_DB.EVAL.SALES_AGENT_RESULTS r
JOIN AI_DB.EVAL.QUESTION_TYPE_BARS b USING (question_type)
WHERE run_id = 'run-2026-12-20'
GROUP BY question_type
ORDER BY accuracy;
