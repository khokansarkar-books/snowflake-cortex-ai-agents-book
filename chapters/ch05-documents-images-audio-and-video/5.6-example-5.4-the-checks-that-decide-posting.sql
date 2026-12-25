-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 5 · Example 5.4: The checks that decide posting
-- Listing as printed in the book. See ERRATA.md for any corrections.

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
