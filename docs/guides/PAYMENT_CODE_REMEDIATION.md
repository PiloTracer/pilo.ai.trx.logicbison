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

## Safety rules for changes to live payment code

- Reproduce the defect in a sandbox first. Never test with real cards or live keys.
- Keep behaviour changes separate from refactors.
- Database changes: add, backfill, switch, then remove, in separate releases.
- Never delete financial records to fix a defect. Add correcting entries.
- Compare processor, ledger and bank totals before and after the rollout.
- State what was not tested.

## Next action

Next action: `@trx-roadmap build` to sequence fixes, then hand each fix spec to the implementer, or ask `@trx-fix fix - <target>`.
