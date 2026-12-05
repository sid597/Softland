# Builder 6 report: builder 4's count over six other repositories

**Done.** All six repositories had (`add_repo` answered `read_available` for
each; no refusal, no wait; no spare needed). Result: `runs/other-repos/RESULT.md`,
written 20:34 UTC.

| repository | commits | parts | values+tables of definitions | changed/100: computation | values | tables | tables / computation | docstring only, of computation changed | whole files × diff | parts × diff |
|---|---|---|---|---|---|---|---|---|---|---|
| Softland (builder 4) | 96 | 1,226 | 10.3% | 200 | 203 | 607 | 3.04 | 55.4% | 8.17 | 3.54 |
| ring | 45 | 353 | 5.6% | 69 | 0 | 0 † | † | 14.7% (2.9%) | 12.37 | 5.96 |
| next-jdbc | 37 | 393 | 7.0% | 17 | 12 † | 0 | 0.00 | 13.6% | 43.92 | 6.04 |
| sci | 262 | 1,059 | 4.4% | 118 | 16 | 140 | 1.19 | 0.7% | 36.90 | 8.09 |
| malli | 59 | 1,331 | 1.8% | 18 | 0 | 12 † | † | 2.8% | 47.14 | 6.48 |
| clj-kondo | 153 | 2,821 | 5.5% | 36 | 18 | 117 | 3.22 | 2.9% | 48.03 | 6.48 |
| clj-kondo, `corpus/` out | 152 | 1,949 | 6.0% | 43 | 20 | 117 | 2.71 | 2.9% | 48.22 | 6.50 |
| penpot | 300 | 19,588 | 15.5% | 17 | 7 | 20 | 1.20 | 1.7% | 22.30 | 4.70 |

† fewer than ten parts of the class in the stock. Without each repository's three
largest commits: tables / computation sci 1.52, clj-kondo 4.07, penpot 1.30
(Softland 4.60).

What it supports (judgment): tables changing faster than computation, part for
part, holds in direction in three of the four repositories with enough tables
(1.2× to 3.2×, Softland's 3.0× at the top of that range). Values changing at
the rate of computation does not hold elsewhere (0 to 0.5×). More than half of
function changes being docstring only is Softland's alone (under 3% in four of
the six, 14% in two, ring's mostly a `defproject` version string).

**Walls and doubts.** The rule is syntactic: a `project.clj`'s version string
passes the docstring rule (ring's computation rate is 13, not 69, without
them); a top-level `#?(...)` is sorted `other` (half of sci's changes). Windows
differ widely (ring 45 commits in 20 months; penpot 300 in seven weeks; malli
all merges; clj-kondo starts at a merge onto the shallow boundary), so compare
classes within a row. My own wall: a `defmethod` dispatch value with a newline
broke penpot's TSV; fixed in my writer and penpot run again, same counts. The
kernel killed a process for lack of memory during that run; my JVM finished.

**Held against `LOG.md` guess 16 (read after the table):** values and tables
5–15% of definitions in each: holds in three (ring, next-jdbc, clj-kondo); malli
1.8% and sci 4.4% below, penpot 15.5% just above. Tables one to two times
computation: sci and penpot yes; clj-kondo 3.2× does not, next-jdbc 0 does not,
ring and malli too few. Docstring-only under 15% in each: holds in all six.
**Against `VIEW.md` question D** ("the factor falls toward one in mature
repositories; three or more there would surprise"): sci and penpot fall to 1.2;
clj-kondo keeps 2.7–4.1, but on 23 tables with 21 of its 27 changes in two
(`default-config`, the `clojure-core` type table); six repositories, not the
hundred D asks, and no rule checked by hand.

**Files made:**
- `src/x1/b6/other_repos.clj`, `src/x1/b6/summarize.py`
- `runs/other-repos/RESULT.md`; `runs/other-repos/<tag>/run.edn` for ring,
  next-jdbc, sci, malli, clj-kondo, clj-kondo-no-corpus, penpot
- `runs/builder-6-notes.md`, `runs/builder-6-report.md`
- scratch: `/tmp/claude-0/s/224808294213/scratchpad/b6/` (clones in `repos/`,
  TSVs in `out/<tag>/`, logs, `run.sh`, `all.sh`, `clone.sh`, `tables.md`)
