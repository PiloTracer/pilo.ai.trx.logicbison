# Changelog

All notable changes to Payment Systems OS (`.ai.trx` / `pilo.ai.trx.logicbison`) are documented in this file.

The format follows Keep a Changelog and Semantic Versioning.

## [Unreleased]

### Added
- `docs/guides/FRAUD_RISK_PLAYBOOK.md` and `@trx-dispute-ops fraud`: fraud types and the controls that fit them, the break-even for blocking, a first rule set, card-testing response, rule testing, network ratios, dispute evidence, and merchant monitoring for gateways and PayFacs. Includes Visa's October 2026 Compelling Evidence change and the Mastercard programme reported for April 2027.
- Defect patterns 39–46: miscounted velocity limits, silent risk-service failure, unprotected card saving, missing rule inputs, forged IP addresses, reviews without a deadline, unlinked refunds and unusable dispute evidence.
- `docs/guides/PAYMENT_PROVIDER_GUIDE.md` and `@trx-advisory provider`: for a company that wants to be the gateway, PSP or PayFac. Covers roles, acquirers and issuers, BINs, interchange and margin with Costa Rica's fee caps, lifecycle time limits, a first platform for 100 merchants, and questions for an acquirer.
- Defect patterns 33–38: unreleased holds, single-status payments, badly scoped idempotency keys, expired authorisations, late approvals and network retry limits.
- Visa's decline-retry groups in `TRX-09`.
- `docs/guides/PAYMENT_ANALYSIS_METHOD.md`: how to analyse any payment code, in any language and with any provider. Covers finding flows, project types, 16 money rules, proof before reporting, and a coverage statement. Used by discovery, audits and reconciliation.
- 14 more defect patterns (19–32): client-set amounts, unconfirmed credits, payments matched to the wrong order, missing authorisation, negative amounts, overspending, dead-end states, unreturned funds, unsafe SDK retries, deadlocks, crypto, terminals and payout-account linking.
- Orchestrated invocation contract (`skills/SKILL_DEPENDENCIES.md`): `@x-director` in Agent OS calls `@trx-director` with `[via x-director]` and gets a fixed `## trx result` block back. No deploy into the target is needed, and the request is never routed back.
- `sister-discovery.sh` is now the same file as in Agent OS. It finds renamed checkouts by contents, refuses ambiguous matches, and has `resolve` and `list` commands.
- `docs/sources/global-jurisdictions.md`: payment regulators and instruments by region in priority order (Costa Rica, Latin America, Europe, Asia, United States, then the rest), with a check mark per row and a change calendar. Costa Rica has its own section.
- `docs/sources/costa-rica-processors.md`: BAC, Banco Nacional, PowerTranz, ONVO, Tilopay and SINPE service facts with their code consequences, used by `@trx-processor-rails`.
- `docs/guides/PAYMENT_METHOD_SELECTION.md` and `@trx-processor-rails choose`: pick a method and provider, design direct debits, and start building before any affiliation exists.
- `docs/guides/PAYMENT_CODE_REMEDIATION.md`: fix-spec format and the first 18 payment defect patterns with fixes and tests.
- `@trx-compliance-geo region - <country>` and `licensing` modes, wired into the director, router, discovery, audit and sources skills.
- `trx-fix` skill (19 skills in total): edits application code only when a developer explicitly asks. All other skills stay read-only on application code.
- PCI SSC FAQ 1588 and 1331 guidance, including in the Layer 1 standard, and Visa's published VAMP thresholds.

### Changed
- Card numbers are displayed with only the last 4 digits (Layer 1 standard, `@trx-security-pci`). Stricter than the earlier first 6 / last 4.

### Fixed
- `trx-cursorrules-verify.sh` recognises a stale pointer when this checkout has been renamed to a folder without `trx` in its name.
- Skills, concept, source catalog and the Layer 2 standard no longer say FATF grey-listing calls for enhanced due diligence. FATF states that it does not.
- README source count (15, not 14).
- `framework-verify.sh` no longer fails when Agent OS is a sibling checkout: the cohabitation check ignores the one axioms block that deploy prepends and still compares everything else exactly.

## [v0.1.0] - 2026-12-31

### Added
- Initial release of **Payment Systems OS** (`.ai.trx`), a strictly non-blocking, evaluation-only Agent OS framework for payment systems assessment, feedback, and continuous improvement.
- **Zero-gate advisory architecture:** no prerequisite gates, no blocking hooks, read-only system inspection, and `.work.trx/` isolated advisory memory.
- **Four-layer rule separation** across standards, concepts, verified sources, and skills so agents never conflate global security, jurisdictional law/sanctions, card network schemes, and processor APIs:
  - Layer 1 — Global Security (`standards/20261231-LAYER1-GLOBAL-SECURITY-STANDARD.md`, `@trx-security-pci`): PCI DSS v4.0.1, SAQ scoping, tokenization, client-side script governance.
  - Layer 2 — Jurisdiction & Sanctions (`standards/20261231-LAYER2-JURISDICTION-SANCTIONS-STANDARD.md`, `@trx-compliance-geo`): OFAC sanctions, FATF Grey/Black lists, EBA PSD2/SCA, US Nacha ACH & Durbin.
  - Layer 3 — Network & Scheme (`standards/20261231-LAYER3-NETWORK-SCHEME-STANDARD.md`, `@trx-network-3ds`): EMVCo 3DS 2.2+, Visa Secure, Mastercard Identity Check, Amex SafeKey, Visa/Mastercard Core Rules, MCCs, surcharging, disputes.
  - Layer 4 — Processor, E-Wallets & Payouts (`standards/20261231-LAYER4-PROCESSOR-RAILS-STANDARD.md`, `@trx-processor-rails`): Stripe / Connect / Restricted Businesses, Adyen, PayPal Checkout & Payouts, regional e-wallets.
  - Cross-cutting Operations (`standards/20261231-OPERATIONAL-EXCELLENCE-STANDARD.md`, `@trx-auth-optimize`, `@trx-reconcile-ops`, `@trx-dispute-ops`).
- **18 skills** under `skills/` (`trx-deploy-basic`, `trx-deploy-files`, `trx-bootstrap`, `trx-session`, `trx-director`, `trx-sources`, `trx-discover`, `trx-audit`, `trx-advisory`, `trx-security-pci`, `trx-compliance-geo`, `trx-network-3ds`, `trx-processor-rails`, `trx-auth-optimize`, `trx-reconcile-ops`, `trx-dispute-ops`, `trx-roadmap`, `trx-review`).
- **12 payment concepts** (`TRX-01` through `TRX-12`) under `concepts/`.
- **Verified official source catalog** (`docs/sources/verified-sources.md`) indexing all 14 foundational primary documentation and regulatory portals, separated by rule layer and graded `A`–`D`.
- **Cohabitation and deployment tooling:** thin-client (`scripts/trx-deploy-basic.sh`), fat-client (`scripts/trx-deploy-files.sh`), non-destructive `.cursorrules` managed block (`TRX_DESIGN_OS_BEGIN`/`END`, `scripts/trx-cursorrules-merge.sh`), verifier (`scripts/trx-cursorrules-verify.sh`), cross-framework discovery (`scripts/sister-discovery.sh`), advisory consistency & CHD-hygiene checker (`scripts/advisory-verify.sh`), and full self-verification suite (`scripts/framework-verify.sh`).
