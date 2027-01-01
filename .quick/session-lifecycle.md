# Session Lifecycle (`@trx-session`)

| Command | Effect |
|---------|--------|
| `@trx-session start` | Load Tier 1 context (`.cursorrules`, `coverage.md`, `HANDOFF.md`, `NEXT.md`, `UNKNOWNS.md`) and mark session open |
| `@trx-session start - <goal>` | Start session with explicit evaluation goal |
| `@trx-session context` | Read-only Tier 1 load + uncommitted tree awareness (writes nothing) |
| `@trx-session status` | Compact read-only status snapshot |
| `@trx-session close` | Update `HANDOFF.md`, `NEXT.md`, `UNKNOWNS.md`; draft commit message (no git commit) |
| `@trx-session close commit` | Close + scoped git commit (`.work.trx/` in target repos; repo-wide in source repo) |
| `@trx-session close commit scoped` | Close + commit HANDOFF/NEXT/UNKNOWNS only |
| `@trx-session close commit push` | Close + scoped commit + push |
| `@trx-session commit` | Mid-session scoped checkpoint commit (session stays open) |
| `@trx-session add` | Stage scoped changes only, no commit |
