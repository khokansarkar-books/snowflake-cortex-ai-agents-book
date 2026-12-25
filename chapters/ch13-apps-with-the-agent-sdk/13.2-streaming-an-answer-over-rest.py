# Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 13 · Section 13.2 Streaming an answer over REST
# Listing as printed in the book. See ERRATA.md for any corrections.

import json, requests

URL = ("https://<account>.snowflakecomputing.com/api/v2/"
       "databases/AI_DB/schemas/AGENTS/agents/SUPPORT_AGENT:run")

def ask(token, thread_id, parent_id, text):
    body = {
        "thread_id": thread_id,
        "parent_message_id": parent_id,
        "messages": [{"role": "user", "content": [{"type": "text", "text": text}]}],
    }
    headers = {"Authorization": f"Bearer {token}", "Accept": "text/event-stream"}
    with requests.post(URL, json=body, headers=headers, stream=True) as r:
        r.raise_for_status()
        event = None
        for line in r.iter_lines(decode_unicode=True):
            if line.startswith("event:"):
                event = line.split(":", 1)[1].strip()
            elif line.startswith("data:") and event == "response.text.delta":
                print(json.loads(line[5:])["text"], end="", flush=True)
            elif line.startswith("data:") and event == "response":
                return json.loads(line[5:])   # final, complete response
