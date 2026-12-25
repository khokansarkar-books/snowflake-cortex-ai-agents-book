-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 5 · Section 5.3 Extracting fields
-- Listing as printed in the book. See ERRATA.md for any corrections.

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
