-- Snowflake Cortex AI & Agents · Lab for Chapter 16: CoCo for builders
-- Listings: 16.3, Example 16.1 (Example 16.2 is a skill file: chapters/ch16-coco-for-builders/)
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- Everything in this chapter changes users or the whole account, so it all runs
-- only with --admin. The policy and parameter names are as printed in the book.

-- 16.3 Restricted session scope. The lab attaches it to {{DEMO_USER}} (the book's analyst_jsmith).
-- @admin
USE ROLE ACCOUNTADMIN;
-- @admin
GRANT CREATE SESSION POLICY ON SCHEMA SECURITY_DB.POLICIES TO ROLE AI_PLATFORM_ADMIN;
-- @admin
USE ROLE AI_PLATFORM_ADMIN;
-- @admin
CREATE SESSION POLICY IF NOT EXISTS SECURITY_DB.POLICIES.AGENT_READ_ONLY
  AGENT_RESTRICTED_SESSION_SCOPE = 'SNOWFLAKE$DATA_READ';
-- @admin
USE ROLE ACCOUNTADMIN;
-- @admin
ALTER USER {{DEMO_USER}} SET SESSION POLICY SECURITY_DB.POLICIES.AGENT_READ_ONLY;

-- Example 16.1: Daily CoCo limits per surface.
-- @admin
ALTER USER {{DEMO_USER}} SET CORTEX_CODE_SNOWSIGHT_DAILY_EST_CREDIT_LIMIT_PER_USER = 0;
-- @admin
ALTER USER {{DEMO_USER}} SET CORTEX_CODE_CLI_DAILY_EST_CREDIT_LIMIT_PER_USER = 0;
-- @admin
ALTER ACCOUNT SET CORTEX_CODE_SNOWSIGHT_DAILY_EST_CREDIT_LIMIT_PER_USER = {{COCO_DAILY_CREDITS}};
-- @admin
ALTER ACCOUNT SET CORTEX_CODE_CLI_DAILY_EST_CREDIT_LIMIT_PER_USER = {{COCO_DAILY_CREDITS}};
