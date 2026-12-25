-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 15 · Example 15.1: Set default role and warehouse before a wave
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- One statement per user in the wave, generated from the HR roster
ALTER USER store118_manager SET
  DEFAULT_ROLE = STORE_MANAGER
  DEFAULT_WAREHOUSE = AI_WH
  DEFAULT_SECONDARY_ROLES = ();

SHOW USERS LIKE 'store%_manager';
