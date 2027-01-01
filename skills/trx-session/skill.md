---
name: trx-session
description: >-
  Session open, close, context, status, and scoped git checkpoints for Payment
  Systems OS. Commit scope follows repo role: repo-wide in the Payment Systems OS
  source repo; .work.trx/ only in consumer projects. Never commits or pushes
  unless explicitly invoked with commit or push. Zero blocking gates. Verbs:
  start, close, close commit [scoped] [push], commit [push], add, context, status.
---

# trx-session

**Purpose:** Bookend payment evaluation sessions cleanly so the next session picks up with exact context and zero re-explaining.

**Non-blocking advisory contract:** adheres to `skills/SKILL_DEPENDENCIES.md` § Non-blocking advisory contract. Missing `.work.trx/` files never block `start`, `context`, or `status` — report what is absent and continue.

**Hard rules:**
- **Default `close`:** updates `.work.trx/context/HANDOFF.md`, `.work.trx/plans/NEXT.md`, `.work.trx/plans/UNKNOWNS.md`, and drafts a commit message — **never** runs `git commit` or `git push` unless the invocation explicitly includes `commit` or `push`.
- **CHD & Secret hygiene check (mandatory before any `commit`):** scan staged/in-scope `.work.trx/` files via `bash <framework-root>/scripts/advisory-verify.sh` to verify zero PANs, CVVs, raw bank account numbers, or live secret keys (`sk_live_*`, `whsec_*`) are about to be committed. If a suspected secret/PAN is found, surface it clearly and pause before committing that secret so the operator can redact it.
- **No AI attribution:** follow the Axioms block in `.cursorrules` (zero `Co-authored-by:` trailers or model watermarks).
- **Operator handoff:** close every operator-facing report per the Operator handoff contract in `skills/SKILL_DEPENDENCIES.md`.

---

## Repo-Role Scope Rule

```bash
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
if [ -f "$ROOT/skills/trx-session/skill.md" ]; then ROLE=source; else ROLE=target; fi
```

| Role | Commit Scope |
|------|--------------|
| **source** (Payment Systems OS framework repo) | All safe changes repo-wide (`git add -A`) |
| **target** (consumer payment application repo) | **`.work.trx/` only** (`git add -A -- .work.trx` and `git commit -m "<msg>" -- .work.trx`) — never stages or commits target application code |
| **`close commit scoped`** (either role) | `HANDOFF.md`, `NEXT.md`, `UNKNOWNS.md` (+ paths explicitly named in the close summary) |

---

## Parse invocation

| User says | Verb | Git action |
|-----------|------|------------|
| `@trx-session start [- <goal>]` | start | none |
| `@trx-session context` | context | none (strictly read-only, uncommitted-aware) |
| `@trx-session status` | status | none (compact read-only snapshot) |
| `@trx-session close` | close | draft commit message only |
| `@trx-session close commit [scoped]` | close | run scoped `git add` + `git commit` |
| `@trx-session close [commit] push` | close | run scoped `git add` + `git commit` + `git push` |
| `@trx-session commit [push]` | commit | mid-session scoped checkpoint (no HANDOFF/NEXT rewrite; session stays open) |
| `@trx-session add` | add | stage commit scope only, show draft message |

---

## Start protocol (`start` / `context`)

1. Read Tier 1 context (`START_HERE.md` § 3):
   - `.cursorrules`
   - `.work.trx/coverage.md` (if present — shows evaluated vs. unevaluated layers)
   - `.work.trx/context/HANDOFF.md` (if present)
   - `.work.trx/plans/NEXT.md` (if present)
   - `.work.trx/plans/UNKNOWNS.md` (if present)
2. Capture git snapshot (`git status -sb`, `git log -1 --oneline` when inside a git repo).
3. In `start` mode (not `context`), update the `HANDOFF.md` status header to `Open — <today> — goal: <goal>` (if `.work.trx/` exists) and write `.work.trx/active-ref` if a `TRX-NNN` ref is known.
4. Emit a concise summary: evaluation coverage across Layers 1–4 + Ops, active `P0`/`P1` findings count, next recommended evaluation, and open unknowns.

---

## Close protocol (`close`)

1. Audit working tree (`git status -sb`) and run `advisory-verify.sh` to confirm zero CHD/secret leaks in `.work.trx/`.
2. Update `.work.trx/context/HANDOFF.md` (applying `CONVENTIONS.md` § 8 Context budget: move older session blocks to `HANDOFF.archive.md`, never delete).
3. Update `.work.trx/plans/NEXT.md` and `.work.trx/plans/UNKNOWNS.md` (move resolved narration/rows to sibling `.archive.md` files).
4. Remove `.work.trx/active-ref` if present.
5. Draft commit message (`TRX-123: subject` when ref known, else `type: subject`; <=72 chars, imperative, no attribution).
6. Only if invocation includes `commit` or `push`: run scoped `git add` + `git commit` (and `git push` if requested), then verify with `git log -1 --oneline` and `git status -sb`.
7. Emit completion checklist and close per the Operator handoff contract.

---

## Completion

| # | Check | Result |
|---|-------|--------|
| 1 | Tier 1 files read (or missing status reported without blocking) | |
| 2 | Zero CHD/secrets verified in `.work.trx/` (`advisory-verify.sh`) | |
| 3 | HANDOFF / NEXT / UNKNOWNS updated (`close` mode) or untouched (`context`/`status`/`commit`) | |
| 4 | Commit message shown; git executed only when explicitly requested | |
