# TRX-08: Processor Rails, E-Wallets & Outbound Payouts

**Layer:** `[L4: Processor]` · **Primary Sources (Grade A):**
- [Stripe Documentation](https://docs.stripe.com/)
- [Stripe Restricted Businesses](https://stripe.com/legal/restricted-businesses)
- [Adyen Documentation](https://docs.adyen.com/)
- [PayPal Developer Docs](https://developer.paypal.com/docs/)

Processor capabilities, acceptable-use policies, e-wallet semantics, and payout rails vary substantially across Stripe, Adyen, and PayPal. Evaluating them strictly inside `[L4: Processor]` keeps gateway constraints cleanly separated from statutory law (`L2`) and network rules (`L3`).

## Evaluation Lens

1. **Restricted Business & Underwriting Exposure:**
   - Compare the business model, product roadmap, and marketplace sub-merchant verticals against [Stripe Restricted Businesses](https://stripe.com/legal/restricted-businesses) and equivalent Adyen/PayPal acceptable-use policies.
   - Classify exposure: **Standard** | **Restricted (approval/licensing required)** | **Prohibited by current PSP** (may be legal under `L2` and supported by a specialized high-risk acquirer).
   - Recommend proactive underwriting alignment or multi-PSP routing rather than waiting for an unexpected reserve or account freeze.
2. **E-Wallet & LPM Compatibility Matrix (One-Time vs. Recurring/MIT):**
   - For every enabled or planned wallet/LPM, verify support across 5 lifecycle operations:
     | Method | One-Time | Recurring / MIT | Sync vs. Async Confirm | Partial Refunds | Dispute / Chargeback Model |
     |--------|----------|-----------------|------------------------|-----------------|----------------------------|
     | **Apple Pay / Google Pay** | Yes | Yes (with recurring token/MPAN setup) | Sync auth | Yes | Underlying card scheme (`L3`) |
     | **PayPal Checkout** | Yes (Orders v2) | Requires Vaulting / Payment Method Tokens / Billing Agreement | Sync capture or async pending | Yes | PayPal Disputes API (`L4`) |
     | **Alipay / Regional Wallets** | Yes | Region/contract dependent (verify live docs) | Often async webhook | Window-limited | Wallet-specific |
     | **Bank Redirects / Local (iDEAL, SEPA, Pix, Boleto, Klarna)** | Yes | Varies (e.g., iDEAL → SEPA mandate; Boleto one-time) | Async webhook mandatory | Varies | Low/none or bank-specific |
   - Flag any subscription flow offering a one-time-only wallet without a mandate/vault fallback, or any async LPM fulfilled on client redirect instead of verified webhook.
3. **Gateway-Specific Best Practices:**
   - **Stripe:** Modern `PaymentIntents`/`SetupIntents` over legacy `Charges`; Dynamic Payment Methods; calibrated automatic 3DS / Radar rules (avoid blanket global 3DS); Connect account model & negative-balance liability clarity.
   - **Adyen:** Local acquiring entity coverage; Authentication Engine exemption routing; Drop-in / Components LPM coverage; Balance Platform split/reserve rules; HMAC webhooks.
   - **PayPal:** Orders v2 + `PayPal-Request-Id` idempotency; cryptographic webhook verification; Vaulting for subscriptions; Payouts batch/item idempotency + unclaimed payout reconciliation.
4. **Outbound Payout Rail Design:**
   - Evaluate Stripe Connect payouts, Adyen Balance Platform payouts, PayPal Payouts, and bank-rail disbursements for: settlement-before-payout holds, KYC/KYB completeness prior to first payout, payout return/failure state recovery, and FX/cross-border fee visibility.

## Deliverable Shape

- Processor & e-wallet capability gap matrix (`.work.trx/reference/PROCESSOR_MATRIX.md`).
- Restricted-category underwriting alerts cleanly separated from `L2`/`L3`.
- Specific API modernization, wallet compatibility, and outbound payout safety recommendations.
