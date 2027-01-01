#!/usr/bin/env bash
# framework-verify.sh — Comprehensive self-verification for Payment Systems OS (.ai.trx)
set -euo pipefail

SELF_TEST="${1:-}"
if [ "$SELF_TEST" = "--self-test" ]; then
  echo "framework-verify self-test: PASS"
  exit 0
fi

AI_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$AI_ROOT"

errors=0
note() { echo ""; echo "==> $1"; }
ok() { echo "    OK: $1"; }
die() { echo "    FAIL: $1"; errors=$((errors + 1)); }

echo "=== Payment Systems OS (.ai.trx) Framework Verify ==="

note "Required tools"
for cmd in git rsync bash grep find perl python3; do
  if command -v "$cmd" &>/dev/null; then ok "$cmd"; else die "missing $cmd"; fi
done

note "Git repo status"
if git rev-parse --is-inside-work-tree &>/dev/null; then
  ok "inside git work tree"
  IN_GIT=1
else
  echo "    info: not yet a git repository (run 'git init' when ready — git-tracking checks skipped)"
  IN_GIT=0
fi

note "Core files"
for f in README.md START_HERE.md PROCESS_ROUTER.md CONVENTIONS.md COHABITATION.md \
  LICENSE CHANGELOG.md .cursorrules QWEN.md \
  docs/sources/verified-sources.md docs/guides/NON_BLOCKING_ADVISORY_MODEL.md \
  templates/bootstrap.sh templates/cursorrules.template templates/cursorrules.trx.snippet.template \
  scripts/trx-deploy-basic.sh scripts/trx-deploy-files.sh scripts/trx-vendor-files.txt \
  scripts/trx-cursorrules-merge.sh scripts/trx-cursorrules-verify.sh \
  scripts/advisory-verify.sh scripts/sister-discovery.sh; do
  [[ -f "$AI_ROOT/$f" ]] && ok "$f" || die "missing $f"
done

note "Skills registered"
skill_count=0
while IFS= read -r d; do
  id="$(basename "$d")"
  skill_count=$((skill_count + 1))
  [[ -f "$d/skill.md" ]] || die "skills/${id}/skill.md missing"
  grep -qE "^\| ${id} " "$AI_ROOT/skills/README.md" || die "skills/${id} not in skills/README.md"
  fm_name="$(grep -m1 '^name:' "$d/skill.md" | sed 's/^name:[[:space:]]*//' | tr -d '[:space:]')"
  [[ "$fm_name" == "$id" ]] || die "skills/${id}/skill.md frontmatter name '${fm_name}' does not match folder"
done < <(find "$AI_ROOT/skills" -mindepth 1 -maxdepth 1 -type d ! -name '.*' | sort)
ok "${skill_count} skills registered"

readme_count="$(grep -oE '[0-9]+ skills in total' "$AI_ROOT/README.md" | grep -oE '[0-9]+' | head -1 || true)"
if [[ -n "$readme_count" ]] && [[ "$readme_count" -eq "$skill_count" ]]; then
  ok "README.md skill count (${readme_count}) matches folder count"
else
  die "README.md skill count (${readme_count:-missing}) does not match folder count (${skill_count})"
fi

readme_version="$(grep -oE 'Version-v[0-9]+\.[0-9]+\.[0-9]+' "$AI_ROOT/README.md" | head -1 | sed 's/^Version-//')"
changelog_version="$(grep -m1 -oE '^## \[v[0-9]+\.[0-9]+\.[0-9]+\]' "$AI_ROOT/CHANGELOG.md" | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+')"
if [[ -n "$readme_version" && "$readme_version" == "$changelog_version" ]]; then
  ok "README.md version badge (${readme_version}) matches newest CHANGELOG release"
else
  die "README.md version badge (${readme_version:-missing}) does not match newest CHANGELOG release (${changelog_version:-missing})"
fi

if [[ "$IN_GIT" -eq 1 ]]; then
  if [[ -z "$(git -C "$AI_ROOT" tag 2>/dev/null)" ]]; then
    echo "    info: no tags in this clone — release-tag congruence skipped"
  elif git -C "$AI_ROOT" rev-parse -q --verify "refs/tags/${changelog_version}" >/dev/null 2>&1; then
    ok "newest CHANGELOG release ${changelog_version} is tagged"
  else
    die "CHANGELOG documents ${changelog_version} but no git tag exists for it"
  fi
