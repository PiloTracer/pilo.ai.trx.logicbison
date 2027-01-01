# Payment Systems OS — non-blocking payment evaluation & improvement

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Version: v0.1.0](https://img.shields.io/badge/Version-v0.1.0-blue.svg)](CHANGELOG.md)

> Payment systems accumulate silent risks: creeping PCI scope, outdated 3DS flows, conflated scheme vs. processor rules, unmonitored ACH returns, broken webhook reconciliation, and avoidable soft declines. **Payment Systems OS (`.ai.trx`)** evaluates how your payment system actually operates today and delivers verifiable, prioritized improvement recommendations — **and it never stops or blocks anything.**

**Core Mandate (Non-Blocking Advisory Only):** Payment Systems OS exists to inspect, evaluate, and recommend improvements to payment systems. It has **zero blocking prerequisite gates**, **zero stop-work hooks**, and **never blocks deploys, builds, commits, or transactions**. Evaluations never change your application code; the opt-in `@trx-fix` skill does so only when a developer explicitly asks. Every finding is advisory, evidence-graded, and separated cleanly by rule layer.

**Platform:** Developed and verified on **Linux** (bash, git, rsync, perl, python3). Shell scripts and docs assume a POSIX environment. Run `bash scripts/framework-verify.sh` to confirm the baseline toolchain and wiring on your host.

**Works with:** Cursor, Claude Code, Codex, Qwen Code, and any agent that reads project files. OpenCode and other host configs remain owned by your primary Agent OS (`.ai/`) when co-installed.

```bash
bash .ai.trx/templates/bootstrap.sh    # 30-second optional scaffold, any project
```

Or run evaluations immediately in chat (no bootstrap gate required):

```text
@trx-discover scan                 # map processors, rails, webhooks, auth flows (read-only)
@trx-audit full                    # evaluate all 4 rule layers + operations
@trx-security-pci evaluate         # Layer 1: PCI DSS v4.0.1 scope & script governance
@trx-compliance-geo evaluate       # Layer 2: OFAC, FATF, PSD2/SCA, Nacha ACH, Durbin
@trx-network-3ds evaluate          # Layer 3: EMV 3DS 2.2+, Visa/MC/Amex rules & MCCs
@trx-processor-rails evaluate      # Layer 4: Stripe/Adyen/PayPal, e-wallets, payouts
@trx-roadmap build                 # turn findings into a safe, phased improvement backlog
```

**Lost?** → [`START_HERE.md`](START_HERE.md) · **All commands** → [Skills at a glance](#skills-at-a-glance)

---

## What you get

- **19 skills** (`@trx-*`) — zero prerequisite gates; run any evaluation at any time, even on an unbootstrapped repository.
- **Four-layer rule separation** — strict boundaries between Global Security (Layer 1), Jurisdiction & Sanctions (Layer 2), Network & Scheme (Layer 3), and Processor / E-Wallets / Payouts (Layer 4), plus cross-cutting Payment Operations, so the AI never conflates a Stripe policy with a PCI mandate or a Visa rule with an OFAC statute.
- **Verifiable primary sources** — grounded in 15 official specification portals and regulatory libraries in [`docs/sources/verified-sources.md`](docs/sources/verified-sources.md), with `A`–`D` evidence grading and freshness windows, plus a country-by-country [jurisdiction atlas](docs/sources/global-jurisdictions.md).
- **`.work.trx/`** — isolated advisory memory: system profile, payment flow maps, dated audit reports, coverage ledger (`coverage.md`), findings register, and a scored recommendation ledger (`recommendations/RECOMMENDATIONS.md`) so advice improves over time.
- **Cardholder Data (CHD) zero-exposure hygiene** — never stores PANs, CVVs, Track data, bank account numbers, or live secret keys in `.work.trx/`.
- **Coexists peacefully with sister frameworks** — a project already running Agent OS (`.ai`), Business OS (`.ai.biz`), or UI Design OS (`.ai.ui`) keeps its `.cursorrules`; Payment Systems OS appends one managed block (`<!-- TRX_DESIGN_OS_BEGIN -->` … `<!-- TRX_DESIGN_OS_END -->`) and never touches anything outside it (see [`COHABITATION.md`](COHABITATION.md)).

---

## Path convention (read this once)

Docs show paths like `.ai.trx/START_HERE.md` when Payment Systems OS is vendored inside an application repo. When the **git root is this framework repository**, the same files live at the repo root **without** the `.ai.trx/` prefix.

| Layout | Where Payment Systems OS lives | Example |
|--------|-------------------------------|---------|
| **Thin-client** (recommended) | `$AI_TRX_SOURCE/` (shared source checkout) | `$AI_TRX_SOURCE/skills/trx-audit/skill.md` |
| **Fat-client** (vendored) | `your-project/.ai.trx/` | `.ai.trx/START_HERE.md`, `.ai.trx/skills/` |
| **Self-hosted** (this repo) | repo root *is* the tree | `START_HERE.md`, `skills/` |

---

## The Four Rule Layers (never conflated)

| Layer | Scope | Primary Grounding | Dedicated Skill |
|-------|-------|-------------------|-----------------|
| **Layer 1 — Global Security** | Cardholder data protection, PCI DSS v4.0.1, SAQ scoping, tokenization, client-side script integrity (Req 6.4.3 / 11.6.1), key management | PCI Security Standards Council Document Library | `@trx-security-pci` |
| **Layer 2 — Jurisdiction & Sanctions** | Legal prohibitions, sanctions screening, high-risk AML/KYC jurisdictions, regional bank/auth mandates | OFAC, FATF Grey/Black Lists, EBA PSD2/SCA, Nacha Operating Rules, US Durbin | `@trx-compliance-geo` |
| **Layer 3 — Network & Scheme** | Card network rules, EMV 3DS 2.2+ protocol & liability shift, MCCs, surcharging caps, chargeback windows & monitoring | EMVCo 3DS, Visa Secure / Core Rules, Mastercard Identity Check / Rules, Amex SafeKey (J/Secure, ProtectBuy) | `@trx-network-3ds` |
| **Layer 4 — Processor, E-Wallets & Payouts** | Gateway APIs, restricted industries, e-wallet recurring vs. one-time support, dynamic payment methods, outbound payouts & marketplace flows | Stripe Docs & Restricted Businesses, Adyen Docs, PayPal Developer Docs | `@trx-processor-rails` |
| **Cross-Cutting — Payment Operations** | Auth rate optimization, soft/hard decline retries, idempotency, webhooks, 3-way reconciliation, dispute ops, failover | Operational Excellence Standard + telemetry/code evidence | `@trx-auth-optimize` · `@trx-reconcile-ops` · `@trx-dispute-ops` |

---

## Non-blocking evaluation loop

Payment Systems OS never blocks work. Missing context degrades gracefully into explicit `Unknown` / `Assumption` tags alongside actionable recommendations:

```text
  [Optional] @trx-bootstrap init   (or thin-client @trx-deploy-basic)
        │  Creates .work.trx/ advisory memory (never required to start)
        ▼
  @trx-discover scan               (read-only codebase & architecture scan)
        │  Produces: system-profile.md, flow-map.md, processor & jurisdiction inventory
        ▼
  @trx-audit full                  (or any single-layer skill directly)
        │  Evaluates Layer 1 · Layer 2 · Layer 3 · Layer 4 · Operations
        │  Produces: dated report in .work.trx/reports/ + findings + recommendations
        ▼
  @trx-roadmap build               (prioritized Quick Wins → Structural → Strategic)
        │  Hand off approved improvements to the operator or @ai-director,
        │  or ask for one bounded, tested fix with @trx-fix
        ▼
  @trx-review monthly / quarterly  (score adoption, measured lift, source freshness)
```

---

## Skills at a glance

All **19** skills live under [`skills/`](skills/README.md) (19 skills in total). Invoke as `@<skill-id>` plus a mode. Every skill is non-blocking.

| Skill | One line | Typical invoke |
|-------|----------|----------------|
| **trx-deploy-basic** | Thin-client bootstrap (`.cursorrules` managed block + `.work.trx/`) | `- <path>` · `update` · `status` |
| **trx-deploy-files** | Fat-client vendored deploy of `.ai.trx/` (no-overwrite default) | `copy - <path>` · `update` · `status` |
| **trx-bootstrap** | Optional scaffold of `.work.trx/` and `.cursorrules` from templates | `init` · `status` |
| **trx-session** | Session bookends + scoped git checkpoints; updates HANDOFF + NEXT | `start` · `close` · `commit` · `add` · `context` · `status` |
| **trx-director** | Universal free-text orchestrator; maps intent across layers, never blocks or dead-ends | `- <free-text request>` |
| **trx-sources** | Curate, grade (`A`–`D`), and check freshness of official payment docs & regulations | `find - <topic>` · `list` · `add` · `check-freshness` · `status` |
| **trx-discover** | Read-only scan of payment code, configs, rails, webhooks, auth flows, and jurisdictions | `scan` · `profile` · `flows` · `status` |
| **trx-audit** | Holistic multi-layer evaluation across all 4 rule layers + payment operations | `full` · `quick` · `layer - <id>` · `status` |
| **trx-advisory** | Situational payment counsel: layer separation, ranked options, anti-advice, tradeoffs | `advise - <situation>` · `provider - <question>` · `triage` · `compare` · `status` |
| **trx-security-pci** | Layer 1 evaluation: PCI DSS v4.0.1, SAQ scoping, tokenization, script integrity, CHD hygiene | `evaluate` · `saq-check` · `script-audit` · `status` |
| **trx-compliance-geo** | Layer 2 evaluation: OFAC sanctions, FATF lists, EBA PSD2/SCA, Nacha ACH, Durbin routing | `evaluate` · `sanctions` · `sca` · `ach` · `status` |
| **trx-network-3ds** | Layer 3 evaluation: EMV 3DS 2.2+, Visa/MC/Amex programs, liability shift, MCCs, surcharging | `evaluate` · `3ds` · `mcc` · `disputes` · `status` |
| **trx-processor-rails** | Layer 4 evaluation: Stripe/Adyen/PayPal, restricted businesses, e-wallets, outbound payouts, payment-method choice | `evaluate` · `choose` · `wallets` · `payouts` · `restricted-check` · `status` |
| **trx-auth-optimize** | Evaluate authorization rates, soft/hard decline retries, network tokens, local acquiring | `evaluate` · `declines` · `retries` · `status` |
| **trx-reconcile-ops** | Evaluate idempotency, webhook safety, payout state machines, and 3-way ledger reconciliation | `evaluate` · `idempotency` · `webhooks` · `ledger` · `status` |
| **trx-dispute-ops** | Design and evaluate fraud controls and merchant monitoring; evaluate chargeback defense, compelling evidence, dispute ratios, and VAMP/ECP exposure | `evaluate` · `fraud` · `evidence` · `ratios` · `status` |
| **trx-roadmap** | Convert findings into a safe, phased improvement plan with handoff specs for engineering | `build` · `quick-wins` · `reprioritize` · `status` |
| **trx-fix** | Opt-in code fixes: edits payment code only when a developer explicitly asks, with a test and a way to undo it | `fix - <target>` · `plan - <target>` · `status` |
| **trx-review** | Periodic review of recommendation adoption, measured operational outcomes, and source freshness | `weekly` · `monthly` · `quarterly` · `status` |

Advisory workflow map and contracts: [`skills/SKILL_DEPENDENCIES.md`](skills/SKILL_DEPENDENCIES.md).

---

## First-time setup (human or agent)

**Recommended (thin-client into an existing app repo):**

```bash
bash /abs/path/to/pilo.ai.trx.logicbison/scripts/trx-deploy-basic.sh /abs/path/to/your-app
```

**Or fat-client (vendored `.ai.trx/`):**

```bash
bash .ai.trx/templates/bootstrap.sh
```

Then run `@trx-discover scan` or jump straight into any evaluation skill (for example `@trx-audit quick` or `@trx-security-pci evaluate`).

---

## Advisory Disclaimer

Payment Systems OS delivers technical, architectural, and operational evaluations grounded in published primary specifications and regulatory standards. It is **not formal legal advice** and **not a Qualified Security Assessor (QSA) Report on Compliance (ROC)**. For legally binding determinations (sanctions licensing, surcharging statutes, regulated money transmission, PCI attestation), findings explicitly recommend verification with qualified legal counsel or a QSA.

---

## License

MIT — see [`LICENSE`](LICENSE).
