# Audit — the store's Rama module as built

Path 2, brief H, step 0 (`proofs/PATH2-BUILD-SPEC.md:256`). Written 15 December
2026, over `main` at `6c953f86`. It changes no code and holds no proposal. Each
line is a fact with its place, or says "not found".

**How to read a line.** `store/` is `src-store/softland/store/`. `docs/` is
`/mnt/data/projects/research/softland/rama-reference/docs/`. There are two files
named `walk.clj`: `store/module/walk.clj` (the Rama code) and
`store/gate/walk.clj` (the pure code). A line number alone is of the file named
before it, or of the file at the head of its column.

| Mark | What stands behind the line |
|---|---|
| (none) | read in the source named |
| [check] | an existing check says it; its sentence was read, and it was not run here |
| [ran] | run here in a plain JVM. No cluster was started |
| [derived] | follows from the lines named; nobody ran it |

The probes and their output are in
`/mnt/data/projects/research/softland/module-rama-audit-2026-12-15/`.

**Not covered.** No cluster ran, no proof ran, and no running cluster was asked
anything. The branch `fix/store-confirmed-bugs` (`e2aec3b8`, not merged) changes
`store/gate/walk.clj`, `store/gate/decision.clj`, `store/module/walk.clj` and
`store/record/`; this page is of `main` without it.

## In short

1. **Both gates are live.** The streaming gate decides every lane but the base.
   The microbatch gate decides the base.
2. **The verdict of the skill is NEEDS-REVISION.** Items 12, 13 and 14 are broken
   in part. The heaviest is 14: nothing bounds a thing before the depot, and two
   kinds of refused thing can stop a gate, by their depth and by their cost. Both
   were run in their pure part; that a gate stops is derived and was not run.
3. **Of the four needs:** "no hop" holds today. "The same tables" holds, by a
   check on the in-process cluster, with three limits. The three tables of the
   judge and the point read of a person in the base are not there.

## 1. Which gate is live

Both. `Store` adds the two in one call: `store/module.clj:83` (streaming) and
`:84` (microbatch), called at `:91`. `NOW.md` said so, and is right. Both
namespaces and `Store` load [ran].

`store/module/` holds four files and no unused gate: `streaming_gate.clj`,
`microbatch_gate.clj`, `walk.clj`, `door_reads.clj`.

| | Streaming gate, `store/module/streaming_gate.clj` | Microbatch gate, `store/module/microbatch_gate.clj` |
|---|---|---|
| Kind | stream topology, `:96` | microbatch topology, `:146` |
| Its depot | `*streaming-depot`, `:105` | `*microbatch-depot`, `:155` |
| Its tables | seven `$$streaming-*`, `:97-103` | seven `$$microbatch-*`, `:147-153` |
| Where its rows are | all on the lane's task, `:14-15` | facts, facts by value and permissions by holder on every task; the rest on the base's task, `:21-32` |
| How it decides | the shared walk, `:106-108` | the same walk, `:160-163`, then a copy to the other tasks, `:167-190` |

- The streaming gate has every lane but `:base`; the microbatch gate has `:base`
  alone. The lane's id alone says it (`store/gate/first_act.clj:30-42`). No act
  changes it: a depot fact in a made lane is refused
  (`store/gate/decision.clj:675-676`).
- A thing sent to the wrong gate is refused `:lane-belongs-to-the-other-gate`
  (`store/gate/decision.clj:287-291`, `:309`). The refusal is kept in the wrong
  gate's own tables, under that lane's name: line, thing, by-who, answer and last
  stamp [ran]. The read by act-id does not show it [check]
  (`test-store/softland/store/module_proof.clj:3253`, `:3271`).

**Where `Store` is launched.** In process, with 4 tasks:
`src-runtime/softland/runtime/main.clj:135` and
`src-server/softland/server/main.clj:124`. The deploy list of `bin/land:24-30`
does not name it. Whether a real cluster holds it now: not checked.

**Pages that say other than the code.**

