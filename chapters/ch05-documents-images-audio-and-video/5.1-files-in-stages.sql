-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 5 · Section 5.1 Files in stages
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE STAGE IF NOT EXISTS RETAIL_DB.BRONZE.SUPPLIER_DOCS
  DIRECTORY = (ENABLE = TRUE)
  ENCRYPTION = (TYPE = 'SNOWFLAKE_SSE');
