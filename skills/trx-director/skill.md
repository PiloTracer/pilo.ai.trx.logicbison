---
name: trx-director
description: >-
  Universal free-text payment systems orchestrator. Accepts natural-language
  payment evaluation or improvement requests, classifies intent cleanly across
  the 4 Rule Layers + Payment Operations without conflating layers, routes to
  the right trx-* skill(s), never blocks on missing prerequisites, never
  dead-ends (defaults to @trx-advisory), sends explicitly requested payment
  fixes to @trx-fix, and hands larger code work to @ai-director or @x-director. Use trx-director - <free-text request>.
---

# trx-director — Payment Systems Request Orchestrator

**Purpose:** Describe any payment system question, architecture concern, compliance check, or operational pain point in plain language. `trx-director` separates the request cleanly across the four rule layers + operations and routes directly to the right evaluation skill(s).

**Non-blocking advisory contract:** adheres to `skills/SKILL_DEPENDENCIES.md` § Non-blocking advisory contract. **Zero prerequisite gates:** never refuses or blocks a request because `.work.trx/` or `system-profile.md` does not exist yet.

**Canonical path:** `.ai.trx/skills/trx-director/skill.md`

---

## Parse invocation

Free-text match — capture the operator's full request verbatim.

| Example request | Routed skill(s) |
|-----------------|-----------------|
| `@trx-director - audit our whole payment stack` | `@trx-discover scan` → `@trx-audit full` |
| `@trx-director - are our checkout scripts compliant with PCI DSS 4.0.1?` | `@trx-security-pci script-audit` (`[L1: Security]`) |
| `@trx-director - we want to pay out marketplace sellers in 40 countries` | `@trx-compliance-geo sanctions` (`[L2: Jurisdiction]`) + `@trx-processor-rails payouts` (`[L4: Processor]`) + `@trx-reconcile-ops idempotency` (`[OPS: Operations]`) |
| `@trx-director - we are launching in Brazil and India` | `@trx-compliance-geo region - Brazil`, `region - India` (`[L2: Jurisdiction]`) + `@trx-processor-rails wallets` (`[L4: Processor]`) |
| `@trx-director - do we need a payments licence?` | `@trx-compliance-geo licensing` (`[L2: Jurisdiction]`) |
| `@trx-director - EU card conversion dropped after turning on 3DS` | `@trx-compliance-geo sca` (`[L2]`) + `@trx-network-3ds 3ds` (`[L3]`) + `@trx-auth-optimize evaluate` (`[OPS]`) |
| `@trx-director - should we add Adyen alongside Stripe?` | `@trx-advisory compare - Stripe vs Adyen multi-PSP` |
| `@trx-director - someone is testing stolen cards on our checkout` | `@trx-dispute-ops fraud - card testing now` (`[OPS: Operations]`), then `@trx-security-pci evaluate` (`[L1: Security]`) if a secret key may have leaked |
| `@trx-director - we want to become a gateway or PayFac` | `@trx-advisory provider - <question>`, then `@trx-compliance-geo licensing` (`[L2: Jurisdiction]`) if funds are held |
| `@trx-director - implement the idempotency fix in our Node checkout service` | `@trx-fix fix - checkout idempotency` (`[OPS: Operations]`), citing the `R-NNN` spec when one exists |
| `@trx-director - [via x-director] <request>` | Called by Agent OS: route as usual, then return the `## trx result` block (`skills/SKILL_DEPENDENCIES.md` § Orchestrated invocation contract) |
| `@trx-director help` | Display the intent routing table below |

---

## I0 — Lightweight Context Load (Non-Blocking)

Read if present (never stop if any file is absent):
- `.work.trx/coverage.md` — which layers were already evaluated
- `.work.trx/system/system-profile.md` — active processors, rails, jurisdictions
- `.work.trx/findings/findings-register.md` — open `P0`–`P3` findings
- `.work.trx/recommendations/RECOMMENDATIONS.md` — active recommendations
- `.work.trx/context/HANDOFF.md` and `.work.trx/plans/NEXT.md`

If `.work.trx/` does not exist yet, note *"No `.work.trx/` detected — running stateless evaluation; optional `@trx-bootstrap init` can persist findings"* and proceed immediately.

---

## I1 — Layer-Separated Intent Mapping

Match on intent, never conflating layers (`concepts/four-layer-separation/prompt.md`, `TRX-01`):

