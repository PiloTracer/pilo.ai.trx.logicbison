#!/usr/bin/env bash
# trx-deploy-basic.sh — Thin-client bootstrap of Payment Systems OS (.ai.trx)
# into a target project (non-destructive, zero blocking gates).
#
# Usage:
#   bash scripts/trx-deploy-basic.sh <target-path>
#   bash scripts/trx-deploy-basic.sh [status] [target-path]
#   bash scripts/trx-deploy-basic.sh <target-path> [--update]
#   bash scripts/trx-deploy-basic.sh <target-path> [--no-merge]
#   bash scripts/trx-deploy-basic.sh <target-path> [--force confirm-overwrite-cursorrules]
#   TRX_SOURCE=/abs/path/to/source bash scripts/trx-deploy-basic.sh <target-path>
set -euo pipefail

MODE=""
RAW_TARGET=""
CONFIRM_OVERWRITE=0
NO_MERGE=0
for arg in "$@"; do
  [[ "$arg" == "-" || "$arg" == "--" ]] && continue
  tok="${arg#--}"
  case "$tok" in
    status|update|force|skip) MODE="$tok" ;;
    merge|merge-block) MODE="merge" ;;
    no-merge) NO_MERGE=1 ;;
    confirm-overwrite-cursorrules) CONFIRM_OVERWRITE=1 ;;
    /*|./*|../*|~*|*/*|.)
      if [[ -z "$RAW_TARGET" ]]; then RAW_TARGET="$arg"
      else echo "ERROR: multiple target paths: '$RAW_TARGET' and '$arg'" >&2; exit 2; fi ;;
    *) echo "ERROR: unknown argument: $arg" >&2
       echo "Usage: $0 [status] <target-path> [--force confirm-overwrite-cursorrules|--update|--no-merge]" >&2
       exit 2 ;;
  esac
done
[[ "$NO_MERGE" -eq 1 && -z "$MODE" ]] && MODE="skip"
MODE="${MODE:-merge}"
if [[ -z "$RAW_TARGET" ]]; then
  if [[ "$MODE" == "status" ]]; then
    RAW_TARGET="."
  else
    echo "Usage: $0 [status] <target-path> [--force|--update|--no-merge]" >&2
    exit 2
  fi
fi

if [[ -n "${TRX_SOURCE:-}" ]]; then
  TRX_ROOT="$(cd "$TRX_SOURCE" && pwd -P)"
else
  TRX_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
fi
MERGE_SH="${TRX_ROOT}/scripts/trx-cursorrules-merge.sh"

if [[ "$MODE" == "status" ]]; then
  if [[ "$RAW_TARGET" == "." || "$RAW_TARGET" == "$PWD" ]]; then
    DEST_ROOT="$(pwd -P)"
  else
    DEST_ROOT="$(cd "$RAW_TARGET" && pwd -P)"
  fi
  CURS_DEST="${DEST_ROOT}/.cursorrules"
  status_rc=0
  echo "=== trx-deploy-basic status → $DEST_ROOT ==="
  if [[ -f "$CURS_DEST" ]]; then
    TRX_SOURCE="$TRX_ROOT" bash "$TRX_ROOT/scripts/trx-cursorrules-verify.sh" "$DEST_ROOT" || status_rc=$?
  else
    echo "  .cursorrules: MISSING"
    status_rc=1
  fi
  if [[ -f "$CURS_DEST" ]]; then
    echo "  .cursorrules block: $(bash "$MERGE_SH" "$DEST_ROOT" --state 2>/dev/null || echo unknown) (managed region: TRX_DESIGN_OS_BEGIN/END)"
  fi
  [[ -d "${DEST_ROOT}/.work.trx/context" ]] && echo "  .work.trx/: present" || echo "  .work.trx/: missing"
  [[ -d "${DEST_ROOT}/.ai.trx/skills" ]] && echo "  local .ai.trx/skills/: present (WARN — fat-client leak)" || echo "  local .ai.trx/skills/: absent (thin-client ok)"
  exit "$status_rc"
fi

if [[ "$RAW_TARGET" == "." || "$RAW_TARGET" == "$PWD" ]]; then
  DEST_ROOT="$(pwd -P)"
else
  DEST_ROOT="$(cd "$RAW_TARGET" && pwd -P)"
fi

if [[ ! -d "$DEST_ROOT" ]]; then
  echo "ERROR: target directory does not exist: $DEST_ROOT" >&2
  exit 1
fi

TPL_CURS="${TRX_ROOT}/templates/cursorrules.template"
if [[ ! -f "$TPL_CURS" ]]; then
  echo "ERROR: source framework missing templates/cursorrules.template at $TRX_ROOT" >&2
  exit 1
fi
if [[ ! -d "${TRX_ROOT}/skills" ]]; then
  echo "ERROR: source framework missing skills/ directory at $TRX_ROOT" >&2
  exit 1
