#!/usr/bin/env python3
"""Changes by class of definition, held against the SIZE of each class.

  python3 -I runs/change-rate/by_byte.py          (from the experiment's folder)

The change-rate result gives changes for each 100 parts. The examiner found
that a table is the larger thing, so "three times as often, part for part" is
mostly size. This prints the same changes for each 1,000 bytes that the class
holds at the subject, and three more numbers that the report uses.

Reads two files and computes nothing else:
  runs/pass-e/summary.edn           forms and bytes of each class at the subject
  runs/change-rate/changes.tsv.gz   one row for each change, builder 4's rows

A change's class is its class after the change (the result file's rule). The
session did this count by hand at about 21:15 on 5 December, after the
examiner's finding 3, and wrote it down as this file at 21:43."""
import collections, gzip, re

summary = open("runs/pass-e/summary.edn", encoding="utf-8").read()
all_part = summary[: summary.index(":by-tree")]
stock, doc = {}, {}
for cls, forms, size, d in re.findall(r":([a-z-]+) \{:forms (\d+), :bytes (\d+), :doc-bytes (\d+)\}", all_part):
    stock[cls] = (int(forms), int(size))
    doc[cls] = int(d)

changed, code, events, by_part = (collections.Counter() for _ in range(4))
with gzip.open("runs/change-rate/changes.tsv.gz", "rt", encoding="utf-8") as f:
    head = f.readline().rstrip("\n").split("\t")
    for line in f:
        r = dict(zip(head, line.rstrip("\n").split("\t")))
        cls = r["class-after"] or r["class-before"]
        events[cls] += 1
        if r["what"] == "changed":
            changed[cls] += 1
            code[cls] += r["which"] == "code"
            if cls == "table":
                by_part[r["path"].rsplit("/", 1)[-1][:-4] + "/" + r["name"]] += 1

NAMES = [("wiring", "ns forms"), ("value", "values"), ("table", "tables"), ("computation", "computation")]
print("| class | parts | bytes | bytes a part | changes | per 100 parts | per 1,000 bytes | of them code | code per 1,000 bytes |")
print("|---|---:|---:|---:|---:|---:|---:|---:|---:|")
per_kb, code_kb, per_part = {}, {}, {}
for cls, name in NAMES:
    forms, size = stock[cls]
    per_part[cls] = 100 * changed[cls] / forms
    per_kb[cls] = 1000 * changed[cls] / size
    code_kb[cls] = 1000 * code[cls] / size
    print(f"| {name} | {forms:,} | {size:,} | {size / forms:,.0f} | {changed[cls]:,} | {per_part[cls]:.0f} | "
          f"{per_kb[cls]:.2f} | {code[cls]:,} | {code_kb[cls]:.2f} |")

print()
print(f"tables against computation, part for part:          {per_part['table'] / per_part['computation']:.2f}")
print(f"tables against computation, byte for byte:          {per_kb['table'] / per_kb['computation']:.2f}")
print(f"the same, for changes of code alone:                {code_kb['table'] / code_kb['computation']:.2f}")
no_doc = {c: code[c] / (stock[c][1] - doc[c]) for c in ("table", "computation")}
print(f"the same, held against bytes without docstrings:    {no_doc['table'] / no_doc['computation']:.2f}"
      f"   (docstrings are {100 * doc['table'] / stock['table'][1]:.1f}% of a table's bytes, "
      f"{100 * doc['computation'] / stock['computation'][1]:.1f}% of computation's)")
top = by_part.most_common(2)
print(f"the two most-changed tables: {top[0][0]} {top[0][1]}, {top[1][0]} {top[1][1]}: "
      f"{top[0][1] + top[1][1]} of {changed['table']}")
data = ("value", "computed-value", "table")
forms_all = sum(v[0] for v in stock.values())
ev_all = sum(events.values())
print(f"data by form (values, computed values, tables): {sum(stock[c][0] for c in data)} of {forms_all:,} forms "
      f"({100 * sum(stock[c][0] for c in data) / forms_all:.1f}%); "
      f"{sum(events[c] for c in data):,} of {ev_all:,} changes, with parts added and removed "
      f"({100 * sum(events[c] for c in data) / ev_all:.1f}%)")
print(f"computation: {events['computation']:,} of {ev_all:,} ({100 * events['computation'] / ev_all:.1f}%)")
