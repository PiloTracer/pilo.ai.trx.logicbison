#!/usr/bin/env bash
# sister-discovery.sh — shared sister-framework discovery for Agent OS family scripts.
#
# Framework IDs: .ai.ui, .ai.biz, .ai.soc, .ai.cto, .ai.flutter, .ai.mlt, .ai.trx
# Directory naming:
#   - family naming: pilo.ai.<fw>.logicbison (replaces slot if source is itself a sister)
#   - legacy naming: .ai.<fw>
#
# Pure functions (no side effects):
#   sister_names <fw> <ai-root>
#   find_sister_dir <ai-root> <fw> [parent...]
#   agent_os_names <ai-root>
#   find_agent_os_dir <ai-root> [parent...]
set -euo pipefail

FRAMEWORK_SLOTS="ui biz soc cto flutter mlt trx"

sister_names() {
  local fw="$1" root="$2" name stem tail stem2 last
  name="$(basename "$root")"
  if [[ "$name" == .ai || "$name" == .ai.* ]]; then
    printf '.ai.%s\n' "$fw"
    return 0
  fi
  if [[ "$name" == *.*.* ]]; then
    stem="${name%.*}"
    tail="${name##*.}"
    stem2="${stem%.*}"
    last="${stem##*.}"
    case " $FRAMEWORK_SLOTS " in
      *" $last "*) stem="$stem2" ;;
    esac
    printf '%s.%s.%s\n' "$stem" "$fw" "$tail"
  else
    printf '%s.%s\n' "$name" "$fw"
  fi
  printf '.ai.%s\n' "$fw"
}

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
  return 1
}

agent_os_names() {
  local root="$1" name stem tail stem2 last fam=""
  name="$(basename "$root")"
  if [[ "$name" == *.*.* && "$name" != .ai* ]]; then
    stem="${name%.*}"; tail="${name##*.}"; stem2="${stem%.*}"; last="${stem##*.}"
    case " $FRAMEWORK_SLOTS " in
      *" $last "*) fam="${stem2}.${tail}" ;;
    esac
  fi
  [[ -n "$fam" && "$fam" != "$name" ]] && printf '%s\n' "$fam"
  printf 'pilo.ai.logicbison\n.ai\n'
}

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
  return 1
}
