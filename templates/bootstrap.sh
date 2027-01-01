#!/usr/bin/env bash
# bootstrap.sh — Payment Systems OS (.ai.trx) non-destructive scaffold for any project
#
# Usage:
#   bash .ai.trx/templates/bootstrap.sh
#   REPO_ROOT=/path/to/app bash .ai.trx/templates/bootstrap.sh
#
set -euo pipefail

if [[ $# -gt 0 ]]; then
  echo "bootstrap.sh: unexpected argument '$1'" >&2
  echo "" >&2
  echo "Set target via REPO_ROOT, not a positional argument:" >&2
  echo "  REPO_ROOT=/path/to/project bash .ai.trx/templates/bootstrap.sh" >&2
  echo "" >&2
  echo "Run with no arguments to scaffold the enclosing project." >&2
  exit 2
fi

if [[ -n "${TRX_SOURCE:-}" ]]; then
  TRX_ROOT="$(cd "$TRX_SOURCE" && pwd)"
else
  TRX_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fi
TPL="${TRX_ROOT}/templates/work"

if [[ -n "${REPO_ROOT:-}" ]]; then
  REPO_ROOT="$(cd "$REPO_ROOT" && pwd)"
elif [[ -d "${TRX_ROOT}/.git" ]]; then
  REPO_ROOT="${TRX_ROOT}"
elif [[ -d "${TRX_ROOT}/../.git" ]] && [[ -d "${TRX_ROOT}/templates" ]]; then
  REPO_ROOT="$(cd "${TRX_ROOT}/.." && pwd)"
else
  REPO_ROOT="${TRX_ROOT}"
fi

WORK="${REPO_ROOT}/.work.trx"

copy_if_missing() {
  local src="$1" dest="$2"
  if [[ -e "${dest}" ]]; then
    echo "skip (exists): ${dest}"
  else
    mkdir -p "$(dirname "${dest}")"
    cp "${src}" "${dest}"
    echo "created: ${dest}"
  fi
}

echo "Payment Systems OS bootstrap"
echo "  TRX_ROOT=${TRX_ROOT}"
echo "  REPO_ROOT=${REPO_ROOT}"
echo ""

mkdir -p "${WORK}"

copy_if_missing "${TPL}/README.md.template" "${WORK}/README.md"
copy_if_missing "${TPL}/coverage.md.template" "${WORK}/coverage.md"
copy_if_missing "${TPL}/context/HANDOFF.md.template" "${WORK}/context/HANDOFF.md"
copy_if_missing "${TPL}/plans/NEXT.md.template" "${WORK}/plans/NEXT.md"
copy_if_missing "${TPL}/plans/UNKNOWNS.md.template" "${WORK}/plans/UNKNOWNS.md"
copy_if_missing "${TPL}/system/README.md.template" "${WORK}/system/README.md"
copy_if_missing "${TPL}/system/system-profile.md.template" "${WORK}/system/system-profile.md"
copy_if_missing "${TPL}/system/flow-map.md.template" "${WORK}/system/flow-map.md"
copy_if_missing "${TPL}/findings/findings-register.md.template" "${WORK}/findings/findings-register.md"
copy_if_missing "${TPL}/recommendations/RECOMMENDATIONS.md.template" "${WORK}/recommendations/RECOMMENDATIONS.md"
copy_if_missing "${TPL}/research/sources.md.template" "${WORK}/research/sources.md"
copy_if_missing "${TPL}/reference/PROCESSOR_MATRIX.md.template" "${WORK}/reference/PROCESSOR_MATRIX.md"
copy_if_missing "${TPL}/reference/JURISDICTION_SCOPE.md.template" "${WORK}/reference/JURISDICTION_SCOPE.md"

for dir in context plans system findings recommendations reports research reference drafts; do
  mkdir -p "${WORK}/${dir}"
done

echo ""
echo "--- .cursorrules ---"
if [[ -n "${BOOTSTRAP_SKIP_CURSERRULES:-}" ]]; then
  echo "skip (.cursorrules owned by caller): ${REPO_ROOT}/.cursorrules"
elif [[ -f "${REPO_ROOT}/.cursorrules" ]]; then
  echo "skip (exists): ${REPO_ROOT}/.cursorrules"
else
  copy_if_missing "${TRX_ROOT}/templates/cursorrules.template" "${REPO_ROOT}/.cursorrules"
fi

echo ""
echo "Next: @trx-discover scan · or run any @trx-* evaluation skill immediately (zero blocking gates)"
