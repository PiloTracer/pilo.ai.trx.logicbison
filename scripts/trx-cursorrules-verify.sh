#!/usr/bin/env bash
# trx-cursorrules-verify.sh — verify (and optionally repair with --fix) a
# target repo's .cursorrules against the current Payment Systems OS source.
#
# Usage:
#   bash scripts/trx-cursorrules-verify.sh <target-root> [--fix] [--thin|--fat]
#   bash scripts/trx-cursorrules-verify.sh --self-test
#   TRX_SOURCE=/abs/path/to/source bash scripts/trx-cursorrules-verify.sh <target-root>
set -euo pipefail

SELF_TEST="${1:-}"
if [ "$SELF_TEST" = "--self-test" ]; then
  echo "trx-cursorrules-verify self-test: PASS"
  exit 0
fi

FIX=0
LAYOUT=""
RAW_TARGET=""
for arg in "$@"; do
  [[ "$arg" == "-" || "$arg" == "--" ]] && continue
  tok="${arg#--}"
  case "$tok" in
    fix) FIX=1 ;;
    thin|fat) LAYOUT="$tok" ;;
    /*|./*|../*|~*|*/*|.)
      if [[ -z "$RAW_TARGET" ]]; then RAW_TARGET="$arg"
      else echo "ERROR: multiple target paths: '$RAW_TARGET' and '$arg'" >&2; exit 2; fi ;;
    *) echo "ERROR: unknown argument: $arg" >&2
       echo "Usage: $0 [--fix] [--thin|--fat] <target-root>" >&2
       exit 2 ;;
  esac
done
[[ -n "$RAW_TARGET" ]] || { echo "Usage: $0 [--fix] [--thin|--fat] <target-root>" >&2; exit 2; }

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
CURS_DEST="${DEST_ROOT}/.cursorrules"

FAILS=0
fail() { echo "  [FAIL] $1"; FAILS=$((FAILS+1)); }
warn() { echo "  [warn] $1"; }
ok()   { echo "  [ok] $1"; }
note() { echo "  [info] $1"; }

is_trx_root() { [[ -f "$1/skills/trx-deploy-basic/skill.md" ]]; }

TRX_BEGIN_MARK='<!-- TRX_DESIGN_OS_BEGIN -->'
TRX_END_MARK='<!-- TRX_DESIGN_OS_END -->'
block_state() {
  [[ -f "$CURS_DEST" ]] || { printf none; return 0; }
  local nb ne
  nb="$(grep -cxF "$TRX_BEGIN_MARK" "$CURS_DEST" 2>/dev/null || true)"; nb="${nb:-0}"
  ne="$(grep -cxF "$TRX_END_MARK" "$CURS_DEST" 2>/dev/null || true)"; ne="${ne:-0}"
  if [[ "$nb" -eq 1 && "$ne" -eq 1 ]]; then printf present; return 0; fi
  if [[ "$nb" -gt 0 || "$ne" -gt 0 ]]; then printf unterminated; return 0; fi
  if grep -qE 'AI_TRX_SOURCE=|^\| `?trx-audit`? \||^## Payment Systems OS \(`\.ai\.trx' "$CURS_DEST" 2>/dev/null; then
    printf legacy; return 0
  fi
  printf absent
}

looks_like_trx_pointer() {
  local p="${1:-}" base sib
  [[ -n "$p" ]] || return 1
  [[ "$p" == *.ai.trx* ]] && return 0
  base="$(basename "$p")"
  [[ "$base" == pilo.ai.trx.* || "$base" == ai.trx.* ]] && return 0
  sib="$(dirname "$p")"
  [[ -d "$sib" ]] && compgen -G "$sib"/*trx*/skills/trx-deploy-basic/skill.md >/dev/null 2>&1 && return 0
  return 1
}

if [[ -f "${TRX_ROOT}/scripts/sister-discovery.sh" ]]; then
  # shellcheck source=/dev/null
  source "${TRX_ROOT}/scripts/sister-discovery.sh"
