-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 8 · Section 8.4 Query the service
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
  'AI_DB.SEARCH.POLICY_SEARCH',
  '{
     "query": "customer wants to return a TV that arrived with a cracked screen",
     "columns": ["chunk_text", "source_file", "doc_type"],
     "filter": {"@eq": {"country": "IN"}},
     "limit": 5
   }'
) AS results;
