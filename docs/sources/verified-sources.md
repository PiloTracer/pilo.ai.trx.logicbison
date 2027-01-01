# Verified Sources — Payment Systems Official Specifications & Regulatory Portals

**Status:** Living catalog — 2026-12-31
**Needs:** re-verify dynamic lists (OFAC, FATF) live at evaluation time and static specs within their freshness window before relying on exact thresholds.

This is the framework's authoritative source of record. Every source below is a **Grade A** primary specification, regulatory portal, card network rulebook, or first-party processor documentation hub, **strictly separated by Rule Layer** so evaluation skills never conflate security standards, legal/sanctions mandates, card network schemes, and processor policies.

**How to use it.** Cite the exact layer and source row, never model memory. If a numerical threshold (e.g., a fee cap, a regional surcharge limit, a monitoring ratio, or a current FATF grey-list country) has not been checked directly against the live primary portal during the evaluation, mark the specific number `Unverified` and point the operator to the primary URL below.

**Evidence grades (`CONVENTIONS.md` § 5):** **A** primary authoritative spec, regulator, network rulebook, processor official doc, or observed target code/telemetry · **B** named methodology-backed industry study · **C** consultancy/blog/vendor commentary · **D** undated or model memory (never decisive).

---

## Layer 1 — Global Security Layer (`[L1: Security]`)

Authority: Payment Card Industry Security Standards Council (PCI SSC). Governs cardholder data security globally, regardless of processor or country.

| Source | Portal URL | What it governs | How to mine it during evaluation | Freshness window | Grade |
|--------|------------|-----------------|----------------------------------|------------------|-------|
| **PCI Security Standards Council Document Library** | https://www.pcisecuritystandards.org/document_library/ | PCI DSS v4.0.1 (current active global standard), SAQ templates (SAQ A, A-EP, D, etc.), key management standards, P2PE/tokenization guidance, client-side script security (Req 6.4.3, Req 11.6.1), Sensitive Authentication Data (SAD) prohibitions | Verify exact SAQ eligibility criteria before claiming SAQ A; inspect Req 6.4.3 (payment page script authorization/inventory/integrity) and Req 11.6.1 (HTTP header/script tamper detection); confirm SAD (CVV/CVC/Track/PIN) is never stored post-authorization; verify TLS and key-rotation scope. SAQ A r1 script criterion: [FAQ 1588](https://www.pcisecuritystandards.org/faqs/1588/); using SAQ criteria in a ROC: [FAQ 1331](https://www.pcisecuritystandards.org/faqs/1331/) (Aug 2026) | 12 months (or upon PCI SSC standard update) | **A** — global standards body primary repository |

---

## Layer 2 — Jurisdiction & Sanctions Layer (`[L2: Jurisdiction]`)

Authority: Sovereign governments, treasury/sanctions bodies, intergovernmental AML bodies, regional banking regulators, and domestic clearing houses. Governs **legal permissibility** of inbound and outbound funds and statutory regional mandates. Never conflate with processor terms (`L4`) or card scheme rules (`L3`).

