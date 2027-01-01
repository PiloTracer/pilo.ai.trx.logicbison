# Payment Conventions Standard

**Status:** Binding — 2026-12-31 · **Applies to:** all `trx-*` skills and `.work.trx/` artifacts.

## 1. Non-Blocking Advisory Mandate

Payment Systems OS exists strictly to **evaluate current payment system operation and provide actionable feedback and improvement recommendations**.

1. **Zero blocking gates.** No skill may halt or refuse execution because `.work.trx/`, a system profile, a metrics export, or a prior audit is absent.
2. **Read-only inspection of target code.** Skills read application source, API schemas, payment configs, IaC, and anonymized logs/metrics. They write advisory artifacts strictly inside `.work.trx/`. `trx-fix` is the one exception: it edits application code only when a developer explicitly asks for that fix.
3. **Never halt engineering or production flows.** Output recommendations with priority (`P0`–`P3`), expected impact, effort, and safe incremental rollout/rollback plans. Implementation is always the operator's decision (executed directly, delegated to `@ai-director`, or requested explicitly through `@trx-fix`).
4. **Advisory scope boundary.** Technical and operational findings are grounded in published Grade A standards and regulatory portals (`docs/sources/verified-sources.md`). They do not constitute legal counsel or a formal QSA Report on Compliance (ROC). Where statutory interpretation, sanctions licensing, or formal PCI attestation is involved, explicitly state `"Recommend confirmation with legal counsel / QSA."`

## 2. Four-Layer Separation Contract

Every finding (`F-NNN`) and recommendation (`R-NNN`) MUST carry exactly one primary layer tag (cross-references to related layers are listed separately under `Related layers`, never merged into a single blended claim):

- `[L1: Security]` — PCI DSS v4.0.1, SAQ scoping, tokenization, key management, client-side script security (`standards/20261231-LAYER1-GLOBAL-SECURITY-STANDARD.md`).
- `[L2: Jurisdiction]` — OFAC sanctions, FATF Black/Grey lists, EBA PSD2/SCA, US Nacha ACH, US Durbin (`standards/20261231-LAYER2-JURISDICTION-SANCTIONS-STANDARD.md`).
- `[L3: Network]` — EMVCo 3DS 2.2+, Visa Secure / Core Rules, Mastercard Identity Check / Rules, Amex SafeKey (J/Secure, ProtectBuy), MCCs, surcharging caps, chargeback windows & ratios (`standards/20261231-LAYER3-NETWORK-SCHEME-STANDARD.md`).
- `[L4: Processor]` — Stripe / Connect / Restricted Businesses, Adyen, PayPal Checkout & Payouts, e-wallet compatibility, dynamic payment methods, payout rails (`standards/20261231-LAYER4-PROCESSOR-RAILS-STANDARD.md`).
- `[OPS: Operations]` — Auth rate optimization, soft/hard decline retries, idempotency, webhooks, 3-way ledger reconciliation, dispute ops, failover (`standards/20261231-OPERATIONAL-EXCELLENCE-STANDARD.md`).

## 3. Finding Quality Contract

Every recorded finding in `.work.trx/findings/findings-register.md` or `.work.trx/reports/YYYYMMDD-*.md` must include:

1. **ID & Layer Tag** — e.g., `F-004 [L1: Security]`.
2. **Priority** — `P0` (Critical Advisory Risk), `P1` (High-Impact Improvement), `P2` (Medium Operational Hardening), or `P3` (Optimization & Polish).
3. **Observed Evidence** — exact `path/to/file:L<n>`, config snippet (redacted), or anonymized telemetry figure; or explicit `Assumption` / `Unknown` if inferred.
4. **Authoritative Basis** — exact source row from `docs/sources/verified-sources.md` + evidence grade (`A`–`D`). Never rely on unverified memorized thresholds.
5. **Operational Impact** — concrete risk or opportunity (e.g., expanded PCI SAQ D scope, conversion drop on EEA cards, duplicate payout exposure, chargeback liability shift loss).
6. **Recommended Improvement** — specific architectural or operational change, estimated effort (`S`/`M`/`L`), reversibility (`two-way`/`one-way`), and non-disruptive rollout/rollback notes.

## 4. Cardholder Data (CHD) & Secret Zero-Exposure Standard

Artifacts under `.work.trx/` must NEVER contain:
- Primary Account Numbers (PANs — 13 to 19 digit card numbers, real or unmasked)
- Sensitive Authentication Data (SAD — CVV/CVC/CID/CAV2, magnetic stripe / chip Track 1/2, PIN / PIN blocks)
- Raw bank account numbers, IBANs, or routing numbers belonging to real customers/payees
- Live API keys (`sk_live_*`, `rk_live_*`, Adyen live keys, PayPal live secrets), webhook signing secrets (`whsec_*`), or private signing certificates
- Raw customer PII (names, emails, addresses, tax IDs/SSNs/TINs)

Always reference variables by name (`STRIPE_WEBHOOK_SECRET`), redact sample tokens, and use `path/to/file:L<n>` citations.

## 5. Evidence Discipline & Freshness

Follow `CONVENTIONS.md` § 5:
- Grade A primary sources outrank all blogs, vendor summaries, and model memory.
- Dynamic sanctions/AML lists (OFAC, FATF) are never cached as permanent code or doc truths; verify live at evaluation time.
- Exact scheme thresholds (VAMP/ECP ratios, surcharging caps, regional LPM eligibility) must be verified against current primary portals or explicitly flagged `Unverified`.
