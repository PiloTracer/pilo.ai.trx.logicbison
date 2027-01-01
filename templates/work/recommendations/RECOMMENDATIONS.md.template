# Recommendation & Outcome Ledger

**Status:** Living ledger — YYYY-MM-DD
**Needs:** append one row per consequential (`P0`–`P2`) improvement recommendation; score adopted items during `@trx-review quarterly`

**Purpose:** make payment advisory measurable. Every recommendation records an observable expected operational impact, confidence, reversibility, and safe rollout/rollback note so `@trx-review` can verify whether adopted improvements delivered real lift or risk reduction.

Append-only. `R-NNN` ids are never reused. Superseding a recommendation appends a new row and marks the previous row `superseded by R-NNN`.

## Recommendations Ledger

| ID | Date | Layer | Priority | Recommendation | Expected operational impact | Confidence | Reversibility | Safe rollout / rollback note | Adoption (`proposed` / `adopted` / `deferred` / `declined`) | Review by | Outcome (`pending` / `hit` / `partial` / `miss` / `unclear`) | Lesson |
|----|------|-------|----------|----------------|-----------------------------|------------|---------------|------------------------------|------------------------------------------------------------|-----------|------------------------------------------------------------|--------|
| R-001 | <YYYY-MM-DD> | <L1/L2/L3/L4/OPS> | <P0-P3> | <specific, actionable improvement> | <observable metric + window or posture change> | <0-100%> | two-way / one-way | <shadow / canary / flag toggle rollback> | proposed | <YYYY-MM-DD> | pending | — |

## Advisory Calibration (Scored Adopted Rows Only)

Update during `@trx-review quarterly`. Fewer than 3 scored rows in a layer → write `insufficient scored rows`.

| Layer | Scored rows | Hit rate | Mean confidence | Gap (Confidence - Hit rate) | Reading |
|-------|-------------|----------|-----------------|-----------------------------|---------|
| `[L1: Security]` | 0 | — | — | — | insufficient scored rows |
| `[L2: Jurisdiction]` | 0 | — | — | — | insufficient scored rows |
| `[L3: Network]` | 0 | — | — | — | insufficient scored rows |
| `[L4: Processor]` | 0 | — | — | — | insufficient scored rows |
| `[OPS: Operations]` | 0 | — | — | — | insufficient scored rows |

## Next action

Next action: none — rows accumulate during `@trx-audit`, layer evaluations, and `@trx-advisory`, and are scored by `@trx-review quarterly`.