| Page | It says | The code |
|---|---|---|
| `store/gate/README.md:20-22` | the gates do not drive `gate/walk.clj` and do not load against it | they do: `store/module/walk.clj:34`, `:81-123`; all 29 namespaces of the store load [ran] |
| `store/module/README.md:14-17` | six tables for each gate, two queries | seven and three: `store/module/streaming_gate.clj:97-103`, `store/module/door_reads.clj:112`, `:127`, `:132` |
| `store/record/README.md:25` | no table of the permissions by holder, no owners | both are there: `store/record/tables.clj:90-97`, `:183-184` |
| `store/README.md:218-220` | the read path calls no query of the module | it calls `lane-rights`: `store/read_path.clj:203-208` |
| `store/README.md:437-438` | the digest is taken before the declaration's check | the check runs first: `store/gate/walk.clj:148`, then `:123` |

## 2. Depots, topologies, PStates

### Depots

Two, and no other (`store/module.clj:89-90`).

| Depot | Partitioned by | Written by | Read by |
|---|---|---|---|
| `*streaming-depot` | `(hash-by :lane)`, `store/module.clj:89` | the door, ack level `:ack`, `store/door.clj:126` | the streaming gate, from the beginning, retry mode `:all-after`, `store/module/streaming_gate.clj:105` |
| `*microbatch-depot` | `(hash-by :lane)`, `store/module.clj:90` | the door, `:append-ack`, `store/door.clj:125` | the microbatch gate, from the beginning, `store/module/microbatch_gate.clj:155` |

- Any client of the cluster can append without the door
  (`store/module/streaming_gate.clj:12`).
- No topology appends to a depot (search of `src-store`: not found).
- No trimming is set (`store/module.clj:26-27`).
- The door is opened at `src-runtime/softland/runtime/main.clj:99` and
  `src-server/softland/server/main.clj:93`.

### Topologies

| Topology | Kind | Partitioners |
|---|---|---|
| `streaming-gate` | stream | none |
| `microbatch-gate` | microbatch | one, `(\|all)`, after the walk's last write, `store/module/microbatch_gate.clj:169` |
| `answer-by-act-id` | query | `\|hash` on the act-id's lane, then `\|origin`, `store/module/door_reads.clj:113`, `:125` |
| `depot-of-lane` | query | `\|hash` on the lane, then `\|origin`, `:128`, `:130` |
| `lane-rights` | query | `\|hash` on the routing id, then `\|origin`, `:133`, `:145` |

### PStates

Seven schemas, declared once for each gate, so 14 PStates. Only the owning gate
writes them: in the walk (`store/module/walk.clj:131-172`) and, for the base's
copies, at `store/module/microbatch_gate.clj:173-190`. None is declared private
(`store/README.md:378`).

| PState (both gates) | Schema in `store/record/tables.clj` | Key | Read by the gate | Read by others |
|---|---|---|---|---|
| `answers` | `:45` | lane, act's uuid | yes, `store/module/walk.clj:99` | `answer-by-act-id`, `store/module/door_reads.clj:121`, `:123` |
| `facts` | `:62` | lane, entity, key | yes, `store/module/walk.clj:102` | all three queries, `store/module/door_reads.clj:74`, `:100`, `:103`; the read path, `store/read_path.clj:913-914` |
| `facts-by-value` | `:83` | lane, key, mark's stamp, value's digest, entity | never | the read path, `store/read_path.clj:915-916` |
| `permissions-by-holder` | `:97` | lane, holder, permission | a count of one run, `store/module/walk.clj:107-111` | `lane-rights`, `store/module/door_reads.clj:76-78`; the read path, `store/read_path.clj:917-918` |
| `line` | `:109` | lane, stamp | never | the read path, `store/read_path.clj:919-920` |
| `things` | `:130` | lane, stamp | never | the read path, `store/read_path.clj:921-922` |
| `task`: last stamp, owners, by who, strays | `:182-186` | field, then lane or word | last stamp and owners, `store/module/walk.clj:105`, `:114` | the read path reads last stamp and by who, `store/read_path.clj:923-924`; strays by no code, an operator's select only, `store/module.clj:18-21` |

**Where a row is.** A row is on the task where its gate writes it, and not by a
hash of its whole key (`store/record/tables.clj:15-23`). On every task of the
base: `facts`, `facts-by-value`, `permissions-by-holder`
(`store/module/walk.clj:60-70`). Every other row is on its lane's task.

## 3. The `rama-pitfalls` items

