# Costa Rica Processors & Bank Rails

**Status:** Living catalog. Checked 2027-01-01.
**Needs:** nothing to start. Banco Nacional's and PowerTranz's technical guides will fill the gaps marked below.

Contract and integration facts for Costa Rica's main card banks, **BAC** and **Banco Nacional (BN)**, for SINPE, and for the local gateways **ONVO** and **Tilopay**. No affiliation is assumed. Rows are `[L4: Processor]` unless tagged. Legal rules are in `global-jurisdictions.md` § Costa Rica, which also explains the check marks. The merchant's own signed contract prevails over anything here.

## BAC: cards

Sources: [A] [E-commerce terms F-CRI-0006171 V5](https://www.baccredomatic.com/sites/default/files/2024-07/cr_carga_de_terminos_condiciones_e-commerce.PDF) · [B] [Other-platforms contract F-CRI-0000642 V4](https://www.baccredomatic.com/sites/default/files/2023-03/f-cri-0000642-procesamiento_de_comercio_electronico_otras_plataformas-v4.pdf) · [C] [Digital sales page](https://www.baccredomatic.com/es-cr/pymes/ventas-digitales)

| Topic | What it says | Code consequence | Check |
|---|---|---|---|
| Gateways | [A] names Cardinal Commerce, First Atlantic Commerce (PowerTranz) and Lyra with 3-D Secure. [B] covers Worldpay, ePayments, FAC, dLocal, Novae, EBANX and Lyra. [C] also lists Cybersource | Find out which gateway the merchant's affiliation uses before reading any API guide | Read [A] [B]; Extract [C] |
| 3-D Secure | Covers Visa, Mastercard and American Express; not Diners, Discover or JCB, nor Visa corporate cards issued in the US and Costa Rica. Not available on PayCom. The merchant carries fraud chargebacks when 3DS is not used or authentication fails | Record the 3DS result and ECI per payment. Make "charge without authentication" an explicit decision, never a silent fallback | Read [A] |
| Authorisation life | [A]: 5 calendar days. [B]: 30 calendar days. Late captures go into a 120-day review at the merchant's risk | Store the limit per affiliation; alert on uncaptured authorisations well before it | Read |
| Void and refund | Void only before batch close; refund, full or partial, only after close. Same card, same currency, never cash | Choose void or refund from the batch state, not from the payment's age | Read [A] |
| Charge timing | Do not submit a charge before the product is sent or the service provided | Authorise at checkout, capture on fulfilment | Read [A] [B] |
| Default limits | USD 2,000 per transaction and USD 10,000 a month, unless BAC approves more; ask at least 3 business days ahead | Watch the monthly total; map the decline to a clear message | Read [A] |
| Splitting a sale | Prohibited | Never split to pass a limit or an authentication threshold | Read [A] |
| Card data | The merchant may not store card data, expiry dates or CVV | Keep only the gateway token, brand and last 4 digits | Read [A] |
| PCI | BAC does not require certification below one million transactions a year, unless there is proven fraud | A bank's certification rule does not remove PCI DSS duties (`[L1: Security]`); confirm the SAQ in writing | Read [A] |
| Site | HTTPS with TLS 1.2 or later; return, delivery, cancellation, privacy and security policies, with acceptance at checkout | Include these in the release checklist | Read [A] |
| Dispute papers | Keep transaction records at least 18 months; answer BAC's request within 3 business days or absorb the claim | Keep order, delivery and 3DS evidence retrievable by payment ID for at least 18 months | Read [A] [B] |
| Reconciliation | 7 calendar days from batch close to claim a difference | Reconcile daily | Read [A] [B] |

## PowerTranz (First Atlantic Commerce) gateway

The official guide is behind a login ([portal](https://developer.powertranz.com/), [access request](https://powertranz.com/developers)). The facts below come from two unofficial open-source integrations, [a PHP SDK](https://github.com/ylynfatt/powertranz-php-sdk) and [a WooCommerce plugin](https://github.com/soydiazweb/powertranz-woocommerce). All are `Extract`, Grade C: confirm each against the official guide.

- **Two-step payment.** The browser callback carries only the 3DS result. No money moves until the server sends the `SpiToken`, within about five minutes.
- **Callback.** Arrives form-encoded with JSON nested in `Response`, and is reportedly not signed. Never fulfil on it: match your stored order and amount, then rely on the server-side payment response.
- **Hosted page** keeps card entry in the gateway's frame, which fits Costa Rica's ban on merchants capturing card data.
- **Tokens** come from the risk-management call, not from a sale.
- **BAC instalments** reportedly use separate credentials per plan. Capture, void and refund must use the same credentials as the original sale, so store which ones were used.

## Banco Nacional: cards

BN's site did not answer automated requests, so nothing here was read at source.

| Topic | Source | What to check | Check |
|---|---|---|---|
| BN Comercio Electrónico | https://www.bncr.fi.cr/pymes/tarjetas-y-medios-de-pago-pymes/cobros-pymes/ecommerce-comercio-electronico-pymes | 3-D Secure with Visa and Mastercard. Ask about American Express | Extract |
| Technical questionnaire, affiliation requirements | https://www.bncr.fi.cr/requisitos-de-servicios | PDFs to download by hand before design starts | Manual |
| Recurring charges | https://www.bncr.fi.cr/comercios-afiliados/cargos-recurrentes | Token handling and customer contract | Manual |
| Gateway vendor | Third-party sites disagree: Alignet VPOS2, or Evertec PlacetoPay | Ask BN which one applies and for its current guide | Unknown |

**If the merchant chooses Cybersource:** webhooks carry a `v-c-signature` header with timestamp, key ID and signature ([guide](https://developer.cybersource.com/docs/cybs/en-us/webhooks/implementation/all/rest/webhooks.md), `Read`).

**Ask BN:** gateway and API version; sandbox access; who stores tokens and whether they can be moved; authorisation life; void and refund windows; callback signing; 3DS brands; settlement file format and timing; default limits; dispute deadlines.

## SINPE and bank transfers

Rules: [BCCR Reglamento del Sistema de Pagos](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistema-pagos.pdf) (RSP), `[L2: Jurisdiction]`, all `Read`. A business that is not a SINPE participant reaches these services through its bank or a PSP.

| Service | Use | Speed | Can it come back? |
|---|---|---|---|
| SINPE Móvil (Arts. 86–104) | Pay by phone number | Real time, 24/7 | Irrevocable once sent; refund with a new payment |
| PIN, Pagos Inmediatos (Arts. 81–85) | Credit to an IBAN | Real time, 24/7; can look up the account holder's name and ID first | Irrevocable once sent; the receiving bank may reject it |
| CCD, direct credits (Arts. 150–152) | Payroll, suppliers, batch payouts | Batch; credited by 22:00 the same day | Rejected items return within the cycle |
| DTR, real-time debit (Arts. 111–121) | Company pulls from an account with prior authorisation | Real time | **Yes.** Claims within 30 calendar days of settlement. The only exception is a person debiting their own account with a certified digital signature. Third-party collection may not be live at every bank: see the guide below |
| CDD, direct debits (Arts. 153–161) | Company collects from many customers | Batch; credited by 22:00 | **Yes.** Claims within 30 calendar days of settlement (Art. 128); final only after that |
| TCC (Arts. 105–110) | International wires in foreign currency | Business days | Irrevocable once sent; PSPs and exchange houses excluded |

**BAC collections and payments** ([contract F-CRI-0000805 V7](https://www.baccredomatic.com/sites/default/files/2026-01/cr_contrato_pagos_cobros_elec_en_linea_ene_2026.pdf), `Read`):
- Payment files before 17:45 reach other banks the same business day, by 22:00.
- Collection files go in two business days before the charge date, before 17:45.
- Each customer's debit authorisation (ADA) is sent first. With no rejection in 5 business days it counts as accepted; collect from the sixth.
- A rejected item still costs the commission.
- The contract says BAC's collection service runs "without reversal" (*sin cobro revertido*), while RSP Art. 154 says direct debits may be reversed. Ask BAC in writing which applies, and treat debits as reversible until then.

Direct-debit design, mandates and the other countries' schemes: [`PAYMENT_METHOD_SELECTION.md`](../guides/PAYMENT_METHOD_SELECTION.md) § 3.

**Programmatic access:** no public API was found for BAC or BN accounts. Use ONVO or Tilopay (below).

## Gateways with public documentation

Both are Costa Rican, document cards and SINPE, and can be built against before signing with a bank. Everything here is `Read` in their own documentation; fees and approval terms were not checked. Confirm their SUGEF and BCCR status before they hold funds.

| Topic | [ONVO](https://docs.onvopay.com/) | [Tilopay](https://tilopay.com/developers) |
|---|---|---|
| Test mode | Separate keys: `onvo_test_`, `onvo_live_`. Simulates SINPE | **Same host and credentials as production**; the mode is switched in the account. SINPE, saved cards and subscriptions cannot be tested |
| Repeat-safe requests | `Idempotency-Key` documented for recurring schedules only. Creating a subscription is **not** idempotent: list the customer's subscriptions before retrying | Card API is **not** idempotent. After a timeout, call `consult` with the original `orderNumber`; never retry blindly. The order number is unique for ever |
| Success check | Payment status `succeeded` | Read the body: HTTP 200 can carry a decline. Approved is `code` = `1` (`response` = `1` for saved cards) |
| Webhooks | Signed with HMAC-SHA256 over the raw body, 300-second tolerance, 72 hours of retries, answer within 10 seconds, duplicates and disorder expected. The older format uses a shared secret and other event names (`payment-intent.succeeded` vs. `payment_intent.succeeded`) | Purchases: one attempt, no retry. The `OrderHash` algorithm is only given on request. Confirm with `consult` before delivering |
| SINPE Móvil | Matches payer ID **and** exact amount. Otherwise the transfer is refused before the money leaves. ID format includes the hyphens. Colones only | Customer types a code in the description; matched to orders from the last 25 minutes |
| SINPE PIN (IBAN) | On request; real-time transfers only, not scheduled ones | Through the separate Banking API (restricted access), which supports `Idempotency-Key` on payments |
| Capture and refund | Manual capture through the API only, not Checkout or SDK. Partial capture releases the rest | Capture ideally within 7 days. Reverse before capture, refund after. Success is `ReasonCode` `1101` |
| Renewals | Checked every 3 hours; a failed renewal retries about a day later; a failed **first** charge is not retried | Plans and saved-card charges; validate in production with real cards |
| Payouts | Batches of 1–100, one currency; a `completed` batch can contain failed items; no reversal | Banking API payments |
| Direct debit collection | None documented | None documented |

**Which to start with:** ONVO has the safer developer experience, with separate test keys, signed and retried webhooks, and SINPE simulation. Tilopay covers more platforms and countries, but needs more defensive code. Neither replaces a bank for direct debits.

## Design rules for this stack

1. Never accept a SINPE Móvil screenshot or SMS as proof. Confirm against the bank movement or a PSP webhook, and store the SINPE reference under a unique constraint.
2. Do not match SINPE Móvil payments by phone number and amount alone. Ask for an order code in the description and queue the unmatched ones.
3. After a timeout on a transfer, query before resending. It cannot be recalled.
4. Validate the IBAN, and use the name lookup where the bank offers it, before a first payout.
5. Hold goods or payouts funded by DTR or CDD in proportion to the 30-day claim risk.
6. Keep gateway, affiliation, currency, credentials and batch on each card payment. BAC and BN differ, and refunds must go back the same way.
7. Put cut-off times, limits and authorisation life in dated configuration per bank.

## Next action

Next action: `@trx-processor-rails choose - <need>`, or `evaluate` once payment code exists.
