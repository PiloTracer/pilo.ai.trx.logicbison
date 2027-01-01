# TRX-11: Multi-Processor Resilience & Failover

**Layer:** `[OPS: Operations]` / `[L4: Processor]`

Single-processor simplicity is optimal at early scale, but as payment volume, international markets, or high-risk verticals grow, single-PSP dependency introduces silent existential risk: gateway outages, regional auth degradation, unexpected reserve holds, or sudden acceptable-use offboarding (`[L4: Processor]`).

## Evaluation Lens

1. **Right-Sizing Complexity (Anti-Over-Engineering Check):**
   - Do **not** blindly recommend a full multi-PSP orchestration stack to a low-volume early-stage system — multi-PSP adds reconciliation, 3DS, dispute, and token-portability complexity.
   - Evaluate actual triggers justifying secondary rails or portability prep:
     - Material revenue loss per hour of PSP downtime
     - Geographic expansion where primary PSP lacks local acquiring / LPMs
     - Business vertical sitting near a processor's restricted list (`[L4: Processor]`)
     - Meaningful interchange/fee leverage or debit routing upside (`[L2: Jurisdiction]` Durbin)
2. **Domain Decoupling & Vault Portability:**
   - Check whether application models leak vendor-specific IDs/statuses (`stripe_payment_intent_id`, `adyen_psp_reference`) across the entire codebase, or whether a clean internal payment abstraction (`payment_attempt`, `payment_method_token`, `payout_instruction`) isolates processor adapters.
   - For recurring/subscription businesses: check whether saved customer cards are locked inside a single PSP vault, or whether a network-token / PCI-compliant independent vault / contractual token-migration readiness exists.
3. **Graceful Failover & Circuit Breaking (Non-Blocking):**
   - Where multiple processors exist, evaluate:
     - Failover trigger taxonomy: fail over on **gateway 5xx / timeout / connection failure** — NEVER blindly fail over an issuer hard decline (fraud/stolen card) or a timeout where the primary charge might have already succeeded (risk of double-charge unless safely voided/reconciled!).
     - Shared 3DS / CAVV portability (`[L3: Network]`): authenticating on 3DS Server A and routing authorization to Acquirer B requires passing `CAVV`/`ECI`/`dsTransID` cleanly and matching acquirer BIN registration.
4. **Operational & Payout Continuity:**
   - Check whether outbound payout rails have a documented contingency path if a primary disbursement provider pauses settlement or changes corridor availability.

## Deliverable Shape

- Honest single-PSP vs. multi-PSP maturity assessment (explicitly advising *against* premature orchestration when simpler decoupling suffices).
- Concrete portability and abstraction improvements ranked by risk vs. engineering cost.
