---
name: trx-deploy-basic
description: >-
  Thin-client bootstrap of Payment Systems OS (.ai.trx) into a target project.
  Writes ONLY the minimal local scaffold — .cursorrules (or appends one managed
  TRX_DESIGN_OS_BEGIN/END block if another OS framework already owns .cursorrules)
  with AI_TRX_SOURCE pointing to this source repo, plus the .work.trx/ advisory
  memory skeleton. Never overwrites existing rules or touches application code.
  Zero blocking gates. Use trx-deploy-basic - <target-path>, trx-deploy-basic
  update, trx-deploy-basic status, trx-deploy-basic --no-merge.
---

# trx-deploy-basic

Thin-client deploy of Payment Systems OS (`.ai.trx`). The target repository receives only `.cursorrules` wiring and `.work.trx/`; skills, standards, concepts, and verified sources stay in this source repository and resolve at runtime via `AI_TRX_SOURCE`.

**Non-blocking advisory contract:** adheres to `skills/SKILL_DEPENDENCIES.md` § Non-blocking advisory contract. Never blocks target workflows, never modifies target application code, never clobbers another framework's `.cursorrules`.

**Shell:** `bash <source>/scripts/trx-deploy-basic.sh <target-path> [mode]` · **Merge helper:** `<source>/scripts/trx-cursorrules-merge.sh` · **Verifier:** `<source>/scripts/trx-cursorrules-verify.sh` · **Cohabitation contract:** `<source>/COHABITATION.md`

---

## Parse invocation

| User says | Direction | Mode |
|-----------|-----------|------|
| `@trx-deploy-basic - /path/to/target` | outbound (from source) | thin bootstrap: full template when no `.cursorrules`, managed `TRX_DESIGN_OS` block when one exists |
| `@trx-deploy-basic` (from target) | in-place | idempotent re-run |
| `@trx-deploy-basic update` | in-place / outbound | refresh `TRX_DESIGN_OS` managed block + repair `AI_TRX_SOURCE` & script paths + list `.work.trx/` merge candidates |
| `@trx-deploy-basic status` | report | read-only verification via `scripts/trx-cursorrules-verify.sh` |
| `@trx-deploy-basic --no-merge` | opt-out | create `.work.trx/` only; leave existing `.cursorrules` completely untouched |

Argument verbs accept `--` or bare form (`update` == `--update`, `status` == `--status`), `-`/`--` separators are ignored, and `<target-path>` may appear in any position.

---

## What gets written (local target surface only)

| Path | Source | If exists |
|------|--------|-----------|
| `.cursorrules` (none exists) | `templates/cursorrules.template` with `AI_TRX_SOURCE=<canonical source>`, sister registry filled, script paths baked | — |
| `.cursorrules` (owned by another framework) | `templates/cursorrules.trx.snippet.template` appended inside `<!-- TRX_DESIGN_OS_BEGIN -->` … `<!-- TRX_DESIGN_OS_END -->` | existing bytes preserved untouched; `update` refreshes only the region |
| `.work.trx/` 13 template files (`README.md`, `coverage.md`, `context/HANDOFF.md`, `plans/NEXT.md`, `plans/UNKNOWNS.md`, `system/README.md`, `system/system-profile.md`, `system/flow-map.md`, `findings/findings-register.md`, `recommendations/RECOMMENDATIONS.md`, `research/sources.md`, `reference/PROCESSOR_MATRIX.md`, `reference/JURISDICTION_SCOPE.md`) | `templates/work/*.template` | skip (preserve) |
| `.work.trx/{context,plans,system,findings,recommendations,reports,research,reference,drafts}/` | empty scaffold dirs | skip (preserve) |

**Sync rule:** must match `templates/bootstrap.sh`, `templates/README.md`, `scripts/trx-deploy-basic.sh` `WORK_FILES`/`WORK_DIRS`, and `skills/trx-bootstrap/skill.md`.

---

## Execution Protocol

1. **Validate inputs:** confirm source `templates/cursorrules.template` + `skills/` exist and target directory exists (if invoked outbound without `<target-path>`, ask the operator for the target path rather than guessing).
2. **Run script:** `bash <source>/scripts/trx-deploy-basic.sh "<target-path>" [mode]`.
   - If target `.cursorrules` has an unmatched `TRX_DESIGN_OS` marker, the script leaves the file untouched and reports exact marker lines for manual cleanup.
   - `--force` requires explicit `confirm-overwrite-cursorrules` token (never run without same-message approval).
3. **Update-merge (`update` mode only):** for any `.work.trx/` merge candidates reported, append only new template headings while preserving all existing findings, recommendations, and handoff rows.
4. **Verify:** review post-deploy output from `scripts/trx-cursorrules-verify.sh` and report exact status.

---

## Completion

| # | Check | Result |
|---|-------|--------|
| 1 | `.cursorrules` wired (`AI_TRX_SOURCE` set or `TRX_DESIGN_OS` block present, outside content byte-identical) | |
| 2 | `.work.trx/` advisory memory skeleton created without overwriting existing user data | |
| 3 | Post-deploy `trx-cursorrules-verify.sh` output reported verbatim | |

- **Operator handoff:** close per the Operator handoff contract in `skills/SKILL_DEPENDENCIES.md` (Form A single line when nothing is needed; otherwise numbered `**Needs your approval:**` with `path:L<n>`, numbered `**Needs your answer:**`, and one `**Next step:**`).

## Next commands (in target project)

```text
@trx-discover scan
@trx-audit quick
```
