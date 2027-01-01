# Payment Systems OS skills (`.ai.trx/skills/`)

Portable, tool-agnostic payment system evaluation and improvement workflows. Each skill is a folder with `skill.md`.

**Identifiers:** Folder name = stable skill id (YAML `name:` in `skill.md` must match). Invoke as `@<skill-id>`.
**Invocation punctuation:** Use ASCII hyphen `-` between verb and argument (`@trx-audit layer - 1`).
**Work tree paths:** `{WORK_TRX_ROOT}` = `.work.trx/` at project root.
**Zero-gate guarantee:** Every skill below is strictly non-blocking and runs immediately with zero prerequisite gates.

---

## Naming protocol

| Rule | Requirement |
|------|-------------|
| **Shape** | `trx-{role}` in **kebab-case** |
| **Prefix** | `trx-` for all 19 skills (infrastructure, discovery, rule layers 1–4, operations, roadmap, fixes, review) |
| **Stable id** | Folder name = `name:` in frontmatter = `@` handle |

---

## Registered skills

| Skill id | Folder | Layer / Area | Role |
|----------|--------|--------------|------|
| trx-deploy-basic | `trx-deploy-basic/` | Infrastructure | Thin-client bootstrap (`.cursorrules` or managed `TRX_DESIGN_OS` block + `.work.trx/`); skills load via `AI_TRX_SOURCE` |
| trx-deploy-files | `trx-deploy-files/` | Infrastructure | Fat-client vendored deploy of `.ai.trx/` into a target project (no-overwrite default) |
| trx-bootstrap | `trx-bootstrap/` | Infrastructure | Optional scaffold of `.work.trx/` and `.cursorrules` from templates |
| trx-session | `trx-session/` | Infrastructure | Session bookends + scoped git (`start`, `close`, `commit`, `add`, `context`, `status`) |
| trx-director | `trx-director/` | Orchestrator | Free-text router; maps payment requests across Layers 1–4 + Ops, never blocks or dead-ends |
| trx-sources | `trx-sources/` | Sources | Curate, grade (`A`–`D`), and check freshness of official payment specs, regulations, and processor docs |
| trx-discover | `trx-discover/` | Discovery | Read-only scan of payment code, SDKs, rails, webhooks, auth flows, and operating jurisdictions |
| trx-audit | `trx-audit/` | Holistic Audit | Full multi-layer evaluation across Layers 1–4 + Operations without conflating layers; writes dated report + findings + recommendations |
| trx-advisory | `trx-advisory/` | Counsel | Situational payment counsel: layer separation, ranked options, graded evidence, anti-advice, rollback-safe recommendation |
| trx-security-pci | `trx-security-pci/` | Layer 1: Security | PCI DSS v4.0.1 posture, SAQ scoping (A/A-EP/D), tokenization, Req 6.4.3 / 11.6.1 script audit, CHD hygiene |
| trx-compliance-geo | `trx-compliance-geo/` | Layer 2: Jurisdiction | OFAC sanctions, FATF Black/Grey lists, EBA PSD2/SCA & exemptions, US Nacha ACH & Durbin |
| trx-network-3ds | `trx-network-3ds/` | Layer 3: Network | EMV 3DS 2.2+, Visa Secure / MC Identity Check / Amex SafeKey, Visa/MC Core Rules, MCCs, surcharging, disputes |
| trx-processor-rails | `trx-processor-rails/` | Layer 4: Processor | Stripe / Connect / Restricted Businesses, Adyen, PayPal Checkout & Payouts, e-wallet compatibility, outbound payouts |
| trx-auth-optimize | `trx-auth-optimize/` | Operations | Authorization rate diagnostics, soft vs. hard decline retry hygiene, network tokens, Account Updater, local acquiring |
| trx-reconcile-ops | `trx-reconcile-ops/` | Operations | Idempotency keys, webhook signature/ordering/replay safety, payout state machines, 3-way ledger reconciliation |
| trx-dispute-ops | `trx-dispute-ops/` | Operations | Fraud controls and merchant monitoring, chargeback lifecycle, compelling evidence (CE 3.0), pre-dispute alerts, VAMP/ECP monitoring ratios |
| trx-roadmap | `trx-roadmap/` | Planning | Convert findings into Quick Wins → Structural Hardening → Strategic Upgrades with handoff specs for `@ai-director` |
| trx-fix | `trx-fix/` | Remediation (opt-in) | Edit payment code only on a developer's explicit request: one bounded change, tested, with a way to undo it |
| trx-review | `trx-review/` | Lifecycle | Track recommendation adoption, measured operational lift, source freshness, and advisory calibration |

---

## Canonical command vocabulary

| Verb | Meaning |
|------|---------|
| `status` | Read-only state or coverage report |
| `init` | Optional one-time `.work.trx/` scaffold (`trx-bootstrap`) |
| `scan` / `profile` / `flows` | Read-only discovery of payment code, system profile, and flow maps (`trx-discover`) |
| `full` / `quick` / `layer` | Multi-layer or targeted payment system audit (`trx-audit`) |
| `evaluate` | Run a focused, non-blocking evaluation for one rule layer or operational area |
| `saq-check` / `script-audit` | Focused PCI SAQ tier or Req 6.4.3 / 11.6.1 checkout script audits (`trx-security-pci`) |
| `region` / `licensing` | Country or region evaluation and flow-of-funds licence mapping (`trx-compliance-geo`) |
| `sanctions` / `sca` / `ach` | Focused OFAC/FATF, EBA PSD2/SCA, or US Nacha ACH evaluations (`trx-compliance-geo`) |
| `3ds` / `mcc` / `disputes` | Focused EMV 3DS 2.2+, MCC/surcharging, or scheme dispute window evaluations (`trx-network-3ds`) |
| `choose - <need>` | Recommend payment methods and providers before any affiliation or code exists (`trx-processor-rails`) |
| `wallets` / `payouts` / `restricted-check` | Focused e-wallet, outbound payout, or restricted-business evaluations (`trx-processor-rails`) |
| `declines` / `retries` | Focused decline taxonomy and smart retry audits (`trx-auth-optimize`) |
| `idempotency` / `webhooks` / `ledger` | Focused money-movement safety and 3-way reconciliation audits (`trx-reconcile-ops`) |
| `fraud` | Design or evaluate fraud controls, rule testing and merchant monitoring (`trx-dispute-ops`) |
| `evidence` / `ratios` | Focused compelling evidence and VAMP/ECP monitoring ratio audits (`trx-dispute-ops`) |
| `build` / `quick-wins` / `reprioritize` | Build or refine phased improvement roadmaps (`trx-roadmap`) |
| `fix` / `plan` | Apply one explicitly requested payment code fix, or write its spec without editing (`trx-fix`) |
| `advise` / `triage` / `compare` | Situational counsel, triage, or option comparison (`trx-advisory`) |
| `find` / `list` / `add` / `check-freshness` | Official source lookup, catalog listing, addition, and staleness audit (`trx-sources`) |
| `weekly` / `monthly` / `quarterly` | Periodic adoption, freshness, and recommendation calibration reviews (`trx-review`) |
| `start` / `close` / `context` / `commit` / `add` | Session lifecycle and scoped git checkpoints (`trx-session`) |
| `update` / `copy` | Non-destructive framework deploy and refresh (`trx-deploy-basic`, `trx-deploy-files`) |
