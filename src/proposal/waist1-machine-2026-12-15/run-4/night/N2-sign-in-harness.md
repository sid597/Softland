Model opus, effort high. Start it with its launcher: `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-4/night/launch N2` (`launch N2 --print` shows the command and starts nothing). The launcher starts Claude Code in auto mode, with the conformance worktree among its working directories and with settings for this session alone that refuse a question nobody answers (`denyInsteadOfPrompting`), and sends the line `Read and execute src/proposal/waist1-machine-2026-12-15/run-4/night/N2-sign-in-harness.md`. It waits on nothing. It runs beside N1 and N3.

# N2 · The sign-in in the harness's whole step

## The goal

The harness holds the whole step (builds B to F, joined) against the
Lean machine. After run 4, 290 histories differ, and every group is
headed "sign-in": the machine refuses an act that did not come through a
live sign-in way (laws 30, 31), and the harness's step has no such
check. So nothing is known of those histories past their first
difference. Build the check in the harness's step, run the step again,
and say what is left.

One page comes out: `R4/night/sign-in.md`. Paths are from
`/mnt/data/projects/Softland`; `R4` is
`src/proposal/waist1-machine-2026-12-15/run-4`.

Work in this one session. Start no subagent.

## What exists

- The harness: the worktree
  `/mnt/data/projects/Softland-path2-conformance`, branch
  `path2/conformance` at `8302e449`: `proofs/compare/` (`run`, `src`,
  `builds.edn`, `histories`) and `proofs/Conform/`.
- Its page, `R4/harness.md`: "Round 3" (the causes, counted), "In the
  whole step, where a check is not built yet", "Which table, and why",
  and "The command for a builder".
- Gate 2's harness line as it stood after run 4: `R4/gate-2.md`,
  section 2.
- The machine's rule: `Backed` in `proofs/Machine/Core.lean` at
  `af839ec6`. That core is frozen: read it, change nothing in it. The
  laws: `proofs/LAWS.md`, fifth pass, laws 30 and 31.
- The command: `proofs/compare/run conform 20261215`. The last run is
  kept in `proofs/compare/conform-run.txt`.
- One untracked file in that worktree, `proofs/pairs.err`, is not yours.

## The work

1. Before any change, run the command and check that it prints what
   `R4/gate-2.md`, section 2, says. If it does not, stop and say so.
2. The check, as a pure function in the harness's own source, read from
   the base's policy at the act's base point. Red first: one history
   that differs before the check, the same history after it.
3. Run sentences 8 and 9 again. Every history that still differs is
   sorted by cause, as Round 3 sorts them (the frozen core; a build's
   own; a check not built; the harness's own), with the smallest history
   of each cause.
4. A cause that is the frozen core's becomes one line in the form of
   `R4/next-edition.md`, written on your page and not in that file.
5. Count, do not build. The builds are held under `Table.v3`; the
   statements are proved of `Table.v5`. How many cases differ between
   the two tables, and what holding the builds under `.v5` through A's
   door would take.

Edit no source while a run of the command still has a step to start: a
later step loads whatever the source is at that moment.

## What done is

- Commits on `path2/conformance`, in its worktree, by concern.
- `R4/night/sign-in.md`, committed on `main` by its path: the counts
  before and after, each beside the command and the file that shows it;
  which brief should carry the check when the store is built (here it
  is a stand-in); what was checked and what was assumed.
- Your last reply: the count before, the count after and the worst
  cause left, in at most ten lines.

## What not to touch

- `proofs/Machine/` (the frozen core and its statements), `proofs/LAWS.md`.
- The branches and worktrees of builds A to F. The harness reads its
  copies of them through `builds.edn`; a fault of a build is a line on
  your page, not a change to its branch.
- `NOW.md`, `R3/ROADMAP.md`, the other files under `R4/`.
- Other sessions commit on `main` while you work. Before your commit
  there read `git log --oneline -3` and `git status --short`, and put
  your path in the commit itself: `git add -- <path> && git commit -m
  "…" -- <path>`. A bare `git commit` after `git add` takes whatever
  another session staged a moment before. No push, no merge, no
  attribution line.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git
  reset`, `git clean`, `git branch -d` or `-D`, `git stash drop` or
  `clear`. Sid's settings ask about each, and this session refuses what
  they would ask, so such a command stops your step. A scratch file is
  left or written over. Nothing you want kept goes under `/tmp`.
- The shell is zsh: an unquoted variable is not split into words. Never
  open a file under a `runs/` folder whose name begins `raw-`. Never
  read `src/app/server/env.clj` or a `.env` file; name an environment
  symbol, never its value.
