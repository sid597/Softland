#!/usr/bin/env python3
"""The labeller's only window on the sample.
  python3 -I view.py rows <from> <to>     rows from..to-1, compact
  python3 -I view.py cand <row> <i>       the text of candidate i of a row called new
  python3 -I view.py full <row>           a row's before and after texts, whole
"""
import json, sys, difflib
rows = json.load(open("/tmp/claude-0/s/224808294213/scratchpad/labeller/sample.json", encoding="utf-8"))
by = {r["row"]: r for r in rows}

def head(p):
    return "%s  %s  %s  (%d chars)" % (p.get("path"), p.get("kind"), p.get("name"), len(p.get("text") or ""))

def cut(t, n):
    t = t or ""
    return t if len(t) <= n else t[:n] + "\n… (cut, %d chars in all)" % len(t)

cmd = sys.argv[1]
if cmd == "rows":
    a, b = int(sys.argv[2]), int(sys.argv[3])
    for i in range(a, b):
        r = by.get(i)
        if r is None:
            continue
        print("=" * 70)
        print("ROW %d   commit %s" % (i, r["commit"][:8]))
        af = r["after"]
        if "before" in r:
            be = r["before"]
            print("KIND: matched")
            print("before: " + head(be))
            print("after:  " + head(af))
            if (be.get("text") or "") == (af.get("text") or ""):
                print("texts: equal")
                print("text:\n" + repr(be["text"]) if len(be.get("text") or "") < 40 else "text:\n" + cut(be["text"], 500))
            else:
                print("before text:\n" + cut(be["text"], 600))
                d = list(difflib.unified_diff((be.get("text") or "").split("\n"), (af.get("text") or "").split("\n"), lineterm="", n=1))
                print("diff before -> after (%d lines%s):" % (len(d), ", first 40 shown" if len(d) > 40 else ""))
                print("\n".join(l[:200] for l in d[2:42]))
        else:
            cs = r.get("removed-unmatched-in-commit") or []
            print("KIND: called new   (parts removed in this commit with no match: %s; shown: %d)" % (r.get("removed-unmatched-count"), len(cs)))
            print("after:  " + head(af))
            print("after text:\n" + cut(af["text"], 700))
            for j, c in enumerate(cs):
                print("  cand %d: %s" % (j, head(c)))
elif cmd == "cand":
    r = by[int(sys.argv[2])]
    c = r["removed-unmatched-in-commit"][int(sys.argv[3])]
    print(head(c)); print(cut(c["text"], 3000))
elif cmd == "full":
    r = by[int(sys.argv[2])]
    for k in ("before", "after"):
        if k in r:
            print("---- " + k + ": " + head(r[k])); print(cut(r[k]["text"], 4000))