fi

CURS_DEST="${DEST_ROOT}/.cursorrules"
# Must stay in sync with templates/bootstrap.sh and skills/trx-bootstrap/skill.md.
WORK_FILES=(
  "README.md" "coverage.md"
  "context/HANDOFF.md" "plans/NEXT.md" "plans/UNKNOWNS.md"
  "system/README.md" "system/system-profile.md" "system/flow-map.md"
  "findings/findings-register.md" "recommendations/RECOMMENDATIONS.md"
  "research/sources.md"
  "reference/PROCESSOR_MATRIX.md" "reference/JURISDICTION_SCOPE.md"
)
WORK_DIRS=(
  "context" "plans" "system" "findings" "recommendations"
  "reports" "research" "reference" "drafts"
)

echo "=== trx-deploy-basic (Payment Systems OS) → $DEST_ROOT (thin-client bootstrap) ==="
echo "  source: $TRX_ROOT"
echo "  mode:   $MODE"

if [[ -d "${DEST_ROOT}/.ai.trx/skills" ]]; then
  echo "  WARN: target has local .ai.trx/skills/ directory (fat-client leak)"
  if [[ "$MODE" != "force" ]]; then
    echo "  Use --force to accept mixed state, or remove local .ai.trx/ first."
    exit 1
  fi
fi

subst_cursorrules() {
  local TRX_ROOT_ESC="${TRX_ROOT//\//\\/}"
  local SIBLING_PARENT tmpfile
  SIBLING_PARENT="$(cd "$TRX_ROOT/.." && pwd)"
  tmpfile="$(mktemp)"

  # Step 1: substitute AI_TRX_SOURCE
  perl -pe "s/AI_TRX_SOURCE=REPLACE_BASICSOURCE/AI_TRX_SOURCE=${TRX_ROOT_ESC}/" "$TPL_CURS" > "$tmpfile"

  # Step 2: discover and fill sister framework paths
  if [[ -f "${TRX_ROOT}/scripts/sister-discovery.sh" ]]; then
    # shellcheck source=/dev/null
    source "${TRX_ROOT}/scripts/sister-discovery.sh"
    local fw
    for fw in $FRAMEWORK_SLOTS; do
      [[ "$fw" == "trx" ]] && continue
      local token_upper token fw_dir_abs fw_esc
      token_upper="$(echo "$fw" | tr '[:lower:]' '[:upper:]')"
      token="REPLACE:AI_${token_upper}_PATH"
      fw_dir_abs="$(find_sister_dir "$TRX_ROOT" "$fw" "$SIBLING_PARENT" || true)"
      if [[ -n "$fw_dir_abs" ]]; then
        fw_esc="${fw_dir_abs//\//\\/}"
        perl -i -pe "s{${token} \\(default:? \\\`[^)]*\\)}{${fw_esc} (discovered at deploy time)}" "$tmpfile"
      fi
    done

    local ai_dir ai_esc
    ai_dir="$(find_agent_os_dir "$TRX_ROOT" "$SIBLING_PARENT" || true)"
    if [[ -n "$ai_dir" ]]; then
      ai_esc="${ai_dir//\//\\/}"
      perl -i -pe "s{REPLACE:AI_PATH \\(default:? \\\`[^)]*\\)}{${ai_esc} (discovered at deploy time)}" "$tmpfile"
    fi
  fi

  # Step 2b: self row substitution for thin-client targets
  perl -i -pe "s{^\| \`\.ai\.trx\` \(Payment Systems OS\) \| \`\@trx-director\` \| \*this directory\* \|}{| \`.ai.trx\` (Payment Systems OS) | \`\@trx-director\` | ${TRX_ROOT_ESC} (source root) |}" "$tmpfile"

  # Step 3: bake resolved script paths
  perl -i -pe "s{bash (?<!/)scripts/}{bash ${TRX_ROOT_ESC}/scripts/}g" "$tmpfile"

  cat "$tmpfile"
  rm -f "$tmpfile"
}

WROTE_TEMPLATE=0
write_cursorrules() {
  if [[ "$1" == "force" ]] || [[ ! -f "$CURS_DEST" ]]; then
    subst_cursorrules > "$CURS_DEST"
    WROTE_TEMPLATE=1
    echo "  cursorrules: wrote (subst AI_TRX_SOURCE=$TRX_ROOT)"
  else
    echo "  cursorrules: skip (exists)"
  fi
}

curs_state="none"
[[ -f "$CURS_DEST" ]] && curs_state="$(bash "$MERGE_SH" "$DEST_ROOT" --state 2>/dev/null || echo unknown)"
state_before="$curs_state"
echo "  cursorrules: state=${curs_state}"

