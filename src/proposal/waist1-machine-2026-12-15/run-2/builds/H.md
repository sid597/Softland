Model fable, effort xhigh, with the `rama` and `rama-pitfalls` skills loaded before any Rama is read or written. Waits for three things: builds A to F on `main`; Sid's answers on `run-2/shapes.md`; and the number of tasks, which step 1 of this brief measures for him and he then gives. It is not run in run 2.

# H · `path2/module`: the store's module under the laws of Waist 1

## The goal

Build the store's Rama module so that it does what `proofs/LAWS.md` asks:
two depots, two gates, several tasks, every act judged once in one event on
its lane's task, the base read at the point an act is judged at, and a
second run of the gates over the depots giving the same tables.

The pure parts exist when you start: the act and the door (brief A), and
five parts of the gate (briefs B to F). You join them into one step, give
the step its tables, run it in the two gates, and bring the read path in
line.

The number of tasks cannot be changed after launch. You measure, Sid gives
the number, and nothing is launched for real data before he has.

## What Sid has to have answered

The session that starts you gives you his answers. Without them, do steps 0
and 1 and stop.

| His answer to | In `shapes.md` | This brief is written for |
|---|---|---|
| The stored form of the owner state | 8 | form C: seats, and a way of counting as a value |
| The stored form of a permission | 9 | form B: two ids |
| Where bytes beside the line are stored | 12 | form A: outside Rama; not built here |
| Whose agent an agent is | 2a | form A: a lend in the base |
| What the core stamps as a cause | 3 | form C |
| The number of tasks | 15 | his number, after step 1 |
| The branch `fix/store-confirmed-bugs` | — | merged into `main` before you start |
| What a base point counts | 2b | form B: the base's taken acts that changed the policy or a person's record |

## What exists

Read these in the main tree, at these paths.

- `/mnt/data/projects/Softland/CLAUDE.md` and
  `/mnt/data/projects/Softland/src-store/CLAUDE.md`.