| # | Item | State |
|---|---|---|
| 1 | Event boundaries and hop retry | holds |
| 2 | Side effects under retry | holds: there are none |
| 3 | Ownership of PStates and modules | holds |
| 4 | Back-arrow | holds |
| 5 | Ids made in a topology | holds |
| 6 | Ack and read after write | holds |
| 7 | Stream or microbatch | holds; one failure case was never reached |
| 8 | Path of a reactive query | holds |
| 9 | Subindexing and bounds | holds; one set has no cap |
| 10 | Hash and locality | holds |
| 11 | TaskGlobal | not applicable |
| 12 | Policy placement | **broken** before the depot; holds after it |
| 13 | Lifecycle and repeats | holds; **broken** on one point, a conflict leaves no word |
| 14 | Untrusted and poison records | **broken** on depth, on cost, on the sender and on secrets; the rest holds |
| 15 | Runtime probe and tests | the load holds [ran]; the proofs exist and were not run here |

### 1. Event boundaries — holds

- **Streaming.** One event: the source, the walk, nothing after it
  (`store/module/streaming_gate.clj:104-108`). The walk has no partitioner, yield
  or append (`store/module/walk.clj:72-175`). So all rows of one decision become
  visible together (`docs/23-acid-semantics.md:41`, `:52`).
- **Microbatch.** Two events: the walk on the base's task
  (`store/module/microbatch_gate.clj:158-163`), then the copies after `(|all)`
  (`:169-190`). The answer and the copies are not visible at one moment on two
  tasks (`:86-96`; `store/README.md:388`).
- **Retry across the hop.** A failed batch is reset on every task and run again
  over the same records (`docs/12-microbatch-topologies.md:116`, `:126`). No row
  of a failed attempt stayed [check] (`test-store/softland/store/module_proof.clj:4399`).
- **Queries.** Each reads on one task, between one `|hash` and `|origin`
  (`store/module/door_reads.clj:112-145`).

### 2. Side effects — holds

Not found in `src-store`: a depot append from a topology, `completable-future>`,
a call out, a process.

### 3. Ownership — holds

- Each PState is declared by one topology (section 2). No other topology writes it.
- The module requires only the store's own namespaces (`store/module.clj:53-56`).
  It declares no mirror (search: not found).

### 4. Back-arrow — holds

- The door only appends and queries (`store/door.clj:2-5`). The read path writes
  nothing (`store/read_path.clj:24-26`).
- The read path's one memory holds open pushes, and no truth
  (`store/read_path.clj:28-39`).
- The programs behind the door and the read path were not read for this item.

### 5. Ids — holds

- No clock and no random source in `store/module/`, `store/gate/` or
  `store/record/` (search: not found).
- The door makes the uuid before the append (`store/door.clj:256`, `:273`, `:285`).
- A stamp is the lane's last stamp plus one (`store/gate/stamp.clj:28-35`).

### 6. Ack — holds

- The levels are in section 2. The streaming ack comes after the rows are
  visible, and no row of that act is written later
  (`store/module/streaming_gate.clj:31-35`).
- `send-act` gives the ack as a signal and never as the answer
  (`store/door.clj:299-301`; `store/door/words.clj:116-127`). The runtime reads
  the answer after it (`src-runtime/softland/runtime/seam.clj:640`, `:646`).
- The stream throttle is at Rama's default: the module sets only
  `pstate.proxy.limit` (`store/module.clj:82`). At the limit an `:ack` append
  throws though it went through (`docs/11-stream-topologies.md:297`). The door
  then says `:append-cleanly`, "does not know" (`store/door/words.clj:49-52`).

### 7. Stream or microbatch — holds

- Streaming runs a record at least once. A second run finds the answer and writes
  nothing (`store/gate/walk.clj:231-235`).
- Never reached by a run: a stream batch that fails with no restart of its
  worker. Two acts of a lane could then be decided out of the depot's order
  (`src-store/OPEN-QUESTIONS-rama.md:372-412`).
- The order in which a microbatch runs one partition's records was seen, and no
  page of Rama that was read promises it (`src-store/OPEN-QUESTIONS-rama.md:414-444`).

### 8. Reactive queries — holds

- One function makes every path (`store/read_path.clj:164-194`). Each live path is
  one key or one bounded run, and never a whole table.
