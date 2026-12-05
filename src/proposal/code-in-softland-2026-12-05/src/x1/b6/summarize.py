"""Builder 6: the tables of runs/other-repos/RESULT.md, from what
x1.b6.other-repos wrote (changes.tsv and written.tsv in builder 6's scratch,
the stock in runs/other-repos/<tag>/run.edn). Arithmetic only: it reads no
git and no code. The per-class tables follow builder 4's summarize.py
(sections 2, 3 and 9, shortened); that file is not changed.

    python3 -I src/proposal/code-in-softland-2026-12-05/src/x1/b6/summarize.py ring next-jdbc ...
"""
import collections, csv, re, sys

ROOT = "/home/user/Softland/src/proposal/code-in-softland-2026-12-05"
SCRATCH = "/tmp/claude-0/s/224808294213/scratchpad/b6/out"
CLASSES = ["wiring", "value", "computed-value", "table", "computation", "other"]
SMALL = 10  # a class with fewer parts in the stock than this gives no rate worth the name


def pct(a, b):
    return "%.1f%%" % (100.0 * a / b) if b else "-"


def mark(stock_n, text):
    return text + " †" if stock_n < SMALL else text


def load(tag):
    rows = list(csv.DictReader(open("%s/%s/changes.tsv" % (SCRATCH, tag)), delimiter="\t"))
    for r in rows:
        r["class"] = r["class-after"] or r["class-before"]
    written = list(csv.DictReader(open("%s/%s/written.tsv" % (SCRATCH, tag)), delimiter="\t"))
    for w in written:
        for k in w:
            if k not in ("commit", "date"):
                w[k] = int(w[k])
    run = open("%s/runs/other-repos/%s/run.edn" % (ROOT, tag)).read()
    bc = re.search(r":by-class\s*\{([^}]*)\}", run).group(1)
    stock = collections.Counter({k: int(v) for k, v in re.findall(r":([a-z-]+) (\d+)", bc)})
    meta = {
        "commits": int(re.search(r":commits-taken (\d+)", run).group(1)),
        "head": re.search(r':head "([0-9a-f]{8})', run).group(1),
        "branch": re.search(r':branch "([^"]+)"', run).group(1),
        "left-out": len(re.findall(r":side :", run)),
        "nil-cut-stock": re.search(r":nil-cut\s*\[([^\]]*)\]", run).group(1).split(),
        "files": int(re.search(r":stock\s*\{:files (\d+)", run).group(1)),
        "bytes": int(re.search(r":bytes (\d+)", run).group(1)),
        "boundary": re.search(r":boundary-reached\s*(nil|\{[^}]*\})", run).group(1),
    }
    dates = sorted(r["date"][:10] for r in rows)
    fo = re.search(r":folders\s*\{([^}]*)\}", run).group(1)
    taken = collections.Counter()
    for f, n in re.findall(r'"([^"]*)"\s+(\d+)', fo):
        taken[f.split("/")[0] if f else "(root)"] += int(n)
    meta["taken"] = taken
    oo = re.search(r":out-folders-at-head\s*\{([^}]*)\}", run).group(1)
    meta["out"] = [(f, int(n)) for f, n in re.findall(r'"([^"]*)"\s+(\d+)', oo)]
    meta["from"], meta["to"] = (dates[0], dates[-1]) if dates else ("-", "-")
    return rows, written, stock, meta


def changed_per_100(rows, stock, c):
    n = sum(r["what"] == "changed" and r["class"] == c for r in rows)
    return (100.0 * n / stock[c]) if stock[c] else None, n


def doc_share(rows, c):
    xs = [r for r in rows if r["what"] == "changed" and r["class"] == c]
    return (100.0 * sum(r["which"] == "docstring-only" for r in xs) / len(xs)) if xs else None, len(xs)


def doc_cell(rows, c):
    """The docstring-only share; in brackets, with `defproject` forms left out
    (the version string after a project's name passes the docstring rule)."""
    ds, _ = doc_share(rows, c)
    if ds is None:
        return "-"
    nodp = [r for r in rows if r["kind"] != "defproject"]
    if len(nodp) == len(rows):
        return "%.1f%%" % ds
    d2, _ = doc_share(nodp, c)
    return "%.1f%% (%s)" % (ds, "-" if d2 is None else "%.1f%%" % d2)


def big3(rows):
    bcc = collections.Counter(r["commit"] for r in rows if r["what"] == "changed")
    return [c for c, _ in bcc.most_common(3)]


def grains(written):
    pre = [w for w in written if w["files"] > 0]
    d = sum(w["diff"] for w in pre)
    return {k: (sum(w[k] for w in pre) / d if d else None) for k in ("whole-files", "parts", "parts-doc-apart")}, d


