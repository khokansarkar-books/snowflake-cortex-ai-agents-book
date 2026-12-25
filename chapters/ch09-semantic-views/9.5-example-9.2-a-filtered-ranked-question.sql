-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 9 · Example 9.2: A filtered, ranked question in SQL
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT *
FROM SEMANTIC_VIEW(
  AI_DB.SEMANTIC.RETAIL_SALES
  METRICS    (sales.net_sales, sales.gross_margin_pct)
  DIMENSIONS (products.category)
  WHERE stores.region = 'West'
)
ORDER BY net_sales DESC
LIMIT 10;
