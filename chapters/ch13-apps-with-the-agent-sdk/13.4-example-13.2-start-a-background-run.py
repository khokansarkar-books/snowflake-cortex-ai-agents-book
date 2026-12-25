# Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 13 · Example 13.2: Start a background run and come back later
# Listing as printed in the book. See ERRATA.md for any corrections.

body = {
    "thread_id": thread_id,
    "parent_message_id": parent,
    "background": True,
    "messages": [{"role": "user", "content": [{"type": "text",
        "text": "Build the monthly performance pack for all 42 stores in the west region."}]}],
}
run = requests.post(URL, json=body, headers=headers).json()
print(run)   # identifiers for the background run; poll or read the thread later
