# Listings by chapter

Every code listing in *Snowflake Cortex AI & Agents* (January 2027 Edition), exactly as printed, one file per listing. File names start with the section number; worked examples also carry their example number.

- **Fragment** means the listing is part of something larger (a clause, a YAML block or code that relies on an earlier listing). The runnable, assembled version is in [`labs/`](../labs/).
- Placeholders such as `<model>` are left as printed. The labs fill them in from `labs/config.toml`.
- Corrections are in [`ERRATA.md`](../ERRATA.md), not here, so these files always match the book.

105 listings: 91 SQL, 7 YAML, 4 Python, 1 HTTP, 1 JSON, 1 Markdown.

## Chapter 1: What Cortex covers in 2026

| File | Listing | Notes |
| --- | --- | --- |
| [`1.3-example-1.1-find-old-names.sql`](ch01-what-cortex-covers-in-2026/1.3-example-1.1-find-old-names.sql) | Example 1.1: Find old names in your own code |  |
| [`1.4-example-1.2-three-building-blocks-in-one.sql`](ch01-what-cortex-covers-in-2026/1.4-example-1.2-three-building-blocks-in-one.sql) | Example 1.2: Three building blocks in one query |  |

## Chapter 2: Models, credits, regions and choosing a model

| File | Listing | Notes |
| --- | --- | --- |
| [`2.1-the-model-catalog.sql`](ch02-models-credits-regions-and-choosing/2.1-the-model-catalog.sql) | Section 2.1 The model catalog |  |
| [`2.2-example-2.1-price-a-backfill-before-you.sql`](ch02-models-credits-regions-and-choosing/2.2-example-2.1-price-a-backfill-before-you.sql) | Example 2.1: Price a backfill before you start it | Placeholders |
| [`2.3-regions-and-cross-region-inference.sql`](ch02-models-credits-regions-and-choosing/2.3-regions-and-cross-region-inference.sql) | Section 2.3 Regions and cross-region inference |  |
| [`2.4-who-can-use-ai.sql`](ch02-models-credits-regions-and-choosing/2.4-who-can-use-ai.sql) | Section 2.4 Who can use AI, and which models |  |
| [`2.4-example-2.2-see-which-models-a-role.sql`](ch02-models-credits-regions-and-choosing/2.4-example-2.2-see-which-models-a-role.sql) | Example 2.2: See which models a role can call |  |
| [`2.5-example-2.3-compare-two-models.sql`](ch02-models-credits-regions-and-choosing/2.5-example-2.3-compare-two-models.sql) | Example 2.3: Compare two models on a labelled sample | Placeholders |

## Chapter 3: Setup — roles, privileges and environments

| File | Listing | Notes |
| --- | --- | --- |
| [`3.2-take-cortex-away-from-public-a.sql`](ch03-setup-roles-privileges-and-environments/3.2-take-cortex-away-from-public-a.sql) | Section 3.2 Take Cortex away from PUBLIC |  |
| [`3.2-take-cortex-away-from-public-b.sql`](ch03-setup-roles-privileges-and-environments/3.2-take-cortex-away-from-public-b.sql) | Section 3.2 Take Cortex away from PUBLIC | Fragment, Placeholders |
| [`3.2-example-3.1-find-current-ai-users.sql`](ch03-setup-roles-privileges-and-environments/3.2-example-3.1-find-current-ai-users.sql) | Example 3.1: Find current AI users before you revoke from PUBLIC |  |
| [`3.3-model-access-by-role.sql`](ch03-setup-roles-privileges-and-environments/3.3-model-access-by-role.sql) | Section 3.3 Model access by role | Placeholders |
| [`3.4-databases-schemas-and-warehouses.sql`](ch03-setup-roles-privileges-and-environments/3.4-databases-schemas-and-warehouses.sql) | Section 3.4 Databases, schemas and warehouses |  |
| [`3.5-keep-model-choices-in-config.sql`](ch03-setup-roles-privileges-and-environments/3.5-keep-model-choices-in-config.sql) | Section 3.5 Keep model choices in config |  |
| [`3.5-example-3.2-read-the-model-choice.sql`](ch03-setup-roles-privileges-and-environments/3.5-example-3.2-read-the-model-choice.sql) | Example 3.2: Read the model choice from one function |  |
| [`3.5-example-3.3-promote-a-model-the-controlled.sql`](ch03-setup-roles-privileges-and-environments/3.5-example-3.3-promote-a-model-the-controlled.sql) | Example 3.3: Promote a model the controlled way | Placeholders |
| [`3.lab-step1-check-access.sql`](ch03-setup-roles-privileges-and-environments/3.lab-step1-check-access.sql) | Hands-on lab, step 1: Check access as a developer |  |
| [`3.lab-step2-make-a-call.sql`](ch03-setup-roles-privileges-and-environments/3.lab-step2-make-a-call.sql) | Hands-on lab, step 2: Make a call | Placeholders |
| [`3.lab-step4-count-tokens.sql`](ch03-setup-roles-privileges-and-environments/3.lab-step4-count-tokens.sql) | Hands-on lab, step 4: Count tokens before a batch | Placeholders |

