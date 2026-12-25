-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 9 · Section 9.3 Level of detail, ranges and many-to-many
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- Composed from shared definitions (Preview)
CREATE OR REPLACE SEMANTIC VIEW RETAIL_DB.SEMANTIC.SV_STORE_SALES
  IMPORTS (
    RETAIL_DB.SEMANTIC.SV_STORES,
    RETAIL_DB.SEMANTIC.SV_SALES METRICS (sales.net_sales)
  );
