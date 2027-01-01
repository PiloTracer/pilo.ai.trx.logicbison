#!/usr/bin/env bash
# blast-radius-check.sh — Measure cross-area diff blast radius.
# Use --warn-only to print findings and exit 0 (used by hooks/pre-commit).
set -euo pipefail

WARN_ONLY=0
SELF_TEST=0

for arg in "$@"; do
  case "$arg" in
    --warn-only) WARN_ONLY=1 ;;
    --self-test) SELF_TEST=1 ;;
  esac
done

measure() {
  local all_files file area
  all_files="$(sort -u | grep -v '^$' || true)"

  if [ -z "$all_files" ]; then
    echo "blast-radius: files=0 areas=none risk=low"
    echo "blast-radius-check: PASS"
    return 0
  fi

  local -A AREAS=()
  for file in $all_files; do
    area="$(echo "$file" | cut -d/ -f1)"
    AREAS["$area"]=$((${AREAS["$area"]:-0} + 1))
  done

  local file_count area_count risk
  file_count="$(echo "$all_files" | wc -l)"
  area_count="${#AREAS[@]}"

  risk="low"
  if [ "$area_count" -ge 3 ]; then
    risk="high"
  elif [ "$area_count" -ge 2 ]; then
    risk="med"
  fi

  echo "blast-radius: files=${file_count} areas=${area_count} risk=${risk}"
  for area in "${!AREAS[@]}"; do
    echo "  ${area}: ${AREAS[$area]}"
  done

  if [ "$risk" = "high" ]; then
    if [ "$WARN_ONLY" -eq 1 ]; then
      echo "blast-radius-check: WARN (high risk — consider splitting the change)"
      return 0
    else
      echo "blast-radius-check: FAIL (high risk — >=3 areas touched; use --warn-only to override)"
      return 1
    fi
  fi

  echo "blast-radius-check: PASS"
  return 0
}

collect_files() {
  local staged
  staged="$(git diff --cached --name-only 2>/dev/null || true)"
  if [ -n "$staged" ]; then
    printf '%s\n' "$staged"
  else
    git diff --name-only HEAD 2>/dev/null || true
    git ls-files --others --exclude-standard 2>/dev/null || true
  fi
}

if [ "$SELF_TEST" -eq 1 ]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  git init -q "$tmp"
  git -C "$tmp" -c user.email=self@test -c user.name=self commit -q --allow-empty -m init

  fail=0
  ( cd "$tmp" && collect_files | measure >/dev/null ) || { echo "FAIL clean tree" >&2; fail=1; }

  mkdir -p "$tmp/a" "$tmp/b" "$tmp/c"
  echo x > "$tmp/a/1"; echo x > "$tmp/b/1"; echo x > "$tmp/c/1"

  if ( cd "$tmp" && collect_files | measure >/dev/null ); then
    echo "FAIL three untracked areas should fail" >&2; fail=1
  fi
  git -C "$tmp" add a/1
  ( cd "$tmp" && collect_files | measure >/dev/null ) || { echo "FAIL one staged area should pass" >&2; fail=1; }
  git -C "$tmp" add b/1 c/1
  if ( cd "$tmp" && collect_files | measure >/dev/null ); then
    echo "FAIL three staged areas should fail" >&2; fail=1
  fi
  WARN_ONLY=1
  ( cd "$tmp" && collect_files | measure >/dev/null ) || { echo "FAIL --warn-only should pass" >&2; fail=1; }

  [ "$fail" -eq 0 ] && echo "blast-radius-check self-test: PASS"
  exit "$fail"
fi

FRAMEWORK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ -n "${TRX_TARGET_ROOT:-}" ]; then
  REPO_ROOT="$TRX_TARGET_ROOT"
else
  REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || echo "$FRAMEWORK_ROOT")"
fi
cd "$REPO_ROOT"

collect_files | measure
