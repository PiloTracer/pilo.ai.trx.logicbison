#!/usr/bin/env bash
# trx-cursorrules-merge.sh — install / refresh the managed Payment Systems OS
# block in a consumer project's .cursorrules without touching anything outside
# the markers.
#
#   <!-- TRX_DESIGN_OS_BEGIN --> ...managed by this script...
#   <!-- TRX_DESIGN_OS_END -->
#
# Usage:
#   bash scripts/trx-cursorrules-merge.sh <target-root>
#   bash scripts/trx-cursorrules-merge.sh <target-root> --refresh
#   bash scripts/trx-cursorrules-merge.sh <target-root> --print
#   bash scripts/trx-cursorrules-merge.sh <target-root> --state
#   bash scripts/trx-cursorrules-merge.sh <target-root> --layout fat
#   TRX_SOURCE=/abs/path/to/source bash scripts/trx-cursorrules-merge.sh <target>
set -euo pipefail

BEGIN_MARK='<!-- TRX_DESIGN_OS_BEGIN -->'
END_MARK='<!-- TRX_DESIGN_OS_END -->'

MODE="merge"
LAYOUT="thin"
RAW_TARGET=""
USAGE="Usage: $0 <target-root> [--merge|--refresh|--print|--state] [--layout thin|fat]"
while [[ $# -gt 0 ]]; do
  arg="$1"; shift || true
  [[ "$arg" == "-" || "$arg" == "--" ]] && continue
  tok="${arg#--}"
  case "$tok" in
    merge|refresh|print|state) MODE="$tok" ;;
    thin|fat) LAYOUT="$tok" ;;
    layout|layout=*)
      if [[ "$tok" == layout=* ]]; then LAYOUT="${tok#layout=}"
      elif [[ $# -gt 0 ]]; then LAYOUT="$1"; shift
      else echo "ERROR: --layout needs a value (thin|fat)" >&2; echo "$USAGE" >&2; exit 2; fi ;;
    /*|./*|../*|~*|*/*|.)
      if [[ -z "$RAW_TARGET" ]]; then RAW_TARGET="$arg"
      else echo "ERROR: multiple target paths: '$RAW_TARGET' and '$arg'" >&2; exit 2; fi ;;
    *) echo "ERROR: unknown argument: $arg" >&2; echo "$USAGE" >&2; exit 2 ;;
  esac
done
case "$LAYOUT" in thin|fat) ;; *) echo "ERROR: unknown layout '$LAYOUT' (thin|fat)" >&2; echo "$USAGE" >&2; exit 2 ;; esac
[[ -n "$RAW_TARGET" ]] || { echo "$USAGE" >&2; exit 2; }

if [[ -n "${TRX_SOURCE:-}" ]]; then
  TRX_ROOT="$(cd "$TRX_SOURCE" && pwd -P)"
else
  TRX_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
fi

if [[ "$RAW_TARGET" == "." || "$RAW_TARGET" == "$PWD" ]]; then
  DEST_ROOT="$(pwd -P)"
else
  DEST_ROOT="$(cd "$RAW_TARGET" 2>/dev/null && pwd -P)" || {
    echo "ERROR: target directory does not exist: $RAW_TARGET" >&2; exit 2; }
fi
CURS="${DEST_ROOT}/.cursorrules"
SNIPPET_TPL="${TRX_ROOT}/templates/cursorrules.trx.snippet.template"

block_state() {
  [[ -f "$CURS" ]] || { echo none; return 0; }
  local n_begin n_end
  n_begin="$(grep -cxF "$BEGIN_MARK" "$CURS" 2>/dev/null || true)"
  n_end="$(grep -cxF "$END_MARK" "$CURS" 2>/dev/null || true)"
  n_begin="${n_begin:-0}"; n_end="${n_end:-0}"
  if [[ "$n_begin" -eq 1 && "$n_end" -eq 1 ]]; then echo present; return 0; fi
  if [[ "$n_begin" -gt 0 || "$n_end" -gt 0 ]]; then echo unterminated; return 0; fi
  if grep -qE 'AI_TRX_SOURCE=|^\| `?trx-audit`? \||^## Payment Systems OS \(`\.ai\.trx' "$CURS" 2>/dev/null; then
    echo legacy; return 0
  fi
  echo absent
}

