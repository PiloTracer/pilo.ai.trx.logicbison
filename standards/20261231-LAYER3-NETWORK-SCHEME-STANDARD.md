# Layer 3 Standard — Network & Scheme Layer (`[L3: Network]`)

**Status:** Binding — 2026-12-31 · **Rule Layer:** Layer 3 (Network & Scheme) · **Primary Skill:** `@trx-network-3ds`
**Authoritative Primary Sources (Grade A):**
- [EMVCo 3-D Secure Specifications](https://www.emvco.com/emv-technologies/3-d-secure/)
- [Visa Developer — Visa Secure](https://developer.visa.com/)
- [Mastercard Developers — Identity Check](https://developer.mastercard.com/product/identity-check/)
- [American Express Developer Portal — SafeKey](https://developer.americanexpress.com/)
- [Visa Core Rules & Product/Service Rules](https://usa.visa.com/support/consumer/visa-rules.html)
- [Mastercard Rules](https://www.mastercard.us/en-us/business/overview/support/rules.html)

## Scope & Layer Boundary

This standard governs **card network specifications and scheme rulebooks** (EMVCo, Visa, Mastercard, American Express, and peers JCB J/Secure and Discover ProtectBuy).
- **In scope:** EMV 3DS 2.2+ protocol compliance, network authentication programs & liability shift, CAVV/ECI/AAV/UCAF propagation, 3RI (3DS Requestor Initiated) / stored-credential (COF/MIT) indicators, Merchant Category Codes (MCCs), network surcharging limits, chargeback/dispute reason codes & windows, and scheme monitoring programs.
- **Out of scope (do not conflate):** PCI DSS security controls (`L1`), OFAC/FATF/PSD2/Nacha statutory mandates (`L2`), processor-specific API wrappers or processor restricted-business policies (`L4`).

## Mandatory Evaluation Dimensions

### 1. EMV 3-D Secure Version & Protocol Hygiene (EMVCo 2.2+)
- **Version check:** Confirm active EMV 3DS version is **2.2 or higher** across all card networks. Flag any 3DS 1.0 or deprecated 3DS 2.1 configuration/SDKs as **`P1` High-Impact Improvement** (major card networks sunset 2.1; unsupported versions degrade frictionless rates and break exemptions).
- **Data element richness (Frictionless Optimization):** EMV 3DS 2.2+ relies on rich contextual risk signals sent by the 3DS Requestor to the issuer's Access Control Server (ACS) so the ACS can approve **frictionless** without challenging the cardholder. Inspect whether the integration passes available non-sensitive risk fields:
  - Cardholder email, phone, billing & shipping addresses, billing/shipping address match indicator
  - Account age, account change dates, password change dates, prior authentication history
  - Browser metadata (screen size, timezone, language, user agent, IP, `3DSMethod` hidden iframe completion) or native mobile 3DS SDK device signals
- **Challenge UX & timeout resilience:** Check challenge window sizing, mobile redirect/iframe fallbacks, and timeout/abandonment telemetry.

### 2. Card Network Authentication Programs & Liability Shift
- **Visa Secure:** Verify authentication cryptogram (`CAVV`) and Electronic Commerce Indicator (`ECI`) are faithfully captured from authentication and passed unmodified into the authorization request. Verify the team understands which ECI / transStatus outcomes grant fraud liability shift vs. keep liability on the merchant.
- **Mastercard Identity Check:** Verify `AAV` / `UCAF` propagation, 3DS Requestor onboarding completeness, and support for **3RI (3DS Requestor Initiated)** / non-payment authentication (e.g., card-on-file verification, decoupled confirmation, recurring mandate setup).
- **American Express SafeKey (and JCB J/Secure, Discover ProtectBuy):** Verify Amex (and JCB/Discover where accepted) are enrolled in 3DS 2.2+ parity rather than silently skipping 3DS — skipped networks lose liability shift and trigger EEA SCA declines.
- **Stored-Credential / COF / MIT Indicators:** When charging saved cards (subscriptions, usage billing, unscheduled card-on-file, installment payments), verify that:
  1. Initial Customer-Initiated Transactions (CIT) explicitly signal credential storage and persist the returned **Network Transaction ID** (Visa Transaction Identifier / Mastercard Banknet Reference Number / Trace ID).
  2. Subsequent Merchant-Initiated Transactions (MIT) transmit the stored-credential MIT indicator + original Network Transaction ID — missing MIT tags cause avoidable issuer declines and loss of SCA out-of-scope treatment.

### 3. Merchant Category Codes (MCC) & Scheme Prohibited Activity
- Verify that the assigned **MCC** accurately reflects the primary goods/services sold (and for marketplaces/sub-merchants, that each sub-merchant has an accurate MCC rather than aggregating unrelated high-risk verticals under one generic MCC).
- Flag high-risk MCCs (e.g., gambling, crypto/quasi-cash, telemedicine/pharmacies, adult, travel/ticketing, outbound telemarketing, financial services) that require special card network registration, extended monitoring, or explicit scheme approval — separate from processor restricted lists (`L4`).
- Flag **laundering / factoring / aggregation violations** (processing for undisclosed third parties without Payment Facilitator / Marketplace registration) as **`P0` Critical Advisory Risk**.

### 4. Network Surcharging, Minimums & Billing Descriptor Rules
- **Surcharging:** Only after confirming statutory permissibility under `[L2: Jurisdiction]`, evaluate Visa and Mastercard scheme caps, registration/notification periods, disclosure requirements (at entry and checkout), debit/prepaid exclusions (card networks prohibit surcharging debit/prepaid cards even where credit surcharging is allowed), and receipt itemization. Verify exact current caps live in Visa Core Rules / Mastercard Rules — never cite memorized percentage caps without verification.
- **Billing descriptors:** Evaluate static and dynamic statement descriptors (`DBA*PRODUCT`, support URL/phone) — unclear descriptors are one of the largest preventable drivers of friendly fraud ("I don't recognize this charge").
- **Subscription disclosures:** Check Visa/Mastercard recurring-billing transparency rules (clear trial-to-paid disclosure, pre-renewal reminder for annual/intro trials, simple cancellation path) to prevent avoidable disputes.

### 5. Chargeback Windows, Reason Codes & Scheme Monitoring Programs
- Evaluate whether dispute workflows align with network-specific response time frames and evidence requirements per reason code (fraud vs. authorization vs. processing error vs. consumer dispute).
- Check readiness for network fraud & dispute monitoring programs (e.g., Visa Acquirer Monitoring Program / VAMP, Mastercard Excessive Chargeback Program / ECP & Excessive Fraud Merchant / EFM). Verify exact active basis-point/count thresholds directly in the latest semi-annual Visa Core Rules and Mastercard Rules rather than relying on stale thresholds.
- Evaluate whether **Compelling Evidence** data (device fingerprint, IP, account ID, prior undisputed transactions — e.g., Visa CE 3.0) is logged and retained cleanly (without CHD) so eligible first-party fraud disputes can be contested effectively.
