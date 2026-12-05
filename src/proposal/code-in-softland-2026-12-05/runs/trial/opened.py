#!/usr/bin/env python3
"""Lists which paths an agent of the trial opened, from its transcript.

  python3 -I opened.py <transcript.jsonl>

Printed: for the tools that read files (Read, Grep, Glob), each distinct
path with its count; and each distinct path-like word in a Bash command
that points into the repository's code trees, the other agent's folders or
a tree that the bench's `out` made. Nothing of what the agent read or
thought is printed, only paths and counts. It is the check that the agent
of the store opened no file of the code."""
import json, re, sys, collections

path = sys.argv[1]
CODE = re.compile(r"(/home/user/Softland/(?:src-[a-z]+|test-[a-z]+|deps\.edn|src/app)[^\s\"';|)]*|[^\s\"';|)]*/trial/f/[^\s\"';|)]*|[^\s\"';|)]*/trial/s/(?!in/|in\b|check-home)[^\s\"';|)]*)")
tools = collections.Counter()
reads = collections.Counter()
bash_paths = collections.Counter()
bash_heads = collections.Counter()
seen = set()

def uses(x):
    if isinstance(x, dict):
        if x.get("type") == "tool_use":
            yield x
        for v in x.values():
            yield from uses(v)
    elif isinstance(x, list):
        for v in x:
            yield from uses(v)

for line in open(path, encoding="utf-8", errors="replace"):
    try:
        obj = json.loads(line)
    except Exception:
        continue
    for u in uses(obj):
        if u.get("id") in seen:
            continue
        seen.add(u.get("id"))
        name, inp = u.get("name"), u.get("input") or {}
        tools[name] += 1
        if name in ("Read", "Grep", "Glob", "Edit", "Write", "NotebookEdit"):
            p = inp.get("file_path") or inp.get("path") or inp.get("pattern") or ""
            reads[(name, p)] += 1
        elif name == "Bash":
            cmd = inp.get("command") or ""
            head = cmd.strip().split()[0] if cmd.strip() else ""
            bash_heads[head.split("/")[-1]] += 1
            for m in CODE.finditer(cmd):
                # which program touched it: the word that starts the command segment
                seg = cmd[:m.start()].split("|")[-1].split("&&")[-1].split(";")[-1].strip().split()
                prog = seg[0].split("/")[-1] if seg else "?"
                bash_paths[(prog, m.group(1)[:110])] += 1
print(json.dumps({
    "tools": dict(tools),
    "file_tools": [[n, p, c] for (n, p), c in sorted(reads.items())],
    "bash_first_words": dict(bash_heads.most_common(25)),
    "bash_paths_into_code_or_trees": [[prog, p, c] for (prog, p), c in sorted(bash_paths.items())],
}, indent=1))
