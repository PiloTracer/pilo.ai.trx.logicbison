# TRX-06: ACH & Bank Transfer Operations (Nacha & Durbin)

**Layer:** `[L2: Jurisdiction]` · **Primary Source (Grade A):** [Nacha Operating Rules](https://www.nacha.org/rules) (plus U.S. Federal Reserve Regulation II / Durbin Amendment for debit routing).

U.S. ACH bank-to-bank payments (inbound debits and outbound direct deposits/payouts) offer dramatically lower unit cost than cards, but they carry **delayed settlement, revocable debit windows, strict Nacha compliance obligations, and distinct fraud patterns** compared to real-time card authorizations.

## Evaluation Lens

1. **Inbound ACH Debit Authorization & Retention:**
   - Verify clear, auditable customer debit authorization before originating `WEB` (internet-initiated consumer), `PPD`, or `CCD` (corporate) debits: explicit debit terms, amount/recurrence, bank account display (masked), timestamp, IP/audit metadata, and straightforward revocation handling.
2. **WEB Debit Account Validation (Nacha Mandate):**
   - Nacha requires commercially reasonable fraudulent transaction detection for `WEB` debits, explicitly including **account validation** prior to the first debit of a bank account number (e.g., instant bank-link OAuth/aggregator verification, account validation API, pre-note, or compliant micro-entries).
   - Flag any checkout accepting raw routing + account numbers and immediately initiating a `WEB` debit without prior account validation as a **`P1` High-Impact Improvement**.
3. **Return-Code Governance & Retry Discipline:**
   - Inspect how the system ingests and classifies ACH return codes:
     - **Unauthorized returns (`R05`, `R07`, `R10`, `R11`, `R29`):** Subject to strict Nacha unauthorized return rate thresholds. Must **immediately halt** further debits on that authorization and investigate root cause (fraud, unclear descriptor, broken cancellation).
     - **Administrative returns (`R02` closed, `R03` no account, `R04` invalid account):** Must permanently invalidate the stored bank token; retrying closed/invalid accounts inflates administrative return rates and risks ODFI penalties.
     - **Insufficient funds (`R01`, `R09`):** Eligible for limited Nacha-compliant re-initiation (verify exact current max re-initiation count and window in Nacha Operating Rules).
4. **Delayed Settlement & Fraud-Arbitrage Exposure:**
   - Unlike cards, ACH debits can appear "succeeded/pending" initially and return days later (`R01`/`R10`). Evaluate whether the system releases high-value digital goods, irrevocable credits, or **outbound payouts** before ACH settlement finality without risk holds/reserves.
5. **Outbound Direct Deposits & Payout Fraud Controls:**
   - Verify Nacha data-protection encryption for stored routing/account numbers, step-up verification on payee bank-account changes (preventing ATO/BEC hijacking), and credit-push fraud monitoring.
6. **U.S. Debit Card Routing Awareness (Durbin / Reg II):**
   - For U.S. card-not-present debit volume, check whether the processor supports dual-network PINless debit routing (e.g., STAR, NYCE, Pulse, Accel) to optimize cost and approval rates where applicable.

## Deliverable Shape

- Inbound debit (`WEB`/`PPD`/`CCD`) and outbound payout ACH posture assessment.
- Return-code handling gaps and settlement-timing risk exposures (`path:L<n>`).
- Concrete, non-disruptive ACH validation, retry-stopping, and payout-hold recommendations.
