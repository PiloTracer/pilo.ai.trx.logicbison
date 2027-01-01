---
name: trx-sources
description: >-
  Curate, verify, grade (A-D), and check freshness of official payment
  specifications, regulatory portals, card network rulebooks, and processor
  documentation separated strictly by Rule Layer. Anchored to
  docs/sources/verified-sources.md and .work.trx/research/sources.md.
  Zero blocking gates. Use trx-sources list, find - <topic>, add - <source>,
  check-freshness, or status.
---

# trx-sources — Official Payment Source Catalog & Freshness Auditor

**Purpose:** Keep every Payment Systems OS evaluation grounded in verifiable, live, **Grade A** official standards and regulations — never model memory or undated blog posts.

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): never blocks evaluations if a source is stale — flags staleness transparently and marks unverified thresholds `Unverified`.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): applies when updating `.work.trx/research/sources.md`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.

**Canonical primary catalog:** `docs/sources/verified-sources.md` (15 foundational Grade A portals across Layers 1–4) · **Country and region atlas:** `docs/sources/global-jurisdictions.md` · **Project supplement:** `.work.trx/research/sources.md`.

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-sources list` | Display active sources grouped by Rule Layer (`L1`, `L2`, `L3`, `L4`, `OPS`) with grade and freshness |
| `@trx-sources find - <topic>` | Locate authoritative Grade A/B sources for a payment topic (e.g. `Visa CE 3.0`, `PCI 6.4.3`, `Nacha WEB`, `Stripe Connect`) and assign rule layer + grade |
| `@trx-sources add - <source>` | Record a project-specific verified source (acquirer bulletin, processor changelog, regional regulation) in `.work.trx/research/sources.md` with layer tag, date, freshness window, and grade |
| `@trx-sources check-freshness` | Audit all entries in `docs/sources/verified-sources.md` and `.work.trx/research/sources.md` against `CONVENTIONS.md` § 5 freshness windows (flagging dynamic OFAC/FATF lists and expired 6/12-month entries) |
| `@trx-sources status` | Read-only summary: source counts by layer, Grade A coverage, and stale/dynamic refresh reminders |

**Default:** `list`.

---

## Execution Protocol

1. **Read catalog:** load `docs/sources/verified-sources.md` and (if present) `.work.trx/research/sources.md`. For `find` on a country or regulator, search `docs/sources/global-jurisdictions.md` first.
2. **Enforce layer separation:** every entry MUST belong to one primary layer (`[L1: Security]`, `[L2: Jurisdiction]`, `[L3: Network]`, `[L4: Processor]`, or `[OPS: Operations]`). Never mix processor policies with statutory regulations.
3. **Grade honestly (`CONVENTIONS.md` § 5):**
   - **A:** PCI SSC, EMVCo, Visa/Mastercard/Amex official hubs, OFAC, FATF, EBA, Nacha, Stripe/Adyen/PayPal first-party docs, or directly observed codebase/telemetry.
   - **B:** Named methodology-backed industry studies / benchmark reports.
   - **C:** Vendor marketing blogs, consultancies, single anecdotes (must corroborate with Grade A before carrying a `P0`/`P1` recommendation).
   - **D:** Undated claims or model memory (never authoritative; mark `Unverified`).
4. **Freshness check (`check-freshness`):**
   - Atlas rows → report the count by check mark (`Read` / `Extract` / `Portal` / `Manual`), anything past its window, and change-calendar dates in the next 180 days. Only reading the primary clause raises a row to `Read`.
   - OFAC & FATF → always flag `verify live at evaluation time`.
   - Network rules & processor APIs/restricted lists → flag if verified >6 months ago.
   - PCI DSS / PSD2 / Nacha → flag if verified >12 months ago.
5. **CHD/secret hygiene:** never store private processor contract credentials, API keys, or merchant secrets inside `.work.trx/research/sources.md`.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`.
