-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 14 · Example 14.1: Expose the agent, not raw SQL
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE MCP SERVER AI_DB.AGENTS.FINANCE_MCP
  FROM SPECIFICATION $$
tools:
  - name: "meridian-sales-agent"
    type: "CORTEX_AGENT_RUN"
    identifier: "AI_DB.AGENTS.SALES_AGENT"
    description: "Ask Meridian's sales agent about net sales, margin, units and stock"
$$;

GRANT USAGE ON MCP SERVER AI_DB.AGENTS.FINANCE_MCP TO ROLE FINANCE_ANALYST;
