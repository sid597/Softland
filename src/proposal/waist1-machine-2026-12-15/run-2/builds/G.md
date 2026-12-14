Model opus, effort max. Waits for two things: the last replies of builds B to F, and the mended `proofs/Machine/Core.lean`, the one that holds `Table.v3`, committed on `main`.

# G · `path2/conformance`: the harness that holds the store's code against the machine in Lean

## The goal

The laws of the store are `proofs/LAWS.md`. One machine under them exists
as computable Lean: `proofs/Machine/Core.lean`, whose `run` takes a list of
acts and gives every verdict and the state after each. Five builds have
tonight written parts of the store's gate as pure Clojure, each on a branch
of its own that nobody merges.

Build the harness that puts the same cases through both sides and compares
the answers. It has three levels:

- **Level 0.** The harness that exists still works: today's gate and the
  older Lean model M0 agree, as they did on 10 and 11 December.
- **Level 1.** Each build against the Lean, function by function.
- **Level 2.** A whole run: one step put together from the builds, against
  `Machine.run`, with the verdict and the state compared after every act.

What you compare against changed. The spec of 13 December named a Lean
file `proofs/Softland/Path2/Exe.lean`. It was never started and has no
owner. The machine is `proofs/Machine/Core.lean` now, with `run` over the
table value `Table.v3`.

You fix no build and you change no Lean of the machine. Where the two sides
differ, you report the smallest case and say which side the laws support.

## What exists

- `/mnt/data/projects/Softland/CLAUDE.md`, and for anything written beside
  the store's code `/mnt/data/projects/Softland/src-store/CLAUDE.md`.
- `/mnt/data/projects/Softland/proofs/compare/`: the harness of 10 and
  11 December. `run` is its one command (`replay`, `sweep`, `fixture`).
  `src/softland/compare/{main,fixture,text}.clj` drive today's gate with no
  cluster and call the Lean program `m0`. `histories/` holds 25 histories.
  `out/` is ignored by git.
- `/mnt/data/projects/Softland/proofs/lakefile.toml`: a Lake project on
  Lean 4.36.0 with three libraries (`Softland`, `Machine`, `Fusion`) and two
  programs (`m0`, `m1`). `proofs/Softland/M0/Text.lean` and `Main.lean` show
  how a Lean program of this project reads and prints one line for each
  act.
