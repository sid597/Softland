# The build spec and briefs A to H, held against the laws of the third pass

Run 2, from `reconcile.md`. Written 15 December 2026 by the reconcile
session. Every line is a session's. "v3" is `proofs/LAWS.md` as committed in
`a1bb6a51`. "The spec" is `proofs/PATH2-BUILD-SPEC.md` of 13 December. This
page settles no stored shape: those are in [shapes.md](shapes.md), for Sid.
No store code was written.

**Each row says one of three things:** *stands*; *changes* (to what, and by
which law or answer); *gone*.

## What was read, and what was not

- **Read whole:** `proofs/LAWS.md`; the spec; `proofs/MACHINE.md` (as it was
  before the mend); `run-2/mend-list.md`, `check-laws-v3.md`,
  `reconcile-inputs.md`, `sort.md`; `proofs/PASS-3.md`, "The list", "Not for
  this pass" and "After the third pass"; `NOW.md`; the two audits;
  `src-store/CLAUDE.md`; the skills `rama` (its page, and the references on
  stream and microbatch topologies, paths, PState schemas and operating a
  cluster), `rama-pitfalls` and `design-pitfalls`.
- **Read in `src-store/README.md`, each ruling before it was cited:** the
  decisions of 6, 7, 13 and 14 October, 25 November, 26 to 28 November,
  28 November, 2 December and the three of 8 December; of 12 October,
  entries 3 to 7; of 20 and 21 November, entries 5 to 9.
- **Read in part:** `proofs/Machine/Core.lean`, twice: as it was before the
  mend (lines 18 to 360 and the list of its definitions), and as it stood
  mid-mend at 1,940 lines (the last section says which parts);
  `src-store/softland/store/act.clj` (the declared
  shape), `record/tables.clj` (the seven schemas),
  `door/declaration.clj` (the store's keys, the value of a permission, the
  limits); `src-store/OPEN-QUESTIONS-rama.md`, the table and questions 8
  to 14.
- **Not read:** the bodies of the gates and of the read path (the audits
  were taken for them); `statements.md` beyond its table; the Lean proofs;
  the three unmerged branches beyond the list of files each changes.
- **Not run:** anything. No cluster, no proof, no Lean.
- **The mend.** See the last section.

## In short

1. **Six turns.** The act's id is not a digest (answer 8). The module runs
   on several tasks (answer 9). Two depots and two gates stay (answer 10).
   Each task holds the policy and each person's standing and keys by base
   point (answer 11). A fact sits in a part of its lane (law 34). The judge
   reads started, ended and reached, with weights against T, in place of
   the spec's grants, holders and number (laws 17, 18; `MACHINE.md` §3).
2. **The spec's nine tables become two groups.** What the judge reads: the
   record of act ids, started, ended, reached, and six folds of them. What
   every task holds of the base: the policy and people, by base point, and
   how far the copy is whole.
3. **One thing the spec had as a rule and no mechanism (T20) has one now.**
   The door stamps only a base point that the act's own task holds. It
   needs no hop. A second run starts the lanes' gate after the base's.
4. **Brief F changes most.** The outbox as a table of the gate is gone
   (law 15: a call out is an intent on a line, a row). Its slot now builds
   the third function of the machine, which no brief of the spec owned: the
   table of kinds, the levels and the refusers.
5. **B to F can run tonight.** Each takes every open shape as an input with
   a default. G runs after them, and needs the mended Lean core committed
   on `main`: its worktree is made from `main`, and it compares against
   `Table.v3`. A waits for Sid to read `shapes.md`. H waits for A to F on
   `main`, for `shapes.md`, and for the number of tasks.

---

## §1 The record

### §1.1 The act, as its writer sends it

| Row | Verdict | To what, and by which law |
|---|---|---|
| "Path 2 keeps six. The digest is taken of all six" | **changes** | The six stand as his rulings. Laws 57 and 34 ask that an act names its place, and law 38 asks three states of a row: each needs a field or a slot, and the form is open (`shapes.md` 1a, 1b). The digest is of what the sender sent and is kept beside the id; it is no longer the id (law 54) |
| `:version` | **stands** | Law 5: it names only the list of fields. It becomes 2 when the list changes, which the place or the row's states force, not `pass` alone |
| `:who` | **stands**, with three additions | The gate checks that the id is made from the sender (law 54). `:system` never writes a fact into a part (law 23). The sign-in outcome rides beside it, stamped by the door (law 31) |
| `:lane` | **stands** | A made lane's id is made from its maker (law 55) |
| `:permission`, "required on every act but a lane's making act" | **changes** | Today two more kinds of act arrive with none (audit-act-door §7). Under v3 an act that ends a permission stands on what lets its sender end it (law 28), and the system's act that writes limits is retired (law 50; section K). An owner's act on the fixed path stands on her ownership |
| `:based-on`, "no gate reads it for a verdict" | **stands**, and the code has to follow | Law 39: kept on every act, not checked by the code. Today its form, its count and the length of a lane id in it can refuse an act. Only a ceiling of the code may bound it (law 49) |
| `:facts`, with a third state `pass` | **changes** | `pass` is law 38's "inherit", and "retract" is its "hide". A fact also sits in a part: `[lane part entity key]` (law 34). The spelling is open (`shapes.md` 1b) |
| `:because-of` as a reserved key inside `:facts` | **gone** | Not taken (lock 10; 2 Dec, entry 3). A person's act carries no cause. The core stamps the cause on a stored reaction's act (law 42). What the stamp holds is L26, not answered |
| "Three cites, three jobs, never one slot" | **stands** | The third is off the act: it is the core's stamp |