| Source | Portal URL | What it governs | How to mine it during evaluation | Freshness window | Grade |
|--------|------------|-----------------|----------------------------------|------------------|-------|
| **OFAC Sanctions Programs (U.S. Treasury)** | https://ofac.treasury.gov/ | U.S. restricted jurisdictions, comprehensive country/region embargoes, Specially Designated Nationals (SDN) list, sectoral sanctions where processing inbound or outbound funds is legally prohibited | Evaluate whether onboarding, checkout, and outbound payout pipelines screen originators, beneficiaries, IP/billing/payout countries, and entity names against current OFAC lists; verify escalation workflow for hits (never rely on static hardcoded country lists alone) | Live / dynamic (continuous updates) | **A** — U.S. Treasury primary regulatory portal |
| **FATF (Financial Action Task Force) Black & Grey Lists** | https://www.fatf-gafi.org/en/countries/black-and-grey-lists.html | Global AML/CFT reference for High-Risk Jurisdictions subject to a Call for Action (Black List) and Jurisdictions under Increased Monitoring (Grey List), driving KYC and Enhanced Due Diligence (EDD) triggers | Evaluate whether risk scoring, marketplace seller onboarding, and cross-border payout workflows apply EDD for call-for-action jurisdictions and a documented risk-based approach for grey-listed ones (FATF does **not** call for EDD on grey-listed jurisdictions and does not envisage de-risking); check that list updates are data-driven rather than stale code constants | Live / 4 months (plenary updates 3x/year) | **A** — intergovernmental AML standard setter |
| **EBA — PSD2 / Strong Customer Authentication (SCA)** | https://www.eba.europa.eu/ | European Economic Area (EEA) regulatory technical standards (RTS) on Strong Customer Authentication (SCA), dynamic linking, SCA exemptions (TRA, low-value, recurring, MIT, corporate, trusted beneficiary), and Open Banking / PSD2 rules | Evaluate whether EEA card transactions (where both issuer and acquirer are in EEA — two-leg scope) enforce 3DS/SCA or properly request valid exemptions with soft-decline challenge fallback; separate statutory EEA mandate (`L2`) from EMV 3DS protocol mechanics (`L3`) | 12 months (track PSD3 / PSR evolution) | **A** — European Banking Authority primary portal |
| **Nacha Operating Rules** | https://www.nacha.org/rules | Authoritative U.S. ACH Network rules governing bank-to-bank inbound debits (e.g., WEB, PPD, CCD) and outbound direct deposits/credits, account validation for WEB debits, micro-entry rules, fraud monitoring mandates, data protection, and return-code limits | Evaluate ACH debit authorization capture & retention, WEB debit account validation prior to first use, unauthorized return rate monitoring (R05/R07/R10/R11/R29), administrative/overall return thresholds, and outbound credit fraud/account-takeover checks | 12 months (annual rule amendments) | **A** — U.S. ACH Network governing body |

**Other countries and regions:** see [`global-jurisdictions.md`](global-jurisdictions.md) for regulators and instruments across Europe, the Americas, Asia, the Middle East, Africa and Oceania, with a check mark per row and a change calendar.

*Jurisdictional note (U.S. Durbin Amendment):* For U.S. debit card routing and regulated interchange awareness (Federal Reserve Regulation II — dual-network debit routing including card-not-present debit), verify current Federal Reserve guidance separately under `[L2: Jurisdiction]` rather than assuming scheme or processor defaults optimize debit routing.

---

## Layer 3 — Network & Scheme Layer (`[L3: Network]`)

Authority: EMVCo and individual card networks (Visa, Mastercard, American Express, JCB, Discover). Governs inter-network authentication protocols, liability shift, Merchant Category Codes (MCCs), surcharging limits, chargeback/dispute windows, monitoring programs, and prohibited transaction categories.

