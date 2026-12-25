-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 11 · Section 11.3 Meridian's sales agent
-- Listing as printed in the book. See ERRATA.md for any corrections.

USE ROLE AI_DEVELOPER;

CREATE OR REPLACE AGENT AI_DB.AGENTS.SALES_AGENT
  COMMENT = 'Answers store and regional managers about sales, margin, stock and promotions'
  PROFILE = '{"display_name": "Meridian Sales Assistant"}'
  FROM SPECIFICATION
$$
models:
  orchestration: auto

orchestration:
  budget:
    seconds: 60
    tokens: 32000

instructions:
  response: >
    Answer in short, plain sentences for busy store managers. Lead with the number.
    State the time period and currency (INR, excluding GST) for every figure.
    If a question is ambiguous, state the assumption you made.
  orchestration: >
    Use SalesData for any question about sales, margin, units or stock.
    Use PromoSearch for questions about promotion rules, dates or eligibility.
    For why-questions, compare the period with the same period last year and
    break the change down by category before answering.
  sample_questions:
    - question: "What were my store's net sales last week?"
    - question: "Which categories grew fastest this quarter?"
    - question: "Which bestsellers are low on stock?"

tools:
  - tool_spec:
      type: "cortex_analyst_text_to_sql"
      name: "SalesData"
      description: >
        Net sales, gross margin, units sold and stock on hand by store, region,
        product, category and day for Meridian's 420 stores and online channel.
        Use for any question about numbers.
  - tool_spec:
      type: "cortex_search"
      name: "PromoSearch"
      description: >
        Promotion briefs and rules: dates, eligible products, discount levels and
        store participation. Use for questions about how a promotion works.

tool_resources:
  SalesData:
    semantic_view: "AI_DB.SEMANTIC.RETAIL_SALES"
  PromoSearch:
    search_service: "AI_DB.SEARCH.PROMO_SEARCH"
    max_results: "5"
$$;
