#!/usr/bin/env python3
"""Print a Lean file with its comments taken out: docstrings (/-- -/), module
notes (/-! -/), block comments (/- -/) and line comments (--).

A blind reader is given the output, so that what it says a definition means
comes from the definition and not from the words written above it
(proofs/WORK.md, "Read back blind").

    python3 proofs/scripts/bare.py proofs/Softland/Theory.lean > proofs/pages/read-back/Theory-bare.lean.txt
"""
import re
import sys

text = open(sys.argv[1], encoding="utf-8").read()
out, i, depth = [], 0, 0
while i < len(text):
    if text.startswith("/-", i):
        depth += 1
        i += 2
    elif depth and text.startswith("-/", i):
        depth -= 1
        i += 2
    elif depth:
        i += 1
    elif text.startswith("--", i):
        while i < len(text) and text[i] != "\n":
            i += 1
    else:
        out.append(text[i])
        i += 1
bare = "".join(out)
bare = re.sub(r"[ \t]+\n", "\n", bare)
bare = re.sub(r"\n{3,}", "\n\n", bare)
sys.stdout.write(bare)
