-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 9 · Section 9.4 Verified queries
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- Added inside the CREATE SEMANTIC VIEW statement
AI_VERIFIED_QUERIES (
  vq_region_sales_last_month AS (
    QUESTION 'What were net sales by region last month?'
    ONBOARDING_QUESTION TRUE
    VERIFIED_BY '(owner = sales.analytics@meridian.example)'
    SQL 'SELECT region, SUM(net_line_amount) AS net_sales FROM ...'
  )
)