| Source | Portal URL | What it governs | How to mine it during evaluation | Freshness window | Grade |
|--------|------------|-----------------|----------------------------------|------------------|-------|
| **EMVCo 3-D Secure Specifications** | https://www.emvco.com/emv-technologies/3-d-secure/ | Official technical specifications for EMV 3DS (minimum active version 2.2+ across major card networks after 2.1 deprecations), protocol architecture (3DS Server / Directory Server / ACS), frictionless vs. challenge flows, data elements, and browser/app SDK messaging | Evaluate whether the system runs EMV 3DS 2.2+ (flag any 2.1 sunset remnants), sends rich optional risk data elements (billing/shipping match, account age, device/browser fields) to maximize frictionless approval rates, and supports 3RI where merchant-initiated auth applies | 12 months | **A** — protocol specifications authority |
| **Visa Developer — Visa Secure** | https://developer.visa.com/ | Visa's EMV 3DS program (Visa Secure, formerly Verified by Visa), API specs, CAVV (Cardholder Authentication Verification Value), ECI values, authentication cryptogram validation, and fraud liability shift rules | Verify that CAVV and ECI values returned from authentication are accurately passed into authorization messages and logged (without CHD), that liability shift conditions are understood for frictionless/challenge/attempted outcomes, and that exemption indicators align with Visa specs | 6 months | **A** — Visa official developer hub |
| **Mastercard Developers — Identity Check** | https://developer.mastercard.com/product/identity-check/ | Mastercard's EMV 3DS implementation (Identity Check), frictionless and challenge flows, 3DS Requestor onboarding, AAV/UCAF values, and non-payment / 3RI (3DS Requestor Initiated) use cases | Evaluate Mastercard Identity Check integration, UCAF/AAV propagation into authorization, 3RI usage for recurring/card-on-file/decoupled confirmation, and frictionless data completeness | 6 months | **A** — Mastercard official developer hub |
| **American Express Developer Portal — SafeKey** | https://developer.americanexpress.com/ | American Express's EMV 3DS program (SafeKey) integration guidelines and card processing APIs (note: JCB operates J/Secure and Discover operates ProtectBuy on the same EMV 3DS 2.2+ foundation) | Evaluate whether Amex transactions are routed through SafeKey 2.2+ consistently rather than silently bypassing 3DS; verify handling of SafeKey authentication values and liability shift parity alongside Visa/Mastercard; note J/Secure and ProtectBuy parity when JCB/Discover are enabled | 6 months | **A** — American Express official developer hub |
| **Visa Core Rules & Product/Service Rules** | https://usa.visa.com/support/consumer/visa-rules.html | Authoritative public Visa rulebook covering MCC accuracy, surcharging limits and disclosures, stored-credential (COF/MIT) indicator mandates, chargeback/dispute windows, compelling evidence (e.g., CE 3.0), fraud/dispute monitoring programs, and prohibited transactions | Evaluate MCC alignment with actual goods/services sold, stored-credential tagging on initial/subsequent MIT charges, surcharging compliance (where legally permitted under `L2`), dispute response SLAs, and monitoring program exposure | 6 months (published semi-annually) | **A** — Visa public rulebook |
| **Mastercard Rules** | https://www.mastercard.us/en-us/business/overview/support/rules.html | Authoritative public Mastercard rulebook covering MCCs, surcharging caps/disclosures, COF/MIT flags, chargeback/dispute time frames, Excessive Chargeback Program (ECP) / Excessive Fraud Merchant (EFM) monitoring, and prohibited merchant activity | Evaluate Mastercard-specific dispute windows, recurring/subscription cancellation & disclosure norms, MCC accuracy, surcharging parity, and monitoring ratio headroom | 6 months (published semi-annually) | **A** — Mastercard public rulebook |

---

## Layer 4 — Processor, E-Wallets & Payouts Layer (`[L4: Processor]`)

Authority: Specific payment service providers (PSPs), acquirers, and digital wallet platforms. Governs gateway APIs, processor-specific restricted business lists, e-wallet compatibility (recurring vs. one-time), dynamic payment methods, automated 3DS triggers, and inbound/outbound payout rails. Never cite a processor policy as statutory law (`L2`) or a card scheme rule (`L3`).

| Source | Portal URL | What it governs | How to mine it during evaluation | Freshness window | Grade |
|--------|------------|-----------------|----------------------------------|------------------|-------|
| **Stripe Documentation** | https://docs.stripe.com/ | Card processing (PaymentIntents / SetupIntents), Stripe Connect (outbound payouts, marketplace splits, onboarding/KYC), regional e-wallets (Apple Pay, Google Pay, Alipay, etc.), dynamic payment methods, webhooks, idempotency keys, Radar, and automated 3DS triggers | Evaluate PaymentIntents/SetupIntents usage vs. deprecated Charges API, idempotency keys on mutating calls, webhook signature verification (`Stripe-Signature`), Connect account model (Standard/Express/Custom) & payout risk, e-wallet recurring vs. one-time mandate support, and automatic 3DS/Radar rules | 6 months | **A** — first-party processor documentation |
| **Stripe Restricted Businesses** | https://stripe.com/legal/restricted-businesses | Categorized reference of prohibited and restricted industries (high-risk goods, regulated financial services, intellectual property, high-chargeback verticals) commonly mirrored across payment processors | Evaluate whether the host business model, marketplace sub-merchants, or planned features touch prohibited or approval-required categories; separate processor underwriting restriction (`L4`) from legal permissibility (`L2`) and network registration (`L3`) | 6 months | **A** — first-party processor legal policy |
| **Adyen Documentation** | https://docs.adyen.com/ | Global acquiring, local payment methods (LPMs) by jurisdiction, digital e-wallets, Adyen Payouts / Balance Platform, Authentication Engine (3DS2 / SCA exemptions), network tokens, Account Updater, RevenueProtect risk engine, and webhook HMAC verification | Evaluate local acquiring coverage vs. cross-border routing, LPM lifecycle support (sync vs. async notifications, refunds, recurring/tokenization), Authentication Engine configuration, HMAC webhook validation, and Balance Platform payout controls | 6 months | **A** — first-party processor documentation |
| **PayPal Developer Docs** | https://developer.paypal.com/docs/ | PayPal Checkout (Orders v2), digital wallets (PayPal, Venmo), Payment Method Tokens / Vaulting (recurring / reference transactions vs. one-time), Webhook signature verification, Disputes API, and PayPal Payouts for outbound disbursements | Evaluate Orders v2 capture/idempotency (`PayPal-Request-Id`), vaulting/billing-agreement eligibility for recurring flows vs. one-time Checkout, Payouts batch idempotency & unclaimed-payout handling, and asynchronous webhook verification | 6 months | **A** — first-party processor documentation |

