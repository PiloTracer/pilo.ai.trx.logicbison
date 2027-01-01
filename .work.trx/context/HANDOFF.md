# HANDOFF — Payment Systems OS Session Bookmark

> **Date:** 2027-01-01
> **Status:** Closed. Fraud and risk playbook built; two questions deferred (`plans/UNKNOWNS.md`)
> **Needs:** none

## Current session

| Step | Status |
|------|--------|
| `trx-fix` opt-in code-fix skill added and registered | Done |
| Layer 2 standard: FATF black and grey list treatment separated | Done |
| Layer 1 standard: SAQ A r1 script criterion added | Done |
| `framework-verify.sh`: cohabitation check ignores only the prepended axioms block | Done |
| `docs/sources/global-jurisdictions.md` in priority order, with a Costa Rica section | Done. Only rows marked `Read` were checked in primary text |
| `docs/guides/PAYMENT_CODE_REMEDIATION.md` | Done |
| Card masking set to last 4 digits only (operator decision) | Done |
| `docs/guides/PAYMENT_METHOD_SELECTION.md` and the `choose` mode | Done |
| `docs/sources/costa-rica-processors.md`: BAC, Banco Nacional, PowerTranz, ONVO, Tilopay, SINPE | Done for BAC, ONVO, Tilopay and SINPE; Banco Nacional not read at source |
| Agent OS integration: orchestrated invocation contract, shared `sister-discovery.sh`, renamed-folder support | Done, pushed in `f2e4535` |
| `docs/guides/PAYMENT_ANALYSIS_METHOD.md` and fix patterns 19–32, tried on ten open-source payment projects | Done |
| Caudix masterclass checked against the framework: `reports/20270101-caudix-masterclass-coverage.md` | Done |
| `docs/guides/PAYMENT_PROVIDER_GUIDE.md`, `@trx-advisory provider`, fix patterns 33–38 | Done |
| `docs/guides/FRAUD_RISK_PLAYBOOK.md`, `@trx-dispute-ops fraud`, fix patterns 39–46 | Done; not yet tried on a real project |

## Pending evaluations & follow-ups

| # | Evaluation / Follow-up | Priority |
|---|------------------------|----------|
| 1 | Operator is requesting documents: get Banco Nacional's e-commerce technical questionnaire, gateway name and API guide; its site refuses automated fetches | P1 |
| 2 | Costa Rica: open the official text of Ley 10961 with its CONASSIF rules, and the Hacienda e-invoicing 4.4 annex | P1 |
| 3 | Peru, Chile (Central Bank), Guatemala and Paraguay sites refuse automated fetches; open them in a browser | P2 |
| 4 | Get the official PowerTranz guide, and BAC's written answer on direct-debit reversals | P1 |
| 5 | Ask BCCR: does a separate gateway fee count towards the 1.95% cap, and must a gateway with three or fewer acquirers register? | P2 |
| 6 | Get Mastercard's PayFac, retry and authorisation limits from an acquirer; its site refuses automated fetches | P2 |
| 7 | Get Mastercard's GMAP terms (reported for 1 Apr 2027) from an acquirer; only grade C sources so far. Deferred by operator 2027-01-01 (`UNKNOWNS.md` 1) | P1 |
| 8 | Ask counsel or BCCR how RSTP Art. 36 (no refusal by amount, product or device type) applies to fraud rules. Deferred by operator 2027-01-01 (`UNKNOWNS.md` 2) | P2 |

## Key advisory observations (locked)

| # | Observation | Layer |
|---|-------------|-------|
| 1 | FATF does not call for EDD on grey-listed jurisdictions | L2 |
| 2 | Costa Rica: merchants may not ask for card data in order to view or capture it, so hosted capture is the safe design | L2 |
| 3 | The operator has no affiliation yet. Advice must work without one and cover every method, direct debits included | L4 |
| 4 | Main card banks in Costa Rica: BAC and Banco Nacional. Most banks support SINPE, wires and transfers | L4 |
| 5 | The 2024 DTR norm and the 2025 regulation disagree on debiting third parties; confirm with the bank | L2 |
| 6 | Amounts in the Caudix workbook are teaching examples. Use the workbook to test the framework's understanding and skills, not its figures | OPS |

## Next action

Review the fraud playbook, then try `@trx-dispute-ops fraud` in a client project.

In this repository: add the Banco Nacional and PowerTranz documents to `docs/sources/costa-rica-processors.md` when they arrive.

Evaluation skills run inside client projects, not here. Connect one with `bash scripts/trx-deploy-basic.sh <client-path>`, then run the skill there.
