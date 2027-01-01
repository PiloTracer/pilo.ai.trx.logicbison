---
name: trx-deploy-files
description: >-
  Fat-client vendored deploy of Payment Systems OS (.ai.trx/) into a target
  project. Default = no-overwrite. Copies framework files into <target>/.ai.trx/,
  scaffolds .work.trx/ on in-place deploy, and wires a fat-layout TRX_DESIGN_OS
  managed block without disturbing other frameworks. Use trx-deploy-files,
  trx-deploy-files update, trx-deploy-files copy - <path>, trx-deploy-files status.
---

# trx-deploy-files

Fat-client deploy of Payment Systems OS (`.ai.trx/`). Choose this when you want skills, standards, concepts, and verified sources vendored offline inside the target repo instead of referencing a live source checkout via `@trx-deploy-basic`.

**Non-blocking advisory contract:** adheres to `skills/SKILL_DEPENDENCIES.md` § Non-blocking advisory contract. Never modifies application code, never overwrites existing target files by default, zero blocking gates.

**Shell:** `bash <source>/scripts/trx-deploy-files.sh <target-path> [--update|--force|status]`

---

## Parse invocation

| User says | Direction | Mode |
|-----------|-----------|------|
| `@trx-deploy-files` | in-place (cwd is target) | copy no-overwrite + scaffold `.work.trx/` + fat managed block |
| `@trx-deploy-files update` | in-place | copy no-overwrite + refresh fat managed block + verifier `--fix` + merge list |
| `@trx-deploy-files copy - /path/to/repo` | outbound | copy no-overwrite to `/path/to/repo/.ai.trx` + fat managed block |
| `@trx-deploy-files status` | report | check `.ai.trx/skills` presence + read-only `trx-cursorrules-verify.sh` |

Path auto-resolution: appends `.ai.trx` unless `<path>` already ends with `.ai.trx`.

---

## Execution Protocol

1. **Run deploy script:** `bash <source>/scripts/trx-deploy-files.sh "<target>" [mode]`.
   - Excludes VCS/CI/deploy-only files (`.github/`, `.gitignore`, `.cursorrules`, `scripts/trx-deploy-*.sh`, `scripts/trx-cursorrules-verify.sh`).
   - Preserves all existing target files via `rsync --ignore-existing` unless `--force` is explicitly requested in the same message.
2. **In-place scaffold:** chains `templates/bootstrap.sh` (`no-overwrite`) and verifies `.cursorrules` with `trx-cursorrules-verify.sh`.
3. **Update-merge (`update` mode):** review any differing files listed as merge candidates and merge new sections rules-aware while preserving target customizations.

---

## Completion

| # | Check | Result |
|---|-------|--------|
| 1 | Destination `.ai.trx/` populated with zero gitignored/secret files | |
| 2 | Existing `.cursorrules` content outside `TRX_DESIGN_OS` markers untouched | |
| 3 | Post-deploy verification reported verbatim | |

- **Operator handoff:** close per the Operator handoff contract in `skills/SKILL_DEPENDENCIES.md`.

## Next commands

```text
@trx-discover scan
@trx-audit full
```
