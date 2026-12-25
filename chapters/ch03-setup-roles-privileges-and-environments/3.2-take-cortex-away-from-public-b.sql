-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 3 · Section 3.2 Take Cortex away from PUBLIC
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- 6. Consumers: agents and CoWork only
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_AGENT_USER TO ROLE AI_CONSUMER;
-- If agents use Cortex Analyst tools, check whether SNOWFLAKE.CORTEX_ANALYST_USER is also required

-- Block CoCo for consumer users, one surface at a time
ALTER USER <consumer_user> SET CORTEX_CODE_SNOWSIGHT_DAILY_EST_CREDIT_LIMIT_PER_USER = 0;
ALTER USER <consumer_user> SET CORTEX_CODE_CLI_DAILY_EST_CREDIT_LIMIT_PER_USER = 0;
