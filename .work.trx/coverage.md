# Advisory Evaluation Coverage Ledger

**Status:** Living map — YYYY-MM-DD
**Needs:** none (informational visibility only — **never blocks any skill or workflow**)

This ledger tracks which Payment Systems OS layers and operational surfaces have been evaluated so teams can spot blind spots quickly. Every skill runs regardless of what is marked `Not yet evaluated`.

## Rule Layers (Layers 1–4)

| Layer | Skill | Coverage State | Last Evaluated | Latest Evidence Report | Open Findings (P0 / P1 / P2 / P3) |
|-------|-------|----------------|----------------|------------------------|-----------------------------------|
| **Layer 1: Global Security** (`[L1: Security]`) | `@trx-security-pci` | Not yet evaluated | — | — | 0 / 0 / 0 / 0 |
| **Layer 2: Jurisdiction & Sanctions** (`[L2: Jurisdiction]`) | `@trx-compliance-geo` | Not yet evaluated | — | — | 0 / 0 / 0 / 0 |
| **Layer 3: Network & Scheme** (`[L3: Network]`) | `@trx-network-3ds` | Not yet evaluated | — | — | 0 / 0 / 0 / 0 |
| **Layer 4: Processor, E-Wallets & Payouts** (`[L4: Processor]`) | `@trx-processor-rails` | Not yet evaluated | — | — | 0 / 0 / 0 / 0 |

## Cross-Cutting Payment Operations

| Operational Surface | Skill | Coverage State | Last Evaluated | Latest Evidence Report | Open Findings (P0 / P1 / P2 / P3) |
|---------------------|-------|----------------|----------------|------------------------|-----------------------------------|
| **System Discovery & Flow Map** | `@trx-discover` | Not yet evaluated | — | — | — |
| **Authorization & Decline Optimization** (`[OPS: Operations]`) | `@trx-auth-optimize` | Not yet evaluated | — | — | 0 / 0 / 0 / 0 |
| **Idempotency, Webhooks & Reconciliation** (`[OPS: Operations]`) | `@trx-reconcile-ops` | Not yet evaluated | — | — | 0 / 0 / 0 / 0 |
| **Dispute & Chargeback Ops** (`[OPS: Operations]`) | `@trx-dispute-ops` | Not yet evaluated | — | — | 0 / 0 / 0 / 0 |

## Next action

`@trx-discover scan`
