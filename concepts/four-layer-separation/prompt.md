# TRX-01: Four-Layer Rule Separation

**Layer:** Cross-Layer Governance · **Binding Reference:** `CONVENTIONS.md` § 2

Most payment-system misunderstandings come from conflating four completely different sources of authority. When an agent collapses them, teams either over-engineer around a non-existent law or miss a real statutory prohibition because their payment processor API did not return an error.

## The Four Layers + Operations

| Layer | Question it answers | Who sets the rule | Remedy if violated / constrained |
|-------|---------------------|-------------------|----------------------------------|
| **Layer 1: Global Security (`[L1: Security]`)** | "How must we protect cardholder data and checkout pages everywhere?" | PCI SSC (PCI DSS v4.0.1) | Descope CDE (hosted fields/tokenization), harden scripts (Req 6.4.3 / 11.6.1), purge SAD, rotate keys |
| **Layer 2: Jurisdiction & Sanctions (`[L2: Jurisdiction]`)** | "Is moving this money legal here, and what regional law/clearing rule applies?" | Sovereign regulators & clearing houses (OFAC, FATF, EBA PSD2/SCA, Nacha, Fed Reg II) | Sanctions/EDD screening, legal counsel review, SCA exemption + fallback, ACH validation — **cannot be solved by switching processors** |
| **Layer 3: Network & Scheme (`[L3: Network]`)** | "What do EMVCo and Visa/Mastercard/Amex require to authenticate, route, surcharge, or defend disputes?" | EMVCo, Visa, Mastercard, Amex (JCB, Discover) | Upgrade to 3DS 2.2+, pass CAVV/ECI/AAV/MIT tags, fix MCC/descriptors, collect CE 3.0 — **applies across every acquirer on that network** |
| **Layer 4: Processor, E-Wallets & Payouts (`[L4: Processor]`)** | "What does Stripe/Adyen/PayPal support, restrict, or require via its API?" | Specific PSP / acquirer / wallet | Adjust API integration, obtain processor underwriting approval, enable LPM/vaulting, or **add/switch processors** |
| **Operations (`[OPS: Operations]`)** | "Is the system moving money reliably, accurately, and at high approval rates?" | Engineering & Financial Ops | Idempotency keys, webhook verification, 3-way reconciliation, smart decline retries, failover |

## Diagnostic Questions (Run Before Writing Any Finding)

1. If we switched from Stripe to Adyen tomorrow, would this requirement disappear?
   - **Yes** → `[L4: Processor]`
   - **No, still applies on Visa/Mastercard cards** → `[L3: Network]`
   - **No, still applies to cardholder data security globally** → `[L1: Security]`
   - **No, still applies by statute or clearing house rule** → `[L2: Jurisdiction]`
2. Does the issue span multiple layers (e.g., EEA SCA checkout friction)?
   - Split explicitly into separate layer-tagged bullets:
     - `[L2: Jurisdiction]` EBA PSD2 RTS mandates SCA on EEA two-leg payments unless an exemption applies.
     - `[L3: Network]` EMV 3DS 2.2+ protocol carries the authentication exchange and optional risk fields for frictionless approval.
     - `[L4: Processor]` Stripe PaymentIntents / Adyen Authentication Engine flags control when exemptions vs. forced challenges are requested.
3. Never frame an advisory finding as a blocking gate — describe the exact risk, cite the Grade A source for that specific layer, and offer concrete remediation options.

## Output Discipline

- Every finding in an evaluation carries one primary layer tag (`[L1: Security]`, `[L2: Jurisdiction]`, `[L3: Network]`, `[L4: Processor]`, or `[OPS: Operations]`).
- Cross-layer interactions are listed in a dedicated `Related layers` field, never blended into a single ambiguous claim.
