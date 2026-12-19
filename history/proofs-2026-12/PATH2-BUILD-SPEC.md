# PATH2-BUILD-SPEC — building `src-store` from the unified mathematics

**Read this first (added 15 December 2026).** This page is of 13 December,
from before the laws of Waist 1 had their present form
([LAWS.md](LAWS.md), third pass), and its body below is kept unchanged as
the record. The laws have turned these parts: the act's id is not a digest
(§1.2; answer 8, law 54); a person's act carries no cause, and no reserved
key holds one (§1.1; law 42); a fact sits in a part of its lane (§1.1 and
`$$says`; law 34); the module has two depots, two gates and several tasks,
and each task holds the base's policy and each person's standing and keys
by base point (§2 and calls 8 and 9; answers 9 to 11); holders and a number
give way to weighted voices against T, and a give stands when its giver
ends (§2.2 and calls 5 and 6; laws 17, 18 and 26); the outbox is no table of
the gate (§2.2; law 15); the Lean files of §3 were never started, and the
machine is `proofs/Machine/` now. All nine calls of §4 are answered. Every
row of this page is held against the laws in
[reconcile-report.md](../src/proposal/waist1-machine-2026-12-15/run-2/reconcile-report.md);
the briefs A to H, written again, are under
[run-2/builds/](../src/proposal/waist1-machine-2026-12-15/run-2/builds/);
every stored shape, for Sid to read once, is
[shapes.md](../src/proposal/waist1-machine-2026-12-15/run-2/shapes.md). Build
from those, not from §5 below.

13 December 2026. A session's delegation spec, written on the prompt Sid pasted
("Path 2: build from the unified mathematics"). Nothing here is decided by being
written here: every change to a stored form is his (§4). No Lean and no code was
written for this page.

**Checked for this page:** the file tree of `src-store/` and `test-store/`;
`src-store/CLAUDE.md`; `src-store/README.md`, "Decisions of 2 December 2026"
(entries 1 and 6) and the list of its sections; the build aliases in `deps.edn`;
`proofs/compare/` exists; the repository's `rama-pitfalls` skill; `OVERVIEW.html`
for the store as built. **Not checked:** the body of any `.clj` file (so "today"
below is the overview's account); which of `module/streaming_gate.clj` and
`module/microbatch_gate.clj` is live; what `proofs/compare/` holds.
`Road.lean`, `GameRange.lean` and `SoftlandCore.lean` are not on disk under
`proofs/` at the time of writing: §2 names what it needs from them.

**Words.** This tree's words are "act", "lane" (the acts one gate decides one
after another), "key" (of a fact). "Chronicle" is the pasted prompt's word: this
page takes it to be the lane's line as kept, one row for every arrival, heard or
refused, and says "line".

---

## 1. The record

### 1.1 The act, as its writer sends it

The act has six parts today (2 December). Path 2 keeps six. The digest is taken
of all six. The "Status" column is read off the section titles of the store's
README, and off the entries themselves only for 2 December: brief A's step 0
confirms each row against `act.clj`.

