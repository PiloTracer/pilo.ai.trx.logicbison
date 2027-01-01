# Payment Code Remediation Playbook

**Status:** Reference guide. 2027-01-01.
**Needs:** none

How to turn a finding into a safe code change. `trx-*` skills use it to write precise fix specs; whoever implements the change (the operator, the team, `@ai-director`, or `@trx-fix` on explicit request) uses it to apply and test them. Advice never blocks: developers may ship, defer or decline any item, and the decision is recorded in `RECOMMENDATIONS.md`.

## Fix spec format

1. **Where:** `path/to/file:L<n>` and the finding ID.
2. **What goes wrong:** concrete input or timing, then the wrong money outcome.
3. **Smallest correct change:** a diff or pseudocode in the project's own language and style.
4. **Test that fails before and passes after.**
5. **Rollout:** flag, canary or shadow mode, and how to undo it.
6. **Data repair:** whether existing records are already wrong, and how to find them.

## Patterns

| # | Defect to look for | Fix | Test to add |
|---|---|---|---|
| 1 | Idempotency key created inside the retry loop, or missing | Create the key once per business action, store it before calling, reuse it on every retry. Know how long the processor keeps keys | Time out after the processor accepted; retry; expect one charge |
| 2 | Timeout treated as failure | Record `unknown`, query the processor, then decide. Never pay out again with a new key while the state is unknown | Timeout on a payout that succeeded; expect one payout |
| 3 | Check-then-insert race | Unique database constraint on the business key, and handle the conflict | Two concurrent submits; expect one row and one charge |
| 4 | Floating-point money, or a hardcoded factor of 100 | Integer minor units or a decimal type, stored with the currency. Take the exponent from data: JPY has 0, KWD has 3. Some processors deviate from ISO 4217, so check theirs | Round-trip JPY, USD, KWD |
| 5 | Split or refund rounding loses a unit | Allocate the remainder by a fixed rule; assert parts sum to the total | Property test over random splits |
| 6 | Webhook verified after JSON parsing, or not verified | Verify the signature on the raw body, compare in constant time, check the timestamp where the scheme has one | Altered body, wrong secret, old timestamp |
| 7 | Webhook handled twice or out of order | In one transaction, insert the event ID under a unique constraint and apply the state change; ignore backward transitions | Replay and reverse the event order |
| 8 | Goods released on browser return | Release on a verified webhook or server-side status check | Open the success URL without paying |
| 9 | Local database write and processor call assumed atomic | Write intent first, call, then record the result; use an outbox and a reconciliation job | Crash between each pair of steps |
| 10 | Blind decline retries | Map codes to stop, retry later, or authenticate. Respect network retry limits | One test per class |
| 11 | SCA soft decline shown as "card declined" | Start a 3DS challenge, then retry authorisation with the result | Simulated soft decline |
| 12 | Refund exceeds the captured amount under concurrency | Lock the payment row or use a conditional update on the remaining amount | Two concurrent partial refunds |
| 13 | Card data or secrets in logs, traces or error reports | Allow-list logged fields; redact at the logger; purge what was already stored | Assert that a test PAN never reaches the log sink |
| 14 | Country or sanctions list hardcoded | Load versioned data with a timestamp; alert when stale; log which version made each decision | Stale data raises an alert |
| 15 | One global rule for every country | Policy table keyed by country, rail and effective date. Store dates for upcoming rules rather than editing code on the day | Same payment before and after the effective date |
| 16 | Payout destination changed without step-up | Re-authenticate, notify the old contact, hold the first payout | Change then immediate payout |
| 17 | Ledger rows updated in place | Append balanced entries; correct with a reversal | Debits equal credits after every scenario |
| 18 | Free-text address in cross-border bank payments | Capture town and country as separate fields from the start | Message with a missing town is caught before sending |
| 19 | Price, fee, rate or currency taken from the request | Look it up or compute it on the server; treat the client's figure as display only | Send a fee of 0 or a lower price; expect the server's figure |
| 20 | Balance credited, or order marked paid, without confirmation | Credit only from a verified webhook or server-side lookup, once per provider reference | Call the top-up endpoint with an invented reference; expect no credit |
| 21 | Approved payment not matched to the order | Use the token saved with the order, not the one posted back. Compare amount, currency, order reference and merchant before marking paid; on mismatch, hold for review | Complete a large order with a small order's token; expect refusal |
| 22 | Money or admin route without login, role or ownership check | Require authentication and role; take the account from the session | Anonymous call gets 401; another user's record gets 403 or 404 |
| 23 | Zero, negative, `NaN` or too-precise amounts accepted | Validate at the edge and add a database check constraint | Withdraw -100; expect refusal and an unchanged balance |
| 24 | Balance read, checked, then written | One conditional update (`... SET balance = balance - x WHERE balance >= x`) or a row lock, in the same transaction as the record | Two withdrawals of the full balance at once; expect one success |
| 25 | State machine has a dead end | List every provider event against every state. Add the missing transitions, and an alert for events that cannot be applied | Send "reversed" after "paid"; expect funds restored once |
| 26 | Rejected, failed or expired payout does not return the funds | Release the hold in the same transaction as the status change, guarded against a second release | Reject twice; expect one release |
| 27 | Client or SDK retries every failed call, charges included | Retry only reads, or calls with an idempotency key the provider honours. Otherwise look up first | Time out on a sale; expect no second charge request |
| 28 | Two accounts locked in request order | Always lock in a fixed order, such as by ID | Opposite transfers at once; expect both to finish |
| 29 | Crypto payment accepted on a transaction hash alone | Check chain, token contract, recipient, amount and confirmations; allow each hash once | Same hash twice, wrong token, too few confirmations |
| 30 | Terminal loses its connection mid-payment | Save a pending record first; on reconnect ask for the last transaction; reverse only what is confirmed unwanted | Cut the link after approval; expect one sale |
| 31 | Payout account linked from a redirect without `state` (Stripe Connect and similar) | Store a random `state` in the session, compare it on return, and require a login | Open the return URL with someone else's code; expect refusal and an unchanged account |
| 32 | Crypto amount or address of an expired order given to a new one | Keep it reserved well past expiry; send late payments to manual review | Pay an expired order late; expect the newer order to stay unpaid |
| 33 | Unused hold never released after a smaller capture, a cancellation or an abandoned order | Send a reversal for the difference, unless the processor documents automatic release. Visa's limit is 24 hours | Authorise 500, capture 420; expect 80 released once |
| 34 | One status column for a payment that can be partly captured, refunded and disputed | Store captures, refunds and disputes as separate rows with amounts; derive the displayed status | Partial capture, partial refund, then dispute; expect all three amounts intact |
| 35 | Idempotency key is the order number, or is not scoped to the merchant | One key per attempt, unique on merchant, endpoint and key, with a request hash. Allow one successful attempt per order | Decline, then a second card; expect a new attempt. Two merchants, same key; expect two payments |
| 36 | Capture sent after the authorisation expired | Store the expiry the processor returns; capture or alert before it | Move the clock past expiry; expect a new authorisation, not a blind capture |
| 37 | Approval that arrives after a timeout is ignored | Record it, then reverse it or attach it to the order, never both | Late approval after a successful retry; expect one reversal |
| 38 | Retries ignore the network's "will never approve" codes or the attempt limit | Keep the raw code; stop for good on that group; count attempts per card over 30 days | Code 14 or 46; expect no second request. Attempt 21 in 30 days; expect refusal |
| 39 | Velocity limit counts only successes, or reads the counter and then writes it | Count every attempt, failures included, with one atomic increment-and-check per window | 50 parallel declined attempts with a limit of 5; expect 5 to reach the processor |
| 40 | Fraud check times out and the payment continues silently | Short timeout and an explicit default per flow (accept, challenge or hold). Log it and alert on the rate | Stop the risk service; expect the documented default and an alert |
| 41 | Save-card or zero-amount route has no limits, or returns the exact decline reason | Same limits and bot check as a payment; one generic message to the client, the real code in the log | Script 20 cards against the save-card route; expect refusal and identical messages |
| 42 | Rule passes silently when an input is missing | Handle missing values explicitly for each rule | Payment with no email or device; expect the documented action |
| 43 | Client IP read from a header the client can set | Trust the forwarded address only from your own proxies | Forge `X-Forwarded-For` on each request; expect the limit to hold |
| 44 | Payment under review has no deadline, so it ships or its authorisation expires | Store a deadline before expiry and delivery; when it passes, cancel and reverse the hold | Leave a case untouched; expect one reversal and no shipment |
| 45 | Refund accepted without a sale, or to another card | Require the original payment and send only to its instrument; cap by the remaining amount and by employee limit | Refund with no sale, and to a new card; expect refusal |
| 46 | Dispute evidence hashed, missing, or only the proxy's IP saved | Save the customer's public IP, login, address, device and item description at payment time, encrypted and with a deletion date | Build an evidence file for a 300-day-old order; expect every field readable |

## Safety rules for changes to live payment code

- Reproduce the defect in a sandbox first. Never test with real cards or live keys.
- Keep behaviour changes separate from refactors.
- Database changes: add, backfill, switch, then remove, in separate releases.
- Never delete financial records to fix a defect. Add correcting entries.
- Compare processor, ledger and bank totals before and after the rollout.
- State what was not tested.

## Next action

Next action: `@trx-roadmap build` to sequence fixes, then hand each fix spec to the implementer, or ask `@trx-fix fix - <target>`.
