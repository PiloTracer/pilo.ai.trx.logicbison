# TRX-03: EMV 3DS 2.2+ & Authentication Strategy

**Layer:** `[L3: Network]` · **Primary Sources (Grade A):**
- [EMVCo 3-D Secure Specifications](https://www.emvco.com/emv-technologies/3-d-secure/)
- [Visa Developer — Visa Secure](https://developer.visa.com/)
- [Mastercard Developers — Identity Check](https://developer.mastercard.com/product/identity-check/)
- [American Express Developer Portal — SafeKey](https://developer.americanexpress.com/)

3-D Secure is often treated as a binary "on/off" switch that hurts conversion. Done properly on **EMV 3DS 2.2+**, it increases frictionless approvals, protects fraud liability shift, and satisfies regional authentication mandates (`[L2: Jurisdiction]`) cleanly.

## Evaluation Lens

1. **Protocol Version Parity:**
   - Confirm EMV 3DS **2.2+** is active across Visa (Visa Secure), Mastercard (Identity Check), American Express (SafeKey), and (where accepted) JCB (J/Secure) and Discover (ProtectBuy).
   - Flag any 3DS 1.0 or deprecated 3DS 2.1 SDKs, API versions, or hardcoded fallback paths for immediate upgrade (`P1`).
2. **Frictionless Data Enrichment:**
   - Issuers decide *frictionless vs. challenge* using the risk signals sent in the AReq message. Missing optional fields cause issuers to default to noisy OTP challenges.
   - Check whether checkout sends: cardholder name, email, phone, billing & shipping addresses, address-match indicator, account creation/update timestamps, browser metadata (`browserAcceptHeader`, `browserScreenHeight/Width`, `browserTZ`, `browserIP`, `browserUserAgent`), and completed `3DSMethod` fingerprinting.
3. **Cryptogram & ECI Propagation (Liability Shift Integrity):**
   - When using a standalone 3DS Server or multi-PSP split (3DS on vendor A, auth on acquirer B), verify `CAVV` (Visa), `AAV`/`UCAF` (Mastercard), SafeKey cryptogram (Amex), `ECI`, `dsTransID`, and `messageVersion` are passed intact into the authorization payload.
   - Dropping `CAVV`/`ECI` silently forfeits fraud liability shift even though the customer suffered a 3DS challenge!
4. **3RI (3DS Requestor Initiated) & Stored Credentials (COF/MIT):**
   - Check whether non-payment authentication or recurring/decoupled verification uses 3RI (where supported by Mastercard Identity Check / Visa Secure 2.2+) and whether initial CIT saves the **Network Transaction ID** for subsequent MIT charges.
5. **Selective vs. Blanket Triggering:**
   - Separate *where 3DS is legally mandated* (`[L2: Jurisdiction]`, e.g., EEA two-leg SCA) from *where 3DS is strategically applied for fraud/liability shift* (`[L3: Network]` + `[L4: Processor]` risk rules). Running mandatory 3DS challenge on low-risk U.S. domestic transactions typically depresses conversion without commensurate fraud reduction.

## Deliverable Shape

- Active 3DS version & network coverage matrix (Visa / Mastercard / Amex / JCB / Discover).
- Missing data elements suppressing frictionless rates (`path:L<n>`).
- Liability shift & cryptogram propagation gaps, plus specific conversion-safe improvement steps.