| Intent cluster | Layer / Area | Route to |
|----------------|--------------|----------|
| **Map payment codebase / processors / flows** | Discovery | `@trx-discover scan` · `profile` · `flows` |
| **Comprehensive or quick multi-layer evaluation** | All Layers + Ops | `@trx-audit full` · `quick` · `layer - <1\|2\|3\|4\|ops>` |
| **PCI DSS v4.0.1, SAQ A/A-EP/D, tokenization, PAN/SAD, checkout scripts (Req 6.4.3 / 11.6.1), key management** | `[L1: Security]` | `@trx-security-pci evaluate` · `saq-check` · `script-audit` |
| **OFAC sanctions, FATF Grey/Black lists, AML/KYC EDD, EU PSD2/SCA, US Nacha ACH, US Durbin debit routing** | `[L2: Jurisdiction]` | `@trx-compliance-geo evaluate` · `sanctions` · `sca` · `ach` |
| **Any other country or region: licensing, safeguarding, local authentication, local rails, data rules** | `[L2: Jurisdiction]` | `@trx-compliance-geo region - <country>` · `licensing` |
| **EMVCo 3DS 2.2+ (2.1 deprecation), Visa Secure / CAVV, MC Identity Check / 3RI, Amex SafeKey, Visa/MC Core Rules, MCCs, surcharging, chargeback windows** | `[L3: Network]` | `@trx-network-3ds evaluate` · `3ds` · `mcc` · `disputes` |
| **Stripe / Connect / Restricted Businesses, Adyen, PayPal Checkout & Payouts, Apple/Google Pay / Alipay / LPMs, recurring vs. one-time wallets, dynamic payment methods** | `[L4: Processor]` | `@trx-processor-rails evaluate` · `wallets` · `payouts` · `restricted-check` |
| **"Which payment method or provider should we use?", direct debits, bank transfers, SINPE, no affiliation yet** | `[L4: Processor]` | `@trx-processor-rails choose - <need>` |
| **Authorization rate lift, soft vs. hard declines, smart retries, network tokens, Account Updater, local acquiring** | `[OPS: Operations]` | `@trx-auth-optimize evaluate` · `declines` · `retries` |
| **Duplicate charges/payouts, idempotency, webhook signatures/replays, ledger & 3-way reconciliation** | `[OPS: Operations]` | `@trx-reconcile-ops evaluate` · `idempotency` · `webhooks` · `ledger` |
| **Stopping fraud: card testing, velocity rules, risk scores, account takeover, refund or promotion abuse, risky merchants** | `[OPS: Operations]` | `@trx-dispute-ops fraud` |
| **Chargebacks, compelling evidence (CE 3.0), pre-dispute alerts, VAMP/ECP monitoring ratios** | `[OPS: Operations]` | `@trx-dispute-ops evaluate` · `evidence` · `ratios` |
| **Prioritize findings into a phased improvement plan** | Planning | `@trx-roadmap build` · `quick-wins` · `reprioritize` |
| **Architecture tradeoff / vendor choice / messy payment situation** | Advisory | `@trx-advisory advise - <situation>` · `compare` · `triage` |
| **Being the provider: gateway vs. PSP vs. PayFac, acquirer terms, interchange and margin, first platform design** | Advisory | `@trx-advisory provider - <question>` |
| **Official standards lookup / regulatory freshness check** | Sources | `@trx-sources list` · `find - <topic>` · `check-freshness` |
| **Review adopted recommendations & measured outcomes** | Review | `@trx-review weekly` · `monthly` · `quarterly` · `status` |
| **Session open/close/checkpoint** | Infrastructure | `@trx-session start` · `close` · `context` · `status` · `commit` |
| **Optional scaffold or deploy `.ai.trx` to another repo** | Infrastructure | `@trx-bootstrap init` · `@trx-deploy-basic` · `@trx-deploy-files` |
| **Explicit request to fix one payment defect in the code** | Remediation (opt-in) | `@trx-fix fix - <target>` · `plan - <target>`. Never route here from an audit or a question |
| **New feature, new integration, DB migration, or multi-service change** | Sister: Agent OS | Hand off to `@ai-director` (or `@x-director`) with the `R-NNN` recommendation spec |
| **Commercial pricing / business model / GTM** (payment cost and margin structure stays here: `@trx-advisory provider`) | Sister: Business OS | Hand off to `@biz-director` (or `@x-director`) |

### Multi-layer request decomposition

When a single question touches multiple rule layers (e.g., *"Can we surcharge credit cards in Europe and the US?"* or *"Why are EU 3DS approvals low?"*), execute or chain the matching layer skills **explicitly separated** by layer header so the operator sees which part is statutory (`L2`), which part is network rule (`L3`), and which part is processor config (`L4`).

### No-match default (never dead-end)

If a payment request matches no single row cleanly:
1. Ask at most **one** clarifying question only if genuinely ambiguous between evaluation vs. code implementation.
2. Otherwise default directly to **`@trx-advisory advise - <request>`**, which separates the layers, evaluates the tradeoffs, and routes to deeper evaluation skills as needed.
3. If the request exposes a genuinely unaddressed payment capability, log a concise gap note suggesting a future `trx-<name>` skill while still delivering immediate advisory guidance.

---

## Completion

- Update `.work.trx/context/HANDOFF.md` and `.work.trx/plans/NEXT.md` if `.work.trx/` exists and state changed.
- **Called with `[via x-director]`:** return the `## trx result` block from `skills/SKILL_DEPENDENCIES.md` § Orchestrated invocation contract and stop. Do not route the request back.
- **Operator handoff (called directly):** close per the Operator handoff contract in `skills/SKILL_DEPENDENCIES.md` (Form A single line when nothing is needed; otherwise numbered `**Needs your approval:**` with `path:L<n>`, numbered `**Needs your answer:**`, and one `**Next step:**`).
