# Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 13 · Example 13.1: Keep a conversation in a thread
# Listing as printed in the book. See ERRATA.md for any corrections.

import requests

BASE = "https://<account>.snowflakecomputing.com/api/v2/cortex/threads"
headers = {"Authorization": f"Bearer {token}"}

thread_id = requests.post(BASE, json={"origin_application": "support_console"},
                          headers=headers).json()["thread_id"]

first = ask(token, thread_id, 0, "What is the status of order MR-2026-0012345?")
parent = first["message_id"]          # take the ID from the final response event

ask(token, thread_id, parent, "Can the customer still return it?")
