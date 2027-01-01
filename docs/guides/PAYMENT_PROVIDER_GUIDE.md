# Building and Running a Gateway, PSP or PayFac

**Status:** Guide. Checked 2027-01-01.
**Needs:** none. Works before any bank, licence or code exists.

The other guides help a merchant **use** a payment provider. This one is for a company that wants to **be** one. Used by `@trx-advisory provider`. Check marks (`Read`, `Extract`, `Manual`) are explained in `docs/sources/global-jurisdictions.md`. Amounts marked *illustrative* are arithmetic, not market prices.

Main sources, all `Read`:
- **[VR]** [Visa Core Rules and Visa Product and Service Rules, 24 Oct 2026](https://usa.visa.com/dam/VCOM/download/about-visa/visa-rules-public.pdf) `[L3: Network]`
- **[PFG]** [Visa Payment Facilitator and Marketplace Risk Guide, Apr 2021](https://usa.visa.com/content/dam/VCOM/regional/na/us/partner-with-us/documents/visa-payment-facilitator-and-marketplace-risk-guide.pdf) `[L3: Network]`. Older than [VR], which prevails
- **[RSTP]** [Costa Rica card regulation, edition 6](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistemas-tarjetas-de-pago.pdf) `[L2: Jurisdiction]`

Mastercard's rulebook refused automated download. Do not assume its limits equal Visa's; ask the acquirer.

## 1. Which role are you taking?

Two questions decide the role: **who signs the merchant**, and **who touches the money**.

| Role | Merchant's acceptance contract is with | Touches merchant funds | Carries merchant losses | Main burden |
|---|---|---|---|---|
| **Gateway** | The acquirer. The gateway has only a software contract | No | No, except its own errors and what its contract says | PCI as a service provider, uptime |
| **Referral partner / ISO** | The acquirer | No | Depends on the contract | Sales conduct, registration by the acquirer |
| **PSP** | Varies: "PSP" is a commercial label, not a card-network role | Varies | Varies | Find out which role it really holds |
| **PayFac** | The PayFac, sponsored by an acquirer | Usually | **Yes** | Underwriting, monitoring, payouts, reserves |
| **Marketplace** | The marketplace, which faces the buyer under its own brand | Yes | **Yes** | Seller checks, disputes, refunds |
| **Merchant of record** | Itself: it is the seller | Yes, its own sales | **Yes** | Tax, refunds, consumer law |
| **Acquirer** | Itself, as a network member | Yes | **Yes**, including its PayFacs' losses | Licence, capital, network membership |

One company can hold several roles. Answer licence, liability and accounting questions **per role**, never for "the company".

**In Costa Rica "PSP" is a legal term.** It means a national company affiliated to SINPE, registered with SUGEF and authorised by BCCR, which must keep 100% of third-party funds in its SINPE accounts at 18:00 every day (RSP Art. 7, in `global-jurisdictions.md`). Do not use the label in contracts or marketing without that status.

### What Visa requires of a PayFac `[L3: Network]`

| Topic | Rule | [VR] section |
|---|---|---|
| Registration | The acquirer registers the PayFac, and Visa confirms, **before** the first transaction | 5.3.1.3 |
| Identification | PayFac ID and sponsored-merchant ID in every authorisation; PayFac ID in clearing | 5.3.1.3 |
| Liability | The PayFac is financially liable for every sponsored-merchant transaction, dispute and credit. The acquirer is liable for the PayFac | 5.3.1.1, 5.3.1.2 |
| Large merchants | Above **USD 1 million** a year, the merchant also needs a direct agreement with the acquirer: before processing if new, within 2 years if existing. Exceptions include a 2-year relationship with reporting, and listed MCCs. Does not apply in Brazil or Chile | 5.3.1.4 |
| No chains | A PayFac may not contract another PayFac | 5.3.1.5 |
| Payouts | Pay the merchant promptly: total less refunds, disputes and agreed fees | 1.5.6.2 |
| Reserves | The 2021 guide says the **acquirer** must hold and control reserves, not the PayFac. Confirm the current position before designing a reserve balance | [PFG] 8.6 |
| Screening | Check each applicant against Visa's terminated-merchant service (VMSS) or an equivalent | [PFG] 7.7 |

Older Visa material still online gives USD 100,000 for the large-merchant limit. The current rulebook says USD 1 million.

**A plain gateway is not exempt.** Acquirers must register with Visa any third-party agent their merchants use before it provides services, separately per acquirer; in Latin America also per country ([VR] 1.9.8.7). Ask the acquirer whether your service counts.

### Recommended path

Start as a **gateway with orchestration**, where each merchant contracts directly with the acquirer and is paid by it. Move to PayFac only when onboarding speed or payout control is worth the losses and staff it brings.

Triggers to reconsider: merchants drop out during the acquirer's onboarding; the product needs split payouts; volume pays for a risk team; a sponsor acquirer has agreed in writing.

**Do not** route merchant money through your own account "just to start". That one shortcut can turn a software company into an unregistered payment institution and an undisclosed aggregator (`P0`, `[L2: Jurisdiction]` and `[L3: Network]`).

## 2. Acquirers, issuers and networks

| Party | Decides | Earns | Carries |
|---|---|---|---|
| **Issuer** | Approve or decline; holds on the cardholder's account | Interchange, interest | Credit risk; fraud where liability has shifted to it |
| **Network** | Routing, rules, dispute process, monitoring programmes | Network (scheme) fees from both sides | Operates the system; does not lend or hold merchant accounts |
| **Acquirer** | Which merchants to accept, pricing, reserves, payout timing | Its margin in the merchant fee | Merchant failure: if the merchant cannot pay a chargeback, the acquirer does |
| **Processor** | Nothing commercial: it moves messages for an issuer or an acquirer | Per-transaction fees | Errors and downtime |

- **Three-party networks.** A network may also be issuer and acquirer, as American Express traditionally is. The fee then has no separate interchange, and the contract may be separate too.
- **Issuer decline reasons are limited.** A merchant sees a code, not the issuer's reasoning.

### BINs (IINs)

- The issuer's identifier is the first **8** digits. Visa has assigned only 8-digit ones since April 2022, but 6-digit ones still exist, so support both ([Visa FAQ](https://usa.visa.com/dam/VCOM/global/partner-with-us/documents/visa.com-numerics-faq.pdf), 2020, `Read`).
- **Do not route on BIN digits alone.** Issuers may split products below the BIN. Use the account-range tables your acquirer or processor supplies, and refresh them.
- Visa treats BIN attributes (product, funding source, issuer, country) as proprietary. They may not be passed on without permission ([VR] 2.2.4.1). Check the licence of any BIN database you buy.
- A BIN is not proof of where the customer is, and network tokens have their own ranges. Use the attributes returned by the processor.
- Storing the first 8 and the last 4 digits together may no longer count as truncation. Ask a QSA. This framework displays the last 4 only.

## 3. Economics

```text
merchant fee  =  interchange (issuer)
              +  network fees (network)
              +  acquirer and processor costs
              +  provider margin
```

Interchange is paid between banks. The merchant pays the whole fee, not interchange directly.

| Pricing model | How it works | Watch for |
|---|---|---|
| Blended | One rate for everything | The provider loses money on expensive cards |
| Interchange++ | Interchange and network fees at cost, plus a stated markup | Needs per-transaction cost data |
| Subscription | Fixed monthly fee, costs passed through | Poor fit for tiny merchants |

### Interchange limits set by law `[L2: Jurisdiction]`

| Place | Limit | Check |
|---|---|---|
| Costa Rica | Interchange 1.00%. **Whole acquirer fee** 1.95% on local cards, 2.50% on foreign cards | Read, [RSTP] Arts. 44–47 |
| EU | 0.2% consumer debit, 0.3% consumer credit. Commercial cards are excluded. Acquirers must quote fees unblended unless the merchant asks otherwise in writing | Read, [Reg. 2015/751](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:32015R0751) Arts. 1, 3, 4, 9 |
| US | Regulated debit: 21 cents + 0.05%. Ask about the fraud adjustment, exempt small issuers, and pending changes | Read, [12 CFR 235.3](https://www.law.cornell.edu/cfr/text/12/235.3) |

Credit interchange without a legal limit is set by each network per country, card type, merchant category and data quality. Visa publishes its [US table](https://usa.visa.com/content/dam/VCOM/download/merchants/visa-usa-interchange-reimbursement-fees.pdf).

### Costa Rica: a 3% local card fee does not fit

The acquirer fee is defined as interchange + network cost + acquirer cost, and includes payments "directly related" to acquiring, minimum billing and access to transaction data among them. Only unrelated services such as invoicing, accounting or inventory stay outside ([RSTP] Arts. 2, 45).

*Illustrative*, per $100, with network cost $0.15 and acquiring and processing $0.65:

| | No cap, 3% fee | CR, local card | CR, foreign card |
|---|---|---|---|
| Merchant fee | $3.00 | **$1.95** maximum | **$2.50** maximum |
| Interchange | $1.70 | $1.00 (maximum) | $1.00 (maximum) |
| Network + acquiring | $0.80 | $0.80 | $0.80 |
| Left for the provider | **$0.50** | **$0.15** | **$0.70** |

On $1 million a month of local cards, that is $1,500 instead of $5,000.

- **Open question, worth a written answer from BCCR:** the cap covers what the *national acquirer* charges. Does a gateway fee billed separately by another company count towards it? Plan as if it does until BCCR answers.
- Revenue from unrelated services (invoicing, accounting, inventory, analytics) is the clearer way to grow margin. SINPE has its own rules.

### What a percentage hides

- **Fixed costs.** $0.10 per transaction is 0.1% of a $100 sale and 2% of a $5 sale. Model the merchant's real ticket sizes.
- **Losses.** At $0.50 margin per $100 sale, one unrecovered $100 chargeback consumes the margin of **200** sales.
- **Refunds.** Check the contract: fees are often not returned to you.
- **Gross or net settlement.** If the acquirer deducts fees before paying, the ledger must still record the gross sale and each fee.
- **Cash timing.** Paying merchants before the acquirer pays you is lending.

### Exposure to one merchant

```text
exposure  ≈  daily volume × (days until delivery + days until you could stop payouts)
           + refunds and chargebacks expected on past sales
           − reserve held
```

*Illustrative:* $2,000 a day, delivery after 30 days, 5 days to react: $70,000 before past sales. Annual plans, travel and event tickets create the largest exposures at the same volume. This is a planning heuristic, not a network formula.

## 4. Payment lifecycle

### Model money, not one status

A single status cannot describe a payment that was partly captured, partly refunded and then disputed. Keep separate records and **derive** the displayed status:

| Record | Holds |
|---|---|
| Payment | Merchant, order reference, amount, currency |
| Attempt | One try: route, 3DS result, processor reference, outcome. Many per payment |
| Authorisation | Amount, expiry, amount reversed |
| Capture, Refund, Dispute | Zero or more each, with its own amount and state |
| Ledger entry | Balanced and append-only |

Rules that must always hold: captured + reversed ≤ authorised (apart from permitted tips and similar); refunded ≤ captured; at most one successful attempt per payment; every settled amount matches a ledger entry.

Every external call also needs an **`unknown`** outcome, meaning "sent, no answer". It is not `failed`. Resolve it by asking the processor.

### Time limits to build in

| Event | Visa rule `[L3: Network]` | [VR] section |
|---|---|---|
| Online, customer present at checkout | Submit within 10 calendar days of authorisation; 30 with an extended-authorisation indicator | 5.7.3.5 |
| Merchant-initiated charge | 5 calendar days | 5.7.3.5 |
| Hotel, car hire, cruise, estimated amount | 30 calendar days | 5.7.3.5 |
| Top-up of an estimated authorisation | Does **not** extend the deadline | 5.7.3.5 |
| Final amount lower than authorised | **Reverse the difference within 24 hours** of completing the sale | 5.7.3.6 |
| Sale cancelled or abandoned | Reverse within 24 hours of cancellation, or of the authorisation expiring | 5.7.3.6 |
| Approval arrives after your timeout | Must be reversed. Do not time out a point-of-sale request in under 15 seconds (Europe excepted) | 7.3.4.2 |
| Several captures on one authorisation | Only for listed cases, mainly airlines, cruises and disclosed split shipments | 5.7.3.2 |
| Declined: "will never approve" codes (04, 07, 12, 14, 15, 41, 43, 46, 57, R0, R1, R3) | Never retry the same card | 7.3.6.3 |
| Any other decline | At most 20 attempts in 30 days | 7.3.6.3 |

- **Your processor may be stricter.** Stripe allows 7 days for online Visa payments ([docs](https://docs.stripe.com/payments/place-a-hold-on-a-payment-method.md)). Use the expiry it returns, not a constant.
- Costa Rica adds an outer limit of 30 calendar days from authorisation ([RSTP] Art. 16) `[L2: Jurisdiction]`. The shorter limit applies.
- Example: a hotel authorises $500 and captures $420. Someone must release the other $80. Find out whether the processor reverses it automatically; if not, send the reversal.

### Handling a payment request

1. Authenticate the merchant. Validate permissions, amount, currency and limits.
2. Insert the idempotency key under a unique constraint on **(merchant, endpoint, key)**, with a hash of the request. Same key and hash: return the stored result. Same key, different hash: error. Still in progress: say so.
3. In the same database transaction, save the payment and an attempt.
4. Run risk checks. Start 3-D Secure where the law or the risk decision needs it. In Costa Rica the issuer must strongly authenticate online payments on local cards ([RSTP] Arts. 14–15).
5. Call the processor with a key derived from the **attempt**.
6. Save the outcome: approved, declined, or `unknown`.
7. Write ledger entries and an outbox event in the same transaction as the state change.
8. Answer the merchant. A separate worker sends the webhook: signed, retried, with an event ID.
9. Sweep `unknown` and expiring records on a schedule. Reconcile daily against processor and bank.

**Do not use the order number as the idempotency key.** After a decline, the customer's second card would get the first decline back. Use one key per attempt, such as `order-84721-attempt-2`, and prevent double payment with the "one successful attempt" rule.

**Publish how long your keys last.** Stripe may remove API v1 keys after 24 hours ([docs](https://docs.stripe.com/api/idempotent_requests.md)); Adyen keeps them 7 to 14 days ([docs](https://docs.adyen.com/development-resources/api-idempotency)). Both `Read`. A late retry upstream can become a new charge, so look it up first.

## 5. First platform: 100 online merchants

**Size it honestly.** 100 merchants at 300 payments a month is 30,000 a month, about one every 86 seconds. Correctness and operations are the difficulty, not scale. Use **one deployable application with clear modules, one relational database and a worker queue**. Microservices would add failure modes without solving a problem you have.

| Module | Responsibility | Must not |
|---|---|---|
| Merchant API | Keys per merchant and mode, validation, rate limits | Trust a merchant ID in the request body |
| Hosted card fields | Card entry on a PCI-validated provider's page or frame | Let card numbers reach your servers |
| Payment engine | State, invariants, idempotency | Know any processor's field names |
| Processor adapter | Translate requests, codes and timeouts | Retry a charge without a key |
| Ledger | Balanced entries per merchant, currency and fee type | Update or delete entries |
| Webhooks | Verify incoming, sign outgoing, retry, replay | Deliver before the state is committed |
| Reconciliation | Match ledger, processor and bank daily; queue differences | Auto-correct without a trace |
| Merchant admin | Onboarding, users, refunds with limits, audit log | Share one login |

**Build order**

1. Sandbox with one processor: authorise, capture, cancel, refund, and a simulated timeout.
2. Ledger and daily reconciliation, **before** the first real merchant.
3. Webhooks, merchant panel, access control and audit log.
4. Three to five friendly merchants with low limits. Widen only after two clean weeks of reconciliation.
5. A second processor only when volume, coverage or outages justify it (`TRX-11`).

**PCI arrives early `[L1: Security]`.** A gateway is a *service provider*, not a merchant, even with hosted fields from someone else. SAQ A is a merchant form. Mastercard lists PayFacs above 300,000 Mastercard and Maestro transactions a year as Level 1, needing a yearly on-site report ([SDP programme](https://www.mastercard.com/us/en/business/cybersecurity-fraud-prevention/site-data-protection-pci.html), `Extract`), and other provider types may have no lower tier. The example above is 360,000 a year across all brands. Budget for a QSA in the first year and ask the acquirer which evidence it accepts.

**Measure from day one:** approval rate by route and issuer country, `unknown` outcomes older than 15 minutes, unreconciled amount and age, webhook delay, refund and dispute rate per merchant, margin per transaction after losses.

### Merchant onboarding

Check identity, beneficial owners and sanctions; the real website and product; the MCC; price and delivery time; expected volume and average ticket; processing history; and the bank account's owner. Then set limits, payout delay and a review date. Recheck when volume, ticket size or product changes. If merchants contract directly with the acquirer, it makes the final decision, but your own screening protects the relationship. Monitoring after onboarding: `FRAUD_RISK_PLAYBOOK.md` § 8.

## 6. Costa Rica and cross-border partners

1. **Register?** [RSTP] Art. 39 (Dec 2025) says card service providers operating in the market, domiciled or not, must register with BCCR as the complementary norm sets out. That [norm](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sistema-de-pagos/normas-sinpe/norma-complementaria-sistema-tarjetas-pago.pdf) (§ 5, Jul 2024) lists gateways only when they serve **more than three** national acquirers. Ask BCCR in writing which applies to you.
2. **PayFac is not a defined role** in [RSTP], which names issuer, acquirer, brand, processor and gateway. Ask the acquirer and local counsel how sub-merchants would be treated.
3. **Holding funds** leads to SUGEF registration and the PSP regime: `@trx-compliance-geo licensing`.
4. **Local or foreign acquirer?** A foreign one may be quicker to sign, but expect more declines on local cards, currency conversion, and questions about whether it may acquire for a Costa Rican merchant at all. Networks restrict where merchants can be signed. Never misstate a merchant's country to fit.
5. **Foreign sponsor for a PayFac:** the sponsored merchant must be in the territory that the acquirer's agreement allows.

Banks, gateways and SINPE: `docs/sources/costa-rica-processors.md`.

### Questions for an acquiring partner

| Area | Ask |
|---|---|
| Role | Will you register us, as what, with which brands? How long and at what cost? |
| Contract | Who signs the merchant? Who approves it, and how fast? Which MCCs and countries are excluded? |
| Pricing | Interchange, network and your own fee, itemised per transaction? Minimums? In Costa Rica: does our fee count towards the cap? |
| Money | Who pays the merchant, when, gross or net? Who holds reserves, how much, and when are they released? |
| Risk | Who pays when a merchant cannot? What dispute and fraud levels trigger action? |
| Technical | Sandbox, idempotency, status lookup, authorisation life, automatic release after partial capture, several captures, webhook signing? |
| Data | Daily settlement file format and fields? Raw decline codes? Card attributes? |
| Exit | Who owns the tokens? Can they be moved to another PCI-compliant provider, how soon, at what price? Notice period? |
| Compliance | Which PCI evidence, by when? What incident notice period? |

The answers on **exit** and **reserves** are the hardest to change after signing. Settle them first.

## 7. Common wrong beliefs

| Belief | Reality |
|---|---|
| "Approved means paid" | Approval is a hold. Money arrives after clearing and settlement, and can still be charged back |
| "We are only software, so PCI does not apply" | A gateway can affect card-data security, so it is a service provider |
| "Hosted fields mean SAQ A for us" | For your merchants, perhaps. Not for you |
| "PayFac means better margin" | It means more revenue **and** the losses |
| "The unused hold disappears by itself" | The rule is an active reversal within 24 hours |
| "A timeout is a failure" | It is unknown until checked |
| "The network sets the merchant's price" | The acquirer or provider does, within any legal cap |

## Disclaimer

Technical and operational guidance, not legal advice or a PCI assessment. Confirm registration, licensing and fee-cap questions with BCCR or local counsel, and PCI status with a QSA.

## Next action

Next action: `@trx-advisory provider - <your question>`.
