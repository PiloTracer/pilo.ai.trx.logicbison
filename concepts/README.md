# Payment Systems Concepts (`concepts/`)

Domain-specific analytical playbooks that guide payment system evaluation and improvement recommendations. Each concept maps cleanly to one rule layer or operational discipline so skills never conflate requirements.

## Available Concepts

| ID | Folder | Name | Layer / Focus | Primary Consumers |
|----|--------|------|---------------|-------------------|
| `TRX-01` | `four-layer-separation/` | Four-Layer Rule Separation | Cross-layer governance | `@trx-audit`, `@trx-advisory`, `@trx-director` |
| `TRX-02` | `pci-scope-minimization/` | PCI DSS v4.0.1 Scope Minimization | `[L1: Security]` | `@trx-security-pci`, `@trx-audit` |
| `TRX-03` | `emv-3ds-authentication/` | EMV 3DS 2.2+ & Authentication Strategy | `[L3: Network]` | `@trx-network-3ds`, `@trx-auth-optimize` |
| `TRX-04` | `sca-exemption-optimization/` | PSD2 / SCA Exemption Optimization | `[L2: Jurisdiction]` | `@trx-compliance-geo`, `@trx-auth-optimize` |
| `TRX-05` | `sanctions-aml-screening/` | Sanctions & High-Risk Jurisdiction Screening | `[L2: Jurisdiction]` | `@trx-compliance-geo`, `@trx-audit` |
| `TRX-06` | `ach-bank-rails/` | ACH & Bank Transfer Operations (Nacha & Durbin) | `[L2: Jurisdiction]` | `@trx-compliance-geo`, `@trx-reconcile-ops` |
| `TRX-07` | `scheme-rules-disputes/` | Card Network Rules, MCCs & Dispute Defense | `[L3: Network]` | `@trx-network-3ds`, `@trx-dispute-ops` |
| `TRX-08` | `processor-wallets-payouts/` | Processor Rails, E-Wallets & Outbound Payouts | `[L4: Processor]` | `@trx-processor-rails`, `@trx-advisory` |
| `TRX-09` | `auth-rate-optimization/` | Authorization Rate & Conversion Optimization | `[OPS: Operations]` | `@trx-auth-optimize`, `@trx-roadmap` |
| `TRX-10` | `idempotency-reconciliation/` | Idempotency, Webhooks & Ledger Reconciliation | `[OPS: Operations]` | `@trx-reconcile-ops`, `@trx-audit` |
| `TRX-11` | `payment-resilience-failover/` | Multi-Processor Resilience & Failover | `[OPS: Operations]` / `[L4: Processor]` | `@trx-processor-rails`, `@trx-advisory` |
| `TRX-12` | `advisory-triage-patterns/` | Payment Advisory Triage & Prioritization | Advisory & Roadmap | `@trx-advisory`, `@trx-roadmap`, `@trx-review` |

## Trigger Table

| Situation | Concept to load |
|-----------|-----------------|
| Team is mixing up PCI, OFAC, Visa rules, and Stripe policies | `TRX-01` Four-Layer Rule Separation |
| Backend touches card fields, or checkout has unmanaged third-party scripts | `TRX-02` PCI DSS v4.0.1 Scope Minimization |
| 3DS 2.1 remnants, high challenge abandonment, or missing CAVV/ECI/3RI | `TRX-03` EMV 3DS 2.2+ & Authentication Strategy |
| EEA conversion dropped under PSD2/SCA or exemptions fail without fallback | `TRX-04` PSD2 / SCA Exemption Optimization |
| Expanding globally or launching outbound payouts across borders | `TRX-05` Sanctions & High-Risk Jurisdiction Screening |
| Launching/improving U.S. ACH debits/payouts or seeing high ACH returns | `TRX-06` ACH & Bank Transfer Operations |
| MCC questions, surcharging rules, or rising Visa/Mastercard dispute ratios | `TRX-07` Card Network Rules, MCCs & Dispute Defense |
| Adding Stripe Connect, Adyen LPMs, PayPal Payouts, or recurring e-wallets | `TRX-08` Processor Rails, E-Wallets & Outbound Payouts |
| Authorization rates below expectation or excessive decline retries | `TRX-09` Authorization Rate & Conversion Optimization |
| Duplicate charges/payouts, dropped webhooks, or ledger-vs-bank drift | `TRX-10` Idempotency, Webhooks & Ledger Reconciliation |
| Single-PSP outage/freeze risk or vault portability concerns | `TRX-11` Multi-Processor Resilience & Failover |
| Too many findings — need non-disruptive sequencing and quick wins | `TRX-12` Payment Advisory Triage & Prioritization |
