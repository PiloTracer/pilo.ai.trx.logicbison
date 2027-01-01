# Payment Code Analysis Method

**Status:** Guide. 2027-01-01.
**Needs:** none. Works on any language, provider or payment type, known to this framework or not.

Used by `@trx-discover`, `@trx-audit` and every layer skill. Provider checklists find known API mistakes; this method finds the defects that lose money in code nobody has a checklist for.

## 1. Find every place money moves

1. List the files, and say which ones you will read. Skip vendored and generated code.
2. Search for SDK names, then for what an SDK list misses:
   - Raw calls: `http`, `fetch`, `curl`, `axios`, `RestTemplate`, `HttpClient`, `requests` near `pay`, `charge`, `capture`, `refund`, `void`, `transfer`, `payout`, `settle`.
   - Money words in the code's own language: `monto`, `cobro`, `pago`, `reembolso`, `anulación`, `saldo`, `retiro`, `cuota`, `cédula`, `valor`, `estorno`, `saque`.
   - Local rails and gateways: SINPE, PIN, DTR, IBAN, Pix, SPEI, UPI, SEPA, ACH, PowerTranz or FAC, Cybersource, Lyra, ONVO, Tilopay, Mercado Pago, dLocal, Paystack.
   - State: columns and fields named `balance`, `amount`, `status`, `paid`, `fee`, `credit`.
3. Include what runs without a request: cron jobs, workers, admin screens, scripts, migrations, database triggers, CSV or bank-file imports.
4. List every entry point that can change money, with who may call it.

## 2. Know what kind of project it is

| Type | Look hardest at |
|---|---|
| Shop or checkout | Price source, confirmation, refunds |
| Subscription | Renewal runs twice, dunning, cancellation, proration, mandate |
| Marketplace | Split rounding, refund after payout, negative seller balance, licensing |
| Wallet or stored value | Who may create balance, concurrent spending, ledger, safeguarding |
| Payout or payroll | Approval, duplicate sends, changed bank details, failed and returned transfers |
| Plugin or extension | Host platform's price, nonce and order key; upgrade paths; settings that disable safety |
| SDK or library | Automatic retries on calls that charge, timeouts, what errors mean, defaults, logging |
| Point of sale or terminal | Lost connection mid-payment, offline approvals, reversals, duplicate printing, end-of-day totals |
| Bank files and transfers | File sent twice, duplicate lines, cut-off times, encoding, control totals, return files |
| Crypto | Confirmations, chain and token contract checked, under- and overpayment, late payment to an expired order, reused addresses or amounts, key custody |
| In-app purchase | Receipt checked on the server, refunds and renewals from store notifications |
| Simulator, demo, tutorial | Say so. Report what must change before real money, without inflating severity |

## 3. Trace each flow from start to bank

For each flow, write down: who starts it → where the amount comes from → what is saved before the call → the provider call → each way the result can arrive → the state change → the ledger → the refund or return → reconciliation. Mark a missing step `Missing`. Mark one you could not see `Unknown`.

## 4. Test the 16 money rules

Ask each question of every flow. A "no" with a concrete failure is a finding.

| # | Rule | Question | Usual layer |
|---|---|---|---|
| 1 | Trusted amount | Are price, fee, currency, discount and rate set by the server, never taken from the client? | OPS |
| 2 | Real money in | Is balance or a paid status created only after the provider or bank confirms it, never on the user's word? | OPS |
| 3 | Right payment for right order | Before marking paid, are the confirmed amount, currency, order reference and merchant account compared with the stored order? Can a token or reference from another order be used? | OPS |
| 4 | Authenticated caller | Does every money and admin route require login and the right role? | L1 |
| 5 | Own records only | Is the account taken from the session, not the request body? Can one user act on another's payment? | L1 |
| 6 | Valid numbers | Are zero, negative, huge, `NaN` and too-precise amounts refused? | OPS |
| 7 | Exact arithmetic | Integer minor units or decimals, with the right exponent per currency? | OPS |
| 8 | Once only | Same request twice, two at once, retry after timeout: one effect? | OPS |
| 9 | Unknown is not failed | After a timeout, is the provider asked before failing, retrying or returning funds? | OPS |
| 10 | No overspending | Is the balance check in the same lock or conditional update as the debit? | OPS |
| 11 | All or nothing | If the process dies between any two steps, is money lost, stuck or duplicated? | OPS |
| 12 | No dead ends | Does every state have a way out? Walk each provider event through the allowed transitions, including failure **after** success. | OPS |
| 13 | Verified messages | Are callbacks authenticated on the raw body, and matched and deduplicated? Do redirects that link a payout account carry a `state` value tied to the session? | L1 / OPS |
| 14 | Money back | Do rejection, failure, cancellation, expiry, refund and dispute each restore the right balance once? | OPS |
| 15 | Separation of duties | For payouts: approval by someone else above a limit, step-up when bank details change? | OPS |
| 16 | It adds up | Do ledger, provider and bank get compared automatically, and does someone see the difference? | OPS |

Then add the layer checks: card data and secrets (`L1`), country rules (`L2`), card-scheme rules (`L3`) and provider API rules (`L4`). For an unknown provider, find its official documentation with `@trx-sources find - <provider>`. If there is none, judge it by these 16 rules and mark its API behaviour `Unknown`.

## 5. Prove it before you report it

- Give `path:L<n>`, the exact input or timing, and the wrong money outcome. If you cannot name all three, call it a question, not a finding.
- **Try to disprove it.** Look for the guard elsewhere: middleware, database constraint, caller, provider behaviour, framework default. Open the function you are blaming and those it calls.
- Check that the code is reachable. Unused code is a lower priority, and say so.
- Where the project runs locally, write a small reproduction. Never use real cards, live keys or a shared database.
- State the strength: `reproduced`, `confirmed by reading`, or `suspected`.
- Record what is already done well, so nobody "fixes" it.

## 6. Say what you did not check

Every report ends with a coverage table: flow, files read, files not read, rules not tested and why. Never write "no issues found" for code you did not open. Write "none found in the files read".

## 7. Money-first priority

| Priority | Use for |
|---|---|
| `P0` | Anyone can create, take or redirect money, or card security codes are stored |
| `P1` | Normal failures such as timeouts, retries and concurrency lose, duplicate or strand money |
| `P2` | Wrong in rare cases, or hard to detect or reconcile |
| `P3` | Clarity, cost or maintenance |

`P0` means tell the operator first. It never blocks anything.

## Next action

Next action: `@trx-audit full`, then `@trx-fix plan - <finding>`.
