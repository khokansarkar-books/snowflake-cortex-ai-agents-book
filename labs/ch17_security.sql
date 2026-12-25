-- Snowflake Cortex AI & Agents · Lab for Chapter 17: Security: guardrails, identity and the AI Gateway
-- Listings: 17.2 (both), Example 17.1, 17.3, Example 17.2
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- 17.2 Cortex AI Guardrails. Account-wide: --admin only. Example 17.1's LOG mode
-- comes first here, as the book recommends; switch to BLOCK after two weeks.
-- @admin
USE ROLE ACCOUNTADMIN;
-- @admin
ALTER ACCOUNT SET AI_SETTINGS = $$
  guardrails:
    advanced_prompt_injection:
      - enabled: true
        mode: LOG
$$;
-- @admin
SHOW PARAMETERS LIKE 'AI_SETTINGS' IN ACCOUNT;
-- @admin
USE ROLE AI_PLATFORM_ADMIN;

-- Audit what they catch
-- @optional
SELECT start_time, user_name, role_name, guardrails_signal, guardrail_results
FROM SNOWFLAKE.ACCOUNT_USAGE.CORTEX_AI_GUARDRAILS_USAGE_HISTORY
WHERE guardrails_signal = TRUE
ORDER BY start_time DESC
LIMIT 100;

-- 17.3 Knowing when an agent is acting: masking policy on the sample CUSTOMERS table
CREATE OR REPLACE MASKING POLICY SECURITY_DB.POLICIES.MASK_CONTACT_FOR_AGENTS
  AS (val STRING) RETURNS STRING ->
  CASE
    WHEN SYS_CONTEXT('SNOWFLAKE$CURRENT', 'IS_AGENT_ACTIVATED') = 'TRUE' THEN '***'
    WHEN IS_ROLE_IN_SESSION('CONTACT_CENTRE') THEN val
    ELSE '***'
  END;

ALTER TABLE RETAIL_DB.GOLD.CUSTOMERS MODIFY COLUMN phone
  SET MASKING POLICY SECURITY_DB.POLICIES.MASK_CONTACT_FOR_AGENTS;
ALTER TABLE RETAIL_DB.GOLD.CUSTOMERS MODIFY COLUMN email
  SET MASKING POLICY SECURITY_DB.POLICIES.MASK_CONTACT_FOR_AGENTS;

-- You are not in CONTACT_CENTRE, so both columns show *** here
-- @check rows=5
SELECT customer_name, phone, email FROM RETAIL_DB.GOLD.CUSTOMERS LIMIT 5;

-- Example 17.2: A read-only ceiling for every business user (session policy part: --admin).
-- @admin
USE ROLE ACCOUNTADMIN;
-- @admin
GRANT CREATE SESSION POLICY ON SCHEMA SECURITY_DB.POLICIES TO ROLE AI_PLATFORM_ADMIN;
-- @admin
USE ROLE AI_PLATFORM_ADMIN;
-- @admin
CREATE OR REPLACE SESSION POLICY SECURITY_DB.POLICIES.AGENT_READ_ONLY
  AGENT_RESTRICTED_SESSION_SCOPE = 'SNOWFLAKE$DATA_READ'
  COMMENT = 'Agents act read-only for business users (AIDR-013, AIDR-015)';
-- @admin
USE ROLE ACCOUNTADMIN;
-- @admin
ALTER USER {{DEMO_USER}} SET SESSION POLICY SECURITY_DB.POLICIES.AGENT_READ_ONLY;