- Pushes are closed at leave, at an error and when they come too late
  (`store/read_path.clj:210-213`, `:413-423`, `:537-545`). An end by Rama ends the
  read (`:868`, `:880-882`).
- A caller that never leaves keeps its pushes; `open-count` shows it (`:1203-1208`).
- Open beside this item: the pushes of facts and of rights are apart, so a live
  reader can be told a fact written after her permission ended
  (`src/proposal/OPEN-FOR-SID.md:60`).

### 9. Subindexing and bounds — holds

- Five tables and the permissions by holder are top-level maps, so each key is its
  own entry (`store/record/tables.clj:40-42`).
- In `task`, last stamp, owners, by who and each set of strays are subindexed. The
  outer map of strays has four fixed words (`store/record/tables.clj:182-186`;
  `store/door/declaration.clj:448-455`).
- One holder has at most 32 keys in a lane (`store/record/rows.clj:504-522`;
  `store/gate/decision.clj:764-788`).
- No cap and no removal: the strays, one digest for each different stray
  (`store/record/tables.clj:169-175`); and the rows by value of an earlier mark
  (`store/README.md:370`). `answers`, `line`, `things` and by who grow with each
  decision.
- One position has no inner schema: `things`, `{String IPersistentMap}`
  (`store/record/tables.clj:130`). One thing is one value of up to 32 MiB
  (`store/gate/decision.clj:1028-1069`).

### 10. Hash and locality — holds

- The extractor is the keyword `:lane` (`store/module.clj:89-90`). The lane is the
  unit whose order and state matter.
- A thing with no lane gives nil, so all such things go to one partition. They are
  strays (`store/module.clj:40-45`; `store/door/declaration.clj:736-739`).
- One lane is one task. Every act of the base is decided on one task
  (`store/module/microbatch_gate.clj:16-19`).

### 11. TaskGlobal — not applicable

`declare-object` and `TaskGlobal`: not found in `src-store`.

### 12. Policy placement

- **Broken: guards before the append.** The door checks no form, size, count or
  depth, and nothing paces a sender (`store/door.clj:7-16`, `:371-376`). The
  runtime bounds a frame at 29,884,416 bytes
  (`src-wire/softland/wire/words.clj:47`;
  `src-runtime/softland/runtime/jetty.clj:108`). Its pacing of acts is not built
  (`src-runtime/softland/runtime/seam.clj:619-622`).
- **Holds: decisions inside Rama.** Standing, places and limits are decided in the
  walk from the gate's own rows (`store/gate/walk.clj:143-199`).
- **Holds: refusals are kept.** Each has an answer and a line row
  (`store/gate/decision.clj:1020-1024`, `:1141-1149`).
- **Two cases leave less.** A stray leaves its digest under a word and no answer
  (`store/gate/walk.clj:207-209`). A second, different thing under a used act-id
  leaves nothing (`:233-234`).

### 13. Lifecycle and repeats

- **Holds: no unguarded write.** Every write stands behind the read of the answer
  (`store/gate/walk.clj:231-235`).
- **Holds: ends are final.** An ended or used permission is not ended again
  (`store/gate/decision.clj:638-639`), and its id takes no other (`:671-673`)
  [check] (`test-store/softland/store/module_proof.clj:2231-2232`).
- **Holds: the same thing again** writes nothing and reads the first answer [check]
  (`test-store/softland/store/module_proof.clj:1444-1448`).
- **Broken as the item words it: a different thing under a used act-id** is not
  refused with a word. The gate does not compare the digests: it gives
  `{:repeat true, :writes []}` [ran]. Nothing is overwritten. The sender learns it
  as `:not-mine`, when she compares digests (`store/door/words.clj:105-106`).
- Cursors of the module's own: not found.

### 14. Untrusted and poison records

**Broken: depth.** A refused thing can be one that Rama cannot write.

- A value more than 256 collections deep is refused `:malformed`
  (`store/act.clj:36-60`). The gate still keeps the thing: that test is of weight
  alone, and not of depth (`store/gate/decision.clj:1144-1148`).
- A thing with a value 600 sets deep was refused and kept. Rama's serializer
  (Nippy) then overflowed a stack of 1 MiB when it wrote that thing, with the
  compilers and with the interpreter alone. With the interpreter alone, 500 sets
  was enough, and the same stack read that thing whole. With the compilers, the
  read failed too, from 450 sets on [ran].
