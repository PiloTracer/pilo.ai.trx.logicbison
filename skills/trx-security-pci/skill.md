---
name: trx-security-pci
description: >-
  Layer 1 (Global Security) payment evaluation grounded in PCI DSS v4.0.1 and
  the PCI Security Standards Council Document Library. Evaluates CDE boundaries,
  SAQ scoping (SAQ A vs A-EP vs D), tokenization, SAD non-storage, Req 6.4.3 and
  Req 11.6.1 client-side payment page script governance, TLS/key management, and
  audit logging/CHD redaction. Strictly non-blocking; read-only on app code. Use
  trx-security-pci evaluate, saq-check, script-audit, or status.
---

# trx-security-pci — Layer 1 Global Security Evaluation (`[L1: Security]`)

**Rule Layer:** Layer 1 — Global Security (`standards/20261231-LAYER1-GLOBAL-SECURITY-STANDARD.md`)
**Primary Source (Grade A):** [PCI Security Standards Council Document Library](https://www.pcisecuritystandards.org/document_library/) (`docs/sources/verified-sources.md` § Layer 1)
**Playbook:** `concepts/pci-scope-minimization/prompt.md` (`TRX-02`)

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): zero prerequisite gates; evaluates observable code/configs immediately; never modifies app code or blocks releases.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): applies to reports written to `.work.trx/reports/YYYYMMDD-layer1-security-pci.md`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.
- **Strict Layer Boundary:** evaluate ONLY `[L1: Security]` controls here. Route EU SCA mandates to `@trx-compliance-geo` (`L2`), EMV 3DS protocol/CAVV to `@trx-network-3ds` (`L3`), and Stripe/Adyen API semantics to `@trx-processor-rails` (`L4`).

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-security-pci evaluate` | Full Layer 1 PCI DSS v4.0.1 evaluation across all 7 security dimensions |
| `@trx-security-pci saq-check` | Focused CDE boundary & SAQ tier analysis (SAQ A vs. A-EP vs. D) + concrete descoping plan |
| `@trx-security-pci script-audit` | Focused PCI DSS v4.0.1 Req 6.4.3 & Req 11.6.1 audit of payment-page scripts, CSP, SRI, tag managers, and tamper monitoring |
| `@trx-security-pci status` | Read-only summary of Layer 1 coverage and open `[L1: Security]` findings |

**Default:** `evaluate`.

---

## Evaluation Steps

1. **Trace Cardholder Data & SAQ Scope:** inspect frontend checkout views, mobile payment screens, backend controllers, API proxies, and DB models for raw PAN or SAD (`cardNumber`, `pan`, `cvv`, `cvc`, `securityCode`, `track1`, `track2`). Distinguish redirect / hosted iframe (SAQ A candidate) vs. merchant-served payment JS (SAQ A-EP) vs. server-handled PAN (SAQ D).
   - SAQ A r1 script criterion ([FAQ 1588](https://www.pcisecuritystandards.org/faqs/1588/)): merchants who **embed** a processor's payment page must confirm the page is not susceptible to script attacks, either with techniques such as Req 6.4.3 / 11.6.1 or with the processor's confirmation that its solution, used as instructed, protects the page. It does not apply to redirects or fully outsourced payment.
   - For a Report on Compliance, SAQ criteria do not decide which requirements apply unless the compliance-accepting entity (acquirer or brand) agrees ([FAQ 1331](https://www.pcisecuritystandards.org/faqs/1331/), Aug 2026).
2. **SAD Non-Storage Scan (PCI DSS Req 3.3):** inspect request logging middleware, error trackers (Sentry/Datadog/Bugsnag), APM configs, Redis/queues, and database migrations to ensure CVV/CVC, Track data, and PIN are never persisted or logged. Flag any observed SAD persistence/logging as **`P0`**.
3. **PAN Masking, Tokenization & Replay Exclusion (Req 3.4 / 3.5):** verify PANs are replaced by processor/network tokens, displayed masked with only the last 4 digits visible, and excluded from frontend session-replay / analytics scripts on checkout routes.
4. **Client-Side Script Integrity & Tamper Detection (PCI DSS v4.0.1 Req 6.4.3 & Req 11.6.1):**
   - Inventory every `<script>` and third-party tag loaded on checkout/payment pages.
   - Check `Content-Security-Policy` headers, SRI (`integrity=`) attributes, script justification records, and automated header/script change-detection monitoring.
   - Recommend isolating payment capture on a clean, marketing-tag-free route/subdomain to dramatically cut Req 6.4.3 / 11.6.1 risk and maintenance cost.
5. **Transport Encryption & Key/Secret Hygiene (Req 3.6 / 3.7 / 4.2 / 7 / 8):** check TLS 1.2+/1.3 enforcement, absence of disabled TLS verification, secret management (scoped/restricted PSP keys, zero committed keys), and KMS/HSM key rotation practices if custom encryption exists.
6. **Audit Logging Hygiene (Req 10):** verify security-relevant payment admin actions (refunds, payout bank changes, API key updates) are logged with actor/timestamp while redacting CHD/secrets.
7. **Persist & Report:** write `.work.trx/reports/YYYYMMDD-layer1-security-pci.md` (when `.work.trx/` exists), update `findings-register.md`, append `P0`–`P2` recommendations to `RECOMMENDATIONS.md`, and update `coverage.md` Layer 1 row. Include explicit advisory disclaimer: *architectural alignment evaluation only — confirm final SAQ eligibility and compliance attestation with your acquirer / QSA.*

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`.
