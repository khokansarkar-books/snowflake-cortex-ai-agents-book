-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 19 · Example 19.2: Unit cost per use case, month by month
-- Listing as printed in the book. See ERRATA.md for any corrections.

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
