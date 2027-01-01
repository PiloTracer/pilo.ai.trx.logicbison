# NEXT — Tactical Evaluation & Improvement Queue

**Status:** Draft — YYYY-MM-DD
**Needs:** none (non-blocking — run any evaluation skill on demand)

## Evaluation Focus

| Area | Status | Notes |
|------|--------|-------|
| System discovery (`@trx-discover`) | Pending | Run read-only scan of payment code & configs |
| Layer 1: Security (`@trx-security-pci`) | Pending | PCI DSS v4.0.1 scope & script audit |
| Layer 2: Jurisdiction (`@trx-compliance-geo`) | Pending | OFAC, FATF, PSD2/SCA, Nacha ACH, Durbin |
| Layer 3: Network (`@trx-network-3ds`) | Pending | EMV 3DS 2.2+, Visa/MC/Amex rules, MCCs |
| Layer 4: Processor (`@trx-processor-rails`) | Pending | Stripe/Adyen/PayPal, e-wallets, payouts |
| Payment Operations (`@trx-auth-optimize` / `reconcile` / `dispute`) | Pending | Auth rates, idempotency, webhooks, reconciliation |

## Next action

`@trx-discover scan`

## Active tasks

| # | Task | Status | Notes |
|---|------|--------|-------|
| 1 | Fraud and risk playbook | Proposed | Thinnest area; see `reports/20270101-caudix-masterclass-coverage.md` |
