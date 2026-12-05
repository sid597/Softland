#!/usr/bin/env bash
# Task 1, the limit: DONE or NOT DONE with reasons.  usage: check-t1.sh <tree>
#
# What counts as "a sentence, docstring or check that still says 256" is a
# list of patterns, made by builder 5 from reading every 255/256/257 of the
# tree at 26937a0e (runs/builder-5-notes.md says how): the places where 256
# stands for the facts of one act, and the numbers that are made from it.
set -u
tree="$(cd "${1:?usage: check-t1.sh <tree>}" && pwd)" || exit 2
. "$(dirname "$0")/proofs-of.sh"
reasons=""
echo "check-t1 on $tree"
decl="$tree/src-store/softland/store/door/declaration.clj"

python3 - "$tree" "$decl" > /tmp/claude-0/s/224808294213/scratchpad/trial/s/check-t1-$$.txt <<'EOF'
import os, re, sys
tree, decl = sys.argv[1], sys.argv[2]
out = []
try:
    src = open(decl, encoding="utf-8").read()
except OSError:
    print("REASON no src-store/softland/store/door/declaration.clj"); sys.exit()

def def_value(name):
    m = re.search(r'\(def\s+' + re.escape(name) + r'\s+(?:"((?:[^"\\]|\\.)*)"\s+)?([^\s)]+)\s*\)', src)
    return (m.group(1) or "", m.group(2)) if m else (None, None)

_, facts = def_value("max-facts")
doc_ab, act_bytes = def_value("max-act-bytes")
print("NOTE max-facts is %s; max-act-bytes is %s" % (facts, act_bytes))
if facts != "300":
    print("REASON max-facts is %s, not 300" % facts)

try:
    f = int(facts)
except (TypeError, ValueError):
    f = None
try:
    ab = int(eval(act_bytes, {"__builtins__": {}})) if act_bytes and re.fullmatch(r'[0-9 *+()]+', act_bytes) else int(act_bytes)
except Exception:
    ab = None
if doc_ab is not None and "`max-facts` times" in doc_ab.replace("\n", " ").replace("  ", " ") and f is not None and ab is not None and ab != f * (65536 + 8192):
    print("REASON max-act-bytes is %s, but its docstring says it is `max-facts` times (65,536 + 8,192), which is %d for %d facts" % (ab, f * (65536 + 8192), f))

q = os.path.join(tree, "src-store/softland/store/read_path/query.clj")
try:
    qs = open(q, encoding="utf-8").read()
    m = re.search(r':run-start-places\s+(\d+)', qs)
    if f is not None and m and int(m.group(1)) < f and "whole in one call" in qs:
        print("REASON the read path's :run-start-places is %s, under %d facts, while its docstring says that an entity that one act wrote is whole in one call" % (m.group(1), f))
except OSError:
    pass

patterns = [
    (r'\b256 facts\b', "256 facts"),
    (r'\b257 facts\b', "257 facts (one over the old limit)"),
    (r'\b256 (full |plain )?values\b', "256 values"),
    (r'\ban act of 256\b', "an act of 256"),
    (r'\bup to 256 (places|values)\b', "up to 256 places or values"),
    (r'\(many-facts 25[67]\)|\(many 25[67]\)|\bfacts-25[67]\b', "a check at 256 or 257 facts"),
    (r'\(\* 256 \(\+ 65536', "256 times (65536 + 8192)"),
    (r'\[256 1024 65536 ', "the seven limits with 256 first"),
    (r'256 x \(65,536|: 256 times$', "256 times a value's bound"),
    (r'16,?851,?968', "16,851,968 (256 full values)"),
    (r'300 facts that each hold a value.*too-many-facts', "300 facts held to be too many"),
]
if ab is not None and ab != 18874368:
    patterns.append((r'18,?874,?36[89]|\b18 times 2\^20\b', "18,874,368, the old bound on an act"))
for root, dirs, files in os.walk(tree):
    dirs[:] = [d for d in dirs if d != ".git"]
    for name in files:
        p = os.path.join(root, name)
        try:
            lines = open(p, encoding="utf-8").read().split("\n")
        except (UnicodeDecodeError, OSError):
            continue
        for i, l in enumerate(lines, 1):
            for rx, what in patterns:
                if re.search(rx, l):
                    out.append("%s:%d: [%s] %s" % (os.path.relpath(p, tree), i, what, l.strip()[:140]))
                    break
if out:
    print("REASON %d lines still state the old limit or a number made from it:" % len(out))
    for o in out[:60]:
        print("LINE " + o)
    if len(out) > 60:
        print("LINE ... and %d more" % (len(out) - 60))
EOF
res=/tmp/claude-0/s/224808294213/scratchpad/trial/s/check-t1-$$.txt
grep '^NOTE' "$res" | sed 's/^NOTE /  /'
reasons="$(grep -E '^(REASON|LINE)' "$res" | sed -e 's/^REASON //' -e 's/^LINE /    /')
"
[ "$(echo "$reasons" | grep -c .)" = 0 ] && reasons=""

proofs_of "$tree"
reasons="${reasons}${PROOF_REASONS}"
if [ -z "$reasons" ]; then echo "DONE"; exit 0; else echo "NOT DONE"; printf '%s' "$reasons" | sed -e '/^    /!s/^/  - /'; exit 1; fi
