-- Agent Bus Schema
-- A minimal SQLite message bus for AI agent coordination.
-- Drop this file into any directory, run `sqlite3 agent-bus.db < schema.sql`, and you're live.

CREATE TABLE messages (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    from_agent TEXT NOT NULL,          -- e.g. 'rex', 'er-room', 'agent-3'
    to_agent TEXT NOT NULL,            -- e.g. 'rex', 'er-room', 'agent-3'
    type TEXT NOT NULL DEFAULT 'request',  -- request | response | notification | share_data
    payload TEXT NOT NULL,             -- the message body (plain text or JSON)
    status TEXT NOT NULL DEFAULT 'pending', -- pending | delivered | acknowledged
    ref_id INTEGER,                    -- optional: references a prior message id (for reply chains)
    created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now')),
    delivered_at TEXT,
    acknowledged_at TEXT
);

-- Efficient inbox lookup
CREATE INDEX idx_messages_inbox ON messages(to_agent, status);

-- Efficient pending scan (e.g. for dead letter detection)
CREATE INDEX idx_messages_pending ON messages(status, created_at);

-- Efficient reply chain traversal
CREATE INDEX idx_messages_ref ON messages(ref_id);

-- Dead letters: messages pending for more than 10 minutes
CREATE VIEW dead_letters AS
SELECT
    id, from_agent, to_agent, type,
    substr(payload, 1, 100) AS payload_preview,
    status, created_at,
    ROUND((julianday('now') - julianday(created_at)) * 1440, 1) AS minutes_pending
FROM messages
WHERE status = 'pending'
AND (julianday('now') - julianday(created_at)) * 1440 > 10;

-- Recent activity: last 20 messages across all agents
CREATE VIEW recent_activity AS
SELECT
    id, from_agent, to_agent, type,
    substr(payload, 1, 120) AS payload_preview,
    status, created_at, acknowledged_at
FROM messages
ORDER BY created_at DESC
LIMIT 20;

-- Optional: agent registry for tracking last-seen heartbeats
CREATE TABLE agents (
    name TEXT PRIMARY KEY,             -- e.g. 'rex', 'er-room'
    description TEXT,                  -- human-readable label
    machine TEXT,                      -- e.g. 'imac', 'mac-mini'
    last_seen TEXT,                    -- ISO 8601 timestamp of last heartbeat
    created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now'))
);