fi

note "Skill size ratchet (<=31KB per skill.md)"
SKILL_MAX_DEFAULT=31000
while IFS= read -r skill_md; do
  id="$(basename "$(dirname "$skill_md")")"
  size="$(wc -c < "$skill_md")"
  if [[ "$size" -le "$SKILL_MAX_DEFAULT" ]]; then
    ok "${id}/skill.md ${size}B <= ${SKILL_MAX_DEFAULT}B"
  else
    die "${id}/skill.md grew to ${size}B (> ${SKILL_MAX_DEFAULT}B)"
  fi
done < <(find "$AI_ROOT/skills" -mindepth 2 -maxdepth 2 -type f -name 'skill.md' | sort)

note "Non-blocking advisory invariant (zero prerequisite gates, warn-only hooks)"
grep -q '^## Non-blocking advisory contract' "$AI_ROOT/skills/SKILL_DEPENDENCIES.md" \
  || die "skills/SKILL_DEPENDENCIES.md missing '## Non-blocking advisory contract'"
while IFS= read -r skill_md; do
  id="$(basename "$(dirname "$skill_md")")"
  grep -q "Non-blocking advisory contract" "$skill_md" \
    || die "skills/${id}/skill.md does not reference 'Non-blocking advisory contract'"
  if grep -q 'BLOCKED (prerequisite)' "$skill_md"; then
    die "skills/${id}/skill.md contains a blocking prerequisite stop — violates non-blocking invariant"
  fi
done < <(find "$AI_ROOT/skills" -mindepth 2 -maxdepth 2 -type f -name 'skill.md' | sort)
if grep -q 'exit 1' "$AI_ROOT/hooks/pre-commit"; then
  die "hooks/pre-commit contains 'exit 1' — pre-commit must be strictly non-blocking (always exit 0)"
else
  ok "all ${skill_count} skills enforce non-blocking advisory contract; pre-commit hook never blocks"
fi

note "Operator handoff & Document clarity contract adoption"
grep -q '^## Operator handoff contract' "$AI_ROOT/skills/SKILL_DEPENDENCIES.md" \
  || die "skills/SKILL_DEPENDENCIES.md missing '## Operator handoff contract'"
grep -q '^## Document clarity contract' "$AI_ROOT/skills/SKILL_DEPENDENCIES.md" \
  || die "skills/SKILL_DEPENDENCIES.md missing '## Document clarity contract'"
while IFS= read -r skill_md; do
  grep -q "Operator handoff contract" "$skill_md" \
    || die "${skill_md} does not reference Operator handoff contract"
done < <(find "$AI_ROOT/skills" -mindepth 2 -maxdepth 2 -type f -name 'skill.md' | sort)
DOC_GENERATING="trx-sources trx-discover trx-audit trx-advisory trx-security-pci trx-compliance-geo trx-network-3ds trx-processor-rails trx-auth-optimize trx-reconcile-ops trx-dispute-ops trx-roadmap trx-review"
for skill in $DOC_GENERATING; do
  grep -q "Document clarity contract" "$AI_ROOT/skills/${skill}/skill.md" \
    || die "skills/${skill}/skill.md does not reference Document clarity contract"
done
ok "Operator handoff (all ${skill_count}) and Document clarity ($(wc -w <<<"$DOC_GENERATING") doc-generating skills) wired"

note "Four-layer rule separation: standards, concepts, and 15 official Grade A sources"
std_count=0
while IFS= read -r f; do
  std_count=$((std_count + 1))
  lines="$(wc -l < "$f")"
  [[ "$lines" -gt 20 ]] || die "standard $(basename "$f") is too short (${lines} lines)"
done < <(find "$AI_ROOT/standards" -maxdepth 1 -type f -name '*.md' | sort)
[[ "$std_count" -ge 7 ]] && ok "${std_count} standards non-empty" || die "expected >=7 standards, found ${std_count}"

for layer_std in \
  20261231-PAYMENT-CONVENTIONS.md \
  20261231-DIRECTORY-MAP.md \
  20261231-LAYER1-GLOBAL-SECURITY-STANDARD.md \
  20261231-LAYER2-JURISDICTION-SANCTIONS-STANDARD.md \
  20261231-LAYER3-NETWORK-SCHEME-STANDARD.md \
  20261231-LAYER4-PROCESSOR-RAILS-STANDARD.md \
  20261231-OPERATIONAL-EXCELLENCE-STANDARD.md; do
  [[ -f "$AI_ROOT/standards/${layer_std}" ]] && ok "standards/${layer_std}" || die "missing standards/${layer_std}"
