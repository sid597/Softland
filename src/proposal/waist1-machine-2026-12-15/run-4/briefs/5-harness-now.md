# Stage 5, now: the harness on edition 2, made to see more (opus, high; 55 minutes, 60 tool rounds)

Read `R4/briefs/COMMON.md` first. You work only in the worktree
`/mnt/data/projects/Softland-path2-conformance` (branch
`path2/conformance`): every command starts with
`cd /mnt/data/projects/Softland-path2-conformance &&`, since the shell goes
back to the main tree after each command. You read the main tree; the only
file you write there is `R4/harness-now.md`. You do not need the frozen
core: this is edition 2's harness.

## Goal

At the end of run 3 the builds B, C and D passed, yet 14 of the 37 lines of
`R3/next-edition.md` name an agent or a draft lane, and the generated cases
held neither: the generator's policy (`pol0` in
`proofs/compare/src/softland/compare/conform/gen.clj`) keeps no record of
whose agent an agent is, no draft lane is ever made, and an agent appears
only as a bare name (`:agent.9`, `:agent.10`). The harness must see the
histories where edition 2 was wrong, so that after the freeze the builds
are held to them.

## What exists

- `R3/harness.md` (main tree): how the harness is run, what changed in run
  3, its last run (seed 20261215). In the worktree: the Lean side
  `proofs/Conform.lean` and `proofs/Conform/` (`Text.lean` the case text,
  `Ask.lean` the machine's answers, `Pairs.lean` the histories of sentence
  8, `Main.lean`); the Clojure side
  `proofs/compare/src/softland/compare/conform/` (`gen.clj` the
  generators, `engine.clj` the comparison, `b.clj` to `f.clj` each build's
  adapter, `join.clj`, `l2.clj`, `main.clj`); `proofs/compare/run`.
- The rows it follows: `R4/builds-lists.md`, "The harness".
- The histories to add: `proofs/Machine/Edition2Pairs.lean` (69 guards,
  each on a history), and the history of each `_false` theorem of run 3
  (`R3/lawscheck-report.md` names the 39; their proofs are in
  `proofs/Machine/Proofs/Laws/<X>_Proofs*.lean`), read in the main tree.

## The work

1. **K226, if not made already.** Look first (`git log --oneline -15` on
   the branch, and `engine.clj`): if another session has made it, say so
   and do not make it again. A cell's rows are compared as a set: which row
   a read shows as newest is a read's default that can change (law 39;
   K226, K254). F's count (K218) is F's own builder's, not yours.
2. **Sentence 8 gains histories:** every guard of `Edition2Pairs.lean` and
   the history of each `_false` theorem, as case text the machine reads
   back as itself (`machine pairs`). Count them on their own in the run's
   output: "guards" and "`_false`" beside run 3's 222.
3. **The generated cases gain, and this is required:** the base's record of
   whose agent an agent is (law 60; on edition 2 the policy's `agents=`
   field the case text already reads), a second person's claim on the same
   agent among them; draft lanes, made by an agent that stands in them on
   its lend in the base (law 55); and narrowings, a narrowing narrowed
   again and a narrowing to one exact act among them (laws 25, 26, 29).
   Both sides take the change: the case (`gen.clj`, `text.clj`,
   `Text.lean`) and the machine's reading of it (`Ask.lean`), and each
   build's adapter that the new fields reach. Each build's sentence (3 to
   7) draws such cases, and their count is printed on its own, beside the
   others.
4. Build (`lake build Conform machine` from `proofs/`) and run the whole
   harness (`proofs/compare/run conform`, seed 20261215) on the builds as
   their branches stand. Keep its output.
5. Commit in this worktree, files by name, as `COMMON.md` says.

## Files you may write

Anything under `/mnt/data/projects/Softland-path2-conformance/proofs/` that
the harness needs, and in the main tree `R4/harness-now.md` only.

## Done

`lake build Conform machine` green, the run kept. `R4/harness-now.md` (at
most 50 lines): K226 made or found made; the histories added to sentence 8
by kind; the new kinds of generated case and how each side reads them; the
ten sentences with their numbers beside run 3's last; for each build, the
differences on the new cases, counted on their own, by cause.

## Reply

At most ten lines: K226, sentence 8's new histories, the new cases'
counts, the ten sentences, the commit.
