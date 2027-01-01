# Layer 2 Standard — Jurisdiction & Sanctions Layer (`[L2: Jurisdiction]`)

**Status:** Binding — 2026-12-31 · **Rule Layer:** Layer 2 (Jurisdiction & Sanctions) · **Primary Skill:** `@trx-compliance-geo`
**Authoritative Primary Sources (Grade A):**
- [OFAC Sanctions Programs (U.S. Treasury)](https://ofac.treasury.gov/)
- [FATF Black & Grey Lists](https://www.fatf-gafi.org/en/countries/black-and-grey-lists.html)
- [EBA — PSD2 / Strong Customer Authentication (SCA)](https://www.eba.europa.eu/)
- [Nacha Operating Rules](https://www.nacha.org/rules)
- (Plus Federal Reserve Regulation II / U.S. Durbin Amendment for U.S. debit routing awareness.)

## Scope & Layer Boundary

This standard governs **statutory law, sanctions prohibitions, AML/KYC geographic risk controls, and regional payment clearing/authentication regulations**.
- **In scope:** OFAC sanctions screening (inbound & outbound), FATF high-risk jurisdiction controls, EEA PSD2/SCA legal mandates & statutory exemptions, U.S. Nacha ACH rules, U.S. Durbin debit routing awareness, local statutory surcharging/consumer-protection boundaries.
- **Out of scope (do not conflate):** PCI DSS v4.0.1 (`L1`), EMVCo 3DS protocol internals & Visa/Mastercard Core Rules (`L3`), Stripe/Adyen/PayPal commercial restricted lists or APIs (`L4`).

## Mandatory Evaluation Dimensions

Evaluate all five jurisdictional domains relevant to the system's operating geographies (never block when geographies are undeclared — mark as `Unknown` and evaluate observable geo/screening/auth code):

### 1. OFAC Sanctions Controls (Inbound & Outbound Funds)
- **Statutory reality:** Processing inbound payments from or disbursing outbound payouts to comprehensively embargoed countries/regions or Specially Designated Nationals (SDN) is legally prohibited under U.S. jurisdiction (and analogous EU/UK/UN regimes). Processor onboarding checks alone do **not** always cover end-users, sub-merchants, payout beneficiaries, or cross-border metadata.
- **Evaluate:**
  - Where sanctions screening occurs across the lifecycle: customer/seller onboarding, checkout/inbound funding, payout destination registration, and periodic re-screening of stored entities.
  - Whether geographic blocking checks multiple signals (billing country, shipping/service country, payout bank country, IP geolocation, declared residency) without relying solely on stale hardcoded arrays.
  - Whether a clear compliance escalation/review queue exists for potential name/entity matches (handling false positives vs. true hits cleanly).
  - Never hardcode an outdated country list from memory — direct live verification against https://ofac.treasury.gov/.

### 2. FATF Black & Grey List Risk Controls (AML / KYC / EDD)
- **Global AML standard:** FATF maintains two public lists updated three times per year: High-Risk Jurisdictions subject to a Call for Action (**Black List**) and Jurisdictions under Increased Monitoring (**Grey List**).
- **Evaluate:**
  - Whether KYC/KYB onboarding, transaction monitoring, and outbound payout workflows dynamically ingest or regularly refresh FATF list classifications.
  - **Black List:** whether counterparties tied to call-for-action jurisdictions trigger **Enhanced Due Diligence (EDD)** (source of funds, beneficial ownership verification, tighter payout velocity limits, manual compliance review) and any countermeasures FATF calls for.
  - **Grey List:** whether treatment is **risk-based**. FATF does not call for EDD on jurisdictions under increased monitoring and does not envisage de-risking. Flag blanket grey-list blocking or automatic EDD as an avoidable loss unless local law requires it.
  - Whether stricter national or regional law is checked separately (for example the EU list of high-risk third countries).
  - Flag hardcoded or stale jurisdiction risk tables as `P1` improvements; direct live verification against https://www.fatf-gafi.org/en/countries/black-and-grey-lists.html.

### 3. European Economic Area — EBA PSD2 & Strong Customer Authentication (SCA)
- **Statutory reality:** Under EBA Regulatory Technical Standards (RTS) for PSD2, electronic payments in the EEA where both issuer and acquirer are in the EEA ("two-leg transactions") require Strong Customer Authentication (two independent elements from Knowledge, Possession, Inherence) with **dynamic linking** (tying authentication to exact amount and payee) unless a valid statutory exemption applies.
- **Evaluate:**
  - **Scope detection:** Does the system correctly distinguish EEA two-leg transactions from one-leg-out (OLO) transactions (e.g., non-EEA issuer or non-EEA acquirer) so it doesn't unnecessarily force friction on out-of-scope cards?
  - **Exemption architecture:** Does the system leverage lawful exemptions appropriately rather than triggering 3DS challenge blindly on every payment?
    - *Merchant-Initiated Transactions (MIT)* & *Fixed-Amount Recurring* (out of scope / exempt after initial SCA-authenticated mandate + network transaction ID storage).
    - *Transaction Risk Analysis (TRA)* exemption (acquirer/PSP fraud-rate gated).
    - *Low-value* exemption (subject to cumulative count/amount issuer counters).
    - *Corporate / Secure Corporate Payment* and *Trusted Beneficiary* exemptions where supported.
  - **Soft-decline fallback:** When an issuer rejects an exempted authorization demanding SCA (soft decline), does the system gracefully step up to a 3DS challenge rather than presenting a hard failure to the customer?
  - **Layer discipline:** Keep the *legal requirement* for SCA under `[L2: Jurisdiction]`, the *EMV 3DS 2.2+ protocol* under `[L3: Network]`, and *Stripe/Adyen Authentication Engine flags* under `[L4: Processor]`.

### 4. U.S. Bank-to-Bank Transfers — Nacha Operating Rules (ACH In & Out)
- **Clearing house authority:** Nacha governs U.S. ACH inbound debits (`WEB`, `PPD`, `CCD`) and outbound direct deposits/payouts.
- **Evaluate:**
  - **Authorization capture & retention:** Clear, verifiable customer debit authorization (including explicit consent language, amount/schedule, revocation path, and record retention) before initiating inbound ACH debits.
  - **WEB debit account validation:** Nacha requires commercially reasonable fraudulent transaction detection — including **account validation** prior to the first use of an account number for `WEB` (internet-initiated) debits (e.g., instant bank verification, pre-note, or compliant micro-entries).
  - **Micro-entry hygiene:** If micro-entries are used, verify compliant descriptors, amount caps, and fraud monitoring against credential stuffing / account enumeration.
  - **Fraud monitoring & return-code governance:** Track ACH return codes (`R01` insufficient funds, `R02`/`R03`/`R04` invalid/closed account, `R05`/`R07`/`R10`/`R11`/`R29` unauthorized/revoked) against Nacha unauthorized, administrative, and overall return rate thresholds (verify exact current thresholds on https://www.nacha.org/rules). Stop retrying permanently failed/unauthorized accounts (`R02`, `R03`, `R04`, `R07`, `R10`, `R29`).
  - **Outbound payout / direct deposit protection:** Verify bank-account change alerts, cooling-off windows or step-up MFA on payout destination edits, and anomaly detection to mitigate account takeover (ATO) and Business Email Compromise (BEC) disbursement fraud.
  - **Data protection:** Sensitive bank account numbers stored at rest must be encrypted / tokenized per Nacha data-security mandates.

### 5. U.S. Durbin Amendment & Regional Statutory Nuances
- **Durbin (Regulation II — U.S. Debit Routing):** For U.S. card-not-present debit volume, evaluate whether the merchant/PSP enables dual-network (unaffiliated PINless debit network) routing choice rather than forcing all debit volume onto a single primary network. Flag as a `P2`/`P3` cost and compliance optimization opportunity when U.S. debit volume is material.
- **Statutory surcharging & consumer laws:** Before recommending or evaluating credit-card surcharging, verify statutory legality in each operating country/region (e.g., EEA/UK PSD2 bans consumer card surcharging; certain U.S. states restrict or regulate surcharging) under `[L2: Jurisdiction]` **before** checking Visa/Mastercard caps under `[L3: Network]`.

## Advisory Disclaimer

Jurisdictional, sanctions, AML, and regulatory compliance carry strict civil and criminal liability. Findings under `[L2: Jurisdiction]` identify technical control gaps and architectural improvements grounded in official regulator publications — they are **not legal advice**. Always confirm legal scope, licensing, and sanctions/AML program design with qualified legal and compliance counsel.
