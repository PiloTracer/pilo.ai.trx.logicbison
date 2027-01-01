---
name: trx-discover
description: >-
  Read-only discovery and topology mapping of a target repository's payment
  system. Scans SDKs, payment routes, checkout scripts, webhooks, 3DS/SCA logic,
  outbound payout jobs, reconciliation code, and declared jurisdictions to build
  .work.trx/system/system-profile.md, flow-map.md, PROCESSOR_MATRIX.md, and
  JURISDICTION_SCOPE.md. Never modifies app code; zero blocking gates. Use
  trx-discover scan, profile, flows, or status.
---

# trx-discover — Read-Only Payment System Discovery

**Purpose:** Understand how a payment system *actually* operates in code and configuration — not just how an outdated architecture diagram says it works — so every downstream layer evaluation is anchored in real `path:L<n>` evidence.

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): strictly read-only on target application code; writes only under `.work.trx/`; runs immediately even before `@trx-bootstrap init` (emits findings inline if `.work.trx/` does not exist).
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): all written `.work.trx/system/*` and `.work.trx/reference/*` files carry a <=4-line Status/Needs header, `path:L<n>` citations, and one `## Next action`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.
- **CHD/secret zero-exposure:** record environment variable *names* (e.g., `STRIPE_SECRET_KEY`), never secret values, PANs, CVVs, or real customer PII.

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-discover scan` | Full read-only scan → updates `system-profile.md`, `flow-map.md`, `PROCESSOR_MATRIX.md`, `JURISDICTION_SCOPE.md`, and `coverage.md` |
| `@trx-discover profile` | Build/refresh `.work.trx/system/system-profile.md` (business model, processors, currencies, SAQ clues, unknowns) |
| `@trx-discover flows` | Trace inbound checkout, 3DS/SCA, webhook, reconciliation, and outbound payout code paths into `.work.trx/system/flow-map.md` |
| `@trx-discover status` | Read-only report of what is mapped vs. still `Unknown` in `.work.trx/system/` |

**Default:** `scan`.

---

## Read-Only Discovery Checklist

Follow `docs/guides/PAYMENT_ANALYSIS_METHOD.md` §§ 1–3: find every place money moves, name the project type, and trace each flow to the bank. The list below adds provider-specific clues. An unknown language, provider or hand-written HTTP client is not a reason to skip a flow.

Inspect the target repository systematically (marking anything not present in code as `Unknown` in `.work.trx/plans/UNKNOWNS.md`, never stopping):

1. **Dependencies & SDKs (`[L4: Processor]`):** inspect `package.json`, `requirements.txt`, `pyproject.toml`, `go.mod`, `pom.xml`, `Gemfile`, `composer.json`, `Cargo.toml`, etc. for Stripe (`stripe`, `@stripe/stripe-js`), Adyen (`@adyen/api-library`, `@adyen/adyen-web`), PayPal (`@paypal/*`), Braintree, Checkout.com, Worldpay, Square, dLocal, Mercado Pago, Razorpay, Paystack, Flutterwave, PowerTranz/FAC, Cybersource, Lyra, ONVO, Tilopay, Plaid/ACH, 3DS SDKs, or sanctions/KYC SDKs.
2. **Inbound Capture & Checkout Pages (`[L1: Security]` / `[L4: Processor]`):** locate checkout routes, HTML/React/mobile payment components, iframe/Elements/Drop-in vs. raw card input forms, CSP headers, and third-party scripts loaded on payment pages.
3. **Authentication & 3DS / SCA Flows (`[L2: Jurisdiction]` / `[L3: Network]`):** search for `three_d_secure`, `3ds`, `cavv`, `eci`, `exemption`, `sca`, `setup_future_usage`, `off_session`, `mit`, `networkTransactionId`, `storedPaymentMethod`.
4. **Outbound Payouts & Marketplace Splits (`[L4: Processor]` / `[L2: Jurisdiction]`):** search for `transfers`, `payouts`, `connect`, `destination`, `disbursement`, `ach`, `nacha`, `iban`, `sepa`, `pix`, `upi`, `spei`, `qris`, `sinpe`, `dtr`, `withdraw`, `mandate`, `escrow`, `wallet_balance`, `ofac`, `sanctions`, `kyc`, `fatf`.
5. **Webhooks, Idempotency & Ledger (`[OPS: Operations]`):** locate webhook endpoints, signature verification calls (`constructEvent`, HMAC verify, PayPal verify), `Idempotency-Key` / `PayPal-Request-Id` usage, currency data types (check for `float` vs. integer minor units), ledger tables, and reconciliation cron jobs.
   - Record every country implied by currencies, locales, phone or tax-ID formats, bank-account formats and local rails in `JURISDICTION_SCOPE.md` as `inferred` until confirmed.
6. **Disputes & Descriptors (`[L3: Network]` / `[OPS: Operations]`):** locate `statement_descriptor`, `dispute` / `chargeback` webhook handlers, refund flows, and decline retry loops.

---

## Output & Memory Updates

When `.work.trx/` exists (or if the operator asks to save results):
- Update `.work.trx/system/system-profile.md` and `.work.trx/system/flow-map.md` with confirmed `path:L<n>` citations and explicit `confirmed` / `inferred` / `unknown` tags.
- Update `.work.trx/reference/PROCESSOR_MATRIX.md` and `.work.trx/reference/JURISDICTION_SCOPE.md`.
- Update `.work.trx/coverage.md` (`System Discovery & Flow Map` → `Evaluated` + date + file link).
- Append genuinely missing business/runtime facts (e.g., actual MCC, acquiring entities, monthly volume, active countries) to `.work.trx/plans/UNKNOWNS.md` — never block on them.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`. Recommended next step: `@trx-audit full` (or `@trx-audit quick`).
