-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 5 · Section 5.2 Parsing documents
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT AI_PARSE_DOCUMENT(
         TO_FILE('@RETAIL_DB.BRONZE.POLICY_DOCS', 'returns-policy-2026.pdf'),
         {'mode': 'LAYOUT', 'page_split': TRUE}
       ) AS parsed;
