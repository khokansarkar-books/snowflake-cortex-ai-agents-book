-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 9 · Example 9.3: Prove the stock fix
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT SUM(quantity_on_hand) AS wrong_stock_oct
FROM RETAIL_DB.GOLD.FACT_STOCK_DAILY
WHERE snapshot_date BETWEEN '2026-10-01' AND '2026-10-31';

SELECT *
FROM SEMANTIC_VIEW(
  AI_DB.SEMANTIC.RETAIL_SALES
  METRICS (stock.stock_on_hand)
  WHERE stock.snapshot_date BETWEEN '2026-10-01' AND '2026-10-31'
);
