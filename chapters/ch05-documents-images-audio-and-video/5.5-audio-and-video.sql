-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 5 · Section 5.5 Audio and video
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT
  relative_path,
  AI_TRANSCRIBE(TO_FILE('@RETAIL_DB.BRONZE.CALL_RECORDINGS', relative_path)) AS transcript
FROM DIRECTORY(@RETAIL_DB.BRONZE.CALL_RECORDINGS)
LIMIT 10;