---

**Costa Rica providers:** BAC, Banco Nacional, PowerTranz, ONVO, Tilopay and SINPE services are in [`costa-rica-processors.md`](costa-rica-processors.md), with a check mark per row.

**Visa VAMP thresholds:** Visa publishes them in its [VAMP fact sheet](https://corporate.visa.com/content/dam/VCOM/corporate/visa-perspectives/security-and-trust/documents/visa-acquirer-monitoring-program-fact-sheet-2025.pdf) (`[L3: Network]`, read 2027-01-01). Excessive Merchant: 150 bps in AP, Canada, EU and US since 1 Apr 2026 and in LAC, with at least 1,500 monthly fraud and disputes; 220 bps in CEMEA, with at least 150 and USD 75,000. Brazil, Chile and India were to be announced separately. The sheet is from 2025, so confirm with the acquirer.

**Fraud controls and monitoring programmes:** [`FRAUD_RISK_PLAYBOOK.md`](../guides/FRAUD_RISK_PLAYBOOK.md) cites each rule. Read 2027-01-01: Visa's 24 Oct 2026 rulebook, §§ 10.4 and 11.8.5 (25-a-day limit, fraud-dispute protection, Compelling Evidence 3.0 as changed on 24 Oct 2026), and Stripe's [programme page](https://docs.stripe.com/disputes/monitoring-programs) for Mastercard ECM, HECM and EFM. Mastercard's Global Merchant Audit Program, reported to replace them on **1 Apr 2027**, was seen only through a payment company and vendors (grade C): get it from the acquirer. Recheck by April 2027.

**Being the provider (gateway, PSP, PayFac):** Visa's PayFac, authorisation-life, reversal and retry rules were read in the [public rulebook of 24 Oct 2026](https://usa.visa.com/dam/VCOM/download/about-visa/visa-rules-public.pdf) (`[L3: Network]`, read 2027-01-01) and are summarised with section numbers in [`PAYMENT_PROVIDER_GUIDE.md`](../guides/PAYMENT_PROVIDER_GUIDE.md). Recheck by July 2027. Mastercard's rulebook refused automated download: its PayFac, retry and authorisation limits are unverified here.

---

## Unverified — Do Not Cite Exact Numbers Until Checked Live

The following change frequently and must **never** be quoted from model memory as fixed facts:
- Exact current list of countries on the FATF Black List or Grey List (verify live at https://www.fatf-gafi.org/en/countries/black-and-grey-lists.html).
- Exact current OFAC comprehensive embargoed countries/regions or SDN entries (verify live at https://ofac.treasury.gov/).
- Exact current Visa VAMP / Mastercard ECP basis-point or count thresholds and fee tiers (verify against the latest semi-annual Visa Core Rules / Mastercard Rules).
- Exact per-country or U.S. state-by-state surcharging percentage caps and statutory bans (verify both `L2` jurisdiction statutes and `L3` card network caps).
- Exact processor fee schedules, payout country availability, and e-wallet recurring availability per market (verify live on Stripe / Adyen / PayPal docs).

## Next action

Next action: none — cited directly by all Layer 1–4 standards, concepts, and evaluation skills (`@trx-sources check-freshness` audits staleness on demand).