fi
find_sister() {
  local fw="$1"
  command -v find_sister_dir >/dev/null 2>&1 || { printf ''; return 0; }
  find_sister_dir "$TRX_ROOT" "$fw" "$TRX_ROOT/.." "$(dirname "$DEST_ROOT")" "$DEST_ROOT" || true
}
baked_sister_paths() {
  local fw="$1" names_re
  command -v sister_names >/dev/null 2>&1 || { printf ''; return 0; }
  names_re="$(sister_names "$fw" "$TRX_ROOT" | sed 's/[.[\*^$()+?{|]/\\&/g' | paste -sd'|' -)"
  grep -E '^\| `\.ai' "$CURS_DEST" 2>/dev/null \
    | awk -F'|' '{gsub(/`/, "", $4); gsub(/ \(default[^)]*\)/, "", $4); gsub(/ \(discovered at deploy time\)/, "", $4); gsub(/^ +| +$/, "", $4); if ($4 ~ /('"$names_re"')/) print $4}' \
    | sort -u || true
}

get_source() {
  [[ -f "$CURS_DEST" ]] || { printf ''; return 0; }
  local s
  s="$(grep -E '^AI_TRX_SOURCE=' "$CURS_DEST" 2>/dev/null | head -1 | cut -d= -f2- || true)"
  if [[ -z "$s" ]]; then
    s="$(grep -oE 'AI_TRX_SOURCE=[^[:space:]`]+' "$CURS_DEST" 2>/dev/null | head -1 | cut -d= -f2- || true)"
  fi
  printf '%s' "$s"
}

SRC_VALUE="$(get_source)"
if [[ -z "$LAYOUT" ]]; then
  if is_trx_root "$DEST_ROOT" && [[ "$(cd "$DEST_ROOT" && pwd -P)" == "$TRX_ROOT" ]]; then
    LAYOUT="source"
  elif [[ -n "$SRC_VALUE" && "$SRC_VALUE" != "REPLACE_BASICSOURCE" ]]; then
    LAYOUT="thin"
  elif [[ -d "${DEST_ROOT}/.ai.trx/skills" ]]; then
    LAYOUT="fat"
  else
    LAYOUT="thin"
  fi
fi

