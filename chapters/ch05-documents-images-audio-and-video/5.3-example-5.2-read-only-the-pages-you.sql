-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 5 · Example 5.2: Read only the pages you need
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT AI_EXTRACT(
  file => FL_FILTER_PAGES(
            TO_FILE('@RETAIL_DB.BRONZE.SUPPLIER_DOCS', 'invoices/acme/INV-2026-0912.pdf'),
            [{'start': -1}]),
  responseFormat => {
    'bank_account_name': 'What is the account name for payment?',
    'ifsc_code':         'What is the IFSC code?'
  }
) AS remittance;
