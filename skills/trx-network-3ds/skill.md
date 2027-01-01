---
name: trx-network-3ds
description: >-
  Layer 3 (Network & Scheme) payment evaluation grounded in EMVCo 3DS 2.2+
  specifications, Visa Secure, Mastercard Identity Check, Amex SafeKey (plus
  J/Secure & ProtectBuy), Visa Core Rules, and Mastercard Rules. Evaluates 3DS
  version parity (flagging deprecated 2.1), frictionless data richness, CAVV/ECI
  and AAV/UCAF liability shift propagation, 3RI/COF/MIT tags, MCC accuracy,
  network surcharging caps, descriptors, and dispute windows. Zero blocking
  gates. Use trx-network-3ds evaluate, 3ds, mcc, disputes, or status.
---

# trx-network-3ds — Layer 3 Network & Scheme Evaluation (`[L3: Network]`)

**Rule Layer:** Layer 3 — Network & Scheme (`standards/20261231-LAYER3-NETWORK-SCHEME-STANDARD.md`)
**Primary Sources (Grade A — `docs/sources/verified-sources.md` § Layer 3):**
- [EMVCo 3-D Secure Specifications](https://www.emvco.com/emv-technologies/3-d-secure/)
- [Visa Developer — Visa Secure](https://developer.visa.com/)
- [Mastercard Developers — Identity Check](https://developer.mastercard.com/product/identity-check/)
- [American Express Developer Portal — SafeKey](https://developer.americanexpress.com/)
- [Visa Core Rules & Product/Service Rules](https://usa.visa.com/support/consumer/visa-rules.html)
- [Mastercard Rules](https://www.mastercard.us/en-us/business/overview/support/rules.html)
**Playbooks:** `concepts/emv-3ds-authentication/prompt.md` (`TRX-03`), `concepts/scheme-rules-disputes/prompt.md` (`TRX-07`)

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): zero prerequisite gates; evaluates observable authentication, descriptor, MCC, and dispute code immediately.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): applies to reports written to `.work.trx/reports/YYYYMMDD-layer3-network-scheme.md`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.
- **Strict Layer Boundary:** evaluate ONLY card network & EMVCo scheme rules (`[L3: Network]`). Keep statutory EEA SCA mandates in `[L2: Jurisdiction]` and processor API flags/restricted lists in `[L4: Processor]`.

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-network-3ds evaluate` | Full Layer 3 evaluation across EMV 3DS 2.2+, network auth programs, COF/MIT, MCCs, surcharging, descriptors, and dispute rules |
| `@trx-network-3ds 3ds` | Focused EMV 3DS 2.2+ audit (version parity, deprecated 2.1 check, frictionless data elements, CAVV/ECI/AAV/3RI, liability shift) |
| `@trx-network-3ds mcc` | Focused MCC classification, high-risk registration, aggregation/factoring risk, surcharging caps, and statement descriptor check |
| `@trx-network-3ds disputes` | Focused network dispute windows, reason-code readiness, compelling evidence (CE 3.0), and VAMP/ECP scheme threshold exposure |
| `@trx-network-3ds status` | Read-only summary of Layer 3 coverage and open `[L3: Network]` findings |

**Default:** `evaluate`.

---

## Evaluation Steps

1. **EMV 3DS 2.2+ Version & Network Parity:**
   - Check SDK versions, 3DS Server configs, and API parameters for EMV 3DS **2.2+** across **Visa Secure**, **Mastercard Identity Check**, **American Express SafeKey** (plus **JCB J/Secure** and **Discover ProtectBuy** if accepted).
   - Flag any deprecated 3DS 1.0 or 2.1 usage or unauthenticated network gaps (e.g., Amex silently skipping 3DS) as `P1`.
2. **Frictionless Data Element Enrichment:**
   - Inspect checkout and server payloads for optional EMV 3DS risk fields (`email`, `phone`, billing/shipping match, account age/change dates, browser screen/TZ/IP/UA, `3DSMethod` iframe completion, mobile 3DS SDK signals) that raise issuer frictionless approval rates without extra user friction.
3. **Cryptogram Propagation, Liability Shift & 3RI / MIT:**
   - Confirm `CAVV` + `ECI` (Visa), `AAV`/`UCAF` (Mastercard), and SafeKey cryptograms pass unmodified from authentication into authorization (especially when using standalone 3DS or multi-PSP architectures).
   - Check **3RI** usage where non-payment/decoupled auth applies, and verify stored-credential (`CIT`/`MIT`) indicators + **Network Transaction ID** persistence on initial card-on-file/subscription setup.
4. **MCC Accuracy, Surcharging, Descriptors & Subscription Disclosures:**
   - Verify MCC matches primary goods/services and marketplace sub-merchants are properly classified (flag undisclosed payment aggregation/factoring as **`P0`**).
   - If surcharging is implemented or planned, note that `[L2: Jurisdiction]` statutory legality must hold first, then check Visa/Mastercard credit-only rules (never debit/prepaid), disclosure placement, and live scheme cap verification (mark exact % `Unverified` until checked in current rulebooks).
   - Inspect static/dynamic statement descriptors and recurring billing/trial cancellation disclosures for clarity against friendly fraud.
5. **Scheme Dispute Windows & Monitoring Headroom:**
   - Check response SLA alignment against Visa and Mastercard dispute windows, CE 3.0 historical-transaction evidence capture, and per-network / per-MID tracking against VAMP (Visa) and ECP/EFM (Mastercard) monitoring programs.
6. **Persist & Report:** write `.work.trx/reports/YYYYMMDD-layer3-network-scheme.md` (when `.work.trx/` exists), update `findings-register.md`, `RECOMMENDATIONS.md`, and `coverage.md` Layer 3 row.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`.
