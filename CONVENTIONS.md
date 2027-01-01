# Payment Systems OS — Framework Conventions

## 1. Non-Blocking Advisory Mandate (Cardinal Invariant)

Payment Systems OS (`.ai.trx`) has **one purpose**: evaluate how a payment system currently operates and deliver clear, verifiable feedback and prioritized recommendations for improvement.

1. **Never block or stop anything.** No `trx-*` skill may emit a prerequisite gate stop, refuse to run because `.work.trx/` or an upstream file is absent, fail a target project's build/deploy, or block a git commit.
2. **Degrade gracefully on missing context.** When system metadata (jurisdictions, MCC, processor settings, volume metrics) is missing, evaluate what is observable in the codebase/architecture, explicitly mark gaps as `Unknown` or `Assumption`, produce concrete recommendations on observable surfaces, and list the specific questions whose answers would refine the assessment.
3. **Read-only target inspection.** Evaluation skills read application code, infrastructure manifests, API schemas, payment configs, and anonymized metrics/logs — they **never modify** target application code, dependencies, database schemas, or CI pipelines. All advisory outputs write strictly under `.work.trx/`. `trx-fix` is the one exception: it edits application code only when a developer explicitly asks for that fix (`skills/SKILL_DEPENDENCIES.md`).
4. **Advisory hooks only.** Any git hook shipped by Payment Systems OS (`hooks/pre-commit`) runs strictly in warn-only mode and exits `0`. It never blocks a developer commit.
5. **Advisory disclaimer.** Evaluations are technical, architectural, and operational assessments grounded in published official specifications and regulatory libraries. They are not legal advice or a Qualified Security Assessor (QSA) Report on Compliance (ROC). Legal/regulatory findings must state when qualified legal counsel or QSA confirmation is warranted.

---

## 2. Four-Layer Rule Separation (Binding)

Every standard, concept, verified source, audit finding, and recommendation MUST tag its **exact rule layer**. Agents MUST NEVER conflate rules across layers:

| Layer | Tag | Authority | Examples of what belongs here | What does NOT belong here |
|-------|-----|-----------|-------------------------------|---------------------------|
| **Layer 1** | `[L1: Security]` | PCI SSC | PCI DSS v4.0.1, SAQ scoping (A/A-EP/D), CDE isolation, tokenization, SAD non-storage, Req 6.4.3 / 11.6.1 client-side script controls, TLS/key management | EU SCA exemptions, Visa MCC lists, Stripe restricted industries |
| **Layer 2** | `[L2: Jurisdiction]` | Governments / Regulators / Clearing Houses | OFAC sanctions (SDN/embargoes), FATF Grey/Black list AML/KYC EDD, EBA PSD2/SCA RTS, US Nacha ACH Operating Rules, US Durbin debit routing | EMV 3DS JSON field specs, PayPal Payouts API limits, PCI SAQ questionnaires |
| **Layer 3** | `[L3: Network]` | Card Networks / EMVCo | EMVCo 3DS 2.2+ protocol (2.1 deprecated), Visa Secure (CAVV), Mastercard Identity Check (3RI), Amex SafeKey (J/Secure, ProtectBuy), Visa/Mastercard Core Rules, MCC restrictions, surcharging caps, chargeback windows & VAMP/ECP ratios | OFAC sanctions statutes, Stripe Connect onboarding fees, PCI DSS logging requirements |
| **Layer 4** | `[L4: Processor]` | Payment Gateways / Acquirers / Wallets | Stripe API & Connect, Stripe Restricted Businesses, Adyen acquiring/LPMs/Balance Platform, PayPal Checkout & Payouts, Apple Pay / Google Pay / Alipay recurring vs. one-time support, dynamic payment methods, automated 3DS triggers | Statutory law (OFAC/PSD2), scheme-wide EMVCo specs (though processors implement them) |
| **Cross-Cutting** | `[OPS: Operations]` | Engineering / Financial Ops | Idempotency, webhook signature & replay safety, 3-way reconciliation, soft vs. hard decline retries, network token utilization, failover/resilience, observability | Regulatory compliance mandates (cross-reference L1–L4 instead of conflating) |

**Conflation test:** If a finding cites a Stripe Restricted Businesses entry, label it `[L4: Processor]` (processor policy — switching processors may change eligibility). If the underlying activity is also prohibited by Visa/Mastercard rules, cite `[L3: Network]` separately. If it touches an OFAC-sanctioned jurisdiction, cite `[L2: Jurisdiction]` separately as a statutory prohibition. Never collapse the three into one vague "compliance issue".

