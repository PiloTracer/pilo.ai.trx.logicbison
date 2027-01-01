---
name: trx-dispute-ops
description: >-
  Operational evaluation of chargeback and dispute defense: automated dispute
  webhook intake, SLA countdowns aligned to Visa/Mastercard response windows,
  compelling evidence collection (e.g. Visa CE 3.0, 3DS proof, delivery/login
  telemetry without CHD), pre-dispute prevention (descriptors, refunds, alerts),
  and per-network / per-MID VAMP & ECP monitoring ratio tracking. Also designs and
  evaluates fraud controls: card testing, velocity rules, rule testing, account
  takeover, refund abuse, and merchant risk monitoring for gateways, PayFacs and
  marketplaces. Zero blocking gates. Use trx-dispute-ops evaluate, fraud,
  evidence, ratios, or status.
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
| `@trx-dispute-ops fraud [- <question>]` | Design or evaluate fraud controls and, for a company serving merchants, merchant monitoring |
| `@trx-dispute-ops evidence` | Focused audit of logged compelling-evidence fields (Visa CE 3.0 historical match signals, 3DS CAVV/ECI references, IP/device/delivery logs) |
| `@trx-dispute-ops ratios` | Focused audit of per-network & per-MID fraud/dispute ratio observability against Visa VAMP and Mastercard ECP/EFM posture |
| `@trx-dispute-ops status` | Read-only summary of dispute-ops coverage and open findings |

**Default:** `evaluate`. Use `fraud` when the request is about stopping bad payments or bad merchants rather than answering disputes.

### `fraud` mode

1. Load `docs/guides/FRAUD_RISK_PLAYBOOK.md`. Add the country's rows in `docs/sources/global-jurisdictions.md`.
2. **Name the fraud type** (§ 2) before proposing a control. If a card-testing attack is running now, give the § 5 attack checklist first.
3. Work out the block threshold with the operator's own margin and losses (§ 3), and compare current ratios with § 7. Mark missing figures `Unknown`; label every limit you propose `heuristic` unless it comes from their data.
4. With code available, check §§ 4–5: limits on attempts and card saving, atomic counters, missing values, behaviour when the risk service fails, the 3-D Secure result carried into the authorisation, unlinked refunds, evidence saved in usable form. Use patterns 39–46 in `docs/guides/PAYMENT_CODE_REMEDIATION.md`.
5. If the operator serves merchants, add § 8 and say who carries each loss.
6. Propose few rules. Each has a fraud type, action, owner, shadow period and review date.
7. Keep layers apart: a network limit is `L3`, a fraud-tool setting `L4`, a legal duty or refusal ban `L2`. Sanctions blocks go to `@trx-compliance-geo sanctions`.
8. Report to `.work.trx/reports/YYYYMMDD-ops-fraud.md` when `.work.trx/` exists. Do not publish exact live limits where customers can read them.

---

## Evaluation Steps

1. **Prevention Upstream:** inspect statement descriptors (static & dynamic), automated email receipts, self-service refund/cancellation UX, subscription pre-renewal notices, and pre-dispute alert/RDR readiness — preventing a dispute is always cheaper and safer for scheme ratios than winning representment.
2. **Dispute Intake & SLA Automation:** inspect webhook handling for `charge.dispute.created` (Stripe), `CHARGEBACK` / `NOTIFICATION_OF_FRAUD` (Adyen), `CUSTOMER.DISPUTE.CREATED` (PayPal), alerting latency, automatic account/entitlement pause logic (when appropriate), and strict response deadline tracking aligned to `[L3: Network]` windows.
3. **Compelling Evidence Telemetry:** verify whether the system captures and retains structured, non-CHD evidence per order/account: account ID, IP address, device fingerprint, login/usage timestamps, delivery tracking, customer support transcript links, 3DS authentication reference (`dsTransID` / ECI status), and prior undisputed transaction links (for Visa CE 3.0 eligibility). IP address, login and address must be stored in clear text, not hashed, and the rule changed on 24 Oct 2026: see `docs/guides/FRAUD_RISK_PLAYBOOK.md` § 7.
4. **Representment Economics:** evaluate whether dispute workflows distinguish low-value / unwinnable disputes (auto-accept or pre-dispute refund) from high-value / high-win-probability disputes (structured representment) to avoid wasting ops hours while protecting ratios.
5. **Per-Network & Per-MID Ratio Observability:** check whether fraud and dispute ratios are tracked **separately** per card network (Visa vs. Mastercard vs. Amex) and per Merchant ID (MID) rather than hidden in a blended average. Verify exact active VAMP / ECP thresholds live in Visa Core Rules / Mastercard Rules (`docs/sources/verified-sources.md` § Layer 3) rather than citing memorized cutoffs. Mastercard is reported to replace ECP and EFM with GMAP on 1 Apr 2027: load `docs/guides/FRAUD_RISK_PLAYBOOK.md` § 7.
6. **Persist & Report:** write `.work.trx/reports/YYYYMMDD-ops-disputes.md` (when `.work.trx/` exists), log `F-NNN` and `R-NNN`, and update `coverage.md`.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`.