def f0(x):
    return "-" if x is None else "%.0f" % x


def f2(x):
    return "-" if x is None else "%.2f" % x


def headline(tag, rows, written, stock, meta):
    defs = sum(stock[c] for c in ("value", "computed-value", "table", "computation"))
    vt = sum(stock[c] for c in ("value", "computed-value", "table"))
    comp, _ = changed_per_100(rows, stock, "computation")
    val, _ = changed_per_100(rows, stock, "value")
    tab, _ = changed_per_100(rows, stock, "table")
    ratio = (tab / comp) if (tab is not None and comp) else None
    ds, _ = doc_share(rows, "computation")
    g, _ = grains(written)
    return "| %s | %d | %d | %s | %s | %s | %s | %s | %s | %s | %s |" % (
        tag, meta["commits"], sum(stock[c] for c in CLASSES), pct(vt, defs),
        mark(stock["computation"], f0(comp)), mark(stock["value"], f0(val)), mark(stock["table"], f0(tab)),
        mark(min(stock["table"], stock["computation"]), f2(ratio)),
        doc_cell(rows, "computation"), f2(g["whole-files"]), f2(g["parts"]))


def headline_without(tag, rows, stock):
    b = big3(rows)
    rest = [r for r in rows if r["commit"] not in b]
    comp, _ = changed_per_100(rest, stock, "computation")
    val, _ = changed_per_100(rest, stock, "value")
    tab, _ = changed_per_100(rest, stock, "table")
    ratio = (tab / comp) if (tab is not None and comp) else None
    ds, _ = doc_share(rest, "computation")
    return "| %s | %s | %s | %s | %s | %s | %s |" % (
        tag, ", ".join(b), mark(stock["computation"], f0(comp)), mark(stock["value"], f0(val)),
        mark(stock["table"], f0(tab)), mark(min(stock["table"], stock["computation"]), f2(ratio)),
        doc_cell(rest, "computation"))


