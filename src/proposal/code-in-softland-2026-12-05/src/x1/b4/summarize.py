"""Builder 4: the tables of runs/change-rate/RESULT.md, from the rows that
x1.b4.change-rate writes (changes.tsv in builder 4's scratch) and the stock in
runs/pass-e/sort.edn. Arithmetic only: it reads no git and no code.

    python3 -I src/proposal/code-in-softland-2026-12-05/src/x1/b4/summarize.py
"""
import collections, csv, re, sys

ROOT = "/home/user/Softland/src/proposal/code-in-softland-2026-12-05"
TSV = "/tmp/claude-0/s/224808294213/scratchpad/b4/changes.tsv"
CLASSES = ["wiring", "value", "computed-value", "table", "computation", "other"]

rows = list(csv.DictReader(open(TSV), delimiter="\t"))
for r in rows:
    # a part's class: after the change, or before it when it was removed
    r["class"] = r["class-after"] or r["class-before"]
    r["month"] = r["date"][:7]

stock = collections.Counter(re.findall(r":class :([a-z-]+)", open(ROOT + "/runs/pass-e/sort.edn").read()))


def pct(a, b):
    return "%.1f%%" % (100.0 * a / b) if b else "-"


def flow_table(rs, title):
    out = ["#### " + title, "",
           "| class | stock | changed | added (with file) | removed (with file) | all changes | share | per 100 of stock |",
           "|---|---|---|---|---|---|---|---|"]
    total = len(rs)
    for c in CLASSES:
        xs = [r for r in rs if r["class"] == c]
        ch = sum(r["what"] == "changed" for r in xs)
        ad = [r for r in xs if r["what"] == "added"]
        rm = [r for r in xs if r["what"] == "removed"]
        adw = sum(r["with-file"] == "true" for r in ad)
        rmw = sum(r["with-file"] == "true" for r in rm)
        n = len(xs)
        out.append("| %s | %d | %d | %d (%d) | %d (%d) | %d | %s | %s |" % (
            c, stock[c], ch, len(ad), adw, len(rm), rmw, n, pct(n, total),
            "%.0f" % (100.0 * n / stock[c]) if stock[c] else "-"))
    out.append("| **all** | %d | %d | %d | %d | %d | | |" % (
        sum(stock[c] for c in CLASSES), sum(r["what"] == "changed" for r in rs),
        sum(r["what"] == "added" for r in rs), sum(r["what"] == "removed" for r in rs), total))
    return out + [""]


def changed_share(rs, title):
    """Changed parts only (paired, text differs): the share by class, and per 100 of stock."""
    rs = [r for r in rs if r["what"] == "changed"]
    out = ["#### " + title, "", "| class | stock | share of stock | changed | share of changed | changed per 100 of stock |", "|---|---|---|---|---|---|"]
    tot_s = sum(stock[c] for c in CLASSES)
    for c in CLASSES:
        n = sum(r["class"] == c for r in rs)
        out.append("| %s | %d | %s | %d | %s | %.0f |" % (c, stock[c], pct(stock[c], tot_s), n, pct(n, len(rs)), 100.0 * n / stock[c]))
    out.append("| **all** | %d | | %d | | |" % (tot_s, len(rs)))
    return out + [""]


def which_table(rs):
    out = ["| class | changed | docstring only | comments and blank only | code |", "|---|---|---|---|---|"]
    rs = [r for r in rs if r["what"] == "changed"]
    for c in CLASSES + ["all"]:
        xs = [r for r in rs if c == "all" or r["class"] == c]
        w = collections.Counter(r["which"] for r in xs)
        n = len(xs)
        out.append("| %s | %d | %d (%s) | %d (%s) | %d (%s) |" % (
            c, n, w["docstring-only"], pct(w["docstring-only"], n), w["comments-only"], pct(w["comments-only"], n),
            w["code"], pct(w["code"], n)))
    return out + [""]


def by(rs, key, keys):
    out = ["| %s | commits | changed | of which code | added | removed | values+computed+tables changed/added/removed | computation changed/added/removed |" % key,
           "|---|---|---|---|---|---|---|---|"]
    for k in keys:
        xs = [r for r in rs if r[key] == k]
        d = [r for r in xs if r["class"] in ("value", "computed-value", "table")]
        cm = [r for r in xs if r["class"] == "computation"]
        f = lambda ys, w: sum(r["what"] == w for r in ys)
        out.append("| %s | %d | %d | %d | %d | %d | %d / %d / %d | %d / %d / %d |" % (
            k, len(set(r["commit"] for r in xs)), f(xs, "changed"),
            sum(r["what"] == "changed" and r["which"] == "code" for r in xs), f(xs, "added"), f(xs, "removed"),
            f(d, "changed"), f(d, "added"), f(d, "removed"), f(cm, "changed"), f(cm, "added"), f(cm, "removed")))
    return out + [""]