render_block() {
  [[ -f "$SNIPPET_TPL" ]] || {
    echo "ERROR: source template missing: $SNIPPET_TPL" >&2; exit 2; }
  local rendered ptr
  rendered="$(mktemp)"; ptr="$(mktemp)"
  trap 'rm -f "${rendered:-}" "${ptr:-}"' RETURN

  if [[ "$LAYOUT" == "fat" ]]; then
    cat > "$ptr" <<EOF
**Payment Systems OS source (fat-client — vendored in this repo):** framework assets live at \`.ai.trx/\` in this repo; \`.work.trx/\` is local advisory memory. No remote source pointer is required.
EOF
  else
    cat > "$ptr" <<EOF
**Payment Systems OS source (thin-client — configured via \`@trx-deploy-basic\`):**

AI_TRX_SOURCE=REPLACE_BASICSOURCE

*(If the line above still reads \`REPLACE_BASICSOURCE\`, run \`bash ${TRX_ROOT}/scripts/trx-deploy-basic.sh . update\` to wire it.)*
EOF
  fi

  awk -v ptrfile="$ptr" '
    /^REPLACE_TRX_POINTER_SECTION$/ { while ((getline l < ptrfile) > 0) print l; close(ptrfile); next }
    { print }
  ' "$SNIPPET_TPL" > "$rendered"

  if [[ "$LAYOUT" == "fat" ]]; then
    perl -i -pe 's{\$AI_TRX_SOURCE/}{.ai.trx/}g' "$rendered"
    perl -i -pe 's{bash (?<!/)(?<!\.ai\.trx/)scripts/}{bash .ai.trx/scripts/}g' "$rendered"
  else
    local esc="${TRX_ROOT//\//\\/}"
    perl -i -pe "s/AI_TRX_SOURCE=REPLACE_BASICSOURCE/AI_TRX_SOURCE=${esc}/" "$rendered"
    perl -i -pe "s{bash (?<!/)scripts/}{bash ${esc}/scripts/}g" "$rendered"
  fi

  if [[ "$LAYOUT" == "thin" ]] && grep -q '^AI_TRX_SOURCE=REPLACE_BASICSOURCE$' "$rendered"; then
    echo "ERROR: rendered block still contains REPLACE_BASICSOURCE (source root: $TRX_ROOT)" >&2
    exit 2
  fi

  cat "$rendered"
}

render_inner() {
  render_block | tail -n +2 | grep -vxF "$END_MARK"
}

case "$MODE" in
  state)
    block_state
    exit 0
    ;;
  print)
    render_block
    exit 0
    ;;
esac

state="$(block_state)"
case "$state" in
  none|absent)
    if [[ -f "$CURS" ]]; then
      [[ -w "$CURS" ]] || { echo "ERROR: ${CURS} is not writable — refusing to modify it" >&2; exit 1; }
    else
      mkdir -p "$DEST_ROOT" 2>/dev/null || true
      [[ -w "$DEST_ROOT" ]] || { echo "ERROR: ${DEST_ROOT} is not writable — cannot create .cursorrules" >&2; exit 1; }
    fi
    payload="$(mktemp)"; trap 'rm -f "${payload:-}"' EXIT
    sep=0
    if [[ -f "$CURS" ]]; then
      sep=1
      [[ -s "$CURS" && -n "$(tail -c 1 "$CURS")" ]] && sep=2
      { printf '\n'; [[ "$sep" -eq 2 ]] && printf '\n'; } > "$payload"
    else
      : > "$payload"
    fi
    render_block >> "$payload"
    cat "$payload" >> "$CURS"
    added=$(( $(wc -l < "$payload" | tr -d ' ') - sep ))
    if [[ "$state" == "none" ]]; then
      echo "cursorrules: created ${CURS} with the Payment Systems OS block (${added} lines)"
    else
      echo "cursorrules: merged Payment Systems OS block → ${CURS} (+${added} lines, existing content untouched)"
    fi
    ;;
  present)
    if [[ "$MODE" == "refresh" ]]; then
      inner="$(mktemp)"; out="$(mktemp)"; before="$(mktemp)"
      trap 'rm -f "$inner" "$out" "$before"' EXIT
      render_inner > "$inner"
      cp "$CURS" "$before"
      awk -v inner="$inner" '
        /^<!-- TRX_DESIGN_OS_BEGIN -->$/ {
          print
          while ((getline l < inner) > 0) print l
          close(inner)
          inblock = 1
          next
        }
        inblock && /^<!-- TRX_DESIGN_OS_END -->$/ { inblock = 0; print; next }
        inblock { next }
        { print }
      ' "$before" > "$out"
      if cmp -s "$out" "$CURS"; then
        echo "cursorrules: block already current (${CURS})"
      else
        cat "$out" > "$CURS"
        echo "cursorrules: refreshed Payment Systems OS block → ${CURS} (content outside markers untouched)"
      fi
    else
      echo "cursorrules: Payment Systems OS block present — left as is (use --refresh to update it)"
    fi
    ;;
  legacy)
    echo "cursorrules: Payment Systems OS already wired without managed markers — no block added"
    ;;
  unterminated)
    echo "ERROR: ${CURS} has an unmatched Payment Systems OS marker" >&2
    grep -nxF -e "$BEGIN_MARK" -e "$END_MARK" "$CURS" | sed 's/^/  /' >&2
    echo "Repair the marker pair by hand (or restore from git), then re-run." >&2
    exit 1
    ;;
esac
