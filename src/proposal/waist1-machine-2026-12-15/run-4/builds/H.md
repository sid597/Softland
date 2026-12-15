Model fable, effort xhigh, with the `rama` and `rama-pitfalls` skills loaded before any Rama is read or written. Waits for four things: Sid's yes to `R4/H-design.md`; his number of tasks (`R4/builds/H-tasks.md`); builds A to F on `main`; and the core's third edition frozen (run 4). It is run 5's, and is not started by run 4. Written again on 15 December 2026 by S3, from the design page, for the laws at their fifth pass; it takes the place of `R2/builds/H.md`, whose steps 0 and 1 S3 did.

# H · `path2/module`: the store's module under the laws of Waist 1

`R2`, `R3` and `R4` are `src/proposal/waist1-machine-2026-12-15/run-2`,
`run-3` and `run-4`, from `/mnt/data/projects/Softland`.

## The goal

Build the store's Rama module so that it does what `proofs/LAWS.md` asks,
as `R4/H-design.md` designs it: two depots, two gates, several tasks,
every act judged once in one event on its lane's task, the base read from
the task's own copy at the point the act is judged at, every shipped rules
edition kept and picked by the act's stamp, and a second run of the gates
over the depots giving the same tables.

The pure parts exist when you start: the act and the door (brief A), and
five parts of the gate (briefs B to F). You join them into one step behind
the seam, give the step its tables, run it in the two gates, and bring the
read path in line.

The number of tasks cannot be changed after launch. Sid has given it when
you start; nothing is launched for real data with another.

## What Sid has answered, and what is still his

A row that an answer closed says which. "Q n" is the second sitting
(`R3/sitting-2-answers.md`), "R n" his replies after run 3, both in the
last sections of `proofs/LAWS.md`.

| Matter | Answer | This brief is written for |
|---|---|---|
| The stored form of the owner state | Q11, row 3; Q4; Q16, line 6 | seats, T, the timer, signatures, how voices are counted, the three voice defaults and what stops her clock, each a value (`R4/shapes.md` §6) |
| The stored form of a permission | Q11, rows 4 and 5 | two ids (given from, lent from); a cover is one value; a narrowing keeps the id |
| Whose agent an agent is | Q5 turned; R1 | a fact in her record of the base, under an id made from her; a record under an id not made from its sender is refused |
| What an act stands on | Q1 | `:stands-on`: the ids it names, and the verdict reads only those (law 59) |
| The id of an item | R2 | one hash of the act's id and its index; "not yours" and "not found" are one refusal |
| What a base point counts | Q11, row 2 | the base's taken acts that changed the policy or a person's record |
| The place of an act; the base's own kinds | Q2 | one field, four kinds of place |
| The act's id, the digest, the signature | Q9, Q10 | brief A builds them; the gate calls them |
| What the core stamps as a cause | waits (K024) | no cause in the first list of fields: an act with one is refused for its form |
| Where bytes beside the line are stored | waits (K042) | not built here |
| The number of tasks | **his, with `H-tasks.md`** | the number he gave |
| Readers of the base: the copy of its rows on every task (13 Oct, entry 4) | **his, question 2 of `H-design.md`** | his answer. The design's position is "not in the first build" |
| How the base's first owner enters the base's line | **his, S1's finding F1** (`R4/shapes.md`) | his answer. The design takes road (b): two acts of hers. It is a rule of the judge and changes no step below |
| The branch `fix/store-confirmed-bugs` | S4's review, then his merge | on `main` before you start, or under brief A's build |

If one of the three that are his has no answer when you start, do step 0
and stop.

## What exists

Read these in the main tree, at these paths.

- `/mnt/data/projects/Softland/CLAUDE.md` and
  `/mnt/data/projects/Softland/src-store/CLAUDE.md`.
- `/mnt/data/projects/Softland/proofs/LAWS.md`, whole. It is the authority
  on what the store must do.
- `R4/H-design.md`, whole, with Sid's answers on it. It is the base of this
  build: the depots, the gates, the tables, the seam, the guard, the read
  path, the ceilings, and its `rama-pitfalls` inventory and verdict.
- `R4/builds/H-tasks.md`: the measurement behind the number of tasks.
- `R4/shapes.md`: every stored form as it stands on his answers (S1).
- The probes of S3: branch `path2/module-probes`, worktree
  `/mnt/data/projects/Softland-path2-module-probes`, under
  `src/proposal/path2-module-probes-2026-12-15/`, with `RESULTS.md`. They
  ran a stand-in gate, not the store. What each showed is what you build
  on; a claim about Rama that they did not run is still a claim.
