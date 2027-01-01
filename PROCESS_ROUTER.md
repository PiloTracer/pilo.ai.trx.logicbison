# process-router — Payment Systems OS operator guide

**Purpose:** Read-only signpost that answers: *"Which `@trx-*` skill evaluates this payment concern?"*

> **Don't know which skill?** Invoke `@trx-director - <describe what you want>`. For work that spans payment evaluation + engineering implementation + business strategy, use `@x-director - <describe what you want>`.
> **Non-blocking guarantee:** Every skill below runs immediately with zero prerequisite gates.

## Routing table

| If you want to evaluate or improve... | Layer / Area | Run this skill |
|---|---|---|
| Optional `.work.trx/` scaffold & `.cursorrules` | Infrastructure | `@trx-bootstrap init` |
| Deploy `.ai.trx` thin-client into a target app | Infrastructure | `@trx-deploy-basic - <path>` |
| Deploy `.ai.trx` fat-client (vendored) into a target app | Infrastructure | `@trx-deploy-files copy - <path>` |
| Open, inspect, checkpoint, or close a session | Infrastructure | `@trx-session start` · `context` · `status` · `commit` · `close` |
| Discover payment flows, processors, webhooks, and rails in a repo | Discovery | `@trx-discover scan` · `profile` · `flows` |
| Run a full multi-layer payment system evaluation | All Layers + Ops | `@trx-audit full` · `quick` · `layer - <1\|2\|3\|4\|ops>` |
| PCI DSS v4.0.1 posture, SAQ A vs A-EP vs D, tokenization, CHD boundaries | **Layer 1: Global Security** | `@trx-security-pci evaluate` · `saq-check` |
| Client-side payment page scripts & tamper detection (PCI Req 6.4.3 / 11.6.1) | **Layer 1: Global Security** | `@trx-security-pci script-audit` |
| OFAC sanctions screening (SDN / embargoed regions, inbound & outbound) | **Layer 2: Jurisdiction & Sanctions** | `@trx-compliance-geo sanctions` |
| Rules for a specific country or region (licence, safeguarding, authentication, data, local rails) | **Layer 2: Jurisdiction & Sanctions** | `@trx-compliance-geo region - <country>` · `licensing` |
| FATF Grey/Black list risk treatment / AML / KYC triggers | **Layer 2: Jurisdiction & Sanctions** | `@trx-compliance-geo evaluate` |
| EU/EEA PSD2 Strong Customer Authentication (SCA) & exemption logic | **Layer 2: Jurisdiction & Sanctions** | `@trx-compliance-geo sca` |
| US Nacha ACH inbound debits, outbound payouts, WEB validation, Durbin routing | **Layer 2: Jurisdiction & Sanctions** | `@trx-compliance-geo ach` |
| EMVCo 3DS 2.2+ protocol, deprecated 2.1 usage, frictionless vs challenge flows | **Layer 3: Network & Scheme** | `@trx-network-3ds 3ds` |
| Visa Secure (CAVV), Mastercard Identity Check (3RI), Amex SafeKey, liability shift | **Layer 3: Network & Scheme** | `@trx-network-3ds evaluate` |
| Visa/Mastercard Core Rules, MCC classification, surcharging caps | **Layer 3: Network & Scheme** | `@trx-network-3ds mcc` |
| Card network dispute windows, reason codes, VAMP/ECP monitoring thresholds | **Layer 3: Network & Scheme** | `@trx-network-3ds disputes` · `@trx-dispute-ops ratios` |
| Stripe, Stripe Connect, Adyen, PayPal Checkout/Payouts integration review | **Layer 4: Processor Rails** | `@trx-processor-rails evaluate` |
| E-wallet compatibility (Apple Pay, Google Pay, Alipay, PayPal — one-time vs recurring) | **Layer 4: Processor Rails** | `@trx-processor-rails wallets` |
| Outbound marketplace payouts, split settlement, disbursement rails | **Layer 4: Processor Rails** | `@trx-processor-rails payouts` |
| Choose a payment method or provider, direct debits and bank transfers included, before any affiliation | **Layer 4: Processor Rails** | `@trx-processor-rails choose - <need>` |
| Processor restricted/prohibited business category alignment | **Layer 4: Processor Rails** | `@trx-processor-rails restricted-check` |
| Authorization rates, soft vs hard decline handling, smart retries, network tokens | **Operations** | `@trx-auth-optimize evaluate` · `declines` · `retries` |
| Idempotency keys, webhook signatures/replays, 3-way ledger reconciliation | **Operations** | `@trx-reconcile-ops evaluate` · `idempotency` · `webhooks` · `ledger` |
| Fraud controls: card testing, velocity rules, account takeover, refund abuse, rule testing, merchant monitoring | **Operations** | `@trx-dispute-ops fraud` |
| Chargeback workflows, compelling evidence (CE 3.0), pre-dispute alerts | **Operations** | `@trx-dispute-ops evaluate` · `evidence` · `ratios` |
| Prioritize findings into a phased, rollback-safe improvement backlog | **Planning** | `@trx-roadmap build` · `quick-wins` · `reprioritize` |
| Situational tradeoffs ("should we add a second PSP?", "how to cut PCI scope?") | **Advisory** | `@trx-advisory advise - <situation>` · `compare` · `triage` |
| Become or run a gateway, PSP or PayFac: roles, acquirer terms, interchange and margin, platform design | **Advisory** | `@trx-advisory provider - <question>` |
| Look up or audit freshness of official standards & regulatory docs | **Sources** | `@trx-sources list` · `find - <topic>` · `check-freshness` |
| Track adopted improvements, measured outcomes, and advisory calibration | **Review** | `@trx-review weekly` · `monthly` · `quarterly` · `status` |
| Fix one payment defect in the code, on explicit request | **Remediation (opt-in)** | `@trx-fix fix - <target>` · `plan - <target>` |
| Implement larger code/infrastructure changes in the app | **Engineering (Sister)** | Hand off to `@ai-director` or `@x-director` |

## Zero-Gate Advisory Policy

There are **no readiness gates** in Payment Systems OS. `.work.trx/coverage.md` tracks evaluation coverage across the four rule layers and operational surfaces for visibility only — it never blocks any skill.
