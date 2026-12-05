#!/usr/bin/env python3
"""Tables (and values) held against functions of their own size.

  python3 -I runs/change-rate/by_size.py          (from the experiment's folder)

The examiner's second read, finding 4: dividing the changes by the bytes that
a class holds does not take size out, because changes do not rise in step
with bytes. What takes it out is to hold a table against functions of its
own size. What was expected is in LOG.md, "Tables against functions of their
own size, before the count"; it was no blind guess.

The count, for a class X (tables, values) against computation:
  - every part is put in a band of bytes;
  - computation's changes for each part of a band (or, with lives, for each
    part-commit of a band) are that band's rate;
  - expected = the changes that X would have had if each of its parts were
    changed at the rate of computation in its band;
  - the ratio is the changes that X had over the expected ones.
A band in which X has parts and computation has none cannot be held against
anything: its parts and changes are left out and counted as such.

Two ways:
  with lives     Softland only. A part-commit is counted in the band of the
                 part's bytes when the commit arrives (the program of
                 by_age.py, with bands of size in place of bands of age).
  at the head    Every repository. Parts as they stand at the subject or the
                 head; a change is counted in the band of the part's bytes
                 after the change. No exposure: what the other repositories'
                 rows allow.

Reads, and computes nothing else:
  runs/change-rate/changes.tsv.gz, runs/pass-e/sort.edn                Softland
  runs/other-repos/<name>/changes.tsv.gz, stock-parts.tsv.gz           the others
  git, for the files that each of Softland's commits moved
"""
import collections, datetime, gzip, re, subprocess

SCOPE = ["src-store", "src-auth", "src-wire", "src-runtime", "src-command"]
CUTS = {"six bands": [200, 500, 1000, 2000, 4000],
        "powers of two": [64, 128, 256, 512, 1024, 2048, 4096, 8192]}
REPOS = ["ring", "next-jdbc", "sci", "malli", "clj-kondo", "penpot"]
ROOT = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, check=True).stdout.strip()


def band(edges, size):
    for i, e in enumerate(edges):
        if size < e:
            return i
    return len(edges)


def band_name(edges, i):
    if i == 0:
        return f"under {edges[0]:,}"
    if i == len(edges):
        return f"over {edges[-1]:,}"
    return f"{edges[i - 1]:,} to {edges[i]:,}"


def standardised(expo, changed, x, edges):
    """(observed, expected, parts or part-commits left out, changes left out) of class x against computation."""
    obs = exp = out_parts = out_changes = 0
    for i in range(len(edges) + 1):
        ex, ec = expo[(x, i)], expo[("computation", i)]
        if ex == 0 and changed[(x, i)] == 0:
            continue
        if ec == 0:
            out_parts += ex
            out_changes += changed[(x, i)]
            continue
        obs += changed[(x, i)]
        exp += ex * changed[("computation", i)] / ec
    return obs, exp, out_parts, out_changes


def show(label, expo, changed, code, unit):
    for x, xname in (("table", "tables"), ("value", "values")):
        tot_x = sum(v for (c, _), v in expo.items() if c == x)
        tot_c = sum(v for (c, _), v in expo.items() if c == "computation")
        ch_x = sum(v for (c, _), v in changed.items() if c == x)
        ch_c = sum(v for (c, _), v in changed.items() if c == "computation")
        if tot_x == 0 or ch_c == 0:
            print(f"| {label} | {xname} | {tot_x} | {ch_x} | | | | | |")
            continue
        plain = (ch_x / tot_x) / (ch_c / tot_c)
        cells = []
        for cut_name, edges in CUTS.items():
            e2, c2, k2 = collections.Counter(), collections.Counter(), collections.Counter()
            for (c, size), v in expo.items():
                e2[(c, band(edges, size))] += v
            for (c, size), v in changed.items():
                c2[(c, band(edges, size))] += v
            for (c, size), v in code.items():
                k2[(c, band(edges, size))] += v
            obs, exp, out_p, out_c = standardised(e2, c2, x, edges)
            obs_k, exp_k, _, _ = standardised(e2, k2, x, edges)
            cells.append(f"{obs / exp:.2f}" if exp else "")
            cells.append(f"{obs_k / exp_k:.2f}" if exp_k else "")
            left = f"{out_p} {unit}, {out_c} changes" if out_p or out_c else "none"
        print(f"| {label} | {xname} | {tot_x:,} | {ch_x} | {plain:.2f} | {cells[0]} | {cells[1]} | {cells[2]} | {cells[3]} | {left} |")


