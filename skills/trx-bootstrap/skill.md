---
name: trx-bootstrap
description: >-
  Optional one-command setup that scaffolds .work.trx/ advisory memory and
  .cursorrules from templates without overwriting existing files. Never required
  before running evaluations — Payment Systems OS has zero prerequisite gates.
  Use trx-bootstrap init or trx-bootstrap status.
---

# trx-bootstrap — Optional Payment Systems OS Scaffold

**Shell:** `bash .ai.trx/templates/bootstrap.sh` (or `REPO_ROOT=<target> bash <source>/templates/bootstrap.sh`)

**Non-blocking advisory contract:** adheres to `skills/SKILL_DEPENDENCIES.md` § Non-blocking advisory contract. Bootstrapping `.work.trx/` is **optional** — if a user invokes any evaluation skill before bootstrapping, that skill runs anyway and offers to persist outputs if `.work.trx/` is initialized later.

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-bootstrap init` | Create `.work.trx/` skeleton and `.cursorrules` (or append managed `TRX_DESIGN_OS` block if `.cursorrules` belongs to another framework) |
| `@trx-bootstrap status` | Read-only report of `.work.trx/` files, `.cursorrules` wiring, and remaining `REPLACE:` tokens |

**Default:** `status`.

---

## I1 — Init mode (no-overwrite)

1. Run `bash <framework-root>/templates/bootstrap.sh` (or copy missing files from `templates/work/`).
2. If `.cursorrules` already exists and belongs to another OS framework (no `TRX_DESIGN_OS` wiring), do **not** overwrite it — append the managed block using `scripts/trx-cursorrules-merge.sh <project> --layout fat` (or `--layout thin` if thin-client).
3. Scaffolded `.work.trx/` files (must match `templates/bootstrap.sh`, `templates/README.md`, `scripts/trx-deploy-basic.sh` `WORK_FILES`):
   - `.work.trx/README.md`
   - `.work.trx/coverage.md` (informational only — never blocks)
   - `.work.trx/context/HANDOFF.md`
   - `.work.trx/plans/NEXT.md`
   - `.work.trx/plans/UNKNOWNS.md`
   - `.work.trx/system/README.md`, `system/system-profile.md`, `system/flow-map.md`
   - `.work.trx/findings/findings-register.md`
   - `.work.trx/recommendations/RECOMMENDATIONS.md`
   - `.work.trx/research/sources.md`
   - `.work.trx/reference/PROCESSOR_MATRIX.md`, `reference/JURISDICTION_SCOPE.md`
4. Scaffolded directories (`WORK_DIRS`): `context`, `plans`, `system`, `findings`, `recommendations`, `reports`, `research`, `reference`, `drafts`.

---

## I2 — Status mode (read-only)

Inspect and report in a compact table:
- `.cursorrules` presence, wiring state (`present`/`legacy`/`absent`), and `REPLACE:` token count
- `.work.trx/` directory & 13 canonical file presence
- `coverage.md` summary (how many of the 4 Rule Layers + Ops surfaces have been evaluated)
- Open recommendation count in `recommendations/RECOMMENDATIONS.md`

Never emit a blocking message if files are missing — simply recommend `@trx-bootstrap init` or jumping directly into `@trx-discover scan`.

---

## Completion

- **Operator handoff:** close per the Operator handoff contract in `skills/SKILL_DEPENDENCIES.md` (Form A single line when nothing is needed; otherwise numbered `**Needs your approval:**` with `path:L<n>`, numbered `**Needs your answer:**`, and one `**Next step:**`).

## Next commands

```text
@trx-discover scan
@trx-audit quick
```
