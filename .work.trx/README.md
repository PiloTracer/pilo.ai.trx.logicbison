# Payment Systems OS — Project Advisory Memory (`.work.trx/`)

This directory stores read-only evaluation outputs, discovered system maps, findings, improvement recommendations, and session memory for Payment Systems OS (`.ai.trx`).

**Non-blocking guarantee:** Nothing in this directory blocks builds, commits, deploys, or skill execution.
**CHD/secret rule:** NEVER commit PANs, CVVs, Track data, raw bank account numbers, live API keys, or webhook signing secrets into any file in this directory.

| Path | Role |
|------|------|
| `coverage.md` | Informational evaluation coverage map across Layers 1–4 + Ops (never blocks) |
| `context/HANDOFF.md` | Session handoff bookmark (`HANDOFF.archive.md` for older sessions) |
| `plans/NEXT.md` | Tactical next evaluations & improvement queue |
| `plans/UNKNOWNS.md` | Open payment system unknowns (missing jurisdictions, metrics, configs) |
| `system/system-profile.md` | Discovered processors, rails, currencies, jurisdictions, and business model |
| `system/flow-map.md` | Inbound, outbound, 3DS/SCA, webhook, and reconciliation flow map |
| `findings/findings-register.md` | Living register of layer-tagged findings (`F-NNN`, `P0`–`P3`) |
| `recommendations/RECOMMENDATIONS.md` | Append-only recommendation & outcome ledger (`R-NNN` + calibration) |
| `reports/` | Immutable dated evaluation reports (`YYYYMMDD-<topic>.md`) |
| `research/sources.md` | Project-specific regulatory/processor notes supplementing `docs/sources/verified-sources.md` |
| `reference/PROCESSOR_MATRIX.md` | Active/candidate processors, e-wallets, and payout rails matrix |
| `reference/JURISDICTION_SCOPE.md` | Operating geographies, buyer/payee regions, and applicable Layer 2 rules |