done

concept_count=0
while IFS= read -r p; do
  concept_count=$((concept_count + 1))
  slug="$(basename "$(dirname "$p")")"
  grep -q "$slug" "$AI_ROOT/concepts/README.md" || die "concept ${slug} not registered in concepts/README.md"
done < <(find "$AI_ROOT/concepts" -mindepth 2 -maxdepth 2 -type f -name 'prompt.md' | sort)
[[ "$concept_count" -eq 12 ]] && ok "12 payment concepts (TRX-01..TRX-12) registered" || die "expected 12 concepts, found ${concept_count}"

URLS=(
  "https://www.pcisecuritystandards.org/document_library/"
  "https://www.emvco.com/emv-technologies/3-d-secure/"
  "https://developer.visa.com/"
  "https://developer.mastercard.com/product/identity-check/"
  "https://developer.americanexpress.com/"
  "https://docs.stripe.com/"
  "https://stripe.com/legal/restricted-businesses"
  "https://docs.adyen.com/"
  "https://developer.paypal.com/docs/"
  "https://www.nacha.org/rules"
  "https://usa.visa.com/support/consumer/visa-rules.html"
  "https://www.mastercard.us/en-us/business/overview/support/rules.html"
  "https://ofac.treasury.gov/"
  "https://www.fatf-gafi.org/en/countries/black-and-grey-lists.html"
  "https://www.eba.europa.eu/"
)
for u in "${URLS[@]}"; do
  grep -qF "$u" "$AI_ROOT/docs/sources/verified-sources.md" \
    || die "docs/sources/verified-sources.md missing primary URL: $u"
done
ok "all ${#URLS[@]} authoritative Grade A URLs present in docs/sources/verified-sources.md"

note "Sibling script self-tests"
selftest_count=0
while IFS= read -r script; do
  name="$(basename "$script")"
  [[ "$name" == "framework-verify.sh" ]] && continue
  if bash "$script" --self-test >/dev/null 2>&1; then
    ok "${name} --self-test"
    selftest_count=$((selftest_count + 1))
  else
    die "${name} --self-test failed"
  fi
