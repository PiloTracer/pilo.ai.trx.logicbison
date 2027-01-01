# Four Rule Layers — Quick Cheat Sheet

Never conflate rules across layers when evaluating a payment system or writing a finding:

| Tag | Layer | Authority | Primary Sources | Skill |
|-----|-------|-----------|-----------------|-------|
| `[L1: Security]` | Global Security | PCI SSC | PCI DSS v4.0.1, SAQ A / A-EP / D, Req 6.4.3 / 11.6.1, key management | `@trx-security-pci` |
| `[L2: Jurisdiction]` | Jurisdiction & Sanctions | Governments / Regulators / Clearing Houses | OFAC, FATF Black/Grey Lists, EBA PSD2/SCA, US Nacha ACH, US Durbin | `@trx-compliance-geo` |
| `[L3: Network]` | Network & Scheme | EMVCo / Card Networks | EMV 3DS 2.2+ (2.1 deprecated), Visa Secure, MC Identity Check, Amex SafeKey, Visa/MC Core Rules, MCCs, surcharging, chargeback windows | `@trx-network-3ds` |
| `[L4: Processor]` | Processor, E-Wallets & Payouts | Gateways / Acquirers / Wallets | Stripe + Connect + Restricted Businesses, Adyen, PayPal Checkout & Payouts, Apple Pay / Google Pay / Alipay | `@trx-processor-rails` |
| `[OPS: Operations]` | Payment Operations | Engineering / FinOps | Auth rates, soft/hard decline retries, idempotency, webhooks, 3-way reconciliation, dispute ops, failover | `@trx-auth-optimize` · `@trx-reconcile-ops` · `@trx-dispute-ops` |

**Remember:** Payment Systems OS is strictly advisory and non-blocking — every skill runs on demand with zero prerequisite gates.
