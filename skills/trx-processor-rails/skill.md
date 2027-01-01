---
name: trx-processor-rails
description: >-
  Layer 4 (Processor, E-Wallets & Payouts) payment evaluation grounded in Stripe
  Documentation, Stripe Restricted Businesses, Adyen Documentation, and PayPal
  Developer Docs. Evaluates gateway API hygiene, restricted business policy
  alignment, e-wallet compatibility (Apple Pay, Google Pay, Alipay, PayPal —
  recurring vs one-time), dynamic payment methods, automated 3DS triggers,
  outbound marketplace/Connect/PayPal payout rails, and processor lock-in. Zero
  blocking gates. Use trx-processor-rails evaluate, wallets, payouts,
  restricted-check, or status.
---

# trx-processor-rails — Layer 4 Processor, E-Wallets & Payouts Evaluation (`[L4: Processor]`)

**Rule Layer:** Layer 4 — Processor, E-Wallets & Payouts (`standards/20261231-LAYER4-PROCESSOR-RAILS-STANDARD.md`)
**Primary Sources (Grade A — `docs/sources/verified-sources.md` § Layer 4):**
- [Stripe Documentation](https://docs.stripe.com/)
- [Stripe Restricted Businesses](https://stripe.com/legal/restricted-businesses)
- [Adyen Documentation](https://docs.adyen.com/)
- [PayPal Developer Docs](https://developer.paypal.com/docs/)
**Playbooks:** `concepts/processor-wallets-payouts/prompt.md` (`TRX-08`), `concepts/payment-resilience-failover/prompt.md` (`TRX-11`)

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): zero prerequisite gates; evaluates observable processor SDKs, checkout configs, and payout handlers immediately.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): applies to reports written to `.work.trx/reports/YYYYMMDD-layer4-processor-rails.md`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.
- **Strict Layer Boundary:** evaluate ONLY processor APIs, gateway underwriting/restricted policies, e-wallet lifecycle behavior, and payout rail design (`[L4: Processor]`). Never confuse a Stripe Restricted Business rule with an OFAC statute (`L2`) or a Visa scheme rule (`L3`).

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-processor-rails evaluate` | Full Layer 4 evaluation across active/candidate processors, e-wallets, dynamic LPMs, payouts, restricted business alignment, and portability |
| `@trx-processor-rails wallets` | Focused e-wallet & LPM compatibility audit (Apple Pay, Google Pay, Alipay, PayPal, SEPA/iDEAL/Pix/Klarna — one-time vs. recurring/MIT, async confirm, refunds) |
| `@trx-processor-rails payouts` | Focused outbound disbursement & marketplace audit (Stripe Connect, Adyen Balance Platform, PayPal Payouts, holds/reserves, return recovery) |
| `@trx-processor-rails restricted-check` | Focused business model & sub-merchant screening against processor prohibited/restricted categories (anchored to Stripe Restricted Businesses + Adyen/PayPal AUPs) |
| `@trx-processor-rails status` | Read-only summary of Layer 4 coverage, `.work.trx/reference/PROCESSOR_MATRIX.md`, and open `[L4: Processor]` findings |

**Default:** `evaluate`.

---

## Evaluation Steps

1. **Inventory Active Processors & SDKs:** read `.work.trx/reference/PROCESSOR_MATRIX.md` if present and inspect live gateway SDKs/routes in the repo (Stripe, Adyen, PayPal, others).
2. **Restricted & Prohibited Business Check:** compare the host product (and marketplace sub-merchant verticals, if applicable) against https://stripe.com/legal/restricted-businesses and equivalent Adyen/PayPal policies. Flag approval-required or prohibited categories as **`[L4: Processor]` underwriting exposure** — recommend proactive processor pre-approval or specialized acquiring alternatives rather than conflating with statutory illegality (`L2`).
3. **E-Wallet & Dynamic Payment Method Audit:**
   - Verify recurring vs. one-time semantics for every active wallet: Apple Pay & Google Pay (recurring token/MPAN configuration), PayPal (Vaulting / Payment Method Tokens vs. one-time Orders v2), Alipay & bank-redirect LPMs (async webhook confirmation mandatory — never fulfill solely on return URL; refund window limits; mandate conversion).
   - Check whether dynamic localized payment method rendering is used to lift international conversion.
4. **Processor-Specific API Hygiene:**
   - **Stripe:** `PaymentIntents`/`SetupIntents` over legacy `Charges`, raw-body `Stripe-Signature` verification, pinned API version, calibrated automatic 3DS / Radar triggers (avoid blanket global forced 3DS), Connect account type & negative-balance liability alignment.
   - **Adyen:** local acquiring coverage, Authentication Engine exemption routing, HMAC webhook verification, Drop-in/Components LPM handling, Balance Platform split/reserve rules.
   - **PayPal:** Orders v2 over deprecated v1, `PayPal-Request-Id` idempotency, cryptographic webhook signature verification, Vaulting for recurring, Payouts batch/item idempotency & 30-day unclaimed payout handling.
5. **Outbound Payout Rail Safety:** check settlement-before-payout hold windows (preventing ACH-return/chargeback cashout arbitrage), KYC completeness before first payout, payout return/failure state machine recovery, and cross-border fee/FX visibility.
6. **Concentration & Portability Assessment (`TRX-11`):** evaluate domain model decoupling from vendor IDs and token/vault portability — explicitly advise *against* premature multi-PSP complexity when single-PSP abstraction suffices.
7. **Persist & Report:** write `.work.trx/reports/YYYYMMDD-layer4-processor-rails.md` (when `.work.trx/` exists), update `PROCESSOR_MATRIX.md`, `findings-register.md`, `RECOMMENDATIONS.md`, and `coverage.md` Layer 4 row.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`.