if [[ "$MODE" == "force" ]]; then
  if [[ -f "$CURS_DEST" && "$CONFIRM_OVERWRITE" -ne 1 ]]; then
    echo "  REFUSED: --force would overwrite .cursorrules wholesale — pass confirm-overwrite-cursorrules explicitly or use update" >&2
    exit 1
  fi
  write_cursorrules force
else
  case "$curs_state" in
    none|absent)
      if [[ "$NO_MERGE" -eq 1 || "$MODE" == "skip" ]]; then
        echo "  cursorrules: skip (--no-merge) — existing .cursorrules untouched"
      elif [[ -f "$CURS_DEST" ]]; then
        bash "$MERGE_SH" "$DEST_ROOT" --layout thin | sed 's/^/  /'
      else
        write_cursorrules skip
      fi
      ;;
    present)
      if [[ "$MODE" == "update" ]]; then
        bash "$MERGE_SH" "$DEST_ROOT" --refresh --layout thin | sed 's/^/  /'
      else
        echo "  cursorrules: managed block already present — left as is (--update refreshes it)"
      fi
      ;;
    legacy)
      echo "  cursorrules: Payment Systems OS wired without markers — left as is"
      ;;
    unterminated)
      echo "  ERROR: unmatched Payment Systems OS marker in ${CURS_DEST} — repair by hand before re-running" >&2
      exit 1
      ;;
  esac
fi

# Refresh global axioms when Agent OS refresh-axioms.sh is co-located on host
# (gracefully skipped in standalone / CI checkouts where the template already carries them).
if [[ "$NO_MERGE" -eq 0 && -f "$CURS_DEST" ]]; then
  _ax_lib=""
  for _ax_cand in \
    "${TRX_ROOT}/scripts/lib/refresh-axioms.sh" \
    "${TRX_ROOT}/../pilo.ai.logicbison/scripts/lib/refresh-axioms.sh" \
    "${TRX_ROOT}/../.ai/scripts/lib/refresh-axioms.sh"
  do
    [[ -f "$_ax_cand" ]] || continue
    _ax_lib="$(cd "$(dirname "$_ax_cand")" && pwd -P)/refresh-axioms.sh"
    break
  done
  if [[ -n "$_ax_lib" ]]; then
    # shellcheck disable=SC1090
    source "$_ax_lib"
    apply_agent_os_axioms "$DEST_ROOT"
  else
    echo "  axioms: info — Agent OS refresh-axioms.sh not co-located; retaining template axioms block"
  fi
fi

# Step 2: .work.trx/ skeleton via bootstrap.sh (no-overwrite)
logf="$(mktemp)"
trap 'rm -f "${logf:-}"' EXIT
BOOTSTRAP_SKIP_CURSERRULES=1 REPO_ROOT="$DEST_ROOT" TRX_SOURCE="$TRX_ROOT" \
  bash "$TRX_ROOT/templates/bootstrap.sh" > "$logf" 2>&1 || { cat "$logf"; exit 1; }
grep -E '(created:|skip )' "$logf" | sed 's/^/  work: /' || true

[[ -f "$CURS_DEST" ]] && curs_state="$(bash "$MERGE_SH" "$DEST_ROOT" --state 2>/dev/null || echo unknown)"

if [[ "$MODE" == "update" ]] && [[ -f "$CURS_DEST" ]] && grep -qE 'AI_TRX_SOURCE=|TRX_DESIGN_OS_BEGIN' "$CURS_DEST"; then
  TRX_SOURCE="$TRX_ROOT" bash "$TRX_ROOT/scripts/trx-cursorrules-verify.sh" --fix --thin "$DEST_ROOT" || true
fi

if [[ "$MODE" == "update" ]]; then
  echo ""
  echo "=== update merge candidates ==="
  TPL_WORK="${TRX_ROOT}/templates/work"
  for f in "${WORK_FILES[@]}"; do
    src="${TPL_WORK}/${f}.template"
    dest="${DEST_ROOT}/.work.trx/${f}"
    [[ -f "$src" && -f "$dest" ]] || continue
    if ! cmp -s "$src" "$dest"; then
      echo "  merge: .work.trx/${f}  (target has user content — append new template sections only)"
    fi
  done
fi

echo ""
echo "=== Done: thin-client bootstrap (Payment Systems OS) → $DEST_ROOT ==="
echo "  source pointer: $(grep -oE 'AI_TRX_SOURCE=[^[:space:]`]*' "$CURS_DEST" 2>/dev/null | head -1 || echo '<unset>')"
echo "  .work.trx/: $([ -d "${DEST_ROOT}/.work.trx" ] && echo present || echo MISSING)"

echo ""
echo "=== post-deploy verification ==="
final_rc=0
TRX_SOURCE="$TRX_ROOT" bash "$TRX_ROOT/scripts/trx-cursorrules-verify.sh" "$DEST_ROOT" || final_rc=$?
if [[ "$final_rc" -ne 0 && "$MODE" == "update" ]]; then
  exit "$final_rc"
fi