| Part | Holds | Path 2 | Status |
|---|---|---|---|
| `:version` | the edition of this list of parts | stays that, and only that. Becomes 2 if `:facts` gains `pass`. | 2 Dec, a session's pick, his to turn |
| `:who` | the sender; a run is a who | unchanged | his, 2 Dec |
| `:lane` | the lane the act is put on; the partition key | unchanged | his, 25 Nov |
| `:permission` | the grant the act acts under (the maths' "under") | unchanged, and required on every act but a lane's making act. The name stays. | his, 26 to 28 Nov |
| `:based-on` | what the writer says it had seen | unchanged. **No gate reads it for a verdict.** | as built |
| `:facts` | key → value, or retract | adds a third state **`pass`**: this lane stops covering the key, and a read falls through to what lies beneath | **call #2** |

- **`:because-of`** (which act this one answers: a reply's ask, a result's intent, what woke a reaction). It left the act by 2 December. Default here: a reserved key inside `:facts` whose value is an act id, so the act stays six parts and the cite is inside the digest. **Call #3.**
- Three cites, three jobs, never one slot: `:permission` (authority), `:based-on` (what was seen), because-of (what caused it).

### 1.2 What the door adds, before the depot

| Field | Holds | Status |
|---|---|---|
| `:act-id` | **the digest of the six parts.** The writer cannot choose it. Same parts, same id; a second arrival of an id writes nothing and returns the standing answer. | **call #1** (no call if `door/digest.clj` already does this: brief A, step 0) |
| `:door-time` | the door's clock | as built |
| `:door-base-point` | the newest point of the base's line the door has seen | new. **Call #4** |
| `:rules-edition` | the edition of the gate's rules in force at the door. An integer of its own. **Not `:version`.** | new. **Call #4**, and call #7 for the freeze it replaces |

Why at the door: both are inputs that cannot be checked later, and the store is
to come out the same when run again from its depots (13 October). A stamp that
lives only in a table is lost on that run.

### 1.3 The judged row (one per arrival, on the lane's line)

```
{:act-id                 digest
 :seq                    the lane's own count of arrivals, heard and refused
 :heard?                 true | false
 :refused-why            keyword, when refused
 :gate-seen-base-point   max(the lane's point so far, :door-base-point)
 :rules-edition          copied from the door's stamp
 :door-time              copied}
```

- `:gate-seen-base-point` never goes back on a lane (`Core.seen_mono`, `ratchet`). It is a function of the depot's order and the door's stamps alone, so a run from the depots gives it again.
- The row is a memo (`Core.gate_is_reading`, `replay_gate`). Today's answer `(:stamp :digest :time :refused)` is to be mapped onto it, not kept beside it (brief H, step 0).

---

## 2. The topology (Rama 1.6.0)

**The single-task rule.** One act is judged, and every row it causes is written,
in **one event on the task that owns its lane**. The event makes no partitioner
call. Day one: the module runs one task (call #8), so the base's lane is local.

### 2.1 Inventory

```
depot       *acts       hash-by :lane          record = act + the door's four fields
topology    the gate    ONE topology owns every PState below (stream or microbatch: brief H states which and why)
partitioners            none inside the gate's event
external    the outbox shipper (outside every topology); the runtime's readers
foreign     door: foreign-append! (ack level named per caller); readers: select / proxy on per-key paths
```

### 2.2 PStates (names are proposals; all keyed by lane first; inner maps subindexed)

| PState | Shape | Written | The gate reads it for |
|---|---|---|---|
| `$$line` | lane → seq → judged row | every arrival | nothing; it is the memo, and the reader's "how we got here" |
| `$$by-id` | lane → act-id → seq | every arrival | a repeated id (no-op), and "the act this one names is on the line, earlier" |
| `$$grants` | lane → grant id (the act id of the give or lend) → `{:to :what :over :under :lent? :made-seq :ended-seq}` | a heard give, lend or end | `stands?` |
| `$$holders` | lane → `{:holders #{…} :number k}` | a heard let-in, end of holding, leave, change of number | who holds now |
| `$$voices` | lane → motion → voter → seq | a heard voice | the tally |
| `$$says` | lane → key → `{:state :value/:retract/:pass, :v, :seq}` | a heard write | nothing (reads use it) |
| `$$lane-point` | lane → base point | each arrival: `max(old, :door-base-point)` | which settings of the base judge |
| `$$settings-at` | on the base's lane: setting key → point → value | a heard change of a setting | the value at the greatest point ≤ `:gate-seen-base-point` |
| `$$outbox` | lane → seq → `{:intent act-id :status}` | a heard intent; moved on only by a heard result act | nothing |

**Standing, with no stored cascade.** `$$grants` keeps for each grant only its
own end (`:ended-seq`, written once). `stands?(g)` walks `:under` down to a
lane's root grant and asks of each link only "was this one ended". Ending a
grant writes one field. Everything on it falls by reading (`Ground.fall`).
The walk reads only older rows of the same lane, and is cut at a depth limit.

**Tally, with no stored count.** A motion passes when
`|voters(motion) ∩ holders now| ≥ k`. Ending a holder lowers every tally she
voiced in by one, with nothing written (`Core.snap_back`,
`a_dead_voice_is_not_counted`).

**The live-read fence (two terms).** A live read is a pair: `c`, does the
reader's grant stand, and `v`, the rows of the view. Each push is
`c′·(v′ − v) + (c′ − c)·v`, rows with weights +1 and −1
(`Math.gated_change`). A grant pushes the whole view; an end pushes the
retraction of the whole old view; while `c′ = 0` nothing is pushed. `c′` and
`v′` are read at the same `:seq`. The three-term form is wrong
(`new_in_front_with_third_term_is_wrong`).

**The outbox (after commit).** No call to the outside is made in any topology.
An outside call is an act (an intent). The gate writes its `$$outbox` row in the
judging event. A shipper outside the topologies reads committed rows only, calls
out with the intent's act id as the idempotency key, and sends the result back
through the door as an act whose because-of is the intent. Only that heard
result moves the row on.

### 2.3 Traps. Each is a rule of this build.

From `rama-pitfalls` (its section in brackets), from the runs and readings of
11 to 12 December (**[run]**, **[read]**, as the overview reports them), and
from this design.

| # | Trap | Rule here |
|---|---|---|
| T1 | Writes on two sides of a partitioner are not seen together [1] | all nine PStates in one event; no `|hash`, `|all`, `|global` in the gate |
| T2 | A retry after a failed second hop skips it for ever [1] | no hop exists; a design that needs one comes back to this page first |
| T3 | An outside effect inside a topology fires again on retry [2] | §2.2 outbox; no HTTP, process or file in the gate |
| T4 | A depot append inside a gate survives a rollback: one act both taken and refused **[read]** | the gate appends to no depot |
| T5 | Two topologies writing one PState [3] | one owner; if both gate files stay, one of them declares and writes these |
| T6 | A worker writing PStates, or the UI reading a worker [4] | shipper and agents send acts through the door; readers read PStates |
| T7 | An id or a time minted in topology code changes on retry [5] | the id is the digest; `:seq` is the lane's count; no clock and no random in the gate |
| T8 | `:ack` returns before a hop, a microbatch or a mirror has written [6] | the caller of each `foreign-append!` names its ack level; "answered" means the row is readable |
| T9 | Stream is at-least-once, microbatch exactly-once [7] | brief H states the choice; either way a repeated act id is a no-op via `$$by-id` |
| T10 | A proxy on the root path of a PState crashed 1.6.0; a proxy left open leaks; a path that throws ends it [8] | per-key paths to exactly one value; closed by the reader |
| T11 | A bare path into a subindexed map crashes **[run]** | end the path with a range |
| T12 | A nested map or set that grows without a bound and without a subindex [9] | every inner map above is subindexed; `:holders`, a chain's depth and a person's grants each have a hard limit |
| T13 | A table keyed apart from the lane's hash missed 9 of 12 answers **[run]** | every PState's first key is the lane, on the depot's own partitioner |
| T14 | A hash-by that can be nil, a time, or a per-request id [10] | `:lane`, always present; an act without one is refused at the door |
| T15 | A blocking call on a task thread [11] | none in the gate; the depth limit and the holders limit bound the walk and the tally |
| T16 | Truth decided in a helper before the depot [12] | the door checks form, size, weight, digest; standing, voices and state are judged in the gate; a refusal is a row |
| T17 | An overwrite of a row that has reached its end [13] | `:ended-seq` and an outbox row's last state are written once, guarded on the state before |
| T18 | A malformed record threw in the gate **[run]**; a bind before its guard makes one bad record a retry loop [14] | guard, then destructure; a bad record is refused and kept |
| T19 | One act holding 2,383 decimals of 10,000 zeros took 47 s in the check and 48 s in the weighing, and one 65,533-zero strip took 0.89 s (store measure, 8 Dec) | a number is bounded at the door before anything reads it |
| T20 | The base's newest stamp is not on every task; 3.4 s between tasks was seen **[read]** | the gate judges at the recorded point, never at "the newest this task has". With more than one task, a point not yet here holds the lane; it is not judged at an older one |
| T21 | A check that cannot fail [15] | each acceptance sentence below is shown red once, by breaking its rule |

Before brief H writes code it fills the inventory of `rama-pitfalls` from the
code and gives that skill's fifteen-line verdict. `READY-TO-CODE` is part of its
acceptance.

---

## 3. Lean that stays, after `SoftlandCore.lean`, `Road.lean`, `GameRange.lean`

Assumed of the three (not on disk here): `SoftlandCore` is the unified model
with a computable `judge` and `step`; `Road` puts asks and replies on it;
`GameRange` proves the range for `Wins`. New files only, under
`proofs/Softland/Path2/`, so nothing overlaps a sibling session.

| # | File | What it holds | Needs |
|---|---|---|---|
| L1 | `Shape.lean` | the act, the door's fields and the judged row of §1 as types; one line of text per act and per row (the format the harness reads) | — |
| L2 | `Exe.lean`, target `core` | reads acts, prints each judged row and a digest of the state after it | `SoftlandCore` computable |
| L3 | `Refine.lean` | a machine whose state is the nine PStates; each PState is a fold of the line; that machine does what `SoftlandCore` does, for every act | L1, `SoftlandCore` |
| L4 | `Stands.lean` | `narrow`, `rooted`, `nothing_floats`, `no_cut_above`, `fall` on the grant row of §2.2, give and lend both; the walk ends within the depth limit | L1 |
| L5 | `Editions.lean` | adding an edition changes no row of an older edition; a run from the depots with the door's stamps gives the gate's state; the seen point with `max` never goes back | L1 |
| L6 | `Read.lean` | the stack read with `pass` as a view of `Check.Q`, and its guard written as a rule of the store; the fence on rows with weights, and its pushes summing to the view | L1 |
| L7 | `Outbox.lean` | only a committed row is shipped; a run from the depots makes no new intent; a result cites one intent; repeats collapse on the act id | L1 |
| L8 | `pages/8-count-path2.md` | the 59 counted again, against all of the above: theorem, named assumption, or his pick | L3 to L7, `Road`, `GameRange` |

Not Lean: the harness itself (brief G). What no Lean reaches: that the door says
truly who sends; that a real digest does not collide.

---

## 4. Calls that block (Sid)

| # | Call | Default | The other way | Blocks |
|---|---|---|---|---|
| 1 | The act's id | the digest of its six parts | the door's id, with the digest beside it | A |
| 2 | A third state of a fact, `pass` | in now, as `:version` 2 | a later version | A |
| 3 | because-of | a reserved key in `:facts`; the act stays six parts | a seventh part | A |
| 4 | Where the base point and the rules' edition are stamped | at the door, into the depot's record (13 October stands) | only in the judged row, which then is the truth | A, H |
| 5 | A give when its giver is ended (B7) | it falls, as a lend does *(reverses Sid's 26–28 Nov #4 ruling, `src-store/README.md:1301-1306`)* | it stays *(Sid's 26–28 Nov #4 ruling: a give to a person stands on its own unless lent)* | H |
| 6 | The default number | more than half of the holders; with two, neither alone | 2, as M1 d5; a clock for a second holder who is gone | H |
| 7 | The freeze on gate rules (A5, a session's pick of 2 Dec) | ends when the rules' edition is built | stays | H |
| 8 | Tasks on day one | one | several, with the base mirrored | H |
| 9 | Depots, base copy, and lane speed class | one depot, one topology, no per-task base copy *(reverses Sid's 7 Oct, 13 Oct #4–#5, and 28 Nov #3 rulings, `src-store/README.md:236,253,256,967,979-981,1469-1474`)* | keep two depots (microbatch `:base` + streaming default), base rows copied on every task, and the ruling for controllable lane speed (not yet built, `src-store/README.md:1470`) | H |

---

## 5. Briefs

**Carried by every brief.**
- Work in a worktree of its own: `git worktree add -b <branch> /mnt/data/projects/Softland-<name> main`. Commit there. No push, no merge: those are Sid's. No attribution line in a commit.
- Read first: the root `CLAUDE.md`, `src-store/CLAUDE.md`, this page. Load the `rama` skill before reading or writing Rama code. Never read `env.clj` or a `.env` file.
- The shell is zsh. Pure checks: `clojure -M:store -m <ns>`. Checks on a cluster: `clojure -M:store-module -m <ns>`, behind `flock` on `src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock` (confirm the path exists).
- A check prints its sentence after `PASSED` or `FAILED`. Check and sentence change in the same commit. Each sentence is shown red once (T21).
- Touch only the files the brief owns. No brief edits a "Decisions of …" section. A need outside the owned files is reported, not taken.
- Done is: the acceptance sentences pass, the red runs are shown, and a report says what was traced, what was run and what was assumed.

### A · `path2/act-door` · [BLOCKED ON SID: #1, #2, #3, #4]
- **Owns:** `src-store/softland/store/act.clj`, `door.clj`, `door/*` (all nine files); `test-store/softland/store/act_proof.clj`, `door_proof.clj`.
- **Builds:** §1.1 and §1.2.
- **Step 0 (may run now, changes nothing):** report how `:act-id` and the digest are made today, and what `:version` gates.
- **Accepts:** same six parts give the same id, and any changed part a different one; an id sent by the writer is ignored; a `:version` 1 act still reads and judges as before; `pass` goes in and comes out; the door's four fields are on the depot's record; a number past its bound is refused before it is read (T19).

### B · `path2/stands` · [UNBLOCKED NOW]
- **Owns (new):** `src-store/softland/store/gate/stands.clj`; `test-store/softland/store/stands_proof.clj`.
- **Builds:** `stands?` over a map of grant rows (§2.2), pure. A flag says whether a give falls with its giver (call #5); both ways are built.
- **Accepts:** on at least 10,000 generated records, the five sentences of `Ground.lean` (`narrow`, `rooted`, `nothing_floats`, `no_cut_above`, `fall`); the history of `Ground.lean` (`a1` to `a4`) gives Lean's answers (`agent3_fell`, `owner_stands`, `agent_cannot_end_lender`, `agent_cannot_widen`); an end writes one field; a missing parent, a circle, or a chain past the limit does not stand and does not throw.

### C · `path2/voices` · [UNBLOCKED NOW]
- **Owns (new):** `src-store/softland/store/gate/voices.clj`; `test-store/softland/store/voices_proof.clj`.
- **Builds:** voices as rows, the tally as a reading, `passes?` with the number as an input; "more than half" as a default that is data (call #6).
- **Accepts:** the four histories of `Core.lean` give Lean's answers (`three_holders_two_end_the_third`, `two_of_five_take_the_layer`, `a_dead_voice_is_not_counted`, and the same five holders under "more than half": refused); ending a voter lowers each tally she voiced in by exactly one; under 10,000 random schedules of acts by fewer than the number, no member of a group that reaches the number stops holding.

### D · `path2/line-editions` · [UNBLOCKED NOW]
- **Owns (new):** `src-store/softland/store/record/judged.clj`, `gate/editions.clj`; `test-store/softland/store/editions_proof.clj`.
- **Builds:** the judged row of §1.3 as data; a table from rules' edition to its judging function, in which an old entry is never edited; the seen point as `max`; a run that reads kept verdicts.
- **Accepts:** any row is computed again from the acts and the door's stamps alone; later arrivals change no earlier row; the run that reads verdicts gives the gate's state; the seen point never goes back; changing `:based-on` changes no verdict; adding an edition changes no row stamped with an older one.

### E · `path2/read-cover-fence` · [UNBLOCKED NOW]
- **Owns (new):** `src-store/softland/store/read_path/cover.clj`, `read_path/fence.clj`; `test-store/softland/store/cover_fence_proof.clj`.
- **Builds:** nearest-covers over value, retract and `pass`; the two-term push of §2.2. Pure.
- **Accepts:** `pass` falls through, a retract does not; reading a stack with a lane repeated gives the same answer; over 10,000 random runs of writes, grants and ends, the pushes add up to exactly what the reader may see at the end; while the grant does not stand no push carries a row; an end pushes exactly the old view, retracted; the three-term form fails the same check.

### F · `path2/outbox` · [UNBLOCKED NOW]
- **Owns (new):** `src-store/softland/store/outbox.clj`; `test-store/softland/store/outbox_proof.clj`.
- **Builds:** the outbox row and its moves as pure data; a stand-in shipper in the check, with crashes and repeats put in.
- **Accepts:** a row exists only for a heard intent; a run from the depots makes no new intent and re-ships nothing that has a heard result; a repeated result is one act; a result that cites no intent, or one of another lane, is refused; a row at its end is not moved again.

### G · `path2/conformance` · [UNBLOCKED NOW]
- **Owns:** `proofs/compare/**`.
- **Builds:** the same acts through the gate's code and through a Lean executable, with verdicts and a state digest compared. First against today's gate and M0, then M1, then `core` (L2) when it exists.
- **Accepts:** the run of 10 to 11 December is given again (M0 and the gate agree on its pairs), which shows the harness still works; one rule broken on purpose in the gate turns it red; the line format of L1 is the only thing both sides share.

### H · `path2/module` · [BLOCKED ON SID: #4, #5, #6, #7, #8, #9; and on A to F being on `main`]
- **Owns:** `src-store/softland/store/module.clj`, `module/*`, `gate/chain.clj`, `gate/decision.clj`, `gate/first_act.clj`, `gate/stamp.clj`, `gate/walk.clj`, `record/in_memory.clj`, `record/rows.clj`, `record/tables.clj`, `read_path.clj`, `read_path/{acts,answer,lanes,query,sources,words}.clj`, the READMEs beside them; every file of `test-store/softland/store/` not named above.
- **Builds, in this order:** (a) the write path: §2.1 and §2.2 as the module, the gate calling B, C, D, F; (b) the read path: E wired into the reads.
- **Step 0 (may run now, changes nothing):** the `rama-pitfalls` inventory of the module as built, and which gate file is live.
- **Accepts:** the `rama-pitfalls` verdict is `READY-TO-CODE`; the three takeovers of packet A (A3, A4, A5) are refused on the module; a run again from the depots gives the same tables; 200 races of an end against a write push nothing to the ended reader; the same act sent twice is one row; a malformed record is a refused row and the lane goes on; brief G's harness agrees with `core` on its histories.

**Order.** Sid confirmed Path 2 on 13 Dec 2026: B, C, D, E, F, G and the two step 0s are unblocked now. A starts on calls 1 to 4. H starts when A to F are on `main` and calls 4 to 9 are answered (calls 1 to 9 stay open until after Sid watches the video).