---

## 3. Naming Conventions

### Skills
- Format: `trx-{role}` in **kebab-case** (lowercase ASCII, hyphens).
- Stable id: folder name = YAML `name:` in `skill.md` = `@<skill-id>` handle.
- All 19 skills carry zero prerequisite gates.

### Documents & Project Memory (`.work.trx/`)
- `coverage.md` — advisory evaluation coverage ledger across Layers 1–4 and Operations (informational only; never blocks).
- `context/HANDOFF.md` — session handoff (`HANDOFF.archive.md` for older blocks).
- `plans/NEXT.md` — tactical next evaluation/improvement priorities (`NEXT.archive.md` for resolved narration).
- `plans/UNKNOWNS.md` — open system unknowns (`UNKNOWNS.archive.md` for resolved rows).
- `system/system-profile.md` — discovered payment topology (processors, rails, currencies, jurisdictions, business model).
- `system/flow-map.md` — inbound, outbound, authentication, webhook, and reconciliation flow map.
- `findings/findings-register.md` — living registry of active observed findings (`F-NNN`), layer-tagged and prioritized (`P0`–`P3`).
- `recommendations/RECOMMENDATIONS.md` — append-only recommendation & outcome ledger (`R-NNN`), tracking expected impact, adoption state, and scored actual outcomes.
- `reports/YYYYMMDD-<topic>.md` — immutable dated evaluation reports (never rewritten; follow-up evaluations write a new dated file).
- `plans/plan_<topic>.md` — forward-looking improvement roadmaps (superseded as priorities evolve).
- `research/sources.md` — project-specific curated regulatory/processor source notes supplementing `docs/sources/verified-sources.md`.
- `reference/PROCESSOR_MATRIX.md` — processor, e-wallet, and payout capability matrix for the host system.
- `reference/JURISDICTION_SCOPE.md` — active operating geographies, buyer/payee jurisdictions, and applicable L2 rules.

**Plan vs. Report (binding):** A **report** (`reports/YYYYMMDD-<topic>.md`) records what was evaluated on a given date and is never rewritten. A **plan** (`plans/plan_<topic>.md`) is forward-looking, carries a `Status` header, and is superseded as improvements are shipped.

---

## 4. Advisory Priority Scale (Non-Blocking)

Findings and recommendations are prioritized so engineering and product teams know what delivers the highest risk reduction or revenue lift first — **never** to halt work:

| Priority | Label | Meaning | Typical Horizon |
|----------|-------|---------|-----------------|
| **P0** | Critical Advisory Risk | Active legal/sanctions exposure (`L2`), unmasked/stored PAN or SAD exposure (`L1`), broken idempotency causing real duplicate charges/payouts (`OPS`), or imminent scheme monitoring breach (`L3`) | Recommend immediate review & rapid remediation |
| **P1** | High-Impact Improvement | Material PCI scope reduction opportunity (e.g., SAQ D → SAQ A), missing 3DS 2.2+ / SCA exemption fallback causing conversion loss, unverified webhooks, missing reconciliation, or processor restricted-category mismatch | Recommend next sprint / 30-day window |
| **P2** | Medium Operational Hardening | Suboptimal soft-decline retry policy, missing network tokens / account updater, incomplete compelling evidence capture, single-processor concentration without portability plan | Recommend quarterly roadmap |
| **P3** | Optimization & Polish | Checkout latency tuning, local payment method expansion, reporting ergonomics, cost/routing optimization | Opportunistic / backlog |

---

## 5. Evidence Discipline & Grading (A–D)

Every regulatory rule, network threshold, processor behavior, or operational benchmark cited in a report or recommendation MUST carry:
1. An inline citation (official source name + date/version + URL or `docs/sources/verified-sources.md` row), OR an explicit marker (`directional`, `heuristic`, `Unverified`), AND
2. An evidence grade when the claim drives a `P0`/`P1` recommendation:

| Grade | Source | Standing |
|-------|--------|----------|
| **A** | Primary authoritative source: PCI SSC specs, EMVCo specs, Visa/Mastercard/Amex published rulebooks, OFAC/FATF/EBA/Nacha official portals, Stripe/Adyen/PayPal official docs, or direct observation in the target system's own codebase/telemetry | May carry any recommendation alone |
| **B** | Named third-party payment research or processor benchmark study with stated methodology/sample | Supports operational benchmarks (auth rates, conversion lift); must not override Grade A specs |
| **C** | Blog post, agency commentary, vendor sales deck, or single anecdote | Corroborate with a Grade A source before driving architectural or compliance recommendations |
| **D** | Model memory, undated figure, or uncited rule threshold (e.g., memorized fee cap or chargeback basis-point cutoff) | **Never** cite as authoritative fact. Mark `Unverified` and direct verification against the official Grade A portal |

