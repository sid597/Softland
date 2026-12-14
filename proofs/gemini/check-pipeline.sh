#!/usr/bin/env bash
set -euo pipefail

# Deterministic DAG & Non-Cheat Verifier for Softland Formal Spec Pipeline
# Usage:
#   ./proof/gemini/check-pipeline.sh --through 1
#   ./proof/gemini/check-pipeline.sh --through 2
#   ./proof/gemini/check-pipeline.sh --through 3
#   ./proof/gemini/check-pipeline.sh --through 4
#   ./proof/gemini/check-pipeline.sh --through 5a
#   ./proof/gemini/check-pipeline.sh --all

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="all"

if [[ $# -ge 1 ]]; then
  case "$1" in
    --through)
      TARGET="${2:-all}"
      ;;
    --all)
      TARGET="all"
      ;;
    *)
      echo "Usage: $0 [--through 1|2|3|4|5a|5b | --all]" >&2
      exit 2
      ;;
  esac
fi

python3 - "$SCRIPT_DIR" "$TARGET" <<'PY'
import os
import re
import subprocess
import sys
from pathlib import Path

base = Path(sys.argv[1])
target = sys.argv[2].lower()

valid_targets = {"1": 1, "2": 2, "3": 3, "4": 4, "5a": 5, "5b": 6, "all": 6}
if target not in valid_targets:
    sys.exit(f"ERROR: unknown target '{target}' (expected 1, 2, 3, 4, 5a, 5b, or all)")
level = valid_targets[target]

LEAK_PATTERNS = [
    r"\bsrc-store\b",
    r"\bsrc-runtime\b",
    r"\bsrc-auth\b",
    r"\bsrc-wire\b",
    r"\bsrc-command\b",
    r"\bdecision\.clj\b",
    r"\bchain\.clj\b",
    r"\bseam\.clj\b",
    r"\bread_path\.clj\b",
    r"\bsign_in\.clj\b",
    r"\bwalk\.clj\b",
    r"\bOPEN-FOR-SID\b",
    r"\bknown-main-probes\b",
]

FORBIDDEN_LEAN_TOKENS = [
    (r"\bsorry\b", "forbidden `sorry`"),
    (r"\badmit\b", "forbidden `admit`"),
    (r"^\s*axiom\b", "forbidden custom `axiom`"),
    (r"\bunsafe\b", "forbidden `unsafe` definition"),
    (r"@\[[^\]]*implemented_by", "forbidden `@[implemented_by]` override"),
    (r"@\[[^\]]*extern", "forbidden `@[extern]` FFI"),
]

def fail(msg: str) -> None:
    print(f"FAILED: {msg}", file=sys.stderr)
    sys.exit(1)

def parse_header(path: Path, need_dep: bool):
    if not path.is_file():
        fail(f"missing required file: {path}")
    text = path.read_text(encoding="utf-8")
    head = "\n".join(text.splitlines()[:25])
    m_rev = re.search(r"^rev:\s*(\d+)\s*$", head, re.M)
    if not m_rev:
        fail(f"{path.name}: missing `rev: <int>` in top 25 lines")
    rev = int(m_rev.group(1))
    dep = None
    if need_dep:
        m_dep = re.search(r"^depends_on_rev:\s*(\d+)\s*$", head, re.M)
        if not m_dep:
            fail(f"{path.name}: missing `depends_on_rev: <int>` in top 25 lines")
        dep = int(m_dep.group(1))
    return rev, dep, text

def check_cleanroom_text(label: str, text: str) -> None:
    for pat in LEAK_PATTERNS:
        m = re.search(pat, text)
        if m:
            fail(f"CLEANROOM_CONTAMINATION in {label}: matched forbidden repo token `{m.group(0)}`")

def strip_lean_comments(src: str) -> str:
    out = []
    i, n = 0, len(src)
    depth = 0
    in_str = False
    while i < n:
        if depth == 0 and not in_str and src[i:i+2] == "--":
            while i < n and src[i] != "\n":
                i += 1
            continue
        if not in_str and src[i:i+2] == "/-":
            depth += 1
            i += 2
            continue
        if depth > 0 and src[i:i+2] == "-/":
            depth -= 1
            i += 2
            continue
        if depth == 0:
            if src[i] == '"' and (i == 0 or src[i - 1] != "\\"):
                in_str = not in_str
            out.append(src[i])
        elif src[i] == "\n":
            out.append("\n")
        i += 1
    if depth != 0:
        fail("unterminated `/- ... -/` block comment in Lean file")
    return "".join(out)

# Stage 1: Seed & Constitution
rev0, _, _ = parse_header(base / "00-CONSTITUTION-AND-PIPELINE.md", need_dep=False)
rev1, _, _ = parse_header(base / "01-SEED-PROSE.md", need_dep=False)
print(f"OK [Stage 1] 00-CONSTITUTION (rev {rev0}) & 01-SEED-PROSE (rev {rev1})")

