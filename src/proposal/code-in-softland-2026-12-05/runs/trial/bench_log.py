#!/usr/bin/env python3
"""Sums the bench's log (one EDN map a call) by task.

  python3 -I bench_log.py <bench-log.edn> [<from-time> [<to-time>]]

For each task: calls by name, reads, places, bytes read, facts and bytes
written, the calls that did not answer `:ok`, and the milliseconds inside
the calls. Times are compared as text (ISO, UTC). The maps are flat; this
reads the subset of EDN that they use. A line that counts more than 10,000
reads is marked suspect and its reads are left out of the sum (one line of
the first try counted 2,236,976 range reads in 25 s, which cannot be)."""
import sys, json, collections

def read_edn(s, i=0):
    n = len(s)
    def ws(i):
        while i < n and (s[i] in " \t\r\n,"):
            i += 1
        return i
    def val(i):
        i = ws(i)
        c = s[i]
        if c == "{":
            i += 1; d = {}
            while True:
                i = ws(i)
                if s[i] == "}":
                    return d, i + 1
                k, i = val(i); v, i = val(i); d[str(k)] = v
        if c == "[" or c == "(":
            end = "]" if c == "[" else ")"
            i += 1; a = []
            while True:
                i = ws(i)
                if s[i] == end:
                    return a, i + 1
                v, i = val(i); a.append(v)
        if c == "#" and s[i + 1] == "{":
            i += 2; a = []
            while True:
                i = ws(i)
                if s[i] == "}":
                    return a, i + 1
                v, i = val(i); a.append(v)
        if c == '"':
            j = i + 1; out = []
            while s[j] != '"':
                if s[j] == "\\":
                    out.append(s[j + 1]); j += 2
                else:
                    out.append(s[j]); j += 1
            return "".join(out), j + 1
        j = i
        while j < n and s[j] not in " \t\r\n,{}[]()\"":
            j += 1
        tok = s[i:j]
        try:
            return int(tok), j
        except ValueError:
            pass
        try:
            return float(tok), j
        except ValueError:
            pass
        return {"nil": None, "true": True, "false": False}.get(tok, tok), j
    return val(i)

path = sys.argv[1]
lo = sys.argv[2] if len(sys.argv) > 2 else ""
hi = sys.argv[3] if len(sys.argv) > 3 else "9"
per = collections.OrderedDict()
bad = 0
for line in open(path, encoding="utf-8"):
    line = line.strip()
    if not line:
        continue
    try:
        m, _ = read_edn(line)
    except Exception:
        bad += 1
        continue
    t = m.get(":time", "")
    if not (lo <= t <= hi):
        continue
    s = per.setdefault(m.get(":task"), {"calls": collections.Counter(), "not_ok": collections.Counter(), "reads": 0, "places": 0,
                                         "read_bytes": 0, "wrote_facts": 0, "wrote_bytes": 0, "ms": 0, "first": t, "last": t})
    s["calls"][m.get(":call")] += 1
    r = m.get(":result")
    if r != ":ok":
        s["not_ok"][json.dumps(r, sort_keys=True)[:80]] += 1
    suspect = isinstance(m.get(":reads"), int) and m[":reads"] > 10000
    if suspect:
        # more reads than a call can make in its time: a fault of the bench's counter
        s["suspect_lines"] = s.get("suspect_lines", 0) + 1
    for k, f in ((":reads", "reads"), (":places", "places"), (":read-bytes", "read_bytes"), (":wrote-facts", "wrote_facts"), (":wrote-bytes", "wrote_bytes"), (":ms", "ms")):
        v = m.get(k)
        if isinstance(v, (int, float)) and not (suspect and k == ":reads"):
            s[f] += v
    s["last"] = t
out = {}
for task, s in per.items():
    out[task] = dict(s, calls=dict(s["calls"]), not_ok=dict(s["not_ok"]), n=sum(s["calls"].values()))
print(json.dumps({"lines_not_read": bad, "by_task": out}, indent=1))