### §1.2 What the door adds, before the depot

| Row | Verdict | To what, and by which law |
|---|---|---|
| `:act-id`, "the digest of the six parts. The writer cannot choose it" | **gone** | Answer 8, law 54: made from the sender and a value she picks; the gate checks the sender's half; used once in a line; the digest is kept beside it. The bytes are open (`shapes.md` 14) |
| "A second arrival of an id writes nothing and returns the standing answer" | **stands**, and gains a line | Law 54: another thing under a used id gets a word of its own. Today it gets none (audit-module-rama, item 13) |
| `:door-time` | **stands** | 13 Oct, entry 1; law 5. Law 58 bounds it behind as well as ahead |
| `:door-base-point` | **stands** | Lock 2, law 5: "only a base point that exists". Read here as one that the lane's task holds (the topology below) |
| `:rules-edition` | **stands** | Lock 2, laws 5 and 6 |
| (not in the spec) the sign-in outcome | **new** | Law 31: person, verifier, base point. Only a door can put it there. Law 5's "four things" is short by this one |
| "Why at the door" | **stands** | Law 4 |

### §1.3 The judged row

| Field | Verdict | To what, and by which law |
|---|---|---|
| `:act-id digest` | **changes** | The id of law 54. The digest is a field beside it |
| `:seq`, the lane's count of arrivals | **stands**, hidden | It is the line's own order. Law 36 hides every lane-wide number, and law 54 keeps position out of the id. What a reader of a part sees is the row's position in its part (`shapes.md` 6a) |
| `:heard?` | **changes** | The laws' word is "taken" |
| `:refused-why` | **stands** | The word names the function or the refuser that refused |
| `:gate-seen-base-point max(the lane's point so far, :door-base-point)` | **changes** | Law 7: the point is kept for each part and for the fixed path, not for the lane, and only a taken act moves it. The spec moved it on every arrival. The row holds the point the act was judged at: the later of its own stamp and what its place had reached |
| `:rules-edition copied from the door's stamp` | **changes** | Law 7: an act is never judged below the edition its place has reached. The row holds the edition it was judged by |
| `:door-time copied` | **stands** | 14 Oct, entry 3 |
| (not in the spec) the place | **new** | Law 57 |
| "never goes back on a lane; a function of the depot's order and the door's stamps alone" | **stands**, for each place | Law 7 |
| "The row is a memo. Today's answer is to be mapped onto it" | **stands** | Today's `answers` becomes the record of act ids (`shapes.md` 5) |

---

## §2 The topology

### The single-task rule

| Sentence | Verdict | To what |
|---|---|---|
| "One act is judged, and every row it causes is written, in one event on the task that owns its lane. The event makes no partitioner call" | **stands** for a lane | The base is read from the task's own copy (answer 11), so the rule holds on several tasks |
| "Day one: the module runs one task (call #8), so the base's lane is local" | **gone** | Answer 9: several tasks from day one |
| (not in the spec) the base's gate | **new** | It makes one `\|all` after its last write, to copy what changed in the policy and in people to every task. That is today's form (audit-module-rama §2) |

### §2.1 Inventory

| Line | Verdict | To what |
|---|---|---|
| `depot *acts hash-by :lane` | **changes** | Two depots, the streaming depot and the microbatch depot, each placed by the lane (7 Oct, entry 1; 13 Oct, entries 3 and 5; answer 10). The record is `shapes.md` 4 |
| "ONE topology owns every PState" | **gone** | Two gates, each the one owner of its own tables (answer 10) |
| "partitioners: none inside the gate's event" | **stands** for a lane's event | The base's gate has the one `\|all` |
| "external: the outbox shipper; the runtime's readers" | **changes** | Doors; readers; workers that perform intents (law 15); the core's runner for stored reactions (law 12, not built); the store of bytes beside the line (law 46, open) |
| "foreign: door `foreign-append!`, ack level named per caller; readers on per-key paths" | **stands** | The door's one read before the append also brings how far the task's copy of the base is whole |

### §2.2 PStates

| Spec | Verdict | Under v3 |
|---|---|---|
| "all keyed by lane first" | **stands**, with one exception | Each task's copy of the base is keyed by piece or by person. It is on every task by copy, not by hash |
| `$$line` lane → seq → judged row | **stands** | With the row of §1.3. One for each gate |
| `$$by-id` lane → act-id → seq | **changes** | The record of act ids: lane, id → digest, verdict, position (law 54). Read before anything is judged |
| `$$grants` lane → grant id → row with `:ended-seq` | **changes** | Started: lane, item id → the item, for every kind and not only permissions. Ended: lane, item id → where it ended. No row of started is written twice (T17 then holds by shape) |
| `$$holders` lane → `{:holders :number k}` | **gone** | The owner state is an item on the fixed path: seats with weights, T, the timer, signatures (laws 17, 18). Its stored form is open (`shapes.md` 8) |
| `$$voices` lane → motion → voter → seq | **changes** | A voice is an item that names the act and its content, and is kept with the owner state it was given under (law 53). A fold finds the voices by what they name |
| `$$says` lane → key → row | **changes** | The rows of a cell: lane, part, entity, key (law 34; `:e` of 6 October is back). Three states. The cell keeps its rows since the last write that replaced (law 39) |
| `$$lane-point` lane → base point, each arrival | **changes** | Reached: lane, place → base point and rules edition, moved only by a taken act (law 7) |
| `$$settings-at`, on the base's lane | **changes** | On every task: the policy and each person's standing and keys, by base point (answer 11), and how far the task's copy is whole |
| `$$outbox` | **gone** | Law 15: an intent is a row. Which rows are open is an index that no verdict reads (law 14). Its status is drawn at read and never stored |