- `/mnt/data/projects/Softland/proofs/Machine/Core.lean`: the machine. For
  level 1: `stands`, `chainLength`, `rootHolder`, `hangsUnder`,
  `lawfulState`, `Family.weighted`, `Family.silence`, `Family.pageRule`,
  `timedOut`, `tBacked`, `Live`, `judgingPoint`, `Line.answer`, `Act.level`,
  `Allowed`, `limitInForce`, `liveRows`, `Line.seenBy`, and the entries of
  `Table.v3`. For level 2: `run`, `Line.step`, `replies`.
  `/mnt/data/projects/Softland/proofs/Machine/Pairs.lean` holds a pair of
  short histories for each statement, with the answers checked by Lean.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md`:
  what the mend changed in the core. Read it before you write a line of
  Lean.
- `/mnt/data/projects/Softland/proofs/LAWS.md`: the authority when the two
  sides differ.
- The five builds. Each has a brief beside this one (`B.md` to `F.md`), a
  branch, a worktree, and a report that names its files and its last
  commit:

  | Build | Branch | Worktree | What it wrote |
  |---|---|---|---|
  | B | `path2/stands` | `/mnt/data/projects/Softland-path2-stands` | whether a permission stands; who may start and end one |
  | C | `path2/voices` | `/mnt/data/projects/Softland-path2-voices` | the owner state, voices, silence, signing keys |
  | D | `path2/line-editions` | `/mnt/data/projects/Softland-path2-line-editions` | the line's record, act ids, clocks, editions, Live |
  | E | `path2/read-cover-fence` | `/mnt/data/projects/Softland-path2-read-cover-fence` | reads through layers; the fence |
  | F | `path2/allowed-intents` | `/mnt/data/projects/Softland-path2-allowed-intents` | the table of kinds, levels, refusers, intents |

  The report of build X is
  `src/proposal/waist1-machine-2026-12-15/run-2/builds/X-report.md` on its
  branch: read it with
  `git -C /mnt/data/projects/Softland show <branch>:<that path>`.

## How you reach the five builds

By copying. You run no `git merge`, no cherry-pick and no checkout of one
of those branches, and you write nothing into their worktrees.

1. For each build, take the commit its report names. If the report names
   none, take `git -C /mnt/data/projects/Softland rev-parse <branch>`.
2. For each file the report names, write
   `git -C /mnt/data/projects/Softland show <commit>:<path>` into
   `proofs/compare/out/builds/<X>/<path>` in your worktree. `out/` is
   ignored, so the copies are never committed.
3. Write `proofs/compare/builds.edn` and commit it: for each build its
   branch, its commit, and each file with its SHA-256. Every run of the
   harness prints it first and checks the copies against it.
4. Put the copied `src-store` folders on the classpath beside
   `proofs/compare/src`, as `proofs/compare/run` does for its own source.
   The builds' namespaces are all new, so they shadow nothing.

A build that did not finish, or whose report says a sentence failed, is
compared as far as its files go. Say which, and do not mend it.

## Where you work

- From `/mnt/data/projects/Softland` run
  `git worktree add -b path2/conformance /mnt/data/projects/Softland-path2-conformance main`.
  If the branch or the folder is already there, delete nothing: report it
  and stop.
- Check first that `proofs/Machine/Core.lean` in your worktree holds
  `Table.v3`. If it does not, the mended core is not on `main` yet. Do
  level 0 and the copies, report "the mended core is not on main", and
  stop there: do not compare against an older table, and do not copy
  another session's uncommitted Lean.
- Write and commit in that worktree and nowhere else. No push, no merge, no
  rebase onto another branch. No attribution line of any kind in a commit
  message.
- The shell is zsh: an unquoted variable is not split into words.
- Never read `src/app/server/env.clj` or a `.env` file. Name an environment
  symbol; never its value.
- You write no Rama, and the harness starts no cluster. If you read or
  explain Rama code, load the `rama` skill first. If you ever run a check
  on a cluster, it runs behind `flock` on
  `/mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
- Build the Lean in your own worktree (`cd proofs && lake build`), so that
  no other session's build is touched.

## The files you own

- `proofs/compare/**`: the harness. You may add to it and change `run`. Keep
  `replay`, `sweep` and `fixture` working as they do.
- `proofs/Conform/**`, new: the Lean side. One program, `machine`, that
  reads cases as text and prints answers as text.
- `proofs/lakefile.toml`: add one library (`Conform`) and one program
  (`machine`), and change nothing else in it.
- `src/proposal/waist1-machine-2026-12-15/run-2/builds/G-report.md` (make
  the folder if it is not there).

You do not write under `proofs/Machine/`, `proofs/Fusion/` or
`proofs/Softland/`.

## The three levels

**Level 0: the harness still works.** Replay every history under
`proofs/compare/histories/`, and run the smallest sweep
(`proofs/compare/run sweep small 1`). Today's gate and M0 have to agree as
they did.

