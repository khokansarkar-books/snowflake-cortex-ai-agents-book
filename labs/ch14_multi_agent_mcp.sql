-- Snowflake Cortex AI & Agents · Lab for Chapter 14: Multi-agent systems and MCP servers
-- Listings: 14.3, Example 14.1, Example 14.2
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- 14.3 The managed MCP server
CREATE OR REPLACE MCP SERVER AI_DB.AGENTS.MERIDIAN_MCP
  FROM SPECIFICATION $$
tools:
  - name: "meridian-sales"
    type: "CORTEX_ANALYST_MESSAGE"
    identifier: "AI_DB.SEMANTIC.RETAIL_SALES"
    description: "Net sales, margin, units and stock for Meridian stores"
  - name: "meridian-policies"
    type: "CORTEX_SEARCH_SERVICE_QUERY"
    identifier: "AI_DB.SEARCH.POLICY_SEARCH"
    description: "Returns, warranty and delivery policies"
$$;

-- @check rows>=1
SHOW MCP SERVERS IN SCHEMA AI_DB.AGENTS;

-- Example 14.1: Expose the agent, not raw SQL.
-- The book's tool type for an agent is marked "check the reference": @optional.
-- @optional
CREATE OR REPLACE MCP SERVER AI_DB.AGENTS.FINANCE_MCP
  FROM SPECIFICATION $$
tools:
  - name: "meridian-sales-agent"
    type: "CORTEX_AGENT_RUN"
    identifier: "AI_DB.AGENTS.SALES_AGENT"
    description: "Ask Meridian's sales agent about net sales, margin, units and stock"
$$;

GRANT USAGE ON MCP SERVER AI_DB.AGENTS.FINANCE_MCP TO ROLE FINANCE_ANALYST;

-- Example 14.2: Find runs that hit their budget.
-- The observability attribute paths in this query are illustrative (the book says so).
-- Look at a few raw rows first:  SELECT * FROM SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS LIMIT 20;
-- @optional
SELECT DATE_TRUNC('day', timestamp)                        AS day,
       record_attributes:"snow.ai.observability.agent.name"::STRING AS agent,
       COUNT(*)                                            AS budget_hits
FROM SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS
WHERE timestamp >= DATEADD(day, -7, CURRENT_TIMESTAMP())
  AND record:status:message::STRING ILIKE '%budget%'
GROUP BY 1, 2
ORDER BY budget_hits DESC;
