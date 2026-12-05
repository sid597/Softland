#!/usr/bin/env python3
"""Changes by class of definition, held against how long each part has lived.

  python3 -I runs/change-rate/by_age.py          (from the experiment's folder)

The change-rate result gives changes for each 100 parts that stand at the
subject. A part that was added last week had a week in which to be changed,
and one from October had two months; and code is changed most just after it
is written. The examiner's words on the count: "divide by size and age". By
size it is divided (by_byte.py). This divides it by age. The guess was
written first: LOG.md, "The change count held against age (guess 23)".

Reads, and computes nothing else:
  runs/change-rate/changes.tsv.gz   one row for each change, builder 4's rows,
                                    oldest commit first
  runs/change-rate/run.edn          the stock at the subject, as a check
  git                               which files each commit moved, by the same
                                    call as builder 4's program (diff-tree -M
                                    against the first parent, the five trees)

How a life is counted:
  - It begins at the commit that added the part and ends at the commit that
    removed it. A file that git calls moved carries its parts' lives along.
    A definition renamed, or moved to another file, begins a new life: the
    rows give it as one part removed and one added.
  - When a commit arrives, every part alive counts once for its class (a
    part-commit) and with its bytes at that time (byte-commits), in the band
    of its age in days. The commit's changes are then counted in the same
    band. The first commit finds nothing alive and gives no exposure.
  - A change's class is its class after the change, as in the result file,
    so the changes add up to the same numbers as there.
"""
import collections, datetime, gzip, re, subprocess

SCOPE = ["src-store", "src-auth", "src-wire", "src-runtime", "src-command"]
BANDS = ["the first week", "the 8th to the 30th day", "after the 30th day"]
ROOT = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, check=True).stdout.strip()


def band_of(days):
    return BANDS[0] if days < 7 else BANDS[1] if days < 30 else BANDS[2]


def moves_of(sha):
    """[(from, to)] for the files that git calls moved in this commit."""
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
        if not commits or commits[-1][0] != r["commit"]:
            commits.append((r["commit"], datetime.datetime.fromisoformat(r["date"])))
        rows_of[r["commit"]].append(r)
assert len({c for c, _ in commits}) == len(commits), "a commit's rows are not together"

lineage, next_lineage = {}, [0]          # path -> the file's id, kept across moves


def file_id(path):
    if path not in lineage:
        lineage[path] = next_lineage[0]
        next_lineage[0] += 1
    return lineage[path]


alive = collections.defaultdict(list)    # (file id, kind, name) -> [part], oldest first
expo_parts, expo_bytes = collections.Counter(), collections.Counter()
changes, code_changes = collections.Counter(), collections.Counter()
missed = collections.Counter()
backward = 0
moved_files = 0

for idx, (sha, when) in enumerate(commits):
    if idx > 0:
        for parts in alive.values():
            for p in parts:
                days = (when - p["born"]).total_seconds() / 86400
                if days < 0:
                    backward += 1
                    days = 0
                b = band_of(days)
                expo_parts[(p["class"], b)] += 1
                expo_bytes[(p["class"], b)] += p["bytes"]
    for old, new in moves_of(sha):
        if old in lineage:
            lineage[new] = lineage.pop(old)
            moved_files += 1
    rows = rows_of[sha]
    for what in ("removed", "added", "changed"):
        for r in rows:
            if r["what"] != what:
                continue
            key = (file_id(r["path"]), r["kind"], r["name"])
            if what == "added":
                alive[key].append({"born": when, "class": r["class-after"], "bytes": int(r["bytes-after"])})
            elif not alive[key]:
                missed[what] += 1
            elif what == "removed":
                alive[key].pop(0)
            else:
                p = alive[key][0]
                days = max(0, (when - p["born"]).total_seconds() / 86400)
                b = band_of(days)
                changes[(r["class-after"], b)] += 1
                code_changes[(r["class-after"], b)] += r["which"] == "code"
                p["class"], p["bytes"] = r["class-after"], int(r["bytes-after"])

last = commits[-1][1]
stand = collections.Counter()
age_sum = collections.Counter()
for parts in alive.values():
    for p in parts:
        stand[p["class"]] += 1
        age_sum[p["class"]] += (last - p["born"]).total_seconds() / 86400

