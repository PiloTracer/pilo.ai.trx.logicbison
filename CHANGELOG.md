# Changelog

All notable changes to Payment Systems OS (`.ai.trx` / `pilo.ai.trx.logicbison`) are documented in this file.

The format follows Keep a Changelog and Semantic Versioning.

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
