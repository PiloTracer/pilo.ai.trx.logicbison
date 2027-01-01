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