stock = {c: int(n) for c, n in re.findall(r":([a-z-]+) (\d+)", open("runs/change-rate/run.edn", encoding="utf-8").read().split(":stock-at-subject")[1])}
NAMES = [("wiring", "ns forms"), ("value", "values"), ("table", "tables"), ("computation", "computation")]


def tot(counter, cls):
    return sum(counter[(cls, b)] for b in BANDS)


print("checks")
print(f"  commits {len(commits)}; files that git calls moved, with a life carried along: {moved_files}")
print(f"  rows that found no living part: {dict(missed) or 'none'}")
print(f"  ages below zero (a commit dated before the one that added the part), counted as zero: {backward}")
print(f"  changes counted: {sum(changes.values()):,}")
ok = all(stand[c] == stock.get(c, 0) for c in set(stand) | set(stock))
print(f"  parts alive at the end, by class, equal to the stock at the subject: {'yes' if ok else 'NO'} "
      f"({sum(stand.values()):,} parts)")
if not ok:
    print("   alive:", dict(stand), " stock:", stock)

print()
print("| class | parts at the subject | mean age at the last commit, days | part-commits | changes | per 1,000 part-commits | "
      "million byte-commits | per million byte-commits | code alone, per million byte-commits |")
print("|---|---:|---:|---:|---:|---:|---:|---:|---:|")
rate_p, rate_b, rate_bc, rate_pc = {}, {}, {}, {}
for cls, name in NAMES:
    ep, eb, ch, co = tot(expo_parts, cls), tot(expo_bytes, cls), tot(changes, cls), tot(code_changes, cls)
    rate_p[cls], rate_b[cls] = 1000 * ch / ep, 1e6 * ch / eb
    rate_pc[cls], rate_bc[cls] = 1000 * co / ep, 1e6 * co / eb
    print(f"| {name} | {stand[cls]:,} | {age_sum[cls] / stand[cls]:.1f} | {ep:,} | {ch:,} | {rate_p[cls]:.1f} | "
          f"{eb / 1e6:.2f} | {rate_b[cls]:.1f} | {rate_bc[cls]:.1f} |")

print()
print(f"tables against computation, by part and commit lived:        {rate_p['table'] / rate_p['computation']:.2f}")
print(f"the same, changes of code alone:                             {rate_pc['table'] / rate_pc['computation']:.2f}")
print(f"tables against computation, by byte and commit lived:        {rate_b['table'] / rate_b['computation']:.2f}")
print(f"the same, changes of code alone:                             {rate_bc['table'] / rate_bc['computation']:.2f}")
print(f"values against computation, by part and commit lived:        {rate_p['value'] / rate_p['computation']:.2f}")
print(f"values against computation, by byte and commit lived:        {rate_b['value'] / rate_b['computation']:.2f}")
print(f"mean age, a table against a function:                        "
      f"{(age_sum['table'] / stand['table']) / (age_sum['computation'] / stand['computation']):.2f}")

print()
print("| age of the part | class | part-commits | changes | per 1,000 part-commits | per million byte-commits | of them code |")
print("|---|---|---:|---:|---:|---:|---:|")
band_rate, band_rate_b = {}, {}
for b in BANDS:
    for cls, name in NAMES:
        ep, eb, ch, co = expo_parts[(cls, b)], expo_bytes[(cls, b)], changes[(cls, b)], code_changes[(cls, b)]
        band_rate[(cls, b)] = 1000 * ch / ep if ep else None
        band_rate_b[(cls, b)] = 1e6 * ch / eb if eb else None
        shown = "" if not ep else f"{band_rate[(cls, b)]:.1f}"
        shown_b = "" if not eb else f"{band_rate_b[(cls, b)]:.1f}"
        print(f"| {b} | {name} | {ep:,} | {ch:,} | {shown} | {shown_b} | {co:,} |")

print()
for b in BANDS:
    t, c = band_rate[("table", b)], band_rate[("computation", b)]
    tb, cb = band_rate_b[("table", b)], band_rate_b[("computation", b)]
    v, vb = band_rate[("value", b)], band_rate_b[("value", b)]
    print(f"{b}: tables against computation {t / c:.2f} by part, {tb / cb:.2f} by byte; "
          f"values against computation {v / c:.2f} by part, {vb / cb:.2f} by byte")
for cls, name in NAMES:
    young, old = band_rate[(cls, BANDS[0])], band_rate[(cls, BANDS[2])]
    print(f"{name}: the first week against after the 30th day, by part and commit: {young / old:.2f}")
