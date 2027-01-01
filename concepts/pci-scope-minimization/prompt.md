# TRX-02: PCI DSS v4.0.1 Scope Minimization

**Layer:** `[L1: Security]` · **Primary Source (Grade A):** [PCI Security Standards Council Document Library](https://www.pcisecuritystandards.org/document_library/)

The single highest-ROI security improvement in most payment systems is not hardening a giant Cardholder Data Environment (CDE) — it is **shrinking the CDE** so merchant servers never touch raw cardholder data at all.

## Evaluation Lens

1. **Map the actual CHD path (not the diagram):**
   - Inspect frontend checkout forms, mobile SDKs, API routes, proxy logs, telemetry middleware, and database schemas.
   - Check whether raw PAN or CVV/CVC ever passes through merchant-owned API endpoints (even "just to forward to Stripe/Adyen without storing it" — **transmitting** PAN puts that server in SAQ D scope!).
2. **Identify SAQ tier & descoping lever:**
   - **SAQ D → SAQ A-EP or SAQ A:** Replace server-proxied card submission with PCI-validated hosted fields / iframes / redirect checkout (Stripe Elements/Checkout, Adyen Drop-in/Components, PayPal Hosted Fields) so the browser tokenizes directly with the PSP.
   - **SAQ A-EP → SAQ A:** Move from custom JS posting card fields to fully hosted PSP iframes or redirect checkout pages, minimizing merchant script influence over payment capture.
3. **Audit PCI DSS v4.0.1 Client-Side Script Controls (Req 6.4.3 & Req 11.6.1):**
   - List every `<script>` loaded on checkout/payment pages (analytics, chat widgets, tag managers, A/B testers, error trackers, marketing pixels).
   - Every unnecessary third-party script on a payment page is both a Magecart skimming vector and a Req 6.4.3 inventory/justification liability.
   - **Top recommendation:** Isolate checkout onto a clean, minimal route/subdomain with strict `Content-Security-Policy`, Subresource Integrity (SRI) where supported, zero marketing tag managers, and automated HTTP header + script tamper monitoring (Req 11.6.1).
4. **Verify SAD Zero-Storage & Log Hygiene:**
   - Confirm CVV/CVC, Track data, and PIN are never logged in HTTP request dumps, APM spans, exception trackers, or retry queues.
   - Check session-replay tools (FullStory, Hotjar, PostHog, Datadog RUM) for explicit masking on payment inputs and checkout routes.
5. **Key & Secret Hygiene:**
   - Verify TLS 1.2+ (prefer 1.3), strict cert verification, scoped/restricted PSP API keys, MFA on PSP consoles, and rotation procedures.

## Deliverable Shape

- Observed SAQ posture vs. target descoped SAQ posture (with explicit QSA confirmation disclaimer).
- Concrete list of files/routes currently pulling servers or scripts into PCI scope (`path:L<n>`).
- Phased, zero-downtime descoping recommendations ranked by effort and risk reduction.
