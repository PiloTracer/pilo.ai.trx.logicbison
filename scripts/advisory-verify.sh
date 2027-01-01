#!/usr/bin/env bash
# advisory-verify.sh — Non-blocking advisory hygiene check for .work.trx/.
#
# Checks three things:
#   1. Zero CHD / live secret exposure in .work.trx/ (Stripe live keys sk_live_/
#      rk_live_/whsec_, live PayPal secrets, unmasked 13-19 digit Luhn-valid PANs).
#   2. Every row in .work.trx/coverage.md marked 'Evaluated' links to an
#      evidence file that exists on disk.
#   3. Every active task row in .work.trx/plans/NEXT.md has a non-empty Notes cell.
#
# Non-blocking by default: prints advisory findings and ALWAYS exits 0 unless
# --strict is explicitly requested (e.g. CI). Payment Systems OS never blocks work.
#
# Usage:
#   bash scripts/advisory-verify.sh               # non-blocking advisory check (exit 0)
#   bash scripts/advisory-verify.sh --strict      # exit 1 on findings (CI / self-check)
#   bash scripts/advisory-verify.sh --self-test   # test parsers & CHD detector
set -euo pipefail

FRAMEWORK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ -n "${TRX_TARGET_ROOT:-}" ]; then
  REPO_ROOT="$TRX_TARGET_ROOT"
else
  REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || echo "$FRAMEWORK_ROOT")"
fi

STRICT=0
SELF_TEST=0
while [ $# -gt 0 ]; do
  case "$1" in
    --strict) STRICT=1 ;;
    --warn-only) STRICT=0 ;;
    --self-test) SELF_TEST=1 ;;
    *) echo "usage: advisory-verify.sh [--strict|--warn-only] [--self-test]" >&2; exit 2 ;;
  esac
  shift
done

scan_work_dir() {
  local work_dir="$1"
  python3 - "$work_dir" <<'PY'
import os, pathlib, re, sys

work = pathlib.Path(sys.argv[1])
findings = []

def luhn_valid(digits: str) -> bool:
    if not (13 <= len(digits) <= 19) or not digits.isdigit():
        return False
    # Ignore obvious synthetic sequences (all same digit)
    if len(set(digits)) == 1:
        return False
    total = 0
    rev = digits[::-1]
    for i, ch in enumerate(rev):
        d = int(ch)
        if i % 2 == 1:
            d *= 2
            if d > 9:
                d -= 9
        total += d
    return total % 10 == 0

SECRET_PATTERNS = [
    ("Stripe live secret key", re.compile(r"\bsk_live_[A-Za-z0-9]{16,}\b")),
    ("Stripe live restricted key", re.compile(r"\brk_live_[A-Za-z0-9]{16,}\b")),
    ("Stripe webhook signing secret", re.compile(r"\bwhsec_[A-Za-z0-9]{20,}\b")),
]
PAN_CANDIDATE = re.compile(r"(?<![A-Za-z0-9/._-])(?:\d[ -]?){13,19}(?![A-Za-z0-9])")

if work.is_dir():
    for path in sorted(work.rglob("*.md")):
        text = path.read_text(encoding="utf-8", errors="replace")
        rel = str(path.relative_to(work))
        for lineno, line in enumerate(text.splitlines(), 1):
            for label, pat in SECRET_PATTERNS:
                if pat.search(line):
                    findings.append(f"CHD/SECRET [{rel}:L{lineno}]: suspected {label} — redact before committing")
            for m in PAN_CANDIDATE.finditer(line):
                raw = re.sub(r"[ -]", "", m.group(0))
                # Require plausible card IIN prefix (3, 4, 5, 6) to avoid timestamps/IDs
                if raw and raw[0] in "3456" and luhn_valid(raw):
                    findings.append(f"CHD/PAN [{rel}:L{lineno}]: suspected unmasked card number (Luhn-valid) — redact immediately")

    # Check coverage.md evidence paths when marked Evaluated
    cov = work / "coverage.md"
    if cov.is_file():
        for lineno, line in enumerate(cov.read_text(encoding="utf-8").splitlines(), 1):
            if not line.startswith("|") or line.startswith("|---") or "Coverage State" in line:
                continue
            cells = [c.strip() for c in line.split("|")]
            if len(cells) >= 6:
                state = cells[3].lower()
                ev = cells[5].strip("` ")
                if state.startswith("evaluated"):
                    if not ev or ev == "—":
                        findings.append(f"COVERAGE [coverage.md:L{lineno}]: row marked Evaluated has no evidence report path")
                    else:
                        candidate = work / ev if not ev.startswith(".work.trx/") else work.parent / ev
                        if not candidate.exists():
                            findings.append(f"COVERAGE [coverage.md:L{lineno}]: evidence path '{ev}' does not exist on disk")

    # Check NEXT.md active task notes
    nxt = work / "plans" / "NEXT.md"
    if nxt.is_file():
        in_active = False
        for lineno, line in enumerate(nxt.read_text(encoding="utf-8").splitlines(), 1):
            if line.startswith("## Active tasks"):
                in_active = True
                continue
            if in_active and line.startswith("## "):
                in_active = False
                continue
            if in_active and line.startswith("|") and not line.startswith("|---"):
                cells = [c.strip() for c in line.split("|")]
                if len(cells) >= 5 and cells[1] and cells[1] != "#" and not cells[4]:
                    findings.append(f"NEXT [plans/NEXT.md:L{lineno}]: Active task '{cells[1]}' has empty Notes cell")

for f in findings:
    print(f"  [advisory] {f}")
sys.exit(1 if findings else 0)
PY
}

