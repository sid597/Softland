# Builder 4's notes (where the changes go, no store)

- 19:52 Read PROTOCOL.md, briefs/common.md, briefs/builder-4.md, runs/pass-e/RESULT.md, and x1.cut.clojure, x1.b2.sort, x1.b2.git, x1.git, whole.
- 19:53 History read: 370 first-parent commits to 26937a0e; first c70bc34 (2026-10-06), whose parent is not fetched (shallow boundary). Its tree holds src-store only of the scope. Fork: held against the empty tree, flagged `:boundary true` in run.edn.
- 19:54 Wrote src/x1/b4/change_rate.clj; launcher in scratch (`x1b4`, -Xmx2g). Commits listed as every first-parent commit, each kept when diff-tree -M finds a Clojure file of the scope (rather than rev-list's path filter). Docstring found by my own function, written to the rule of x1.b2.sort (its finder is private); classify and gap-measure called, not copied.
- 19:55 First run threw (string-node? of nil, on a named form with nothing after its name). Fixed with a guard. Second run: 96 commits, 5,663 rows, 0 left out, 13 rename pairs, stock equal to pass E. 51 s.
- 19:55 Node identity: the docstring and the name are dropped by `identical?`, not by equality, so that an equal literal elsewhere in the form is not dropped.
- 19:56 changes.tsv (860 KB) moved to scratch; changes.edn (1.85 MB) stays in runs/change-rate, under the 2 MB rule.
- 19:56 Spot check (scratch script `chk/x1chk/spot.clj`): two random rows of each of docstring-only, comments-only, code, shown as line differences: each was what its label says.
- 19:57 summarize.py (Python, arithmetic only) for the tables.
- 19:57 Orchestrator asked for section 8 (bytes of files against bytes of parts per commit). Added file bytes before/after to the gap records and files.tsv in scratch; re-ran. changes.edn MD5 equal to the run before (control: same rows twice).
- 19:58 Seven of the 96 are merges, held against their first parent. 752feb3c, a merge, holds 916 changed parts, 895 docstring only: shares given with and without the three largest commits (by rows, and by changed parts).
- 19:58 Fork: `#_` discarded forms counted with comments in "comments and blank only". A renamed part is not matched (removed + added); equal-code pairs counted (13) and same-name moves across files (3).
- 19:59 RESULT.md written. Then read LOG.md guesses 11, 12, 14 and held the result against them in the report.
- 20:01 Section 9 asked. Wrote src/x1/b4/written.clj (calls x1.b4.change-rate). Gaps are paired by the key of the form before them. Sums are over every commit that changed a file that was there before; medians and ratios are over commits with an added line (90 of 90). Largest three by diff bytes. Check: for files added whole, the diff bytes equal the file bytes (1,232,464 both).
- 20:04 Ran it (about 60 s); written.edn 22 KB; section 9 appended to RESULT.md.
- 20:13 Section 10 asked (briefs/additions-2.md, B). Wrote src/x1/b4/merges.clj. Fork: merge-tree run with GIT_OBJECT_DIRECTORY in scratch (repo objects as alternates), so that the repository gets no new objects. Cases decided per file by my rule (written in RESULT section 10). 9 merges in all; 1 with Clojure on both sides (cc7c1b1c, not on the first-parent line).
- 20:15 Ran it; merges.edn written; section 10 appended. Then read LOG.md's guess for it.
- No wall met. No store, no runtime, no change in git.
