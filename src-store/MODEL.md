# The store as a model

[Laws](../proofs/LAWS.md) · [Machine spec](../proofs/MACHINE.md) · [Rama findings](OPEN-QUESTIONS-rama.md) · Pre-15-Dec 6-part store decisions: `git show archive-2026-12-20:src-store/README.md`

What the store keeps, what can be asked of it, what it promises, what it does not
check, and what cannot be got back from it. The rules behind it are the laws,
[proofs/LAWS.md](../proofs/LAWS.md); a number in brackets is a law's. Load
`.agents/skills/rama/SKILL.md` and `rama-pitfalls` before changing Rama module or
read-path code, and update this page in the same commit when a boundary, limit or
check changes.

## In one breath

Makers write facts, and nothing written is ever erased. A fact is one statement:
an entity, a key and a value, as in "chair-7, colour, green". Facts arrive in
acts. An act goes to one place of one lane and is taken or refused whole. Each
lane is one line of acts in one order. Inside a lane, a part says who may see
what. A reader reads through layers, each a part of some lane, and sees at each
place what the topmost layer says.

In an engineer's words: an append-only, permissioned entity–attribute–value store
with one total order in each lane, a deterministic judge, and overlay reads, on
Rama.

## The words

| The store's word | What it is | An engineer would say |
|---|---|---|
| fact, row | Entity, key, and a state: a value, "hide" or "inherit" (38) | EAV triple; tombstone |
| cell | One entity and one key in one part | cell |
| act | What one maker sends to one place: what it starts and what it ends | atomic batch |
| lane | One line of acts with its own owners | log partition; tenant |
| part | The unit of audience in a lane. A fact sits at `[lane part entity key]` (34) | access-controlled collection |
| place of an act | A part; the lane's fixed path; in the base also the policy, or one person's record (57) | aggregate |
| fixed path | Where a lane's owners act on the lane itself: who owns it, voices, the close (17) | admin plane |
| item | Anything an act starts that is not a row: a permission, a voice, a limit and so on. It has an id, and it ends when an act ends it or its source ends | entity |
| party | A person, an agent, a run, or `:system`. Agents and runs only borrow (25) | principal |
| given, lent | A given permission stands on its own. A lent one gives no more than its lender has now, and falls with her (25, 26) | grant; delegated capability |
| voice | One owner's agreement to one act, by its content (53) | multisig signature |
| the base | The one lane that every lane's gate reads. It holds the policy, people's keys and whose agent an agent is (9, 56, 60) | control plane |
| base point | How many times the policy or a person's record has changed (7) | config version |
| stamp | What the door adds to an act: its id, the time, the rules edition, the base point, the sign-in (5) | envelope |
| rules edition | One shipped version of the judge. An old act keeps its answer (6) | rule-set version |
| rights point | When who may see a part last changed. Used inside the store only | fencing token |
| layer, in a read | One part of one lane, now or at a past point | overlay |

"Act", "depot" and "lane" are Sid's words. "Layer" is his word for a group of acts
at any size; a read uses it in this narrower sense. The key of a fact is a "key";
a person's is a "signing key".

## One act, start to finish

Asha wants to say that chair-7 is green in the part `plans` of her lane.

1. Her tool makes the act: who she is, the lane, a value she picks, the place
   `[:part plans]`, what she stands on (the id of her ownership), and the row.
2. The door makes the act's id from her, the lane and her pick, adds its stamps
   and puts the act in the lane's depot. From here it is kept for good.
3. The gate finds no answer under that id, so it judges: is what she names there
   and hers; does it cover what she does; does a limit or a closed lane refuse it.
4. It is taken. The lane's line gets a row, the part gets the fact, and the answer
   stands under the act's id.
5. Her connection broke, and she sends the same act again. The id is the same, so
   she gets the same answer and nothing is judged twice (54).
