-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 8 · Section 8.2 Prepare the content
-- Listing as printed in the book. See ERRATA.md for any corrections.

CREATE OR REPLACE TABLE AI_DB.SEARCH.POLICY_CHUNKS AS
WITH parsed AS (
  SELECT
    relative_path,
    AI_PARSE_DOCUMENT(TO_FILE('@RETAIL_DB.BRONZE.POLICY_DOCS', relative_path),
                      {'mode': 'LAYOUT'}):content::STRING AS doc_text
  FROM DIRECTORY(@RETAIL_DB.BRONZE.POLICY_DOCS)
)
SELECT
  p.relative_path                         AS source_file,
  c.index                                 AS chunk_no,
  c.value::STRING                         AS chunk_text,
  SPLIT_PART(p.relative_path, '/', 1)     AS doc_type,      -- returns, warranty, delivery, manual
  'IN'                                    AS country         -- set from file metadata in practice
FROM parsed p,
     LATERAL FLATTEN(SNOWFLAKE.CORTEX.SPLIT_TEXT_RECURSIVE_CHARACTER(p.doc_text, 'markdown', 1800, 200)) c;
