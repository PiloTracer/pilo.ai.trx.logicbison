#!/usr/bin/env bash
# trx-deploy-files.sh — Fat-client vendored deploy of .ai.trx (Payment Systems OS)
# into a target project (default = no-overwrite, non-destructive).
#
# Usage:
#   bash scripts/trx-deploy-files.sh <target-path>
#   bash scripts/trx-deploy-files.sh [status] [target-path]
#   bash scripts/trx-deploy-files.sh <target-path> --update
#   bash scripts/trx-deploy-files.sh <target-path> --force
#   TRX_SOURCE=/abs/path/to/source bash scripts/trx-deploy-files.sh <target-path>
set -euo pipefail

MODE=""
RAW_TARGET=""
for arg in "$@"; do
  [[ "$arg" == "-" || "$arg" == "--" ]] && continue
  tok="${arg#--}"
  case "$tok" in
    copy|skip) : ;;
    update|force|status) MODE="$tok" ;;
    /*|./*|../*|~*|*/*|.)
      if [[ -z "$RAW_TARGET" ]]; then RAW_TARGET="$arg"
      else echo "ERROR: multiple target paths: '$RAW_TARGET' and '$arg'" >&2; exit 2; fi ;;
    *) echo "ERROR: unknown argument: $arg" >&2
       echo "Usage: $0 [status] [copy] [-] <target-path> [--force|--update]" >&2
       exit 2 ;;
  esac
done
MODE="${MODE:-skip}"
if [[ -z "$RAW_TARGET" ]]; then
  if [[ "$MODE" == "status" ]]; then
    RAW_TARGET="."
  else
    echo "Usage: $0 [status] [copy] [-] <target-path> [--force|--update]" >&2
    exit 2
  fi
fi

if [[ -n "${TRX_SOURCE:-}" ]]; then
  TRX_ROOT="$(cd "$TRX_SOURCE" && pwd -P)"
else
  TRX_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
fi

if [[ "$MODE" == "status" ]]; then
  if [[ "$RAW_TARGET" == "." || "$RAW_TARGET" == "$PWD" ]]; then
    DEST_ROOT="$(pwd -P)"
  else
    DEST_ROOT="$(cd "$RAW_TARGET" && pwd -P)"
  fi
  echo "=== trx-deploy-files status → $DEST_ROOT ==="
  if [[ -d "${DEST_ROOT}/.ai.trx/skills" ]]; then
    skill_n="$(find "${DEST_ROOT}/.ai.trx/skills" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
    echo "  .ai.trx/skills: present ($skill_n skill dirs — fat-client)"
  else
    echo "  .ai.trx/skills: missing (no fat-client copy at this target)"
  fi
  status_rc=0
  if [[ -f "${DEST_ROOT}/.cursorrules" ]]; then
    TRX_SOURCE="$TRX_ROOT" bash "$TRX_ROOT/scripts/trx-cursorrules-verify.sh" "$DEST_ROOT" || status_rc=$?
  else
    echo "  .cursorrules: absent"
  fi
  exit "$status_rc"
fi

if [[ "$RAW_TARGET" == *.ai.trx ]]; then
  DEST_DIR="$RAW_TARGET"
else
  DEST_DIR="${RAW_TARGET}/.ai.trx"
fi

PARENT="$(dirname "$DEST_DIR")"
[[ -d "$PARENT" ]] || { echo "ERROR: parent directory does not exist: $PARENT" >&2; exit 1; }
[[ ! -e "$DEST_DIR" || -d "$DEST_DIR" ]] || { echo "ERROR: $DEST_DIR exists and is not a directory" >&2; exit 1; }

echo "=== trx-deploy-files → $DEST_DIR ==="
echo "  source: $TRX_ROOT"
echo "  mode:   $MODE (no-overwrite by default)"

# Use the same reviewed file list for Git checkouts and unpacked releases.
# Never discover payload files by walking a developer's working directory.
MANIFEST="$TRX_ROOT/scripts/trx-vendor-files.txt"
python3 - "$TRX_ROOT" "$MANIFEST" <<'PYEOF'
from pathlib import Path
import sys

root, manifest = map(Path, sys.argv[1:])
if manifest.resolve() != manifest or not manifest.is_file():
    sys.exit("ERROR: unsafe or missing vendor manifest")
files = manifest.read_text(encoding="utf-8").splitlines()
if not files or len(set(files)) != len(files):
    sys.exit("ERROR: empty or duplicate vendor manifest entries")
