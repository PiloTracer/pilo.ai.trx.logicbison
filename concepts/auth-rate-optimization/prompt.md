# TRX-09: Authorization Rate & Conversion Optimization

**Layer:** `[OPS: Operations]` · **Cross-references:** `[L2: Jurisdiction]` (SCA exemptions), `[L3: Network]` (3DS 2.2+ data richness, COF/MIT tags), `[L4: Processor]` (local acquiring, network tokens, Account Updater).

Every 1% improvement in payment authorization rate drops straight to top-line revenue without spending a dollar on customer acquisition. Yet most systems treat declines as an opaque black box.

## Evaluation Lens

1. **Decline Segmentation & Retry Hygiene (Soft vs. Hard):**
   - Inspect raw issuer response codes / processor decline codes (do not collapse all declines into one generic `payment_failed` event).
   - **Hard declines** (stolen/lost card, closed account, invalid account number, fraud suspected, pickup card, revoked authorization): MUST stop retrying immediately. Excessive retries on hard declines waste scheme retry fees and harm issuer trust scores.
   - **Visa's own groups (`[L3: Network]`, rulebook of 24 Oct 2026, § 7.3.6.3):** codes 04, 07, 12, 14, 15, 41, 43, 46, 57, R0, R1 and R3 may never be retried on the same card. Every other decline allows at most 20 attempts in 30 days, suspected fraud (59) included: stopping earlier there is this framework's advice, not Visa's rule. Mastercard's limits are separate; ask the acquirer.
   - **Soft declines** (insufficient funds, issuer temporarily unavailable, try again, velocity/daily limit, authentication required):
     - For `authentication_required` → immediately step up to 3DS 2.2+ challenge (`[L2: Jurisdiction]` / `[L3: Network]`).
     - For `insufficient_funds` on subscriptions → smart scheduled dunning (e.g., payday / start-of-month windows, bounded retry count within Visa/Mastercard retry limits) + proactive card-update email.
     - For processor/issuer transient errors → bounded backoff or secondary acquirer failover.
2. **Credential-on-File Freshness (Recurring / Saved Cards):**
   - Check whether **Network Tokenization** (Visa VTS / Mastercard MDES via processor) and **Account Updater** (VAU / ABU) are enabled. Replacing raw PANs with network tokens generally lifts authorization rates and automatically updates expired/reissued cards (quote exact lift only from observed system telemetry or Grade B processor benchmarks).
   - Verify stored-credential (`CIT`/`MIT`) indicators and original **Network Transaction ID** are sent on every off-session renewal (`[L3: Network]`).
3. **Authentication Friction Optimization:**
   - Measure 3DS trigger rate, frictionless rate, challenge completion rate, and post-3DS authorization rate by region.
   - High challenge rate or abandonment usually traces to: missing 3DS 2.2+ optional risk elements (`L3`), missing EEA TRA/MIT exemptions (`L2`/`L4`), or overly aggressive blanket 3DS rules applied to non-EEA regions (`L4`).
4. **Local Acquiring & Presentment Currency:**
   - Cross-border card authorizations suffer materially higher false declines than domestic authorizations. Check whether high-volume international corridors (e.g., EU, UK, Brazil, LatAm, APAC) route through local acquiring entities and present in local currency with popular LPMs (`L4`).
5. **Checkout UX & Latency Friction:**
   - Check address/postal validation mismatch (overly strict AVS rules rejecting valid international postal formats), mobile wallet express checkout placement (Apple Pay / Google Pay), and avoidable sequential API round-trips during checkout submission.

## Deliverable Shape

- Observed decline drivers and auth-rate leakage points (`path:L<n>` or anonymized telemetry).
- Ranked authorization-lift recommendations with estimated impact (tagged `estimated` / `directional` until A/B-measured) and non-disruptive rollout steps.
