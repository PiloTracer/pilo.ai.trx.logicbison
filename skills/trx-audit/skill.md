---
name: trx-audit
description: >-
  Holistic, non-blocking payment system evaluation across all four Rule Layers
  (L1 Global Security, L2 Jurisdiction & Sanctions, L3 Network & Scheme, L4
  Processor/Wallets/Payouts) plus Payment Operations, strictly separated so
  layers are never conflated. Produces an immutable dated report under
  .work.trx/reports/YYYYMMDD-payment-audit.md, updates findings-register.md,
  RECOMMENDATIONS.md, and coverage.md. Zero blocking gates. Use trx-audit full,
  quick, layer - <1|2|3|4|ops>, or status.
---

# trx-audit — Holistic Multi-Layer Payment System Evaluation

**Purpose:** Evaluate how the payment system operates end-to-end across every rule layer and operational discipline, surface honest risks and revenue/reliability opportunities, and produce prioritized, rollback-safe improvement recommendations — **without ever stopping or blocking anything**.

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): zero prerequisite gates; runs even before `@trx-discover` or `@trx-bootstrap` by inspecting whatever code, configs, or operator context is available and tagging gaps `Unknown`.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): immutable dated report with <=4-line Status/Needs header, summary table first, `path:L<n>` references, Grade `A`–`D` source citations, separate Decisions / Open questions lists, and one `## Next action`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.
- **Four-layer separation (`concepts/four-layer-separation/prompt.md`, `TRX-01`):** every finding carries one primary tag (`[L1: Security]`, `[L2: Jurisdiction]`, `[L3: Network]`, `[L4: Processor]`, or `[OPS: Operations]`). Never blend layers.
- **Zero CHD/secret exposure:** never record PANs, CVVs, raw bank numbers, or live keys.

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-audit full` | Complete evaluation across Layers 1, 2, 3, 4, and Operations; writes `.work.trx/reports/YYYYMMDD-payment-audit.md` |
| `@trx-audit quick` | Rapid high-signal triage focusing on `P0`/`P1` exposures across all 5 areas (PCI scope/SAD, OFAC/SCA/Nacha, 3DS 2.2+/MCC, processor/payout/wallet gaps, idempotency/webhooks) |
| `@trx-audit layer - <1\|2\|3\|4\|ops>` | Deep dive into one specific layer without loading unrelated layer standards |
| `@trx-audit status` | Read-only summary of `.work.trx/coverage.md`, latest report date, and open findings by layer & priority |

**Default:** `quick` if unspecified on a fresh repo, `status` if asking for current state.

---

## Evaluation Protocol (Strict Layer Separation)

1. **Load available context (non-blocking):** read `.work.trx/system/system-profile.md`, `flow-map.md`, `PROCESSOR_MATRIX.md`, `JURISDICTION_SCOPE.md` if present; otherwise perform targeted read-only inspection of the codebase/configs directly.
2. **Load authoritative standards & sources on demand:**
   - Layer 1 → `standards/20261231-LAYER1-GLOBAL-SECURITY-STANDARD.md`
   - Layer 2 → `standards/20261231-LAYER2-JURISDICTION-SANCTIONS-STANDARD.md`
   - Layer 3 → `standards/20261231-LAYER3-NETWORK-SCHEME-STANDARD.md`
   - Layer 4 → `standards/20261231-LAYER4-PROCESSOR-RAILS-STANDARD.md`
   - Operations → `standards/20261231-OPERATIONAL-EXCELLENCE-STANDARD.md`
   - Citations → `docs/sources/verified-sources.md` (Grade A primary URLs)
   - Method → `docs/guides/PAYMENT_ANALYSIS_METHOD.md` (always, in `quick` mode too)
   - **Run the method first:** list the money flows, name the project type, and test the 16 money rules on each flow. Then apply the layer sections below. Most money loss comes from rules 1–14, which no provider checklist covers.
3. **Evaluate each layer in its own dedicated section** (never collapse rules):
   - **Section 1 — `[L1: Security]`:** SAQ tier vs. actual CHD path, SAD zero-storage, checkout script governance (PCI DSS v4.0.1 Req 6.4.3 / 11.6.1), TLS/key/secret hygiene, audit log redaction.
   - **Section 2 — `[L2: Jurisdiction]`:** OFAC inbound/outbound screening, FATF controls (EDD for call-for-action, risk-based for grey-listed), EBA PSD2/SCA scope + exemptions + soft-decline fallback, US Nacha ACH authorization/WEB validation/return-code governance, US Durbin debit routing awareness. For every other operating country, apply `docs/sources/global-jurisdictions.md` through `@trx-compliance-geo region - <country>`.
   - **Section 3 — `[L3: Network]`:** EMV 3DS 2.2+ parity (flag 2.1 remnants), Visa Secure (CAVV/ECI), Mastercard Identity Check (AAV/3RI), Amex SafeKey (J/Secure, ProtectBuy), stored-credential COF/MIT tags, MCC accuracy, surcharging caps (after `L2`), descriptors, chargeback windows & VAMP/ECP readiness.
   - **Section 4 — `[L4: Processor]`:** Stripe / Connect / Restricted Businesses, Adyen, PayPal Checkout/Payouts API hygiene, e-wallet recurring vs. one-time compatibility, dynamic payment methods, outbound payout holds/returns, single-PSP concentration.
   - **Section 5 — `[OPS: Operations]`:** Deterministic idempotency (especially outbound payouts), raw-body webhook signature verification & ordering/dedup, integer currency math & 3-way reconciliation, soft vs. hard decline retry taxonomy, network tokens/Account Updater, dispute workflow automation.
4. **Assign Advisory Priorities (`P0`–`P3`) & Safe Improvements:** for every finding, state observed evidence (`path:L<n>` or `Unknown`), Grade `A`–`D` basis, concrete operational impact, effort (`S`/`M`/`L`), reversibility, and a rollback-safe improvement recommendation.
   - Prove each finding as § 5 of the method requires, and state its strength: `reproduced`, `confirmed by reading` or `suspected`. Include a short "Done well" list.
   - End with the coverage table (§ 6): what was read, what was not, and which rules were not tested.
5. **Include Advisory Disclaimer:** explicitly note where legal counsel (sanctions, licensing, statutory surcharging) or a QSA (formal PCI SAQ/ROC attestation) should confirm final legal/attestation posture.
6. **Persist outputs (when `.work.trx/` exists):**
   - Write immutable dated report to `.work.trx/reports/YYYYMMDD-payment-audit.md` (never overwrite an earlier dated report).
   - Sync active findings (`F-NNN`) into `.work.trx/findings/findings-register.md`.
   - Append consequential recommendations (`P0`–`P2`, `R-NNN`) with falsifiable expected outcomes and review dates into `.work.trx/recommendations/RECOMMENDATIONS.md`.
   - Update `.work.trx/coverage.md` with evaluation date, report path, and open finding counts.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`. Recommended next step: `@trx-roadmap build` (to sequence improvements safely for engineering handoff).