## Chapter 4: AI Functions in pipelines

| File | Listing | Notes |
| --- | --- | --- |
| [`4.2-classify-score-and-filter-a.sql`](ch04-ai-functions-in-pipelines/4.2-classify-score-and-filter-a.sql) | Section 4.2 Classify, score and filter |  |
| [`4.2-classify-score-and-filter-b.sql`](ch04-ai-functions-in-pipelines/4.2-classify-score-and-filter-b.sql) | Section 4.2 Classify, score and filter |  |
| [`4.2-example-4.1-describe-confusing-categories.sql`](ch04-ai-functions-in-pipelines/4.2-example-4.1-describe-confusing-categories.sql) | Example 4.1: Describe confusing categories |  |
| [`4.2-example-4.2-sentiment-per-aspect.sql`](ch04-ai-functions-in-pipelines/4.2-example-4.2-sentiment-per-aspect.sql) | Example 4.2: Sentiment per aspect |  |
| [`4.3-structured-output-from-ai-complete.sql`](ch04-ai-functions-in-pipelines/4.3-structured-output-from-ai-complete.sql) | Section 4.3 Structured output from AI_COMPLETE |  |
| [`4.4-answers-across-many-rows.sql`](ch04-ai-functions-in-pipelines/4.4-answers-across-many-rows.sql) | Section 4.4 Answers across many rows |  |
| [`4.4-example-4.3-match-complaints-to-known-defects.sql`](ch04-ai-functions-in-pipelines/4.4-example-4.3-match-complaints-to-known-defects.sql) | Example 4.3: Match complaints to known defects with AI_FILTER in a join |  |
| [`4.4-example-4.4-a-weekly-digest-table-instead.sql`](ch04-ai-functions-in-pipelines/4.4-example-4.4-a-weekly-digest-table-instead.sql) | Example 4.4: A weekly digest table instead of a live call |  |
| [`4.5-the-incremental-ai-pipeline-pattern.sql`](ch04-ai-functions-in-pipelines/4.5-the-incremental-ai-pipeline-pattern.sql) | Section 4.5 The incremental AI pipeline pattern |  |

## Chapter 5: Documents, images, audio and video

| File | Listing | Notes |
| --- | --- | --- |
| [`5.1-files-in-stages.sql`](ch05-documents-images-audio-and-video/5.1-files-in-stages.sql) | Section 5.1 Files in stages |  |
| [`5.2-parsing-documents.sql`](ch05-documents-images-audio-and-video/5.2-parsing-documents.sql) | Section 5.2 Parsing documents |  |
| [`5.2-example-5.1-one-row-per-page.sql`](ch05-documents-images-audio-and-video/5.2-example-5.1-one-row-per-page.sql) | Example 5.1: One row per page |  |
| [`5.3-extracting-fields.sql`](ch05-documents-images-audio-and-video/5.3-extracting-fields.sql) | Section 5.3 Extracting fields |  |
| [`5.3-example-5.2-read-only-the-pages-you.sql`](ch05-documents-images-audio-and-video/5.3-example-5.2-read-only-the-pages-you.sql) | Example 5.2: Read only the pages you need |  |
| [`5.4-images.sql`](ch05-documents-images-audio-and-video/5.4-images.sql) | Section 5.4 Images |  |
| [`5.5-audio-and-video.sql`](ch05-documents-images-audio-and-video/5.5-audio-and-video.sql) | Section 5.5 Audio and video |  |
| [`5.5-example-5.3-from-recording-to-topic.sql`](ch05-documents-images-audio-and-video/5.5-example-5.3-from-recording-to-topic.sql) | Example 5.3: From recording to topic |  |
| [`5.6-example-5.4-the-checks-that-decide-posting.sql`](ch05-documents-images-audio-and-video/5.6-example-5.4-the-checks-that-decide-posting.sql) | Example 5.4: The checks that decide posting |  |