- `R4/mend-report.md` (run 4): what the third edition's judge reads that
  the second did not. Hold section 2.4 of the design page against it; a
  key that is missing there is added to the judge's keys, not to the
  topology.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/audit-module-rama.md`:
  the module on `main` as read on 15 December, with file and line.
- `/mnt/data/projects/Softland/proofs/MACHINE.md` and
  `/mnt/data/projects/Softland/proofs/Machine/Core.lean`: the machine, a
  session's proposal, at its third edition. Your join has to agree with
  `judge` and `Line.answer`.
- `/mnt/data/projects/Softland/proofs/Fusion/`: the judge's tables as the
  Lean has them, proved equal to the judge of run 2's core;
  `R3/fusion-mend.md` for what the second edition added under them.
- The builds, on `main` when you start:

  | Brief | Files | What it gives you |
  |---|---|---|
  | A | `act.clj`, `door.clj`, `door/*` | the act's form, the four ids and their checks, the two digests, the door's five stamps, the ceilings as one function a gate can call, the signature check |
  | B | `gate/stands.clj` | whether a permission stands; who may start and end one; the person at the root |
  | C | `gate/voices.clj` | the owner state, voices, acts that take T, silence, a closed lane, signing keys |
  | D | `record/judged.clj`, `gate/editions.clj`, `gate/live.clj` | the line's row, the record of act ids, the clocks, the judging point, the table of editions, Live |
  | E | `read_path/cover.clj`, `read_path/fence.clj` | reads through layers; the fence |
  | F | `gate/kinds.clj`, `gate/allowed.clj`, `intents.clj` | the table of kinds, levels, refusers, intents |
  | G | `proofs/compare/**`, `proofs/Conform/**` | the harness against the Lean; its own join of B to F (`conform/join.clj`), which your step 2 takes the place of |

  Each takes its open matters as inputs. The ledger's defaults that a
  build must follow are in `R4/builds-lists.md` (run 4).
- `/mnt/data/projects/Softland/src-store/README.md`, the "Decisions of …"
  sections: Sid's rulings. Read the ruling there before you lean on a short
  form of it. For this build: 7 October, 12 October (entries 3, 5 and 7),
  13 October (whole), 14 October, 26 to 28 November, 28 November (entry
  3), 2 December, 8 December.
- `/mnt/data/projects/Softland/src-store/OPEN-QUESTIONS-rama.md`, and
  section 10 of the design page for the four questions S3 added.
- Rama's own pages: `/mnt/data/projects/research/softland/rama-reference/docs/`,
  and the `rama` skill's references.
- `/mnt/data/projects/Softland/proofs/pages/packets/A.md`: the three
  takeovers A3, A4 and A5 that the gate on `main` lets through.
- Two branches that are not on `main` and are not yours:
  `fix/auth-and-deploy-readiness` (`bin/land deploy` with `--tasks 4`: the
  number is Sid's; do not deploy with that file as it is) and
  `fix/auth-before-first-act` (the runtime needs the environment symbol
  `SOFTLAND_EMAIL_KEY`; name it, never read its value).

## Where you work

- From `/mnt/data/projects/Softland` run
  `git worktree add -b path2/module /mnt/data/projects/Softland-path2-module main`.
  If the branch or the folder is already there, delete nothing: report it
  and stop.
- Write and commit in that worktree and nowhere else. No push, no merge, no
  rebase onto another branch. No attribution line of any kind in a commit
  message.
- The shell is zsh: an unquoted variable is not split into words.
- Never read `src/app/server/env.clj` or a `.env` file.
- Load the `rama` skill before you read or write any Rama, and
  `rama-pitfalls` before you change a topology.
- Pure checks: `clojure -M:store -m <namespace>`. Checks on a cluster:
  `clojure -M:store-module -m <namespace>`, each behind `flock` on
  `/mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
  Never open a file under a `runs/` folder whose name begins `raw-`.
- Commit a part only when every proof of the store passes. The one
  exception is a proof that you write first and that has to fail until its
  part is in: commit it failing, and say which part makes it pass.
- Kept output of a run goes under
  `/mnt/data/projects/research/softland/path2-module/`, not under `/tmp`.

## The files you own

- `src-store/softland/store/module.clj` and every file under `module/`.
- Under `gate/`: `chain.clj`, `decision.clj`, `first_act.clj`, `stamp.clj`,
  `walk.clj`, and new files for the seam and the join.
- Under `record/`: `in_memory.clj`, `rows.clj`, `tables.clj`.
- `read_path.clj`, and under `read_path/`: `acts.clj`, `answer.clj`,
  `lanes.clj`, `query.clj`, `sources.clj`, `words.clj`.
- The READMEs beside those files, and `src-store/MODEL.md`.
- Every file of `test-store/softland/store/` that briefs A to F do not own,
  the run-again fixture among them.
- `R4/builds/H-report.md`.

A file of briefs A to F that has to change is reported, not changed.

## What to build, in this order

**Step 0. What is there.** Hold `audit-module-rama.md` and the design page
against the tree on the day you start, and say what has changed. Read each
build's report and list every input that is still "not decided". Hold the
judge's keys of the design page, section 2.4, against `R4/mend-report.md`.

**Step 1 is done.** The design, its probes and the measurement are S3's:
`R4/H-design.md`, `R4/builds/H-tasks.md`, the probes' `RESULTS.md`.

**Step 2. The seam and the join** (design page, section 3). Pure code,
against the record in memory.

- The frame, the same for every rules edition: the ceilings; the form; the
  id's check; the record of ids; the point (law 7). In the order of the
  Lean's `Line.answer`.
- One rules edition as a value in D's table of editions: what it still
  needs to read, its verdict and effects, for the base what goes to every
  task, and its pin. Its judge is the join of B, C and F in the order of
  the Lean's `judge`: Live; the sender's standing, by the table of kinds;
  the refusers.
- The tables' writes from the effects, the folds among them, as one
  function of the code that every edition shares.
- The judge reads through keys and three shapes of read (an entry; a
  run's entry at or below a number; a run's first or last n). It names no
  table.
- Brief G's harness has to agree with the Lean on it.

**Step 3. The tables** (section 2). For each gate: `ids`, `line`,
`things`, `entries`, `runs`, `index`; for the base's gate also the copy on
every task. Every read of several entries names how many, under a ceiling
of the code (section 7). The in-memory record and the Rama tables hold the
same keys, so the pure proofs and the module cannot decide apart.

**Step 4. The two gates** (section 4). The lanes' gate is a stream
topology and the base's gate a microbatch topology, as today. One event is
the eight steps of section 4.1: no partitioner, no append, no clock, no
yield. The guard of step 6 fails the record; it never refuses and never
judges at an older point. The base's gate judges an act at its own
position and, after its last write, writes on every task, the deciding one
too, what the edition's `:copies` gave and the entry of the run `point`.

**Step 5. The door's read** (section 4.3). One query on the lane's task
gives the lane's depot, how far that task's copy is whole, the newest
rules edition in that task's table, and the pieces of the policy that the
door paces by. Give it to brief A's door as the function it is opened
with. The answer by act id gives the kept digest, so that the door can
tell the same act from another thing under its id.

**Step 6. The read path** (section 8). A read is done straight from the
tables with Rama's push, as today (11 and 12 October, entry 3). A fact is
read at `[lane part entity key]`. A part is served only to whoever may see
it, at every hop, with brief E's cover. The fence: every row carries its
part's rights point; the read path keeps one push on that point, checks
its readers by one query when it moves, and holds a pushed row whose
rights point is newer than the one its reader was last checked at. A
refused act is read by its sender, the lane's owners and, for an agent's
act, the person it is counted to. A writer who cannot see a part learns
what judged her and no more.

**Step 7. The second run** (section 4.4). The run-again proof, with the
base read by the lanes' gate: a second module launched with the base's
gate alone, the lanes' gate added by a module update when the base's gate
has read its depot to the end. On another number of tasks, with a hop by
the lane at the head of both walks. With the fixture made again for rules
changed on purpose, and one fixture for each rules edition, pinned.

**Not built here, and say so in the report:** the interpreter for stored
rules, index folds and stored reactions, and the core's runner; the store
of bytes beside the line and the email vault; a lane that chooses its
speed; the readers' copy of the base's rows, unless Sid answered B; a
door's signature and a void (design page, 5.3); the copy of the depots for
a cut-over; the runtime, the wire and the command line, which call the
door.

## What the laws leave open, and what you take

| Matter | Where it stands | What you take |
|---|---|---|
| What a gate does with a stamp ahead of its task's copy of the base | no law; design page, section 5 | Fail the record. Never refuse it with a word, never judge at an older point |
| A gate that meets a rules edition it does not hold | K030, forced by laws 2, 4, 6 | Fail the record, as for a stamp ahead. D refuses today: report it to D's file, do not change it |
| A lane that an agent makes is a draft, never taken over | closed: Q8; law 55 says it | Build no takeover |
| A check of a door | closed for now: Q8 took law 58's four assumptions | Build no check of a door. The design page, 5.3, says what a door's signature would close |
| "Each lane holds its own copy" (7 Oct) | closed: Q8; section K gives it to answer 11 | Once on each task |
| A person with no key left (P15) | closed: Q14 | By T the base's owners let her add a new first key |
| The timer and the door's distances (P16) | closed: Q16, line 1; law 21 | Her time runs out when the set time and both distances have passed |
| An act that starts and ends nothing (L20) | K018, forced by law 7 | Refused for its form |
| What it costs to refuse (L21) | K019, forced by law 49 | The ceilings first; step 1 of the event |
| Where the base's own kinds sit (L22) | closed: Q2 | Two more kinds of place in the base |
| A closed lane and silence (L23) | closed: Q15 | Build C's rule |
| A hand of a piece of the policy (L24) | closed: Q16, line 4; Q3 | Ended by its holder or by any one of the base's owners; a hand given to an agent is refused (K090) |
| A refused act uses its id (L25) | K023, forced by laws 2, 54 | The id's entry is written for every judged act |
| The cause on a stored reaction's act (L26) | waits: K024 | An act with a cause is refused for its form |
| Everyone as a holder; a permission for one exact act; a permission changed | closed: Q11, rows 4 and 5; section K | A cover is one value; a narrowing keeps the id; ending is the way to drop every lend |
| What a limit counts | theirs: K218 | Items started, as the code's default |
| Which row of a cell shows as newest | theirs: K226 | The line's order, at read |
| The ceilings that have no number | law 49; design page, section 7 | The numbers there, each a piece of the policy under a ceiling of the code |
| How many voices one act can count | a row for the ledger (design page, section 9, row 1) | As many as brief A's ceiling on `:stands-on` lets it name. Say the number in the report |

## What done is

Each proof prints each of its sentences after `PASSED` or `FAILED`. Check
and sentence change in the same commit. Each sentence is shown red once, by
breaking its rule.

1. The `rama-pitfalls` verdict for the module as built is `READY-TO-CODE`
   held again: the inventory of the design page, with file and line.
2. A lane's act is judged, and every row it causes is written, in one event
   on its lane's task, with no partitioner call, no append, no clock and no
   yield.
3. An act is never judged at a base point that its task's copy of the base
   does not hold; a record stamped ahead is failed and is judged when the
   point has arrived, with the same verdict as a record that was never
   ahead.
4. The door stamps only a base point and a rules edition that the act's
   own task holds: in 10,000 acts sent while the base changes, no stamp is
   ahead. A door that reads another task is shown to fail it.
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
    given to the reader whose right ended.
11. The three takeovers of packet A (A3, A4, A5) are refused.
12. A malformed record is a refused row and the lane goes on; a thing over
    a ceiling that reaches a depot without a door stops no gate and is not
    kept in a table.
13. An act sent as `:system` that writes a fact into a part is refused.
14. Every act that a gate takes is kept whole.
15. Brief G's harness agrees with the Lean on every history it runs through
    the module's step.
16. The module is launched with the number of tasks that Sid gave.
17. Two rules editions are in the table. An act stamped with the first is
    judged by the first, on a second run too; a place that has judged by
    the second judges a later act stamped with the first by the second.
    The fixture of each edition gives its pinned digest, and a change to
    the first edition's code turns its pin red.
18. A module whose table of editions has a gap does not start.
19. The topology names no table of the judge: a new key of the judge is
    added, read and written with no change under `module/`.
20. The heaviest thing that passes brief A's ceilings is decided in under a
    tenth of the microbatch's phase time on this machine, and a thing over
    a ceiling is refused in under 10 ms. The report gives both times.
21. No read of a gate takes a run without a count, and each count is under
    its ceiling: a run filled past its ceiling is read to the ceiling and
    no further.

Done is: the twenty-one sentences pass and each was shown red; every proof
of the store passes; the notes and READMEs in your files say what the code
now does; and the report says what was traced, what was run, on what, what
was assumed, and how far each claim of a retry, an ack or a transaction
reaches.

## What comes to Sid

Every ceiling whose number you changed from the design page. Every input
of builds B to F that is still "not decided" and that the module now fixes
by being built. Any place where two laws, or a law and a ruling of his,
cannot both be built. Anything that would change what a depot holds. How
many voices one act can count.

## What not to touch

- The files of briefs A to G.
- No "Decisions of …" section of `src-store/README.md`. A decision of his
  is written there on his word, by the session he says it to.
- `proofs/LAWS.md`, `proofs/PASS-3.md`, `proofs/MACHINE.md`,
  `proofs/Machine/`, `proofs/Fusion/`, `NOW.md`.
- `src-runtime/`, `src-wire/`, `src-command/`, `src-auth/`, `src-server/`.
  List what no longer fits the store.
- The main tree, every other worktree, and the unmerged branches.
- No real cluster, and no launch for real data.

## The judge

`proofs/LAWS.md` for what the store must do. Sid's rulings in
`src-store/README.md` and `R4/shapes.md` for a stored form.
`R4/H-design.md`, as he approved it, for the module's design: where the
build has to leave it, say so before you do. Rama's own pages, through the
`rama` skill, for what Rama gives and costs. `rama-pitfalls` for the
topology. A run, for any claim about what Rama does.

## Your last reply

At most 15 lines: done or not, and at which step you stopped; the files
you changed and the last commit's id; how many sentences passed and how
many were shown red; what stopped you, if anything did. Everything else
goes in the report.
