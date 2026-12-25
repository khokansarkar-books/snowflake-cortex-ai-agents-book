-- Snowflake Cortex AI & Agents · Lab for Chapter 5: Documents, images, audio and video
-- Listings: 5.1, 5.2, Example 5.1, 5.3, Example 5.2, 5.4, 5.5, Example 5.3, Example 5.4
--
-- Setup uploaded three sample policy PDFs and three sample supplier invoices.
-- The image and audio stages are empty: put your own files there to try 5.4 and 5.5.
USE ROLE AI_PLATFORM_ADMIN;
USE WAREHOUSE AI_WH;

-- 5.1 Files in stages (setup created all four stages this way)
CREATE STAGE IF NOT EXISTS RETAIL_DB.BRONZE.SUPPLIER_DOCS
  DIRECTORY = (ENABLE = TRUE)
  ENCRYPTION = (TYPE = 'SNOWFLAKE_SSE');

-- @check rows=3
SELECT relative_path, size FROM DIRECTORY(@RETAIL_DB.BRONZE.SUPPLIER_DOCS);

-- 5.2 Parsing documents. The lab keeps the policy under returns/, so the path
-- has a folder (the book shows the file at the stage root).
-- @check rows=1
SELECT AI_PARSE_DOCUMENT(
         TO_FILE('@RETAIL_DB.BRONZE.POLICY_DOCS', 'returns/returns-policy-2026.pdf'),
         {'mode': 'LAYOUT', 'page_split': TRUE}
       ) AS parsed;

-- Example 5.1: One row per page.
-- @check rows>=1
WITH doc AS (
  SELECT AI_PARSE_DOCUMENT(
           TO_FILE('@RETAIL_DB.BRONZE.POLICY_DOCS', 'returns/returns-policy-2026.pdf'),
           {'mode': 'LAYOUT', 'page_split': TRUE}) AS parsed
)
SELECT p.index + 1                 AS page_no,
       p.value:content::STRING     AS page_markdown
FROM doc,
     LATERAL FLATTEN(input => doc.parsed:pages) p
WHERE p.value:content::STRING ILIKE '%electronics%';

-- 5.3 Extracting fields
-- @check rows=3
SELECT
  d.relative_path,
  AI_EXTRACT(
    file => TO_FILE('@RETAIL_DB.BRONZE.SUPPLIER_DOCS', d.relative_path),
    responseFormat => {
      'invoice_number': 'What is the invoice number?',
      'supplier_gstin': 'What is the supplier GSTIN?',
      'invoice_date':   'What is the invoice date, in YYYY-MM-DD format?',
      'total_amount':   'What is the grand total including tax, as a number?',
      'line_items':     'List every line item with description, quantity and amount.'
    },
    citation => TRUE
  ) AS extracted
FROM DIRECTORY(@RETAIL_DB.BRONZE.SUPPLIER_DOCS) d
WHERE d.relative_path ILIKE 'invoices/%';

-- Example 5.2: Read only the pages you need. The bank details are on page 2 (the last page).
-- @check rows=1
SELECT AI_EXTRACT(
  file => FL_FILTER_PAGES(
            TO_FILE('@RETAIL_DB.BRONZE.SUPPLIER_DOCS', 'invoices/acme/INV-2026-0912.pdf'),
            [{'start': -1}]),
  responseFormat => {
    'bank_account_name': 'What is the account name for payment?',
    'ifsc_code':         'What is the IFSC code?'
  }
) AS remittance;

-- 5.4 Images. Upload shelf photos to @RETAIL_DB.BRONZE.STORE_AUDIT_PHOTOS/2026-10/
-- first; with an empty stage this returns no rows.
SELECT
  relative_path,
  AI_FILTER(PROMPT('Does this shelf photo show the Diwali promotion display? {0}',
                   TO_FILE('@RETAIL_DB.BRONZE.STORE_AUDIT_PHOTOS', relative_path))) AS display_present
FROM DIRECTORY(@RETAIL_DB.BRONZE.STORE_AUDIT_PHOTOS)
WHERE relative_path ILIKE '2026-10/%';

-- 5.5 Audio and video. Upload recordings to @RETAIL_DB.BRONZE.CALL_RECORDINGS first.
SELECT
  relative_path,
  AI_TRANSCRIBE(TO_FILE('@RETAIL_DB.BRONZE.CALL_RECORDINGS', relative_path)) AS transcript
