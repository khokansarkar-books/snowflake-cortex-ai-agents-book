-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 9 · Section 9.5 Querying a semantic view directly
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT * FROM SEMANTIC_VIEW(
  AI_DB.SEMANTIC.RETAIL_SALES
  METRICS (sales.net_sales, sales.gross_margin_pct)
  DIMENSIONS (stores.region, sales.sale_month)
)
WHERE sale_month >= '2026-04-01';
