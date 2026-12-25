-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 19 · Section 19.2 Per-user quotas
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- Standard tier: all business users
CALL AI_DB.CONFIG.AI_QUOTA_STANDARD!ADD_SHARED_RESOURCE('CORTEX AGENT');
CALL AI_DB.CONFIG.AI_QUOTA_STANDARD!ADD_SHARED_RESOURCE('SNOWFLAKE COWORK');
CALL AI_DB.CONFIG.AI_QUOTA_STANDARD!SET_PER_USER_LIMIT(<monthly credits>);
CALL AI_DB.CONFIG.AI_QUOTA_STANDARD!SET_QUOTA_USER_SCOPE(
  PARSE_JSON('{"applies_to": {"type": "ALL_USERS"}}'));
