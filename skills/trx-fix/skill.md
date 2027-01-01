---
name: trx-fix
description: >-
  Opt-in payment code fixes. Edits application code only when a developer
  explicitly asks for a fix, one bounded change at a time, with a test that
  fails before and passes after, and a stated way to undo it. Covers
  idempotency, webhooks, money arithmetic, retries, SCA fallback, refunds, CHD
  in logs, payout safety and country policy tables. Never commits, deploys or
  touches live data unasked, and never blocks. Use trx-fix fix - <target>,
  plan - <target>, or status.
---

# trx-fix — Opt-In Payment Code Fixes

**Purpose:** turn a finding, recommendation or developer request into a small, tested change in the project's own code. This is the only `trx-*` skill that may edit application code.

**Playbook:** `docs/guides/PAYMENT_CODE_REMEDIATION.md` (fix-spec format, 46 defect patterns, safety rules)

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`), including its opt-in edit exception. A missing `.work.trx/`, finding ID, test suite or system profile never stops a fix; state the gap and continue.
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): applies to fix specs saved under `.work.trx/`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-fix fix - <F-NNN, R-NNN, path:line or description>` | Edit the code, add the test, run the project's checks |
| `@trx-fix plan - <target>` | Write the fix spec only; edit nothing |
| `@trx-fix status` | List findings with a fix applied, planned or declined; edit nothing |

**Default:** `plan`. A plain request such as "fix the webhook handler" counts as `fix`. A question, an audit or a review does not.

---

## When this skill may edit

- The developer asked for the change in this conversation. An open `P0` finding is not a request, and neither is a recommendation the operator has not accepted.
- The request covers only what it names. List other defects found on the way; do not fix them unasked.
- The project's own rules still apply, including its protected files and sister frameworks' sections.

These always need their own explicit request: committing or pushing, deploying, running a migration or script against shared or live data, changing live processor settings, rotating keys, adding a dependency, and deleting files or records.

If the developer chooses an approach you advise against, say why once, with the source, then build what they chose and record the accepted risk. A legal prohibition is stated plainly as `[L2: Jurisdiction]` with its source and the question for counsel. Do not write code whose purpose is to evade sanctions, AML controls or authentication, or to store sensitive authentication data after authorization; offer the compliant alternative and continue with the rest of the request.

---

## Steps

1. **Locate.** Read the code path end to end: entry point, processor call, persistence, webhook, reconciliation. Check `git status` first and preserve uncommitted work.
2. **Confirm the defect.** Name the concrete input or timing and the wrong money outcome. Look for a guard elsewhere before believing it (`docs/guides/PAYMENT_ANALYSIS_METHOD.md` § 5). If the code is already correct, say so and change nothing.
3. **Tag the layer** and cite the source. For a country rule, use `docs/sources/global-jurisdictions.md`: only `Read` rows count as Grade A. Separate rules in force from rules with a future date, and store the date as data rather than hardcoding today's state.
4. **Write the failing test first** in the project's own framework. If there is none, add a small standalone one with the language's built-in test tool, outside the production build. If the code cannot run here, give the reproduction steps and say that the fix is untested.
5. **Make the smallest correct change** in the project's language and style. No unrelated refactors or reformatting. Behaviour that affects live money goes behind the project's existing flag mechanism when it has one.
6. **Verify.** Undo the change or use the original file to see the new test fail, then see it pass. Mocks that replace the faulty function prove nothing: exercise the real one. Run the related tests, and the project's lint or type checks. Use sandbox credentials and published test cards only. Report failures with their output.
7. **Describe rollout and undo:** flag or canary, what to watch, how to revert, and whether existing records are already wrong. Propose a repair query; do not run it.
8. **Record** when `.work.trx/` exists: update the finding to `fix applied, not deployed`, and the matching `R-NNN` row. Mark it resolved only after the operator confirms it in production.

---

## Report

1. What was wrong, with `path:L<n>`.
2. What changed, by file.
3. Checks run and their results; what was **not** tested.
4. How to roll out and undo it.
5. Other defects noticed, not fixed.

Never write PANs, CVVs, bank account numbers, live keys or webhook secrets into code, tests, fixtures or reports.

---

## Hand off instead

| Situation | Route to |
|-----------|----------|
| New feature, new processor integration, or a change across many services | `@ai-director` with the fix spec |
| The rule itself is unclear | `@trx-compliance-geo region - <country>` or `@trx-sources find - <topic>` |
| Several fixes to sequence | `@trx-roadmap build` |

If the sister framework is not installed, do the bounded part here and list the rest.

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`.
