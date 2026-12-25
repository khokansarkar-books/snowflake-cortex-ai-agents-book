-- Snowflake Cortex AI & Agents · Lab for Chapter 19: Cost governance
-- Listings: 19.2, Example 19.1, Example 19.2
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- 19.2 Per-user quotas. The book prints the calls on an existing quota object but not
-- the CREATE statement, which needs ACCOUNTADMIN and was still changing in December
-- 2026. Create AI_DB.CONFIG.AI_QUOTA_STANDARD from the current reference, then run:
-- @manual
-- Standard tier: all business users
CALL AI_DB.CONFIG.AI_QUOTA_STANDARD!ADD_SHARED_RESOURCE('CORTEX AGENT');
-- @manual
CALL AI_DB.CONFIG.AI_QUOTA_STANDARD!ADD_SHARED_RESOURCE('SNOWFLAKE COWORK');
-- @manual
CALL AI_DB.CONFIG.AI_QUOTA_STANDARD!SET_PER_USER_LIMIT(<monthly credits>);
-- @manual
CALL AI_DB.CONFIG.AI_QUOTA_STANDARD!SET_QUOTA_USER_SCOPE(
  PARSE_JSON('{"applies_to": {"type": "ALL_USERS"}}'));

-- Example 19.1: Who hit their quota this week?
-- @optional
SELECT user_name,
       COUNT(*)        AS blocked_requests,
       MIN(start_time) AS first_block
FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= DATEADD(day, -7, CURRENT_TIMESTAMP())
  AND error_message ILIKE '%quota%'
GROUP BY user_name
ORDER BY blocked_requests DESC;

-- Example 19.2: Unit cost per use case, month by month. INVOICES_EXTRACTED comes from Chapter 5.
-- Credits appear after the usage views catch up (up to a few hours).
-- @optional
WITH ai AS (
  SELECT DATE_TRUNC('month', start_time) AS month, SUM(token_credits) AS credits
  FROM SNOWFLAKE.ACCOUNT_USAGE.CORTEX_AI_FUNCTIONS_USAGE_HISTORY
  WHERE function_name = 'AI_EXTRACT'
  GROUP BY 1
),
vol AS (
  SELECT DATE_TRUNC('month', extracted_at)    AS month,
         COUNT(*)                             AS invoices,
         COUNT_IF(passed_all_checks)          AS straight_through
  FROM RETAIL_DB.SILVER.INVOICES_EXTRACTED
  GROUP BY 1
)
SELECT month, credits, invoices,
       credits / NULLIF(invoices, 0)          AS credits_per_invoice,
       credits / NULLIF(straight_through, 0)  AS credits_per_straight_through_invoice
FROM ai JOIN vol USING (month)
ORDER BY month;
