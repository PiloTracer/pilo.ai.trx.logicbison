# Directors — Free-Text Entry Points

Don't want to remember skill names? Describe your payment system or concern in plain language:

```text
@trx-director - audit our Stripe Checkout + Connect payout flow for PCI, SCA, and reconciliation gaps
@trx-director - why are European card auth rates dropping after we enabled 3DS?
@trx-director - we want to add PayPal Payouts and Apple Pay recurring subscriptions — what breaks?
@trx-director - check whether our ACH debit flow aligns with Nacha WEB rules
@trx-director - build a quick-win improvement roadmap from our last audit
```

**Cross-framework routing:**
- Need one bounded payment fix in the code? → `@trx-fix fix - <finding or path>`
- Need larger engineering changes after reviewing `@trx-*` recommendations? → `@ai-director - <implement R-NNN>`
- Called by Agent OS? `@x-director` prefixes the request `[via x-director]` and receives a `## trx result` block.
- Need work spanning Payment Systems OS + Agent OS + Business OS? → `@x-director - <describe full goal>`
