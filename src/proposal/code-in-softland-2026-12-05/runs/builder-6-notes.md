# Builder 6 notes: builder 4's count over other repositories

Times are UTC, 5 December 2026. Scratch: `/tmp/claude-0/s/224808294213/scratchpad/b6/`.

- 20:13 Read `briefs/common.md`, `briefs/builder-6.md`, `runs/change-rate/RESULT.md`,
  and builder 4's `change_rate.clj`, `summarize.py`, `written.clj`, with what they
  call (`cut/clojure.clj`, `b2/sort.clj`, `git.clj`). Not read: `LOG.md`,
  `runs/related-work/VIEW.md` (not before the table is written).
- 20:14 `mcp__claude-code-remote__add_repo` (access "read") for the six, one call each,
  no check before. Each answered `status "read_available"`: "it is a public
  repository and this session's git proxy serves anonymous git reads (clone/fetch)
  of public GitHub repositories directly. Nothing was attached to the session."
  No refusal, no wait for a person.
- 20:14 Cloned each into `b6/repos/<name>` with
  `GIT_LFS_SKIP_SMUDGE=1 git clone --no-checkout --shallow-since=2024-12-01 --single-branch <url> <name>`
  (script `b6/clone.sh`; `find . -maxdepth 1 -name '*:*'` empty before each, as the
  tool's answer asked). Fork: `--no-checkout`, so no file of a clone is ever on disk
  as a working file; the program reads git objects only. All six in 27 s
  (penpot's `.git` 323 MB). Default branches: ring `master`, next-jdbc `develop`,
  sci `master`, malli `master`, clj-kondo `master`, penpot `develop`.
- 20:15 Wrote `src/x1/b6/other_repos.clj`. It calls builder 4's functions
  unchanged (`file-rows`, `renames`, `commit-info`, `parent-present?`, `class-of`,
  `text-at`, `x1.b4.written/grains`, `diff-added-bytes`) and points `x1.git/repo`
  at the clone with `alter-var-root` (one JVM per repository, `-Xmx2g`, one at a time).
  What is its own: the scope (path predicate, not git pathspec), the walk (newest
  first on `rev-list --first-parent HEAD`, the most recent 300 commits that change
  a file of scope, each against its first parent), the stock at HEAD.
  Departures from builder 4, judged needed:
  - a commit whose first parent is not in the clone (the shallow boundary) is not
    taken, and the walk stops there (builder 4 held its boundary against the
    empty tree; here that would count a whole repository as added);
  - a rename across the scope's edge (e.g. from `test/` into `src/`) counts as an
    add or a delete, which is what git's pathspec, as builder 4 used it, shows;
  - commit subjects are not kept in `run.edn` (they can carry user names).
- 20:15 Ring run: 45 commits only. The clone since 2024-12-01 holds 60 first-parent
  commits in all; ring is slow-moving. Taken as the brief says ("fewer if the
  clone holds fewer"). 24 s.
- 20:16 `b6/all.sh`: next-jdbc, sci, malli, clj-kondo, penpot, then clj-kondo
  again with `corpus` also out (`--also-out corpus --tag no-corpus`). Fork: the
  brief's rule taken literally for the main row; clj-kondo's `corpus/` (215 files at
  HEAD) is lint test input, not source, so the variant row is shown beside it.
- 20:16–20:26 Runs (stdout and stderr of each in `b6/log-<name>.txt`): next-jdbc 16 s
  (37 commits; boundary after 163 first-parent commits), sci 2 min 10 s (262),
  malli 30 s (59, all merges), clj-kondo 1 min 44 s (153), penpot 3 min 32 s (300,
  no boundary reached), clj-kondo without `corpus` 1 min 48 s (152).
- 20:26 Wall, mine: `summarize.py` failed on penpot's `changes.tsv`
  (`TypeError: 'NoneType' object is not subscriptable`). A `defmethod`'s name is
  its name and its dispatch value, and a dispatch value can hold a newline: 847
  rows were broken across lines. Fixed in my TSV writer (tab, newline, CR and
  backslash written as `\t`, `\n`, `\r`, `\\`); penpot run again, 20:26–20:32, same
  counts as the first run (8,018 rows, same stock). The other repositories' TSVs
  had no broken row (checked: every row of each `changes.tsv` has 15 fields, of each `files.tsv` 8).
- 20:32 While penpot ran the second time the harness said the kernel killed a
  process for lack of memory. My JVM finished and gave the same counts as its
  first run; the killed process was not mine to know. Recorded, not chased.
- 20:28 Read in source, while checking a docstring-only row of ring: the
  version string after the name in `(defproject name "1.15.6" ...)` passes
  builder 2's docstring rule, so a version bump is a docstring-only change of
  computation, and a dependency bump a code change. Ring's nine `project.clj`
  carry 162 of its 197 changed computation parts. Not changed in the rule
  (it is pass E's); `summarize.py` prints the share with `defproject` left out
  beside it.
- 20:30 Read in the rows: top-level reader conditionals `#?(...)` are cut as kind
  `reader`, sorted `other`. In sci that is 740 rows; its classes see about half
  its code. Written as a doubt, not fixed.
- 20:31 Read in the log: clj-kondo's oldest taken commit `2916bd14` is a merge
  whose first parent (`98690aa`, authored 2024-11-29, committed 2026-03-26) is
  the shallow boundary; the main line before March 2026 entered through its second
  parent. So the window starts 2026-03-26 and that merge holds what lay between.
- 20:32 Control: next-jdbc run twice, the three TSVs' MD5 equal.
- 20:34 `runs/other-repos/RESULT.md` written. Then, and only then, read `LOG.md`
  (guess 16, 20:11) and `runs/related-work/VIEW.md` (question D); held against
  them in the report.
- 20:38 Names left out: next-jdbc's owner is a person, so the repository is named
  without its owner in my files; one folder of clj-kondo's source is named after
  a person, and in the two clj-kondo `run.edn` that path was edited by hand to
  `src/pod/<a person's handle, left out>` (a run of the program writes the real
  path). Report written, `runs/builder-6-report.md`.