- Rama writes a kept thing on the task's thread, and that stack is 1 MiB unless
  `-Xss` says otherwise (`store/act.clj:44-56`; not tested here). The worker
  options of this repository name none (`ops/worker-overrides.yaml:3`).
- The proofs and the runtime's in-process cluster run with `-Xss16m`
  (`deps.edn:44`, `:110`), so no run in process meets it.
- At 500 sets the value is 1,501 bytes of EDN, and the door's digest takes it [ran].
- On a worker: the write throws, the worker restarts, and the record is tried
  again, each time [derived], from `store/module/microbatch_gate.clj:72-80`.
- Named before in part. The proofs' page says that a thing too deep for a task to
  read was not reached (`test-store/softland/store/README.md:317`). An overnight
  page says that the serializer overflows past about 449 collections
  (`proofs/gemini/waist-overnight/01a-attack-waist1.md:154`, untracked). That the
  gate keeps a *refused* thing of that depth: not found in `src-store/`,
  `test-store/`, `src/proposal/` or `proofs/`.

**Broken: cost.** One thing can hold a task for longer than a batch may take.

- One act of 800 decimals, each a 1 and 10,000 zeros, took the pure walk 32 s on
  this machine. Its sender had no standing, and it was refused. It is 8.0 MB as
  EDN, inside the runtime's frame [ran].
- The form is checked and the digest taken before the sender's standing
  (`store/gate/walk.clj:118-133`, `:148-157`).
- A microbatch phase that runs past its timeout fails, and the batch starts again
  (`docs/12-microbatch-topologies.md:158`). About 30 s was seen with no setting
  (`src-store/OPEN-QUESTIONS-rama.md:306-307`).
- So such an act for the base could fail each attempt of its batch, and the base
  would stand still [derived].
- Known before: 47 s and 48 s for one larger act (`src-store/README.md:2253-2257`).
  The unmerged `e2aec3b8` changes how a decimal's zeros are taken off.

**Broken as the item words it: the sender.** No gate checks who sent a thing, and
any sender can name `:system` (`store/README.md:257-264`, `:279-296`). That page
cites Sid's go of 19 November for it.

**Broken as the item words it: secrets.** A refused thing is kept as it arrived:
in its depot, and again in `things`, up to 256 KiB, or up to 32 MiB from a sender
with standing (`store/gate/decision.clj:1094-1110`). A stray keeps its digest alone
in the tables.

**Holds.**

- A thing for an unknown lane or permission is refused and writes no fact
  (`store/gate/decision.clj:296-300`, `:312`). It does write a line, a thing, a
  by-who row, an answer and a last stamp under the lane that nobody made. That
  lane's making act then gets stamp 1 and not 0 [ran].
- The tests for a stray and for the form catch every throw
  (`store/door/declaration.clj:741`, `:864`); so do the digest and the weight
  (`store/door/digest.clj:81`, `:188`).
- No case folding in `src-store` (search: not found). The door turns away half of a
  surrogate pair (`store/door.clj:23-28`); a client that goes round the door gets
  `?` in its place.

### 15. Runtime probe and tests

- **Load: holds.** All 29 namespaces of the store load in one JVM [ran].
- **Public paths.** `door_proof.clj` and `read_path_proof.clj` go through the
  door's and the read path's own calls. `module_proof.clj` plays the door by hand
  (`test-store/softland/store/README.md:10-13`).
- **The skill's cases, in `test-store/softland/store/module_proof.clj`** [check]:
  refusals `:1397`; one act-id twice, the same and another thing `:1444-1453`;
  after an end `:2231`; an unknown id `:1558`; past a cap `:4894`.
- **Checks shown to fail.** The run-again proof failed on the store of 13 October,
  in 3,064 rows (`src-store/README.md:907-908`). The check of the stamps shows that
  it can fail (`test-store/softland/store/module_proof.clj:3977`, `:4103`). A red
  case for every named rule: not found.
- **Held by reading the source, not by a run:** the copy passes over the deciding
  task, a refusal is copied nowhere, the retry mode
  (`test-store/softland/store/README.md:319-324`).
- **Not reached by any proof:** the two broken points of item 14, the failure case
  of item 7, and a module with more than one replica.

