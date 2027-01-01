# Directory Map

**Status:** Binding — 2026-12-31 · **Applies to:** `.ai.trx/` framework tree and `.work.trx/` project advisory memory.

## Framework files (`.ai.trx/`)

Stored in the source Payment Systems OS. In thin-client mode, read from `$AI_TRX_SOURCE`; in fat-client mode, vendored inside `.ai.trx/`; in self-hosted mode, located at the repo root.

```text
.ai.trx/
├── skills/              # 18 non-blocking payment evaluation & ops skills (skills/<id>/skill.md)
├── standards/           # 7 binding standards (framework + Layers 1–4 + Payment Operations)
├── concepts/            # 12 domain concept playbooks (TRX-01..TRX-12)
├── docs/                # Verified official sources catalog, non-blocking guide, adoption guide
├── templates/           # Bootstrap, .cursorrules full + cohabitation snippet, .work.trx/ templates
├── scripts/             # Deploy, merge, verify, sister discovery, advisory & CHD-hygiene checks
├── hooks/               # Non-blocking git hooks (warn-only pre-commit + attribution hygiene)
├── .quick/              # Operator cheat sheets
├── .github/             # CI workflow (framework-verify)
├── README.md            # Framework overview
├── START_HERE.md        # Operator decision tree
├── PROCESS_ROUTER.md    # Question → skill routing table
├── CONVENTIONS.md       # Framework conventions & invariants
├── COHABITATION.md      # Multi-framework coexistence contract
└── CHANGELOG.md         # Release history
```

## Project Advisory Memory (`.work.trx/`)

Owned by the consumer project and written exclusively by `trx-*` skills. Never copied from source; never contains PANs, CVVs, or live secrets.

```text
.work.trx/
├── README.md                            # Advisory memory index
├── coverage.md                          # Informational evaluation coverage map (Layers 1–4 + Ops; never blocks)
├── context/
│   ├── HANDOFF.md                       # Active session handoff
│   └── HANDOFF.archive.md               # Archived session blocks (context budget)
├── plans/
│   ├── NEXT.md                          # Tactical next evaluations & improvement queue
│   ├── NEXT.archive.md                  # Archived completed narration
│   ├── UNKNOWNS.md                      # Open payment system unknowns (missing metrics, configs, jurisdictions)
│   ├── UNKNOWNS.archive.md              # Resolved unknowns
│   └── plan_<topic>.md                  # Forward-looking improvement roadmaps (`@trx-roadmap`)
├── system/
│   ├── README.md                        # System inventory guide
│   ├── system-profile.md                # Processors, rails, currencies, jurisdictions, business model, auth posture
│   └── flow-map.md                      # Inbound, outbound, 3DS, webhook, and reconciliation flow maps
├── findings/
│   └── findings-register.md             # Active layer-tagged findings (F-NNN, P0–P3)
├── recommendations/
│   └── RECOMMENDATIONS.md               # Append-only recommendation & outcome ledger (R-NNN + calibration)
├── reports/
│   └── YYYYMMDD-<topic>.md              # Immutable dated evaluation reports (never rewritten)
├── research/
│   └── sources.md                       # Project-specific source notes supplementing docs/sources/verified-sources.md
├── reference/
│   ├── PROCESSOR_MATRIX.md              # Active/candidate processor, e-wallet, and payout capability matrix
│   └── JURISDICTION_SCOPE.md            # Active geographies, buyer/payee regions, and applicable L2 rules
└── touch-scope                          # Optional declared change scope for framework/memory edits
```

## Path Rules

1. **Reports are immutable:** write every new audit or layer evaluation to `.work.trx/reports/YYYYMMDD-<topic>.md`. Follow-up audits write a new dated file rather than overwriting history.
2. **Findings vs. Recommendations:** `findings/findings-register.md` tracks *what is observed in the current system* (`F-NNN`); `recommendations/RECOMMENDATIONS.md` tracks *proposed changes, expected operational impact, adoption state, and scored outcomes* (`R-NNN`).
3. **Coverage is informational only:** `.work.trx/coverage.md` shows which layers have been evaluated and links to the latest report. It is NEVER used as a blocking gate.
4. **Application boundary:** Payment Systems OS never writes into `src/`, `app/`, `.work/`, `.work.biz/`, `.work.ui/`, or any sister framework's memory tree.
