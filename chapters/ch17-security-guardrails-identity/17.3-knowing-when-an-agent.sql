-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 17 · Section 17.3 Knowing when an agent is acting
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE MASKING POLICY SECURITY_DB.POLICIES.MASK_CONTACT_FOR_AGENTS
  AS (val STRING) RETURNS STRING ->
  CASE
    WHEN SYS_CONTEXT('SNOWFLAKE$CURRENT', 'IS_AGENT_ACTIVATED') = 'TRUE' THEN '***'
    WHEN IS_ROLE_IN_SESSION('CONTACT_CENTRE') THEN val
    ELSE '***'
  END;
