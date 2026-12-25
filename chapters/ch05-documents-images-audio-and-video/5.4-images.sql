-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 5 · Section 5.4 Images
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT
  relative_path,
  AI_FILTER(PROMPT('Does this shelf photo show the Diwali promotion display? {0}',
                   TO_FILE('@RETAIL_DB.BRONZE.STORE_AUDIT_PHOTOS', relative_path))) AS display_present
FROM DIRECTORY(@RETAIL_DB.BRONZE.STORE_AUDIT_PHOTOS)
WHERE relative_path ILIKE '2026-10/%';
