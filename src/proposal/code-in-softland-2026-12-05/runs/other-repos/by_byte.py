#!/usr/bin/env python3
"""Tables against computation in each repository, part for part and byte for byte.

  python3 -I runs/other-repos/by_byte.py          (from the experiment's folder)

The first count over the other repositories gave changes for each part. In
Softland most of "tables change three times as often" turned out to be size
(runs/change-rate/by_byte.py). This asks the same of the others.

Reads, and computes nothing else:
  runs/other-repos/<name>/stock-bytes.edn   forms and bytes of each class at
                                            HEAD, made by x1.stock-bytes
  runs/other-repos/<name>/changes.tsv.gz    builder 6's rows, one for a change
  runs/pass-e/summary.edn and runs/change-rate/changes.tsv.gz for Softland

A change's class is its class after the change. "Code" is a change that is
not to the docstring alone and not to comments alone. Written on 5 December
at about 22:00, after the report's second form; no guess was written before
it, so it is a count and not a test."""
import collections, gzip, re

REPOS = ["ring", "next-jdbc", "sci", "malli", "clj-kondo", "penpot"]
PAIR = re.compile(r":([a-z-]+) \{:forms (\d+), :bytes (\d+)")


def stock_of(path, upto=None):
    s = open(path, encoding="utf-8").read()
    if upto:
        s = s[: s.index(upto)]
    return {c: (int(f), int(b)) for c, f, b in PAIR.findall(s)}


def changes_of(path):
    changed, code, top = collections.Counter(), collections.Counter(), collections.Counter()
    with gzip.open(path, "rt", encoding="utf-8") as f:
        head = f.readline().rstrip("\n").split("\t")
        for line in f:
            r = dict(zip(head, line.rstrip("\n").split("\t")))
            if r["what"] != "changed":
                continue
            cls = r["class-after"]
            changed[cls] += 1
            code[cls] += r["which"] == "code"
            if cls == "table":
                top[(r["path"], r["name"])] += 1
    return changed, code, top


rows = [("Softland", stock_of("runs/pass-e/summary.edn", ":by-tree"), changes_of("runs/change-rate/changes.tsv.gz"))]
for name in REPOS:
    rows.append((name, stock_of(f"runs/other-repos/{name}/stock-bytes.edn"),
                 changes_of(f"runs/other-repos/{name}/changes.tsv.gz")))


def ratio(a, b):
    return "no change to computation" if b == 0 else f"{a / b:.2f}"


print("| repository | tables | bytes a table | bytes a function | table changes | of them code | two tables carry | "
      "tables to computation: by part | by byte | by byte, code alone |")
print("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
for name, stock, (changed, code, top) in rows:
    tf, tb = stock.get("table", (0, 0))
    cf, cb = stock["computation"]
    if tf == 0:
        continue
    per_part = (changed["table"] / tf) / (changed["computation"] / cf)
    per_byte = (changed["table"] / tb) / (changed["computation"] / cb)
    per_byte_code = ratio(code["table"] / tb, code["computation"] / cb)
    two = sum(n for _, n in top.most_common(2))
    print(f"| {name} | {tf} | {tb / tf:,.0f} | {cb / cf:,.0f} | {changed['table']} | {code['table']} | "
          f"{two} of {changed['table']} | {per_part:.2f} | {per_byte:.2f} | {per_byte_code} |")

print()
print("values, the same way (plain values against computation):")
print("| repository | values | bytes a value | value changes | of them code | by part | by byte | by byte, code alone |")
print("|---|---:|---:|---:|---:|---:|---:|---:|")
for name, stock, (changed, code, top) in rows:
    vf, vb = stock.get("value", (0, 0))
    cf, cb = stock["computation"]
    if vf == 0:
        continue
    per_part = (changed["value"] / vf) / (changed["computation"] / cf)
    per_byte = (changed["value"] / vb) / (changed["computation"] / cb)
    per_byte_code = ratio(code["value"] / vb, code["computation"] / cb)
    print(f"| {name} | {vf} | {vb / vf:,.0f} | {changed['value']} | {code['value']} | "
          f"{per_part:.2f} | {per_byte:.2f} | {per_byte_code} |")
