# Fraud and Risk Playbook

**Status:** Guide. Checked 2027-01-01.
**Needs:** none. Works with any provider, or before one is chosen.

How to design, test and run fraud controls, for a merchant and for a company that serves merchants. Used by `@trx-dispute-ops fraud`. Check marks (`Read`, `Extract`) are explained in `docs/sources/global-jurisdictions.md`. Amounts marked *illustrative* are arithmetic, and starting limits marked *heuristic* must be replaced by your own data.

Main sources:
- **[VR]** [Visa Core Rules and Visa Product and Service Rules, 24 Oct 2026](https://usa.visa.com/dam/VCOM/download/about-visa/visa-rules-public.pdf) `[L3: Network]`, `Read`, A
- **[VAMP]** [Visa Acquirer Monitoring Program fact sheet, 2025](https://corporate.visa.com/content/dam/VCOM/corporate/visa-perspectives/security-and-trust/documents/visa-acquirer-monitoring-program-fact-sheet-2025.pdf) `[L3: Network]`, `Read`, A
- **[PFG]** [Visa Payment Facilitator and Marketplace Risk Guide, Apr 2021](https://usa.visa.com/content/dam/VCOM/regional/na/us/partner-with-us/documents/visa-payment-facilitator-and-marketplace-risk-guide.pdf) `[L3: Network]`, `Read`, A. Older than [VR], which prevails
- **[RSTP]** [Costa Rica card regulation, edition 6](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistemas-tarjetas-de-pago.pdf) `[L2: Jurisdiction]`, `Read`, A
- **[STR]** Stripe docs: [card testing](https://docs.stripe.com/disputes/prevention/card-testing), [rules](https://docs.stripe.com/radar/rules), [rule reference](https://docs.stripe.com/radar/rules/reference), [monitoring programmes](https://docs.stripe.com/disputes/monitoring-programs) `[L4: Processor]`, `Read`, A

## 1. Start here

1. **Name the fraud before choosing a tool** (§ 2). Most controls stop one type and do nothing for the others.
2. **Two limits apply at once:** money lost (§ 3) and the card networks' ratios (§ 7). Cheap digital goods can be profitable and still breach a ratio.
3. **Launch with the small set in § 5.** Add a rule only when your own data shows a pattern.
4. **Every rule starts in shadow mode** and has an owner, a reason and a review date (§ 6).
5. **Serving merchants?** You also need to watch the merchants themselves (§ 8).

## 2. Which fraud is it?

| Type | What it looks like | Controls that work | Controls that do not |
|---|---|---|---|
| **Stolen card** | New customer, high resale value, mismatched details, rush delivery | 3-D Secure, risk score, delivery checks, manual review | Card security code alone: it is stolen with the card |
| **Card testing** (enumeration) | Burst of small or zero amounts, many cards, high decline rate; sometimes "low and slow" on one BIN ([PFG] 4.6) | Bot challenge checked on the server, limits on **attempts**, login before saving a card, one generic decline message | Blocking one IP address; 3-D Secure alone, since testers also read its responses ([STR]) |
| **Account takeover** | Old account, new device, then changed email, address or payout account | Step-up on sensitive changes, notice to the old contact, delay on first use | Card checks: the stored card is genuine |
| **First-party** ("friendly") | Real customer denies a real purchase | Clear statement name, receipts, easy refunds, matching history (§ 7) | Blocking rules at checkout; the buyer looks normal |
| **Refund abuse** | Refunds without a sale, to another card, or repeated "not received" claims | Refund only to the original payment, limits per employee and customer | Anything at checkout |
| **Promotion abuse** | Many accounts, one device or card | One reward per card fingerprint, device and verified phone; pay rewards late | Email uniqueness |
| **Payout fraud** | Changed bank details, or sale and payout on the same day | Hold after a change, second approver, payout after settlement | Card checks |
| **Deceived payer** (scam) | The real customer sends a real transfer to a criminal | Payee name check, warnings, limits for new payees, fast contact with the bank | Strong authentication: the customer passes it |
| **False proof of payment** | Screenshot of a SINPE or bank transfer | Release goods only after your own bank or provider confirms the credit | Inspecting the image |
| **Dishonest merchant** | § 8 | § 8 | Buyer-side rules |

Bank pushes such as SINPE Móvil credits are final, so there is no dispute process to fall back on: all control comes before sending or releasing (`docs/sources/global-jurisdictions.md`, SINPE finality).

## 3. What should a rule cost?

A block is right only when fraud is likely enough to pay for the good customers it refuses.

```text
block when   P(fraud)  >  M / (M + L)

M = what you lose by refusing a good order   (margin, plus future business)
L = what you lose by accepting a bad one     (goods, dispute fee, handling)
```

*Illustrative*, $100 sale, $15 dispute fee, no future value counted:

| Seller | M | L | Block above |
|---|---|---|---|
| Physical goods costing $70 | $30 | $85 | **26%** |
| Digital goods costing $5 | $95 | $20 | **83%** |
| Provider earning $0.50 and carrying the $100 loss | $0.50 | $100 | **0.5%** |

What follows:

- **Merchant and provider want different rules for the same payment.** Agree who decides and who pays, in the contract.
- **On loss alone, a digital seller should accept almost everything.** The network ratio is what stops it, so set its threshold from § 7.
- **Between "accept" and "block" there are cheaper answers:** 3-D Secure, a delay, a lower limit, a review.
- Count refused good customers. Nobody complains about them in your reports, so estimate them: let a small random share of would-be blocks through at low amounts and see how many turn out good.

## 4. Where each control belongs

| Moment | Known by then | Do here | Note |
|---|---|---|---|
| Sign-up, login | Device, IP, account history | Bot and credential-stuffing limits | |
| **Card saved** | Card attributes, no amount | Same limits as a payment | Testers prefer this step: the cardholder often sees nothing ([STR]) |
| Checkout, before authorisation | Order, basket, velocity, score | Block, or ask for 3-D Secure | Cheapest place to refuse: no authorisation is sent |
| After authorisation, before capture | Issuer answer, security-code and address result | Review, or cancel | Cancelling means **reversing** the hold within 24 hours ([VR] 5.7.3.6). Issuers must report fraud on captured payments, even refunded ones, but need not on a reversed authorisation ([STR]) |
| Before delivery or access | All of the above | Hold high-risk orders | The last cheap moment |
| Fraud report from the issuer | A named bad payment | Stop delivery, block the card, device and account; consider a refund | § 7 |
| Payout | Sales, refunds, disputes | Delay, reserve, second approval | § 8 |

**Decide in advance what happens when the risk service does not answer.** Use a short timeout and a written default per flow: for example, accept small orders from known customers, ask for 3-D Secure on the rest, and hold all payouts. Log every defaulted decision and alert on the rate. Silent "accept" is how an outage becomes an attack.

### 3-D Secure: what it does and does not do

- **It moves the loss, if the data travels.** A Visa fraud dispute (10.4) is invalid when the payment was authenticated (ECI 5) or attempted (ECI 6, with exceptions) **and** the CAVV was in the authorisation ([VR] 11.8.5.3). Lose the CAVV in your code and you lose the protection.
- **Listed exceptions:** certain US domestic categories such as crypto, gambling and wire transfers keep the dispute right whatever the ECI ([VR] 11.8.5.2).
- **It does not clean your ratio.** Visa's fact sheet lists only two exclusions, pre-dispute resolution and Compelling Evidence 3.0; authentication is not one ([VAMP]). Mastercard counts a chargeback regardless of liability shift ([STR]).
- **It does not cover** "not received" or "not as described".
- Do not force a challenge on everyone outside places where the law requires it. Use the score.

### Rules the networks and the law already impose

| Rule | Source |
|---|---|
| An online merchant must set a daily limit per cardholder, never above **25 transactions a day**, after which it verifies again that the cardholder agrees | [VR] 10.4.4.2 `[L3: Network]` |
| After a fraud dispute, try to withdraw the goods or service and prevent a repeat. After an account takeover, re-authenticate before the next authorisation | [VR] 10.4.4.3 `[L3: Network]` |
| Approved although the security code did not match: a Visa fraud dispute on it is invalid. It is still a strong fraud sign, and a fraud report can still count | [VR] 11.8.5.3 `[L3: Network]` |
| Costa Rica: issuers must strongly authenticate every online payment on a local card. Recurring charges on a tokenised credential are exempt, so **your** controls carry more weight there | [RSTP] Art. 15 `[L2: Jurisdiction]` |
| Costa Rica: merchants and providers must accept payments **without discriminating by amount, product or type of payment device**. A rule such as "no prepaid cards" or "no payments under ₡5,000" may conflict. Base refusals on evidence of fraud, and ask counsel | [RSTP] Art. 36 `[L2: Jurisdiction]` |
| Costa Rica: the merchant may have to bear the loss if it splits a sale to avoid authentication, uses non-compliant online acquiring, or its staff allowed the fraud | [RSTP] Art. 27 `[L2: Jurisdiction]` |
| EU and EEA: a provider that skips authentication because of low risk must keep its fraud rate at or below 0.13% (up to €100), 0.06% (€250) or 0.01% (€500) for cards, with real-time scoring and a yearly audit | [RTS 2018/389](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:32018R0389) Arts. 3, 18, Annex `[L2: Jurisdiction]`, `Read`, A |
| US: non-consumer ACH originators and providers need risk-based fraud monitoring | `docs/sources/global-jurisdictions.md`, Nacha phase 2 `[L2: Jurisdiction]` |

Costa Rican law also says that use of the security code cannot be held against the customer in a claim ([RSTP] Art. 25). Do not build a dispute defence on it.

## 5. First rule set

Use the provider's own fraud tool first: it sees other merchants' data and you do not. Add these. Limits are *heuristic* starting points for a small shop; set yours just above what 99% of good customers do.

| # | Rule | Start at | Action | Aimed at |
|---|---|---|---|---|
| 1 | Payment or card-save **attempts** per IP, device and account | 5 in 10 minutes | Bot challenge, then refuse for 1 hour | Testing |
| 2 | **Different cards** per account or device | 3 in 24 hours | Refuse new cards, allow saved ones | Testing, stolen cards |
| 3 | Different accounts per card fingerprint or device | 3 in 7 days | Review | Stolen cards, promotions |
| 4 | Share of declines across the whole shop | 3 times the usual hourly rate, minimum 50 attempts | Alert a person; challenge everyone | Testing, low and slow |
| 5 | Attempts sharing one BIN | 5 times usual for that BIN | Challenge | Testing |
| 6 | First order above your 95th-percentile amount | Your data | Request 3-D Secure | Stolen cards |
| 7 | Security code does not match | Every time | Refuse, unless the score is low | Stolen cards |
| 8 | Email, phone or password changed, then a purchase or payout | 24 hours | Step-up; hold payouts | Takeover |
| 9 | Payments per cardholder per day | Your data, **never above 25** | Verify again | Visa rule |
| 10 | Refund not linked to a sale, above the sale, or to another card | Every time | Refuse | Refund abuse |
| 11 | Card, device or account with a fraud report | Every time | Block, and check linked orders | Repeat fraud |
| 12 | Known good: 3 or more undisputed orders older than 120 days, same device | Every time | Skip rules 3 and 6, never 1, 2 or 8 | Fewer false refusals |

**Do not** block whole countries, free email domains, or any single signal on its own. They refuse many good customers and criminals avoid them easily. Sanctions blocks are different: they are law, not fraud scoring, and belong to `@trx-compliance-geo sanctions`.

### Counting correctly

Most velocity rules fail in the code, not in the idea:

- Count **attempts**, including refused and failed ones. Counting only successes hides card testing.
- Increment and check in **one atomic step**. Read-then-write lets 50 parallel requests through.
- Take the IP from your own proxy, not from a header the client can write.
- Use the provider's card **fingerprint**, never a card number or your own hash of one. Card numbers are too few for a plain hash to protect them (`[L1: Security]`).
- Write down what a **missing** value does. In Stripe's rules, any comparison with a missing value is false, so a rule on `email_domain` silently skips payments with no email ([STR]).
- Know whether the current payment is included. Stripe's counters exclude it ([STR]).
- Give automated retries of your own (renewals) a separate counter.
- Show the customer one generic message. "Wrong security code" tells a tester which value to try next. Keep the real code in the log.

### When card testing is happening now

1. Turn on a visible bot challenge for payment and card-save, checked on the server.
2. Require login, or pause guest checkout and card saving.
3. Lower rules 1, 2 and 5. Keep saved-card customers working.
4. Check whether a **secret** key leaked: attempts that never touched your pages mean yes. Rotate it.
5. Refund the small payments that were approved, before they become disputes ([STR]).
6. Do not retry or renew cards saved during the attack ([STR]).
7. Tell the processor. Record start, end, attempts and approvals: enumeration is measured separately (§ 7).

## 6. Life of a rule

```text
idea → backtest → shadow → small share → full → review → retire
```

| Step | Do | Move on when |
|---|---|---|
| Idea | One sentence: which fraud, which evidence, which action | Someone owns it |
| Backtest | Run on past payments old enough to have their disputes (see below) | Precision beats the § 3 threshold |
| Shadow | Evaluate live, log the decision, do nothing. Stripe: set the allocation to 0% ([STR]) | One or two weeks, no surprises |
| Small share | 5–10%, with retries of one payment always in the same group | No fall in good approvals |
| Full | Alert on sudden change in hits | |
| Review | Every 90 days: still catching fraud? | Otherwise retire |

**Fraud labels arrive late.** A Visa fraud dispute can come up to 120 days after processing ([VR] 11.8.5.4). Judge a rule on payments at least 120 days old, grouped by **payment** month. Recent months always look clean.

| Measure | Formula | Warns about |
|---|---|---|
| Precision | fraud blocked ÷ all blocked | Refusing good customers |
| Recall | fraud caught ÷ all fraud | A rule set with holes |
| Good-customer approval | good payments approved ÷ good payments tried | Silent lost sales |
| Fraud rate by payment month | fraud amount ÷ sales amount | The real trend |
| Review time and reversal rate | Hours; decisions later overturned | A queue nobody works |

Blocked payments have no label, so precision is an estimate unless you let a random sample through (§ 3). Say so in every report.

**Log every decision:** payment ID, time, rule-set version, inputs used, score, result, and who overrode it. Without that you can neither explain a refusal nor repeat a test.

### Manual review

Review only what a person can decide better than a rule. Give each case a **deadline before the authorisation expires and before delivery**, and a default when it passes: cancel and reverse, never ship. Show the reviewer the evidence, not only the score. Feed each decision back as a label. If reviewers approve more than about 90% of cases (*heuristic*), the rule sending them is too wide.

## 7. Link to disputes and network ratios

### Ratios in force

| Programme | Counts | Merchant is flagged at | Check |
|---|---|---|---|
| **Visa VAMP** | Card-not-present (fraud reports + all disputes) ÷ settled payments, same month | 1.5% **and** 1,500 a month in Latin America and the Caribbean, US, Canada, EU and Asia-Pacific; 2.2%, 150 and USD 75,000 in CEMEA. Brazil, Chile and India were to follow separately | [VAMP], [STR] |
| **Visa enumeration** | Attempts Visa classes as testing ÷ all authorisations, approved or declined | 20% **and** 300,000 a month | [VAMP] |
| **Mastercard ECM / HECM** | Chargebacks ÷ **previous** month's payments | 1.5% and 100; 3% and 300 | [STR] |
| **Mastercard EFM** | Fraud chargebacks ÷ previous month's online payments | 0.5%, over USD 50,000, 1,000 payments, **and** 3-D Secure on 10% or less (50% where the law requires it) | [STR] |

The acquirer has its own, lower Visa limits for its whole portfolio: 0.5% and 0.7% ([VAMP]). Expect it to act on you long before 1.5%. Ask for its number in writing.

**Counting traps**

- One bad Visa payment can count **twice**: once as a fraud report, once as a dispute ([STR]).
- A refund after the fraud report can prevent the dispute, but does not remove the report. Stopping the payment **before capture** usually avoids both ([STR]).
- Winning a dispute does not remove it from Mastercard's count ([STR]).
- Small merchants stay under the minimum counts, but an acquirer can still close the account.
- Track each network, merchant account and month separately, by the date the report **arrived**.

### Mastercard changes on 1 April 2027

Mastercard is replacing its programme with the **Global Merchant Audit Program (GMAP)**. The bulletin is not public. The figures below come from [payabl.](https://payabl.com/news/mastercard-gmap-what-merchants-need-to-do-before-april-2027), a payment company, and agree with [two](https://www.chargeflow.io/blog/mastercard-global-merchant-audit-program-gmap) [vendors](https://www.fraudio.com/blog/mastercard-gmap-guide): `Extract`, grade C. **Confirm with the acquirer before relying on them.**

| Reported change | Prepare by |
|---|---|
| Fraud **reports** count even without a chargeback, added to non-fraud chargebacks | Storing fraud reports, not only disputes |
| New tiers: 5% with USD 5,000, and 50% with USD 10,000, from only 5 payments | Watching **small and new** merchants, which today's 100-chargeback floor hides |
| Results per **sub-merchant** where its ID is sent | Ratios per sub-merchant; checking that the ID is sent correctly |
| The 1.5% limit falls to 1.3% in 2029, 1.1% in 2030 and 0.9% in 2031 | Setting an internal limit below 0.9% now |
| Extra liability for fraud in the top tier. Sources differ on the trigger | Asking the acquirer |

### Internal limits

Act early, because reports lag. *Heuristic:* look at **0.5%**, act at **0.75%** on any network, and use a rolling 7-day view beside the monthly one. For fewer than 1,000 payments a month, watch counts instead: three fraud reports in a week deserve a look.

### Save the evidence at payment time

Visa's Compelling Evidence 3.0 defeats a fraud dispute by showing that the same customer bought before without complaint. **The rule changed for disputes processed from 24 October 2026** ([VR] 11.8.5.3, 11.8.5.6):

- Two earlier payments on the same **card** or a token of it, now at **one or more merchants**, each more than 120 and at most 365 days before the dispute, with no fraud report.
- A description of what was bought for all three.
- The same device ID or fingerprint, **or** the same IP address, **plus** at least one more match: login, full delivery address, device, or IP. Device ID and fingerprint together count as one.
- An acquirer may submit only payments **it** processed. Moving to another acquirer, or splitting traffic between two, breaks the history.

| Save for every payment | Form Visa accepts |
|---|---|
| Public IP address | Clear text, **not hashed** |
| Login or account ID the customer recognises | Clear text, not hashed |
| Full delivery address | Clear text, not hashed |
| Device fingerprint | At least 20 characters, from 2 or more properties; hashing allowed |
| Device ID | At least 15 characters, clear text |
| What was bought, and when delivered | Plain description |
| 3-D Secure result, ECI and transaction reference | As received |

Hashing these "for privacy" makes the evidence useless. Encrypt them, restrict who can read them, and delete them on schedule. Visa needs about 12 months of history; BAC in Costa Rica asks for 18 months of records (`docs/sources/costa-rica-processors.md`), so **18 months** covers both. This is personal data: name the purpose in the privacy notice, and check consent and foreign transfer under Ley 8968 before sending it to a fraud vendor abroad (`[L2: Jurisdiction]`). Never save card numbers or security codes with it (`[L1: Security]`).

Falsified evidence has its own penalty: Visa can suspend the merchant's right to use this defence ([VR] 10.4.2.1).

### After a fraud report or dispute

1. Stop delivery or access, and block the card, device and account ([VR] 10.4.4.3).
2. Find linked orders: same device, address, card or account.
3. Decide: refund, accept, or contest. Contest only with evidence; refund a reported payment before it becomes a dispute when it is clearly fraud.
4. Label it with a § 2 type. "Fraud" on the code often means first-party, and the cure is different.
5. Ask which rule should have caught it. Change a rule after a **pattern**, not after one case.

## 8. Watching merchants

For gateways, PayFacs, marketplaces and platforms. A PayFac is liable for its merchants' payments and must monitor them continuously ([PFG] 8, `PAYMENT_PROVIDER_GUIDE.md` § 1). A gateway usually is not liable, but it loses its acquirer if its merchants misbehave.

| Scheme | How it works | First signs |
|---|---|---|
| **Bust-out** | Normal history, then a large burst on stolen cards, then a payout and silence | Jump in volume or ticket, new payout account, pressure for faster payout |
| **Transaction laundering** | An approved shop processes for a hidden, often illegal one | Amounts that match nothing in the shop, odd hours and countries, volume without web traffic |
| **Own-card cash-out** | The merchant charges cards it controls | Few cards, repeat buyers, same device for buyer and seller |
| **Refund fraud** | Refunds with no matching sale, to the criminal's card | Refunds above sales; a dormant merchant that wakes |
| **No intent to deliver** | Takes prepayment and disappears | Long delivery, "not received" disputes, many new orders |
| **Insolvency** | Honest, but cannot refund | Rising refunds, late deliveries, long prepayment |

### What to watch, per merchant and for the whole portfolio

Visa's minimum list for PayFacs and marketplaces ([PFG] 8.2): monthly sales, average ticket, refund amount, sales-to-refund ratio, real-time authorisation attempts and **declines**, dispute count and amount ratios, fraud-report ratio, card-absent share, cross-border share, and force-posted amount. Turn force-posting off unless a merchant proves the need.

Compare each merchant **with its own past**, and a new one with similar merchants. For high-integrity-risk merchants Visa makes this the **acquirer's** duty: collect at least a month of daily data, monitor daily from day 31, review the baseline weekly and adjust it monthly ([VR] 10.4.5.2). It is a good pattern for everyone, but **do not leave the first 30 days empty**: that is when bust-outs are cheapest. Use fixed limits until a baseline exists.

### Graduated response

| Level | Trigger (*heuristic*) | Action |
|---|---|---|
| 0. New | First 90 days | Daily and per-payment limits, payout delay, manual first payout |
| 1. Watch | Volume or ticket 2 times its normal; 0.5% disputes | Ask for an explanation and invoices |
| 2. Limit | 3 times normal without an answer; 0.75% disputes; refunds above 10% of sales | Lower limits, longer payout delay, 3-D Secure on all |
| 3. Hold | Testing attack, refunds without sales, payout account changed during a spike | Pause payouts; pause payments if the attack continues |
| 4. Exit | Confirmed fraud or laundering | Stop, keep the file, inform the acquirer |

- **Pause payouts first.** It limits the loss without stopping an honest shop. It needs a contract clause, and only works if you control the payouts; a plain gateway must ask the acquirer.
- **Reserves:** confirm who may hold them (`PAYMENT_PROVIDER_GUIDE.md` § 1). Size them with its exposure formula in § 3.
- **Tell a victim from a culprit.** A merchant under a card-testing attack needs help, not closure.
- **Exit has consequences.** In most regions the acquirer must list a merchant ended for fraud, laundering or excessive disputes in Visa's screening service ([VR] 10.10.1.1). That can end its ability to take cards, so keep proof and allow a reply.
- Costa Rica: the acquirer must suspend immediately on proven merchant fraud, and after 30 days of an uncorrected regulatory breach ([RSTP] Art. 37).
- Suspicion of laundering may create a duty to report, and a ban on telling the merchant. Ask counsel **before** the first case (`[L2: Jurisdiction]`).

## 9. Build order

| Stage | Have |
|---|---|
| **Before the first payment** | Provider's fraud tool on; rules 1, 2, 7, 9, 10 and 11; server-checked bot challenge; evidence saved (§ 7); fraud reports and disputes received by webhook; a person named for alerts |
| **First 1,000 payments** | Shadow mode; decision log; monthly ratio per network; the attack checklist rehearsed once |
| **First 100 merchants** | Limits and payout delay per merchant; portfolio dashboard; graduated response in the contract |
| **Later, if the data justifies it** | Paid fraud vendor or own model. You need thousands of labelled fraud cases before your own model beats the provider's (*heuristic*) |

A vendor is worth it when its fee is lower than the fraud it stops **plus** the good orders it rescues, measured in shadow mode beside your current tool. Ask who sees the data, where it is stored, what happens in an outage, and whether decisions are explained.

## 10. Questions for the provider or acquirer

1. Do we receive fraud reports (Visa TC40, Mastercard equivalent) by API or file, how fast, and with the payment ID?
2. At which ratio do **you** act, and how: warning, fee, reserve, closure?
3. Which merchant and sub-merchant IDs are counted together?
4. What changes for us under Mastercard GMAP on 1 April 2027?
5. Does your fraud tool offer shadow mode, backtests and our own fields? At what price?
6. Are blocked attempts billed? Are they counted as authorisations?
7. Do you support Compelling Evidence 3.0 under the October 2026 rule, and pre-dispute alerts?
8. When 3-D Secure fails technically, what do you send, and who bears the fraud?
9. Who can pause a merchant's payouts, and how quickly?

## 11. Common wrong beliefs

| Belief | Reality |
|---|---|
| "3-D Secure solved fraud" | It moved some losses. Ratios, takeovers, refunds and first-party claims remain |
| "Zero fraud is the goal" | Zero fraud means refusing many good customers |
| "We refunded it, so it does not count" | The fraud report still does |
| "Our dispute rate is fine" | It may be fine blended and bad on one network or one merchant |
| "This month is clean" | The disputes have not arrived yet |
| "The security code matched, so it was the customer" | Criminals buy it with the card |
| "We are too small to be attacked" | Testers look for weak checkouts, not large ones |

Code defects behind these controls: patterns 39–46 in `PAYMENT_CODE_REMEDIATION.md`.

## Disclaimer

Technical and operational guidance, not legal advice. Confirm refusal rules, data retention, reporting duties and reserves with local counsel, and every programme limit with the acquirer. American Express and other networks run their own programmes, which were not checked here.

## Next action

Next action: `@trx-dispute-ops fraud`.
