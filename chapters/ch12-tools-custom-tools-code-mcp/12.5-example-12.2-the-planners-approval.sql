-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 12 · Example 12.2: The planner’s approval and the executing task
-- Listing as printed in the book. See ERRATA.md for any corrections.

-- Planner (role SUPPLY_PLANNER) approves one request
UPDATE AI_DB.AGENTS.REPLEN_REQUESTS
SET status = 'APPROVED', approved_by = CURRENT_USER(), approved_at = CURRENT_TIMESTAMP()
WHERE request_id = 4711 AND status = 'PENDING';

-- Service role REPLEN_EXECUTOR_SVC, never granted to agent users
CREATE OR REPLACE TASK AI_DB.AGENTS.EXECUTE_APPROVED_REPLENISHMENT
  WAREHOUSE = AI_WH
  SCHEDULE  = '15 MINUTE'
AS
  CALL AI_DB.AGENTS.SEND_APPROVED_TO_ERP();   -- creates ERP orders and Jira tickets, marks rows SENT
