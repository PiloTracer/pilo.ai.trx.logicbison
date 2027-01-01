# TRX-05: Sanctions & High-Risk Jurisdiction Screening

**Layer:** `[L2: Jurisdiction]` · **Primary Sources (Grade A):**
- [OFAC Sanctions Programs (U.S. Treasury)](https://ofac.treasury.gov/)
- [FATF Black & Grey Lists](https://www.fatf-gafi.org/en/countries/black-and-grey-lists.html)

Sanctions compliance (OFAC) and high-risk AML/KYC geographic controls (FATF) are **statutory and regulatory obligations**, not optional processor features. A frequent blind spot is assuming "our card processor handles sanctions," especially when running marketplaces, B2B invoicing, multi-rail payouts, or cross-border disbursements.

## Evaluation Lens

1. **Both Directions of Money Flow (Inbound AND Outbound):**
   - Inspect **inbound** payment flows (payer country, billing country, shipping/service destination, IP geolocation, entity name) AND **outbound** payout flows (payee/seller onboarding, beneficial owners, payout bank country/BIC/SWIFT/IBAN, intermediary accounts).
   - Outbound disbursements to sellers, contractors, or creators carry elevated sanctions/AML exposure when platforms collect KYC themselves or disburse via multiple rails (Stripe Connect, PayPal Payouts, ACH/wires).
2. **OFAC Screening Architecture:**
   - Verify whether screening covers both **jurisdiction/region programs** (comprehensive embargoes & sanctioned sub-regions) and **named entities/individuals** (SDN & consolidated lists).
   - Check for **stale hardcoded country lists** in application code — sanctions programs evolve continuously. Recommend data-driven screening (via specialized compliance provider or processor KYC/sanctions engine) backed by live list refreshes from https://ofac.treasury.gov/.
   - Evaluate hit-handling workflow: deterministic fuzzy-matching tuning, human compliance escalation queue, audit trail retention, and safe handling of false positives without exposing screening logic to bad actors.
3. **FATF Black & Grey List Risk Tiering (AML / KYC / EDD):**
   - Distinguish **Black List** (High-Risk Jurisdictions subject to a Call for Action — stringent countermeasures / enhanced due diligence) from **Grey List** (Jurisdictions under Increased Monitoring — factor into risk analysis). FATF does **not** call for EDD on grey-listed jurisdictions and does not envisage de-risking; it calls for a risk-based approach. EDD there should follow from the customer's own risk or from a specific local law, not from the listing alone.
   - Because FATF updates its lists three times per year (Feb/Jun/Oct plenaries), check how the system ingests updates from https://www.fatf-gafi.org/en/countries/black-and-grey-lists.html and applies risk-based KYC/EDD triggers rather than static code constants.
4. **Processor Responsibility Boundary (Avoid Layer Conflation):**
   - Clarify what the processor (`[L4: Processor]`, e.g., Stripe Connect Express/Standard or Adyen Balance Platform) screens vs. what the platform itself remains legally responsible for screening (`[L2: Jurisdiction]`).

## Deliverable Shape

- Inbound vs. outbound screening coverage map across onboarding, checkout, and payout surfaces.
- Hardcoded/stale list findings (`path:L<n>`) and missing EDD triggers, plus any blanket grey-list blocking or EDD that no law or risk assessment supports.
- Prioritized screening architecture improvements + explicit recommendation to validate formal sanctions/AML program scope with qualified legal/compliance counsel.
