# Choosing and Building a Payment Method

**Status:** Guide. Checked 2027-01-01.
**Needs:** none. Works with no affiliation, contract or code yet.

Used by `@trx-processor-rails choose`. Pick the method, learn what can go wrong, and start building before a bank or gateway is signed. Check marks (`Read`, `Extract`, `Portal`, `Manual`) are explained in `docs/sources/global-jurisdictions.md`.

## 1. Which method fits

| You need to | Costa Rica | Elsewhere | Main risk |
|---|---|---|---|
| Sell online, one payment | Card on a hosted page, plus SINPE Móvil | Card, plus the main local transfer (Pix, SEPA Instant, UPI) | Card chargebacks |
| Charge a subscription | Tokenised card. Direct debit for larger or long-lived contracts | Card, SEPA Direct Debit, Pix Automático, UPI AutoPay, ACH | Failed renewals; debit refunds |
| Collect invoices from companies | SINPE transfer (PIN) with a reference, or direct debit | Bank transfer, SEPA B2B debit, ACH | Matching payments to invoices |
| Collect from many customers by batch | Direct debit (CDD) | SEPA, Bacs, ACH | Late returns and claims |
| Pay suppliers, staff or sellers | SINPE credits: PIN for speed, CCD for batches | Local credit transfer | Irrevocable: a wrong payee is a loss |
| Receive foreign currency from abroad | International wire (TCC) through a bank, or cards | Wire, local collection accounts | Fees, delay, missing reference |
| Reserve now, charge later | Card authorisation and capture | Same | Authorisation expires |
| Hold or split other people's money | A licensed provider's marketplace product | Same | Licensing: `@trx-compliance-geo licensing` |

## 2. Can the money come back?

| Type | Reversible by the payer? | So the code must |
|---|---|---|
| Card | Yes, for months, through chargebacks | Keep evidence; handle dispute events |
| Push transfer (SINPE Móvil, PIN, Pix, wire) | No, apart from fraud-return schemes such as Brazil's MED | Confirm the payee first; refund with a new payment |
| Direct debit | **Yes**, and often with no questions asked | Keep the mandate; treat "paid" as provisional; hold risky payouts |

## 3. Direct debits

### Costa Rica

Source: [RSP edition 24](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistema-pagos.pdf), Arts. 111–134 and 153–161, and the [CDD operating norm](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sistema-de-pagos/normas-sinpe/norma-complementaria-compensacion-debitos-directos.pdf). `[L2: Jurisdiction]`, `Read`.

| Question | DTR, real time | CDD, batch |
|---|---|---|
| Who can collect from customers? | A **company**, from people or companies. A natural person can only debit their own accounts | A **company**, from people or companies |
| When? | 24/7, answered at once | File by 18:30, rejections by 21:30, credited by 22:00 |
| Authorisation | Written or electronic, obtained before the debit, and provable | Same |
| Can it be claimed back? | Yes, 30 calendar days from settlement | Yes, same. Final only after that |
| Who decides? | The payer's bank must order the reversal within 24 hours of the claim | Same |

- **No defence step exists in the regulation.** SINPE checks only the reference, the deadline and that the money was not already returned. Any argument about the contract happens afterwards, outside SINPE.
- **The payer can cap the amount.** Banks must let them set a maximum, so a price rise can start failing.
- **Conflict to settle with the bank before choosing DTR.** The [2024 DTR norm](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sistema-de-pagos/normas-sinpe/norma-complementaria-debito-tiempo-real.pdf) says SINPE rejects debits between different owners. The regulation in force since December 2025 permits them for companies. The regulation is later and ranks higher, but the system may not have caught up. Ask: "Do you offer *DTR empresas* to collect from third parties today?"
- **Access** is through a bank or a SINPE participant. A merchant cannot connect directly.

### Other regions