## Chapter 6: Building your own functions with AI Function Studio

| File | Listing | Notes |
| --- | --- | --- |
| [`6.2-create.sql`](ch06-building-your-own-functions/6.2-create.sql) | Section 6.2 Create | Placeholders |
| [`6.3-evaluate.sql`](ch06-building-your-own-functions/6.3-evaluate.sql) | Section 6.3 Evaluate |  |
| [`6.3-example-6.1-create-the-versioned-dataset.sql`](ch06-building-your-own-functions/6.3-example-6.1-create-the-versioned-dataset.sql) | Example 6.1: Create the versioned dataset |  |
| [`6.4-optimise-a.sql`](ch06-building-your-own-functions/6.4-optimise-a.sql) | Section 6.4 Optimise | Placeholders |
| [`6.4-optimise-b.sql`](ch06-building-your-own-functions/6.4-optimise-b.sql) | Section 6.4 Optimise | Placeholders |
| [`6.4-example-6.2-run-old-and-new-side.sql`](ch06-building-your-own-functions/6.4-example-6.2-run-old-and-new-side.sql) | Example 6.2: Run old and new side by side on live data | Placeholders |

## Chapter 7: Cost and quality at scale

| File | Listing | Notes |
| --- | --- | --- |
| [`7.1-cost-per-thousand-items.sql`](ch07-cost-and-quality-at-scale/7.1-cost-per-thousand-items.sql) | Section 7.1 Cost per thousand items |  |
| [`7.1-example-7.1-credits-per-1-000-reviews.sql`](ch07-cost-and-quality-at-scale/7.1-example-7.1-credits-per-1-000-reviews.sql) | Example 7.1: Credits per 1,000 reviews |  |
| [`7.2-example-7.2-the-routing-rule-in-sql.sql`](ch07-cost-and-quality-at-scale/7.2-example-7.2-the-routing-rule-in-sql.sql) | Example 7.2: The routing rule in SQL |  |
| [`7.4-watching-for-drift.sql`](ch07-cost-and-quality-at-scale/7.4-watching-for-drift.sql) | Section 7.4 Watching for drift |  |
| [`7.4-example-7.3-alert-when-other-grows.sql`](ch07-cost-and-quality-at-scale/7.4-example-7.3-alert-when-other-grows.sql) | Example 7.3: Alert when “other” grows |  |

## Chapter 8: Cortex Search and RAG

| File | Listing | Notes |
| --- | --- | --- |
| [`8.2-prepare-the-content.sql`](ch08-cortex-search-and-rag/8.2-prepare-the-content.sql) | Section 8.2 Prepare the content |  |
| [`8.3-create-the-service.sql`](ch08-cortex-search-and-rag/8.3-create-the-service.sql) | Section 8.3 Create the service |  |
| [`8.4-query-the-service.sql`](ch08-cortex-search-and-rag/8.4-query-the-service.sql) | Section 8.4 Query the service |  |
| [`8.4-example-8.1-filter-by-more-than-one.sql`](ch08-cortex-search-and-rag/8.4-example-8.1-filter-by-more-than-one.sql) | Example 8.1: Filter by more than one attribute |  |
| [`8.5-example-8.2-one-service-per-audience.sql`](ch08-cortex-search-and-rag/8.5-example-8.2-one-service-per-audience.sql) | Example 8.2: One service per audience, as grants |  |
| [`8.6-from-passages-to-a-grounded.sql`](ch08-cortex-search-and-rag/8.6-from-passages-to-a-grounded.sql) | Section 8.6 From passages to a grounded answer | Placeholders |
| [`8.7-example-8.3-measure-hit-rate-at-5.py`](ch08-cortex-search-and-rag/8.7-example-8.3-measure-hit-rate-at-5.py) | Example 8.3: Measure hit rate at 5 | Fragment |

