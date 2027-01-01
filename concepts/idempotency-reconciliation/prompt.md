# TRX-10: Idempotency, Webhooks & Ledger Reconciliation

**Layer:** `[OPS: Operations]` · **Standard:** `standards/20261231-OPERATIONAL-EXCELLENCE-STANDARD.md`

Distributed payment systems fail at network boundaries: timeouts after the processor charged the card, duplicate user clicks, webhooks delivered twice or out of order, and silent drift between internal order tables and actual bank settlement.

## Evaluation Lens

1. **Deterministic Idempotency on Every Mutating Call:**
   - Inspect every inbound charge, capture, void, refund, transfer, and **outbound payout** call to Stripe (`Idempotency-Key`), Adyen (`Idempotency-Key` / unique `reference`), PayPal (`PayPal-Request-Id` / `sender_batch_id`), or bank APIs.
   - **Common bug:** generating `uuid()` inside the HTTP client wrapper right before each retry — retries then generate *new* keys and double-charge or double-pay! The key must be derived deterministically from the persisted business attempt ID before the first network call.
   - **Outbound payout severity:** Missing durable idempotency + state locking on outbound disbursements is a **`P0` Critical Advisory Risk** because duplicate payouts often cannot be reversed.
2. **Webhook Security, Deduplication & Ordering:**
   - Confirm cryptographic signature verification against the raw request body before JSON parsing/business logic.
   - Confirm webhook event deduplication (unique constraint on `(processor, event_id)`).
   - Confirm **monotonic state machine** transitions: an older delayed event (`payment_intent.processing`) must never overwrite a terminal state (`succeeded`, `refunded`, `disputed`).
   - Confirm fast `2xx` acknowledgement (enqueue durable async job) so heavy downstream fulfillment does not trigger processor webhook timeouts and retry storms.
   - Confirm browser `success_url` redirects only show optimistic UI / poll server status — never finalize entitlement or payout release solely from a client redirect.
3. **Immutable Double-Entry Ledger vs. Mutable Status Columns:**
   - Check whether financial state is tracked as immutable ledger entries (gross amount, processor fee, platform fee, tax, net payable, reserve, refund, chargeback, payout) vs. a single overwritten `orders.status` column.
   - Confirm integer minor units (`cents` / `BIGINT`) or exact decimal types — **never binary floating-point (`float`/`double`)** for currency math!
4. **Three-Way Financial Reconciliation:**
   - Verify automated reconciliation comparing:
     1. Internal ledger / order records
     2. Processor balance & settlement reports
     3. Bank deposit / disbursement statements
   - Check whether stuck `pending` intents (missed webhooks) are swept by a periodic status-reconciliation job against the processor API.

## Deliverable Shape

- Exact code locations missing deterministic idempotency, raw-body webhook signature verification, integer currency math, or monotonic state guards (`path:L<n>`).
- Three-way reconciliation gap assessment and concrete, zero-downtime hardening recommendations.