**The four passages under the table.**

| Passage | Verdict | Under v3 |
|---|---|---|
| "Standing, with no stored cascade" | **stands** | `stands?` walks up only while the item hangs on what it came from. A give does not hang (law 26, lock 5), so the walk stops there. The depth limit is law 44's maximum, data under a ceiling in the code |
| "Tally, with no stored count: `\|voters ∩ holders now\| ≥ k`" | **changes** | The weights of the owners whose live voices name the act reach T (laws 17, 53). Nothing is stored. "Ending a holder lowers every tally by one" goes: removing an owner replaces the owner state, and by default every voice given under the old state is dead (law 53) |
| "The live-read fence (two terms)" | **stands** | With `c` as "may she see this part now" and `v` as the rows of the part. A read through layers is fenced at every hop (law 37) |
| "The outbox (after commit)" | **changes** | No gate calls out (law 15), and the gate writes no outbox row. A worker reads taken rows only. A result's id is made from its intent's id, so a result sent twice is answered and not judged twice (law 54) |

### §2.3 Traps

| # | Verdict | Under v3 |
|---|---|---|
| T1 | **changes** | The judge's tables are written in one event with no partitioner. The base's gate has one `\|all` after its last write, inside a microbatch. Each task commits by itself, so the copies are not visible at one moment on two tasks; that is what "how far whole" is kept for |
| T2 | **changes** | The lanes' gate has no hop. The base's hop is inside a microbatch, where a failed attempt is reset on every task and run again, so no retry skips it |
| T3 | **stands** | Law 15 |
| T4 | **stands** | The gate appends to no depot. The core's runner sends a reaction's act through a door, after the act that fired it is committed |
| T5 | **stands** | Two gates, two sets of tables, one owner each. The lanes' gate reads the base's copy and never writes it; Rama shows another topology committed state only (the `rama` skill, `core-concepts.md:7`) |
| T6 | **stands** | |
| T7 | **changes** | The id is made by the sender before the append, and not by a digest. Still nothing is minted in a gate: no clock, no random |
| T8 | **stands** | |
| T9 | **changes** | Both kinds are used. In both, an id the line holds is answered and not judged, and another thing under it gets its word |
| T10, T11 | **stand** | |
| T12 | **stands**, with new things to bound | The seats of an owner state; the rows of a cell since its last replacing write; the voices that name one act; a person's keys; a chain of lends (law 44). Each needs a ceiling of the code (law 49). None has a number |
| T13 | **stands**, with the one exception of §2.2 | |
| T14 | **stands** | |
| T15 | **stands**, and widens | Refusing has to be cheap: the ceilings are checked before anything that costs more (L21, not answered) |
| T16 | **stands**, and sharpens | The door checks the ceilings and turns away what breaks them: that is not an act (law 49). The door runs the sign-in way (laws 12, 30). The gate still reads whether the way is live and checks a signature itself, never on a door's word (law 32). The digest is no longer the id |
| T17 | **stands** | By shape: started and ended only grow |
| T18 | **stands**, and widens | A thing 600 sets deep was refused and kept, and Rama's serializer cannot write it (audit-module-rama, item 14). A thing over the depth ceiling that reaches a depot without a door is kept by its digest alone |
| T19 | **stands** | Law 49 |
| T20 | **changes**: it has a mechanism now | "Judged at the recorded point, never at the newest this task has" stands. How: below |
| T21 | **stands** | |
| The last paragraph: the inventory and `READY-TO-CODE` in brief H | **stands** | |

### The topology that v3 asks for

A session's proposal for brief H. It fixes no stored shape.

```
depots
  *streaming-depot    hash-by :lane     the record of shapes.md 4
  *microbatch-depot   hash-by :lane     the same record
topologies
  the lanes' gate     stream, from the beginning, retry all after
  the base's gate     microbatch
  three queries       an answer by act id; a lane's rights;
                      the door's one read: the lane's depot, and how far
                      this task's copy of the base is whole
PStates, each written by one gate only
  both gates          ids, started, ended, reached, six folds; line, things;
                      indexes for reads
  the base's gate     on every task: policy by base point, people by base
                      point, how far whole
partitioners
  the lanes' gate     none
  the base's gate     one |all, after the walk's last write
outside
  doors, readers, workers for intents, the core's runner (not built),
  the store of bytes beside the line (open)
```

**One event of the lanes' gate, in order.**

1. Guard, then take the record apart. Check the code's ceilings, cheapest
   first.
2. Check that the id is made from the act's own sender. A thing that fails
   is refused and does not enter the record of ids under that id.
3. Read the record of ids. If the id is there: with the kept digest, answer
   the kept verdict; with another, give the word. Write nothing more.
4. For a stored reaction's act, check its cause against the line's own
   record. Read what the act's place has reached. The judging point is the
   later of that and the act's stamps.
