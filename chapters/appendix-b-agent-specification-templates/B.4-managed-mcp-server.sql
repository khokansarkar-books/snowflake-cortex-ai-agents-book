-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Appendix B · B.4 Managed MCP server
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE MCP SERVER <DB>.<SCHEMA>.<SERVER_NAME>
  FROM SPECIFICATION $$
tools:
  - name: "<tool-name>"
    type: "<tool type, for example CORTEX_SEARCH_SERVICE_QUERY>"
    identifier: "<DB>.<SCHEMA>.<OBJECT>"
    description: "<what it does and when to use it>"
$$;