## Chapter 9: Semantic views

| File | Listing | Notes |
| --- | --- | --- |
| [`9.2-meridians-sales-semantic-view.sql`](ch09-semantic-views/9.2-meridians-sales-semantic-view.sql) | Section 9.2 Meridian's sales semantic view |  |
| [`9.2-example-9.1-inspect-a-deployed-view.sql`](ch09-semantic-views/9.2-example-9.1-inspect-a-deployed-view.sql) | Example 9.1: Inspect a deployed view |  |
| [`9.3-level-of-detail-ranges.sql`](ch09-semantic-views/9.3-level-of-detail-ranges.sql) | Section 9.3 Level of detail, ranges and many-to-many |  |
| [`9.4-verified-queries.sql`](ch09-semantic-views/9.4-verified-queries.sql) | Section 9.4 Verified queries | Fragment |
| [`9.5-querying-a-semantic-view-directly.sql`](ch09-semantic-views/9.5-querying-a-semantic-view-directly.sql) | Section 9.5 Querying a semantic view directly |  |
| [`9.5-example-9.2-a-filtered-ranked-question.sql`](ch09-semantic-views/9.5-example-9.2-a-filtered-ranked-question.sql) | Example 9.2: A filtered, ranked question in SQL |  |
| [`9.5-example-9.3-prove-the-stock-fix.sql`](ch09-semantic-views/9.5-example-9.3-prove-the-stock-fix.sql) | Example 9.3: Prove the stock fix |  |

## Chapter 10: Natural-language analytics

| File | Listing | Notes |
| --- | --- | --- |
| [`10.2-example-10.1-test-that-policies-not-prompts.sql`](ch10-natural-language-analytics/10.2-example-10.1-test-that-policies-not-prompts.sql) | Example 10.1: Test that policies, not prompts, limit the answer |  |
| [`10.5-example-10.2-score-by-question-type.sql`](ch10-natural-language-analytics/10.5-example-10.2-score-by-question-type.sql) | Example 10.2: Score by question type | Placeholders |

## Chapter 11: How a Cortex Agent works

| File | Listing | Notes |
| --- | --- | --- |
| [`11.3-meridians-sales-agent.sql`](ch11-how-a-cortex-agent-works/11.3-meridians-sales-agent.sql) | Section 11.3 Meridian's sales agent |  |
| [`11.4-grants-and-who-sees-what.sql`](ch11-how-a-cortex-agent-works/11.4-grants-and-who-sees-what.sql) | Section 11.4 Grants and who sees what |  |
| [`11.4-example-11.1-check-who-can-use.sql`](ch11-how-a-cortex-agent-works/11.4-example-11.1-check-who-can-use.sql) | Example 11.1: Check who can use an agent |  |
| [`11.6-running-an-agent-a.http`](ch11-how-a-cortex-agent-works/11.6-running-an-agent-a.http) | Section 11.6 Running an agent | Fragment |
| [`11.6-running-an-agent-b.json`](ch11-how-a-cortex-agent-works/11.6-running-an-agent-b.json) | Section 11.6 Running an agent | Fragment, Placeholders |
| [`11.6-example-11.2-call-the-agent-from-sql.sql`](ch11-how-a-cortex-agent-works/11.6-example-11.2-call-the-agent-from-sql.sql) | Example 11.2: Call the agent from SQL in a scheduled job |  |

## Chapter 12: Tools — custom tools, code, MCP and actions