if level >= 2:
    rev2, dep2, txt2 = parse_header(base / "02-prose-axioms.md", need_dep=True)
    if dep2 != rev1:
        fail(f"STALE_ARTIFACT: 02-prose-axioms.md depends_on_rev={dep2}, but 01-SEED-PROSE.md is rev={rev1}")
    check_cleanroom_text("02-prose-axioms.md", txt2)
    for tag, desc in [(r"\bP1\b", "atomic statement P1"), (r"\bT1\b", "tension T1"), (r"\bH1\b", "hostile case H1")]:
        if not re.search(tag, txt2):
            fail(f"02-prose-axioms.md: missing expected {desc}")
    print(f"OK [Stage 2] 02-prose-axioms.md (rev {rev2} -> seed rev {dep2}, clean-room verified)")

if level >= 3:
    rev3, dep3, txt3 = parse_header(base / "03-math-problem.md", need_dep=True)
    if dep3 != rev2:
        fail(f"STALE_ARTIFACT: 03-math-problem.md depends_on_rev={dep3}, but 02-prose-axioms.md is rev={rev2}")
    check_cleanroom_text("03-math-problem.md", txt3)
    if not re.search(r"\bM1\b", txt3) or not re.search(r"encodes\s*:", txt3, re.I):
        fail("03-math-problem.md: must define M1..Mk with explicit `encodes: [P...]` traceability")
    print(f"OK [Stage 3] 03-math-problem.md (rev {rev3} -> prose rev {dep3}, traceability & clean-room verified)")

if level >= 4:
    lean_dir = base / "04-lean"
    rev4, dep4, txt4 = parse_header(lean_dir / "MANIFEST.md", need_dep=True)
    if dep4 != rev3:
        fail(f"STALE_ARTIFACT: 04-lean/MANIFEST.md depends_on_rev={dep4}, but 03-math-problem.md is rev={rev3}")
    check_cleanroom_text("04-lean/MANIFEST.md", txt4)

    lean_files = sorted(
        p for p in lean_dir.rglob("*.lean")
        if ".lake" not in p.parts and "lakefile.lean" != p.name
    )
    if not lean_files:
        fail("04-lean/: no `.lean` source files found")

    saw_tracks = False
    saw_safe = False
    saw_reach = False

    for lf in lean_files:
        raw = lf.read_text(encoding="utf-8")
        check_cleanroom_text(str(lf.relative_to(base)), raw)
        if "@tracks" in raw:
            saw_tracks = True
        stripped = strip_lean_comments(raw)
        for pat, reason in FORBIDDEN_LEAN_TOKENS:
            if re.search(pat, stripped, re.M):
                fail(f"{lf.relative_to(base)}: {reason}")
        if re.search(r"\btheorem\s+(Safe_|safe_)", stripped):
            saw_safe = True
        if re.search(r"\btheorem\s+(Reach_|reach_|Liveness_|liveness_)", stripped):
            saw_reach = True

    if not saw_tracks:
        fail("04-lean/: missing `@tracks` comments linking Lean items to M/P IDs")
    if not saw_safe:
        fail("04-lean/: missing `theorem Safe_*` safety theorems")
    if not saw_reach:
        fail("04-lean/: missing paired `theorem Reach_*` / `Liveness_*` non-vacuity witness theorems")

    res = subprocess.run(["lake", "build"], cwd=str(lean_dir), text=True, capture_output=True)
    if res.returncode != 0:
        sys.stderr.write(res.stdout + "\n" + res.stderr + "\n")
        fail("04-lean/: `lake build` failed")
    print(f"OK [Stage 4] 04-lean/ (rev {rev4} -> math rev {dep4}, {len(lean_files)} Lean files, 0 sorry/axiom, paired Safe+Reach, `lake build` green)")

if level >= 5:
    rev5, dep5, txt5 = parse_header(base / "05-derived-spec.md", need_dep=True)
    if dep5 != rev4:
        fail(f"STALE_ARTIFACT: 05-derived-spec.md depends_on_rev={dep5}, but 04-lean/MANIFEST.md is rev={rev4}")
    check_cleanroom_text("05-derived-spec.md", txt5)
    print(f"OK [Stage 5A] 05-derived-spec.md (rev {rev5} -> lean rev {dep5}, clean-room verified)")

if level >= 6:
    rev6, dep6, txt6 = parse_header(base / "06-repo-diff.md", need_dep=True)
    if dep6 != rev5:
        fail(f"STALE_ARTIFACT: 06-repo-diff.md depends_on_rev={dep6}, but 05-derived-spec.md is rev={rev5}")
    print(f"OK [Stage 5B] 06-repo-diff.md (rev {rev6} -> spec rev {dep6})")

print(f"PASSED: pipeline verified through `{target}`.")
PY