### Freshness Windows

Payment regulations, card scheme thresholds, and processor APIs change regularly. Re-verify before relying on exact numbers or lists:
- **Sanctions & High-Risk Lists (OFAC SDN/Countries, FATF Black/Grey Lists):** verify live at evaluation time (dynamic; FATF updates 3x/year, OFAC updates continuously).
- **Card Network Rules & Monitoring Programs (Visa Core Rules, Mastercard Rules, VAMP/ECP, 3DS versions):** re-verify every **6 months**.
- **Processor APIs, Restricted Business Lists & E-Wallet Capabilities (Stripe, Adyen, PayPal):** re-verify every **6 months**.
- **Global Security & Regional Statutes (PCI DSS v4.0.1, EBA PSD2/SCA RTS, Nacha Operating Rules):** re-verify every **12 months** or upon announced effective dates.

---

## 6. Recommendation & Outcome Loop (Binding)

Advice that is never tracked against reality never improves. Every consequential improvement recommendation (`P0`–`P2` architectural, compliance, or operational change) is appended to `.work.trx/recommendations/RECOMMENDATIONS.md` with:
1. **ID** (`R-NNN`, append-only, never reused)
2. **Rule Layer** (`L1` | `L2` | `L3` | `L4` | `OPS`)
3. **Priority** (`P0` | `P1` | `P2` | `P3`)
4. **Recommendation** (specific, actionable change — what to improve and where)
5. **Expected operational impact** (falsifiable metric + window, or observable posture change — e.g., *"Reduce EU 3DS abandonment from ~18% to <10% within 30 days of TRA exemption rollout"* or *"Descope checkout server from SAQ D to SAQ A"*)
6. **Confidence & Reversibility** (`0–100%` · `two-way` or `one-way`)
7. **Rollback / non-disruptive rollout note** (how to adopt safely without interrupting live payments)
8. **Review by** (ISO date) and **Status / Outcome** (`proposed` | `adopted` | `deferred` | `declined` → scored `hit` | `partial` | `miss` | `unclear` by `@trx-review`)

`@trx-review quarterly` scores adopted recommendations past their review date and updates the Calibration table. Never rewrite historical rows; supersede with a new `R-NNN` row.

---

## 7. Cardholder Data (CHD) & Secret Zero-Exposure Rule (Binding)

Payment Systems OS evaluates systems that touch real money. Artifacts under `.work.trx/` are frequently committed to git. Therefore:
- **NEVER** write Primary Account Numbers (PANs), CVV/CVC/CID/CAV2, magnetic stripe/chip Track data, PINs, raw bank account/routing numbers, live processor secret keys (`sk_live_*`, `rk_live_*`, Adyen live API keys, PayPal live client secrets), or webhook signing secrets (`whsec_*`) into any `.work.trx/` file.
- Reference observed code/config locations by `path/to/file:L<n>` and env var names (`STRIPE_SECRET_KEY`), never secret values.
- Use only official synthetic test values (or redacted forms like `4242********4242`) when illustrating flows.
- `scripts/advisory-verify.sh` scans `.work.trx/` for accidental secret/PAN patterns as a safety net (advisory warning by default).

---

## 8. Context Budget (Binding for Session Skills)

Live session files (`context/HANDOFF.md`, `plans/NEXT.md`, `plans/UNKNOWNS.md`, `coverage.md`) stay concise:
- **Move, never delete.** Archive older HANDOFF blocks to `HANDOFF.archive.md`, resolved NEXT narration to `NEXT.archive.md`, resolved UNKNOWNS rows to `UNKNOWNS.archive.md`.
- Detailed audit findings live in dated `reports/YYYYMMDD-<topic>.md` and `findings/findings-register.md`, not pasted into `HANDOFF.md`.

---

## 9. Release Process (Source Repo Only)

When releasing a new version of Payment Systems OS:
1. Add `## [vX.Y.Z] - YYYY-MM-DD` to the top of `CHANGELOG.md`.
2. Update the `Version-vX.Y.Z` badge in `README.md` to match.
3. Run `bash scripts/framework-verify.sh` and confirm 0 errors.
4. Tag (`git tag -a vX.Y.Z -m "<summary>"`) and push commit + tag together when the operator requests release.
