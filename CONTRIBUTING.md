# Contributing to Payment Systems OS

## Scope of contributions

| Welcome | Out of scope |
|---------|--------------|
| New or improved **payment evaluation skills** under `skills/<id>/skill.md` | Blocking gates or stop-work enforcement hooks |
| **Rule-layer standards** under `standards/` (strictly separated by layer) | Project-specific production telemetry, PANs, or secrets |
| **Concept** playbooks under `concepts/<id>/prompt.md` | Tool-specific lock-in |
| **Verified official sources** in `docs/sources/verified-sources.md` | Unverified or undated regulatory claims |
| Bug fixes / script hardening / doc clarity improvements | Adding `AGENTS.md` |

## Non-negotiable design rule

Payment Systems OS is **strictly advisory, evaluation-only, and non-blocking**. Contributions must never introduce prerequisite gates that refuse evaluation, hooks that block commits, or skills that mutate target application code without explicit operator direction outside `.work.trx/`.

## Adding a new skill

```text
skills/<skill-id>/
├── skill.md       # required — YAML frontmatter + non-blocking protocol
└── reference.md   # optional — extended layer tables or examples
```

Every skill must:
1. Use the `trx-` kebab-case prefix (`name:` in YAML frontmatter matching folder name).
2. Respect the **Four-Layer Separation Contract** (`CONVENTIONS.md` § Four-layer rule separation).
3. Reference the **Non-blocking advisory contract** and **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`).
4. Reference the **Document clarity contract** when generating reports or plans.

Register the skill in:
- `skills/README.md` § Registered skills
- `skills/SKILL_DEPENDENCIES.md` (advisory workflow map)
- `README.md` § Skills at a glance
- `.cursorrules` § Skills table
- `templates/cursorrules.template` § Skills table
- `templates/cursorrules.trx.snippet.template` § Payment Systems skills
- `scripts/trx-vendor-files.txt` for the skill and its supporting files
- `PROCESS_ROUTER.md` routing table
- `START_HERE.md` decision tree (if operator-facing)

Vendored installs copy only the files in `scripts/trx-vendor-files.txt`. List each
new runtime file on its own line, relative to the repository root. Keep local
configuration, drafts and project memory out of the manifest.

Verify with `bash scripts/framework-verify.sh`.

## License

By contributing you agree your contribution is licensed under the [MIT License](LICENSE).