lines = []
P = lines.append
P("### 2. Stock against flow, by class (all commits)")
P("")
lines += flow_table(rows, "Every change: a part changed, added or removed")
lines += changed_share(rows, "Changed parts only (a part that was there before and after)")
lines += flow_table([r for r in rows if r["with-file"] != "true"], "Leaving out the parts added or removed with their file")

P("### 3. What the changes were, by class (changed parts only)")
P("")
lines += which_table(rows)

P("### 4. By tree and by month")
P("")
lines += by(rows, "tree", sorted(set(r["tree"] for r in rows)))
lines += by(rows, "month", sorted(set(r["month"] for r in rows)))

P("### 5. The twenty parts changed most often (changed only, by path, kind and name)")
P("")
cnt = collections.Counter((r["path"], r["kind"], r["name"], r["class"]) for r in rows if r["what"] == "changed")
codecnt = collections.Counter((r["path"], r["kind"], r["name"], r["class"]) for r in rows if r["what"] == "changed" and r["which"] == "code")
P("| times changed | of which code | path | kind | name | class (now) |")
P("|---|---|---|---|---|---|")
for (p, k, nm, c), n in cnt.most_common(20):
    P("| %d | %d | `%s` | %s | `%s` | %s |" % (n, codecnt[(p, k, nm, c)], p, k, nm, c))
P("")

P("### 6. Every value, computed value and table changed at least once")
P("")
P("Counted on parts that were paired (changed). Class is the part's class after the change; a part that moved between classes is marked.")
P("")
P("| times changed | docstring only | comments only | code | path | name | class | moved class |")
P("|---|---|---|---|---|---|---|---|")
dc = collections.defaultdict(list)
for r in rows:
    if r["what"] == "changed" and (r["class-after"] in ("value", "computed-value", "table") or r["class-before"] in ("value", "computed-value", "table")):
        dc[(r["path"], r["name"])].append(r)
for (p, nm), xs in sorted(dc.items(), key=lambda kv: (-len(kv[1]), kv[0])):
    w = collections.Counter(r["which"] for r in xs)
    moved = sorted(set("%s->%s" % (r["class-before"], r["class-after"]) for r in xs if r["class-before"] != r["class-after"]))
    P("| %d | %d | %d | %d | `%s` | `%s` | %s | %s |" % (len(xs), w["docstring-only"], w["comments-only"], w["code"], p, nm, xs[-1]["class-after"], ", ".join(moved)))
P("")
P("Parts that changed class at some change: " + ", ".join(sorted(set("`%s` %s->%s (%s)" % (r["name"], r["class-before"], r["class-after"], r["commit"]) for r in rows if r["what"] == "changed" and r["class-before"] != r["class-after"]))))
P("")

P("### 7. Large commits")
P("")
bc = collections.Counter(r["commit"] for r in rows)
big = [c for c, _ in bc.most_common(3)]
P("The three commits with the most rows: " + ", ".join("%s (%d rows)" % (c, bc[c]) for c in big))
P("")
rest = [r for r in rows if r["commit"] not in big]
lines += flow_table(rest, "Every change, without those three commits")
P("Without those three, changed parts only, what the change was:")
P("")
lines += which_table(rest)
bcc = collections.Counter(r["commit"] for r in rows if r["what"] == "changed")
bigc = [c for c, _ in bcc.most_common(3)]
P("The three commits with the most changed parts: " + ", ".join("%s (%d)" % (c, bcc[c]) for c in bigc))
P("")
rest2 = [r for r in rows if r["commit"] not in bigc]
lines += changed_share(rest2, "Changed parts only, without those three commits")
lines += which_table(rest2)

# same name, other file, same commit: a form moved between files
rem = collections.Counter((r["commit"], r["kind"], r["name"]) for r in rows if r["what"] == "removed")
add = collections.Counter((r["commit"], r["kind"], r["name"]) for r in rows if r["what"] == "added")
moved = sum(min(n, add[k]) for k, n in rem.items() if k[2])
P("Pairs of one removed and one added part in one commit with the same kind and name (a form moved between files, or a file's form removed and added again): %d." % moved)
P("")
print("\n".join(lines))

# ---------------------------------------------------------------- section 8
FILES = "/tmp/claude-0/s/224808294213/scratchpad/b4/files.tsv"
frows = list(csv.DictReader(open(FILES), delimiter="\t"))
L = []
Q = L.append


