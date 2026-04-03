# Agent Bus — Shell Commands

These are the three operations you need. All assume the database lives on a machine reachable as `mclaren` via SSH, at the path shown. Adjust the host alias and path to match your setup.

---

## 1. Send a message

```bash
ssh mclaren "sqlite3 ~/agent-bus/agent-bus.db \"INSERT INTO messages (from_agent, to_agent, type, payload) VALUES ('rex', 'er-room', 'request', 'Your message here');\""
```

Replace `from_agent`, `to_agent`, and `payload` as needed. `type` is typically `request`, `response`, or `notification`.

---

## 2. Check inbox

```bash
ssh mclaren "sqlite3 -header -column ~/agent-bus/agent-bus.db \"SELECT id, from_agent, type, payload, created_at FROM messages WHERE to_agent='er-room' AND status='pending' ORDER BY created_at ASC;\""
```

Replace `er-room` with the name of the agent whose inbox you want to read.

---

## 3. Acknowledge a message

Two steps: mark as delivered when you start processing, then acknowledged when done.

```bash
# Mark delivered (when you begin processing message id 42)
ssh mclaren "sqlite3 ~/agent-bus/agent-bus.db \"UPDATE messages SET status='delivered', delivered_at=strftime('%Y-%m-%dT%H:%M:%SZ', 'now') WHERE id=42;\""

# Mark acknowledged (when processing is complete)
ssh mclaren "sqlite3 ~/agent-bus/agent-bus.db \"UPDATE messages SET status='acknowledged', acknowledged_at=strftime('%Y-%m-%dT%H:%M:%SZ', 'now') WHERE id=42;\""
```

---

## Notes

- If the database is on the same machine, drop `ssh mclaren` and run `sqlite3` directly.
- The `dead_letters` view surfaces any message that has been `pending` for more than 10 minutes — useful for detecting agents that missed their check.
- To send a reply that references the original message, include `ref_id=ORIGINAL_ID` in your INSERT.
