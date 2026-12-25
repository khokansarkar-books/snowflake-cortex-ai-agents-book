-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 17 · Section 17.2 Cortex AI Guardrails
-- Listing as printed in the book. See ERRATA.md for any corrections.

SELECT start_time, user_name, role_name, guardrails_signal, guardrail_results
FROM SNOWFLAKE.ACCOUNT_USAGE.CORTEX_AI_GUARDRAILS_USAGE_HISTORY
WHERE guardrails_signal = TRUE
ORDER BY start_time DESC
LIMIT 100;
