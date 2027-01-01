#!/usr/bin/env bash
# sister-discovery.sh — shared sister-framework discovery for Agent OS deploy scripts.
#
# Framework IDs are stable (`.ai.ui` = UI Design OS, `.ai.biz` = Business OS,
# `.ai.cto` = CTO Professor OS, `.ai.flutter` = Flutter Agent OS, `.ai.mlt` =
# MLT Agent OS, `.ai.soc` = Social OS, `.ai.trx` = Payment Systems OS). The
# on-disk DIRECTORY NAME of a sister framework may follow either convention:
#   - family naming:  source basename with `<fw>` inserted before its last
#                     dot-segment — e.g. source `pilo.ai.logicbison` → sister
#                     `pilo.ai.ui.logicbison`; when the second-to-last segment
#                     is itself a known framework slot (see FRAMEWORK_SLOTS),
#                     the source is a sister framework and its siblings REPLACE
#                     that slot: `pilo.ai.ui.logicbison` → `pilo.ai.biz.logicbison`
#   - legacy naming:  `.ai.<fw>` (original convention). Sources whose name
#                     starts with `.ai` (e.g. `.ai`, `.ai.biz`) resolve
#                     `.ai.<fw>` directly — they carry no family prefix/tail.
#
# Non-standard source dir names (e.g. `my-framework`): candidates fall back to
# `<name>.<fw>` + legacy `.ai.<fw>`.
#
# Renamed sisters: when no conventional name matches, the source's own parent is
# scanned for a dir that ships skills/<fw>-director/skill.md (find_by_signature).
# A sister that lives elsewhere needs `AI_<FW>_SOURCE` or a filled path cell.
#
# Sourced by scripts/deploy-basic.sh and scripts/cursorrules-verify.sh.
# scripts/install-opencode-config.sh mirrors this logic in python — keep in sync.
#
# Functions (pure; no side effects):
#   sister_names <fw> <ai-root>   → candidate dir names, preferred first
#   find_sister_dir <ai-root> <fw> [parent...] → first existing dir with
#                                  skills/README.md (exit 1 when none)
#   agent_os_names <ai-root>      → candidate dir names for the Agent OS root
#   find_agent_os_dir <ai-root> [parent...] → first existing Agent OS root
#                                  (exit 1 when none — caller asks the user)
set -euo pipefail

# The seven sibling framework slots (framework IDs). Order also drives the
# deploy-time registry fill loops and the slot-replace rule.
FRAMEWORK_SLOTS="ui biz soc cto flutter mlt trx"

# sister_names <fw> <ai-root> — most-preferred candidate first.
#   pilo.ai.logicbison, ui     → pilo.ai.ui.logicbison / .ai.ui
#   pilo.ai.ui.logicbison, biz → pilo.ai.biz.logicbison / .ai.biz  (slot replace)
#   .ai.biz, ui                → .ai.ui                             (legacy source)
#   .ai, ui                    → .ai.ui (deduped)
#   agent-os, ui               → agent-os.ui / .ai.ui
sister_names() {
  local fw="$1" root="$2" name stem tail stem2 last
  name="$(basename "$root")"
  if [[ "$name" == .ai || "$name" == .ai.* ]]; then
    # Legacy-named source (`.ai`, `.ai.biz`, …): sisters are `.ai.<fw>` only —
    # the name carries no family prefix/tail to derive family naming from.
    printf '.ai.%s\n' "$fw"
    return 0
  fi
  if [[ "$name" == *.*.* ]]; then
    # ≥3 dot-segments: insert <fw> before the last segment (org-suffix pattern).
    stem="${name%.*}"
    tail="${name##*.}"
    stem2="${stem%.*}"
    last="${stem##*.}"
    case " $FRAMEWORK_SLOTS " in
      *" $last "*) stem="$stem2" ;;   # source is a sister framework → replace slot
    esac
    printf '%s.%s.%s\n' "$stem" "$fw" "$tail"
  else
    # ≤2 dot-segments (family `pilo.ai`, no-dot names): append.
    printf '%s.%s\n' "$name" "$fw"
  fi
  # Legacy fallback candidate.
  printf '.ai.%s\n' "$fw"
}