def bands_table(title, expo, changed, edges, unit):
    e2, c2 = collections.Counter(), collections.Counter()
    for (c, size), v in expo.items():
        e2[(c, band(edges, size))] += v
    for (c, size), v in changed.items():
        c2[(c, band(edges, size))] += v
    print()
    print(title)
    print(f"| bytes | computation: {unit} | changes | for each 100 | tables: {unit} | changes | for each 100 | values: {unit} | changes | for each 100 |")
    print("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
    for i in range(len(edges) + 1):
        cells = []
        for c in ("computation", "table", "value"):
            e, ch = e2[(c, i)], c2[(c, i)]
            cells += [f"{e:,}", f"{ch:,}", f"{100 * ch / e:.1f}" if e else ""]
        print(f"| {band_name(edges, i)} | " + " | ".join(cells) + " |")


# ---------------------------------------------------------------- Softland, with lives
def moves_of(sha):
    parent = subprocess.run(["git", "-C", ROOT, "rev-parse", "--verify", "-q", sha + "^"], capture_output=True, text=True)
    if parent.returncode != 0:
        return []
    out = subprocess.run(["git", "-C", ROOT, "diff-tree", "-r", "-M", "--name-status", "-z", "--no-commit-id",
                          parent.stdout.strip(), sha, "--"] + SCOPE, capture_output=True, text=True, check=True).stdout
    toks, i, acc = out.split("\0"), 0, []
    while i < len(toks):
        st = toks[i]
        if not st:
            i += 1
        elif st[0] in "RC":
            if st[0] == "R":
                acc.append((toks[i + 1], toks[i + 2]))
            i += 3
        else:
            i += 2
    return acc


commits, rows_of = [], collections.defaultdict(list)
with gzip.open("runs/change-rate/changes.tsv.gz", "rt", encoding="utf-8") as f:
    head = f.readline().rstrip("\n").split("\t")
    for line in f:
        r = dict(zip(head, line.rstrip("\n").split("\t")))
        if not commits or commits[-1] != r["commit"]:
            commits.append(r["commit"])
        rows_of[r["commit"]].append(r)

lineage, nxt = {}, [0]


def file_id(path):
    if path not in lineage:
        lineage[path] = nxt[0]
        nxt[0] += 1
    return lineage[path]


alive = collections.defaultdict(list)
expo_l, changed_l, code_l = collections.Counter(), collections.Counter(), collections.Counter()   # keyed (class, bytes)
missed = 0
for idx, sha in enumerate(commits):
    if idx > 0:
        for parts in alive.values():
            for p in parts:
                expo_l[(p["class"], p["bytes"])] += 1
    for old, new in moves_of(sha):
        if old in lineage:
            lineage[new] = lineage.pop(old)
    for what in ("removed", "added", "changed"):
        for r in rows_of[sha]:
            if r["what"] != what:
                continue
            key = (file_id(r["path"]), r["kind"], r["name"])
            if what == "added":
                alive[key].append({"class": r["class-after"], "bytes": int(r["bytes-after"])})
            elif not alive[key]:
                missed += 1
            elif what == "removed":
                alive[key].pop(0)
            else:
                p = alive[key][0]
                changed_l[(r["class-after"], p["bytes"])] += 1          # the band of its bytes when the commit arrived
                code_l[(r["class-after"], p["bytes"])] += r["which"] == "code"
                p["class"], p["bytes"] = r["class-after"], int(r["bytes-after"])

print(f"Softland with lives: rows that found no living part: {missed}; changes counted: {sum(changed_l.values()):,}")
print()
HEAD = ("| repository | class | parts (or part-commits) | its changes | against computation, plain | of its own size: six bands | "
        "the same, code alone | of its own size: powers of two | the same, code alone | left out: no function of that size |")
print(HEAD)
print("|---|---|---:|---:|---:|---:|---:|---:|---:|---|")
show("Softland, with lives", expo_l, changed_l, code_l, "part-commits")


# ---------------------------------------------------------------- every repository, at the head
def at_head(stock_rows, change_path):
    expo, changed, code = collections.Counter(), collections.Counter(), collections.Counter()
    for cls, size in stock_rows:
        expo[(cls, size)] += 1
    with gzip.open(change_path, "rt", encoding="utf-8") as f:
        head = f.readline().rstrip("\n").split("\t")
        for line in f:
            r = dict(zip(head, line.rstrip("\n").split("\t")))
            if r["what"] != "changed":
                continue
            changed[(r["class-after"], int(r["bytes-after"]))] += 1
            code[(r["class-after"], int(r["bytes-after"]))] += r["which"] == "code"
    return expo, changed, code


soft_stock = [(c, int(b)) for c, b in re.findall(r":class :([a-z-]+), :bytes (\d+)", open("runs/pass-e/sort.edn", encoding="utf-8").read())]
heads = {"Softland": at_head(soft_stock, "runs/change-rate/changes.tsv.gz")}
for name in REPOS:
    with gzip.open(f"runs/other-repos/{name}/stock-parts.tsv.gz", "rt", encoding="utf-8") as f:
        next(f)
        stock_rows = [(l.split("\t")[0], int(l.split("\t")[1])) for l in f]
    heads[name] = at_head(stock_rows, f"runs/other-repos/{name}/changes.tsv.gz")
for name, (expo, changed, code) in heads.items():
    show(name + ", at the head", expo, changed, code, "parts")

bands_table("Softland with lives, six bands: part-commits and changes", expo_l, changed_l, CUTS["six bands"], "part-commits")
for name in ("Softland", "sci", "clj-kondo", "penpot"):
    expo, changed, _ = heads[name]
    bands_table(f"{name} at the head, six bands: parts and changes", expo, changed, CUTS["six bands"], "parts")