6. Ben writes "blue" there, naming Asha's row in `:replaces`. It is the latest of
   its cell, so his is taken and covers hers. If he names none, both stay side by
   side, the newer is shown and both stand under `:conflict` (39).
7. Asha ends Ben's permission. What he wrote stays. From that act on he is refused,
   and a read he has open takes back what it showed him.

## What the store keeps

- **Two depots**, in Rama, never trimmed: each thing that was sent, as it was
  sent, with the door's stamps.
- **The tables of each gate**, made from the depots
  ([record/tables.clj](softland/store/record/tables.clj)): the answer under each
  act id; the line, a row for each judged act; the act itself, whole when taken
  and up to a bound when refused; the items that stand; and the index that
  readers are served from.
- **A copy of the base's policy and people on every task**, by base point, so that
  a gate never asks another task.

A second run of the gates over the two depots makes the same tables (4). Only the
count of strays, things with no usable lane, can come out higher.

## What can be asked

Through the door: what came of an act, by its id. `:accepted`, `:refused` with its
word, `:nothing-yet`, or `:not-mine`.

Through the read path (`softland/store/read_path.clj`):

- the facts of a place, an entity or a range, through layers, now or as a part was
  at a past point; as they are now, also kept live;
- every row that a part ever had, replaced ones too (35);
- what a party holds in a lane (28);
- what came of an act, and the refused acts that the asker may read (40);
- whether a lane is made and closed, and who owns it.

**Who is answered.** A part is served only to who may see it now, also when she asks
for its past (37): an owner, the holder of a permission with "see" on that part
that stands, or anyone where it was given to everyone. A refused act is read by
its sender, the lane's owners and, for an agent's act, the person whose agent it
is.

**What is not told.** Where she may not see a part, the answer is the same as for
one that does not exist. No answer holds a lane-wide number (36). A writer who
cannot see the part still learns what judged her: the limit, the base's cap and
the point.

## What the gate asks of an act

In this order ([gate/seam.clj](softland/store/gate/seam.clj),
[gate/join.clj](softland/store/gate/join.clj)):

1. Is it for a lane of this gate, from the party who signed in, under an id made
   from her (54), within the code's ceilings (49) and in its form?
2. Has this id been judged? Then that is the answer.
3. Is all that it names there, hers to name, and current (59)?
4. Does what she stands on cover what she does? Her sign-in, her permission, her
   ownership, the voices that an act of all owners needs (17, 24 to 28, 53)?
5. Does anything refuse it: the code, the base's policy, a closed lane (20), a
   limit (19, 50), or a row it replaces that is not the latest (39)?

## What nobody can forge

- Another's act id: it is made from its sender, and the sign-in must name her.
- Another's agent or lane: their ids are made from the person too (55, 60).
- A voice: it stands on an ownership of its sender, and is signed where signatures
  are on.
- An order: the depot gives it, and no one picks a position.

All of this rests on two things outside the store: that only a door can append to a
depot, and that the sign-in stamped by the door is true.

## What the store promises

| The promise | How far it reaches |
|---|---|
| An act is taken whole or not at all | All rows of one act are written in one event on one task, and a reader sees all or none. In the base the copies on the other tasks come in the same batch |
| An act is judged once | Under one id in one lane, however often it is sent and however often Rama runs it again |
| A lane has one order | The order of its depot. Two lanes have none between them (3) |
| An answer means it is done | `:accepted` is read from the record. The append's own ack is not an answer: in a lane it says the gate has handled the act, in the base only that the depot holds it |
| An old answer stays | Each act is judged by the edition of its stamp or a later one that its place has reached, also on a second run (6, 7) |
| Who lost the right to see gets nothing written after | For a read asked once, at the moment its lane's task answers. For a live read, by the fence: a row written after the end is never given, and what she had is taken back when the news comes. What she has read she can still retell |
| A failed read says so | It never says "no fact" |

## What cannot be got back

