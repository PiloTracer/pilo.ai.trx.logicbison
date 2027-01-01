# TRX-12: Payment Advisory Triage & Prioritization

**Layer:** Cross-Cutting Advisory & Roadmap · **Consumers:** `@trx-advisory`, `@trx-roadmap`, `@trx-review`

An audit that dumps 40 undifferentiated findings onto an engineering team gets ignored. World-class payment advisory separates existential exposure from incremental optimization, sequences work without disrupting live money movement, and gives engineering rollback-safe, testable steps.

## Triage Patterns

### 1. Stop-the-Bleeding Before Polish
Always surface `P0` exposures first — unmasked PAN/SAD logging (`L1`), unscreened sanctioned corridors (`L2`), undisclosed aggregation (`L3`), or non-idempotent outbound payouts (`OPS`) — before discussing 20 bps interchange optimizations. Even `P0` items are framed as **urgent advisory recommendations** with clear remediation paths, never as blocking gates.

### 2. Descope Before Hardening (PCI Leverage)
When facing heavy PCI DSS v4.0.1 effort (`L1`), ask first: *"Can we remove this server or page from CDE scope via hosted fields/redirect and strip third-party scripts from checkout?"* Descoping SAQ D → SAQ A eliminates dozens of controls permanently at a fraction of the cost of hardening SAQ D.

### 3. Layer-Matched Remedy
Match the fix to the actual rule layer (`TRX-01`):
- `[L4: Processor]` restriction or missing LPM → configure processor, request underwriting approval, or add a second PSP.
- `[L3: Network]` decline or liability shift gap → fix 3DS 2.2+ data fields, CAVV/ECI, COF/MIT tags, descriptors, or CE 3.0.
- `[L2: Jurisdiction]` legal/clearing rule → implement sanctions/EDD screening, EEA SCA soft-decline fallback, or Nacha WEB validation (switching PSPs does not bypass statute).
- `[OPS: Operations]` revenue leak → fix soft/hard decline retries, deterministic idempotency, webhook verification, and 3-way reconciliation.

### 4. Shadow-Mode & Feature-Flagged Rollout
Payment changes carry real revenue risk. Recommend **non-disruptive rollout patterns** for every `P1`/`P2` improvement:
- **Shadow logging first** (e.g., evaluate new risk rules, 3DS exemption routing, or reconciliation alerts in observe-only mode before flipping behavior).
- **Canary / percentage rollout by BIN or region** (e.g., 5% → 25% → 100% while watching auth rate, 3DS abandonment, and error rate).
- **Two-way reversibility** (feature flag toggle to roll back instantly if conversion drops).

### 5. Measure-or-It-Didn't-Happen
Pair every recommended improvement with one concrete, falsifiable success metric and a review window in `.work.trx/recommendations/RECOMMENDATIONS.md` (e.g., *"EEA auth rate +3–5pp within 30 days"*, *"Zero duplicate payout alerts over 60 days"*, *"Checkout third-party scripts reduced from 11 to 2"*).

### 6. Anti-Advice (What NOT to Do)
Every advisory response explicitly calls out tempting mistakes for the host system's stage:
- Building a custom PCI Level 1 vault when hosted Elements/Drop-in solves the need.
- Enabling blanket `request_three_d_secure: always` globally to "stop fraud" (tanks conversion outside SCA regions).
- Adding 3 processors before fixing idempotency, webhook verification, and decline taxonomy on processor #1.
- Relying on static hardcoded OFAC/FATF country arrays in source code.

## Deliverable Shape

- Three-tier phased roadmap: **Phase 1: Immediate Risk Reduction & Quick Wins (Days 1–14)** · **Phase 2: Structural Hardening (Days 15–45)** · **Phase 3: Strategic Optimization (Days 46–90)**.
- Every item tagged with Layer, Priority, Effort (`S`/`M`/`L`), Reversibility, Rollout/Rollback plan, Expected Metric, and engineering handoff cue (`@ai-director`).
