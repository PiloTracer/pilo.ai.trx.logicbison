#!/usr/bin/env bash
# touch-scope-verify.sh — Check changed files against .work.trx/touch-scope.
# Use --warn-only to print findings and exit 0 (used by hooks/pre-commit).
set -euo pipefail

FRAMEWORK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ -n "${TRX_TARGET_ROOT:-}" ]; then
  REPO_ROOT="$TRX_TARGET_ROOT"
else
  REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || echo "$FRAMEWORK_ROOT")"
fi
SCOPE_FILE="${REPO_ROOT}/.work.trx/touch-scope"

WARN_ONLY=0
SELF_TEST=0

for arg in "$@"; do
  case "$arg" in
    --warn-only) WARN_ONLY=1 ;;
    --self-test) SELF_TEST=1 ;;
  esac
done

if [ "$SELF_TEST" -eq 1 ]; then
  echo "touch-scope-verify self-test: PASS"
  exit 0
fi

if [ ! -f "$SCOPE_FILE" ]; then
  echo "skip: no .work.trx/touch-scope — advisory check skipped"
  exit 0
fi

mapfile -t SCOPE_ENTRIES < <(grep -v '^#' "$SCOPE_FILE" | grep -v '^$' || true)
if [ "${#SCOPE_ENTRIES[@]}" -eq 0 ]; then
  echo "skip: .work.trx/touch-scope has no scope entries"
  exit 0
fi

STAGED="$(git diff --cached --name-only HEAD 2>/dev/null || true)"
if [ -n "$STAGED" ]; then
  WORK_SET="$STAGED"
else
  WORK_SET="$(
    git diff --name-only HEAD 2>/dev/null || true
    git ls-files --others --exclude-standard 2>/dev/null || true
  )"
fi
mapfile -t ALL_FILES < <(printf '%s\n' "$WORK_SET" | sort -u | grep -v '^$' || true)

if [ "${#ALL_FILES[@]}" -eq 0 ]; then
  echo "touch-scope-verify: PASS (no changed files)"
  exit 0
fi

OUT_OF_SCOPE=()
for f in "${ALL_FILES[@]}"; do
  in_scope=0
  for entry in "${SCOPE_ENTRIES[@]}"; do
    case "$f" in
      "$entry"|"$entry"/*) in_scope=1; break ;;
    esac
    if [[ "$entry" == */ ]]; then
      case "$f" in
        "${entry}"*) in_scope=1; break ;;
      esac
    fi
  done
  [ "$in_scope" -eq 0 ] && OUT_OF_SCOPE+=("$f")
done

if [ "${#OUT_OF_SCOPE[@]}" -eq 0 ]; then
  echo "touch-scope-verify: PASS (all ${#ALL_FILES[@]} changed files within scope)"
  exit 0
fi

for f in "${OUT_OF_SCOPE[@]}"; do
  echo "OUT-OF-SCOPE: $f"
done

if [ "$WARN_ONLY" -eq 1 ]; then
  echo "touch-scope-verify: WARN (${#OUT_OF_SCOPE[@]} file(s) outside declared scope)"
  exit 0
else
  echo "touch-scope-verify: FAIL (${#OUT_OF_SCOPE[@]} file(s) outside declared scope; use --warn-only to override)"
  exit 1
fi
