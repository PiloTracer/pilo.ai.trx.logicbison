---
name: trx-dispute-ops
description: >-
  Operational evaluation of chargeback and dispute defense: automated dispute
  webhook intake, SLA countdowns aligned to Visa/Mastercard response windows,
  compelling evidence collection (e.g. Visa CE 3.0, 3DS proof, delivery/login
  telemetry without CHD), pre-dispute prevention (descriptors, refunds, alerts),
  and per-network / per-MID VAMP & ECP monitoring ratio tracking. Zero blocking
  gates. Use trx-dispute-ops evaluate, evidence, ratios, or status.
---

# trx-dispute-ops — Chargeback, Dispute & Fraud Ratio Evaluation (`[OPS: Operations]`)

**Rule Layer:** Cross-Cutting Operations (`standards/20261231-OPERATIONAL-EXCELLENCE-STANDARD.md`)
**Cross-references (kept separate):** `[L3: Network]` (`standards/20261231-LAYER3-NETWORK-SCHEME-STANDARD.md`, `concepts/scheme-rules-disputes/prompt.md`, `TRX-07` — Visa Core Rules & Mastercard Rules) and `[L4: Processor]` (Stripe/Adyen/PayPal Disputes APIs).

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): zero prerequisite gates; evaluates code and operational workflows immediately; marks unavailable dispute metrics `Unknown`.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): applies to reports written to `.work.trx/reports/YYYYMMDD-ops-disputes.md`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.
- **CHD hygiene:** compelling evidence bundles must never retain raw PANs or CVVs.

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-dispute-ops evaluate` | Full dispute operations evaluation (prevention, intake/SLAs, evidence automation, refund-vs-fight economics, ratio telemetry) |
| `@trx-dispute-ops evidence` | Focused audit of logged compelling-evidence fields (Visa CE 3.0 historical match signals, 3DS CAVV/ECI references, IP/device/delivery logs) |
| `@trx-dispute-ops ratios` | Focused audit of per-network & per-MID fraud/dispute ratio observability against Visa VAMP and Mastercard ECP/EFM posture |
| `@trx-dispute-ops status` | Read-only summary of dispute-ops coverage and open findings |

**Default:** `evaluate`.

---

## Evaluation Steps

1. **Prevention Upstream:** inspect statement descriptors (static & dynamic), automated email receipts, self-service refund/cancellation UX, subscription pre-renewal notices, and pre-dispute alert/RDR readiness — preventing a dispute is always cheaper and safer for scheme ratios than winning representment.
2. **Dispute Intake & SLA Automation:** inspect webhook handling for `charge.dispute.created` (Stripe), `CHARGEBACK` / `NOTIFICATION_OF_FRAUD` (Adyen), `CUSTOMER.DISPUTE.CREATED` (PayPal), alerting latency, automatic account/entitlement pause logic (when appropriate), and strict response deadline tracking aligned to `[L3: Network]` windows.
3. **Compelling Evidence Telemetry:** verify whether the system captures and retains structured, non-CHD evidence per order/account: account ID, IP address, device fingerprint, login/usage timestamps, delivery tracking, customer support transcript links, 3DS authentication reference (`dsTransID` / ECI status), and prior undisputed transaction links (for Visa CE 3.0 eligibility).
4. **Representment Economics:** evaluate whether dispute workflows distinguish low-value / unwinnable disputes (auto-accept or pre-dispute refund) from high-value / high-win-probability disputes (structured representment) to avoid wasting ops hours while protecting ratios.
5. **Per-Network & Per-MID Ratio Observability:** check whether fraud and dispute ratios are tracked **separately** per card network (Visa vs. Mastercard vs. Amex) and per Merchant ID (MID) rather than hidden in a blended average. Verify exact active VAMP / ECP thresholds live in Visa Core Rules / Mastercard Rules (`docs/sources/verified-sources.md` § Layer 3) rather than citing memorized cutoffs.
6. **Persist & Report:** write `.work.trx/reports/YYYYMMDD-ops-disputes.md` (when `.work.trx/` exists), log `F-NNN` and `R-NNN`, and update `coverage.md`.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`.