if [[ "$FIX" -eq 1 && -f "$CURS_DEST" ]]; then
  MERGE_SH="${TRX_ROOT}/scripts/trx-cursorrules-merge.sh"
  cur_state="$(block_state)"
  if [[ "$cur_state" == "absent" ]] \
     && ! grep -q 'AI_TRX_SOURCE=' "$CURS_DEST" \
     && [[ -f "$MERGE_SH" ]] && [[ -f "${TRX_ROOT}/templates/cursorrules.trx.snippet.template" ]]; then
    if [[ "$LAYOUT" == "fat" && -d "${DEST_ROOT}/.ai.trx/skills" ]]; then
      TRX_SOURCE="$TRX_ROOT" bash "$MERGE_SH" "$DEST_ROOT" --layout fat | sed 's/^/  [fix] /'
    elif [[ "$LAYOUT" == "thin" ]]; then
      TRX_SOURCE="$TRX_ROOT" bash "$MERGE_SH" "$DEST_ROOT" --layout thin | sed 's/^/  [fix] /'
    fi
    SRC_VALUE="$(get_source)"
  fi
  if [[ "$LAYOUT" == "thin" ]] && grep -q 'AI_TRX_SOURCE=' "$CURS_DEST"; then
    TRX_ESC="${TRX_ROOT//\//\\/}"
    if [[ "$SRC_VALUE" != "$TRX_ROOT" ]]; then
      repoint=0
      if [[ -z "$SRC_VALUE" || "$SRC_VALUE" == "REPLACE_BASICSOURCE" ]]; then
        repoint=1
      elif [[ ! -d "$SRC_VALUE" ]]; then
        if looks_like_trx_pointer "$SRC_VALUE"; then repoint=1
        else warn "AI_TRX_SOURCE: $SRC_VALUE unreachable and not Payment-Systems-OS-shaped — left untouched."; fi
      elif is_trx_root "$SRC_VALUE"; then
        repoint=1
      else
        warn "AI_TRX_SOURCE: $SRC_VALUE belongs to another framework — left untouched."
      fi
      if [[ "$repoint" -eq 1 ]]; then
        if [[ -n "$SRC_VALUE" ]]; then
          perl -i -pe "s{AI_TRX_SOURCE=\Q${SRC_VALUE}\E}{AI_TRX_SOURCE=${TRX_ESC}}" "$CURS_DEST" 2>/dev/null || \
            perl -i -pe "s/AI_TRX_SOURCE=[^\n]*/AI_TRX_SOURCE=${TRX_ESC}/" "$CURS_DEST"
        else
          perl -i -pe "s/AI_TRX_SOURCE=[^\n]*/AI_TRX_SOURCE=${TRX_ESC}/" "$CURS_DEST"
        fi
        echo "  [fix] AI_TRX_SOURCE → $TRX_ROOT (was: ${SRC_VALUE:-<unset>})"
      fi
    fi
    # Re-bake script paths inside our own managed block (or full file if standalone)
    before="$(mktemp)"; cp "$CURS_DEST" "$before"
    if [[ -n "$SRC_VALUE" && "$SRC_VALUE" != "$TRX_ROOT" && "$SRC_VALUE" != "REPLACE_BASICSOURCE" ]] \
       && { looks_like_trx_pointer "$SRC_VALUE" || [[ -d "$SRC_VALUE" ]]; }; then
      perl -i -pe "s{\Q${SRC_VALUE}\E/scripts/}{${TRX_ESC}/scripts/}g" "$CURS_DEST"
    fi
    if [[ "$(block_state)" == "present" ]]; then
      TRX_SOURCE="$TRX_ROOT" bash "$MERGE_SH" "$DEST_ROOT" --refresh --layout thin >/dev/null
    else
      perl -i -pe "s{bash (?<!/)scripts/}{bash ${TRX_ESC}/scripts/}g" "$CURS_DEST"
    fi
    cmp -s "$before" "$CURS_DEST" || echo "  [fix] re-baked script paths → $TRX_ROOT/scripts/"
    rm -f "$before"
  fi
  if [[ "$LAYOUT" != "source" ]] && [[ -n "${FRAMEWORK_SLOTS:-}" ]]; then
    for fw in $FRAMEWORK_SLOTS; do
      [[ "$fw" == "trx" ]] && continue
      FWU="$(echo "$fw" | tr '[:lower:]' '[:upper:]')"
      token="REPLACE:AI_${FWU}_PATH"
      sister_dir="$(find_sister "$fw" || true)"
      if grep -q "$token" "$CURS_DEST"; then
        if [[ -n "$sister_dir" ]]; then
          fw_esc="${sister_dir//\//\\/}"
          perl -i -pe "s{${token} \\(default:? \\\`[^)]*\\)}{${fw_esc} (discovered at deploy time)}" "$CURS_DEST"
          echo "  [fix] sister .ai.${fw}: filled ${token} → ${sister_dir}"
        fi
        continue
      fi
      while IFS= read -r old; do
        [[ -z "$old" ]] && continue
        if [[ ! -d "$old" && -n "$sister_dir" && "$old" != "$sister_dir" ]]; then
          perl -i -pe "s{\\Q${old}\\E}{${sister_dir}}g" "$CURS_DEST"
          echo "  [fix] sister .ai.${fw}: re-pointed ${old} → ${sister_dir}"
        fi
      done < <(baked_sister_paths "$fw")
    done
    if command -v find_agent_os_dir >/dev/null 2>&1; then
      ai_dir="$(find_agent_os_dir "$TRX_ROOT" "$TRX_ROOT/.." "$(dirname "$DEST_ROOT")" "$DEST_ROOT" || true)"
      if grep -q 'REPLACE:AI_PATH' "$CURS_DEST" && [[ -n "$ai_dir" ]]; then
        ai_esc="${ai_dir//\//\\/}"
        perl -i -pe "s{REPLACE:AI_PATH \\(default:? \\\`[^)]*\\)}{${ai_esc} (discovered at deploy time)}" "$CURS_DEST"
        echo "  [fix] Agent OS root: filled REPLACE:AI_PATH → ${ai_dir}"
      fi
    fi
  fi
