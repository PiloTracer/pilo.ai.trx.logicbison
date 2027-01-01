# Cross-Cutting Standard — Payment Operational Excellence (`[OPS: Operations]`)

**Status:** Binding — 2026-12-31 · **Rule Layer:** Cross-Cutting Operations · **Primary Skills:** `@trx-auth-optimize`, `@trx-reconcile-ops`, `@trx-dispute-ops`

## Scope

Even a system that aligns cleanly with Layers 1–4 can silently bleed 3–10% of revenue through avoidable declines, duplicate charges, dropped webhooks, unmonitored disputes, or unreconciled payout drift. This standard defines the cross-cutting engineering and operational quality dimensions evaluated across live payment systems.

## Mandatory Evaluation Dimensions

### 1. Idempotency & Exactly-Once Money Movement
- **Mutating API calls:** Every payment creation, capture, refund, transfer, and outbound payout request must send a deterministic, client/domain-generated **idempotency key** derived from the business action (not a fresh UUID generated inside a retry loop).
- **Double-submit & concurrency defense:** Evaluate UI double-click guards, backend optimistic locking / unique DB constraints on `(order_id, payment_attempt)` or `(payout_id)`, and behavior under network timeouts (query status before retrying with a new key).
- **Payout idempotency (highest blast radius):** Inbound duplicate charges can be refunded; outbound duplicate payouts are often unrecoverable cash loss. Any outbound payout job without durable idempotency + state-machine guards is a **`P0` Critical Advisory Risk**.

### 2. Webhook Reliability, Verification & State Machines
- **Cryptographic verification:** Always verify processor webhook signatures against the raw payload before parsing or acting (Stripe `Stripe-Signature`, Adyen HMAC, PayPal signature verification). Rejecting/ignoring unverified webhooks prevents forged fulfillment.
- **Idempotent & out-of-order handling:** Webhooks arrive at-least-once and frequently out of order (e.g., `capture` or `charge.succeeded` arriving before `payment_intent.created`, or duplicate deliveries during retries). Evaluate whether handlers deduplicate on event ID, enforce valid monotonic state transitions (never reverting `captured` back to `pending`), and return fast `2xx` after durable enqueueing rather than timing out on synchronous business logic.
- **Async truth vs. browser redirect:** Never treat a client-side `success_url` redirect as authoritative payment confirmation. Final fulfillment must be driven by verified server-side status check or verified webhook.

### 3. Ledger Integrity & Three-Way Financial Reconciliation
- **Double-entry / immutable ledger:** Evaluate whether money movement is tracked in an append-only ledger (distinguishing authorized, captured, settled, refunded, disputed, fee, reserve, and paid-out balances) rather than mutable `status` columns that lose history.
- **Three-way reconciliation:** Evaluate automated periodic reconciliation comparing:
  1. **Internal ledger / order database**
  2. **Processor transaction & balance reports** (Stripe Balance Transactions, Adyen Settlement Details, PayPal Reports)
  3. **Bank settlement statements** (actual cash landed/disbursed)
- Flag missing automated discrepancy detection (orphan captures, stuck pending intents, unrecorded refunds, fee drift, unpaid payouts) as **`P1` High-Impact Improvement**.

### 4. Authorization Rate & Decline Recovery Optimization
- **Decline taxonomy (Soft vs. Hard):** Never blindly retry all declines — card networks penalize excessive retries on hard declines (stolen card, closed account, do not honor repeats, invalid card). Separate:
  - *Hard declines* → stop retrying immediately; prompt customer for a new payment method.
  - *Soft declines* (insufficient funds, issuer temporarily unavailable, velocity/try again) → smart scheduled retries (e.g., payday-aligned / backoff intervals within scheme retry caps) or intelligent secondary routing.
- **Credential freshness:** Evaluate adoption of **Network Tokenization** and **Account Updater** (Visa VAU / Mastercard ABU via processor) for recurring/COF businesses to prevent involuntary churn from expired or reissued cards.
- **Local acquiring & currency presentation:** Evaluate whether cross-border traffic is unnecessarily routed through a foreign acquiring entity (triggering elevated issuer fraud declines and FX friction) when local acquiring or local currency presentment is available.
- **3DS frictionless rate monitoring:** Track 3DS challenge rate, challenge abandonment rate, and post-3DS authorization rate by BIN/country — high abandonment often traces back to missing 3DS 2.2+ optional risk data (`L3`) or over-broad manual 3DS rules (`L4`).

### 5. Dispute & Chargeback Operations
- **End-to-end lifecycle:** Automated dispute webhook ingestion, instant alert routing with strict SLA countdowns (aligned to network response windows in `[L3: Network]`), structured evidence assembly (delivery proof, login/IP/device telemetry, customer communications, refund/cancellation terms, 3DS proof, Visa CE 3.0 historical undisputed transaction links).
- **Pre-dispute prevention:** Evaluate clear billing descriptors, easy self-service refunds/cancellations, automated receipt emails, and pre-dispute alert/RDR (Rapid Dispute Resolution) tools where chargeback volume risks approaching network monitoring thresholds.
- **Ratio telemetry:** Continuously track dispute ratio and fraud ratio separately per card network (Visa vs. Mastercard vs. Amex) and per merchant account/MID — blended ratios hide a single MID or network crossing a monitoring threshold.

### 6. Observability & Incident Readiness (Without Leaking CHD)
- Track golden payment metrics by processor, rail, country, BIN/network, and payment method: authorization rate, 3DS frictionless/challenge completion rate, webhook processing lag & DLQ depth, payout failure rate, ACH return rate by code, and reconciliation variance.
- Ensure alerts fire on sudden auth-rate drops, webhook verification failures, or payout queue stalls — and verify zero PAN/SAD/secrets enter logs or metrics labels (`[L1: Security]`).