def quart(xs):
    xs = sorted(xs)
    if not xs:
        return "-"
    def q(p):
        k = (len(xs) - 1) * p
        f = int(k); c = min(f + 1, len(xs) - 1)
        return xs[f] + (xs[c] - xs[f]) * (k - f)
    return (q(.25), q(.5), q(.75), xs[-1])


def fmt(t, ratio=False):
    if t == "-":
        return "- | - | - | -"
    return " | ".join(("%.3f" % v) if ratio else ("{:,.0f}".format(v)) for v in t)


per = collections.OrderedDict()
for f in frows:
    c = per.setdefault(f["commit"], {"files": 0, "added-files": 0, "n-files": 0, "n-added": 0, "parts": 0, "parts-in-added": 0})
    if f["status"].startswith("A"):
        c["added-files"] += int(f["file-bytes-after"]); c["n-added"] += 1
    else:
        c["files"] += int(f["file-bytes-after"]); c["n-files"] += 1
added_paths = set((f["commit"], f["path"]) for f in frows if f["status"].startswith("A"))
for r in rows:
    if r["what"] in ("changed", "added"):
        k = "parts-in-added" if (r["commit"], r["path"]) in added_paths else "parts"
        per[r["commit"]][k] += int(r["bytes-after"])

Q("### 8. Bytes a commit touches: files against parts")
Q("")
Q("For each commit taken: the bytes of the scope's files that it changed, each file's text after the commit whole (a file deleted counts 0), and the bytes of the parts (no gap) that it changed or added, their text after. Files added whole are counted apart, with the parts in them. The ratio is parts over files, for the commits that changed at least one file that was there before (ratio 0 when only gaps or removals). It is the least that a writer working at the grain of parts would read against the grain of files **if it knew where to look**, and no more than that lower bound: a writer also reads around what it changes (callers, the namespace, the tests), and that is not counted here.")
Q("")


def block(cs, title):
    pre = [c for c in cs if c["n-files"] > 0]
    out = ["#### " + title, "",
           "| measure | commits | lower quartile | median | upper quartile | largest |", "|---|---|---|---|---|---|",
           "| bytes of files changed (not added) | %d | %s |" % (len(pre), fmt(quart([c["files"] for c in pre]))),
           "| bytes of parts changed or added in them | %d | %s |" % (len(pre), fmt(quart([c["parts"] for c in pre]))),
           "| ratio, parts over files | %d | %s |" % (len(pre), fmt(quart([c["parts"] / c["files"] for c in pre if c["files"]]), True)),
           "| bytes of files added whole (commits that add one) | %d | %s |" % (sum(1 for c in cs if c["n-added"]), fmt(quart([c["added-files"] for c in cs if c["n-added"]]))),
           ""]
    tf = sum(c["files"] for c in pre); tp = sum(c["parts"] for c in pre)
    out.append("Summed over these commits: files %s bytes, parts %s bytes, ratio of the sums %.3f." % ("{:,}".format(tf), "{:,}".format(tp), tp / tf if tf else 0))
    return out + [""]


cs = list(per.values())
L += block(cs, "All %d commits taken" % len(cs))
big3 = sorted(per, key=lambda k: -per[k]["files"])[:3]
L += block([v for k, v in per.items() if k not in big3], "Leaving out the three commits with the most bytes of files changed (%s)" % ", ".join(big3))
Q("Per commit (files changed in place or moved; files added whole apart):")
Q("")
Q("| commit | date | files | bytes of files | bytes of parts changed or added | ratio | files added | bytes of files added |")
Q("|---|---|---|---|---|---|---|---|")
dates = dict((f["commit"], f["date"][:10]) for f in frows)
for k, c in per.items():
    Q("| %s | %s | %d | %d | %d | %s | %d | %d |" % (k, dates[k], c["n-files"], c["files"], c["parts"], ("%.3f" % (c["parts"] / c["files"])) if c["files"] else "-", c["n-added"], c["added-files"]))
Q("")

# gaps: comment bytes
cb = sum(int(f["comment-bytes-before"]) for f in frows); ca = sum(int(f["comment-bytes-after"]) for f in frows)
moved_c = sum(1 for f in frows if f["comment-bytes-before"] != f["comment-bytes-after"])
Q("Gaps (between forms): over all %d file changes, comment bytes in gaps summed before %s, after %s; %d file changes moved the comment bytes in their gaps. Per file and commit in `gaps.edn`." % (len(frows), "{:,}".format(cb), "{:,}".format(ca), moved_c))
print("\n".join(L))
