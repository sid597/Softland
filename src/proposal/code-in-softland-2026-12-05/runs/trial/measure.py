#!/usr/bin/env python3
"""Counts what an agent of the trial did, from its transcript (JSON lines).

  python3 -I measure.py <transcript.jsonl> <S|F>

For each task (between the markers TRIAL-<S|F>-T<n>-START and -END that the
agent printed with bash): tool calls by tool, the characters of the tool
results (what the agent was given to read), the characters of the tool
inputs (what it wrote), and the seconds between the markers. A task whose
START was printed twice (after an outage) gives both spans. The transcript
is read as data and nothing of it is printed but counts."""
import json, re, sys, collections

path, label = sys.argv[1], sys.argv[2]
mark = re.compile(r"TRIAL-%s-T(\d)-(START|END) (\d+)(?: (\S+))?" % label)

def blocks(x):
    if isinstance(x, dict):
        if x.get("type") in ("tool_use", "tool_result"):
            yield x
        for v in x.values():
            yield from blocks(v)
    elif isinstance(x, list):
        for v in x:
            yield from blocks(v)

def chars(x):
    if isinstance(x, str):
        return len(x)
    if isinstance(x, dict):
        return sum(chars(v) for v in x.values())
    if isinstance(x, list):
        return sum(chars(v) for v in x)
    return 0

def text(x):
    if isinstance(x, str):
        return x
    if isinstance(x, dict):
        return " ".join(text(v) for v in x.values())
    if isinstance(x, list):
        return " ".join(text(v) for v in x)
    return ""

seen, events = set(), []
for line in open(path, encoding="utf-8", errors="replace"):
    line = line.strip()
    if not line:
        continue
    try:
        obj = json.loads(line)
    except Exception:
        continue
    for b in blocks(obj):
        key = (b.get("type"), b.get("id") or b.get("tool_use_id"))
        if key in seen:
            continue
        seen.add(key)
        events.append(b)

task, per = "before", collections.OrderedDict()
names = {}
def slot(t):
    return per.setdefault(t, {"calls": collections.Counter(), "read": 0, "wrote": 0, "starts": [], "end": None, "said": None})
for b in events:
    if b["type"] == "tool_use":
        names[b.get("id")] = b.get("name")
        s = slot(task)
        s["calls"][b.get("name")] += 1
        s["wrote"] += chars(b.get("input"))
    else:
        t = text(b.get("content"))
        slot(task)["read"] += len(t)
        for m in mark.finditer(t):
            n, what, when, said = m.group(1), m.group(2), int(m.group(3)), m.group(4)
            if what == "START":
                task = "t" + n
                slot(task)["starts"].append(when)
            else:
                slot("t" + n)["end"] = when
                slot("t" + n)["said"] = said
                task = "between"
out = {}
for t, s in per.items():
    out[t] = {"calls": sum(s["calls"].values()), "by_tool": dict(s["calls"]), "chars_read": s["read"], "chars_written": s["wrote"],
              "starts": s["starts"], "end": s["end"],
              "seconds_from_first_start": (s["end"] - s["starts"][0]) if s["starts"] and s["end"] else None,
              "seconds_from_last_start": (s["end"] - s["starts"][-1]) if s["starts"] and s["end"] else None, "said": s["said"]}
print(json.dumps(out, indent=1))