5. Check that this task's copy of the base is whole up to the judging
   point. If it is not, the record is failed and not judged.
6. Read the policy and the people the act names, as of the judging point.
   Each is one seek on this task.
7. Live, Backed, Allowed: pure functions over what was read.
8. Write the line's row, the thing, the id, and for a taken act what it
   starts, ends and moves. All on this task, in this event.

**How "by base point" keeps law 4.** A read as of point p is a function of p
and of the base's line up to p. So a verdict does not depend on when the
copy arrived, only on its being there. Three things make it be there:

- **The door.** It reads how far the copy on the lane's task is whole, in
  the read it already makes there, and stamps that point or an earlier one.
  The copy only grows, so the point is still there when the gate runs.
  Rama commits a microbatch on each task by itself, "so external readers can
  observe two tasks on different microbatches at the same moment" (the
  `rama` skill, `microbatch.md:128`): a point read on another task could be
  ahead of this one.
- **A second run.** It runs the base's gate over the base's depot first, and
  starts the lanes' gate after. Rama can pause and resume a topology
  (`operate.md`, `pauseTopology`, `resumeTopology`).
- **The guard of step 5.** A stream topology cannot wait: "there is no
  mechanism to pause, deprioritize, or pace an event tree" (`stream.md:9`).
  So an act stamped ahead of its task's copy is failed and tried again in
  order, and never judged at an older point.

**What it rests on.** The guard fires only when a door stamped a point the
task did not hold, or when someone appended without a door. Law 58 assumes
neither happens ("only a door appends"). If it does happen, the acts behind
it on that task wait. Three forms of the guard were weighed:

| Form | What it does | Why not, or why |
|---|---|---|
| Fail and retry | holds the task's acts until the point arrives | **Recommended.** It never writes a wrong row. It can stall a task on a forged stamp |
| Refuse with a word | the act gets a verdict | The verdict would depend on when the copy arrived. A second run would give another row: against law 4 |
| Judge at the older point | the act is judged by older rules | Against law 7 |

Brief H has to show the first two bullets by a run, and to show the guard
red.

### The `rama-pitfalls` protocol, on this design

It is of a design and of no code. Brief H gives the verdict on its code.

```
RAMA-PITFALLS VERDICT for the store's module as v3 asks for it (a design)

  1. EVENT BOUNDARY & HOP RETRY : PASS — a lane's verdict and all its rows in
                                  one event; the base's one hop is inside a
                                  microbatch
  2. SIDE-EFFECT RETRY TRACE    : PASS — no gate calls out or appends; the
                                  runner and the bytes store are outside,
                                  after commit. Neither is built
  3. PSTATE & MODULE OWNERSHIP  : PASS — one owner each; the lanes' gate only
                                  reads the base's copy
  4. BACK-ARROW CHECK           : PASS — doors and workers send acts; readers
                                  read tables
  5. RETRY IDEMPOTENCE OF IDs   : PASS — the id is made before the append;
                                  item ids come from the act; no clock
  6. ACK & READ-AFTER-WRITE     : PASS — the answer is read by id; nothing
                                  says the base's copy is everywhere at once
  7. STREAM vs MICROBATCH       : PASS — both, by his ruling; a repeat is
                                  answered in both
  8. PROXYSTATE PATH SHAPE      : N/A  — the read path is not redesigned here
  9. SUBINDEXING & BOUNDS       : FAIL — five collections have no ceiling yet
                                  (T12 above)
 10. HASH DETERMINISM & LOCALITY: PASS — by the lane; the base's copy is
                                  placed by copy
 11. TASKGLOBAL HANDOFF         : N/A  — none
 12. POLICY & DURABLE OUTCOMES  : PASS — ceilings before the depot; verdicts
                                  in the gate; refusals kept
 13. LIFECYCLE & DUPLICATE IDs  : PASS — started and ended only grow; another
                                  thing under a used id gets a word
 14. UNTRUSTED OBS & POISON REC : FAIL — a stamp ahead of the task's copy can
                                  stall a task; it rests on law 58's first
                                  assumption
 15. RUNTIME PROBE & TEST BAR   : N/A  — nothing was run

OVERALL: NEEDS-REVISION
RESIDUAL RISKS: 9, the ceilings (brief A names them, brief H holds them).
  14, a door's signature on the record would close it; no law asks for one
  (check-laws-v3.md says of law 58 that a gate could check it). Open
  questions 11 and 12 of src-store/OPEN-QUESTIONS-rama.md stand as they are.
```

---

## §3 The Lean it expected

The eight files were to be new, under `proofs/Softland/Path2/`. None was
started, and none has an owner (`NOW.md`, section 4).

| # | File | Verdict | What stands in its place |
|---|---|---|---|
| L1 | `Shape.lean` | **gone** | The types of `proofs/Machine/Core.lean`. The line format that the harness reads is brief G's own |
| L2 | `Exe.lean` | **changes** | An executable over `Machine.run` and the table value for v3. Brief G builds it, outside `proofs/Machine/` |
| L3 | `Refine.lean` | **changes** | `proofs/Fusion/`: the fold machine equals a store with bounded tables (run 2, `fusion.md`) |
| L4 | `Stands.lean` | **changes** | `proofs/Machine/Proofs/Grounding.lean` and the statements of item 3 |
| L5 | `Editions.lean` | **changes** | Laws 4 and 6 as statements of gate 1 (run 2); replay under every interleaving in `proofs/Fusion/` |
| L6 | `Read.lean` | **changes** | The laws of the row as statements of gate 1 (laws 37, 38). The fence stays where it is proved, `proofs/sketch-2026-12-13/Math.lean` (`gated_change`) |
| L7 | `Outbox.lean` | **gone** | Law 15 holds by shape: a gate makes no call out |
| L8 | `pages/8-count-path2.md` | **gone** | The 59 statements are of before the laws. `statements.md` is the count now |