- `/mnt/data/projects/Softland/proofs/LAWS.md`, whole. It is the authority
  on what the store must do.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/shapes.md`,
  whole, with Sid's answers: every stored shape, its standing, and the
  tables as a session's proposal.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/reconcile-report.md`,
  "§2 The topology": what of the spec of 13 December stands, the topology
  that the laws ask for, one event of the lanes' gate in eight steps, how
  "by base point" keeps the second run the same, and the `rama-pitfalls`
  verdict on that design, which is NEEDS-REVISION with two items open.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/audit-module-rama.md`:
  the module on `main` as read on 15 December, with file and line: its two
  depots, two gates, seven tables for each, the verdict NEEDS-REVISION
  (items 12, 13, 14), and "the four needs" of the machine against it. It is
  your step 0, done once.
- `/mnt/data/projects/Softland/proofs/MACHINE.md` and
  `/mnt/data/projects/Softland/proofs/Machine/Core.lean`: one machine under
  the laws, as a page and as computable Lean (`judge`, `Line.step`, `run`,
  `Table.v3`). A session's proposal. Your join of the three verdict
  functions has to agree with `judge`.
- The builds, on `main` when you start:

  | Brief | Files | What it gives you |
  |---|---|---|
  | A | `act.clj`, `door.clj`, `door/*` | the act's form, the id and its check, the digest, the door's stamps, the ceilings, the signature check |
  | B | `gate/stands.clj` | whether a permission stands; who may start and end one; the person at the root |
  | C | `gate/voices.clj` | the owner state, voices, acts that take T, silence, a closed lane, signing keys |
  | D | `record/judged.clj`, `gate/editions.clj`, `gate/live.clj` | the line's row, the record of act ids, the clocks, the judging point, the table of editions, Live |
  | E | `read_path/cover.clj`, `read_path/fence.clj` | reads through layers; the fence |
  | F | `gate/kinds.clj`, `gate/allowed.clj`, `intents.clj` | the table of kinds, levels, refusers, intents |
  | G | `proofs/compare/**`, `proofs/Conform/**` | the harness against the Lean, and what its own join of B to F needed |

  Each takes its open matters as inputs. Each report under
  `src/proposal/waist1-machine-2026-12-15/run-2/builds/` lists them.
- `/mnt/data/projects/Softland/src-store/README.md`, the "Decisions of …"
  sections: Sid's rulings. Read the ruling there before you lean on a short
  form of it. For this build: 7 October (two depots; the door reads the
  answer by act id), 12 October (entries 3, 5 and 7), 13 October (whole),
  14 October, 26 to 28 November, 28 November (entry 3: a lane's speed),
  2 December, 8 December (every taken act is kept whole).
- `/mnt/data/projects/Softland/src-store/OPEN-QUESTIONS-rama.md`: what the
  store rests on and does not know of Rama. Questions 11 to 14 bear on this
  build.
- Rama's own pages: `/mnt/data/projects/research/softland/rama-reference/docs/`,
  and the `rama` skill's references.
- `/mnt/data/projects/Softland/proofs/pages/packets/A.md`: the three
  takeovers A3, A4 and A5 that the gate on `main` lets through.
- Three branches that are not on `main`:
  - `fix/store-confirmed-bugs` (`e2aec3b8`): four mends. It changes six of
    your source files (`gate/decision.clj`, `gate/walk.clj`,
    `module/walk.clj`, `record/in_memory.clj`, `record/rows.clj`,
    `record/tables.clj`) and five of your proofs. If it is not on `main`
    when you start, stop and report it.
  - `fix/auth-and-deploy-readiness` (`fcffdef8`): `bin/land deploy` with
    `--tasks 4`. The number is Sid's; do not deploy with that file as it
    is.
  - `fix/auth-before-first-act` (`e3f9f98e`): on it the runtime does not
    start unless the environment holds `SOFTLAND_EMAIL_KEY`. The value is
    Sid's to set. Name the symbol; never read its value.

## Where you work

- From `/mnt/data/projects/Softland` run
  `git worktree add -b path2/module /mnt/data/projects/Softland-path2-module main`.
  If the branch or the folder is already there, delete nothing: report it
  and stop.
- Write and commit in that worktree and nowhere else. No push, no merge, no
  rebase onto another branch. No attribution line of any kind in a commit
  message.
- The shell is zsh: an unquoted variable is not split into words.
- Never read `src/app/server/env.clj` or a `.env` file. Name an environment
  symbol; never its value.
- Load the `rama` skill before you read or write any Rama, and
  `rama-pitfalls` before you design or change a topology.
- Pure checks: `clojure -M:store -m <namespace>`. Checks on a cluster:
  `clojure -M:store-module -m <namespace>`, each behind `flock` on
  `/mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
  Never open a file under a `runs/` folder whose name begins `raw-`.
- Commit a part only when every proof of the store passes, so the store is
  whole wherever you stop. The one exception is a proof that you write
  first and that has to fail until its part is in: commit it failing, and
  say which part makes it pass.
- Kept output of a probe goes under
  `/mnt/data/projects/research/softland/path2-module/`, not under `/tmp`.

## The files you own

- `src-store/softland/store/module.clj` and every file under `module/`.
- Under `gate/`: `chain.clj`, `decision.clj`, `first_act.clj`, `stamp.clj`,
  `walk.clj`, and new files for the join.
- Under `record/`: `in_memory.clj`, `rows.clj`, `tables.clj`.
- `read_path.clj`, and under `read_path/`: `acts.clj`, `answer.clj`,
  `lanes.clj`, `query.clj`, `sources.clj`, `words.clj`.
- The READMEs beside those files, and `src-store/MODEL.md`.
- Every file of `test-store/softland/store/` that briefs A to F do not own,
  the run-again fixture among them.
- `src/proposal/waist1-machine-2026-12-15/run-2/builds/H-report.md`, and
  `H-tasks.md` for step 1.

A file of briefs A to F that has to change is reported, not changed.

## What to build, in this order

**Step 0. What is there.** Hold `audit-module-rama.md` against the module
on the day you start, and say what has changed. Read each build's report
and list every input that is still "not decided".

**Step 1. The design and its probes, before any code of the module.**
Write the `rama-pitfalls` inventory and verdict for the module you will
build. `READY-TO-CODE` is part of done. Four probes, each a run on the
in-process cluster with a stand-in gate, as the probes of 13 October were:

1. A stream topology reads, on its own task, a table that a microbatch
   topology of the same module wrote there, as of a point: one seek, and
   only what is committed.
2. With base changes arriving while acts are sent, the door's read of "how
   far this task's copy is whole" and its append never leave a gate with a
   stamp ahead of its task's copy. At least 10,000 acts.
3. A second module over mirrors of the two depots gives the same tables
   when its lanes' gate is started after its base's gate has read the
   base's depot to its end. Started together, the guard fires: show it.
4. The module launched with 32 tasks and with 64: memory at rest, how long
   a change in the base takes to reach every task, and how long a start
   takes.

Write `H-tasks.md` from probe 4 for Sid: the two numbers measured, what
Rama says (`shapes.md` 15), and the number you recommend. Stop for his
number.

**Step 2. The join.** One pure step from the builds, in the order of the
Lean's `Line.answer` and `judge`: the ceilings; the id's check; the record
of ids; the judging point; Live; the sender's standing, by the table of
kinds; the refusers; then what a taken act starts, ends and moves. It runs
against the record in memory. Brief G's harness has to agree with the Lean
on it.

**Step 3. The tables** of `shapes.md` 6, for each gate: the record of ids,
started, ended, reached, the folds, the line and the things. The Rama form
of each is yours to choose by what a read costs. Every collection that can
grow without a bound is subindexed and has a ceiling of the code.

**Step 4. The two gates.** The lanes' gate is a stream topology and the
base's gate a microbatch topology, as today. One event of the lanes' gate
is the eight steps of the reconcile report: it makes no partitioner call,
appends to no depot and reads no clock. The base's gate judges an act at
its own position and, after its last write, copies what changed in the
policy and in people's records to every task, with how far the copy is
whole.

**Step 5. The door's read.** One query on the lane's task gives the lane's
depot and how far that task's copy of the base is whole. Give it to brief
A's door.

**Step 6. The read path.** A fact is read at `[lane part entity key]`. A
part is served only to whoever may see it, at every hop, with brief E's
cover and fence. A refused act is read by its sender and the lane's owners.
A writer who cannot see a part learns what judged her and no more.

**Step 7. The second run.** The run-again proof, with the base read by the
lanes' gate, on another number of tasks, and with the fixture made again
for rules changed on purpose.

**Not built here, and say so in the report:** the interpreter for stored
rules, index folds and stored reactions, and the core's runner; the store
of bytes beside the line and the email vault; a change of a lane's speed
after it is made; the runtime, the wire and the command line, which call
the door.

## What the laws leave open, and what you take

| Matter | Where it is open | What you take |
|---|---|---|
| What a gate does with a stamp ahead of its task's copy of the base | no law; the reconcile report gives three forms | Fail the record and try again, in order. Never refuse it with a word, and never judge at an older point |
| A lane that an agent makes is a draft, never taken over | **Law 55 failed step 0**: it drops his ruling of 2 December, entry 4 | Nothing in the store moves work from a draft into another lane. Build no takeover |
| "No gate can check" a door | **Law 58 failed step 0** | Build no check of a door. Say what a door's signature on the record would close |
| The line of 7 October, "each lane holds its own copy" | section K lists it as standing; answer 11 turns it | Answer 11: once on each task |
| P15, P16, L20 to L26 | `proofs/PASS-3.md`, "After the third pass" | The defaults that builds B to F took. Do not change one silently |
| Everyone as a holder; a permission for one exact act; a permission changed in place | his rulings, named by no law (`shapes.md` 9) | Keep the first two as they are today, through build B's input. A change in place becomes an end and a new permission; say what that changes for a caller |
| Where the base's own kinds sit | L22 | A place of their own in the base, as the Lean has it |
| The ceilings that have no number | law 49; reconcile report, T12 | Propose each number with its ground, in the report |

## What done is

Each proof prints each of its sentences after `PASSED` or `FAILED`. Check
and sentence change in the same commit. Each sentence is shown red once, by
breaking its rule.

1. The `rama-pitfalls` verdict for the module is `READY-TO-CODE`, with the
   inventory beside it.
2. A lane's act is judged, and every row it causes is written, in one event
   on its lane's task, with no partitioner call, no append and no clock.
3. An act is never judged at a base point that its task's copy of the base
   does not hold.
4. The door stamps only a base point that the act's own task holds.
5. A second run of the gates over the two depots gives the same tables,
   with the base read by the lanes' gate, and on another number of tasks.
6. The same act sent twice is one row and one answer; another thing under
   its id gets its own word and changes nothing; a thing whose id is not
   its sender's is refused and uses no id.
7. Only a taken act moves a clock, each part and the fixed path have their
   own, and a refused act changes nothing but that its id is used.
8. A sign-in way that is ended in the base, and a signing key that is
   revoked there, stop working in every lane for every act judged at or
   after that point.
9. A fact sits at `[lane part entity key]`, and a reader who may not see a
   part is given no row and no count of it, at any hop and at any past
   point.
10. In 200 races of an end of a permission against a write, nothing is
    pushed to the reader whose right ended.
11. The three takeovers of packet A (A3, A4, A5) are refused.
12. A malformed record is a refused row and the lane goes on; a thing over
    a ceiling that reaches a depot without a door stops no gate and is
    kept by its digest alone.
13. An act sent as `:system` that writes a fact into a part is refused.
14. Every act that a gate takes is kept whole.
15. Brief G's harness agrees with the Lean on every history it runs through
    the module's step.
16. The module is launched with the number of tasks that Sid gave.

Done is: the sixteen sentences pass and each was shown red; every proof of
the store passes; the notes and READMEs in your files say what the code now
does; and the report says what was traced, what was run, on what, what was
assumed, and how far each claim of a retry, an ack or a transaction
reaches.

## What comes to Sid

The number of tasks, with `H-tasks.md`. Every ceiling you gave a number.
Every input of builds B to F that is still "not decided" and that the
module now fixes by being built. Any place where two laws, or a law and a
ruling of his, cannot both be built. Anything that would change what a
depot holds.

## What not to touch

- The files of briefs A to G.
- No "Decisions of …" section of `src-store/README.md`. A decision of his
  is written there on his word, by the session he says it to.
- `proofs/LAWS.md`, `proofs/PASS-3.md`, `proofs/MACHINE.md`,
  `proofs/Machine/`, `NOW.md`.
- `src-runtime/`, `src-wire/`, `src-command/`, `src-auth/`, `src-server/`.
  List what no longer fits the store.
- The main tree, every other worktree, and the three unmerged branches.
- No real cluster, and no launch for real data.

## The judge

`proofs/LAWS.md` for what the store must do. Sid's rulings in
`src-store/README.md` and his answers on `shapes.md` for a stored shape.
Rama's own pages, through the `rama` skill, for what Rama gives and costs.
`rama-pitfalls` for the topology. A run, for any claim about what Rama
does.

## Your last reply

At most 15 lines: done or not, and at which step you stopped; the files
you changed and the last commit's id; how many sentences passed and how
many were shown red; what stopped you, if anything did. Everything else
goes in the report.
