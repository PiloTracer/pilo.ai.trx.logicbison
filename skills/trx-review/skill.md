---
name: trx-review
description: >-
  Periodic advisory review of Payment Systems OS evaluations: tracks which
  recommendations were adopted vs deferred vs declined, measures real
  post-improvement operational outcomes (auth rate lift, dispute drop, PCI scope
  reduction, reconciliation drift), audits source freshness across Layers 1-4,
  and scores advisory calibration in .work.trx/recommendations/RECOMMENDATIONS.md.
  Zero blocking gates. Use trx-review weekly, monthly, quarterly, or status.
---

# trx-review — Recommendation Outcomes, Freshness & Calibration Review

**Purpose:** Close the feedback loop so payment recommendations become measurably more accurate over time — tracking what shipped, what actually moved the needle, and which regulatory/network/processor references need re-verification.

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): zero prerequisite gates; reports missing ledgers cleanly without stopping; never blocks work.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): applies to periodic review reports written to `.work.trx/reports/YYYYMMDD-review-<cadence>.md`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-review weekly` | Fast pulse: new/resolved `P0`/`P1` findings, overdue recommendation review dates, recent operational anomalies |
| `@trx-review monthly` | Coverage audit (`coverage.md`), source freshness check (`docs/sources/verified-sources.md` + dynamic OFAC/FATF reminder), and adoption status update for open `R-NNN` rows |
| `@trx-review quarterly` | Full **Recommendation Outcome Audit & Calibration**: score every adopted `R-NNN` past its `Review by` date (`hit` / `partial` / `miss` / `unclear`), update the Calibration table in `RECOMMENDATIONS.md`, identify repeating miss patterns, and recommend next quarter's highest-ROI payment focus |
| `@trx-review status` | Read-only snapshot of coverage across Layers 1–4 + Ops, open findings count, and overdue recommendation reviews |

**Default:** `status`.

---

## Review Protocol

1. **Read Advisory Memory (if present):** `.work.trx/coverage.md`, `.work.trx/findings/findings-register.md`, `.work.trx/recommendations/RECOMMENDATIONS.md`, `.work.trx/plans/UNKNOWNS.md`, and `docs/sources/verified-sources.md`.
2. **Adoption & Evidence Reconciliation:**
   - Update `findings-register.md` states (`open` → `mitigated` / `resolved` / `accepted`) only with observed code/telemetry evidence (`path:L<n>` or measured metric).
   - Never rewrite historical scored `R-NNN` rows — append superseding rows when strategy changes.
3. **Source Freshness Audit (`monthly` / `quarterly`):**
   - Flag OFAC & FATF as dynamic (verify live on every compliance touchpoint).
   - Flag any Layer 3 (Visa/Mastercard/Amex/EMVCo) or Layer 4 (Stripe/Adyen/PayPal) reference older than 6 months, and any Layer 1/2 spec (PCI DSS / EBA PSD2 / Nacha) older than 12 months.
4. **Calibration Scoring (`quarterly`):**
   - For each adopted `R-NNN` past `Review by`, score `Outcome` (`hit` | `partial` | `miss` | `unclear`) against its recorded `Expected operational impact`, and write a one-line `Lesson` about the *advisory reasoning*.
   - Update the `Calibration` table per layer (`Gap = Mean confidence - Hit rate`). When a layer has fewer than 3 scored rows, record `insufficient scored rows` and draw no statistical conclusion.
5. **Persist & Report:** write `.work.trx/reports/YYYYMMDD-review-<cadence>.md` (when `.work.trx/` exists) and refresh `.work.trx/plans/NEXT.md`.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`.