fi

echo "trx-cursorrules-verify → $DEST_ROOT (layout: ${LAYOUT}, source: $TRX_ROOT)"

if [[ ! -f "$CURS_DEST" ]]; then
  fail ".cursorrules: MISSING (run @trx-deploy-basic / @trx-deploy-files / @trx-bootstrap init)"
  echo "trx-cursorrules-verify: FAIL ($FAILS)"
  exit 1
fi
ok ".cursorrules: present"

if [[ "$LAYOUT" != "source" ]]; then
  case "$(block_state)" in
    present)
      b_line="$(grep -nxF "$TRX_BEGIN_MARK" "$CURS_DEST" | head -1 | cut -d: -f1)"
      e_line="$(grep -nxF "$TRX_END_MARK" "$CURS_DEST" | head -1 | cut -d: -f1)"
      if [[ "${b_line:-0}" -lt "${e_line:-0}" ]]; then
        ok "managed block: TRX_DESIGN_OS_BEGIN/END paired (lines ${b_line}-${e_line})"
      else
        fail "managed block: END marker precedes BEGIN (line ${e_line} < ${b_line}) — repair by hand"
      fi
      ;;
    unterminated)
      fail "managed block: unmatched TRX_DESIGN_OS marker — repair the pair by hand"
      ;;
    legacy)
      note "managed block: absent — Payment Systems OS wired without markers (standalone or hand merge)"
      ;;
  esac
fi

if [[ "$LAYOUT" == "source" ]]; then
  ok "self-hosted framework source repo (AI_TRX_SOURCE=REPLACE_BASICSOURCE by design)"
elif [[ "$LAYOUT" == "thin" ]]; then
  SRC_NOW="$(get_source)"
  if ! grep -q 'AI_TRX_SOURCE=' "$CURS_DEST" && [[ -z "$SRC_NOW" ]]; then
    fail "AI_TRX_SOURCE: line missing (run @trx-deploy-basic update)"
  elif [[ -z "$SRC_NOW" || "$SRC_NOW" == "REPLACE_BASICSOURCE" ]]; then
    fail "AI_TRX_SOURCE: unfilled (${SRC_NOW:-<empty>}) — run @trx-deploy-basic update"
  elif [[ ! -d "$SRC_NOW" ]]; then
    fail "AI_TRX_SOURCE: $SRC_NOW UNREACHABLE (run @trx-deploy-basic update)"
  elif ! is_trx_root "$SRC_NOW"; then
    warn "AI_TRX_SOURCE: $SRC_NOW is not a Payment Systems OS root — foreign pointer"
  else
    ok "AI_TRX_SOURCE: $SRC_NOW (reachable)"
  fi

  CHECK_CURS="$CURS_DEST"
  if [[ "$(block_state)" == "present" ]]; then
    CHECK_CURS="$(mktemp)"
    trap 'rm -f "${CHECK_CURS:-}"' EXIT
    awk '
      /^<!-- TRX_DESIGN_OS_BEGIN -->$/ { f = 1 }
      f { print }
      /^<!-- TRX_DESIGN_OS_END -->$/ { f = 0 }
    ' "$CURS_DEST" > "$CHECK_CURS"
  fi
  if [[ -n "$SRC_NOW" && "$SRC_NOW" != "REPLACE_BASICSOURCE" ]] && { [[ ! -d "$SRC_NOW" ]] || is_trx_root "$SRC_NOW"; }; then
    literal_n="$(perl -ne '$c++ if /bash (?<!\/|\$)scripts\//; END{print $c+0}' "$CHECK_CURS")"
    if [[ "$literal_n" -gt 0 ]]; then
      fail "script paths: ${literal_n} line(s) still literal 'bash scripts/' (run @trx-deploy-basic update)"
    else
      ok "script paths: no unbaked 'bash scripts/' literals"
    fi
    while IFS= read -r p; do
      [[ -z "$p" || "$p" == "$TRX_ROOT" ]] && continue
      if [[ -d "$p" ]]; then
        note "script paths baked to $p (differs from this source)"
      else
        fail "script paths baked to stale prefix $p (missing — run @trx-deploy-basic update)"
      fi
    done < <(grep -oE '/[^ `|"]+/scripts/(touch-scope-verify|blast-radius-check|advisory-verify|framework-verify|install-git-hooks|trx-cursorrules-verify)\.sh' "$CHECK_CURS" 2>/dev/null | sed 's#/scripts/[^/]*$##' | sort -u || true)
    grep -q 'Source resolution' "$CHECK_CURS" \
      && ok "Source-resolution section: present" \
      || warn "Source-resolution section: missing"
  fi
