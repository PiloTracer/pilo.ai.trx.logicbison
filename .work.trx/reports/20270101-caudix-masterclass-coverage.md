# Caudix Masterclass: Framework Coverage and Workbook Review

**Date:** 2027-01-01
**Source reviewed:** `references/Caudix_Payment_Processing_Masterclass_Progress.docx` (not modified)
**Needs:** none

## Result

Before this session the framework was strong for a merchant **using** a provider and weak for a company **being** one, which is Caudix's position. The gaps in Lessons 1–3 and the Lesson 4 preview are now covered, mainly by `docs/guides/PAYMENT_PROVIDER_GUIDE.md` ("Guide" below).

## Coverage

| Workbook topic | Before | Now |
|---|---|---|
| Participants and card flow (L1) | Partial: terms used, never explained | Guide §§ 1–2 |
| Authorisation, capture, clearing, settlement, reconciliation (L1) | Reconciliation strong; capture and hold rules missing | Guide § 4, `TRX-10` |
| Gateway vs. PSP vs. PayFac vs. acquirer (L2, Assignment A) | **Missing**: one passing mention | Guide § 1 |
| Transaction economics (L2) | **Missing** | Guide § 3 |
| Payment states (L3) | Partial: ordering only | Guide § 4, patterns 33–34 |
| Separate capture, unused holds (L3) | **Missing** | Guide § 4, patterns 33, 36 |
| API design, idempotency (L3) | Strong; key scope missing | Guide § 4, pattern 35 |
| Platform for 100 merchants (Assignment B) | **Missing** | Guide § 5 |
| Acquirers, issuers, networks, BINs (L4) | **Missing** | Guide § 2 |
| Interchange and network fees (L4) | Partial: country caps only | Guide § 3 |
| Costa Rica and cross-border partners (L4) | Strong on rules; partner questions missing | Guide § 6, `costa-rica-processors.md` |
| PCI, tokenisation, 3DS (stage 6) | Strong for merchants | Same, plus provider status in Guide § 5 |
| Fraud and disputes (stage 7) | Disputes strong; merchant risk missing | Guide §§ 3, 5. **Fraud-rule design is still thin** |
| Advanced engineering (stage 10) | Strong: `TRX-10`, `TRX-11`, 32 patterns | 38 patterns |

## Design notes on the workbook

The workbook is sound as an introduction. Its amounts are teaching examples, not official figures, so they are not reviewed here. These design points would cause trouble if built as written.

| # | Workbook says | Problem | Better |
|---|---|---|---|
| 1 | `Idempotency-Key: order-84721` | A second card after a decline would get the first decline back | One key per attempt |
| 2 | One list of states | A payment can be partly captured, partly refunded and disputed at once | Separate records; derive the status |
| 3 | `PENDING` and `FAILED` only | No state for "sent, no answer", the main cause of double charges | Add `unknown` and resolve it by lookup |
| 4 | The hold "is released according to issuer, processor and network rules" | Reads as automatic. Visa requires a reversal within 24 hours | Confirm the processor does it, or send it |
| 5 | Eight request-handling steps | No 3-D Secure or risk step. Costa Rica requires strong authentication for online payments on local cards | Guide § 4 |
| 6 | Architecture has six modules | No ledger, hosted card entry, merchant onboarding or access control | Guide § 5 |
| 7 | "PSP" as a commercial category | In Costa Rica it is a regulated status (RSP Art. 7) | Avoid the label until registered |

The workbook's main strategy, partnering with an authorised acquirer while building the gateway layer, is right. Two duties start on day one anyway: PCI as a service provider, and possible registration through the acquirer and with BCCR.

## Still open

| # | Item | Who can answer |
|---|---|---|
| 1 | Does a gateway fee billed separately count towards the 1.95% cap? | BCCR, in writing |
| 2 | Must a gateway serving three or fewer acquirers register? The 2025 regulation and 2024 norm differ | BCCR |
| 3 | May a PayFac hold reserves today? The source read is from 2021 | Acquirer or Visa |
| 4 | Mastercard's PayFac, retry and authorisation limits: its site refused downloads | Acquirer |
| 5 | Fraud-rule design, for the workbook's stage 7 | Future framework work |

## Assignments

Guide §§ 1 and 5 contain reference answers to Assignments A and B. Attempt them first, then compare. Their status in the workbook is unchanged.

## Next action

Next action: `@trx-advisory provider - review my Assignment A answer: <your answer>`.
