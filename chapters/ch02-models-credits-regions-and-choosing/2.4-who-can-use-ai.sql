-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 2 · Section 2.4 Who can use AI, and which models
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- One specific model
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-LLAMA3.1-70B" TO ROLE AI_DEVELOPER;

-- All current and future models
GRANT APPLICATION ROLE SNOWFLAKE."CORTEX-MODEL-ROLE-ALL" TO ROLE AI_PLATFORM_ADMIN;
