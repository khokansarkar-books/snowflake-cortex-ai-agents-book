-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 17 · Example 17.1: Start in log mode
-- Listing as printed in the book. See ERRATA.md for any corrections.

ALTER ACCOUNT SET AI_SETTINGS = $$
  guardrails:
    advanced_prompt_injection:
      - enabled: true
        mode: LOG
$$;

-- Two weeks later, after reviewing what was flagged
ALTER ACCOUNT SET AI_SETTINGS = $$
  guardrails:
    advanced_prompt_injection:
      - enabled: true
        mode: BLOCK
$$;
