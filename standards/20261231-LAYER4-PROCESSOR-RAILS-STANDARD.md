# Layer 4 Standard — Processor, E-Wallets & Payouts Layer (`[L4: Processor]`)

**Status:** Binding — 2026-12-31 · **Rule Layer:** Layer 4 (Processor, E-Wallets & Payouts) · **Primary Skill:** `@trx-processor-rails`
**Authoritative Primary Sources (Grade A):**
- [Stripe Documentation](https://docs.stripe.com/)
- [Stripe Restricted Businesses](https://stripe.com/legal/restricted-businesses)
- [Adyen Documentation](https://docs.adyen.com/)
- [PayPal Developer Docs](https://developer.paypal.com/docs/)

## Scope & Layer Boundary

This standard governs **specific payment gateway / acquirer APIs, processor restricted-business policies, digital e-wallet integration semantics, dynamic payment methods, and inbound/outbound payout rails**.
- **In scope:** Stripe (Payments, Connect, Radar, Billing, Elements), Adyen (Checkout, Global Acquiring, LPMs, Authentication Engine, Balance Platform/Payouts, RevenueProtect), PayPal (Checkout/Orders v2, Vaulting, Payouts), e-wallet recurring vs. one-time support (Apple Pay, Google Pay, Alipay, PayPal, regional wallets), processor underwriting/restricted business alignment, processor lock-in & portability.
- **Out of scope (do not conflate):** PCI DSS global security rules (`L1`), OFAC/FATF/PSD2/Nacha statutory mandates (`L2`), Visa/Mastercard/EMVCo scheme rules (`L3`). Always distinguish "Stripe prohibits X by contract" (`L4`) from "X is illegal under OFAC" (`L2`) or "Visa requires registration for MCC Y" (`L3`).

## Mandatory Evaluation Dimensions

### 1. Restricted & Prohibited Business Policy Alignment
- Evaluate the host business model (and marketplace sub-merchants / sellers, if applicable) against processor restricted lists (using [Stripe Restricted Businesses](https://stripe.com/legal/restricted-businesses) as the baseline reference mirrored across major processors, plus Adyen/PayPal acceptable-use policies).
- Identify:
  - **Prohibited activities** (sudden account termination / reserve freeze risk if undeclared).
  - **Restricted / approval-required activities** (require prior written processor underwriting approval, licensing proof, or specialized high-risk acquirer).
- **Non-blocking improvement framing:** If a product line or marketplace category touches a restricted tier, recommend proactive processor underwriting review, specialized acquiring partners, or category controls for sub-merchants — never conflate this with a legal ban unless `[L2: Jurisdiction]` independently prohibits it.

### 2. E-Wallet & Local Payment Method (LPM) Compatibility
- **One-time vs. Recurring / MIT Matrix:** A frequent production defect is enabling an e-wallet or LPM in checkout without accounting for its recurring, refund, and async-settlement semantics:
  - **Apple Pay & Google Pay:** Support both one-time and recurring/MIT (merchant token / MPAN or network token) when properly configured with merchant-initiated recurring payment requests and processor token vaulting. Inspect whether checkout passes recurring token parameters when selling subscriptions.
  - **PayPal / Venmo:** Standard one-time Orders v2 Checkout does **not** automatically grant recurring/MIT billing rights; recurring or off-session charges require PayPal Vaulting / Payment Method Tokens / Billing Agreements (and business-account approval where required).
  - **Alipay / Regional Wallets / Bank-Redirect LPMs (iDEAL, SEPA, Pix, Boleto, Klarna, Bancontact, etc.):** Verify per-method support for: (a) synchronous vs. asynchronous confirmation (never fulfill solely on browser return URL — fulfill on verified webhook), (b) partial vs. full refunds and refund expiry windows, (c) recurring/mandate eligibility (e.g., iDEAL converts to SEPA Direct Debit mandate for recurring), (d) expiration/cancellation handling for voucher/async flows.
- **Dynamic Payment Methods:** Evaluate whether checkout renders localized, currency-matched payment methods dynamically (e.g., Stripe Dynamic Payment Methods / Adyen Drop-in) rather than hardcoding a static global card-only form that loses international conversion.

### 3. Processor-Specific API & Integration Hygiene
- **Stripe (`docs.stripe.com`):**
  - Prefer `PaymentIntents` / `SetupIntents` / `Checkout Sessions` over legacy `Charges` API (required for clean 3DS/SCA, async LPMs, and automated authentication triggers).
  - Verify `Stripe-Signature` webhook verification using raw request body and versioned API pinning.
  - Verify automatic 3DS triggers / Radar rules align with `[L2: Jurisdiction]` SCA rules and `[L3: Network]` frictionless goals (avoid blanket `request_three_d_secure: 'any'` globally if it tanks non-EEA conversion unnecessarily).
  - For **Stripe Connect**, verify account architecture choice (`Standard` vs. `Express` vs. `Custom`), destination vs. separate charges & transfers vs. direct charges, liability owner for negative balances/disputes, and KYC/onboarding collection completeness.
- **Adyen (`docs.adyen.com`):**
  - Evaluate local acquiring coverage (routing local BINs through local acquirer entities to reduce cross-border declines and interchange).
  - Evaluate Authentication Engine rules (preferring intelligent TRA/exemption logic over hard-coded challenge rules) and RevenueProtect risk tuning.
  - Verify HMAC webhook signature verification, asynchronous `AUTHORISATION` / `CAPTURE` / `CHARGEBACK` event handling, and Balance Platform payout split/reserve controls.
- **PayPal (`developer.paypal.com/docs`):**
  - Verify Orders v2 API usage (avoiding deprecated v1 Payments/Classic APIs), `PayPal-Request-Id` idempotency headers, webhook cryptographic signature verification (via PayPal's verify-webhook-signature API or cert verification), and explicit capture/void error handling.
  - For **PayPal Payouts**, verify batch-level and item-level `sender_batch_id` / `sender_item_id` idempotency, unclaimed payout reversal handling (30-day expiry), and recipient compliance/sanctions screening (`[L2: Jurisdiction]`).

### 4. Outbound Payout & Marketplace Disbursement Rails
- Evaluate every outbound money-movement path (seller payouts, contractor disbursements, refunds, instant payouts, ACH/SEPA/local bank transfers, PayPal Payouts, Stripe Connect transfers):
  - **Funding vs. Disbursement Coupling:** Never trigger an irreversible outbound payout before inbound funds are confirmed settled or covered by an explicit risk/reserve policy (avoiding fraud arbitrage where bad actors cash out before an ACH return or chargeback lands).
  - **Payout Hold / Reserve / Velocity Controls:** Evaluate payout delay windows for new payees, high-value disbursement step-up verification, and negative-balance clawback/offset mechanics.
  - **Failure & Return Handling:** Verify how failed payouts (invalid IBAN/routing, closed account, compliance hold, unclaimed PayPal payout) transition state cleanly back to a retryable/reconciled ledger state without double-paying.

### 5. Processor Concentration, Portability & Lock-In
- Assess single-PSP concentration risk (account freeze, regional outage, pricing leverage):
  - Are raw card tokens trapped inside one processor vault, or does the architecture use network tokens / an agnostic PCI-compliant vault / clean PSP abstraction layer to allow graceful failover or multi-acquirer expansion?
  - Are business-domain payment entities decoupled from vendor-specific object schemas (`pi_*`, `pspReference`) via an internal canonical payment model?
