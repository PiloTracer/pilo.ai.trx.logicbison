---
name: trx-compliance-geo
description: >-
  Layer 2 (Jurisdiction & Sanctions) payment evaluation grounded in OFAC
  Sanctions Programs, FATF Black/Grey Lists, EBA PSD2/SCA RTS, Nacha Operating
  Rules (US ACH in & out), and US Durbin debit routing awareness. Strictly
  non-blocking; read-only on app code; never conflates statutory law with card
  network or processor policies. Covers other countries through the global
  jurisdiction atlas (licensing, authentication, safeguarding, data, local
  rails). Use trx-compliance-geo evaluate, region - <country>, licensing,
  sanctions, sca, ach, or status.
---

# trx-compliance-geo — Layer 2 Jurisdiction & Sanctions Evaluation (`[L2: Jurisdiction]`)

**Rule Layer:** Layer 2 — Jurisdiction & Sanctions (`standards/20261231-LAYER2-JURISDICTION-SANCTIONS-STANDARD.md`)
**Primary Sources (Grade A — `docs/sources/verified-sources.md` § Layer 2):**
- [OFAC Sanctions Programs (U.S. Treasury)](https://ofac.treasury.gov/)
- [FATF Black & Grey Lists](https://www.fatf-gafi.org/en/countries/black-and-grey-lists.html)
- [EBA — PSD2 / Strong Customer Authentication (SCA)](https://www.eba.europa.eu/)
- [Nacha Operating Rules](https://www.nacha.org/rules)
- **Every other country:** `docs/sources/global-jurisdictions.md` (regulators and instruments by region, with a check mark per row)
**Playbooks:** `concepts/sanctions-aml-screening/prompt.md` (`TRX-05`), `concepts/sca-exemption-optimization/prompt.md` (`TRX-04`), `concepts/ach-bank-rails/prompt.md` (`TRX-06`)

**Contracts (binding):**
- **Non-blocking advisory contract** (`skills/SKILL_DEPENDENCIES.md`): zero prerequisite gates; runs even when operating jurisdictions are undeclared (flags missing geo scope as `Unknown` and evaluates observable screening/auth/ACH code).
- **Document clarity contract** (`skills/SKILL_DEPENDENCIES.md`): applies to reports written to `.work.trx/reports/YYYYMMDD-layer2-jurisdiction-compliance.md`.
- **Operator handoff contract** (`skills/SKILL_DEPENDENCIES.md`): mandatory close on every response.
- **Strict Layer Boundary:** evaluate ONLY statutory/regulatory/clearing-house obligations (`[L2: Jurisdiction]`). Never cite Stripe Restricted Businesses (`L4`) or Visa Core Rules (`L3`) as statutory law. Never quote a memorized OFAC/FATF country list — direct live verification against the primary portals.

---

## Parse invocation

| User says | Mode |
|-----------|------|
| `@trx-compliance-geo evaluate` | Full Layer 2 evaluation across OFAC, FATF, EBA PSD2/SCA, US Nacha ACH, and US Durbin/regional rules |
| `@trx-compliance-geo region - <country or region>` | Evaluate one country or region with the nine atlas questions: licence, safeguarding, authentication, AML/sanctions, data, consumer rules, local rails, resilience, FX/tax |
| `@trx-compliance-geo licensing` | Map who holds or controls funds at each step and which licence, registration or exclusion that suggests per country, for counsel to confirm |
| `@trx-compliance-geo sanctions` | Focused OFAC sanctions & FATF Black/Grey list inbound/outbound screening and EDD architecture evaluation |
| `@trx-compliance-geo sca` | Focused EEA PSD2 / Strong Customer Authentication scope, exemption utilization, and soft-decline fallback evaluation |
| `@trx-compliance-geo ach` | Focused US Nacha ACH inbound debit (`WEB`/`PPD`/`CCD`), account validation, return-code governance, outbound direct deposit, and Durbin routing evaluation |
| `@trx-compliance-geo status` | Read-only summary of Layer 2 coverage, `.work.trx/reference/JURISDICTION_SCOPE.md`, and open `[L2: Jurisdiction]` findings |

**Default:** `evaluate`.

---

## Evaluation Steps

1. **Inspect Operating Corridors:** load `.work.trx/reference/JURISDICTION_SCOPE.md` if present, plus inspect country/currency/geo/tax/KYC logic in the codebase. Mark undeclared regions `Unknown` without stopping.
   - For each country beyond the US and EEA, load only its section of `docs/sources/global-jurisdictions.md` and work through the nine questions. Cite only `Read` rows as Grade A. For `Extract`, `Portal` and `Manual` rows, open the primary source first or mark the claim `Unverified`.
   - Atlas sections follow the operator's priority order: Costa Rica, Latin America, Europe, Asia, United States. Costa Rica has its own section covering card fee caps, online authentication, SINPE Móvil, PSP safeguarding and personal data.
   - A country not in the atlas is `Unknown`, never "no rules apply". Name the likely regulator and propose `@trx-sources add`.
   - Check the atlas change calendar. Report rules as **in force**, **adopted but not yet applicable** (with the date) or **proposed**; never mix them.
   - Trace the flow of funds: whoever receives, holds or redirects another party's money may need a licence. State the facts and the question for counsel, not a legal conclusion.
2. **OFAC Sanctions Screening (Inbound & Outbound):**
   - Check onboarding, checkout, and outbound payout pipelines for dynamic country/region + SDN entity screening covering payer, payee, beneficial owners, billing/shipping/payout bank country, and IP signals.
   - Flag hardcoded static country blocklists as `P1` staleness risk; flag unscreened outbound cross-border payouts as `P0`/`P1` advisory risk. Direct live verification against https://ofac.treasury.gov/.
3. **FATF Black & Grey List Controls (AML / KYC / EDD):**
   - Verify whether risk tiers distinguish FATF Black List (Call for Action) vs. Grey List (Increased Monitoring) and treat them differently: EDD for call-for-action jurisdictions; risk-based treatment for grey-listed ones. FATF does **not** call for EDD on grey-listed jurisdictions and does not envisage de-risking; flag blanket grey-list blocking as an avoidable loss. Check separately whether local law (for example the EU high-risk third-country list) demands more.
   - Confirm updates track FATF's 3x/year plenaries dynamically (https://www.fatf-gafi.org/en/countries/black-and-grey-lists.html).
4. **EEA PSD2 / Strong Customer Authentication (EBA RTS):**
   - Evaluate two-leg EEA scope detection vs. one-leg-out (OLO) handling.
   - Evaluate lawful exemption usage (MIT / fixed recurring with initial SCA mandate, TRA, low-value, corporate) and **mandatory soft-decline challenge fallback** (`authentication_required` → step up to 3DS 2.2+ rather than hard-failing checkout).
   - Check dynamic linking (authenticated amount & payee match captured amount).
5. **U.S. Nacha Operating Rules (ACH In & Out) & Durbin Awareness:**
   - Inbound debits: explicit authorization capture/retention, mandatory `WEB` debit **account validation prior to first use**, micro-entry hygiene, return-code classification (`R05`/`R07`/`R10`/`R11`/`R29` unauthorized vs. `R02`/`R03`/`R04` admin vs. `R01` NSF), immediate stop-retry on unauthorized/closed accounts, and settlement-finality holds before releasing irreversible goods/payouts.
   - Outbound direct deposits: bank-account encryption, step-up verification on payout bank changes (ATO/BEC defense).
   - U.S. Durbin (Reg II): note dual-network PINless debit routing opportunity for material U.S. debit volume.
   - Statutory surcharging check: flag statutory bans (e.g., EEA/UK consumer surcharging ban, restricted U.S. states) before any `[L3: Network]` surcharging analysis.
6. **Persist & Report:** write `.work.trx/reports/YYYYMMDD-layer2-jurisdiction-compliance.md` (when `.work.trx/` exists), update `JURISDICTION_SCOPE.md`, `findings-register.md`, `RECOMMENDATIONS.md`, and `coverage.md` Layer 2 row. Include explicit legal disclaimer: *engineering & operational advisory grounded in regulator publications — not formal legal counsel; confirm statutory/sanctions program obligations with qualified legal counsel.*

---

## Completion

- Close per the **Operator handoff contract** in `skills/SKILL_DEPENDENCIES.md`.
