# System Inventory (`.work.trx/system/`)

Read-only architectural snapshots produced by `@trx-discover`.

| File | Role |
|------|------|
| `system-profile.md` | Active processors, rails, currencies, jurisdictions, MCC/vertical, and auth posture |
| `flow-map.md` | Inbound payment, 3DS/SCA auth, webhook, reconciliation, and outbound payout flow map |

**CHD hygiene:** Never store PANs, CVVs, raw bank account numbers, or live secret keys here. Reference env var names and code paths (`path:L<n>`) only.