### The verdict block

```
RAMA-PITFALLS VERDICT for softland.store.module/Store, main at 6c953f86

  1. EVENT BOUNDARY & HOP RETRY : PASS — one event; the one hop is inside a microbatch
  2. SIDE-EFFECT RETRY TRACE    : PASS — none found
  3. PSTATE & MODULE OWNERSHIP  : PASS — 7 + 7 PStates, one owner each
  4. BACK-ARROW CHECK           : PASS — door appends, read path reads
  5. RETRY IDEMPOTENCE OF IDs   : PASS — no clock, no random source
  6. ACK & READ-AFTER-WRITE     : PASS — an ack is never given as the answer
  7. STREAM vs MICROBATCH       : PASS — a repeat finds its answer
  8. PROXYSTATE PATH SHAPE      : PASS — one function makes every path
  9. SUBINDEXING & BOUNDS       : PASS — the strays have no cap
 10. HASH DETERMINISM & LOCALITY: PASS — by the lane
 11. TASKGLOBAL HANDOFF         : N/A  — none found
 12. POLICY & DURABLE OUTCOMES  : FAIL — no bound and no pacing before the depot
 13. LIFECYCLE & DUPLICATE IDs  : FAIL — a conflict under a used act-id gets no word
 14. UNTRUSTED OBS & POISON REC : FAIL — depth, cost, sender, secrets
 15. RUNTIME PROBE & TEST BAR   : PASS for the load; the proofs were not run here

OVERALL: NEEDS-REVISION
```

Brief H asks for `READY-TO-CODE` (`proofs/PATH2-BUILD-SPEC.md:257`). That is asked
of the module that H builds, and this is the one it starts from.

## 4. The four needs of `proofs/MACHINE.md`

Each table says what the need names, what stands today, and the gap between them.

### 4.1 Started, ended and reached, kept as tables — not there

No table has one of these three jobs. The need is `proofs/MACHINE.md:50-61`.

| The need | Today | The gap |
|---|---|---|
| **started**: every item, in order, only growing | A permission is one row of `facts`, at its id. A change and an end write over that row (`store/module/walk.clj:132-133`) | The row holds the last write and not the start. After an end it no longer says what the permission was lent from (`store/gate/chain.clj:29-32`) |
| id, holder, payload, the id it came from, whether it hangs | `:holder`, `:allows`, `:covers`, `:given-by`, `:under`, `:lent-from` (`store/door/declaration.clj:363-370`) | There for permissions alone |
| the kinds of `proofs/MACHINE.md:192-207` | plain facts, and six store keys, a permission's among them (`store/door/declaration.clj:252-287`) | Voice, challenge, "I am here", owner state, close, stored rule, hold on bytes, a person's key, vault entry: not found |
| an ownership as an item | a permission with `:owner true` (`store/gate/decision.clj:423-430`) | No item of its own |
| **ended**: a set of ids, only growing | A row with no value at the permission's place (`store/record/rows.clj:259-263`) | No such set. The owners and the permissions by holder list what has *not* ended, and shrink (`store/module/walk.clj:141-151`) |
| **reached**: a stamp for each part, of base point and rules edition | One last stamp for each lane, a count (`store/record/tables.clj:182`) | No part, no base point and no rules edition: not found in `src-store` |
| only a taken act moves it (`proofs/LAWS.md:56-59`) | a refused act raises the last stamp too (`store/gate/stamp.clj:5-6`) | The count cannot stand in for it |
| the stamp on the act (`proofs/LAWS.md:50-53`) | the door adds the act-id and the time (`store/door/additions.clj:57`) | Two of the four things are there |

What holds the present form, and so would change with it:

- the act's six parts and a fact's four (`store/act.clj:83-100`);
- the place key of lane, entity and key, with no part (`store/record/rows.clj:53-57`);
- the seven schemas (`store/record/tables.clj:39-186`);
- the five reads and ten writes that the walk knows
  (`store/module/walk.clj:97-117`, `:131-172`), and the three that are copied (`:60-70`);
- the same names in the in-memory record (`store/record/in_memory.clj:27-62`);
- the run-again proof's list of tables and its kept fixture
  (`test-store/softland/store/run_again_proof.clj:315-317`).