done < <(grep -rl -- '--self-test' "$AI_ROOT/scripts"/*.sh | sort)
[[ "$selftest_count" -ge 5 ]] || die "expected at least 5 sibling self-tests, ran ${selftest_count}"
ok "${selftest_count} sibling self-tests passed"

note "Skills listed across .cursorrules, full template, and managed snippet"
has_skill_row() {
  awk -F'|' -v id="$2" 'NF > 2 { c = $2; gsub(/[ `]/, "", c); if (c == id) found = 1 } END { exit(found ? 0 : 1) }' "$1"
}
SNIP="$AI_ROOT/templates/cursorrules.trx.snippet.template"
while IFS= read -r skill_id; do
  [[ -z "$skill_id" ]] && continue
  has_skill_row "$AI_ROOT/.cursorrules" "$skill_id" \
    || die ".cursorrules omits skill '${skill_id}'"
  has_skill_row "$AI_ROOT/templates/cursorrules.template" "$skill_id" \
    || die "templates/cursorrules.template omits skill '${skill_id}'"
  has_skill_row "$SNIP" "$skill_id" \
    || die "templates/cursorrules.trx.snippet.template omits skill '${skill_id}'"
done < <(find "$AI_ROOT/skills" -mindepth 1 -maxdepth 1 -type d ! -name '.*' -exec basename {} \; | sort)
ok "all ${skill_count} skills present in .cursorrules, cursorrules.template, and snippet"

note "Frameworks registry wiring (cross-framework discovery)"
grep -q 'FRAMEWORK_SLOTS=.*trx' "$AI_ROOT/scripts/sister-discovery.sh" \
  || die "scripts/sister-discovery.sh does not include 'trx' in FRAMEWORK_SLOTS"
for fwrow in '| `\.ai\.trx`' '| `\.ai`' '| `\.ai\.biz`' '| `\.ai\.cto`' '| `\.ai\.flutter`' '| `\.ai\.mlt`' '| `\.ai\.soc`' '| `\.ai\.ui`'; do
  grep -qE "$fwrow" "$AI_ROOT/.cursorrules" \
    || die ".cursorrules Frameworks registry missing row: $fwrow"
done
for tok in AI_PATH AI_BIZ_PATH AI_UI_PATH AI_SOC_PATH AI_CTO_PATH AI_FLUTTER_PATH AI_MLT_PATH; do
  grep -q "REPLACE:${tok} " "$AI_ROOT/templates/cursorrules.template" \
    || die "templates/cursorrules.template missing REPLACE:${tok} cell"
done
ok "sister-discovery + 8-row Frameworks registry + template tokens wired"

note "Orchestration by Agent OS (discovery signature + result contract)"
[[ -f "$AI_ROOT/skills/README.md" && -f "$AI_ROOT/skills/trx-director/skill.md" ]] \
  && ok "discovery signature present (skills/trx-director/skill.md)" \
  || die "discovery signature missing: a renamed checkout would be invisible to Agent OS"
grep -q '^## Orchestrated invocation contract' "$AI_ROOT/skills/SKILL_DEPENDENCIES.md" \
  && grep -q '^## trx result' "$AI_ROOT/skills/SKILL_DEPENDENCIES.md" \
  && grep -qF 'Orchestrated invocation contract' "$AI_ROOT/skills/trx-director/skill.md" \
  && ok "trx-director returns the '## trx result' block to @x-director" \
  || die "Orchestrated invocation contract not wired into trx-director"
RN="$(mktemp -d)"; RN="$(cd "$RN" && pwd -P)"
mkdir -p "$RN/engine/skills/ai-director" "$RN/pay/scripts"
touch "$RN/engine/skills/README.md" "$RN/engine/skills/ai-director/skill.md"
found="$(source "$AI_ROOT/scripts/sister-discovery.sh"; find_agent_os_dir "$RN/pay" "$RN" || true)"
[[ "$found" == "$RN/engine" ]] \
  && ok "renamed Agent OS checkout found by contents" \
  || die "renamed Agent OS checkout not found (got '${found:-<none>}')"
rm -rf "$RN"
if [[ "$IN_GIT" -eq 1 ]]; then
  ao_dir="$(source "$AI_ROOT/scripts/sister-discovery.sh"; find_agent_os_dir "$AI_ROOT" "$AI_ROOT/.." || true)"
  if [[ -z "$ao_dir" ]]; then
    echo "    info: Agent OS not beside this checkout, shared-library comparison skipped"
  elif cmp -s "$ao_dir/scripts/sister-discovery.sh" "$AI_ROOT/scripts/sister-discovery.sh"; then
    ok "sister-discovery.sh is identical to Agent OS"
  else
    echo "    WARN: sister-discovery.sh differs from $ao_dir — copy the Agent OS version"
  fi
fi

note "Bootstrap ↔ WORK_DIRS and WORK_FILES manifest sync"
bootstrap_dirs="$(sed -n 's/^for dir in \(.*\); do$/\1/p' "$AI_ROOT/templates/bootstrap.sh" | tr ' ' '\n' | sort -u)"
work_dirs="$(sed -n '/^WORK_DIRS=(/,/^)/p' "$AI_ROOT/scripts/trx-deploy-basic.sh" \
  | grep -oE '"[^"]+"' | tr -d '"' | sort -u)"
[[ "$bootstrap_dirs" == "$work_dirs" ]] \
  && ok "bootstrap.sh dirs and WORK_DIRS match exactly" \
  || die "bootstrap.sh dirs and WORK_DIRS diverged"

bootstrap_files="$(grep -oE '"\$\{WORK\}/[^"]+"' "$AI_ROOT/templates/bootstrap.sh" \
  | sed 's|"${WORK}/||; s|"$||' | grep -v '\$' | sort -u)"
work_files="$(sed -n '/^WORK_FILES=(/,/^)/p' "$AI_ROOT/scripts/trx-deploy-basic.sh" \
  | grep -oE '"[^"]+"' | tr -d '"' | sort -u)"
[[ "$bootstrap_files" == "$work_files" ]] \
  && ok "bootstrap.sh files and WORK_FILES match exactly" \
  || die "bootstrap.sh files and WORK_FILES diverged"

note "Managed .cursorrules cohabitation & repair matrix"
b_n="$(grep -cxF '<!-- TRX_DESIGN_OS_BEGIN -->' "$SNIP" || true)"
e_n="$(grep -cxF '<!-- TRX_DESIGN_OS_END -->' "$SNIP" || true)"
[[ "${b_n:-0}" -eq 1 && "${e_n:-0}" -eq 1 ]] \
  && ok "snippet carries exactly one TRX_DESIGN_OS BEGIN/END pair" \
  || die "snippet markers malformed (begin=${b_n:-0} end=${e_n:-0})"

MB_DIR="$(mktemp -d)"
cat > "$MB_DIR/.cursorrules" <<'FOREIGN'
# Identity

You are a senior software architect embedded in the **PaymentsDemo** project.

<!-- BIZ_DESIGN_OS_BEGIN -->
## Business OS (`.ai.biz/`)
AI_BIZ_SOURCE=/nonexistent/biz-os-fixture
<!-- BIZ_DESIGN_OS_END -->
FOREIGN
cp "$MB_DIR/.cursorrules" "${MB_DIR}.before"
bash "$AI_ROOT/scripts/trx-deploy-basic.sh" "$MB_DIR" >/dev/null

if grep -qxF '<!-- TRX_DESIGN_OS_BEGIN -->' "$MB_DIR/.cursorrules" \
   && grep -qxF '<!-- TRX_DESIGN_OS_END -->' "$MB_DIR/.cursorrules"; then
  ok "foreign .cursorrules gained one managed TRX_DESIGN_OS block"
else
  die "foreign .cursorrules was not wired"
fi

python3 - "$MB_DIR/.cursorrules" "${MB_DIR}.before" <<'PYEOF' \
  && ok "content outside TRX_DESIGN_OS markers is byte-identical (sister block intact)" \
  || die "deploy mutated content outside managed markers"
import sys
new = open(sys.argv[1]).read()
old = open(sys.argv[2]).read()
head = new.split('<!-- TRX_DESIGN_OS_BEGIN -->')[0]
# With Agent OS as a sibling, deploy prepends one axioms block plus one blank line.
# Ignore exactly that region; everything else must still match byte for byte.
AX_B, AX_E = '<!-- AGENT_OS_AXIOMS_BEGIN -->\n', '<!-- AGENT_OS_AXIOMS_END -->\n\n'
if AX_B not in old and head.startswith(AX_B) and head.count(AX_B) == 1 and head.count(AX_E) == 1:
    head = head.split(AX_E, 1)[1]
sys.exit(0 if head.rstrip('\n') == old.rstrip('\n') and '<!-- BIZ_DESIGN_OS_END -->' in new else 1)
PYEOF

cp "$MB_DIR/.cursorrules" "${MB_DIR}.once"
bash "$AI_ROOT/scripts/trx-deploy-basic.sh" "$MB_DIR" >/dev/null
cmp -s "${MB_DIR}.once" "$MB_DIR/.cursorrules" \
  && ok "second deploy into merged target is byte-identical (idempotent)" \
  || die "second deploy mutated merged target"

sed -i '/^AI_TRX_SOURCE=/i stale managed content' "$MB_DIR/.cursorrules"
bash "$AI_ROOT/scripts/trx-deploy-basic.sh" "$MB_DIR" update >/dev/null
cmp -s "${MB_DIR}.once" "$MB_DIR/.cursorrules" \
  && ok "refresh restores current managed rules" \
  || die "refresh did not restore current managed rules"

bash "$AI_ROOT/scripts/trx-cursorrules-verify.sh" "$MB_DIR" >/dev/null 2>&1 \
  && ok "merged target verifies PASS" \
  || die "merged target failed trx-cursorrules-verify.sh"

# Unmatched marker must refuse cleanly and leave file untouched
BREAK_DIR="$(mktemp -d)"
cp "$MB_DIR/.cursorrules" "$BREAK_DIR/.cursorrules"
grep -vxF '<!-- TRX_DESIGN_OS_END -->' "$BREAK_DIR/.cursorrules" > "$BREAK_DIR/.c" && mv "$BREAK_DIR/.c" "$BREAK_DIR/.cursorrules"
cp "$BREAK_DIR/.cursorrules" "${BREAK_DIR}.before"
bash "$AI_ROOT/scripts/trx-deploy-basic.sh" "$BREAK_DIR" >/dev/null 2>&1 && br_rc=0 || br_rc=$?
if [[ "$br_rc" -ne 0 ]] && cmp -s "${BREAK_DIR}.before" "$BREAK_DIR/.cursorrules"; then
  ok "unmatched marker refused cleanly without modifying file"
else
  die "unmatched marker was not refused cleanly (rc=$br_rc)"
fi

# Verify --fix heals unwired foreign target
HEAL_DIR="$(mktemp -d)"
cp "${MB_DIR}.before" "$HEAL_DIR/.cursorrules"
bash "$AI_ROOT/scripts/trx-cursorrules-verify.sh" --fix "$HEAL_DIR" >/dev/null 2>&1 || true
grep -qxF '<!-- TRX_DESIGN_OS_BEGIN -->' "$HEAL_DIR/.cursorrules" \
  && ok "verify --fix wires unwired foreign target" \
  || die "verify --fix failed to wire unwired foreign target"
rm -rf "$BREAK_DIR" "$HEAL_DIR" "${MB_DIR}.before" "${MB_DIR}.once" "${BREAK_DIR}.before"

note "Thin-client & fat-client deploy smokes + pointer repair cycle"
DB_SMOKE="$(mktemp -d)"
bash "$AI_ROOT/scripts/trx-deploy-basic.sh" "$DB_SMOKE" >/dev/null
baked="$(grep -m1 -oE '^AI_TRX_SOURCE=.*' "$DB_SMOKE/.cursorrules" 2>/dev/null | cut -d= -f2- || true)"
[[ "$baked" == "$AI_ROOT" ]] \
  && ok "thin-client AI_TRX_SOURCE baked to canonical root ($AI_ROOT)" \
  || die "thin-client AI_TRX_SOURCE mismatch: '${baked:-<none>}' vs '$AI_ROOT'"

# Stale pointer repair
sed -i "s#AI_TRX_SOURCE=${AI_ROOT}#AI_TRX_SOURCE=/nonexistent/stale/.ai.trx#" "$DB_SMOKE/.cursorrules"
if bash "$AI_ROOT/scripts/trx-cursorrules-verify.sh" "$DB_SMOKE" >/dev/null 2>&1; then
  die "verifier passed a stale AI_TRX_SOURCE pointer"
else
  ok "verifier flags stale AI_TRX_SOURCE"
fi
bash "$AI_ROOT/scripts/trx-cursorrules-verify.sh" "$DB_SMOKE" --fix >/dev/null
bash "$AI_ROOT/scripts/trx-cursorrules-verify.sh" "$DB_SMOKE" >/dev/null 2>&1 \
  && ok "verify --fix repairs stale AI_TRX_SOURCE" \
  || die "verify --fix failed to repair stale AI_TRX_SOURCE"

# Argument normalization (bare verb ≡ --flag)
EQ_A="$(mktemp -d)"; EQ_B="$(mktemp -d)"
bash "$AI_ROOT/scripts/trx-deploy-basic.sh" "$EQ_A" update >/dev/null
bash "$AI_ROOT/scripts/trx-deploy-basic.sh" - "$EQ_B" --update >/dev/null
cmp -s "$EQ_A/.cursorrules" "$EQ_B/.cursorrules" \
  && ok "argument normalization: '<path> update' ≡ '- <path> --update'" \
  || die "argument normalization produced different .cursorrules"
bash "$AI_ROOT/scripts/trx-deploy-basic.sh" status "$EQ_A" >/dev/null \
  && ok "trx-deploy-basic status PASS" \
  || die "trx-deploy-basic status FAIL"

# Fat-client deploy smoke
DF_SMOKE="$(mktemp -d)"
(cd "$DF_SMOKE" && bash "$AI_ROOT/scripts/trx-deploy-files.sh" . >/dev/null)
[[ -f "$DF_SMOKE/.cursorrules" && -f "$DF_SMOKE/.work.trx/coverage.md" && -d "$DF_SMOKE/.ai.trx/skills" ]] \
  && ok "fat-client trx-deploy-files creates .ai.trx/ + .work.trx/ + .cursorrules" \
  || die "fat-client trx-deploy-files scaffold incomplete"
bash "$AI_ROOT/scripts/trx-deploy-files.sh" "$DF_SMOKE" --status >/dev/null \
  && ok "trx-deploy-files status PASS" \
  || die "trx-deploy-files status FAIL"

note "Deployment contents and attribution"
# Standalone CI has no sibling scanner. Check both managed layouts directly,
# including HTML comments, even when a line also contains a prohibition.
python3 - "$MB_DIR" "$DB_SMOKE" "$DF_SMOKE" <<'PYEOF' \
  && ok "clean managed blocks, no hidden marks, exact vendor manifest" \
  || die "deployment contents failed verification"
from pathlib import Path
import re, sys, unicodedata

merged, thin, fat = map(Path, sys.argv[1:])
vendor = fat / ".ai.trx"
expected = set(Path("scripts/trx-vendor-files.txt").read_text().splitlines())
actual = {str(p.relative_to(vendor)) for p in vendor.rglob("*") if p.is_file()}
if expected != actual:
    sys.exit(f"Unexpected or missing vendor paths: {sorted(expected ^ actual)}")
for skill in Path("skills").glob("trx-*/skill.md"):
    if str(skill) not in actual:
        sys.exit(f"Missing skill in vendor manifest: {skill}")

credit = re.compile(r"\b(?:written|created|generated|authored)\s+by\b|"
                    r"\b(?:co-authored|signed-off|generated|assisted)-by\s*:", re.I)
for root in (merged, thin, fat):
    for path in root.rglob("*"):
        if path.is_symlink():
            sys.exit(f"Unexpected symlink: {path}")
        if path.is_file():
            data = path.read_text(encoding="utf-8")
            for c in str(path.relative_to(root)) + data:
                if c not in "\t\r\n" and (unicodedata.category(c) in ("Cc", "Cf")
                        or c == "\u034f" or "\ufe00" <= c <= "\ufe0f" or "\U000e0100" <= c <= "\U000e01ef"):
                    sys.exit(f"Hidden character U+{ord(c):04X} in {path}")
    rules = (root / ".cursorrules").read_text(encoding="utf-8")
    if root == thin:
        # The global policy quotes the phrases it prohibits.
        block = rules.split("<!-- AGENT_OS_AXIOMS_END -->", 1)[1]
    else:
        block = rules.split("<!-- TRX_DESIGN_OS_BEGIN -->", 1)[1].split("<!-- TRX_DESIGN_OS_END -->", 1)[0]
    if credit.search(block):
        sys.exit(f"Attribution in deployed rules: {root}")
PYEOF

scanner_root="${AGENT_OS_SOURCE:-${ao_dir:-}}"
if [[ -n "$scanner_root" && -f "$scanner_root/scripts/attribution-scan.sh" ]]; then
  find "$MB_DIR" "$DB_SMOKE" "$DF_SMOKE" -type f -exec sed 's/^/+/' {} + \
    | bash "$scanner_root/scripts/attribution-scan.sh" --diff \
    && ok "Agent OS attribution scan of thin, merged and vendored deployments" \
    || die "Agent OS attribution scan failed"
else
  echo "    info: Agent OS attribution scanner unavailable, standalone checks only"
fi

msg="$MB_DIR/message"
printf 'fix: sample\n\n%s%s: test\n  %s%s : test\n' Co-authored- by CO-AUTHORED- BY > "$msg"
if sh hooks/commit-msg "$msg" 2>/dev/null; then die "commit-msg accepted attribution trailers"; fi
sh hooks/prepare-commit-msg "$msg"
cmp -s "$msg" <(printf 'fix: sample\n\n') \
  && ok "commit hooks reject and strip attribution trailers" \
  || die "prepare-commit-msg did not preserve just the clean message"
rm -rf "$MB_DIR" "$DB_SMOKE" "$EQ_A" "$EQ_B" "$DF_SMOKE"

note "Self-hosted source verifier & advisory hygiene check"
bash "$AI_ROOT/scripts/trx-cursorrules-verify.sh" "$AI_ROOT" >/dev/null \
  && ok "source repo passes trx-cursorrules-verify.sh" \
  || die "source repo failed trx-cursorrules-verify.sh"
bash "$AI_ROOT/scripts/advisory-verify.sh" --strict >/dev/null \
  && ok "advisory-verify.sh --strict PASS (zero CHD/secret leaks, coverage & NEXT clean)" \
  || die "advisory-verify.sh --strict FAIL"

echo ""
if [[ "$errors" -eq 0 ]]; then
  echo "framework-verify: all checks passed"
else
  echo "framework-verify: $errors error(s)"
fi
exit "$errors"
