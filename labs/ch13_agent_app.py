"""Snowflake Cortex AI & Agents · Lab for Chapter 13: Apps with the Agent SDK

Listings: 13.2 (streaming over REST), Example 13.1 (threads), Example 13.2 (background run).
The book prints these as three fragments; this file joins them into one program that
runs. See ERRATA.md, item 12.

It calls AI_DB.AGENTS.SUPPORT_AGENT, which ch12_tools_and_actions.sql creates.

Set two environment variables first:

    SNOWFLAKE_ACCOUNT_URL   https://<account>.snowflakecomputing.com
    SNOWFLAKE_PAT           a programmatic access token for a user who holds
                            AI_PLATFORM_ADMIN (or any role with USAGE on the agent)

Then:

    python labs/ch13_agent_app.py            # streaming answer, then a follow-up in the same thread
    python labs/ch13_agent_app.py --background
"""
from __future__ import annotations

import argparse
import json
import os
import sys

import requests

ACCOUNT_URL = os.environ.get("SNOWFLAKE_ACCOUNT_URL", "").rstrip("/")
TOKEN = os.environ.get("SNOWFLAKE_PAT", "")
AGENT = os.environ.get("CORTEX_AGENT", "AI_DB.AGENTS.SUPPORT_AGENT")

db, schema, name = AGENT.split(".")
URL = f"{ACCOUNT_URL}/api/v2/databases/{db}/schemas/{schema}/agents/{name}:run"
THREADS_URL = f"{ACCOUNT_URL}/api/v2/cortex/threads"


def headers(stream: bool = False) -> dict:
    h = {"Authorization": f"Bearer {TOKEN}", "Content-Type": "application/json"}
    if stream:
        h["Accept"] = "text/event-stream"
    return h


# 13.2 Streaming an answer over REST (as printed, with the URL and token passed in)
def ask(token, thread_id, parent_id, text):
    body = {
        "thread_id": thread_id,
        "parent_message_id": parent_id,
        "messages": [{"role": "user", "content": [{"type": "text", "text": text}]}],
    }
    headers = {"Authorization": f"Bearer {token}", "Accept": "text/event-stream"}
    with requests.post(URL, json=body, headers=headers, stream=True, timeout=120) as r:
        r.raise_for_status()
        event = None
        for line in r.iter_lines(decode_unicode=True):
            if not line:
                continue
            if line.startswith("event:"):
                event = line.split(":", 1)[1].strip()
            elif line.startswith("data:") and event == "response.text.delta":
                print(json.loads(line[5:])["text"], end="", flush=True)
            elif line.startswith("data:") and event == "response":
                print()
                return json.loads(line[5:])   # final, complete response
    return None


# Example 13.1: Keep a conversation in a thread
def new_thread() -> str:
    r = requests.post(THREADS_URL, json={"origin_application": "support_console"},
                      headers=headers(), timeout=30)
    r.raise_for_status()
    return r.json()["thread_id"]


def conversation() -> None:
    thread_id = new_thread()
    print(f"Thread {thread_id}\n")
    print("Q: What is the status of order MR-2026-0012345?\nA: ", end="")
    first = ask(TOKEN, thread_id, 0, "What is the status of order MR-2026-0012345?")
    if not first:
        sys.exit("No final response event. Check the agent name and your token.")
    # The field holding the message ID can differ by release: the book uses message_id.
    parent = first.get("message_id") or first.get("metadata", {}).get("message_id")
    print("\nQ: Can the customer still return it?\nA: ", end="")
    ask(TOKEN, thread_id, parent, "Can the customer still return it?")


# Example 13.2: Start a background run and come back later
def background() -> None:
    thread_id = new_thread()
    body = {
        "thread_id": thread_id,
        "parent_message_id": 0,
        "background": True,
        "messages": [{"role": "user", "content": [{"type": "text",
            "text": "Summarise the returns policy for electronics in five bullet points."}]}],
    }
    run = requests.post(URL, json=body, headers=headers(), timeout=60).json()
    print(json.dumps(run, indent=2))   # identifiers for the background run; read the thread later


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("--background", action="store_true", help="start a background run (Example 13.2)")
    args = p.parse_args()
    if not ACCOUNT_URL or not TOKEN:
        sys.exit("Set SNOWFLAKE_ACCOUNT_URL and SNOWFLAKE_PAT first (see the top of this file).")
    background() if args.background else conversation()


if __name__ == "__main__":
    main()