FROM DIRECTORY(@RETAIL_DB.BRONZE.CALL_RECORDINGS)
LIMIT 10;

-- Example 5.3: From recording to topic.
WITH calls AS (
  SELECT relative_path,
         AI_TRANSCRIBE(TO_FILE('@RETAIL_DB.BRONZE.CALL_RECORDINGS', relative_path)) AS t
  FROM DIRECTORY(@RETAIL_DB.BRONZE.CALL_RECORDINGS)
),
redacted AS (
  SELECT relative_path, AI_REDACT(t:text::STRING) AS call_text
  FROM calls
)
SELECT relative_path,
       call_text,
       AI_CLASSIFY(call_text,
         ['delivery', 'returns and refunds', 'product quality', 'billing', 'other']
       ):labels[0]::STRING AS topic
FROM redacted;

-- 5.6 Meridian's invoice pipeline, step 2: store the extraction once.
-- The book does not print this table; Examples 5.4 and 19.2 read it. ADDED (ERRATA.md, item 3).
-- fields holds AI_EXTRACT's "response" object, including subtotal and line amounts.
CREATE OR REPLACE TABLE RETAIL_DB.SILVER.INVOICES_EXTRACTED AS
WITH raw AS (
  SELECT
    d.relative_path,
    AI_EXTRACT(
      file => TO_FILE('@RETAIL_DB.BRONZE.SUPPLIER_DOCS', d.relative_path),
      responseFormat => {
        'invoice_number': 'What is the invoice number?',
        'supplier_gstin': 'What is the supplier GSTIN?',
        'invoice_date':   'What is the invoice date, in YYYY-MM-DD format?',
        'subtotal':       'What is the subtotal before tax, as a number?',
        'total_amount':   'What is the grand total including tax, as a number?',
        'line_items':     'List every line item as an object with description, quantity and amount (numbers only).'
      },
      citation => TRUE) AS x
  FROM DIRECTORY(@RETAIL_DB.BRONZE.SUPPLIER_DOCS) d
  WHERE d.relative_path ILIKE 'invoices/%'
)
SELECT
  relative_path,
  x:response                  AS fields,
  x:citations                 AS citations,
  x:error::STRING             AS extract_error,
  CURRENT_TIMESTAMP()         AS extracted_at,
  NULL::BOOLEAN               AS passed_all_checks
FROM raw;

-- Example 5.4: The checks that decide posting.
-- Expect one row: KP-2026-118 has a subtotal that does not match its lines and a bad GSTIN.
-- @check rows>=1
WITH inv AS (
  SELECT e.relative_path,
         e.fields:supplier_gstin::STRING        AS gstin,
         e.fields:subtotal::NUMBER(12, 2)       AS subtotal,
         SUM(li.value:amount::NUMBER(12, 2))    AS lines_total
  FROM RETAIL_DB.SILVER.INVOICES_EXTRACTED e,
       LATERAL FLATTEN(input => e.fields:line_items) li
  GROUP BY 1, 2, 3
)
SELECT relative_path,
       ABS(subtotal - lines_total) > 1                                        AS sum_mismatch,
       NOT REGEXP_LIKE(gstin, '[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]') AS bad_gstin
FROM inv
WHERE ABS(subtotal - lines_total) > 1
   OR NOT REGEXP_LIKE(gstin, '[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]');

-- Record the outcome, so Example 19.2 can count straight-through invoices
UPDATE RETAIL_DB.SILVER.INVOICES_EXTRACTED e
SET passed_all_checks = c.passed
FROM (
  SELECT relative_path,
         subtotal IS NOT NULL
         AND REGEXP_LIKE(gstin, '[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]')
         AND ABS(subtotal - lines_total) <= 1 AS passed
  FROM (
    SELECT x.relative_path,
           x.fields:supplier_gstin::STRING        AS gstin,
           x.fields:subtotal::NUMBER(12, 2)       AS subtotal,
           SUM(li.value:amount::NUMBER(12, 2))    AS lines_total
    FROM RETAIL_DB.SILVER.INVOICES_EXTRACTED x,
         LATERAL FLATTEN(input => x.fields:line_items) li
    GROUP BY 1, 2, 3
  )
) c
WHERE e.relative_path = c.relative_path;

-- @check rows=3
SELECT relative_path, fields:invoice_number::STRING AS invoice_number, passed_all_checks
FROM RETAIL_DB.SILVER.INVOICES_EXTRACTED ORDER BY relative_path;
