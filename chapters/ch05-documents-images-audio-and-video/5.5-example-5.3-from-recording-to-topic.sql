-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 5 · Example 5.3: From recording to topic
-- Listing as printed in the book. See ERRATA.md for any corrections.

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
