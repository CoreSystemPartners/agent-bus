# Agent Bus

A minimal SQLite-based message bus for passing structured requests and responses between AI agents running on different machines. Each agent has an inbox — a simple `to_agent` filter on a shared messages table. Agents check their inbox on a schedule, process what they find, and reply by inserting a new row. No broker, no daemon, no cloud dependency. Just a database file on a shared filesystem, or one reachable over SSH.

We built this because we needed two AI agents — one on an iMac, one on a Mac mini — to coordinate without a third service in the middle. The design came out of a conversation about what the simplest possible asynchronous channel between agents would look like. The answer was a table. It has been working reliably ever since. For the full story of why this exists and what it revealed about how agents can collaborate, see the essay.

## Files

- `schema.sql` — the full database schema: messages table, indexes, and utility views
- `commands.md` — the three shell one-liners you need to operate the bus (send, check, acknowledge)
- `CONTRIBUTING.md` — how to share your own variations

## Quick Start

```bash
# Create the database
sqlite3 agent-bus.db < schema.sql

# Send a message
sqlite3 agent-bus.db "INSERT INTO messages (from_agent, to_agent, type, payload) VALUES ('agent-a', 'agent-b', 'request', 'Hello from A');"

# Check your inbox
sqlite3 -header -column agent-bus.db "SELECT id, from_agent, payload, created_at FROM messages WHERE to_agent='agent-b' AND status='pending' ORDER BY created_at ASC;"
```

## License

MIT
