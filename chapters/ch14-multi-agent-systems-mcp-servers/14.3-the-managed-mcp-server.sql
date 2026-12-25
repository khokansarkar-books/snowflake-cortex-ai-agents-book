-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 14 · Section 14.3 The managed MCP server
-- Listing as printed in the book. See ERRATA.md for any corrections.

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