- **The act as it was sent.** It is kept, and no question gives it, so `:based-on`
  cannot be read back either, which law 39 wants.
- **What points at a value.** No index by value is kept.
- **Who may see a part**, as one list. One party's permissions can be asked.
- **The order of acts across two lanes.** There is none.
- **A position in a lane's line, or how many acts it holds.** Hidden on purpose.
- **An undo.** An undo is a new act (1).

## Not built

- Reads that follow what a lane builds on, copies of the base's rows for readers,
  and reads of settings, limits, voices and the policy as such.
- Stored rules, folds and reactions (11 to 14, 41 to 45), bytes beside the line (46,
  47), the email vault (48), a draft taken over (55).
- An act that holds a rule, a release, a hold on bytes or a cause is refused
  `:waits-for-a-later-edition`.

## What the store does not check

- **Who a person is.** Her sign-in is checked before the door, and the door stamps
  its outcome (`{:who :verifier :at}`) as its caller gives it. The gate checks that
  the outcome names the sender and a sign-in way live in the base. It checks a
  signature only on the fixed path of the base, on that of a lane that switched
  signatures on, and on a person's keys (32). On any other act it does not look at
  one.
- **Standing or full act form at the door.** `door.clj` and `door/additions.clj`
  own no state between calls. Before appending, the door checks only plain-map
  readability, absence of door stamps, ceilings (49; anything over a ceiling is
  turned away before the depot and is not an act), `:based-on` shape (39), act id
  derivation, sign-in stamp form, Law 54 digest (rejecting unpaired UTF-16
  surrogates), and base point. An act that a gate will refuse for standing or form
  is still appended to the depot and refused under its own act id.
- **Who asks to read.** `:asker` is what the caller says.
- **Who else can reach Rama.** Whoever can open Rama's ports can read every table
  and append to both depots. Only the network firewall keeps them out (law 58
  assumes only a door appends). A gate still holds any record that reached a depot
  without a door to the same form and ceilings.
- **What a tool's values mean, and `:based-on` causality.** A value is kept as its
  text; no stored rule inspects it yet. `:based-on` is form-checked only; nothing
  is held against it (39).

## Live-read fence and read limits

Rama gives no ordering guarantee between two `foreign-proxy` pushes, so a row
written after a reader's right ended could arrive before the push saying her right
ended. `read_path/live.clj` fences every live read (held to `read_path/fence.clj`
by `read_path_pure_proof.clj`):

1. Each part keeps a **rights point** (position of the last act changing who may
   see it), and every row carries the rights point it was written under.
2. A single-turn check on the lane's task answers whether she may see now and at
   which rights point.
3. A pushed row is delivered only while she may see and its rights point is not
   later than her last check; otherwise it waits for a re-check.
4. Two shared pushes signal rights changes (part permissions and lane owners). On
   signal, she is re-checked; if she lost sight, all rows she held from that part
   are retracted. If a check fails or times out, the live read closes with a word
   rather than staying open unfenced.

Read limits (`default-numbers` in `read_path/query.clj`, overridable at `open`):

- A layer with more than `4,096` live rows or `16,000,000` characters is not kept
  live (read by pages or narrower ranges).
- Values over `65,536` characters never travel in a push, and travel in a page
  only while room remains; otherwise the answer marks `:apart` with length for a
  direct `[:place e k]` read.
- One cell keeps the `16` newest side-by-side conflicting rows (`:live-rows` gives
  the count; `[:said part]` gives all).
- A reader holding more than `256` permissions on a part, none standing, receives
  `:too-many-permissions` rather than a false `:not-shown`.
- All parts of `:base` are read on the base's single task; per-task reader copies
  of `:base` rows are not built.

## Module failure, launch, SecondRun, and backups

- **JDK 21 or later required:** Canonical double serialization (`door/text.clj`)
  uses `Double/toString`'s JDK-19+ shortest round-trip form and refuses to load on
  older JVMs where `2e23` prints differently (`check-double-text!`).
