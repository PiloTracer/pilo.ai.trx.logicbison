# TRX-04: PSD2 / SCA Exemption Optimization

**Layer:** `[L2: Jurisdiction]` · **Primary Source (Grade A):** [EBA — PSD2 / Strong Customer Authentication (SCA)](https://www.eba.europa.eu/)

In the European Economic Area (EEA), Strong Customer Authentication under EBA PSD2 RTS is a statutory requirement — but blindly sending every European checkout through a 3DS challenge leaves significant conversion on the table. Optimal payment systems satisfy SCA **lawfully** while maximizing exemption and frictionless approval rates.

## Evaluation Lens

1. **Scope Accuracy (Two-Leg vs. One-Leg-Out):**
   - Verify whether SCA logic distinguishes EEA two-leg transactions (EEA issuer + EEA acquirer) from One-Leg-Out (OLO) transactions (e.g., U.S. card at EEA acquirer, or EEA card at U.S. acquirer), and Mail Order / Telephone Order (MOTO) flows where out-of-scope rules differ.
2. **Exemption Strategy Coverage:**
   - **Merchant-Initiated Transactions (MIT) & Fixed Recurring:** Are initial subscriptions/saved-card setups authenticated with SCA (`CIT` + credential-on-file agreement + stored Network Transaction ID) so renewals run cleanly out of scope without interrupting the customer?
   - **Transaction Risk Analysis (TRA):** Does the acquirer/PSP maintain qualifying low fraud rates to request TRA exemptions on eligible low-risk amounts? (Note: TRA eligibility depends on the PSP/acquirer's actual fraud rate — verify with processor under `[L4: Processor]`.)
   - **Low-Value Exemption:** Used cleanly for qualifying small payments, respecting that issuers track cumulative counts/amounts and may still request step-up.
   - **Corporate / Trusted Beneficiary Exemptions:** Leveraged where B2B virtual/corporate cards or repeat-customer whitelisting apply.
3. **Mandatory Soft-Decline Step-Up Fallback:**
   - Issuers always retain the legal right to refuse an exemption and return a **soft decline** (e.g., ISO 8583 / processor decline code indicating `authentication_required`).
   - Check whether the checkout code catches `authentication_required` soft declines and seamlessly initiates an EMV 3DS 2.2+ challenge (`[L3: Network]`) instead of displaying a generic "Card declined" error! Missing soft-decline fallback is one of the highest-impact `P1` conversion fixes in EEA payment systems.
4. **Dynamic Linking Verification:**
   - Confirm the amount and payee authenticated during SCA match the final captured amount (or handle variable/incremental amounts per PSD2 RTS tolerances and re-auth rules).

## Deliverable Shape

- Current EEA SCA scope & exemption utilization assessment.
- Exact code locations missing soft-decline fallback or MIT initial-auth tagging.
- Expected conversion recovery estimate (tagged `estimated` / `directional` until measured) and safe A/B or gradual rollout steps.
