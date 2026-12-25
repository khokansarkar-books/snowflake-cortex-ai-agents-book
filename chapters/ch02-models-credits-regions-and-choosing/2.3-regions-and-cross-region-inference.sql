-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 2 · Section 2.3 Regions and cross-region inference
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- Off by default: only models in the account's own region
SHOW PARAMETERS LIKE 'CORTEX_ENABLED_CROSS_REGION' IN ACCOUNT;

-- Allow processing within the Asia-Pacific group of AWS regions
ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION = 'AWS_APJ';
