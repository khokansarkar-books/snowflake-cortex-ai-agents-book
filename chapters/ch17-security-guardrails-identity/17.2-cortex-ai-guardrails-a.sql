-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 17 · Section 17.2 Cortex AI Guardrails
-- Listing as printed in the book. See ERRATA.md for any corrections.

ALTER ACCOUNT SET AI_SETTINGS = $$
  guardrails:
    advanced_prompt_injection:
      - enabled: true
$$;

SHOW PARAMETERS LIKE 'AI_SETTINGS' IN ACCOUNT;
