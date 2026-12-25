-- Snowflake Cortex AI & Agents · Lab for Chapter 12: Tools — custom tools, code, MCP and actions
-- Listings: Example 12.1, 12.2 (in the support agent), 12.3, 12.5, Example 12.2
-- 12.4 (MCP connector to Jira) needs your own Jira and an OAuth integration: not run here.
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- Example 12.1: The procedure behind OrderLookup.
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

-- @check rows=1
CALL AI_DB.AGENTS.LOOKUP_ORDER('MR-2026-0012345');
-- @check rows=1
CALL AI_DB.AGENTS.LOOKUP_ORDER('12345');

-- 12.2 Custom tools: the OrderLookup tool, in a support agent with a policy search tool.
-- The book prints the tool block only; the rest of the specification follows
-- Appendix B.2. ADDED (ERRATA.md, item 10). Chapter 13's app calls this agent.
CREATE OR REPLACE AGENT AI_DB.AGENTS.SUPPORT_AGENT
  COMMENT = 'Answers store and contact-centre staff from policy documents and order lookups'
  PROFILE = '{"display_name": "Meridian Support Assistant"}'
  FROM SPECIFICATION
$$
models:
  orchestration: auto

orchestration:
  budget:
    seconds: 45
    tokens: 24000

instructions:
  response: >
    Answer only from retrieved passages and tool results. Cite the source
    document for every policy statement. If the sources do not answer the
    question, say so and suggest escalation.
  orchestration: >
    Use PolicySearch for returns, warranty and delivery policy questions.
    Use OrderLookup only when the user gives an order number.

tools:
  - tool_spec:
      type: "cortex_search"
      name: "PolicySearch"
      description: "Meridian returns, warranty and delivery policies for India."

  - tool_spec:
      type: "generic"
      name: "OrderLookup"
      description: >
        Looks up one customer order by order number and returns status,
        items, delivery date and return eligibility. Use when staff give
        an order number.
      input_schema:
        type: object
        properties:
          order_number:
            type: string
            description: "Meridian order number, for example MR-2026-0012345"
        required: [order_number]


tool_resources:
  PolicySearch:
    search_service: "AI_DB.SEARCH.POLICY_SEARCH"
    max_results: "5"

  OrderLookup:
    type: "procedure"
    identifier: "AI_DB.AGENTS.LOOKUP_ORDER"
    execution_environment:
      type: "warehouse"
      warehouse: "AI_WH"
      query_timeout: 30
$$;

-- @check rows=1
SELECT SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
  'AI_DB.AGENTS.SUPPORT_AGENT',
  '{"messages": [{"role": "user", "content": [{"type": "text",
     "text": "What is the status of order MR-2026-0012345, and can the customer still return it?"}]}]}'
) AS answer;

-- 12.3 Sandbox by default. This changes every agent in the account: --admin only.
-- @admin
ALTER ACCOUNT SET CORTEX_AGENT_SANDBOX_DEFAULT_ON = FALSE;

-- 12.5 Actions need approval. The book does not print the proposals table.
-- ADDED (ERRATA.md, item 11).
CREATE TABLE IF NOT EXISTS AI_DB.AGENTS.REPLEN_REQUESTS (
  request_id   NUMBER AUTOINCREMENT START 4701 INCREMENT 1,
  store_id     NUMBER,
  product_id   NUMBER,
  quantity     NUMBER,
  reason       STRING,
  requested_by STRING,
  status       STRING,          -- PENDING, APPROVED, REJECTED, SENT
  created_at   TIMESTAMP_LTZ,
  approved_by  STRING,
  approved_at  TIMESTAMP_LTZ,
  sent_at      TIMESTAMP_LTZ
);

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

-- @check rows=1
CALL AI_DB.AGENTS.PROPOSE_REPLENISHMENT(118, 5001, 12, 'Lab test: TV stock below 5 in Andheri West');
-- @check rows=1
CALL AI_DB.AGENTS.PROPOSE_REPLENISHMENT(118, 5001, 9000, 'Lab test: over the limit, must be rejected');

-- Example 12.2: The planner's approval and the executing task.
-- The book approves request 4711; the lab approves the request it just created.
UPDATE AI_DB.AGENTS.REPLEN_REQUESTS
SET status = 'APPROVED', approved_by = CURRENT_USER(), approved_at = CURRENT_TIMESTAMP()
WHERE request_id = (SELECT MAX(request_id) FROM AI_DB.AGENTS.REPLEN_REQUESTS)
  AND status = 'PENDING';

-- The task calls a procedure the book does not print. ADDED (ERRATA.md, item 11):
-- a stand-in that marks approved rows SENT instead of calling an ERP.
CREATE OR REPLACE PROCEDURE AI_DB.AGENTS.SEND_APPROVED_TO_ERP()
RETURNS STRING
LANGUAGE SQL
AS
$$
BEGIN
  UPDATE AI_DB.AGENTS.REPLEN_REQUESTS
  SET status = 'SENT', sent_at = CURRENT_TIMESTAMP()
  WHERE status = 'APPROVED';
  RETURN 'Sent ' || SQLROWCOUNT || ' approved request(s).';
END;
$$;

-- Service role REPLEN_EXECUTOR_SVC, never granted to agent users.
-- The task is created SUSPENDED; the lab runs it once by hand instead.
CREATE OR REPLACE TASK AI_DB.AGENTS.EXECUTE_APPROVED_REPLENISHMENT
  WAREHOUSE = AI_WH
  SCHEDULE  = '15 MINUTE'
AS
  CALL AI_DB.AGENTS.SEND_APPROVED_TO_ERP();   -- creates ERP orders and Jira tickets, marks rows SENT

-- @check rows=1
CALL AI_DB.AGENTS.SEND_APPROVED_TO_ERP();

-- @check rows>=1
SELECT request_id, store_id, product_id, quantity, status, approved_by, sent_at
FROM AI_DB.AGENTS.REPLEN_REQUESTS ORDER BY request_id;
