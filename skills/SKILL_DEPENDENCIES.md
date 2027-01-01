# Skill Workflow Map & Binding Contracts

## Non-blocking advisory contract (mandatory for every skill)

<a id="non-blocking-advisory-contract"></a>

Payment Systems OS (`.ai.trx`) defines **zero prerequisite gates**. Every `trx-*` skill is strictly advisory, and every skill except `trx-fix` is evaluation-only:

1. **Never block or stop.** No `trx-*` skill may emit a prerequisite gate refusal (`BLOCKED (prerequisite)`) or refuse to evaluate because `.work.trx/`, `system-profile.md`, a processor matrix, or production metrics are missing.
2. **Degrade gracefully.** When upstream artifacts are missing, inspect whatever code, config, docs, or operator description is available, mark missing facts explicitly as `Unknown` or `Assumption`, deliver actionable recommendations on observable surfaces, and list optional follow-up inputs.
3. **Read-only on target application code.** Evaluation skills never edit application source code, database schemas, infrastructure manifests, or CI pipelines. All advisory outputs write strictly under `.work.trx/`.
   - **Opt-in edit exception:** `trx-fix` may edit application code when a developer explicitly asks for that fix in the conversation, and only what the request covers. Findings, audits and recommendations are never a request by themselves. Commits, pushes, deploys, live-data changes, new dependencies and deletions each need their own explicit request.
4. **Never conflate the four rule layers.** Every finding and recommendation tags one primary layer (`[L1: Security]`, `[L2: Jurisdiction]`, `[L3: Network]`, `[L4: Processor]`, or `[OPS: Operations]`) and cites Grade `A`–`D` sources from `docs/sources/verified-sources.md` (or marks unverified items `Unverified`).
5. **Zero CHD/secret exposure.** Never write PANs, CVVs, Track data, raw bank account numbers, live API keys, or webhook signing secrets into `.work.trx/`.
6. **Non-blocking hooks & coverage.** `.work.trx/coverage.md` is purely informational; `hooks/pre-commit` is strictly warn-only (always exits `0`).

Enforcement: `scripts/framework-verify.sh` verifies every `skills/trx-*/skill.md` references this contract (`Non-blocking advisory contract`) and contains zero prerequisite gate stops.

---

## Operator handoff contract (mandatory for every skill)

<a id="operator-handoff-contract"></a>

Every operator-facing response that completes a task closes so the operator can see immediately what, if anything, they need to decide or do next:

1. **Terse output.** Report only what was evaluated/changed and what is needed next. No restating the request, no filler.
2. **Approvals** go under `**Needs your approval:**` as a numbered list — one decision per item, each citing the exact `path:L<n>` to review.
3. **Questions** go under `**Needs your answer:**` as their own numbered list — self-contained, never mixed with approvals.
4. **Exactly one `**Next step:**`** — one immediate command or action in exact syntax.
5. **Form A (nothing needed):** close with a single line, e.g. `Next: nothing - evaluation complete`. Do not render empty sections.
6. **Form B (input needed):** `**Needs your approval:**` and/or `**Needs your answer:**`, then `**Next step:**`. Omit any section that has nothing in it.
7. Report-internal sections ("Recommendations", "Open Unknowns") never substitute for this close — any operator-required approval or question must also appear in Form B.

Enforcement: `scripts/framework-verify.sh` fails any `skills/trx-*/skill.md` that does not reference `Operator handoff contract`.

---

## Document clarity contract (mandatory for doc-generating skills)

<a id="document-clarity-contract"></a>

Applies to every document written under `.work.trx/` (system profiles, flow maps, audit reports, layer evaluations, roadmaps, advisory memos, reviews):

1. **Status/Needs header (<=4 lines):** what the document is (one sentence) · **Status** (`Draft` | `In review` | `Approved` | `Superseded` + date) · **Needs** (one line or `none`).
2. **Brevity & gist first:** summary table in the top lines; every section informs an engineering or risk improvement.
3. **Exact references:** code/config claims cite `path:L<n>`; quantitative claims tagged `measured` | `estimated` | `assumption` | `unknown`; regulatory/spec rules cite `docs/sources/verified-sources.md` + Grade `A`–`D`.
4. **Decisions and Open questions in separate numbered lists** (`## Decisions needed` vs. `## Open questions`), never mixed.
5. **Exactly one `## Next action`** section holding one concrete action in exact syntax, or `Next action: none — <reason>`.
6. **No leftover scaffolding:** strip or fill `REPLACE:*` placeholders before marking a document complete.

