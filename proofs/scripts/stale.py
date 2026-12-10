#!/usr/bin/env python3
"""Report every place under proofs/ that names an id at a version which the
pages no longer hold.

An id is set down in one place, as a heading of this form:

    ### S7 · v2 · proposed          (a statement, in pages/3-statements.md)
    ### W1 · v1 · proposed          (a walk, in pages/2-walks.md)
    ### F3 · v1 · proposed          (a foundation)
    ### M0 · f12eebfb · as built    (a design; its version is the store's commit)
    # X12 · against S7@2 · open     (a finding, one file each)

Everything else names an id as `S7@2`: a form, a Lean docstring ("Rests on:
S7@2, F2@1, M0@f12eebfb"), a finding, a packet. Such a mention is stale when
the id is not set down anywhere, when it is set down at another version, or
when it is struck. What is stale is derived again from the changed statement;
it is not patched (proofs/WORK.md, "What crosses a boundary").

Two things are history and are not read: a finding whose heading no longer
ends in "open" (answered by a word of Sid's, or closed), and a page that
records what was asked or read on a day (a packet that has its answer, a
run's blind read-backs).

Run from anywhere:  python3 proofs/scripts/stale.py
Ends with status 1 when something is stale, 0 when nothing is.
"""

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent  # proofs/

# A heading that sets an id down: "### S7 · v2 · proposed ..."
SET_DOWN = re.compile(
    r"^#{1,6}\s+([SWFM]\d+)\s+·\s+v?([0-9a-z]+)\s+·\s+([^·\n]+?)\s*(?:·.*)?$"
)
# A mention: "S7@2", "M0@f12eebfb"
MENTION = re.compile(r"\b([SWFM]\d+)@([0-9a-z]+)\b")

# Pages that record what was said or handed over on a day, and are not derived
# from the statements: a mention in them is history, not a dependency.
NOT_DERIVED = (
    "pages/briefs/", "pages/seeds-", "pages/sids-notes-", "pages/run-1-sketch-",
    "pages/packets/A", "pages/read-back/run-1/", "gemini/",
)

# A finding's heading: "### X12 · against S7@2 · open". Its section runs to the
# next heading. A section whose status is not "open" is history.
FINDING = re.compile(r"^#{1,6}\s+X\d+\s+·\s+against\b.*·\s*([^·\n]+?)\s*$")


def files():
    for path in sorted(ROOT.rglob("*")):
        if not path.is_file() or ".lake" in path.parts:
            continue
        if path.suffix in (".md", ".lean"):
            yield path


def main():
    held = {}  # id -> (version, status, where)
    twice = []
    for path in files():
        if path.suffix != ".md":
            continue
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            m = SET_DOWN.match(line)
            if not m:
                continue
            ident, version, status = m.group(1), m.group(2), m.group(3).strip().lower()
            where = f"{path.relative_to(ROOT)}:{n}"
            if ident in held:
                twice.append((ident, held[ident][2], where))
            held[ident] = (version, status, where)

    stale = []
    mentions = 0
    for path in files():
        rel = str(path.relative_to(ROOT))
        if rel.startswith(NOT_DERIVED) or rel == "scripts/stale.py":
            continue
        settled = False  # inside a finding that is answered or closed
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            f = FINDING.match(line)
            if f:
                settled = not f.group(1).strip().lower().startswith("open")
            elif line.startswith("#"):
                settled = False
            if settled:
                continue
            for m in MENTION.finditer(line):
                mentions += 1
                ident, version = m.group(1), m.group(2)
                if ident not in held:
                    stale.append((rel, n, m.group(0), "no page sets this id down"))
                    continue
                now, status, where = held[ident]
                if status.startswith("struck"):
                    stale.append((rel, n, m.group(0), f"struck ({where})"))
                elif version != now:
                    stale.append((rel, n, m.group(0), f"the pages hold {ident}@{now} ({where})"))

    print(f"ids set down: {len(held)}   mentions read: {mentions}   stale: {len(stale)}")
    for ident, first, second in twice:
        print(f"SET DOWN TWICE  {ident}: {first} and {second}")
    for rel, n, token, why in stale:
        print(f"STALE  {rel}:{n}  {token}  {why}")
    return 1 if (stale or twice) else 0


if __name__ == "__main__":
    sys.exit(main())
