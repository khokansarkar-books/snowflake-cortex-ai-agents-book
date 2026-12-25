-- Snowflake Cortex AI & Agents · Lab for Chapter 8: Cortex Search and RAG
-- Listings: 8.2, 8.3, 8.4, Example 8.1, Example 8.2, 8.6, Example 8.3 (Python, see the note below)
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- 8.2 Prepare the content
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

-- @check rows>=3
SELECT source_file, chunk_no, doc_type, LEFT(chunk_text, 80) AS chunk_start
FROM AI_DB.SEARCH.POLICY_CHUNKS ORDER BY source_file, chunk_no;

-- 8.3 Create the service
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

-- 8.4 Query the service (the first query can take a minute while the index builds)
-- @check rows=1
SELECT SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
  'AI_DB.SEARCH.POLICY_SEARCH',
  '{
     "query": "customer wants to return a TV that arrived with a cracked screen",
     "columns": ["chunk_text", "source_file", "doc_type"],
     "filter": {"@eq": {"country": "IN"}},
     "limit": 5
   }'
) AS results;

-- Example 8.1: Filter by more than one attribute.
-- @check rows=1
SELECT PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
  'AI_DB.SEARCH.POLICY_SEARCH',
  '{
     "query": "warranty on a refrigerator compressor",
     "columns": ["chunk_text", "source_file", "doc_type"],
     "filter": {"@and": [{"@eq": {"country": "IN"}}, {"@eq": {"doc_type": "warranty"}}]},
     "limit": 5
   }'
)):results AS results;

-- Example 8.2: One service per audience, as grants. The book does not print the three
-- services; the lab creates small ones so the grants run. ADDED (ERRATA.md, item 6).
-- Each would normally index a different set of documents.
-- @optional
CREATE OR REPLACE CORTEX SEARCH SERVICE AI_DB.SEARCH.POLICY_SEARCH_STAFF
  ON chunk_text ATTRIBUTES doc_type, country WAREHOUSE = AI_WH TARGET_LAG = '1 day'
  AS (SELECT chunk_text, doc_type, country, source_file, chunk_no FROM AI_DB.SEARCH.POLICY_CHUNKS
      WHERE doc_type IN ('returns', 'delivery'));
-- @optional
CREATE OR REPLACE CORTEX SEARCH SERVICE AI_DB.SEARCH.POLICY_SEARCH_CONTACT
  ON chunk_text ATTRIBUTES doc_type, country WAREHOUSE = AI_WH TARGET_LAG = '1 day'
  AS (SELECT chunk_text, doc_type, country, source_file, chunk_no FROM AI_DB.SEARCH.POLICY_CHUNKS);
-- @optional
CREATE OR REPLACE CORTEX SEARCH SERVICE AI_DB.SEARCH.POLICY_SEARCH_HR
  ON chunk_text ATTRIBUTES doc_type, country WAREHOUSE = AI_WH TARGET_LAG = '1 day'
  AS (SELECT chunk_text, doc_type, country, source_file, chunk_no FROM AI_DB.SEARCH.POLICY_CHUNKS
      WHERE doc_type = 'hr');

-- @optional
GRANT USAGE ON CORTEX SEARCH SERVICE AI_DB.SEARCH.POLICY_SEARCH_STAFF   TO ROLE STORE_STAFF;
-- @optional
GRANT USAGE ON CORTEX SEARCH SERVICE AI_DB.SEARCH.POLICY_SEARCH_CONTACT TO ROLE CONTACT_CENTRE;
-- @optional
GRANT USAGE ON CORTEX SEARCH SERVICE AI_DB.SEARCH.POLICY_SEARCH_HR      TO ROLE HR_TEAM;

-- @optional
SHOW GRANTS ON CORTEX SEARCH SERVICE AI_DB.SEARCH.POLICY_SEARCH_HR;

-- 8.6 From passages to a grounded answer, as printed. The book asks you to check
-- the retrieval function's name in the current reference, so it is @optional here.
-- @optional
WITH hits AS (
  SELECT LISTAGG(r.chunk_text || ' [source: ' || r.source_file || ']', '\n\n') AS context
  FROM TABLE(CORTEX_SEARCH_RETRIEVE(
         service_name => 'AI_DB.SEARCH.POLICY_SEARCH',
         query        => 'return a TV with a cracked screen',
         limit        => 4)) r
)
SELECT AI_COMPLETE(
  '{{SMALL_MODEL}}',
  'Answer the question using only the passages below. Cite the source for each statement. '
  || 'If the passages do not answer it, say "I could not find this in policy".\n\n'
  || 'Question: Can a customer return a TV that arrived with a cracked screen?\n\nPassages:\n' || context
) AS answer
FROM hits;

-- The same grounded answer using SEARCH_PREVIEW, which the lab has already shown works.
-- ADDED (ERRATA.md, item 7).
-- @check rows=1
WITH hits AS (
  SELECT LISTAGG(h.value:chunk_text::STRING || ' [source: ' || h.value:source_file::STRING || ']', '\n\n') AS context
  FROM LATERAL FLATTEN(PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
         'AI_DB.SEARCH.POLICY_SEARCH',
         '{"query": "return a TV with a cracked screen",
           "columns": ["chunk_text", "source_file"], "limit": 4}')):results) h
)
SELECT AI_COMPLETE(
  '{{SMALL_MODEL}}',
  'Answer the question using only the passages below. Cite the source for each statement. '
  || 'If the passages do not answer it, say "I could not find this in policy".\n\n'
  || 'Question: Can a customer return a TV that arrived with a cracked screen?\n\nPassages:\n' || context
) AS answer
FROM hits;

-- Example 8.3 (hit rate at 5) is Python. Run chapters/ch08-cortex-search-and-rag/
-- 8.7-example-8.3-measure-hit-rate-at-5.py in a Snowflake Notebook, where `session`
-- already exists. Setup loaded AI_DB.EVAL.POLICY_QUESTIONS for it. The expected chunk
-- numbers in that table assume each short sample policy fits in chunk 0.
