# Builder 8: the loop's turns again, on a quiet machine

Read [common.md](common.md) first: its rules hold for you (never read
`src/app/server/env.clj` or a `.env` file; no commit, no push; change nothing
outside this experiment's folder; no cache; scratch outside the repository;
"lane", never "layer"). Name no model in any file: say "the session", "a
builder". You have 25 minutes by the clock. Read the clock with `date -u`;
do not guess it.

## What this is for

Pass D timed a "turn" (one act, the tree brought out of the store, one
proof) three times while the machine's load was 26 on four cores:
[runs/pass-d/RESULT.md](../runs/pass-d/RESULT.md), section 6, and the lines
of `runs/pass-d/log.edn`. Nobody else is running now (load under 1). Run the
same turns again, so that the report has times that are not an upper bound.
The session wrote its guess in LOG.md before you started; you need not read
it and must not aim at it.

## What exists, and is to be used as it is

- The program of pass D: `src/x1/b2/loop.clj`, a command for each step
  (`setup`, `tree-0`, ..., `turns`). It takes `X1_URL` and `X1_STATE` from
  the environment, so you can run it against a runtime of your own with a
  state file of your own. How it was called is at the top of the result
  file. `src/x1/b2/proofs.sh <tree> <logs> <proof>` runs one proof in a tree,
  in a fresh JVM, and prints its seconds.
- How builder 2 started its runtime and what it met:
  `runs/builder-2-notes.md`. The runtime's command is in `common.md`. Use a
  port of your own, **8800**, and a scratch folder of your own,
  `/tmp/claude-0/s/224808294213/scratchpad/b8/` (the tree out of the store,
  the state file, the runtime's log and home all go there).
- A clean checkout of the subject commit is still at
  `/tmp/claude-0/s/224808294213/scratchpad/b2/control` (a git worktree). Do
  not change it.
- How builder 2 kept its lanes as files: `runs/log/2/LANES.md` and
  `src/x1/b2/logs.clj`.

## What to run

**A. The three turns, as pass D ran them.** Start the runtime, run `setup`
(the kept trees into a lane `base`, a lane `work` over it), bring the tree
out once and check it against git as pass D did, then `turns`. For each of
the three turns: the act, the whole tree out, one file out, and act-proof in
a fresh JVM, each in seconds, with the machine's load at that moment. The
program appends its lines to `runs/pass-d/log.edn`; that is fine, each line
has its time and load. If `turns` cannot run as it is, say what stopped it
and change as little as you can, in a copy of your own under `src/x1/b8/`.

**B. The proof that can see the change.** act-proof gives 125 passed and 0
failed whether the limit is 256 or 300. pure-proof sees it (6 of 754 fail at
300). With the tree out of the store at 300, and again at 256, time
`proofs.sh <tree> <logs> pure-proof` once each. Then time the four pure
proofs once (`pure`), each by itself, so the report has a quiet time for
each.

**C. Where the proof's time goes. Ten minutes at most; stop when they are
up, and say how far you got.** "The proof and its JVM" was one number. In
one JVM started in the tree out of the store (alias `:store`), measure in
this order and print each: the seconds to start and load everything that
pure-proof needs; the seconds to run its checks once everything is loaded
(call its `-main` or whatever it offers; if it calls `System/exit`, find the
function under it; do not change any file of the tree); the same a second
time in the same JVM. Then change the limit in the tree's file to the other
value by hand (the tree is scratch), and in the same JVM measure: loading
only that one namespace again (`require ... :reload`) and running the checks,
and whether the checks now see the change (how many fail); then loading
everything again (`:reload-all`) and running the checks. This is a
measurement of where the time goes. It is not a tool: build nothing that
stays up, write no watcher, keep no result between runs.

## What to leave behind

- `runs/pass-d/RESULT.md`: add a section at the end, "## 6b. The time of a
  turn, second set (quiet machine)", with a table like section 6's, B's
  times, C's numbers, the load, and how each was made. Change nothing above
  it.
- `runs/pass-d/quiet.edn`: one EDN map for each thing you timed (what,
  seconds, load, time of day), so that every number in 6b has a line.
- Your lanes as files under `runs/log/8/` with a `LANES.md`, in the form of
  `runs/log/2/`: the bulk import as an index, the lane you changed code in
  whole. No file over 2 MB.
- `runs/builder-8-notes.md`: what you did at what time, and every wall.
- Stop your runtime by its PID at the end, and check that no `java` of
  yours is left (`ps`). Leave `scratchpad/b2/control` as it is.

## What to hand back

As text in your last message (do not rely on a file for it): the table of
the three turns; B's and C's numbers; the load during each; what did not
run and why; anything in pass D's first set that your run shows to be wrong.
Keep apart what a run printed, what you read, and what you judge.
