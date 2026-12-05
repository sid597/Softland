You are a read-only auditor. Your job is collection, not judgment: hold every number in two documents against the files it was taken from, and hand back a list of mismatches. Do not write, change, move or delete any file. Do not commit. Never read `src/app/server/env.clj` or any `.env` file. Do not start any JVM, runtime or long program; short read-only `python3 -I` runs of the counting programs named below are fine.

Folder: /home/user/Softland/src/proposal/code-in-softland-2026-12-05/  (all paths below are relative to it)

The two documents to audit:
1. `REPORT.md` — these passages only (find them by their text; line numbers are approximate):
   - "## The answer, short" (lines 33 to 176)
   - under `### "how smth I understand can be CRUD vs having pure code in data"`: from "Ran, where the changes went over the 96 commits" to "Computation takes 74% and 78%." (about 501 to 570), and the passage "Ran, what a change to these definitions is made of" to "Without the three largest commits the shares hardly move." (about 588 to 630)
   - under `### "How do I optimise for building in softland"`: the bullets "A turn", "One proof is nearly all of the whole check", "Half of the commits cannot reach that proof" (about 730 to 769); the whole trial passage from "Ran, the trial" to "a symbolic link comes out of the store as a plain file that holds the link's path." (about 802 to 929); and point 1 of "Judged, an answer to your line" (about 958 to 981)
   - under `### "generalisation ... vs future work"`: the table of seven repositories and the three paragraphs after it (about 1042 to 1084)
   - "## The guesses": rows 4, 11, 13, 21, 22, 23, 24, 25 of the table and the two paragraphs after the table
   - "## What research could come of it": kinds 2 and 3 of the numbered list, and the three numbered drafted sentences with the paragraph on the withdrawn fourth
2. `page/content.py` — every number in it (it is the data of a web page; each figure names its source in `"src"`).

The files the numbers were taken from:
- `runs/change-rate/RESULT.md`, `runs/change-rate/by-age.txt`, `runs/change-rate/by-size.txt`; and what `python3 -I runs/change-rate/by_byte.py` prints (run it from the folder above)
- `runs/other-repos/RESULT.md`; and what `python3 -I runs/other-repos/by_byte.py` prints
- `runs/pass-e/RESULT.md`, `runs/row-changes/tables.md`
- `runs/pass-d/RESULT.md` (its section "6b" is the quiet-machine set; earlier sections are the first set, taken under load), `runs/pass-d/quiet.edn`, `runs/pass-d/slow-proof-times.txt`
- `runs/relations/reach.txt`
- `runs/trial/check-log.tsv`, `runs/trial/measure-f.json`, `runs/trial/measure-s.json`, `runs/trial/bench-log-summary.txt`, `runs/trial/account-s.md`, `runs/trial/account-f.md` (if present), `runs/trial/diffs/`
- `runs/two-writers/RESULT.md`, `runs/pass-a/RESULT.md`, `runs/pass-b/RESULT.md`, `runs/cutter/RESULT.md`, `runs/relations/RESULT.md`, `runs/cut-c/RESULT.md`, `runs/pass-c/RESULT.md`
- `LOG.md` (the notebook; it holds each guess as written before its run. Use it only to check the wording of a guess's numbers in the guesses table.)

How to work. Go through each passage sentence by sentence. For every number (counts, seconds, percentages, ratios, "N of M", dates of commits, sizes in bytes) find where it stands in a source file. A number that is a sum, difference, ratio or rounding of source numbers counts as found if the arithmetic is right; say so only when it is wrong. Rounding: a value printed as 1.47 may be written 1.5; a value such as 1.75 written as 1.7 is a mismatch to report.

Hand back, as your final message, plain text with three lists and nothing else:
A. MISMATCH — the document and line, the sentence fragment with the number, what the source says, and the source file and line.
B. NOT FOUND — numbers in the audited passages for which you found no source after a real search (name where you looked).
C. ARITHMETIC — sums, shares or ratios stated in the documents that do not follow from their own source numbers.
If a list is empty, write "none". Do not comment on wording, style or conclusions, and do not propose rewrites. Do not report numbers that match. Say at the end how many numbers you checked in each document, roughly, and which passages (if any) you did not get to.