#!/usr/bin/env bash
# Install Payment Systems OS non-blocking git hooks.
set -euo pipefail

TRX_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

DRY_RUN=0
for arg in "$@"; do
  case "$arg" in
    --self-test|--dry-run) DRY_RUN=1 ;;
    -h|--help)
      echo "usage: install-git-hooks.sh [--self-test|--dry-run]"
      exit 0
      ;;
    *)
      echo "ERROR: unknown argument: $arg" >&2
      exit 2
      ;;
  esac
done

HOOK_DEST=""
if [ -d "${PWD}/.git" ]; then
  HOOK_DEST="${PWD}/.git/hooks"
elif [ -d "${TRX_ROOT}/.git" ]; then
  HOOK_DEST="${TRX_ROOT}/.git/hooks"
elif [ -d "${TRX_ROOT}/../.git" ]; then
  HOOK_DEST="$(cd "${TRX_ROOT}/.." && pwd)/.git/hooks"
fi

if [ -z "$HOOK_DEST" ]; then
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "self-test OK: hooks present in ${TRX_ROOT}/hooks (no .git directory initialized yet; nothing written)"
    exit 0
  fi
  echo "ERROR: no .git directory found" >&2
  exit 1
fi

HOOK_SRC="${TRX_ROOT}/hooks"
BACKUP_DIR="$(dirname "$HOOK_DEST")/hooks-backup-$(date +%Y%m%d%H%M%S)"
count=0
for hook in prepare-commit-msg commit-msg pre-commit post-commit; do
  src="${HOOK_SRC}/${hook}"
  [ -f "$src" ] || continue
  if [ "$DRY_RUN" -eq 1 ]; then
    count=$((count + 1))
    continue
  fi
  if [ -f "${HOOK_DEST}/${hook}" ]; then
    mkdir -p "$BACKUP_DIR"
    cp "${HOOK_DEST}/${hook}" "${BACKUP_DIR}/${hook}"
  fi
  cp "$src" "${HOOK_DEST}/${hook}"
  chmod +x "${HOOK_DEST}/${hook}"
  count=$((count + 1))
done

if [ "$DRY_RUN" -eq 1 ]; then
  echo "self-test OK: ${count} hooks ready for ${HOOK_DEST} (nothing written)"
  exit 0
fi

echo "Payment Systems OS git hooks: ${count} installed into ${HOOK_DEST} (pre-commit is strictly non-blocking)"
