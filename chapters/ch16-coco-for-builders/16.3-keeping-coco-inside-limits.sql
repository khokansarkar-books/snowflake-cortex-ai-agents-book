-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 16 · Section 16.3 Keeping CoCo inside limits
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE SESSION POLICY SECURITY_DB.POLICIES.AGENT_READ_ONLY
  AGENT_RESTRICTED_SESSION_SCOPE = 'SNOWFLAKE$DATA_READ';

ALTER USER analyst_jsmith SET SESSION POLICY SECURITY_DB.POLICIES.AGENT_READ_ONLY;