for name in files:
    path = root / name
    parts = Path(name).parts
    if name.startswith(".quick/"):
        parts = parts[1:]
    if (not name or name.startswith(("/", "#", ";")) or str(Path(name)) != name
            or any(part.startswith(".") for part in parts)
            or path.resolve() != path or not path.is_file()):
        sys.exit(f"ERROR: unsafe or missing vendor file: {name!r}")
PYEOF

MERGE_CANDS="$(mktemp)"
trap 'rm -f "$MERGE_CANDS"' EXIT

COUNT="$(wc -l < "$MANIFEST" | tr -d ' ')"
mkdir -p "$DEST_DIR"

SKIPPED=0
if [[ "$MODE" != "force" ]]; then
  while IFS= read -r rel; do
    [[ -z "$rel" ]] && continue
    if [[ -f "$DEST_DIR/$rel" ]]; then
      SKIPPED=$((SKIPPED+1))
      if [[ "$MODE" == "update" ]] && ! cmp -s "$TRX_ROOT/$rel" "$DEST_DIR/$rel"; then
        echo "$rel" >> "$MERGE_CANDS"
      fi
    fi
  done < "$MANIFEST"
fi

if [[ "$MODE" == "force" ]]; then
  rsync -pt --files-from="$MANIFEST" "$TRX_ROOT"/ "$DEST_DIR"/
else
  rsync -pt --ignore-existing --files-from="$MANIFEST" "$TRX_ROOT"/ "$DEST_DIR"/
fi

COPIED=$((COUNT - SKIPPED))
echo "  copied: $COPIED files"
echo "  skipped (exists): $SKIPPED files"

if [[ "$MODE" == "update" ]] && [[ -s "$MERGE_CANDS" ]]; then
  echo ""
  echo "=== update merge candidates ==="
  sed 's/^/  merge: /' "$MERGE_CANDS"
fi

SCAFFOLD_DONE=""
if [[ "$RAW_TARGET" == "." || "$RAW_TARGET" == "$PWD" ]]; then
  REPO_ROOT="$(cd "$PARENT" && pwd -P)"
  logf="$(mktemp)"
  REPO_ROOT="$REPO_ROOT" TRX_SOURCE="$TRX_ROOT" BOOTSTRAP_SKIP_CURSERRULES=1 \
    bash "$TRX_ROOT/templates/bootstrap.sh" > "$logf" 2>&1 || { cat "$logf"; rm -f "$logf"; exit 1; }
  grep -E '(created:|skip )' "$logf" | sed 's/^/  scaffold: /' || true
  rm -f "$logf"
  SCAFFOLD_DONE=1
fi

MERGE_SH="${TRX_ROOT}/scripts/trx-cursorrules-merge.sh"
CURS_ROOT="$(cd "$PARENT" && pwd -P)"
curs_state="none"
[[ -f "${CURS_ROOT}/.cursorrules" ]] && curs_state="$(bash "$MERGE_SH" "$CURS_ROOT" --state 2>/dev/null || echo unknown)"
echo ""
echo "--- .cursorrules (${CURS_ROOT}) ---"
case "$curs_state" in
  present)
    if [[ "$MODE" == "update" ]]; then
      bash "$MERGE_SH" "$CURS_ROOT" --refresh --layout fat | sed 's/^/  /'
    else
      echo "  managed Payment Systems OS block present — left as is (--update refreshes it)"
    fi
    ;;
  legacy)
    echo "  Payment Systems OS already wired without managed markers — left as is"
    ;;
  unterminated)
    echo "  WARN: unmatched Payment Systems OS marker in ${CURS_ROOT}/.cursorrules — repair by hand" >&2
    ;;
  none|absent)
    bash "$MERGE_SH" "$CURS_ROOT" --layout fat | sed 's/^/  /'
    ;;
esac

echo ""
echo "=== Done: files deployed to $DEST_DIR ==="
if [[ -n "$SCAFFOLD_DONE" ]]; then
  echo ""
  echo "=== post-deploy verification ==="
  vr_rc=0
  if [[ "$MODE" == "update" ]]; then
    TRX_SOURCE="$TRX_ROOT" bash "$TRX_ROOT/scripts/trx-cursorrules-verify.sh" --fix "$REPO_ROOT" || vr_rc=$?
  else
    TRX_SOURCE="$TRX_ROOT" bash "$TRX_ROOT/scripts/trx-cursorrules-verify.sh" "$REPO_ROOT" || vr_rc=$?
  fi
  if [[ "$vr_rc" -ne 0 && "$MODE" == "update" ]]; then
    exit "$vr_rc"
  fi
fi
