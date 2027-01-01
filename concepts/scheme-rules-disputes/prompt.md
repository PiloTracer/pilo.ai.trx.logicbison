# TRX-07: Card Network Rules, MCCs & Dispute Defense

**Layer:** `[L3: Network]` · **Primary Sources (Grade A):**
- [Visa Core Rules & Product/Service Rules](https://usa.visa.com/support/consumer/visa-rules.html)
- [Mastercard Rules](https://www.mastercard.us/en-us/business/overview/support/rules.html)

Card network rulebooks govern how every card transaction is classified, disclosed, billed, and disputed — independently of which processor or gateway sits in between.

## Evaluation Lens

1. **Merchant Category Code (MCC) Accuracy & Registration:**
   - Verify the assigned MCC matches actual primary goods/services.
   - For multi-vertical platforms or marketplaces, evaluate whether high-risk or specialized categories are isolated under accurate sub-merchant MCCs (and verify whether high-risk MCC registration with Visa/Mastercard applies).
   - Flag undisclosed third-party payment aggregation / factoring as a **`P0` Critical Advisory Risk** (`[L3: Network]` scheme violation).
2. **Surcharging & Convenience-Fee Compliance (Only After `L2` Legal Check):**
   - Step 1 (`[L2: Jurisdiction]`): Confirm statutory legality in the buyer's jurisdiction (e.g., banned for consumer cards in EEA/UK under PSD2; restricted in several U.S. states).
   - Step 2 (`[L3: Network]`): Check Visa and Mastercard network rules: credit-only restriction (never surcharge debit or prepaid cards), network cap compliance (verify live cap against current Visa Core Rules / Mastercard Rules), advance acquirer/network notice, point-of-entry + checkout disclosure, and receipt line-item separation.
3. **Statement Descriptors & Subscription Transparency:**
   - Inspect static and dynamic statement descriptors (`statement_descriptor` / `statement_descriptor_suffix`) for clarity, recognizable brand name, and support contact — vague parent-LLC descriptors generate huge friendly-fraud chargeback volume.
   - For subscriptions / negative-option billing, verify explicit trial-to-paid terms, pre-renewal notifications, and self-service cancellation visibility per Visa/Mastercard recurring rules.
4. **Dispute Windows, Evidence & Monitoring Programs (VAMP / ECP):**
   - Map dispute intake and response automation against Visa and Mastercard reason-code response windows (missing deadlines guarantees automatic loss).
   - Check whether the system retains **Compelling Evidence** artifacts (account ID, device fingerprint, IP address, shipping/delivery confirmation, customer login/usage logs, prior undisputed transaction references for Visa CE 3.0 — without storing CHD).
   - Check whether fraud and chargeback ratios are monitored **per network and per MID** against Visa (VAMP) and Mastercard (ECP/EFM) thresholds (verify exact current thresholds in the latest semi-annual rulebooks).

## Deliverable Shape

- MCC, descriptor, surcharging, and subscription disclosure findings.
- Dispute-window readiness and compelling-evidence telemetry gaps (`path:L<n>`).
- Concrete improvements to prevent friendly fraud and stay well below network monitoring ratios.
