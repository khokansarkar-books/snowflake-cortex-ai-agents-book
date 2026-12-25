-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 11 · Section 11.4 Grants and who sees what
-- Listing as printed in the book. See ERRATA.md for any corrections.

GRANT USAGE ON AGENT AI_DB.AGENTS.SALES_AGENT TO ROLE STORE_MANAGER;
GRANT USAGE ON AGENT AI_DB.AGENTS.SALES_AGENT TO ROLE REGIONAL_MANAGER;
