-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 8 · Section 8.3 Create the service
-- Listing as printed in the book. See ERRATA.md for any corrections.

ALTER TABLE AI_DB.SEARCH.POLICY_CHUNKS SET CHANGE_TRACKING = TRUE;

CREATE OR REPLACE CORTEX SEARCH SERVICE AI_DB.SEARCH.POLICY_SEARCH
  ON chunk_text
  ATTRIBUTES doc_type, country
  WAREHOUSE = AI_WH
  TARGET_LAG = '1 day'
  EMBEDDING_MODEL = 'snowflake-arctic-embed-l-v2.0'
  AS (
    SELECT chunk_text, doc_type, country, source_file, chunk_no
    FROM AI_DB.SEARCH.POLICY_CHUNKS
  );
