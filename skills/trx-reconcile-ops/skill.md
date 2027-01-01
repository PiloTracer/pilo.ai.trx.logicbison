---
name: trx-reconcile-ops
description: >-
  Operational evaluation of payment idempotency, double-charge and duplicate-
  payout prevention, webhook cryptographic signature verification, out-of-order
  and replay resilience, integer currency arithmetic, immutable ledgers, and
  three-way financial reconciliation (internal ledger <-> processor <-> bank).
  Strictly non-blocking; read-only on app code. Use trx-reconcile-ops evaluate,
  idempotency, webhooks, ledger, or status.
---

# trx-reconcile-ops — Idempotency, Webhooks & Reconciliation Evaluation (`[OPS: Operations]`)

**Rule Layer:** Cross-Cutting Operations (`standards/20261231-OPERATIONAL-EXCELLENCE-STANDARD.md`)
**Playbook:** `concepts/idempotency-reconciliation/prompt.md` (`TRX-10`)

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): zero prerequisite gates; read-only on app code; writes advisory reports only under `.work.trx/`.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): applies to reports written to `.work.trx/reports/YYYYMMDD-ops-reconcile.md`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.

- **Fix specs:** when a finding is a code defect, write the fix in the format of `docs/guides/PAYMENT_CODE_REMEDIATION.md` so a developer can apply and test it directly.

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-reconcile-ops evaluate` | Full reliability & reconciliation audit (idempotency, webhooks, state machines, currency math, 3-way reconciliation) |
| `@trx-reconcile-ops idempotency` | Focused audit of deterministic idempotency keys, retry safety, double-submit guards, and outbound payout locking |
| `@trx-reconcile-ops webhooks` | Focused audit of raw-body signature verification, event deduplication, monotonic state transitions, and async queue decoupling |
| `@trx-reconcile-ops ledger` | Focused audit of double-entry ledger design, integer minor-unit math, and 3-way ledger ↔ processor ↔ bank reconciliation |
| `@trx-reconcile-ops status` | Read-only summary of reconciliation coverage and open findings |

**Default:** `evaluate`.

---

## Evaluation Steps

Test the 16 money rules in `docs/guides/PAYMENT_ANALYSIS_METHOD.md` § 4 on every flow in scope, money in and money out. The steps below go deeper on some of them.

1. **Idempotency & Double-Payment Defense:**
   - Inspect every mutating payment API call (charge, capture, refund, transfer, outbound payout) for deterministic idempotency keys (`Idempotency-Key`, `PayPal-Request-Id`, `sender_batch_id`) persisted **before** the network request (never generated fresh inside a retry loop).
   - Flag missing durable idempotency + locking on **outbound payouts** as **`P0` Critical Advisory Risk** (duplicate outbound cash movement is often unrecoverable).
2. **Webhook Verification, Ordering & Durability:**
   - Verify raw-body cryptographic signature checks (`Stripe-Signature`, Adyen HMAC, PayPal webhook signature verify) execute prior to any state mutation.
   - Verify unique event deduplication (`(processor, event_id)`), monotonic state machines (delayed `processing` events never revert `captured`/`refunded`), fast `2xx` ACK via durable queue, and that browser `success_url` redirects never grant irreversible fulfillment alone.
3. **Currency Arithmetic & Ledger Integrity:**
   - Flag any binary floating-point (`float`/`double`/JS `Number` division without minor-unit integer enforcement) used for monetary amounts, splits, FX, or fees as **`P1`**.
   - Evaluate whether financial events record immutable entries (gross, processor fee, platform fee, tax, reserve, refund, dispute, payout) rather than destructively overwriting one status column.
4. **Three-Way Reconciliation & Stuck-State Sweeps:**
   - Check for automated reconciliation jobs comparing internal ledger ↔ processor settlement/balance reports ↔ bank statements, plus periodic sweeper jobs resolving stuck `pending` payment intents or payout instructions when webhooks are dropped.
5. **Persist & Report:** write `.work.trx/reports/YYYYMMDD-ops-reconcile.md` (when `.work.trx/` exists), log `F-NNN` and `R-NNN` with rollback-safe rollout plans, and update `coverage.md`.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`.
