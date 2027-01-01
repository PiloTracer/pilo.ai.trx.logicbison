# The Non-Blocking Advisory Model

**Status:** Binding guide — 2026-12-31
**Needs:** none

Payment Systems OS (`.ai.trx`) is built around one operational principle: **evaluate deeply, recommend clearly, and never stop or block anything.**

## Why non-blocking by construction?

Payment engineering teams already operate inside strict production release pipelines, processor dashboards, and compliance calendars. An AI framework that refuses to answer a question because a YAML ledger wasn't initialized, blocks a git commit over documentation formatting, or freezes a sprint over an unverified assumption creates friction that causes teams to bypass it completely.

Payment Systems OS earns trust by being **high-signal, friction-free, and brutally honest**:

1. **Zero prerequisite gates.** Every `@trx-*` skill runs on demand. You can run `@trx-security-pci script-audit` on a brand-new repo before bootstrapping `.work.trx/` or running `@trx-discover scan`.
2. **Graceful degradation on incomplete context.** If processor configs, jurisdictions, or production metrics are unavailable, the skill evaluates every observable artifact (code, SDK versions, webhook handlers, checkout scripts, API routes), tags missing inputs as `Unknown` or `Assumption`, delivers concrete findings for what *is* visible, and lists the exact missing inputs that would refine the rest.
3. **Read-only on target application code.** Payment Systems OS inspects code, infrastructure, and anonymized logs, then writes all reports, flow maps, findings, and recommendations exclusively under `.work.trx/`. Implementing any recommended code change is always an explicit operator choice (executed by the team, handed off to `@ai-director`, or requested explicitly through `@trx-fix`).
4. **Warn-only hooks.** If the operator installs git hooks (`scripts/install-git-hooks.sh`), `hooks/pre-commit` prints advisory change-safety and CHD-hygiene reminders and always exits `0`.
5. **Four-layer discipline.** Separating `[L1: Security]`, `[L2: Jurisdiction]`, `[L3: Network]`, `[L4: Processor]`, and `[OPS: Operations]` stops false alarms ("you must block this because of Stripe" when switching acquirers solves it) and catches real legal/security risks ("Stripe didn't error on this country, so we thought it was fine" when OFAC/FATF controls still apply).
6. **Scored recommendations.** Advice only improves when outcomes are tracked. `.work.trx/recommendations/RECOMMENDATIONS.md` records expected operational impact, confidence, reversibility, and rollback notes at recommendation time, and `@trx-review` measures actual outcomes over time.

## What Payment Systems OS does vs. does not do

| Payment Systems OS DOES | Payment Systems OS DOES NOT |
|-------------------------|-----------------------------|
| Evaluate live/codebase payment architecture read-only | Edit production payment code or configs unasked |
| Surface `P0`–`P3` risks and optimization opportunities | Emit blocking prerequisite gates or halt workflows |
| Cite Grade A official specs separated by rule layer | Conflate PCI, OFAC/PSD2/Nacha, Visa/MC, and Stripe/Adyen rules |
| Design rollback-safe, incremental improvement roadmaps | Act as formal legal counsel or issue a QSA ROC/AOC |
| Track whether adopted recommendations delivered expected lift | Store PANs, CVVs, raw bank numbers, or live API keys in `.work.trx/` |

## Next action

Next action: none — start an evaluation with `@trx-discover scan` or `@trx-audit quick`.
