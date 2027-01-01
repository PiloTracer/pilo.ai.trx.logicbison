# Adopting Payment Systems OS alongside Agent OS (`.ai`)

**Status:** Reference guide — 2026-12-31
**Needs:** none

If your repository already uses Agent OS (`.ai`) for software engineering and/or Business OS (`.ai.biz`) for commercial strategy, Payment Systems OS (`.ai.trx`) installs cleanly beside them with zero disruption.

## How they work together

| Framework | Memory dir | Role | Hands off to |
|-----------|-----------|------|--------------|
| **Payment Systems OS (`.ai.trx`)** | `.work.trx/` | Evaluation (read-only, apart from opt-in `@trx-fix` code fixes) of payment security, compliance, network rules, processor rails, and operational performance; produces prioritized improvement recommendations | `@ai-director` (to implement code/infra changes) · `@biz-director` (for pricing/commercial model shifts) |
| **Agent OS (`.ai`)** | `.work/` | Feature design, code implementation, DB migrations, tests, and deployment | `@trx-director` (for payment-layer evaluation before/after shipping payment changes) |
| **Business OS (`.ai.biz`)** | `.work.biz/` | Strategy, pricing model, go-to-market, sales pipeline | `@trx-director` (when pricing, geography, or marketplace monetization introduces payment constraints) |

## How Agent OS finds and calls this framework

- **Discovery:** Agent OS runs `scripts/sister-discovery.sh`. The usual folder names are tried first. A renamed folder is recognised by `skills/README.md` + `skills/trx-director/skill.md`, as long as it sits beside the Agent OS checkout. Keep those two paths. Anywhere else, set `AI_TRX_SOURCE=<path>` (environment or the target's `.cursorrules`).
- **Check it:** `bash <agent-os>/scripts/sister-discovery.sh resolve trx` prints the path. Exit 1 means not installed, 3 means two checkouts match.
- **Calling:** `@x-director` sends payment requests to `@trx-director` with the prefix `[via x-director]` and gets a `## trx result` block back (`skills/SKILL_DEPENDENCIES.md` § Orchestrated invocation contract). No deploy into the target repo is needed for this.
- **Building payment code:** `@trx-director` advises, `@ai-director` builds the accepted items, `@trx-director` re-checks.

## Non-destructive installation

From the Payment Systems OS source repository (thin-client recommended):

```bash
bash scripts/trx-deploy-basic.sh /abs/path/to/your-app
```

What changes in `/abs/path/to/your-app`:
1. Your existing `.cursorrules` is **preserved byte-for-byte**; one managed block (`<!-- TRX_DESIGN_OS_BEGIN -->` … `<!-- TRX_DESIGN_OS_END -->`) is appended at the end.
2. `.work.trx/` is created as an isolated advisory memory directory.
3. Zero files in `.work/`, `.work.biz/`, `src/`, or CI workflows are touched.
4. No blocking gates or blocking hooks are added.

## Next action

Next action: run `bash scripts/trx-deploy-basic.sh /abs/path/to/your-app`, then invoke `@trx-discover scan` in the target repository.
