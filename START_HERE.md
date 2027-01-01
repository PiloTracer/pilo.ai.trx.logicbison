# START HERE — Payment Systems OS operator decision tree

**Purpose:** Answer one question fast: *"Which evaluation or improvement skill should I run right now?"*

**Core Guarantee:** Every skill in Payment Systems OS is **strictly advisory and non-blocking**. You can run any skill immediately — even before bootstrap, even with incomplete information. Missing inputs are marked `Unknown`, never turned into a gate stop.

**Paths:** In a vendored consumer repo, prefix with `.ai.trx/`. In thin-client mode, resolve via `$AI_TRX_SOURCE/`. When Payment Systems OS **is** the repo root (self-hosted), use `START_HERE.md`, `skills/`, `standards/` directly.

---

## 0. Three things to know

1. **Evaluate and recommend — never block.** Payment Systems OS inspects systems read-only, writes advisory artifacts only under `.work.trx/`, and never halts commits, deploys, or operations.
2. **Never conflate the four rule layers.** Keep Layer 1 (PCI DSS Security), Layer 2 (Jurisdiction & Sanctions), Layer 3 (Card Networks & 3DS), and Layer 4 (Processors, E-Wallets & Payouts) strictly separate in every finding.
3. **Never copy Cardholder Data (CHD) or secrets into `.work.trx/`.** Redact PANs, CVVs, account numbers, and API keys before recording any observation.

---

## 1. Decision tree

```text
┌──────────────────────────────────────────────────────────┐
│  What payment question or system evaluation do you need? │
└──────────────────────────────────────────────────────────┘
       │
       ├── "Optional scaffold / set up .work.trx/" ──► `@trx-bootstrap init` · `bash .ai.trx/templates/bootstrap.sh`
       │
       ├── "Map how this repo processes payments today" ──► `@trx-discover scan`
       │
       ├── "Full multi-layer payment system audit" ──► `@trx-audit full` (or `@trx-audit quick`)
       │
       ├── "PCI DSS v4.0.1 / SAQ scope / card data / checkout scripts" (Layer 1) ──► `@trx-security-pci evaluate`
       │
       ├── "OFAC / FATF / EU PSD2-SCA / US Nacha ACH / Durbin" (Layer 2) ──► `@trx-compliance-geo evaluate`
       │
       ├── "Rules in a specific country / do we need a licence?" (Layer 2) ──► `@trx-compliance-geo region - <country>` · `licensing`
       │
       ├── "EMV 3DS 2.2+ / Visa Secure / MC Identity Check / SafeKey / MCC / surcharging" (Layer 3) ──► `@trx-network-3ds evaluate`
       │
       ├── "Stripe / Connect / Adyen / PayPal / e-wallets / payouts / restricted industries" (Layer 4) ──► `@trx-processor-rails evaluate`
       │
       ├── "Authorization rates / soft declines / smart retries / network tokens" ──► `@trx-auth-optimize evaluate`
       │
       ├── "Idempotency / webhooks / duplicate charges / 3-way reconciliation" ──► `@trx-reconcile-ops evaluate`
       │
       ├── "Fraud / card testing / velocity rules / risky merchants" ──► `@trx-dispute-ops fraud`
       │
       ├── "Chargebacks / disputes / compelling evidence / VAMP & ECP ratios" ──► `@trx-dispute-ops evaluate`
       │
       ├── "Prioritize findings into a safe improvement roadmap" ──► `@trx-roadmap build`
       │
       ├── "Messy architectural or vendor tradeoff ('should we add Adyen?')" ──► `@trx-advisory advise - <situation>`
       │
       ├── "We want to be the gateway / PSP / PayFac" ──► `@trx-advisory provider - <question>`
       │
       ├── "Check official standards, regulations, or source freshness" ──► `@trx-sources list` · `@trx-sources check-freshness`
       │
       ├── "Track adopted recommendations & measured impact" ──► `@trx-review monthly` · `@trx-review quarterly`
       │
       ├── "Open / close a session or inspect status" ──► `@trx-session start` · `@trx-session status` · `@trx-session close`
       │
       └── "Not sure which skill fits" ──► `@trx-director - <describe your payment system or question>`
```

---

## 2. Resume / orient (<=5 minutes)

| Need | Command |
|------|---------|
| **Where am I / what's next?** | `@trx-session status` + `.work.trx/coverage.md` + `.work.trx/context/HANDOFF.md` + `.work.trx/plans/NEXT.md` |
| Which layers have been evaluated? | Read `.work.trx/coverage.md` (advisory map — never blocks) |
| What recommendations are open? | Read `.work.trx/recommendations/RECOMMENDATIONS.md` |
| Free-text request / unsure of skill | `@trx-director - <describe what you want>` · `@x-director - <cross-framework request>` |

---

## 3. Reading order (two tiers — lean context budget)

Load Tier 1 via `@trx-session start` or `@trx-session context` (read-only). Never bulk-load all skills or standards at once.

### Tier 1 — every session start

| # | File | Why |
|---|------|-----|
| 1 | `.cursorrules` | Identity, global axioms, non-blocking advisory mandate, protected files |
| 2 | `.work.trx/coverage.md` | Which rule layers and operational surfaces have been evaluated |
| 3 | `.work.trx/context/HANDOFF.md` | Last session bookmark |
| 4 | `.work.trx/plans/NEXT.md` | Active improvement evaluation queue |
| 5 | `.work.trx/plans/UNKNOWNS.md` | Open system unknowns (missing jurisdictions, processor configs, metrics) |

### Tier 2 — on demand only

| Read it when | File |
|--------------|------|
| You invoke a skill | That `skills/<id>/skill.md` only |
| Evaluating one specific rule layer | Only that layer's standard under `standards/20261231-LAYER*.md` + its concept prompt |
| Verifying regulatory/spec citations | Relevant layer section in `docs/sources/verified-sources.md` |
| Building a roadmap or tracking outcomes | `.work.trx/recommendations/RECOMMENDATIONS.md` and `.work.trx/findings/findings-register.md` |
| Implementing recommended code changes | `@trx-fix fix - <finding or path>` for one bounded fix you explicitly request; `@ai-director` for larger work. No other `trx-*` skill edits app code |

---

## 4. Anti-patterns to refuse

- **Blocking or stopping work** — never emit a blocking gate stop, never refuse to evaluate because `.work.trx/` or an upstream profile is missing.
- **Conflating rule layers** — never cite a Stripe Restricted Business rule as "federal law", never cite PCI DSS as an SCA mandate, never cite Visa Core Rules as a processor API limitation.
- **Unverified or undated regulatory claims** — always cite the exact official source and evidence grade (`A`–`D`), or explicitly mark `Unverified`.
- **Storing CHD / PAN / CVV / live API keys** in `.work.trx/` reports, logs, or examples.
- **Mutating target application code** during an evaluation skill — output structured recommendations and hand off implementation to the operator or `@ai-director`. Only `@trx-fix` edits code, and only on explicit request.
- **Unscored recommendations** — every consequential recommendation goes into `.work.trx/recommendations/RECOMMENDATIONS.md` with an observable expected outcome so `@trx-review` can measure whether it worked.