"What no Lean reaches: that the door says truly who sends" **stands**, and
is law 58 now.

## §4 The nine calls

All nine are answered. `NOW.md`, section 2, holds each in short.

| # | Call | The spec's default | Verdict |
|---|---|---|---|
| 1 | The act's id | the digest | **not taken.** Answer 8, law 54 |
| 2 | A third state, `pass` | in now | **taken.** Lock 8, law 38: "inherit" |
| 3 | because-of | a reserved key in `:facts` | **not taken.** Lock 10, law 42 |
| 4 | Where the base point and the rules edition are stamped | at the door | **taken.** Lock 2, laws 5 and 7 |
| 5 | A give when its giver is ended | it falls | **not taken.** Lock 5, law 26: it stands |
| 6 | The default number | more than half | **not taken.** Lock 3, calls 1 and 2, laws 17 and 18: weights against a T that the owners set |
| 7 | The freeze on gate rules | ends when the edition is built | **taken.** Lock 2; section K |
| 8 | Tasks on day one | one | **not taken.** Answer 9: several |
| 9 | Depots, base copy, lane speed | one depot, one topology, no copy | **not taken.** Answers 10 and 11 |

## §5 The briefs

### Carried by every brief

| Line | Verdict | To what |
|---|---|---|
| A worktree of its own; commit there; no push, no merge; no attribution line | **stands** | |
| "Read first: the root `CLAUDE.md`, `src-store/CLAUDE.md`, this page" | **changes** | Each brief stands alone and names what to read. The spec is the record, not the base of a build |
| The `rama` skill before any Rama; never `env.clj` or a `.env` file | **stands** | |
| zsh; pure checks with `clojure -M:store -m <ns>`; cluster checks behind `flock` on the cluster lock | **stands** | The lock exists at the path named |
| A check prints its sentence after `PASSED` or `FAILED`; each shown red once | **stands** | Each brief says how: the proof runs the same check on a copy of the function with the rule taken out |
| Touch only the files the brief owns | **stands** | |
| Done is: the sentences pass, the red runs are shown, a report says what was traced, run and assumed | **stands** | The report goes under `run-2/builds/`, and the last reply is at most 15 lines |

### The eight

