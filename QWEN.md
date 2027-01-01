# QWEN.md - Payment Systems OS source repo

Adapter for Qwen Code only. **`.cursorrules` (repo root) is the binding rulebook** and outranks this file and defaults; read it at session start. When this file and `.cursorrules` disagree, `.cursorrules` wins.

## What this repo is

The root **is** the Payment Systems OS (`.ai.trx`) framework tree (self-hosted source), not a consumer payment application.

- No `.ai.trx/` prefix here. Docs showing `.ai.trx/skills/...` mean `skills/...` in this repo. In consumer projects the prefix (or `$AI_TRX_SOURCE/`) is real.
- Repo role is **source** when `skills/trx-session/skill.md` sits at the repo root, **target** otherwise.
- Pure Markdown + bash: no application runtime, no database, no containers.
- **19 skills** under `skills/`, every id `trx-` prefixed.
- **Cardinal invariant:** strictly advisory, evaluation-only (except `trx-fix`, which edits code only on explicit request), **zero blocking gates**, **never stops or blocks anything**.

## `@trx-<skill> <args>` = framework skill, not a tool skill

Invocations like `@trx-audit full`, `@trx-security-pci evaluate`, `@trx-director - <text>` are markdown-defined framework skills.

- Resolve `skills/<name without @>/skill.md` in this repo (or `$AI_TRX_SOURCE/skills/...` in thin-client targets).
- Parse arguments with that skill's **Parse invocation** table.
- Read only Tier 1 context (`START_HERE.md` § 3) at session start; load layer standards and concepts on demand so rule layers are never conflated.

| Prefix | Source root |
|--------|-------------|
| `@trx-*` | **this repo** |
| `@ai-director`, `@x-director`, engineering skills | Agent OS registry entry in `.cursorrules` or `AGENT_OS_SOURCE` |
| `@biz-*` / `@ui-*` / `@cto-*` / `@soc-*` / `@flutter-*` / `@mlt-*` | Resolve the matching prefix with `bash scripts/sister-discovery.sh resolve <fw>` from the TRX source root |

## State and artifacts (`.work.trx/`, always local)

| Need | Path |
|------|------|
| Session handoff | `.work.trx/context/HANDOFF.md` (`HANDOFF.archive.md` for history) |
| Evaluation queue / next action | `.work.trx/plans/NEXT.md` |
| Open system unknowns | `.work.trx/plans/UNKNOWNS.md` |
| Advisory coverage map (non-blocking) | `.work.trx/coverage.md` |
| Discovered system topology & flows | `.work.trx/system/system-profile.md`, `.work.trx/system/flow-map.md` |
| Active findings register | `.work.trx/findings/findings-register.md` |
| Recommendation & outcome ledger | `.work.trx/recommendations/RECOMMENDATIONS.md` |
| Immutable dated evaluation reports | `.work.trx/reports/YYYYMMDD-<topic>.md` |
| Declared change scope | `.work.trx/touch-scope` |

## Verify: plain bash on the host

```bash
bash scripts/framework-verify.sh      # framework self-check; expect exit 0, 0 FAIL lines
bash scripts/advisory-verify.sh       # non-blocking evidence, coverage & CHD-hygiene check
bash scripts/touch-scope-verify.sh    # changed files vs .work.trx/touch-scope
bash scripts/blast-radius-check.sh    # measures next commit blast radius
```

## Non-negotiables (full text in `.cursorrules`)

- **Never block or stop anything:** zero prerequisite gates, warn-only hooks, graceful degradation when system inputs are incomplete.
- **Never conflate rule layers:** tag every finding `[L1: Security]`, `[L2: Jurisdiction]`, `[L3: Network]`, `[L4: Processor]`, or `[OPS: Operations]`.
- **Zero CHD/secret exposure:** never write PANs, CVVs, raw bank numbers, live API keys, or webhook secrets into `.work.trx/`.
- **Same-message approval for git/destructive ops:** never `git commit`, `git push`, delete files, or modify protected files without explicit same-message operator request.
- **No AI attribution:** follow the Axioms block at the top of `.cursorrules`.
- **Operator handoff contract:** close every operator-facing response per `skills/SKILL_DEPENDENCIES.md` (Form A single line when nothing is needed; otherwise numbered `**Needs your approval:**` with `path:L<n>`, numbered `**Needs your answer:**`, and one `**Next step:**`).