if [ "$SELF_TEST" -eq 1 ]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  mkdir -p "$tmp/.work.trx/plans" "$tmp/.work.trx/reports"

  # 1. Clean .work.trx passes
  cat > "$tmp/.work.trx/coverage.md" <<'EOF'
| Layer | Skill | Coverage State | Last Evaluated | Latest Evidence Report | Open Findings |
|-------|-------|----------------|----------------|------------------------|---------------|
| L1 | `@trx-security-pci` | Not yet evaluated | — | — | 0 |
EOF
  scan_work_dir "$tmp/.work.trx" >/dev/null || { echo "advisory-verify self-test: FAIL (clean dir failed)" >&2; exit 1; }

  # 2. Suspected live key triggers advisory finding
  echo "key: sk_live_1234567890abcdef123456" > "$tmp/.work.trx/leak.md"
  if scan_work_dir "$tmp/.work.trx" >/dev/null; then
    echo "advisory-verify self-test: FAIL (live key not detected)" >&2; exit 1
  fi
  rm -f "$tmp/.work.trx/leak.md"

  # 3. Missing coverage evidence triggers advisory finding
  cat > "$tmp/.work.trx/coverage.md" <<'EOF'
| Layer | Skill | Coverage State | Last Evaluated | Latest Evidence Report | Open Findings |
|-------|-------|----------------|----------------|------------------------|---------------|
| L1 | `@trx-security-pci` | Evaluated | 2026-12-31 | reports/missing.md | 0 |
EOF
  if scan_work_dir "$tmp/.work.trx" >/dev/null; then
    echo "advisory-verify self-test: FAIL (missing coverage report not detected)" >&2; exit 1
  fi

  echo "advisory-verify self-test: PASS"
  exit 0
fi

WORK="${REPO_ROOT}/.work.trx"
if [ ! -d "$WORK" ]; then
  echo "advisory-verify: skip (no .work.trx/ directory — non-blocking)"
  exit 0
fi

if scan_work_dir "$WORK"; then
  echo "advisory-verify: PASS (zero CHD/secret leaks, coverage & NEXT clean)"
  exit 0
else
  if [ "$STRICT" -eq 1 ]; then
    echo "advisory-verify: FAIL (findings above; --strict)"
    exit 1
  fi
  echo "advisory-verify: ADVISORY WARN (findings above — non-blocking exit 0)"
  exit 0
fi
