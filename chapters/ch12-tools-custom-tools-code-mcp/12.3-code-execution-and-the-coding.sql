-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 12 · Section 12.3 Code execution and the Coding Agent
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- Agents get a sandbox only when the spec includes code_execution
ALTER ACCOUNT SET CORTEX_AGENT_SANDBOX_DEFAULT_ON = FALSE;
