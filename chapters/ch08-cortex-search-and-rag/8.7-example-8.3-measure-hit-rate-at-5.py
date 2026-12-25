# Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 8 · Example 8.3: Measure hit rate at 5
# Listing as printed in the book. See ERRATA.md for any corrections.

from snowflake.core import Root

svc = (Root(session).databases["AI_DB"].schemas["SEARCH"]
       .cortex_search_services["POLICY_SEARCH"])

questions = session.table("AI_DB.EVAL.POLICY_QUESTIONS").collect()
hits = 0
for q in questions:
    resp = svc.search(query=q["QUESTION_TEXT"],
                      columns=["source_file", "chunk_no"], limit=5)
    found = {(r["source_file"], r["chunk_no"]) for r in resp.results}
    hits += (q["EXPECTED_FILE"], q["EXPECTED_CHUNK_NO"]) in found

print(f"Hit rate at 5: {hits / len(questions):.0%}")
