-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 8 · Section 8.6 From passages to a grounded answer
-- Listing as printed in the book. See ERRATA.md for any corrections.

WITH hits AS (
  SELECT LISTAGG(r.chunk_text || ' [source: ' || r.source_file || ']', '\n\n') AS context
  FROM TABLE(CORTEX_SEARCH_RETRIEVE(
         service_name => 'AI_DB.SEARCH.POLICY_SEARCH',
         query        => 'return a TV with a cracked screen',
         limit        => 4)) r
)
SELECT AI_COMPLETE(
  '<model>',
  'Answer the question using only the passages below. Cite the source for each statement. '
  || 'If the passages do not answer it, say "I could not find this in policy".\n\n'
  || 'Question: Can a customer return a TV that arrived with a cracked screen?\n\nPassages:\n' || context
) AS answer
FROM hits;
