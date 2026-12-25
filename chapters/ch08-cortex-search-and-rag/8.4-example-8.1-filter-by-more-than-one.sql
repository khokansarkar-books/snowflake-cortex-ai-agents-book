-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 8 · Example 8.1: Filter by more than one attribute
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
  'AI_DB.SEARCH.POLICY_SEARCH',
  '{
     "query": "warranty on a refrigerator compressor",
     "columns": ["chunk_text", "source_file", "doc_type"],
     "filter": {"@and": [{"@eq": {"country": "IN"}}, {"@eq": {"doc_type": "warranty"}}]},
     "limit": 5
   }'
)):results AS results;
