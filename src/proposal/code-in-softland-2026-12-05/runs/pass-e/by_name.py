#!/usr/bin/env python3
"""The 119 definitions of "kept source" that are data by their form (values,
computed values, tables: sort.edn), put into six groups by what their NAMES say.

  python3 -I runs/pass-e/by_name.py          (from the experiment's folder)

writes runs/pass-e/by-name.tsv (one row for each of the 119) and prints the
table of the report.

This is the session's sorting, made by hand on 5 December at about 20:50 and
written down as this file at 21:35, after the examiner found that it had no
file. Nothing was read but the name: no definition was opened. Three rules are
patterns; the rest are lists, so each row can be disputed by itself. Known
weak rows are named at the end of the printout."""
import re, collections

ROWS = re.compile(r'\{:path "([^"]+)", :name "([^"]*)", :kind :(\S+), :class :(\S+), :bytes (\d+), :doc-bytes (\d+)')

DEFAULTS = {"default-numbers", "default-timeout-ms", "default-url", "default-wait-ms",
            "settings-at-making"}
WORDS = {"words", "acks", "answers", "carried", "because", "left-out-words", "could-nots",
         "no-fact-given", "stray-reasons", "does-not-fit", "not-reached", "not-reached-sentinel",
         "no-live"}
MODEL = {"store-keys", "rules", "rule-checks", "rules-before-the-shape", "nesting", "owner-allows",
         "lend-rights", "parts-read", "time-part", "wait-part", "time-keys"}

def group(name, cls):
    if name in DEFAULTS:
        return "named a default by the code itself"
    if re.match(r"(max|longest|most)-", name):
        return "limits"
    if name.endswith("-ms"):
        return "times: a wait, a cadence"
    if name in WORDS:
        return "the words the system says"
    if cls == "table" or name in MODEL:
        return "the model: rules, shapes, keys"
    return "names, patterns, ends of ranges"

rows = []
for line in open("runs/pass-e/sort.edn", encoding="utf-8"):
    m = ROWS.match(line)
    if m and m.group(4) in ("value", "computed-value", "table"):
        path, name, kind, cls, size, doc = m.groups()
        rows.append((group(name, cls), cls, int(size), path, name))
assert len(rows) == 119, len(rows)

rows.sort()
with open("runs/pass-e/by-name.tsv", "w", encoding="utf-8") as out:
    out.write("group\tclass\tbytes\tpath\tname\n")
    for r in rows:
        out.write("\t".join(str(x) for x in r) + "\n")

count, size, tables = collections.Counter(), collections.Counter(), collections.Counter()
for g, cls, b, _, _ in rows:
    count[g] += 1
    size[g] += b
    tables[g] += cls == "table"
print("| what | definitions | of them tables | bytes |")
print("|---|---:|---:|---:|")
for g in sorted(count, key=lambda g: -size[g]):
    print(f"| {g} | {count[g]} | {tables[g]} | {size[g]:,} |")
print(f"| all | {sum(count.values())} | {sum(tables.values())} | {sum(size.values()):,} |")
print()
print("Weak rows, by the session's own second look at the names: `version`, `everyone`,")
print("`system`, `base`, `owners-key`, `permission-key` and `store-namespace` stand under")
print("\"names\" and read like words of the store's model; `default-numbers` of the runtime")
print("is a table and stands under \"a default\"; the two `longest-wait-ms` stand under")
print("\"limits\" and are also times.")
