-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 12 · Section 12.5 Actions need approval
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE PROCEDURE AI_DB.AGENTS.PROPOSE_REPLENISHMENT(
  store_id NUMBER, product_id NUMBER, quantity NUMBER, reason STRING)
RETURNS STRING
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
BEGIN
  IF (quantity <= 0 OR quantity > 5000) THEN
    RETURN 'Rejected: quantity must be between 1 and 5000.';
  END IF;
  INSERT INTO AI_DB.AGENTS.REPLEN_REQUESTS
    (store_id, product_id, quantity, reason, requested_by, status, created_at)
  VALUES (:store_id, :product_id, :quantity, :reason, CURRENT_USER(), 'PENDING', CURRENT_TIMESTAMP());
  RETURN 'Proposal recorded as PENDING. A planner must approve it before any order is placed.';
END;
$$;