The line and the things already hold every decision by its stamp, taken and
refused (`store/record/tables.clj:99-130`). They are by act and not by item, and no
gate reads them.

### 4.2 One judge per lane, with no hop inside it — holds

- Each lane has one deciding gate, by its id (`store/gate/first_act.clj:30-42`), on
  one task, the lane's (`store/module.clj:34-38`).
- From the first read to the last write there is no partitioner, yield or append
  (`store/module/walk.clj:72-175`). The base's one hop comes after the last write
  (`store/module/microbatch_gate.clj:165-169`).
- For this need alone, nothing in the module would change.

Two facts beside it:

- The wrong gate keeps rows under a lane that is not its own (section 1). So a lane
  can have a last stamp in both records.
- The judge of `proofs/MACHINE.md:81-100` also reads the base's policy. The
  streaming gate reads nothing of the base today: it hands the walk its own tables
  alone (`store/module/streaming_gate.clj:106-108`), and a check holds that it names
  no other [check] (`test-store/softland/store/module_proof.clj:4001`). The base's
  facts are on every task, so that read needs no hop. Rama lets a topology read a
  table that it does not own, and shows it only what is committed
  (`docs/23-acid-semantics.md:17-19`, `:102`).

### 4.3 A point read of one person's standing and keys in the base — not there

| The need | Today | The gap |
|---|---|---|
| a person's sign-in standing in the base | in another module, `Auth` (`src-auth/softland/auth/module.clj:544-558`) | No fact or store key of the base for it: not found. The store has no mirror of `Auth` |
| a person's keys in the base | — | Not found in `src-store` or `src-auth` |
| a point read with no hop | a fact of the base is one seek on any task; a query does it (`store/module/door_reads.clj:99-100`) | No gate does it for another lane (4.2) |
| for fixed-path acts only | — | No kind of act is marked so: not found. The walk picks its reads by the act's permission and facts (`store/gate/decision.clj:171-199`, `:461-505`) |
| as the base holds them *at the act's base point* (`proofs/LAWS.md:41-44`) | `facts` holds the present row alone (`src-store/MODEL.md:256-260`) | No table answers for an earlier point. The base's past is in its line and things, on the base's task alone |

Two facts beside it:

- What a person holds in the base is a run of up to 32 keys, and not one row
  (`store/record/rows.clj:485-490`, `:504-522`). It is on every task.
- The base is copied whole to every task, and nothing in the code tells one part of
  it from another (`store/module/walk.clj:60-70`). `proofs/LAWS.md:290` says that
  the copy becomes the policy part only.

### 4.4 A second run over the depots gives the same tables — holds, with limits

**What gives it.** A decision is made of the thing and of the gate's own rows, in
the order of the lane's partition (`store/README.md:1245-1254`). A second module
with mirrors of the two depots calls the same `add-gates-and-reads`
(`store/module.clj:72-85`).

**What was shown** [check], on the in-process cluster, with all seven tables of
both gates (`test-store/softland/store/run_again_proof.clj:315-317`):

- a second module over mirrors, with 4 tasks: no row differs (`:2531`, `:2643-2653`);
- the kept acts fed to a fresh store with 4 tasks and to one with 8 (`:2825`, `:2829`);
- after a throw in each gate and after a stall (`:3268`).

**The limits today.**

1. A module over mirrors needs the same number of tasks
   (`store/module/microbatch_gate.clj:124-130`;
   `src-store/OPEN-QUESTIONS-rama.md:475-512`).
2. The failure case of item 7 was never reached. If it happens, the two runs can
   differ for the acts that were in flight (`store/README.md:521-531`).
3. The code knows one version of the rules (`store/act.clj:32-34`;
   `store/README.md:1267-1274`). A second run under changed code decides old acts by
   the new rules.

**What the other needs meet here.**

- The rule that carries this today: "a gate can read nothing whose order no depot
  holds", so no gate reads a table of the other (`src-store/README.md:913-916`).
- The two depots have no order between them (`src-store/README.md:955-958`).
- A streaming lane's judge that reads the base (4.2, 4.3) would read a table that
  another topology fills in its own time. No part of an act and no row says which
  state of the base an act was judged by (4.1).
- So with such a read added and nothing else, a second run could meet another state
  of the base [derived].
