# Templates (`.ai.trx/templates/`)

Portable starter files for projects adopting **Payment Systems OS (`.ai.trx`)**.

## Quick start

From the **project root** (directory containing `.ai.trx/`):

```bash
bash .ai.trx/templates/bootstrap.sh
```

Or in chat: `@trx-bootstrap init` (optional — all `trx-*` evaluation skills run immediately even without bootstrap).

---

## What gets created

| Output | Source template |
|--------|-----------------|
| `.cursorrules` (project root) | `cursorrules.template` (full file) — or `cursorrules.trx.snippet.template` (managed block) when the project already runs another OS framework |
| `.work.trx/README.md` | `work/README.md.template` |
| `.work.trx/coverage.md` | `work/coverage.md.template` |
| `.work.trx/context/HANDOFF.md` | `work/context/HANDOFF.md.template` |
| `.work.trx/plans/NEXT.md` | `work/plans/NEXT.md.template` |
| `.work.trx/plans/UNKNOWNS.md` | `work/plans/UNKNOWNS.md.template` |
| `.work.trx/system/README.md` | `work/system/README.md.template` |
| `.work.trx/system/system-profile.md` | `work/system/system-profile.md.template` |
| `.work.trx/system/flow-map.md` | `work/system/flow-map.md.template` |
| `.work.trx/findings/findings-register.md` | `work/findings/findings-register.md.template` |
| `.work.trx/recommendations/RECOMMENDATIONS.md` | `work/recommendations/RECOMMENDATIONS.md.template` |
| `.work.trx/research/sources.md` | `work/research/sources.md.template` |
| `.work.trx/reference/PROCESSOR_MATRIX.md` | `work/reference/PROCESSOR_MATRIX.md.template` |
| `.work.trx/reference/JURISDICTION_SCOPE.md` | `work/reference/JURISDICTION_SCOPE.md.template` |

Copied on demand (not at bootstrap): `work/touch-scope.template` → `.work.trx/touch-scope`.

Scaffolded directories: `.work.trx/{context,plans,system,findings,recommendations,reports,research,reference,drafts}/`.

### Two `.cursorrules` templates, one rule

| Template | Written when | Installed by |
|----------|--------------|--------------|
| `cursorrules.template` | Project has no `.cursorrules` yet | `@trx-deploy-basic` (thin), `@trx-bootstrap init` / `@trx-deploy-files` (fat) |
| `cursorrules.trx.snippet.template` | Project already runs another OS framework | `scripts/trx-cursorrules-merge.sh` (delimited by `<!-- TRX_DESIGN_OS_BEGIN -->` … `<!-- TRX_DESIGN_OS_END -->`) |

**Sync rule:** this table, `templates/bootstrap.sh`, `scripts/trx-deploy-basic.sh` `WORK_FILES` / `WORK_DIRS`, and `skills/trx-bootstrap/skill.md` must stay in sync (`scripts/framework-verify.sh` enforces this).

## `REPLACE:` checklist (`.cursorrules`)

| Token | Purpose |
|-------|---------|
| `REPLACE:PROJECT_NAME` | Target payment system / project name |
| `REPLACE:PRIMARY_PROCESSORS` | Active payment gateways (e.g. Stripe, Adyen, PayPal) |
| `REPLACE:OPERATING_JURISDICTIONS` | Operating geographies (e.g. US, EEA/UK, LatAm) |
| `REPLACE:PAYMENT_FLOWS` | Active payment flows (inbound cards/wallets, ACH, outbound payouts) |