Enforcement: `scripts/framework-verify.sh` checks all doc-generating skills reference `Document clarity contract`.

---

## Orchestrated invocation contract (called by `@x-director`)

<a id="orchestrated-invocation-contract"></a>

Applies when a request arrives with the prefix `[via x-director]`. Agent OS (`.ai`) is the orchestrator; this framework evaluates and recommends.

1. **Start at once.** The orchestrator already confirmed the plan. Do not ask for a second confirmation and do not require a deploy, `.work.trx/`, or a `TRX_DESIGN_OS` block in the target.
2. **Paths.** `skills/`, `standards/`, `concepts/`, `docs/` and `scripts/` resolve from this framework's root. `.work.trx/` and application code resolve from the target repo.
3. **Do not bounce.** Never send the same request back to `@x-director`. Name work for another framework under `Engineering handoff` and return.
4. **Edits.** Same opt-in rule as always: `@trx-fix` runs only when the operator's own words ask for that fix. The orchestrator's prefix is not a request to edit. In a repo that uses Agent OS, its touch-scope, protected-file and test rules also apply.
5. **Return this block** instead of the Operator handoff close. The orchestrator owns the turn-ending close, so put approvals and questions in the block:

```markdown
## trx result
**Request:** "<verbatim request without the prefix>"
**Skills run:** @trx-<skill> <mode>, ...
**Findings:** <F-NNN or "-"> · <[layer tag]> · <P0-P3> · <one line> · <path:L<n> or Unknown> · <source grade or Unverified>
**Recommendations:** <R-NNN or "-"> · <one line> · <effort S/M/L> · <@trx-fix | @ai-director | operator decision>
**Engineering handoff:** <fix spec path or inline spec per docs/guides/PAYMENT_CODE_REMEDIATION.md | none>
**Needs operator:** <approvals, questions, counsel or QSA checks | none>
**Saved to:** <.work.trx/... paths | not saved (no .work.trx/)>
**Not checked:** <what was not evaluated or tested | none>
```

Nothing in this block blocks the orchestrator. `P0` means tell the operator first, not stop.

---

## Recommended Advisory Flow (Informational — Zero Gates)

Every skill below can be invoked **directly in any order**. Recommended sequencing simply maximizes context richness:

```text
  [Optional] @trx-bootstrap init         (creates .work.trx/ memory skeleton)
        │
        ▼
  @trx-discover scan                     (populates system-profile.md + flow-map.md)
        │
        ├── @trx-audit full | quick      (multi-layer evaluation across L1–L4 + Ops)
        ├── @trx-security-pci            (Layer 1: PCI DSS v4.0.1)
        ├── @trx-compliance-geo          (Layer 2: OFAC, FATF, PSD2/SCA, Nacha ACH, Durbin)
        ├── @trx-network-3ds             (Layer 3: EMV 3DS 2.2+, Visa/MC/Amex, MCCs, disputes)
        ├── @trx-processor-rails         (Layer 4: Stripe/Adyen/PayPal, e-wallets, payouts)
        ├── @trx-auth-optimize           (Operations: auth rates, soft/hard declines, tokens)
        ├── @trx-reconcile-ops           (Operations: idempotency, webhooks, 3-way ledger)
        ├── @trx-dispute-ops             (Operations: chargebacks, CE 3.0, VAMP/ECP)
        └── @trx-advisory                (Situational tradeoffs & counsel)
        │
        ▼
  @trx-roadmap build                     (phased Quick Wins → Structural → Strategic backlog)
        │  ├─► [Optional, on request] @trx-fix fix    (one bounded, tested code fix)
        │  └─► Hand off larger engineering work to @ai-director / @x-director
        ▼
  @trx-review monthly | quarterly        (score adopted improvements, lift, source freshness)
```

## Coverage Tracking (`.work.trx/coverage.md`)

`.work.trx/coverage.md` records which layers and operational surfaces have been evaluated, the latest dated report path, and open finding counts (`P0`–`P3`). Updating `coverage.md` improves team visibility; an unevaluated row **never** blocks any skill.