**Level 1: each build against the Lean.** `machine` takes a case: a state
(the items started, the ids ended, the clocks, the line's record), written
one thing to a line, and a list of questions. It prints one answer to a
line. The Clojure side makes the same case, asks the build the same
questions, and compares. For each build, at least 10,000 generated cases
from a seed that the run prints, each small: at most four parties, three
parts and twelve items.

| Build | Questions |
|---|---|
| B | does this id stand; how long is its chain; who is at its root; may this sender start this give or lend; may this sender end this id |
| C | is this owner state lawful; does this set of owners reach T; the two ways of writing the silence rule; has her time run out; is this act that takes T backed |
| D | is this act live; its judging point; what the line says to it (judged, the same act again, another thing under a used id) |
| E | the rows of a cell since its last replacing write; what a person sees of a line |
| F | each entry of the table against `Table.v3`; the level of this act; is it allowed, and if not which refuser refused |

A build takes its open matters as inputs (the tables in `B.md` to `F.md`).
Set each input to the value that `Table.v3` has, and say in the report
which inputs have no field in the Lean to be set against.

**Level 2: a whole run.** In the harness, and not in any build's file, put
one step together from the builds: the record of ids and Live (D), then the
sender's standing (B, C), then the refusers (F), with the table deciding
which applies to each kind. Run it beside `Machine.run` on:

- every history of `Pairs.lean` that is stated for `Table.v3`;
- generated histories, at least 10,000 acts in all.

After every act compare what the line said (the verdict, and for a refusal
which function or refuser) and a digest of the state: the ids started, in
order; the ids ended; the clock of each place. The join of the three
functions is brief H's to build. Yours is a harness's own, and where a kind
of act cannot be judged because no build wrote its rule, the run says
"not built" for that act and counts it. It does not guess.

**The text of a case is the only thing the two sides share.** Neither side
loads the other's code or data.

## What done is

The harness prints each sentence below after `PASSED` or `FAILED`, and ends
with a non-zero exit when one failed.

1. Today's gate and M0 agree on every history of `proofs/compare/histories/`
   and on the smallest sweep.
2. Every copied file is, byte for byte, the file at the commit that
   `builds.edn` names.
3. Build B and the Lean give the same answer to every question of 10,000
   generated cases.
4. Build C and the Lean give the same answer to every question of 10,000
   generated cases.
5. Build D and the Lean give the same answer to every question of 10,000
   generated cases.
6. Build E and the Lean give the same answer to every question of 10,000
   generated cases.
7. Build F's table has the entries of `Table.v3`, and build F and the Lean
   give the same answer to every question of 10,000 generated cases.
8. On every history of `Pairs.lean` that is stated for `Table.v3`, the step
   put together from the builds says what the Lean says after every act,
   and reaches the same state.
9. On generated histories of 10,000 acts in all, the same; and the run
   prints how many acts were "not built", by kind.
10. The Lean side's program reads nothing but the text of a case, and the
    Clojure side reads nothing of the Lean but the text of its answers.

**Each of 3 to 9 is shown red once:** take one rule out of a copy of a
build's function (in `out/`, never in a build's worktree), run the
comparison, and show that it fails with a smallest case. Put the red runs
in the report.

A sentence that fails because a build and the Lean truly differ is not
yours to turn green. Report it: the smallest case, what each side said,
the law that speaks to it, and which side follows that law.

Done is: the ten sentences have run, the red runs are shown, every
difference is in the report with its smallest case, `builds.edn` and the
harness are committed on `path2/conformance`, and the report says what you
read, what you ran, what you assumed, and the last commit's id.

## What comes to Sid

Nothing is decided here. Put in your report, under "For Sid": every
difference between a build and the Lean in which the laws do not say which
side is right; every kind of act the whole run could not judge.

## What not to touch

- The five builds' branches and worktrees: read from them with `git show`,
  write nothing.
- `proofs/Machine/`, `proofs/Fusion/`, `proofs/Softland/`, `proofs/LAWS.md`,
  `proofs/PASS-3.md`, `proofs/MACHINE.md`, `NOW.md`.
- `src-store/` and `test-store/` in your worktree: no file of them, and
  never a "Decisions of …" section.
- The main tree, and the branches `fix/store-confirmed-bugs`,
  `fix/auth-before-first-act` and `fix/auth-and-deploy-readiness`.

## The judge

Lean, for what the machine says: a statement and its pair are checked by
`lake build`. `proofs/LAWS.md`, for which side is right when they differ.

## Your last reply

At most 15 lines: done or not; the files you wrote and the last commit's
id; which of the ten sentences passed, which failed and why in a few
words; what stopped you, if anything did. Everything else goes in the
report.