| File | Listing | Notes |
| --- | --- | --- |
| [`12.2-custom-tools.yaml`](ch12-tools-custom-tools-code-mcp/12.2-custom-tools.yaml) | Section 12.2 Custom tools | Fragment |
| [`12.2-example-12.1-the-procedure-behind-orderlookup.sql`](ch12-tools-custom-tools-code-mcp/12.2-example-12.1-the-procedure-behind-orderlookup.sql) | Example 12.1: The procedure behind OrderLookup |  |
| [`12.3-code-execution-and-the-coding.sql`](ch12-tools-custom-tools-code-mcp/12.3-code-execution-and-the-coding.sql) | Section 12.3 Code execution and the Coding Agent |  |
| [`12.4-mcp-connectors-reaching-other-systems.yaml`](ch12-tools-custom-tools-code-mcp/12.4-mcp-connectors-reaching-other-systems.yaml) | Section 12.4 MCP connectors: reaching other systems | Fragment |
| [`12.5-actions-need-approval.sql`](ch12-tools-custom-tools-code-mcp/12.5-actions-need-approval.sql) | Section 12.5 Actions need approval | Placeholders |
| [`12.5-example-12.2-the-planners-approval.sql`](ch12-tools-custom-tools-code-mcp/12.5-example-12.2-the-planners-approval.sql) | Example 12.2: The planner’s approval and the executing task |  |

## Chapter 13: Apps with the Agent SDK and APIs

| File | Listing | Notes |
| --- | --- | --- |
| [`13.2-streaming-an-answer-over-rest.py`](ch13-apps-with-the-agent-sdk/13.2-streaming-an-answer-over-rest.py) | Section 13.2 Streaming an answer over REST | Placeholders |
| [`13.3-example-13.1-keep-a-conversation.py`](ch13-apps-with-the-agent-sdk/13.3-example-13.1-keep-a-conversation.py) | Example 13.1: Keep a conversation in a thread | Fragment, Placeholders |
| [`13.4-example-13.2-start-a-background-run.py`](ch13-apps-with-the-agent-sdk/13.4-example-13.2-start-a-background-run.py) | Example 13.2: Start a background run and come back later | Fragment |

## Chapter 14: Multi-agent systems, MCP servers and Native Apps

| File | Listing | Notes |
| --- | --- | --- |
| [`14.3-the-managed-mcp-server.sql`](ch14-multi-agent-systems-mcp-servers/14.3-the-managed-mcp-server.sql) | Section 14.3 The managed MCP server |  |
| [`14.3-example-14.1-expose-the-agent-not-raw.sql`](ch14-multi-agent-systems-mcp-servers/14.3-example-14.1-expose-the-agent-not-raw.sql) | Example 14.1: Expose the agent, not raw SQL |  |
| [`14.4-example-14.2-find-runs-that-hit-their.sql`](ch14-multi-agent-systems-mcp-servers/14.4-example-14.2-find-runs-that-hit-their.sql) | Example 14.2: Find runs that hit their budget |  |

## Chapter 15: CoWork for business users

| File | Listing | Notes |
| --- | --- | --- |
| [`15.3-example-15.1-set-default-role-and-warehouse.sql`](ch15-cowork-for-business-users/15.3-example-15.1-set-default-role-and-warehouse.sql) | Example 15.1: Set default role and warehouse before a wave |  |
| [`15.5-example-15.2-measure-a-wave-gate.sql`](ch15-cowork-for-business-users/15.5-example-15.2-measure-a-wave-gate.sql) | Example 15.2: Measure a wave gate |  |

## Chapter 16: CoCo for builders

| File | Listing | Notes |
| --- | --- | --- |
| [`16.3-keeping-coco-inside-limits.sql`](ch16-coco-for-builders/16.3-keeping-coco-inside-limits.sql) | Section 16.3 Keeping CoCo inside limits |  |
| [`16.3-example-16.1-daily-coco-limits-per-surface.sql`](ch16-coco-for-builders/16.3-example-16.1-daily-coco-limits-per-surface.sql) | Example 16.1: Daily CoCo limits per surface | Placeholders |
| [`16.4-example-16.2-a-team-skill.md`](ch16-coco-for-builders/16.4-example-16.2-a-team-skill.md) | Example 16.2: A team skill as a file |  |

## Chapter 17: Security — guardrails, identity and the AI Gateway

