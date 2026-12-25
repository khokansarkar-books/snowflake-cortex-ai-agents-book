-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 12 · Example 12.1: The procedure behind OrderLookup
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE PROCEDURE AI_DB.AGENTS.LOOKUP_ORDER(order_number STRING)
RETURNS VARIANT
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
  result VARIANT;
BEGIN
  IF (NOT REGEXP_LIKE(order_number, 'MR-[0-9]{4}-[0-9]{7}')) THEN
    RETURN OBJECT_CONSTRUCT('error', 'Order numbers look like MR-2026-0012345.');
  END IF;
  SELECT OBJECT_CONSTRUCT(
           'status', status, 'delivery_date', delivery_date,
           'items', item_count, 'return_eligible_until', return_eligible_until)
    INTO :result
  FROM RETAIL_DB.GOLD.ORDERS
  WHERE order_id = :order_number;
  RETURN COALESCE(result, OBJECT_CONSTRUCT('error', 'No order found with that number.'));
END;
$$;
