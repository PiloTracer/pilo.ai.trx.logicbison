# Layer 1 Standard — Global Security Layer (`[L1: Security]`)

**Status:** Binding — 2026-12-31 · **Rule Layer:** Layer 1 (Global Security) · **Primary Skill:** `@trx-security-pci`
**Authoritative Primary Source (Grade A):** [PCI Security Standards Council Document Library](https://www.pcisecuritystandards.org/document_library/) (`docs/sources/verified-sources.md` § Layer 1).

## Scope & Layer Boundary

This standard governs **cardholder data security** globally under **PCI DSS v4.0.1** (and companion PCI SSC SAQ templates and key management standards).
- **In scope:** Cardholder Data Environment (CDE) boundaries, SAQ eligibility (SAQ A, SAQ A-EP, SAQ D), PAN/SAD handling, tokenization, encryption in transit & at rest, key management, client-side payment page script integrity (Req 6.4.3 / 11.6.1), MFA & access controls (Req 8), logging & CHD redaction (Req 10).
- **Out of scope (do not conflate):** EU PSD2/SCA statutes (`L2`), OFAC/FATF sanctions (`L2`), EMV 3DS liability shift & CAVV (`L3`), Stripe/Adyen API parameters or restricted business policies (`L4`).

## Mandatory Evaluation Dimensions

When evaluating any payment system under `[L1: Security]`, inspect and report on all seven dimensions (marking unobservable items `Unknown`, never blocking):

### 1. Cardholder Data Flow & SAQ Scope Classification
- Trace where raw PAN (Primary Account Number) or SAD (CVV/CVC, Track data, PIN) enters, touches, or traverses client browsers, mobile apps, edge proxies, API gateways, application servers, queues, logs, or databases.
- Classify the **observed** SAQ posture vs. the **intended** SAQ posture:
  - **SAQ A** (lowest burden): card data entry is fully outsourced to a PCI-validated third-party service provider via redirect or isolated hosted iframe/Elements; no electronic storage, processing, or transmission of account data on merchant systems; client-side page integrity controls satisfied.
    - **Script criterion (SAQ A r1, PCI SSC FAQ 1588):** merchants that **embed** a processor's payment page must confirm the page is not susceptible to script attacks, either with techniques such as Req 6.4.3 / 11.6.1 or with the processor's confirmation that its solution, used as instructed, protects the page. It does not apply to redirects or fully outsourced payment.
    - **Reports on Compliance (FAQ 1331):** SAQ criteria do not decide which requirements apply to a ROC unless the compliance-accepting entity agrees.
  - **SAQ A-EP**: merchant web server delivers the payment page or JavaScript that posts/influences how cardholder data is sent to the TPSP (higher scope than SAQ A).
  - **SAQ D**: merchant servers directly receive, transmit, process, or store PAN (highest burden — strong architectural recommendation to descope via hosted fields/tokenization unless genuinely acting as a gateway/vault).
- **High-value improvement pattern:** flag every place where backend servers touch raw card fields unnecessarily and recommend exact descoping paths (e.g., hosted Elements / Drop-in / Redirect → processor/network token).

### 2. Sensitive Authentication Data (SAD) Non-Storage (PCI DSS Req 3.3)
- Verify zero post-authorization storage of CVV/CVC/CID/CAV2, full magnetic stripe/chip Track data, or PIN/PIN blocks — including in application databases, Redis caches, message queues, APM traces, crash reporters (Sentry/Datadog), and HTTP access/debug logs.
- Any observed logging or persistence of SAD is an immediate **`P0` Critical Advisory Risk**.

### 3. PAN Protection, Masking & Tokenization (PCI DSS Req 3.4 / 3.5)
- If PAN is ever displayed, verify masking shows **only the last 4 digits** and verify raw PAN is never stored when a processor token or network token suffices.
- Check frontend analytics/session-replay tools (FullStory, Hotjar, Segment, PostHog, GA) on checkout pages to ensure input masking/exclusion prevents accidental CHD capture.

### 4. Client-Side Payment Page Script Security (PCI DSS v4.0.1 Req 6.4.3 & Req 11.6.1)
- PCI DSS v4.0.1 introduced explicit e-commerce skimming / Magecart protections (effective March 31, 2025):
  - **Req 6.4.3:** Every script loaded and executed in the consumer's browser on a payment page must have (a) a method confirming authorization, (b) a method assuring script integrity (e.g., SRI hashes, strict CSP), and (c) a maintained inventory with written business/technical justification for why each script is necessary.
  - **Req 11.6.1:** A change- and tamper-detection mechanism must alert personnel to unauthorized modification of security-impacting HTTP headers (e.g., `Content-Security-Policy`, `X-Frame-Options`) and the script contents of payment pages as received by the consumer browser (at least once every 7 days or per targeted risk analysis).
- Evaluate checkout HTML/templates, CSP headers, third-party tag managers (GTM, marketing pixels), and monitoring scripts on payment routes. Recommend isolating checkout on a minimal, tag-free route/subdomain to shrink Req 6.4.3 / 11.6.1 surface area.

### 5. Encryption in Transit & Key Management (PCI DSS Req 3.6 / 3.7 / 4.2)
- Confirm TLS 1.2+ (prefer TLS 1.3) with strong cipher suites on all payment endpoints, webhooks, and processor calls; verify strict certificate validation (no `rejectUnauthorized: false` or disabled TLS verify).
- If the system manages encryption keys or HSMs/KMS for tokenized or encrypted payment artifacts, check key separation (KEK vs. DEK), rotation schedules, access least privilege, and split knowledge / dual control alignment per PCI SSC key management standards.

### 6. Access Control, Secrets & Environment Isolation (PCI DSS Req 7 / 8 / 12)
- Verify processor API keys (test vs. live), webhook signing secrets, and payment admin consoles use role-based least privilege, MFA for all console/CDE access, scoped/restricted API keys (rather than full-access root secret keys where granular keys exist), and secret managers rather than hardcoded config or git history.

### 7. Audit Logging & Sensitive Data Redaction (PCI DSS Req 10)
- Verify payment state transitions and administrative actions (refunds, payout destination changes, key rotations, webhook secret updates) emit tamper-evident audit logs while strictly redacting PAN, SAD, and secret headers.

## Advisory Disclaimer

This standard evaluates architectural and code-level alignment with PCI DSS v4.0.1 to identify concrete risk reductions and scope-minimization improvements. It is **not** a formal QSA assessment, SAQ attestation, or Report on Compliance (ROC). Always confirm final SAQ eligibility and compliance attestation with the acquiring bank and/or a Qualified Security Assessor (QSA).
