# Cohabitation — Payment Systems OS inside a multi-framework project

**Status:** Binding · **Needs:** none · **Applies to:** `@trx-deploy-basic`, `@trx-deploy-files`, `@trx-bootstrap`, and every agent working in a multi-framework repo.

A project running Agent OS (`.ai`), Business OS (`.ai.biz`), UI Design OS (`.ai.ui`), Social OS (`.ai.soc`), CTO Professor OS (`.ai.cto`), Flutter Agent OS (`.ai.flutter`), or MLT Agent OS (`.ai.mlt`) already owns a `.cursorrules`. Payment Systems OS (`.ai.trx`) is designed to cohabit peacefully alongside all of them without overwriting their rules, blocking their workflows, or touching their memory trees.

---

## 1. Ownership model

A multi-framework `.cursorrules` is a **union of managed regions**. Each framework owns its delimited region and nothing else.

| Region | Owner | Delimiter |
|--------|-------|-----------|
| Global Axioms | Agent OS (`.ai`) | `<!-- AGENT_OS_AXIOMS_BEGIN -->` … `<!-- AGENT_OS_AXIOMS_END -->` |
| Project identity, engineering rules | Project / Agent OS | unmanaged (never rewritten by `.ai.trx`) |
| UI rules | UI Design OS (`.ai.ui`) | `<!-- UI_DESIGN_OS_BEGIN -->` … `<!-- UI_DESIGN_OS_END -->` |
| Social rules | Social OS (`.ai.soc`) | `<!-- SOC_DESIGN_OS_BEGIN -->` … `<!-- SOC_DESIGN_OS_END -->` |
| Business rules | Business OS (`.ai.biz`) | `<!-- BIZ_DESIGN_OS_BEGIN -->` … `<!-- BIZ_DESIGN_OS_END -->` |
| Payment systems evaluation & advisory | **Payment Systems OS (`.ai.trx`)** | `<!-- TRX_DESIGN_OS_BEGIN -->` … `<!-- TRX_DESIGN_OS_END -->` |

Rules that follow from the model:

1. **Write only inside `TRX_DESIGN_OS_*` markers.** Payment Systems OS never reorders, reformats, or edits a single byte outside its own markers.
2. **Unmanaged content is not ours to judge.** `scripts/trx-cursorrules-verify.sh` scopes its script-path and source-resolution checks to the `TRX_DESIGN_OS` region when a managed block exists.
3. **Never duplicate a legacy block.** Hand-merged installs carrying Payment Systems OS wiring without markers are detected as `legacy` and left intact.
4. **Never guess an unmatched marker.** A half-deleted marker pair is reported clearly and left untouched so the operator can repair it safely.

---

## 2. What `@trx-deploy-basic` does to an existing `.cursorrules`

| Target shape | Detected as | Action |
|--------------|-------------|--------|
| No `.cursorrules` | `none` | Write the full thin-client template |
| Standalone Payment Systems OS file (own template) | `legacy` | Leave alone; repair pointer/paths in place on `update` |
| Foreign file with no Payment Systems OS wiring | `absent` | **Append** the managed block (`TRX_DESIGN_OS_BEGIN`/`END`); existing bytes untouched |
| Foreign file with the managed block | `present` | No-op on deploy; **refresh only the region** on `update` |
| Foreign file, `--no-merge` | any | Touch nothing (explicit opt-out) |
| Half-deleted marker pair | `unterminated` | Leave file untouched and report marker line for operator repair |
| `--force confirm-overwrite-cursorrules` | any | Replace the whole file (same-message approval required; destroys other regions) |

`@trx-deploy-files` (fat-client, vendored `.ai.trx/`) follows the same merge table with the fat layout (no `AI_TRX_SOURCE` pointer, `.ai.trx/` relative paths, same markers).

---

## 3. Directory ownership & read-only application boundary

| Directory | Owner | Payment Systems OS may |
|-----------|-------|------------------------|
| Application source code (`src/`, `app/`, `infra/`, etc.) | Host project / Agent OS (`.ai`) | **read-only inspection**; never mutate during evaluation (hand off code improvements to `@ai-director` or operator). `@trx-fix` may edit payment code only on a developer's explicit request |
| `.work/` | Agent OS | read cross-links; **never write** |
| `.work.biz/`, `.work.ui/`, `.work.cto/`, `.work.soc/` | Sister frameworks | read cross-links; **never write** |
| `.work.trx/` | **Payment Systems OS** | read and write freely (advisory reports, coverage, findings, recommendations, session handoff) |
| `.ai.trx/` (fat-client) | Payment Systems OS framework copy | read; write only via explicit deploy |

---

## 4. Recovery

| Symptom | Cause | Fix |
|---------|-------|-----|
| `.work.trx/` exists, no Payment Systems OS wiring in `.cursorrules` | Older deploy or `--no-merge` | `@trx-deploy-basic update` (appends managed block only) |
| `AI_TRX_SOURCE` points at a moved/renamed path | Source checkout moved | `@trx-deploy-basic update` (re-syncs pointer + re-bakes script paths) |
| Managed block is stale after framework upgrade | Block was snapshot at deploy time | `@trx-deploy-basic update` (refreshes region between markers) |
| Duplicate or unpaired `TRX_DESIGN_OS_*` marker | Manual copy/edit | Remove broken marker by hand, then run `@trx-deploy-basic update` |

Verifier: `bash $AI_TRX_SOURCE/scripts/trx-cursorrules-verify.sh <repo-root>` (read-only) and `--fix` (mechanical repairs).

---

## 5. Thin-client vs. Fat-client

| Want | Use | Result |
|------|-----|--------|
| Track live source; new layer rules and source updates arrive automatically | `@trx-deploy-basic` | `.cursorrules` block (`AI_TRX_SOURCE=<canonical path>`) + `.work.trx/` |
| Vendor skills/standards offline inside the project repo | `@trx-deploy-files` | `.ai.trx/` vendored + `.work.trx/` + managed block |

Do not mix both in the same repo; if `.ai.trx/skills/` exists locally, fat-client resolution wins and the verifier reports the mixed state.

## Next action

Next action: none — behavior is enforced by `scripts/trx-cursorrules-merge.sh`, `scripts/trx-cursorrules-verify.sh`, and verified by `scripts/framework-verify.sh`.