# _root_parent_match <ai-root> <parent...> — prints the source's own parent dir
# when it is one of <parent...>. Content scans stay inside that one directory:
# a consumer's neighbours (e.g. /tmp, $HOME) are never trusted by content alone.
_root_parent_match() {
  local root="$1" own p p2
  shift
  own="$(cd "$root/.." 2>/dev/null && pwd -P)" || return 1
  for p in "$@"; do
    p2="$(cd "$p" 2>/dev/null && pwd -P)" || continue
    [[ "$p2" == "$own" ]] && { printf '%s' "$own"; return 0; }
  done
  return 1
}

# find_by_signature <ai-root> <fw> [parent...] — locate a framework whose folder
# was renamed. Identity = skills/README.md + skills/<fw>-director/skill.md, which
# every framework in the family ships. Symlinks to one checkout count once.
# Exit 0 = one match (printed) · 1 = none · 3 = several (listed on stderr; the
# caller must ask, never pick one).
find_by_signature() {
  local root="$1" fw="$2" own self d real hits="" n=0
  shift 2
  own="$(_root_parent_match "$root" "$@")" || return 1
  self="$(cd "$root" 2>/dev/null && pwd -P)" || self=""
  for d in "$own"/*/ "$own"/.[!.]*/; do
    [[ -f "${d}skills/README.md" && -f "${d}skills/${fw}-director/skill.md" ]] || continue
    real="$(cd "$d" 2>/dev/null && pwd -P)" || continue
    [[ "$real" == "$self" ]] && continue
    case $'\n'"$hits" in *$'\n'"$real"$'\n'*) continue ;; esac
    hits="${hits}${real}"$'\n'
    n=$((n + 1))
  done
  [[ "$n" -eq 0 ]] && return 1
  if [[ "$n" -gt 1 ]]; then
    echo "sister-discovery: .ai.${fw} is ambiguous, ${n} checkouts carry skills/${fw}-director:" >&2
    printf '%s' "$hits" | sed 's/^/  /' >&2
    return 3
  fi
  printf '%s' "${hits%$'\n'}"
}

