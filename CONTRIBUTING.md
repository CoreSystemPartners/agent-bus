# Contributing

This repo documents one working implementation of the Agent Bus pattern — SQLite, SSH, shell one-liners. It is intentionally minimal.

If you have built a variation — a different transport, a different database, a wrapper in Python or Go, a version that runs on shared NFS or over HTTP — we would like to see it. Open a PR or an issue describing what you changed and why. The goal is to collect the design space, not to converge on a single canonical implementation.

A few things that would be useful to document in any contribution:
- What problem the variation solves that the base design does not
- What you gave up to get there
- Whether it is running in production

There is no code style requirement and no test suite. The only requirement is that the design could be explained to someone in five minutes.