def section(tag, rows, written, stock, meta):
    L = []
    P = L.append
    P("### %s" % tag)
    P("")
    P("Branch `%s` at `%s`; %d commits taken, dated %s to %s; stock: %d files, %s bytes. "
      "Shallow boundary met on the first-parent line: %s. Files the cutter gave nil for: %d in the history (sides of a file change), %d in the stock%s."
      % (meta["branch"], meta["head"], meta["commits"], meta["from"], meta["to"], meta["files"],
         "{:,}".format(meta["bytes"]), "no" if meta["boundary"] == "nil" else "yes, the history stops there",
         meta["left-out"], len(meta["nil-cut-stock"]),
         (" (" + ", ".join("`%s`" % p.strip('"') for p in meta["nil-cut-stock"]) + ")") if meta["nil-cut-stock"] else ""))
    P("")
    P("Folders taken (Clojure files of the stock by first folder): " + ", ".join("`%s` %d" % (f, n) for f, n in sorted(meta["taken"].items(), key=lambda kv: -kv[1])) + ".")
    P("")
    P("Put out by the folder rule (Clojure files at HEAD): " + (", ".join("`%s` %d" % (f, n) for f, n in sorted(meta["out"], key=lambda kv: -kv[1])[:10]) + (", ..." if len(meta["out"]) > 10 else "") if meta["out"] else "none") + ".")
    P("")
    P("| class | stock | changed | added (with file) | removed (with file) | changed per 100 of stock | all changes per 100 of stock |")
    P("|---|---|---|---|---|---|---|")
    for c in CLASSES:
        xs = [r for r in rows if r["class"] == c]
        ch = sum(r["what"] == "changed" for r in xs)
        ad = [r for r in xs if r["what"] == "added"]
        rm = [r for r in xs if r["what"] == "removed"]
        adw = sum(r["with-file"] == "true" for r in ad)
        rmw = sum(r["with-file"] == "true" for r in rm)
        s = stock[c]
        P("| %s | %d | %d | %d (%d) | %d (%d) | %s | %s |" % (
            c, s, ch, len(ad), adw, len(rm), rmw,
            mark(s, f0(100.0 * ch / s) if s else "-"), mark(s, f0(100.0 * len(xs) / s) if s else "-")))
    P("| **all** | %d | %d | %d | %d | | |" % (sum(stock[c] for c in CLASSES), sum(r["what"] == "changed" for r in rows),
                                           sum(r["what"] == "added" for r in rows), sum(r["what"] == "removed" for r in rows)))
    P("")
    P("What the changes were (changed parts only):")
    P("")
    P("| class | changed | docstring only | comments and blank only | code |")
    P("|---|---|---|---|---|")
    ch = [r for r in rows if r["what"] == "changed"]
    for c in CLASSES + ["all"]:
        xs = [r for r in ch if c == "all" or r["class"] == c]
        w = collections.Counter(r["which"] for r in xs)
        n = len(xs)
        P("| %s | %d | %d (%s) | %d (%s) | %d (%s) |" % (
            c, n, w["docstring-only"], pct(w["docstring-only"], n), w["comments-only"], pct(w["comments-only"], n),
            w["code"], pct(w["code"], n)))
    P("")
    b = big3(rows)
    bcc = collections.Counter(r["commit"] for r in rows if r["what"] == "changed")
    ok = collections.Counter(r["kind"] for r in rows if r["class"] == "other")
    if ok:
        P("Changes to parts of class other, by kind: " + ", ".join("%s %d" % kv for kv in ok.most_common(4)) + ". (`reader` is a top-level reader conditional `#?(...)`: whatever it holds, the sort calls it other.)")
        P("")
    dp = [r for r in ch if r["kind"] == "defproject"]
    if dp:
        ndp = len(set(r["path"] for r in rows if r["kind"] == "defproject"))
        cc = sum(r["class"] == "computation" for r in ch) - len(dp)
        P("Of these, `defproject` forms (counted as computation): %d changed, %d of them docstring only (a version string after the project's name passes the docstring rule). Computation without them: %d changed, %s per 100 of the stock less the %d `project.clj` files' forms." % (
            len(dp), sum(r["which"] == "docstring-only" for r in dp), cc, f0(100.0 * cc / (stock["computation"] - ndp)), ndp))
        P("")
    P("The three commits with the most changed parts: %s, of %d changed parts in all." % (
        ", ".join("`%s` (%d)" % (c, bcc[c]) for c in b), len(ch)))
    P("")
    g, d = grains(written)
    pre = [w for w in written if w["files"] > 0]
    withd = [w for w in pre if w["diff"] > 0]

    def med(xs):
        xs = sorted(xs)
        n = len(xs)
        return None if not n else (xs[n // 2] if n % 2 else (xs[n // 2 - 1] + xs[n // 2]) / 2.0)
    P("Bytes each grain would write beside the diff (commits that changed a file that was there before: %d; files added whole are counted apart: %d files, %s bytes; files the cutter gave nil for, left out of the grains: %d):" % (
        len(pre), sum(w["added-files"] for w in written), "{:,}".format(sum(w["added-bytes"] for w in written)),
        sum(w["nil-cut-files"] for w in written)))
    P("")
    P("| grain | sum, bytes | ratio of sums to diff | median of per-commit ratios |")
    P("|---|---|---|---|")
    for k, label in (("diff", "diff"), ("whole-files", "whole files"), ("parts", "parts (with gaps)"), ("parts-doc-apart", "parts, docstring apart")):
        s = sum(w[k] for w in pre)
        P("| %s | %s | %s | %s |" % (label, "{:,}".format(s), f2(s / d if d else None),
                                    f2(med([w[k] / w["diff"] for w in withd]))))
    P("")
    # every table changed at least once
    tc = collections.Counter((r["path"], r["name"]) for r in ch if r["class"] == "table")
    if tc:
        P("Tables changed (times, path, name): " + "; ".join("%d `%s` `%s`" % (n, p, nm) for (p, nm), n in tc.most_common(12)) + ("; ..." if len(tc) > 12 else ""))
        P("")
    return L


tags = sys.argv[1:]
data = {t: load(t) for t in tags}

out = []
O = out.append
O("| repository | commits | parts in stock | values and tables, share of definitions | changed per 100: computation | values | tables | tables / computation | docstring only, of computation changed | whole files × diff | parts × diff |")
O("|---|---|---|---|---|---|---|---|---|---|---|")
O("| Softland (builder 4) | 96 | 1,226 | 10.3% | 200 | 203 | 607 | 3.04 | 55.4% | 8.17 | 3.54 |")
for t in tags:
    O(headline(t, *data[t]))
O("")
O("Without the three commits with the most changed parts in each repository:")
O("")
O("| repository | commits left out | changed per 100: computation | values | tables | tables / computation | docstring only, of computation changed |")
O("|---|---|---|---|---|---|---|")
O("| Softland (builder 4) | 752feb3c, 9d08cf53, b6c3f5de | 98 | 96 | 450 | 4.60 | 31.8% |")
for t in tags:
    rows, written, stock, meta = data[t]
    O(headline_without(t, rows, stock))
O("")
for t in tags:
    out += section(t, *data[t])
print("\n".join(out))