| File | Listing | Notes |
| --- | --- | --- |
| [`17.2-cortex-ai-guardrails-a.sql`](ch17-security-guardrails-identity/17.2-cortex-ai-guardrails-a.sql) | Section 17.2 Cortex AI Guardrails |  |
| [`17.2-cortex-ai-guardrails-b.sql`](ch17-security-guardrails-identity/17.2-cortex-ai-guardrails-b.sql) | Section 17.2 Cortex AI Guardrails |  |
| [`17.2-example-17.1-start-in-log-mode.sql`](ch17-security-guardrails-identity/17.2-example-17.1-start-in-log-mode.sql) | Example 17.1: Start in log mode |  |
| [`17.3-knowing-when-an-agent.sql`](ch17-security-guardrails-identity/17.3-knowing-when-an-agent.sql) | Section 17.3 Knowing when an agent is acting |  |
| [`17.3-example-17.2-a-read-only-ceiling.sql`](ch17-security-guardrails-identity/17.3-example-17.2-a-read-only-ceiling.sql) | Example 17.2: A read-only ceiling for every business user |  |

## Chapter 18: Evaluation, observability and lineage

| File | Listing | Notes |
| --- | --- | --- |
| [`18.2-pin-everything-that-should.yaml`](ch18-evaluation-observability-and-lineage/18.2-pin-everything-that-should.yaml) | Section 18.2 Pin everything that should not move | Fragment |
| [`18.4-example-18.1-the-weekly-thumbs-down-report.sql`](ch18-evaluation-observability-and-lineage/18.4-example-18.1-the-weekly-thumbs-down-report.sql) | Example 18.1: The weekly thumbs-down report |  |
| [`18.5-example-18.2-can-the-support-agent-reach.sql`](ch18-evaluation-observability-and-lineage/18.5-example-18.2-can-the-support-agent-reach.sql) | Example 18.2: Can the support agent reach payroll? |  |

## Chapter 19: Cost governance

| File | Listing | Notes |
| --- | --- | --- |
| [`19.2-per-user-quotas.sql`](ch19-cost-governance/19.2-per-user-quotas.sql) | Section 19.2 Per-user quotas | Placeholders |
| [`19.2-example-19.1-who-hit-their-quota-this.sql`](ch19-cost-governance/19.2-example-19.1-who-hit-their-quota-this.sql) | Example 19.1: Who hit their quota this week? |  |
| [`19.3-example-19.2-unit-cost-per-use-case.sql`](ch19-cost-governance/19.3-example-19.2-unit-cost-per-use-case.sql) | Example 19.2: Unit cost per use case, month by month |  |

## Chapter 20: Fine-tuning with Cortex Training, and what comes next

| File | Listing | Notes |
| --- | --- | --- |
| [`20.1-example-20.1-is-fine-tuning-even.sql`](ch20-fine-tuning-with-cortex-training/20.1-example-20.1-is-fine-tuning-even.sql) | Example 20.1: Is fine-tuning even on the table? |  |
| [`20.3-example-20.2-swap-in-a-tuned-model.sql`](ch20-fine-tuning-with-cortex-training/20.3-example-20.2-swap-in-a-tuned-model.sql) | Example 20.2: Swap in a tuned model without touching callers | Placeholders |

## Appendix B: Agent specification templates

| File | Listing | Notes |
| --- | --- | --- |
| [`B.1-read-only-analytics-agent.yaml`](appendix-b-agent-specification-templates/B.1-read-only-analytics-agent.yaml) | B.1 Read-only analytics agent | Placeholders |
| [`B.2-grounded-support-agent.yaml`](appendix-b-agent-specification-templates/B.2-grounded-support-agent.yaml) | B.2 Grounded support agent | Placeholders |
| [`B.3-acting-agent-with-approval.yaml`](appendix-b-agent-specification-templates/B.3-acting-agent-with-approval.yaml) | B.3 Acting agent with approval | Placeholders |
| [`B.4-managed-mcp-server.sql`](appendix-b-agent-specification-templates/B.4-managed-mcp-server.sql) | B.4 Managed MCP server | Placeholders |
| [`B.5-agent-evaluation-configuration.yaml`](appendix-b-agent-specification-templates/B.5-agent-evaluation-configuration.yaml) | B.5 Agent evaluation configuration | Placeholders |
