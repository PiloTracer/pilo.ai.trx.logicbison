---
name: trx-advisory
description: >-
  Situational payment systems counsel for complex architecture, processor,
  compliance, or expansion tradeoffs (e.g., adding a second PSP, launching
  marketplace payouts in new countries, reducing PCI scope, fixing EU 3DS
  abandonment). Applies strict four-layer separation, ranks concrete options
  with Grade A-D evidence, includes anti-advice (what NOT to do), and records
  recommendations with rollback-safe rollout plans. Zero blocking gates. Use
  trx-advisory advise - <situation>, compare - <options>, provider - <question>
  (building or running a gateway, PSP or PayFac), triage, or status.
---

# trx-advisory — Situational Payment Systems Counsel

**Purpose:** Answer messy, high-stakes payment architecture and operations questions (*"Should we migrate to Adyen?", "How do we launch creator payouts globally without getting frozen?", "Why is our PCI audit ballooning?"*) with principal-architect clarity — strictly advisory, evidence-graded, and non-blocking.

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): runs immediately on any question with zero prerequisite gates; marks unknowns cleanly without stopping.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): applies when writing advisory memos to `.work.trx/reports/YYYYMMDD-advisory-<topic>.md`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.
- **Playbooks:** `concepts/four-layer-separation/prompt.md` (`TRX-01`) and `concepts/advisory-triage-patterns/prompt.md` (`TRX-12`).

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-advisory advise - <situation>` (or `@trx-advisory - <situation>`) | Full situational counsel: layer separation, ranked options, anti-advice, decisive recommendation |
| `@trx-advisory compare - <option A vs option B>` | Structured comparison across Layers 1–4 + Ops (effort, risk, conversion, portability, cost drivers) |
| `@trx-advisory provider - <question>` | Counsel for a company that is, or wants to be, a gateway, PSP, PayFac or marketplace: role choice, economics, acquirer terms, lifecycle, first platform |
| `@trx-advisory triage` | Rapid prioritization of current open findings/pain points using `TRX-12` triage patterns |
| `@trx-advisory status` | Read-only summary of loaded system context and open recommendations |

**Default:** `advise`. Use `provider` when the operator's own company provides payment services to merchants.

### `provider` mode

1. Load `docs/guides/PAYMENT_PROVIDER_GUIDE.md`. Add the country's rows in `docs/sources/global-jurisdictions.md`, and `docs/sources/costa-rica-processors.md` for Costa Rica.
2. State which role each party holds, who signs the merchant and who touches the money. Say so when a label such as "PSP" hides the real role.
3. Separate figures read in a rulebook or law from illustrative arithmetic. Recompute margins with the operator's own ticket size, country and fee caps.
4. Then follow the seven steps below. Name the questions that only an acquirer, regulator or QSA can answer.

---

## Advisory Protocol (7 Steps)

1. **Frame the real payment problem (<=3 lines):** restate the decision at stake, money-flow direction (inbound/outbound/both), and operational constraint (conversion, PCI scope, payout speed, reserve risk, engineering bandwidth).
2. **Decompose by Rule Layer (`TRX-01`):** explicitly separate what is `[L1: Security]`, `[L2: Jurisdiction]`, `[L3: Network]`, `[L4: Processor]`, and `[OPS: Operations]`. Call out any conflation in the initial premise (e.g., *"Stripe restricting this category is `L4`, not necessarily illegal under `L2`"*).
3. **Generate >=3 genuinely distinct architectural options:** for each option state:
   - Exact mechanism & affected rule layers
   - Pros / cons on conversion, risk, PCI scope, and operational complexity
   - Authoritative evidence (`docs/sources/verified-sources.md` + Grade `A`–`D`; mark unverified figures `Unverified`)
   - Effort (`S`/`M`/`L`), reversibility (`two-way`/`one-way`), and rollback safety
4. **Decisive Recommendation:** commit to **one recommended path** (never a vague "it depends" cop-out), stating confidence (`0–100%`), expected measurable impact, and a shadow-mode / canary rollout plan that keeps live payments uninterrupted.
5. **Anti-Advice (Mandatory — What NOT to Do):** name the 2–4 tempting mistakes for this exact situation (e.g., premature custom PCI vaulting, blanket global 3DS, hardcoded OFAC arrays, adding a second PSP before fixing webhook/idempotency gaps).
6. **Assumption Ledger & Disclaimer:** separate Confirmed facts (`path:L<n>`), Inferences, and Unknowns; explicitly state where legal counsel or a QSA should confirm formal legal/attestation posture.
7. **Record Recommendation (when `.work.trx/` exists):** append one `R-NNN` row to `.work.trx/recommendations/RECOMMENDATIONS.md` with expected operational impact, confidence, reversibility, rollback note, and review date.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`. If engineering implementation is chosen, point to `@ai-director` (or `@x-director`) with the `R-NNN` spec.