# find_sister_dir <ai-root> <fw> [parent...] — prints the first existing framework
# dir (must contain skills/README.md) among candidate names × candidate parents.
# Default parents: the source's parent, then the caller's parent.
find_sister_dir() {
  local root="$1" fw="$2"
  shift 2
  local name p p2 d
  local parents=()
  if [[ $# -gt 0 ]]; then
    parents=("$@")
  else
    parents=("$(cd "$root/.." && pwd)" "$(cd "$PWD/.." && pwd)")
  fi
  while IFS= read -r name; do
    for p in "${parents[@]}"; do
      p2="$(cd "$p" 2>/dev/null && pwd)" || continue
      d="${p2}/${name}"
      if [[ -f "${d}/skills/README.md" ]]; then
        printf '%s' "$d"
        return 0
      fi
    done
  done < <(sister_names "$fw" "$root")
  # No conventional name matched: the folder may have been renamed.
  find_by_signature "$root" "$fw" "${parents[@]}"
}

# agent_os_names <ai-root> — candidate dir names for the Agent OS root (the
# "big brother" orchestrator framework, registry row `.ai`), most-preferred
# first: the family name derived from the source basename with its framework
# slot removed (`pilo.ai.biz.logicbison` → `pilo.ai.logicbison`,
# `.ai.biz` → `.ai`), then the well-known family root `pilo.ai.logicbison`,
# then legacy `.ai`.
agent_os_names() {
  local root="$1" name stem tail stem2 last fam=""
  name="$(basename "$root")"
  # Family-named sources (≥3 dot segments, e.g. pilo.ai.biz.logicbison): the
  # derived family root is the strongest candidate. Legacy `.ai.*` sources
  # carry no family prefix to derive from — they fall through to the two
  # well-known names below (family root preferred over the legacy `.ai`).
  if [[ "$name" == *.*.* && "$name" != .ai* ]]; then
    stem="${name%.*}"; tail="${name##*.}"; stem2="${stem%.*}"; last="${stem##*.}"
    case " $FRAMEWORK_SLOTS " in
      *" $last "*) fam="${stem2}.${tail}" ;;   # source is a sister → drop its slot
    esac
  fi
  [[ -n "$fam" && "$fam" != "$name" ]] && printf '%s\n' "$fam"
  printf 'pilo.ai.logicbison\n.ai\n'
}

# find_agent_os_dir <ai-root> [parent...] — first existing Agent OS root among
# agent_os_names × parents (must contain skills/README.md). Empty output +
# exit 1 when neither `../.ai` nor the family root exists — the caller must ask
# the user for the correct path rather than guess.
find_agent_os_dir() {
  local root="$1"
  shift
  local name p p2 d seen=""
  local parents=()
  if [[ $# -gt 0 ]]; then
    parents=("$@")
  else
    parents=("$(cd "$root/.." && pwd)" "$(cd "$PWD/.." && pwd)")
  fi
  while IFS= read -r name; do
    [[ "$name" == "$seen" ]] && continue; seen="$name"
    for p in "${parents[@]}"; do
      p2="$(cd "$p" 2>/dev/null && pwd)" || continue
      d="${p2}/${name}"
      if [[ -f "${d}/skills/README.md" ]]; then
        printf '%s' "$d"
        return 0
      fi
    done
  done < <(agent_os_names "$root")
  find_by_signature "$root" ai "${parents[@]}"
}

# resolve_framework <ai-root> <fw> [repo-root] — full runtime precedence:
#   1. AI_<FW>_SOURCE in the environment   2. AI_<FW>_SOURCE= in the repo's
#   .cursorrules   3. vendored <repo>/.ai.<fw>/   4. find_sister_dir.
# A pointer that is set but unreadable is reported and skipped, not trusted.
resolve_framework() {
  local root="$1" fw="$2" repo="${3:-}" var val src
  var="AI_$(printf '%s' "$fw" | tr '[:lower:]' '[:upper:]')_SOURCE"
  for src in env file; do
    val=""
    if [[ "$src" == env ]]; then
      val="${!var:-}"
    elif [[ -n "$repo" && -f "$repo/.cursorrules" ]]; then
      val="$(sed -n "s/^${var}=//p" "$repo/.cursorrules" | head -1)"
    fi
    [[ -z "$val" || "$val" == REPLACE* ]] && continue
    if [[ -f "$val/skills/README.md" ]]; then (cd "$val" && pwd); return 0; fi
    echo "sister-discovery: ${var}=${val} (${src}) is not a framework dir, ignored" >&2
  done
  if [[ -n "$repo" && -f "$repo/.ai.${fw}/skills/README.md" ]]; then
    (cd "$repo/.ai.${fw}" && pwd); return 0
  fi
  if [[ -n "$repo" ]]; then
    find_sister_dir "$root" "$fw" "$root/.." "$repo/.."
  else
    find_sister_dir "$root" "$fw" "$root/.."
  fi
}

# CLI (only when executed, never when sourced):
#   bash sister-discovery.sh resolve <fw> [repo-root]   path on stdout;
#                                exit 0 found · 1 not installed · 3 ambiguous
#   bash sister-discovery.sh list [repo-root]           one "<fw> <state> <path>"
#                                line per framework slot; always exit 0
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  _root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  case "${1:-}" in
    resolve)
      [[ -n "${2:-}" ]] || { echo "Usage: $0 resolve <fw> [repo-root]" >&2; exit 2; }
      _fw="${2#.ai.}"
      case " $FRAMEWORK_SLOTS " in *" $_fw "*) ;; *) echo "unknown framework: $2 (known: $FRAMEWORK_SLOTS)" >&2; exit 2 ;; esac
      _out="$(resolve_framework "$_root" "$_fw" "${3:-}")" && _rc=0 || _rc=$?
      [[ "$_rc" -eq 0 ]] && printf '%s\n' "$_out"
      exit "$_rc" ;;
    list)
      for _fw in $FRAMEWORK_SLOTS; do
        _out="$(resolve_framework "$_root" "$_fw" "${2:-}")" && _rc=0 || _rc=$?
        case "$_rc" in
          0) printf '%-8s installed      %s\n' "$_fw" "$_out" ;;
          3) printf '%-8s ambiguous      (see stderr)\n' "$_fw" ;;
          *) printf '%-8s not-installed  -\n' "$_fw" ;;
        esac
      done ;;
    *) echo "Usage: $0 resolve <fw> [repo-root] | list [repo-root]" >&2; exit 2 ;;
  esac
fi