| Region | Scheme | Notice and consent | Refund exposure | Source | Check |
|---|---|---|---|---|---|
| Mexico | Domiciliación | Bank-format mandate; the customer can cancel, effective within 3 banking days | Objection within 90 days of the statement. In the first 60, the bank refunds by the next banking day | [Circular 3/2012](https://www.banxico.org.mx/marco-normativo/normativa-emitida-por-el-banco-de-mexico/circular-3-2012/%7B4E0281A4-7AD8-1462-BC79-7F2925F3171D%7D.pdf) Arts. 66–68 | Read |
| Brazil | Pix Automático | Payer authorises in their bank app and may set a maximum; above it, nothing is scheduled | Retries over the next 7 days only if the authorisation allows them | [BCB FAQ](https://www.bcb.gov.br/content/estabilidadefinanceira/pix/pix-automatico-FAQ-participantes.pdf) | Read |
| Brazil | Pix Automático, disputes | Payer can cancel at any time | MED covers fraud and improper charges, within 80 days | [BCB user-experience manual](https://www.bcb.gov.br/content/estabilidadefinanceira/pix/Regulamento_Pix/IV_RequisitosMinimosparaExperienciadoUsuario.pdf) | Extract |
| EU / SEPA | SDD Core | Notice 14 calendar days before, unless agreed otherwise. Mandate lapses after 36 months unused | **8 weeks, no questions asked**; 13 months if unauthorised | [EPC rulebook 2025 v1.1](https://www.europeanpaymentscouncil.eu/sites/default/files/kb/file/2025-10/EPC016-06%202025%20SDD%20Core%20Rulebook%20version%201.1.pdf) § 4.3 | Read |
| EU / SEPA | SDD B2B | Business payers only | No refund of an authorised debit | [EPC overview](https://www.europeanpaymentscouncil.eu/what-we-do/sepa-direct-debit) | Extract |
| UK | Bacs Direct Debit | Normally 10 working days' notice of changes | Full, immediate refund for errors. The Guarantee states no time limit | [Direct Debit Guarantee](https://www.directdebit.co.uk/direct-debit-explained/direct-debit-guarantee/) | Read |
| India | E-mandates (cards, UPI) | Extra authentication at set-up, and above ₹15,000 per charge; notice at least 24 hours before | Ask the provider | [RBI framework, Apr 2026](https://rbidocs.rbi.org.in/rdocs/notification/PDFs/396MDD002E435ECA145509929FC3ACBCFD0E9.PDF) | Extract |
| US | ACH debit | Signed or authenticated consent, copy to the customer; stop-payment up to 3 business days before | Consumers must report within 60 days of the statement to avoid liability for later transfers | [12 CFR 1005.10](https://www.law.cornell.edu/cfr/text/12/1005.10), [1005.6](https://www.law.cornell.edu/cfr/text/12/1005.6); returns in `TRX-06` | Read |

### What to build, in any country

1. **Mandate record:** payer name and ID, account (encrypted, shown as last 4), amount or maximum, frequency, text accepted, time, IP or signature, channel, and status (`pending`, `active`, `revoked`, `expired`).
2. **Debit states:** `scheduled → submitted → accepted → credited → final`, plus `rejected` and `claimed_back`. Only `final` is safe money. Compute its date from the scheme's claim window.
3. **Ledger:** post a claim as a new entry that references the original debit. Never edit the old one.
4. **Notice** before every charge, with a longer one when the amount changes.
5. **Retries:** retry only for lack of funds, and within the scheme's limits. Stop for good on revoked, closed or unauthorised.
6. **Revocation** in one step, checked again just before submission.
7. **Exposure limit:** hold seller payouts and high-value delivery for new payers until the claim risk is acceptable.
8. **Alert** on the claim rate. A rising rate usually means unclear consent or an unrecognisable name on the statement.

## 4. Start building with no affiliation

1. **Write your own payment interface first:** `createPayment`, `getStatus`, `capture`, `cancel`, `refund`, `handleEvent`. Keep provider IDs and field names inside one adapter.
2. **Use one internal state machine** for every method: `created → pending → authorised → paid → final`, plus `failed`, `cancelled`, `refunded`, `disputed`. Transfers skip `authorised`.
3. **Save your order reference before calling the provider.** It is the only way to recover from a timeout.
4. **Build against a public sandbox.** In Costa Rica, ONVO and Tilopay publish full documentation: see `docs/sources/costa-rica-processors.md`. A bank gateway can replace the adapter later.
5. **Test these cases:** timeout after the charge succeeded; the same webhook twice; events out of order; a transfer for the wrong amount; a refund after a payout; a declined renewal; a debit claimed back on day 29.
6. **Ask for hosted card capture** in every quote, so card numbers never reach your servers.

## 5. Questions for any bank or gateway

1. Is there a sandbox, and which methods does it *not* simulate?
2. Are charge requests idempotent? If not, how do I look one up after a timeout?
3. Are webhooks signed and retried? For how long?
4. How long does an authorisation last, and when does a void become a refund?
5. Who owns the stored card tokens, and can I move them to another provider?
6. When am I paid, in which currency, and is there a reserve?
7. Who carries fraud losses with and without 3-D Secure?
8. For debits: who stores the mandate, what are the rejection codes, and how am I told about a claim?

## Next action

Next action: `@trx-processor-rails choose - <what you need to charge or pay, and where>`