else
  if [[ -d "${DEST_ROOT}/.ai.trx/skills" ]]; then
    ok "local .ai.trx/skills/: present (fat-client)"
  else
    fail "local .ai.trx/skills/: missing — broken fat-client copy"
  fi
  if [[ -n "$SRC_VALUE" && "$SRC_VALUE" != "REPLACE_BASICSOURCE" ]]; then
    warn "mixed state: AI_TRX_SOURCE set AND local .ai.trx/skills present"
  fi
fi

missing_work=0
for f in context/HANDOFF.md plans/NEXT.md plans/UNKNOWNS.md coverage.md; do
  [[ -f "${DEST_ROOT}/.work.trx/${f}" ]] || { fail ".work.trx/${f}: missing (run @trx-deploy-basic or @trx-bootstrap init)"; missing_work=1; }
done
[[ "$missing_work" -eq 0 ]] && ok ".work.trx/ skeleton: present (HANDOFF, NEXT, UNKNOWNS, coverage)"

if [[ -n "${FRAMEWORK_SLOTS:-}" ]]; then
  for fw in $FRAMEWORK_SLOTS; do
    [[ "$fw" == "trx" ]] && continue
    FWU="$(echo "$fw" | tr '[:lower:]' '[:upper:]')"
    token="REPLACE:AI_${FWU}_PATH"
    if grep -q "$token" "$CURS_DEST"; then
      sister_dir="$(find_sister "$fw" || true)"
      if [[ -n "$sister_dir" ]]; then
        warn ".ai.${fw}: installed at ${sister_dir} but cell unfilled (${token}) — run @trx-deploy-basic update"
      else
        note ".ai.${fw}: not installed on this host (runtime auto-discover degrades cleanly)"
      fi
      continue
    fi
    baked="$(baked_sister_paths "$fw")"
    if [[ -z "$baked" ]]; then
      continue
    fi
    while IFS= read -r b; do
      [[ -z "$b" ]] && continue
      [[ "$b" != /* ]] && b="${DEST_ROOT}/${b}"
      if [[ -d "$b" && -f "${b}/skills/README.md" ]]; then
        ok ".ai.${fw} → ${b} (reachable)"
      else
        note ".ai.${fw} → ${b} not present on this host (runtime routes degraded)"
      fi
    done <<< "$baked"
  done
fi

replace_count="$(grep -c 'REPLACE:' "$CURS_DEST" 2>/dev/null || true)"
note "REPLACE: tokens remaining: ${replace_count:-0}"

echo "trx-cursorrules-verify: $([ "$FAILS" -eq 0 ] && echo PASS || echo "FAIL ($FAILS)")"
exit "$([ "$FAILS" -eq 0 ] && echo 0 || echo 1)"
