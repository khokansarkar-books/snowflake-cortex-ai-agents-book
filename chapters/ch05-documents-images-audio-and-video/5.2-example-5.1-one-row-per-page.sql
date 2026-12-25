-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 5 · Example 5.1: One row per page
-- Listing as printed in the book. See ERRATA.md for any corrections.

WITH doc AS (
  SELECT AI_PARSE_DOCUMENT(
           TO_FILE('@RETAIL_DB.BRONZE.POLICY_DOCS', 'returns-policy-2026.pdf'),
           {'mode': 'LAYOUT', 'page_split': TRUE}) AS parsed
)
SELECT p.index + 1                 AS page_no,
       p.value:content::STRING     AS page_markdown
FROM doc,
     LATERAL FLATTEN(input => doc.parsed:pages) p
WHERE p.value:content::STRING ILIKE '%electronics%';
