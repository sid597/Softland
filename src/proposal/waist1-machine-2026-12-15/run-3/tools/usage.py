#!/usr/bin/env python3
"""Token use, turns, tool calls and long waits of Claude Code sessions, read
from their transcripts (JSONL). Prints one line for each transcript.

    usage.py <file-or-dir> [<file-or-dir> ...]

A directory is read for *.output and *.jsonl files. A worker's transcript is
`<task folder>/<agent id>.output`; a main session's is
`~/.claude/projects/<project>/<session id>.jsonl` (pass `--main` before it to
count only its own turns and not its workers').

For each model reply the `usage` fields are counted once for each reply id.
"wait" adds up every gap of more than ten minutes between a tool call and the
next line: a foreground shell command is cut off after ten minutes, so such a
gap is most likely a wait on an approval. It prints no content of a session
but the first words of the prompt that started it, as a label.
"""
import sys, os, json, datetime, collections

IST = datetime.timezone(datetime.timedelta(hours=5, minutes=30))


def stamp(o):
    t = o.get("timestamp")
    if not t:
        return None
    try:
        return datetime.datetime.fromisoformat(t.replace("Z", "+00:00"))
    except ValueError:
        return None


def scan(path, main_only=False):
    replies, models = {}, collections.Counter()
    first = last = prev = None
    tools, wait, label = 0, 0.0, ""
    for line in open(path, errors="replace"):
        try:
            o = json.loads(line)
        except ValueError:
            continue
        if not isinstance(o, dict):
            continue
        if main_only and o.get("isSidechain"):
            continue
        t = stamp(o)
        m = o.get("message") if isinstance(o.get("message"), dict) else None
        called = False
        if m and o.get("type") == "user" and not label:
            c = m.get("content")
            text = c if isinstance(c, str) else " ".join(
                b.get("text", "") for b in c if isinstance(b, dict)) if isinstance(c, list) else ""
            for word in text.split():
                if word.endswith(".md"):
                    label = os.path.basename(word)
                    break
            label = label or " ".join(text.split())[:40]
        if m and o.get("type") == "assistant":
            u = m.get("usage") or {}
            replies[m.get("id") or o.get("uuid")] = tuple(
                u.get(k, 0) or 0 for k in ("input_tokens", "cache_creation_input_tokens",
                                           "cache_read_input_tokens", "output_tokens"))
            if m.get("model"):
                models[m["model"].replace("claude-", "")] += 1
            for b in m.get("content") or []:
                if isinstance(b, dict) and b.get("type") == "tool_use":
                    tools += 1
                    called = True
            if t:
                first, last = first or t, t
        if t:
            if prev and prev[1] and (t - prev[0]).total_seconds() > 600:
                wait += (t - prev[0]).total_seconds()
            prev = (t, called)
    tot = [sum(r[i] for r in replies.values()) for i in range(4)]
    return dict(label=label, models=",".join(models), first=first, last=last, turns=len(replies),
                tools=tools, inp=tot[0], cw=tot[1], cr=tot[2], out=tot[3], wait=wait)


def main(args):
    files, main_only = [], set()
    flag = False
    for a in args:
        if a == "--main":
            flag = True
            continue
        if os.path.isdir(a):
            files += sorted(os.path.join(a, f) for f in os.listdir(a)
                            if f.endswith((".output", ".jsonl")))
        else:
            files.append(a)
            if flag:
                main_only.add(a)
        flag = False
    head = f"{'label':24} {'model':12} {'start':5} {'end':5} {'min':>4} {'turns':>5} {'tools':>5} " \
           f"{'cache-write':>11} {'cache-read':>12} {'output':>9} {'wait':>5}"
    print(head)
    by_model = collections.defaultdict(lambda: [0, 0, 0])
    for f in files:
        try:
            r = scan(f, f in main_only)
        except OSError:
            continue
        if not r["first"]:
            continue
        mins = (r["last"] - r["first"]).total_seconds() / 60
        print(f"{r['label'][:24]:24} {r['models'][:12]:12} "
              f"{r['first'].astimezone(IST):%H:%M} {r['last'].astimezone(IST):%H:%M} {mins:4.0f} "
              f"{r['turns']:5d} {r['tools']:5d} {r['cw']:11,d} {r['cr']:12,d} {r['out']:9,d} "
              f"{r['wait'] / 60:4.0f}m")
        for i, k in enumerate(("cw", "cr", "out")):
            by_model[r["models"]][i] += r[k]
    for m, (cw, cr, out) in sorted(by_model.items()):
        print(f"{'ALL ' + m:24} {'':12} {'':5} {'':5} {'':4} {'':5} {'':5} {cw:11,d} {cr:12,d} {out:9,d}")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(sys.argv[1:])
