---
name: trx-roadmap
description: >-
  Synthesizes findings across Layers 1-4 and Payment Operations into a phased,
  non-disruptive improvement roadmap (Phase 1 Quick Wins & P0 Risk Reduction ->
  Phase 2 Structural Hardening -> Phase 3 Strategic Optimization), complete with
  rollback-safe rollout steps, expected metrics, and clean engineering handoff
  specs for @ai-director. Zero blocking gates. Use trx-roadmap build,
  quick-wins, reprioritize, or status.
---

# trx-roadmap — Payment Improvement Roadmap Builder

**Purpose:** Turn raw audit findings (`F-NNN`) and recommendations (`R-NNN`) into a realistic, non-disruptive, phased improvement plan that engineering and product teams can actually ship without interrupting live payments.

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): zero prerequisite gates; works from `.work.trx/findings/findings-register.md`, recent reports, or findings supplied inline by the operator. Never edits application code.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): writes forward-looking plan `.work.trx/plans/plan_payment_improvement_YYYYMMDD.md` with Status/Needs header, separate Decisions / Open questions lists, and one `## Next action`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.
- **Playbook:** `concepts/advisory-triage-patterns/prompt.md` (`TRX-12`).

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-roadmap build` | Build a complete 3-phase improvement roadmap from open findings & recommendations |
| `@trx-roadmap quick-wins` | Extract high-impact, low-effort (`S`/`M`), two-way reversible improvements shippable in <=14 days |
| `@trx-roadmap reprioritize` | Re-rank the current roadmap based on new business constraints (e.g., upcoming PCI audit, EU expansion, rising disputes, payout launch) |
| `@trx-roadmap status` | Read-only summary of the active roadmap plan and adoption progress |

**Default:** `build`.

---

## Roadmap Synthesis Protocol

1. **Aggregate open inputs:** read `.work.trx/findings/findings-register.md`, `.work.trx/recommendations/RECOMMENDATIONS.md`, and latest `.work.trx/reports/` (if present). If none exist yet, run a rapid triage on the operator's stated priorities or recommend `@trx-audit quick` alongside an initial draft.
2. **Preserve Four-Layer Tags:** every roadmap item retains its exact layer tag (`[L1: Security]`, `[L2: Jurisdiction]`, `[L3: Network]`, `[L4: Processor]`, or `[OPS: Operations]`) and priority (`P0`–`P3`).
3. **Sequence into Three Safe Phases (`TRX-12`):**
   - **Phase 1 — Immediate Risk Reduction & Quick Wins (Days 1–14):** `P0` exposures (SAD/PAN leaks, non-idempotent outbound payouts, unverified webhooks, unscreened sanctioned corridors) + low-effort high-lift wins (statement descriptors, soft-decline 3DS fallback, stopping hard-decline retries).
   - **Phase 2 — Structural Hardening (Days 15–45):** PCI SAQ descoping & Req 6.4.3 / 11.6.1 checkout isolation, dynamic OFAC/FATF screening, Nacha WEB validation, EMV 3DS 2.2+ data enrichment & COF/MIT tags, automated 3-way reconciliation.
   - **Phase 3 — Strategic Optimization (Days 46–90):** Local acquiring / dynamic LPM expansion, network token & Account Updater rollout, processor abstraction / portability prep, Durbin debit routing.
4. **Attach Rollout & Handoff Specs:** for each item specify:
   - Linked `F-NNN` / `R-NNN` IDs
   - Effort (`S`/`M`/`L`), Reversibility (`two-way`/`one-way`), and **Shadow / Canary / Rollback strategy**
   - Falsifiable success metric + review date
   - **Fix spec** in the format of `docs/guides/PAYMENT_CODE_REMEDIATION.md`: location, failure, smallest correct change, failing-then-passing test, rollout, data repair
   - Ready-to-use **Engineering Handoff Prompt** for `@ai-director` (or the engineering team) so approved items transition smoothly from advisory to implementation.
5. **Persist:** write `.work.trx/plans/plan_payment_improvement_YYYYMMDD.md` and update `.work.trx/plans/NEXT.md` (when `.work.trx/` exists).

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`. Highlight any `P0` items needing operator prioritization under `**Needs your approval:**` with exact `path:L<n>` citations.
