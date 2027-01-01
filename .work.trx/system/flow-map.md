# Payment Flow Map

**Status:** Draft — YYYY-MM-DD
**Needs:** populate via `@trx-discover flows` (missing map never blocks evaluations)

## 1. Inbound Payment Flows

| Flow | Client Capture | Auth / 3DS / SCA Path | Processor Call | Fulfillment Trigger | Code Refs (`path:L<n>`) |
|------|----------------|-----------------------|----------------|---------------------|-------------------------|
| | | | | | |

## 2. Outbound Payout & Disbursement Flows

| Flow | Funding Source / Hold Window | Screening (`L2` OFAC/FATF) | Idempotency Guard | Payout Rail | Failure / Return Path | Code Refs (`path:L<n>`) |
|------|------------------------------|----------------------------|-------------------|-------------|-----------------------|-------------------------|
| | | | | | | |

## 3. Webhook & Reconciliation Flows

| Processor | Webhook Endpoint | Signature Verified? | Deduplication / Ordering Guard | Async Queue / Retry | 3-Way Reconciliation Job |
|-----------|------------------|---------------------|--------------------------------|---------------------|--------------------------|
| | | | | | |

## Next action

`@trx-reconcile-ops evaluate`
