# Builder 4's report: where the changes go (no store) — done

96 of 370 first-parent commits (c70bc34, 2026-10-06, a shallow boundary held against the empty tree, to 26937a0e) change kept-source Clojure; 650 file changes; 5,663 rows; nothing left out (cutter nil 0, classify threw 0). Stock at subject equal to pass E (1,226 forms).

Stock against flow (changed = paired part, text differs; "all" = changed + added + removed; per 100 = changed per 100 of stock; in brackets, without the three commits with most changed parts):

| class | stock | all changes (share) | changed (share) | changed per 100 |
|---|---|---|---|---|
| wiring | 48 | 531 (9.4%) | 403 (14.4%) | 840 (665) |
| value | 101 | 489 (8.6%) | 205 (7.3%) | 203 (96) |
| computed value | 4 | 23 (0.4%) | 7 (0.3%) | 175 (75) |
| table | 14 | 135 (2.4%) | 85 (3.0%) | 607 (450) |
| computation | 1041 | 4437 (78.4%) | 2079 (74.3%) | 200 (98) |
| other | 18 | 48 (0.8%) | 20 (0.7%) | 111 (56) |

Changes to computation (2,079): docstring only 1,152 (55.4%), comments/blank only 7 (0.3%), code 920 (44.3%). Without the three largest: 31.8% / 0.1% / 68.1%. Tables: 75% code (89% without). Values: 63% docstring only (37% without). ns: 75% docstring only.

Bytes (section 8): median commit's changed-or-added parts are 37.5% of the bytes of the files it changed (quartiles 24–48%, largest 96%); 36.4% without the three largest. A lower bound on reading only.

Doubt the numbers because: one merge (752feb3c) holds 895 of the 1,604 docstring-only changes; seven merges are held against their first parent, so a branch's edits collapse to one; renames are not matched (13 equal-code removed/added pairs, 3 same-name moves); a part counts once per commit whatever the size; small classes (4 computed values, 14 tables); two months of one repository while a store was being built.

Against LOG.md (read after the result): guess 11, values and tables 5–12% of changes to definitions (point 8%): 12.7% of all changes to definitions, 12.5% of changed, 12.2% without the big three: just over the top, point missed. Tables ≥2x computation per part: holds (3.0x; 4.6x without). Plain values less often than computation: does not hold clearly (203 vs 200; 96 vs 98 without). Guess 12, ≥30% of computation changes prose only (point 35%): holds, 55.7% (32% without the big three). Guess 14, median ratio under 15%: does not hold (37.5%).

Files made:
- src/proposal/code-in-softland-2026-12-05/src/x1/b4/change_rate.clj, summarize.py
- runs/change-rate/RESULT.md, changes.edn, gaps.edn, run.edn
- runs/builder-4-notes.md, runs/builder-4-report.md
- scratch: /tmp/claude-0/s/224808294213/scratchpad/b4/ (x1b4, changes.tsv, files.tsv, tables.md, chk/)

## Section 9 (added): bytes each grain writes, against git's added lines
Sums over 90 commits: diff 1,614,365; whole files 13,183,784 (8.17× diff; median ratio 10.4); parts with gaps 5,717,843 (3.54×; median 4.11); parts with docstring apart 4,910,109 (3.04×; median 3.65). Without the largest three (371c6d2f, 752feb3c, 9d08cf53): 9.29× / 3.56× / 3.26×. Files added whole apart: 1,232,464 (all grains equal). Against 836,406 bytes at the subject: 1.9× / 15.8× / 6.8× / 5.9× (3.4× / 17.2× / 8.3× / 7.3× with added files). Files: src/x1/b4/written.clj, runs/change-rate/written.edn.

## Section 10 (added): this repository's merges
9 merges in the fetched history; 3 with Clojure/EDN changed on both sides; 1 of those (cc7c1b1c, off the first-parent line) with files in common: 9 files, case 1 in 2, case 2 in 7 (8 parts, 7 code/code, 1 docstring/docstring); case 3 flagged in 1 file, case 4 in 3. merge-tree stopped on 2 Clojure files (both case 2) and a README; merged 5 case-2 files cleanly. Against LOG guess 18: different files in 2 of 3 merges (67%, just under 70%, n=3); same part in 1 merge (holds). Files: src/x1/b4/merges.clj, runs/change-rate/merges.edn.
