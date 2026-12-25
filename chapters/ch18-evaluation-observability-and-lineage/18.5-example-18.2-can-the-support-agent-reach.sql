-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 18 · Example 18.2: Can the support agent reach payroll?
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT source_object_database, source_object_schema, source_object_name, distance
FROM TABLE(SNOWFLAKE.CORE.GET_LINEAGE(
       'AI_DB.SEARCH.POLICY_CHUNKS', 'TABLE', 'UPSTREAM', 3))
ORDER BY distance;