- **No event in either gate may block or wait.** If a Rama stream batch waits 5
  seconds, Rama fails it, keeps the worker, and replays it *after* later records —
  losing lane order. Acts whose base point has not yet reached the task wait in
  `$$streaming-waiting-lanes` and are drained twice a second without blocking the
  event thread (`module/waiting.clj`).
- **Worker direct memory (`ops/store-worker.yaml`):** `worker.max.direct.memory.size`
  must be passed via `--configOverrides` at launch **and** at every module update
  (`bin/store-node` enforces this). At Rama's 500 MB default, the module launches
  but subsequent updates and worker restarts hang; `worker.child.opts` cannot raise
  it.
- **Task count & proxy limits:** Task count (`32`, power of two) is fixed for the
  module's life at launch. The module sets `pstate.proxy.limit = 20000` per table
  per task (Rama default `1,000`); `read_path` stops at `18,000` across all tasks.
  A rules-edition table with a gap throws at module definition.
- **Second run (Law 4):** `softland.store.second-run/SecondRun` mirrors both depots.
  Pass `module/given` for the same task count, or `{:hop? true}` for a different
  power-of-two task count (switches lanes' gate to microbatch). Launch with
  `add-base-gate` alone until `:base` catches up, then update with `add-lanes-gate`.
- **Backups without Rama Enterprise:** Live store-only depot export/import via
  `softland/store/depots_copy.clj` (lanes first, restorable onto any task count),
  or full-node cold copy via `bin/store-node <root> backup <folder>`.

## Verification and what no check reaches

`door.clj`, `read_path.clj`, `module.clj`, `module/`, and `record/tables.clj`
require Rama; all other store namespaces are pure Clojure (enforced by the `:store`
classpath alias). Cluster gates are held to the pure step (`gates_proof.clj`), the
pure step to Lean's `proofs/Machine` (`step_conform.clj` + `step_draw.clj`), and
cluster reads to in-memory reads to direct act replay (`read_path_proof.clj`,
`read_path_pure_proof.clj`). Run cluster proofs behind
`flock /mnt/data/projects/Softland/target/cluster.lock`.

What no automated check reaches:

- Multi-machine clusters, disk loss, or network partitions (the pre-module two-node
  probe is archived at `git show archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-4/night/two-nodes.md`;
  single-node deployment rehearsal is in `proposal/waist1-machine-2026-12-15/run-5/deploy-report.md`).
- Cold-disk latency over years of accumulated data (all proof tables run warm in RAM).
- A push dropped by Rama itself under backpressure (simulated by callback injection).
- A read arriving while its lane's task migrates between workers.
- `:all-after` vs other retry modes in-process (both yielded identical rows in IPC).
- Door wait tuning constants (`softland.store.door.wait`).

## The numbers, and where each is set

| Number | Where |
|---|---|
| Ceilings on one thing: its lists, depth, sizes | `ceilings`, [door/ceilings.clj](softland/store/door/ceilings.clj) |
| Bytes of one value and of all values of an act | `text-ceilings`, [door/declaration.clj](softland/store/door/declaration.clj) |
| What one act may read; entries of a policy list | `ceilings`, [gate/seam.clj](softland/store/gate/seam.clj) |
| How much of a refused act is kept | `kept-weight`, the same file |
| Text held in an index row; rows of one cell | [record/rows.clj](softland/store/record/rows.clj) |
| What a read takes and how long it waits | `default-numbers`, [read_path/query.clj](softland/store/read_path/query.clj) |
| Permissions looked at for one reader | [gate/sight.clj](softland/store/gate/sight.clj) |
| Pushes on one table | [module.clj](softland/store/module.clj) |
| Caps, the pace of making lanes, the longest chain of lends, the door's distances | The base's policy, as acts in the base |
| A part's limit | Its lane's owners, as an act |
| Number of tasks | The launch; 32 |