| Brief | Verdict | What it is now |
|---|---|---|
| **A** `path2/act-door` | **changes** | The act's form with a place and three states of a row; the id of law 54; the door's five stamps; the ceilings before the depot; `:based-on` not checked; the signature check. Waits for Sid on `shapes.md` 1, 2 and 14. Its "same six parts give the same id" is gone |
| **B** `path2/stands` | **changes** | Rights and chains over started and ended. The flag "a give falls with its giver" is gone: a give stands (law 26). `Ground.lean`'s five sentences give way to the statements of item 3 of `statements.md`. New: per part; the right to give; the longest chain; who may end; a release; the person at the root |
| **C** `path2/voices` | **changes** | The owner state with weights and T, the two after-state rules by person, a voice as an act of its own that lands first, the T-act, silence, a closed lane, and a person's keys. "More than half" and the four histories of the sketch's `Core.lean` are gone |
| **D** `path2/line-editions` | **changes** | The line's row, the record of act ids, a clock for each place, the judging point, the table of editions, and Live. Its "seen point as `max`" is per place and moves on taken acts only |
| **E** `path2/read-cover-fence` | **stands**, renamed inside | Value, hide, inherit. The unit is the part. It gains the conflict of law 39 as a read, and what a writer who cannot see learns (laws 36, 40) |
| **F** `path2/allowed-intents` (was `path2/outbox`) | **changes** most | The table of kinds as data, the levels, the refusers (the code's ceilings, close, limits, rules), the default rule on a stale write, and the fold of open intents. The outbox row and its moves are gone |
| **G** `path2/conformance` | **changes** | It compares the five builds against an executable over `proofs/Machine/Core.lean`, function by function, and then a whole run through a step put together from them. It keeps the run of 10 and 11 December as the proof that the harness still works. It reaches the builds by copying, from each branch's commit, the files that build's report names |
| **H** `path2/module` | **changes** | The module of "The topology that v3 asks for". Waits for A to F on `main`, for `shapes.md`, and for the number of tasks |

**Why F was given the refusers.** The machine has three verdict functions.
The spec's briefs covered Backed (B and C) and the line (D), and no brief
owned Allowed, the levels or the table of kinds. They are pure, and nothing
they need is open that cannot be an input. F's old subject is two small
functions under v3. So F carries both. The branch name changes with it, so
that the name does not say less than the branch holds. `NOW.md`, section 4,
still says `path2/outbox` and its old files; the main session owns that
page.

**Where the briefs' files now differ from `NOW.md`, section 4.** That page
is the main session's to change.

| Brief | `NOW.md` says | The brief says |
|---|---|---|
| D | `record/judged.clj`, `gate/editions.clj`, `editions_proof.clj` | the same, and `gate/live.clj` |
| F | branch `path2/outbox`; `outbox.clj`, `outbox_proof.clj` | branch `path2/allowed-intents`; `gate/kinds.clj`, `gate/allowed.clj`, `intents.clj`, `allowed_proof.clj`, `intents_proof.clj` |
| G | `proofs/compare/**`, needing L1 and L2 | `proofs/compare/**`, a new `proofs/Conform/**`, and two stanzas added to `proofs/lakefile.toml` |
| C | `gate/voices.clj`, `voices_proof.clj` | the same; it may split off `gate/silence.clj` and `gate/signing_keys.clj` |
| B, E, A, H | — | unchanged. A may add new files under `door/`, H under `gate/` and `module/` |

Each of B to G also writes its report on its own branch, at
`src/proposal/waist1-machine-2026-12-15/run-2/builds/<letter>-report.md`.
The worktrees are `/mnt/data/projects/Softland-path2-<name>`, with `<name>`
the branch's last word.

**What no brief of B to F owns, and H does:** the join of the three
functions into one step (who backs each kind, by the table), and what an
item of each kind has to hold. G puts a join together for its own run and
reports what it needed.

**"Order"** **changes**: B to F tonight, each in its own worktree; G after
them; A after Sid has read `shapes.md`; H last.

---

## Every line of `reconcile-inputs.md`

| # | Matter | Carried by |
|---|---|---|
| 1 | Two of the door's four stamps are missing | **A** builds them. **D** takes them as the act's stamp. **H** wires the door's read of the task's base point |
| 2 | The act carries no sign-in outcome | **A** (the door stamps it). **H** (the gate reads her standing at the judging point). What it holds for an agent is open: `shapes.md` 2a |
| 3 | The act id | **A** (the bytes, after Sid). **D** (used once; a repeat; another thing; the digest beside it). **H** (the table) |
| 4 | Nobody checks the sender | **A** (the pure check that an id is made from its sender). **D** (calls it through an input). **H** (the gate; `:system` writes no fact into a part) |
| 5 | Two kinds of act arrive with no permission | **B** (an end stands on what lets its sender end it). **F** (limits are set by any one owner: the table). **H** retires the system's limits act |
| 6 | `:based-on` can get an act refused | **A** (only a ceiling bounds it). **D** (a sentence: changing it changes no verdict) |
| 7 | Refusing has to be cheap | **A** (ceilings before the depot, cheapest first, with a time bound). **H** (the order of the walk). It rests on L21, not answered |
| 8 | A gate that reads a person from the base | **H**. `shapes.md` 6e and 11. **D** gives the judging point |
| 9 | The judge's tables are not there | **H** (the tables). **B, C, D, F** (the pure folds over them). `shapes.md` 6 and 7 |
| 10 | Several tasks from day one | **H**. The number: `shapes.md` 15, for Sid |
| 11 | Every shipped rules edition stays runnable | **D** (the table of editions). **A** (the door's stamp). **H** (the wiring) |
| 12 | A refused thing is kept as it arrived | **A** (the door's ceilings; bytes for a refused act start no hold). **H** (the bound on what is kept; who reads it). **E** (a refused act is read by its sender and the owners) |
| 13 | Deploy needs a secret | **None builds it.** It is the runtime's, on `fix/auth-before-first-act`. **H** names `SOFTLAND_EMAIL_KEY` as a need of any run on that branch. The value is Sid's |
| 14 | The weight of the gate is in Backed | **B** and **C** are sized for it; **C** is the largest of the five |
| 15 | Two depots and two gates stay | **H**. A change of a lane's speed is not built (section L) |
| 16 | The cause of a stored reaction's act | **D** (the id from the cause; the chain's length, as inputs). **H**. The runner itself: no brief, it waits for the interpreters. `shapes.md` 3 |
| 17 | A voice is an act of its own that lands first | **C**. **H** |
| 18 | One act, one place | **A** (the field, after Sid). **D** (a clock for each place; a kind sits where the table says). L22 is an input of D |
| 19 | Stale is a rule of the part | **F** (the default rule, with the three meanings as values). **D** (`:replaces` names one row of its cell). **E** (the conflict, at read) |
| 20 | What the laws assume of a door | **A** (the door's pacing leaves room; the pace of making lanes). **C** (the timer's margin, an input: P16). **H**. The runtime's own pacing is outside all eight |
| 21 | Two stored forms are open | `shapes.md` 8 and 9. **B** and **C** take both forms through an input |
| 22 | `$$says` drops `:e` | `shapes.md` 6c. **H**. **E** reads a cell at part, entity, key |
| 23 | Three branches are not on `main` | `fix/store-confirmed-bugs` changes four of **A**'s source files and both of its proofs, and six of **H**'s source files and five of its proofs. Both briefs wait for Sid's word on it and stop if it is not on `main`. **H** names `--tasks 4` of `fix/auth-and-deploy-readiness` and the secret of `fix/auth-before-first-act`. B to G lean on none |
| 24 | What the harness compares against | **G**: `proofs/Machine/Core.lean`, `run` over the table value for v3 |
| 25 | A person's keys are in no store | **C** (who may add and revoke one). **A** (the signature check). **H** (the table on every task) |
| 26 | Erasing | **C** (an erase by T). **B** (the writer is the person at the root). **H** and `shapes.md` 12 and 13 (the two stores). The vault: no brief |
| 27 | Laws that step 0 failed | Each brief names the ones it builds on: below |

## The laws that step 0 failed, and where each lands

| Law | What failed | The brief, and how it takes it |
|---|---|---|
| 21 | It keeps two answering acts where "any taken act of hers on the fixed path" was put to him | **C**: which acts answer a challenge is an input with both values. The law's is the default. Both are built and checked |
| 52 | It calls defaults what laws 22, 28 and 56 say as rules, and adds "give a permission" | **F**: how many owners each power takes is a column of the table, with law 52's list as its values. **B** and **C** read it through an input. The owner act and the close are at T in the code |
| 55 | It drops the draft of 2 December | **H** only: a lane an agent makes. B to F build nothing on it |
| 57 | "Or the fixed path" was not put to him | **D**: a place is a value, a part or the fixed path; the fixed path keeps its clock by law 7 |
| 58 | "And no gate can check them" was not put to him | No brief builds a check of a door. **A** and **H** name it |

Lines of sections K and L that failed: the line of 7 October under "Stand"
is turned by answer 11 (**H** follows answer 11). The line of 2 December is
law 55's. The "(stated)" tag on law 21 is law 21's. "The only thing that
closes that" and the challenger's own clock are **C**'s inputs.

## What is open, and the default each build takes

| Matter | Where it is open | Brief | The default, as an input |
|---|---|---|---|
| The stored form of a permission | section L | B | Items come in with one id and a mark, the Lean's form; one function makes that from the two ids of `shapes.md` 9, form B |
| A number for each owner power | section L; law 52 | B, C, F | Law 52's list |
| The longest chain of lends | section L | B | 8 (the Lean's value); the ceiling 32 (today's bound in `gate/chain.clj`) |
| Everyone as a holder | no law names it | B | A function that says whether a party is covered by a holder; equality by default |
| The stored form of the owner state | section L | C | A way of counting, as a value: weights against T |
| The three defaults of a voice as settings | section L | C | Three fields, with the laws' values |
| Whether her own challenge stops her clock | section L; law 21 | C | It does not (the law as written) |
| P15, a person with no key left | `PASS-3.md` | C | "First" means first ever |
| P16, the timer and the door's distances | `PASS-3.md` | C | A margin of 0 |
| L23, what a closed lane takes | `PASS-3.md` | C, F | A challenge, an "I am here", a voice for a removal or for an act that only takes away, and the removal |
| Who may send an act that takes T | section L | C | Anyone who has signed in, once its voices are in (the machine as it is) |
| The bytes of an act id | section L | D | A function given from outside says whether an id is made from a sender |
| L20, an act that does nothing | `PASS-3.md` | D | Refused |
| L25, a refused act uses its id | `PASS-3.md` | D | It does |
| L26, the cause | `PASS-3.md` | D | The three things of form C; no maximum means no check |
| L22, where the base's own kinds sit | `PASS-3.md` | D | A place is any value the caller gives; each has a clock |
| Where an end by T sits | section L | D | Where the thing it ends sits |
| The spelling of hide and inherit | `shapes.md` 1b | E | Rows come in with a state of their own |
| Which row shows as newest | law 39: a default | E | The latest in the part's order; a function the caller can replace |
| What a stored rule is | section L (the interpreters) | F | A function with a mark that says whether it reads its part |
| What a limit may count | section L | F | Acts done |
| Which rows are intents | data of the part | F | A function given from outside |

A and H take no default for a stored shape: each lists, at its head, the
answers of Sid it is written for, and stops without them.

## Which briefs can run, and when

| Brief | Model, effort | Can run | It waits for |
|---|---|---|---|
| B `path2/stands` | opus, high | now | nothing |
| C `path2/voices` | opus, high | now | nothing |
| D `path2/line-editions` | opus, high | now | nothing |
| E `path2/read-cover-fence` | opus, high | now | nothing |
| F `path2/allowed-intents` | opus, high | now | nothing |
| G `path2/conformance` | opus, max | after B to F | their last replies, and the mended `Core.lean` with `Table.v3` committed on `main` |
| A `path2/act-door` | opus, max | not in run 2 | Sid on `shapes.md` 1, 2, 3 and 14, and on `fix/store-confirmed-bugs` |
| H `path2/module` | fable, xhigh | not in run 2 | A to F on `main`; Sid on `shapes.md`; the number of tasks, which its step 1 measures for him |

Each of B to F reads the laws, the Lean and tonight's pages in the main
tree by their full paths, and writes only in its own worktree. Its report
is on its own branch, under `run-2/builds/`. None of them needs the others'
files: where one needs another's function, it takes a function as an
input.

## `design-pitfalls`, on the shapes

Asked of every shape in `shapes.md`: one thing with two jobs; a thing fixed
at write that could be drawn at read; a size built as a kind. Found:

- **Today's one stamp does three jobs** that move differently: the line's
  order, a row's order in its part, and how far a place has got
  (`shapes.md` 6a).
- **The lane inside the act id** is the id doing a second job, routing
  (`shapes.md` 14). The depot word left the id on 28 November for the same
  reason.
- **The place read from the permission** (`shapes.md` 1a, form D) would give
  one id two jobs, and fails for an owner.
- **The outbox's status** was fixed at write and can be drawn at read.
- **The owner state as "weights and T"** is one size built as the kind; a
  way of counting as a value keeps the range (`shapes.md` 8, form C).
- **The base's copy on every task** did two jobs on 13 October: what a gate
  reads and what a reader reads (`shapes.md` 6e).
- **One digest for two uses** (a repeat, and a signature) was asked and is
  not a finding: both mean the bytes she sent, and neither changes.

## What comes to Sid

All of it is in `shapes.md`, section 16: eleven open forms, two of them
one-way doors; six questions of `PASS-3.md` that a shape rests on; and nine
places where two laws, or a law and a ruling, do not agree. Four of the
nine were found at step 0. Five are new on this page:

1. **Law 5 against law 31.** Four stamps, and a fifth thing only the door
   can put on an act.
2. **Law 54 against itself.** "The sender's half" that the gate checks, and
   "no sender" shown. Both hold only for a hash.
3. **2 December, entry 5, against laws 54 and 55.** The runtime sends the
   making act as `:system`; the laws make the lane's id from its maker and
   check it against the sender.
4. **13 October, entry 4, against answer 11.** The copy on every task was
   for readers of the base as well as for a gate. Answer 11 speaks of the
   gate's copy only.
5. **Three things in his rulings on permissions that no law names:** a
   permission for one exact act, everyone as a holder, and a permission
   changed in place. The third cannot be built on a machine in which an
   item starts once.

Two of the eleven open forms are also new and are not in `PASS-3.md`: whose
agent an agent is when it makes a lane (`shapes.md` 2a), and what a base
point counts (2b).

**One line of the mend list reads two ways.** It says that the gate refuses
an act whose id does not carry its own sender, and that a refused act uses
up its id. Read together, anyone who learned one of her ids before she
sent it could use it up. The mended core does not do that: `Line.held`
counts an id as used only by an act whose id was its sender's own. Brief D
says the same in its rule 2.

## The mend, held against these pages

**The mend had not ended when this session finished.** At 03:42 IST on
15 December `run-2/mend-core-report.md` was not on disk, and
`proofs/MACHINE.md` was still the page of before the mend (427 lines). So
the shapes and the briefs were **not** held against the mend's report or
against the mended page. The main session has to do that, or start this
check again, once the report is there.

**What was held against instead.** The pages were first written from
`mend-list.md`, while `proofs/Machine/Core.lean` was still the file of
before the mend (1,264 lines, no `Table.v3`). While the briefs were being
written the core changed under the mend, uncommitted, to 1,940 lines with
`Table.v3`. The shapes and the briefs were then held against that file as
it stood: its places, kinds, act, cause, the line's step, the table's
fields and the whole of `Table.v3`. It was read and not built, and it may
change again before the mend ends.

| In the core as it stood | In these pages | Result |
|---|---|---|
| A place is a part, the fixed path, the policy, or one person's record; the last two are marked as the session's until L22 is answered | `shapes.md` 7 and 10: "the base; not a part"; brief D takes a place as any value | agree |
| New kinds: release, hand, the longest chain of lends, who may make a lane, a person's right to make lanes | `shapes.md` 7 and 10 | agree. The right to make lanes was added to the table of kinds after this check |
| `Policy.makers` holds a person's right to make lanes and her agent's lend of it | `shapes.md` 2a, form A | agree: the Lean takes the form recommended there |
| `Cause` holds the act, its place (none when the cause is in another lane) and the depth; `Line.causeOk` checks it against the line's own record | `shapes.md` 3, form C; brief D, rule 10 | agree, after "names no place" and the check against the record were added to both |
| `Act.sent`: the digest leaves out the door's stamp and the sign-in outcome | `shapes.md` 1d and 5; brief A, item 3 | agree |
| `Line.answer`: the id's check first; an act whose id is not its sender's uses no id; then the record; then the cause; then the three functions | the eight steps of the lanes' gate; brief D, rule 2 | agree |
| `Act.idOk`: the id's first half is the sender, in the clear | `shapes.md` 14 recommends a hash | **differ, on purpose.** The Lean models who may use an id, not its bytes. Law 54's "shows no sender" is not stated in the Lean. Brief G compares "is this id made from this sender" and not the bytes |
| A challenge is at level 0 in `Table.v3` | brief F had it at level 1, from `MACHINE.md` §6 as it was | **changed:** brief F now takes each kind's level from the table, and says why the two differ |
| A voice is refused unless the owner state it names is the current one | brief C | **changed:** added to rule 3 and sentence 4 |
| A stored reaction is a kind of party of its own | brief D | **changed:** an input says which senders are stored reactions; today's store has no such party |
| `Table.v3`: an act that does nothing is refused; the longest chain of lends is 8; "first key" means first ever; an "I am here" or a voice answers a challenge; one owner gives a permission; stale is a rule and not a check of Live; a closed lane takes silence | the defaults of briefs B, C, D and F | agree |
| `Table.v3`: the longest chain of causes is 8, marked as the session's | brief D: no maximum by default | differ in the default only. Brief G sets each input to the table's value |

Every Lean definition, statement and pair that a brief names was looked
for in the three files as they stood, and each is there.

**Two things the main session should know from this:**

- Brief G needs the mended core committed on `main` before it starts: its
  worktree is made from `main`.
- If the mend's report says that one of the rows above changed again, the
  brief named in that row is the one to hold against it.
