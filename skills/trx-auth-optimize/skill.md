---
name: trx-auth-optimize
description: >-
  Operational evaluation of payment authorization rates, decline taxonomy (soft
  vs hard declines), smart retry schedules, network token & Account Updater
  adoption, 3DS frictionless conversion, local acquiring, and checkout UX
  friction. Strictly non-blocking; read-only on app code. Use trx-auth-optimize
  evaluate, declines, retries, or status.
---

# trx-auth-optimize — Authorization Rate & Decline Recovery Evaluation (`[OPS: Operations]`)

**Rule Layer:** Cross-Cutting Operations (`standards/20261231-OPERATIONAL-EXCELLENCE-STANDARD.md`)
**Playbook:** `concepts/auth-rate-optimization/prompt.md` (`TRX-09`)
**Cross-references (kept separate):** `[L2: Jurisdiction]` (SCA exemptions, `TRX-04`), `[L3: Network]` (3DS 2.2+ optional risk fields, COF/MIT tags, `TRX-03`), `[L4: Processor]` (local acquiring, network tokens, Account Updater, `TRX-08`).

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): zero prerequisite gates; evaluates code and any available anonymized metrics immediately; tags missing approval metrics `Unknown`.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): applies to reports written to `.work.trx/reports/YYYYMMDD-ops-auth-optimize.md`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.

- **Fix specs:** when a finding is a code defect, write the fix in the format of `docs/guides/PAYMENT_CODE_REMEDIATION.md` so a developer can apply and test it directly.

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-auth-optimize evaluate` | Full authorization rate & checkout conversion audit across decline handling, credential freshness, 3DS friction, and local acquiring |
| `@trx-auth-optimize declines` | Focused audit of raw decline-code parsing, soft vs. hard decline separation, and user-facing decline messaging |
| `@trx-auth-optimize retries` | Focused audit of dunning/retry logic, scheme retry-limit hygiene, and `authentication_required` soft-decline step-up |
| `@trx-auth-optimize status` | Read-only summary of auth-optimization coverage and open `[OPS: Operations]` auth findings |

**Default:** `evaluate`.

---

## Evaluation Steps

1. **Decline Taxonomy Audit:** inspect payment error handlers and billing/dunning jobs to see whether raw processor/issuer decline codes are preserved and classified into **hard declines** (stop retrying immediately: stolen card, closed account, invalid PAN, revoked auth) vs. **soft declines** (retry/recover: insufficient funds, issuer unavailable, `authentication_required`, velocity limit).
2. **Smart Retry & Soft-Decline Fallback:**
   - Verify `authentication_required` soft declines trigger seamless 3DS 2.2+ challenge step-up instead of a hard checkout failure.
   - Verify subscription dunning schedules avoid spamming hard declines (which incur scheme retry fees and hurt issuer trust) and use bounded, time-spaced retries on soft declines.
3. **Credential Freshness (Saved Cards / Subscriptions):** check whether Network Tokenization, Account Updater, and stored-credential `CIT`/`MIT` + Network Transaction ID propagation are configured.
4. **Authentication & Cross-Border Friction:** inspect whether blanket 3DS rules hurt non-EEA conversion, whether 3DS 2.2+ optional risk fields are populated, whether overly strict AVS/postal rules reject valid international cards, and whether cross-border corridors would benefit from local acquiring or local currency presentment.
5. **Express Checkout & Latency:** check Apple Pay / Google Pay availability and unnecessary synchronous round-trips on the payment critical path.
6. **Persist & Report:** write `.work.trx/reports/YYYYMMDD-ops-auth-optimize.md` (when `.work.trx/` exists), log `F-NNN` and `R-NNN` with explicit A/B or canary rollout recommendations (and tag any projected auth-rate lift `estimated` / `directional` until measured), and update `coverage.md`.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`.
