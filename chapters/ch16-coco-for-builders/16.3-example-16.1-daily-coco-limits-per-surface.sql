-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 16 · Example 16.1: Daily CoCo limits per surface
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- Business users: no CoCo
ALTER USER store118_manager SET CORTEX_CODE_SNOWSIGHT_DAILY_EST_CREDIT_LIMIT_PER_USER = 0;
ALTER USER store118_manager SET CORTEX_CODE_CLI_DAILY_EST_CREDIT_LIMIT_PER_USER = 0;

-- Account default for everyone else
ALTER ACCOUNT SET CORTEX_CODE_SNOWSIGHT_DAILY_EST_CREDIT_LIMIT_PER_USER = <credits>;
ALTER ACCOUNT SET CORTEX_CODE_CLI_DAILY_EST_CREDIT_LIMIT_PER_USER = <credits>;
