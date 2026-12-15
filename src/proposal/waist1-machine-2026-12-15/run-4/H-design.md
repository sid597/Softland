# Brief H's design: the store's module on Rama

Written 15 December 2026 by the store track's third session (S3 of run 4).
For Sid to approve before brief H is built (run 5). Every line is a
session's. Nothing here is built; the four probes of section 10 were run.

The authority is `proofs/LAWS.md` at its fifth pass. The stored forms are
`R4/shapes.md` (S1). `R2`, `R3` and `R4` are
`src/proposal/waist1-machine-2026-12-15/run-2`, `run-3` and `run-4`. The
probes are on the branch `path2/module-probes`, under
`src/proposal/path2-module-probes-2026-12-15/`; their logs are in
`/mnt/data/projects/research/softland/path2-module/logs/`.

Three words of this page, each with its example:

- **the copy**: what one task holds of the base, for a gate to read.
  Example: on task 5, "the cap on an act's bytes is 18 MiB from base point
  4100 on".
- **whole up to p**: a task's copy holds every change of the base up to
  base point p. Example: task 5 is whole up to 4812, and task 9 up to 4811
  for a few milliseconds more.
- **the seam**: the one call between the topology and the judge. Example:
  the topology hands over an act and what it read, and gets back "taken"
  and what to write.

---

## At the top

**In short.**

- The `rama-pitfalls` verdict on this design is READY-TO-CODE, on law 58
  (section 11 says what that condition is).
- The number of tasks I recommend is 32.
- Two questions are yours: the number, and when the readers' copy of the
  base is built.
- What changes from the module as built: the lanes' gate reads the base,
  as of the point the door stamped; the judge sits behind one seam, with
  every shipped rules edition kept; the tables hold the judge's keys in
  two shapes, and the topology names none of them.

### The questions that are yours

**1. The number of tasks.** What is asked: one number, a power of two. Why
you: Rama cannot change it after launch (answer 9; section L of the laws).
It caps the threads the store can ever use in this module, and every task
holds a copy of the base's policy and of each person's record.

- What was measured is in `R4/builds/H-tasks.md`, with what Rama says.
- The roads: 32 or 64. 16 was measured too.
- My position: **32**. At the deploy's two threads it is 16 tasks a
  thread, which Rama calls reasonable; 64 starts at the most Rama
  recommends. Measured in process on this machine: with 32 tasks a change
  of the base reaches a task in 0.6 to 0.75 s, and with 64 in 0.7 to 1.0 s
  at the median and 1.3 to 2 s for one change in ten. You said of the base
  that a second is fine (11 and 12 October, entry 8): 32 keeps it, 64 does
  not. Memory at rest, the start and the copy all double at 64, and an
  append to the base's depot waited 195 ms for its ack where it waited
  8 ms.
- When 64 wins: if the store is to need more than 32 task threads before a
  second run into a larger module is acceptable. 32 threads is more than
  two machines like this one have cores.
- When 16 wins: if the base's delay matters more than room. 16 halves it
  and caps the store at 16 threads.
- It is less of a one-way door than it reads. The store's own second run
  (law 4) is Rama's road to another number: a new module over the same
  depots, with the store closed to writes while it is cut over. Section
  4.4 says what of that was run and what was not.

**2. Readers of the base: the copy of its rows on every task.** What is
asked: whether the first build keeps your ruling of 13 October, entry 4,
for readers. Why you: it is your decision, and this design would build it
later than the rest.

- Then: every row of the base was copied to every task, for two readers at
  once: the gates, and everyone who reads the base ("everyone reads the
  base", a session's reason that you were shown).
- Since: answer 11 made the gate's copy the policy and each person's
  record, by base point. It says nothing of readers.
- Road A: the first build copies only what a gate reads (section 2.3). A
  read of the base's parts goes to the base's task, as a read of any lane
  goes to its lane's task. The readers' copy is added when reads of the
  base are measured to need it. It is an index that no verdict reads, so
  adding it changes no stored form and needs no second run of the lanes.
- Road B: the first build also copies the rows of the base's parts and the
  rights on them to every task, as today.
- My position: **A**. Until many people read the base, one task serves
  them. B stores the base N times and makes each write to it N writes
  from day one, for a load that is not there yet.
- What A costs: every live read of the base's parts is a push on one
  table on one task, under Rama's bound for that (20,000 as the module
  sets it), and every read of them runs on one thread. That is the reason
  a session gave you for B on 13 October.
- When B wins: when live reads of the base come near that bound, or its
  task's thread is held by reads. That is not so today: no person has
  been kept yet.

### Two things this page does not ask, and that you can stop

- **How the base's first owner enters the base's line** is S1's question
  to you (finding F1 of `R4/shapes.md`), not this page's. This design is
  written for its road (b): she sends two acts, her key and then her seat.
  The rule is the judge's, not the topology's, so either road builds on
  this page.
- **A new rules edition starts to apply when the code that holds it is
  deployed.** The door stamps the newest edition that the lane's own task
  runs (section 3.4). Holding an edition back is not something the base's
  owners can do yet; what is missing is one piece of the policy.

### What the design chooses for someone who uses Softland

Each line: the choice, its default, and where it lives.

| Choice | Default | Where it lives |
|---|---|---|
| Which gate judges a lane (its speed) | the base: the base's gate, a microbatch topology; every other lane: the lanes' gate, a stream topology (7 Oct, entry 4) | code only: one function of the lane's id. A fact someone can set is not built (section L: "how a lane changes its speed"); section 1 says what such a fact has to satisfy |
| The numbers under the code's ceilings (the longest chain of lends, the rule slots of a part, a holder's permissions in a part, the pace of making lanes, the door's distances) | section 7 | a piece of the base's policy, changed by T or by its hand (laws 9, 22). The ceiling above each is code |
| A lane's limits | none | a fact in the lane, set by any one owner, under the base's cap (law 50) |
| What a limit counts | items started (K218) | code, until it is data (section L) |
| Which row of a cell a read shows as newest | the line's order (K226) | code in the read path, a default (law 39) |
| Whether a write with `:replaces` is refused as stale | refused unless it names the latest row of its cell | code, until stored rules run (law 39) |
| When a new rules edition applies | at deploy | code (above) |
| How many voices one act can count | as many ids as one act may name (brief A's ceiling on `:stands-on`) | code. It bounds how many owners a lane's T can need: a row for the ledger (section 9) |

Nothing else in the module is a choice of theirs: the rest is the floor
(what holds when a fact is wrong) or Rama's.

### The strongest case against this design

**The base point is a clock that the door carries between two topologies
that have no order between them.** The lanes' gate cannot wait (in a Rama
stream topology "there is no mechanism to pause, deprioritize, or pace an
event tree": the `rama` skill, `stream.md`), so it is correct only
while no act carries a point that its task does not hold yet. Three things
keep that true: the door reads on the lane's own task, the copy only
grows, and a second run starts the base's gate first. When one of them
fails, the only safe answer is to fail the record, and in Rama that is a
throw that starts the worker again: every lane on that worker stops for
seconds. A record that no door stamped, with a point that never comes,
stops its task until someone acts (section 5.3). The laws assume that only
a door appends (law 58); this design rests on that assumption for the
store staying live, not only for it being right.

A design with no such clock exists: the base's changes enter each lane's
own depot partition as records, so the depot holds the order and nothing
is stamped. It needs a gate that appends to a depot, which your rulings of
13 October removed, and it makes a base change N appends. I did not take
it. I name it because it is what removes the guard, not what softens it.

**Second: law 6 is held by a check, not by a proof.** Every shipped rules
edition stays in the code and is picked by the act's stamp, but the
editions share pure code. A change to that code can change an old
edition's answer on an input that no kept fixture holds. Section 3.4 says
what is held and how it fails.

---

## 1. The depots, the gates and the tasks

**The design.**

```
depots       *streaming-depot    (hash-by :lane)   the record of R4/shapes.md §7
             *microbatch-depot   (hash-by :lane)   the same record
topologies   the lanes' gate     stream, from the beginning, retry "all after"
             the base's gate     microbatch
             queries             the door's read; the answer by act id; the reads of section 8
tables       each gate: ids, line, things, entries, runs, index   (section 2)
             the base's gate also: the copy, on every task
partitioners the lanes' gate: none
             the base's gate: one |all, after its last write
tasks        one number, yours (question 1)
outside      doors; readers; later: workers for intents, the core's runner
```

- **Two depots and two gates** are your rulings (7 Oct, entry 1; 13 Oct,
  entries 3 and 5; answer 10). Every act is placed by its lane, the base
  too, so a lane is one line on one task.
- **Which gate a lane has** is said by one function of the lane's id: the
  base's id is one id of the code (S1, F1), and it alone goes to the
  microbatch depot. Two jobs that are one today are kept apart in the
  code: "this lane is judged by the microbatch topology" and "this lane is
  the base, so its changes are copied to every task". The copy is keyed on
  the second.
- **A lane that chooses its speed** (7 Oct, entries 3 and 4; 28 Nov,
  entry 3) is not built. One thing it has to satisfy came out of this
  design: both gates must be able to tell which of them a lane belongs to
  without reading each other, or the same making act sent to both depots
  makes the lane twice. So what says a lane's gate is either in the lane's
  id or in the copy of the base, by base point. A row for the ledger.
- **The lanes' gate holds no partitioner, no yield and no append**, as
  today (`src-store/softland/store/module/walk.clj`). So a verdict and
  every row it causes are one event on one task.
- **The base's gate** is the same walk on the base's task, then one `|all`
  after its last write, inside a microbatch: a failed attempt is reset on
  every task and run again, so no retry can skip the copy.

**Grounds.** Laws 2, 3 and 4; the single-task rule of
`R2/reconcile-report.md` §2; Rama's rule that an event is the code between
two partitioners (`docs/23-acid-semantics.md:41`).

**Checked.** The audit's reading of the module as built
(`audit-module-rama.md` §§1, 2, 4.2) against the branch
`fix/store-confirmed-bugs`: the walk, the two gates and the three queries
are as it says. **Assumed:** open questions 11 and 12 (section 10).

## 2. The tables

All of these are rebuilt by a second run (law 4). None is a form kept for
good.

### 2.1 Two shapes, and what one read costs

Rama gives two reads that cost one seek on disk, and the design uses only
these:

- **an entry**: one key, one value. Read: one seek.
- **a run**: one key, and under it entries in the order of a number (a
  position, or a base point), each stored by itself (a subindexed map).
  Reads: the entry at a number; the entry at the greatest number not above
  a number; the first or last n entries. Each is one seek and at most n
  steps.

Probe 1 measured the second read of a run inside the gate's event: a
median of 9 to 15 microseconds, the same for a run of 125 entries, of
2,500 and of 40,000 (2,000 reads of each, every one the right entry). The
data was in memory, so this shows that the read does not walk the run, and
not what a cold disk costs.

No read of a gate takes a whole run. Every read of several entries names
how many, and the number is under a ceiling of the code (section 7).

### 2.2 The tables of a gate

Each gate declares its own six, and only it writes them.

| Table | Shape | Key | Value | Who reads |
|---|---|---|---|---|
| **ids** | entries | lane, act id | law 54's digest; the verdict and its word; the position in the line; the place; the point judged at | the gate, before anything is judged; the door, for the answer |
| **line** | a run for each lane | lane → position | one row for each arrival: act id, verdict and word, place, point judged at, door's time, sender, the person it is counted to (law 43), weight | the read path. No gate |
| **things** | a run for each lane | lane → position | the act as it arrived: a taken act whole (8 Dec), a refused act up to a bound. Nothing for a thing that fails the form or a ceiling | the read path. No gate |
| **entries** | entries | lane, the judge's key | the judge's value | the gate, through the seam; the queries |
| **runs** | runs | lane, the judge's key → number | the judge's value | the same |
| **index** | runs | lane, part, the index's key → number | what a read needs | the read path. No gate (law 14) |

- **ids, line and things are the record.** The topology's fixed steps
  write them, the same for every rules edition.
- **entries and runs hold what the judge reads.** The topology does not
  know which keys they hold: the judge names them (section 3). Today's
  keys are in 2.4.
- **Why two tables for all of the judge's keys, and not a table for
  each.** A table is a store on disk on every task (Rama keeps a table
  with a top-level map in RocksDB: `docs/15-pstates.md:1217`). Probe 4: at
  rest, with nothing written, a module of 32 tasks took 0.7 GiB of the
  process's memory with 13 tables and 1.9 GiB with 46, about 1 MiB for
  each table on each task, and its launch took 5 s and 12 s. So the
  count of tables is kept small, and a table is its own only where its
  life differs: `things` holds large values that are seldom read; `index`
  may fail or be rebuilt without touching a verdict (law 14); the record
  is the same under every edition.
- **What that costs.** Rama checks no type inside `entries` and `runs`,
  and its tools that work on one table (a migration, a count, a limit on
  pushes) see all of the judge's keys as one. The store's own road for a
  change of form is the second run. A wrong key reads nothing and does
  not fail: the proofs have to hold each key's read and write together.

### 2.3 Each task's copy of the base

One more table, **the copy**, written by the base's gate on every task and
read by the lanes' gate, the base's gate never. It is a table of runs by
base point.

| Key | Entry at base point p | Law |
|---|---|---|
| `point` | p → the position in the base's line of the act that made p, and its door's time | 5, 7, 58 |
| a piece of the policy, by its name | p → its value from p on | 9, 22, 44, 49, 50, 55, 58 |
| a person, and one item of her record (a sign-in standing, a key, a right to make lanes), by the item's id | p → the item, or "gone" | 3, 16, 30, 32, 55, 56 |
| an agent, by its id | p → the person whose agent it is, or "gone" | 3, 60 |

- **A base point** counts the base's taken acts that changed its policy or
  a person's record (law 7; Q11, row 2). Such an act makes the next point
  and writes its changes at that point on every task. Any other act of the
  base makes no point and copies nothing.
- **How far a task's copy is whole** is the last entry of its run `point`.
  It needs no table of its own. A batch of the base's gate becomes visible
  on a task at once, so a reader there sees the end of a batch and no
  point inside one. Probe 1: in 183 events of the lanes' gate while the
  base's gate wrote 400 points, and in 570 more around a batch that failed
  once after 462 of its copies were written, the copy never moved inside
  an event, was whole up to the point read every time, and no event saw a
  point from inside a batch or from the failed attempt.
- **A read as of p** is the entry at the greatest point not above p: one
  seek.
- **The copy holds items, not what follows from them.** Whether an agent's
  lend in the base still stands at p is read as in a lane: the item is
  there, it is not gone, and nothing it is lent from is gone, each as of
  p. So an end high in a chain of lends is one entry on each task,
  whatever hangs below it. The lanes' gate pays for it: a draft act costs
  up to twice the longest chain in reads of the copy.
- **Hands and leaves are not copied.** A hand of a piece of the policy and
  the owners' leave for a new first key are read only by acts in the base,
  which read the base's own tables. `R4/shapes.md` §8 lists them in the
  copy; this page leaves them out, for that reason.
- **Size.** An entry is about 100 to 300 bytes. A person with one sign-in
  standing, two keys and one agent is five entries: about 1 KB on each
  task. One million people on 32 tasks is about 32 GB on disk in all, one
  GB a task. This is reasoned, not measured: section L's "unverified" line
  on the size of the copy stays open until people exist. Probe 4 measured
  what a change costs in time: it reaches a task in about 20 ms for each
  task of the module at 2 threads (0.1 s with 4 tasks, 0.3 to 0.4 s with
  16, 0.6 to 0.75 s with 32), because a microbatch topology goes round
  every task. The tasks get it together: from the first that had written
  its copy to the last was under 1 ms at the median.

### 2.4 What the judge reads today

The keys of `entries` and `runs`, as the Lean's tables have them
(`proofs/Fusion/Tables.lean`, `LaneKey`) with what `R3/fusion-mend.md`
adds. The third edition of the core will change this list; that is what
the seam is for.

Held against `R4/mend-report.md` as it stood at 20:27 on 15 December (the
third edition's mend, before its read and its freeze): an item's id is
made by the gate from the act's id and the item's index; an agent's id
holds its person; the clock reads each taken act on the fixed path with
its kind; the policy's makers hold each standing lend of a right to make
lanes, with the person at its root. Each is a key of the table below, or
a read of the copy by item. None needs a third shape.

| The judge's key | Shape | Holds | Ceiling |
|---|---|---|---|
| started: item id | entry | the item as its act started it, with what the gate writes: who gave it, given from, lent from, the person it is counted to, the point | written once |
| ended: item id | entry | the position of the act that ended it | written once |
| reached: place (the frame's own key) | entry | base point, rules edition; on the fixed path also the door's time | moved only by a taken act (law 7) |
| the root and depth of a permission: item id | entry | the person at the root, how long its chain of lends is | written once; the chain is at most the policy's number (law 44) |
| the latest narrowing of a permission: item id | entry | the right that is left | — |
| the latest of a slot: kind, place, slot | entry | item id: the current limit, rule, setting, piece | the rule slots of one place: a ceiling (K155) |
| the owner state's head | entry | its id, T, the timer, signatures, how voices are counted, the count of seats | — |
| a seat: owner state, person | entry | the ownership's id and its weight | a small act reads its own seat and never every seat (K158, K160) |
| the clock of law 21: person, kind | entry | the position of her latest act of that kind; the earliest challenge after it | 6 kinds; one seat a person (K256) |
| a cell: part, entity, key | entry | no row, one live row, or a conflict | — |
| the rows of a cell: part, entity, key → position in the part | run | every row of the cell, with its state and what it replaced | read in pages (section 8); the judge reads the entry above |
| a part's count | entry | the position of its last taken act | — |
| a part's rights point | entry | the position of the last act that changed a permission on the part or the lane's owners; every row of the part carries it (section 8) | — |
| rights by holder and part → item id | run | the permissions a party holds on a part | 32 by default (7 Dec) |
| the count of a person in a part | entry | items started there by acts counted to her (laws 43, 50) | — |

Three things here are not as `R2/shapes.md` §6 had them:

- **A voice needs no table of its own.** An act that takes T names the
  voices it counts (law 59), so the judge reads each by its id.
- **The owner state is not one value.** A lane may have many owners (K033:
  no ceiling on seats). The act that states them all is large and pays for
  itself; every later act reads the head and one seat.
- **A cell's rows are all kept**, not only those since the last write that
  replaced: a read of a past point needs them (law 37).

**Checked.** Each key against `LaneKey` and `fusion-mend.md`. **Assumed:**
that the third edition adds keys and does not need a third shape.

## 3. The seam to the judge

### 3.1 What the topology knows, and what it does not

The topology knows the record: an act's lane, its id, its place, its
stamps, the three tables `ids`, `line` and `things`, and one key of
`entries`, a place's clock (`reached`), which it reads to find the point
and moves when an act is taken. It knows three reads (an entry; a run's
entry at or below a number; a run's first or last n) and one write (put).
It does not know a permission, an owner, a voice or a rule.

The judge is pure code. It reads no table itself: it says which keys it
needs, in rounds, and is handed their values.

```
the frame, the same for every rules edition (section 4):
  arrive    record                  -> the act, or why it is not one
  id-ok?    act                     -> is its id made from its sender, its lane and her pick
  point     act, reached            -> the point it is judged at (law 7)

one rules edition, a value in the table of editions:
  :needs    act, point, have        -> the keys still to read; none when it has enough
  :judge    act, point, have        -> the verdict, and what a taken act starts and ends
  :copies   act, point, effects     -> for the base only: the entries for every task
  :pin      the digest of its kept answers

the tables, one for the code, used by every edition:
  writes    effects, have           -> the puts into entries, runs and index
```

- **`have`** is a map from a key to what was read. The loop that fills it
  is the one loop that the module has today
  (`store/module/walk.clj:82-119`: `begin`, `reads`, `resume`, `outcome`).
  What changes is that a read names a shape and a key, not a table.
- **A key of the copy** is read as of the point: the judge asks
  `[:base key]` and the topology reads it at the point's base coordinate.
  The judge cannot ask for another point.
- **Rounds are bounded.** What an act can name is under brief A's
  ceilings, a chain of lends under the policy's number, so the reads of
  one act have a bound that follows from its size. The loop also stops at
  a ceiling of its own (section 7) and refuses the act in the code's name.
  That refusal depends on the act and the tables only, so a second run
  gives it again.

### 3.2 Why effects and writes are apart

`:judge` gives effects: the items a taken act starts and the ids it ends.
`writes` turns them into puts, the folds among them (the latest of a slot,
a seat, a count).

- A rules edition, once shipped, never changes (law 6). A fold is a
  matter of what a read costs, and has to be free to change: a new edition
  may need a fold that no earlier one kept.
- If each edition wrote its own folds, an old edition, run again on a
  second run, would not write the new fold, and the new edition would read
  it short.
- So the verdict's rules belong to the edition, and the tables' form
  belongs to the code. On a second run the code of that day writes every
  fold for every act, whichever edition judged it.

What follows, and it is a limit: **an edition that reads only keys that
the tables already hold deploys as a module update. An edition that needs
a new fold of the past needs a second run**, because the running module's
tables do not hold that fold for acts already judged.

### 3.3 What a change of edition does to acts already judged

Nothing. An act is judged once (law 2), and the running module never
judges it again.

- **Which edition judges an act:** the later of the edition the door
  stamped and the edition its place has reached (laws 5, 7). The topology
  computes this; it is the same line for every edition. A part that has
  judged by edition 4 judges a late act stamped 3 by edition 4.
- **On a second run** each act is judged by the same edition as the first
  time: its stamp is in the depot, and its place's clock is rebuilt in the
  depot's order.
- **A fault in an old edition** stays the answer of the acts it answered.
  The correction is a new edition, from then on (13 Oct, entry 6).

### 3.4 Law 6: every shipped edition stays runnable

1. **The table of editions** (`gate/editions.clj`, build D) maps a number
   to an edition. An entry is never edited; a new edition is a new entry.
2. **The door stamps only an edition that the lane's own task runs.** It
   reads the newest one in the read it already makes there (section 4.3).
3. **A gate that meets an edition it does not hold fails the record** and
   does not refuse it (K030). A refusal for want of an edition would be
   another answer on a second run.
4. **The module does not start with a gap.** At launch it checks that its
   table holds every edition from 1 to its newest. A deploy that drops a
   shipped edition is refused before a task runs.
5. **The pin.** For each shipped edition the tree keeps a fixture: acts,
   and the digest of the answers and tables they give. A proof runs every
   edition's fixture and fails when a digest moves. Until an act is kept
   for good the fixture is made again when a rule is changed on purpose
   (13 Oct, entry 6); after, never for a shipped edition.
6. **The harness** (build G) holds the newest edition against the Lean
   machine, frozen at one commit for each edition.

How an edition is made is the builder's: a function over shared pure code
with a table of options (the Lean's way: `Table.v3` beside `Table.page`),
or a copy. What is held is the pin.

**What this does not hold.** The pin covers the acts of the fixture. Two
editions that share code can part on an input the fixture lacks, when that
code is changed for the newer one. So the rule for run 5 and after: a
change to shared pure code that is not behind an option of a new edition
is a change of every edition, and the fixtures of all of them are run.
That is a discipline with a red check, not a proof.

**Checked.** Build D's `editions.clj` holds the table and the rule "the
later of the stamp and the place's clock" (`judging-point`). The module's
walk today holds the loop of reads. **Assumed:** that a module update
keeps a task on one code for one event (section 10, question 17); the
guard of point 3 makes the other case a wait, not a wrong row.

## 4. One act, one event

### 4.1 The lanes' gate

One record of the lanes' depot, on its lane's task, in one event:

1. **The ceilings.** Brief A's one function, cheapest check first, with an
   early stop: its cost is bounded by the ceilings, not by the thing. A
   thing over a ceiling is not an act (law 49): the line gets a row with
   the ceiling's word, and nothing else is kept. The depot holds the
   thing.
2. **The form**, by the list of fields that `:version` names. The stamps
   are whole numbers, and are made Longs here (probe 1: a point that
   arrives as an Integer reads nothing). A thing that fails is a refused
   row with the word `:malformed` and the thing's digest; the thing itself
   is not kept in a table.
3. **The id.** It is the hash of its sender, this lane and her pick
   (law 54). If not: refused in the code's name, a row of the line, and no
   entry in `ids`, so the id stays its owner's.
4. **`ids` at the act's id.** If it is there, nothing is judged and
   nothing is written. The door, reading the answer, holds its own digest
   against the kept one: the same, and it gives the kept verdict; another,
   and it gives the word "this id is used" (law 54).
5. **The point.** Read `reached` at the act's place. The point is the
   later of that and the act's stamps, coordinate by coordinate (law 7).
6. **The guard.** Read how far this task's copy is whole. If the point's
   base coordinate is ahead of it, or the table of editions lacks the
   point's edition, the record is failed: nothing is written, and Rama
   runs it again (section 5).
7. **The judge**, through the seam: rounds of reads, then the verdict and
   its effects.
8. **The writes**, in this order: the line's row, the thing, the id's
   entry, and for a taken act the puts that `writes` gives.

No step calls a partitioner, appends, reads a clock or makes an id that is
not a hash of the record.

### 4.2 The base's gate

The same eight steps on the base's task, with three differences:

- **The act is judged at its own position** (law 7): the judge reads the
  policy and people from the base's own tables as they stand when the act
  arrives, and the point's base coordinate is the count of base points
  made before it. The base's gate never reads the copy and has no guard
  on it.
- **After the last write**, for a taken act that changed the policy or a
  person's record: the next base point; then `|all`; then on every task,
  the deciding one too, the puts that `:copies` gave, and the entry of the
  run `point`. Today the deciding task is passed over, because a copy that
  came back set a key back to an older row. A copy by base point writes a
  new entry and never an old key, so the reason is gone, and the lanes on
  the base's own task need the copy there.
- **A second attempt of a batch** writes the same entries at the same
  points: a base point is a count of the base's own acts, and nothing of a
  batch is in it.

### 4.3 The door's one read

The door already asks the lane's task one question for each send (the
lane's depot). The same query now gives three things, read in one event on
that task:

- the lane's depot;
- how far that task's copy is whole: the door stamps that point;
- the newest rules edition in that task's table: the door stamps it.

So the stamp costs no extra hop (section L's "unverified" line). Probe 2:
12,000 acts from 8 threads into 32 lanes on 8 tasks, while 3,936 base
points were made. No stamp was ahead of its task's copy when the gate
ran, and every read as of the stamp gave the right entry. For 10,623 of
the acts the copy had not moved between the door's read and the gate; for
the rest it had moved on by up to 29 points. The same query can carry the
pieces of the policy that the door paces by (laws 49, 55, 58), as of that
point.

The guard was shown to fire: a door that stamps one point more than it
read was ahead in 1,783 of 2,000 acts, and each was counted. A door that
reads on another lane's task was not caught once in 4,000 acts: on this
machine a batch of the base reaches every task within a few milliseconds
(probe 4), which is less than a door's read and append take. So what
keeps a stamp from being ahead is the construction, the read on the
lane's own task. A run that finds no stamp ahead would not have caught
the wrong door.

### 4.4 A second run gives the same tables (law 4)

A verdict reads four things: the act, its lane's tables, the copy as of
the act's point, and the code. The first is in the depot. The second is
rebuilt in the depot's order. The third is a function of the base's line
up to that point, whenever it arrives. So the only thing a second run has
to get right is that the copy is there before the act is judged, which is
what the guard holds.

- **The order of starting.** The second module is launched with the
  base's gate alone. When that gate has read the base's depot to its end,
  a module update adds the lanes' gate. Rama pauses a microbatch topology
  and not a stream topology, so "started after" is a module update.
  Probe 3: the second module read 3,000 records of the base with its
  base's gate alone; the update that added the lanes' gate took 4.8 s; the
  lanes' gate then answered 6,000 acts, whose stamps lay all along the
  base's line, and the guard did not fire. Every answer, every lane's last
  number, every run of the copy on every task and every base point were
  the same as in the first module: 0 differences.
- **The tail.** While the second module follows a store that is still
  written to, an act can reach its lanes' gate before the base change it
  was stamped at. The guard fails it and it is run again. Probe 3: 500
  more records of the base and 2,000 more acts were sent to the first
  module while the second followed. The second module's guard fired 6
  times, it had answered everything 1.6 s after the first, and again
  nothing differed.
- **Started together.** A second module with both gates from its launch,
  over 8,000 acts and 3,500 records of the base: the guard fired at once,
  the worker went down, and the call that launches the module failed
  after half a second. Rama started the worker again; 21 s after the
  launch began every act was answered, and nothing differed from the
  first module. So the guard keeps the tables right when the order of
  starting is wrong, at the price of a launch that reports failure and of
  workers that go down. With a long base's depot they would go down many
  times.
- **With no guard,** started together: 7,963 of 8,000 answers differed
  from the first module's. The gate judged at whatever its copy held.
- **Another number of tasks.** Rama emits a mirrored partition on a task
  of its own choosing (open question 14), so a second module with another
  number puts `(|hash lane)` at the head of both gates' walks, before the
  first read. One hop there keeps a lane's order (Rama keeps the order of
  what one task sends another) and keeps the verdict and its rows in one
  event. Seen on a stand-in gate in October; not run again here.
- **The cut-over** to a module with its own depots copies the depots. A
  copy that writes a record twice is harmless under law 54: the second
  arrival is answered and not judged. Not built, and not run.

### 4.5 An act that arrives again (law 54)

- **The same act, the same id:** step 4 finds it. One row, one answer.
- **Another thing under a used id:** step 4 finds the id. Nothing is
  written. Its sender reads the answer and gets the word.
- **A record that Rama hands the gate twice** (a retry, a restart): step 4
  again. Every write of step 8 is a put at a key made from the record, so
  an event that ran twice before its first commit writes the same entries.
- **A refused act uses its id** (K023): step 8 writes the id's entry for
  every judged act.
- **A thing whose id is not its sender's** uses no id (step 3).

**Checked.** The order of the steps against the Lean's `Line.answer` and
`judge` (`proofs/Machine/Core.lean:1885-1996`). **Assumed:** that a stream
event that fails leaves no row (Rama's pages say so; open question 11 is
the one case no run reached).

## 5. A stamp ahead of its task's copy of the base

### 5.1 What the gate does

It fails the record. It never refuses it with a word, and never judges it
at an older point.

| Road | What it does | Why not, or why |
|---|---|---|
| Fail and run again | the acts behind it on that task wait until the point arrives | **Taken.** It never writes a wrong row |
| Refuse with a word | the act gets a verdict | The verdict would depend on when the copy arrived. A second run would give another row (law 4), and its sender would send the act again under a new id: the same change twice |
| Judge at the older point | the act is judged by older rules | Against law 7 |
| Park the lane and go on | only that lane waits | The parked acts need a second source to wake them, and a table of what waits. It is new building for a case that the door keeps from happening. Not taken; it is the road if the guard ever fires in a live store |

### 5.2 How a stream topology fails a record

Rama has no call for it. A throw in the event is the only way, and Rama
then starts that worker again: every task of the worker, both gates.
Probe 3 saw it: Rama logs "Unexpected throwable! Will be treated as a
fatal!", the worker's watchdog shuts it down, and it is launched
again. With 4 tasks in process that took about a second each time. A
start of a module with 32 tasks over kept tables took 19 s (probe 4), so
on a real store a firing is seconds to tens of seconds for every lane of
that worker. So the design's work is to keep the guard from firing:

- in a live store, by the door's read (4.3);
- on a second run, by the order of starting (4.4).

### 5.3 What is left, and it rests on law 58

A record that no door stamped can carry a point that never comes. The
guard then fails it for ever, and its task stands still. The same holds
for a thing so deep that Rama cannot read it from the depot (section 6).

- The laws assume that only a door appends (law 58), and brief H as
  written for the third pass says: build no check of a door.
- What would let a gate check it: a door's signature on the record. A gate
  would refuse what no door signed, and that refusal is the same on a
  second run. It adds a field beside the act, kept for good.
- What would end a block that has happened: an act of the base's owners,
  by T, that names the record as void. The gate refuses a voided record
  when the void's point is not above the record's stamp, so the answer is
  the same on a second run.
- Neither is built or asked of you now. Both are a row for the ledger,
  due before a second program appends to a depot (today one runtime does).

**Checked.** The three roads of `R2/reconcile-report.md` §2 again, with
the fourth. **Assumed:** nothing beyond law 58.

## 6. The three items of the audit's verdict

`audit-module-rama.md` gave NEEDS-REVISION on items 12, 13 and 14.

**12. Nothing bounds a thing before the depot.** Closed by the door, which
is brief A's: the ceilings before the depot, and the pacing by the
policy's numbers (laws 49, 55, 58). This design adds two things: the
gate's step 1 runs the same function first, for a thing that came without
a door; and the door's read brings the policy's numbers (4.3).

**13. Another thing under a used id gets no word.** Closed by 4.5: the
answer by act id gives the kept digest, and the door gives the word. The
gate neither compares digests nor writes; nothing is overwritten.

**14. Untrusted and poison records.**

- **Depth.** A thing over the depth ceiling is never kept in a table
  (step 1), so Rama is never asked to write one. Brief A sets that
  ceiling so that Rama's serializer writes any thing under it on a task's
  thread of 1 MiB; the proofs run with 16 MiB, and the launch options of
  a real cluster name the stack they were checked with. What is left: a
  thing deeper than that stack, appended without a door, fails when Rama
  reads it, before any code of the gate (5.3).
- **Cost.** The order of the steps: the ceilings, then the id, then one
  lookup, and only then the judge. The digest is taken for an act that is
  judged, so for a thing under the ceilings. One of the ceilings is the
  bits of a number (brief A; the mend of `fix/store-confirmed-bugs`).
  Run 5 measures the heaviest thing that passes the ceilings and holds it
  under a tenth of the microbatch's phase time, as one of its sentences.
- **The sender.** The gate checks the id's half (step 3), holds `:who`
  equal to the party of the door's sign-in outcome, and reads in the copy
  that the sign-in way is live at the point (law 30). Where signatures are
  on, it checks the signature against the key the copy holds at the point
  (law 32). An act sent as `:system` that writes a fact into a part is
  refused (law 23).
- **Secrets.** A thing that fails the form is not kept in a table (step
  2): a secret in a wrong field stays in the depot, which cannot erase,
  and goes nowhere else. The form has no field for a token or an email
  (law 31; brief A). A word of refusal is a fixed keyword and never holds
  a part of the thing; the guard's throw carries ids and points only.

## 7. The ceilings (law 49)

A ceiling is code. The number under it is a default that is data: a piece
of the base's policy (law 9). The ceilings of one thing (bytes, depth,
entries, the length of an id, the bits of a number) are brief A's and keep
today's numbers.

| What | Ceiling in the code | Default under it | Ground |
|---|---|---|---|
| The longest chain of lends | 16 | 8 | The Lean's `maxChain`. Each hop is two reads, so a walk is about 20 reads at the default (K150) |
| The rule slots of one place, and the base's global rules | 64 | 16 | Every write into the part runs each rule (K155). No stored rule runs before the interpreters; the number exists so that the table has a bound |
| A holder's permissions on one part | 256 | 32 | Today's 32 over a lane (7 Dec). A verdict no longer scans them (law 59); a read does |
| The rounds of reads of one act | 32 | not data | A bug in an edition must not hold a task. A chain of 8 lends is 8 rounds, and nothing else needs more than 4 |
| The reads of one act | 1,024 | not data | It follows from brief A's ceilings; this is the stop |
| A refused act kept in `things` | today's bounds | not data | 8 Dec: a taken act is kept whole; a refused one up to a bound |
| The entries one read of a run takes | 256 | the read's own | A session's number: one seek and 256 steps stay far under a millisecond (probe 1: about 10 µs for the seek) |
| Strays (a thing with no usable lane) | a count for each task and word | — | Today each stray keeps a digest in a set with no bound (audit, item 9) |

Not given a ceiling, on purpose:

- **The seats of an owner state** (K033, K158). The act that states them
  is under the ceiling on one act; later acts read one seat.
- **The rows of a cell.** They are what the lane's limits count (laws 43,
  50). The judge reads the cell's one entry; a read takes a page.
- **A person's keys.** The judge reads the one key a signature names.

## 8. The read path (laws 34 to 40)

**The design.** A read is done in the runtime, straight from the tables,
with Rama's push, as you decided on 11 and 12 October (entry 3). What
changes is what a row carries and what is checked before a pushed row is
given to a reader.

- **A fact** is read at `[lane part entity key]`: the run of the cell's
  rows. Each row says value, hide or inherit in a slot of its own (law
  38). Which row shows as newest is worked out at read, by the line's
  order by default (law 39; K226).
- **May she see** is read as the judge reads standing, through the same
  loop of reads: her rights on the part (a run, bounded), each standing or
  not. A read is not an act and carries no stamp, so it is answered by the
  newest rules edition the task holds. A read of a past point needs see
  now (laws 35, 37).
- **A read through layers** asks each lane's task in turn, and each hop
  checks see there. Build E's cover puts the layers together. No verdict
  reads through layers (law 37).
- **The fence.** Today a live read is a push of the rows and, apart from
  it, a push of the reader's permission, so a row written after her right
  ended can reach her before the news that it ended
  (`src/proposal/OPEN-FOR-SID.md`, A4). Rama promises no order between two
  pushes. The design gives each part one entry, its **rights point**: the
  position of the last act that started, ended or narrowed a permission on
  the part, or changed the lane's owners. Every row of the part carries
  the rights point it was written under. The read path:
  - keeps one push on the part's rights point. When it moves, one query
    on the lane's task says which of its readers of that part may still
    see, and it takes back the view of one who may not;
  - gives a pushed row to a reader at once when the row's rights point is
    the one she was last checked at, and holds it for that check when it
    is newer.

  So a row written with or after the end of her right carries a rights
  point she was not checked at, waits, and is not given. This is build
  E's fence (`read_path/fence.clj`): whether she may see and the rows are
  taken at one point. The rights point never reaches a reader.
- **What is hidden** (law 36): the position in the line never leaves the
  store. A row carries its position in its part. A writer who cannot see a
  part learns her verdict, the limit in force, the rules that look only at
  the act, and the point she was judged at: the answer by act id gives
  these and no count.
- **A refused act** (law 40) is read from `index` by its sender, by an
  owner (one read of her seat), or for an agent's act by the person it is
  counted to, which the line's row holds.
- **An index never fails a write** (law 14). The puts into `index` are
  worked out apart from the verdict's; if working them out throws, the
  index is marked stale for that part and the act's own rows are written.
  The folds that are stored code wait for the interpreters.

**What it costs.** One number more in each row, and one entry for each
part. One query for each read-path process when a part's rights change. A
push still watches one entry or one bounded run, never a table, and the
bound of pushes on one table on one task stands as measured on 8 December
(`src-store/OPEN-QUESTIONS-rama.md`, question 4): all the rows of a gate
on a task are one table, as `facts` is today.

**Checked:** E's fence and cover take what this gives; your ruling of 11
and 12 October, entry 3, and its follow-ons. **Assumed, and not run:**
that the check holds in 200 races. It is brief H's sentence 10.

## 9. Where a read costs, as rows for the ledger

| # | What | The cost | What bounds it |
|---|---|---|---|
| 1 | The voices of an act that takes T (laws 53, 59) | one read for each voice named | Brief A's ceiling on `:stands-on`. **So a lane's T cannot need more voices than one act may name.** A lane of 1,000 equal owners with T at 501 cannot pass an owner act. To lift it the act would name one tally in place of each voice, which is against the letter of law 59 |
| 2 | The clock of law 21 | one read of the owner state's head and six entries; a challenge writes six | One seat a person (K256), which the core's third edition is to enforce |
| 3 | A chain of lends | two reads a hop | The policy's number, 8 |
| 4 | An agent in its draft (laws 3, 55) | the agent's person, its lend, and the chain above it, each as of the point: up to 2 + 2 × 8 reads of the copy | The same number |
| 5 | A change of the base | one write for each changed entry on every task; it is in force in the other lanes after about 20 ms for each task of the module (0.6 to 0.75 s with 32 tasks, in process). An act in the base waits as long for its answer, and a revoked key works that much longer | The number of tasks; more threads shorten it |
| 6 | The copy | grows with people × tasks | Section L's later edition: a root in the policy with a proof on the act |
| 7 | A narrowed permission | one more read for each right walked | — |
| 8 | A lane that chooses its speed | — | What says its gate must be readable by both gates (section 1) |
| 9 | A record that no door stamped | a task stands still | Law 58; a door's signature; a void by T (5.3) |
| 10 | The text of a kept act | law 54's digest, and every kept signature, are of the text that `door/text.clj` prints from the stored act. That text must print the same for good | The fixture: a changed digest is a changed entry of `ids`. A record that kept her text would hold it by construction; that changes what a depot holds, so it is for the next list of fields, not for this build |

## 10. The open questions about Rama, and the probes

`src-store/OPEN-QUESTIONS-rama.md` numbers 1 to 14. The design rests on
these:

| # | Question | What rests on it | What settled it, or would |
|---|---|---|---|
| 10 | Records handed again after a restart | nothing: step 4 answers a repeat | — |
| 11 | A stream batch that fails with no restart of its worker | the order of a lane's acts after such a failure, so law 4 for the acts in flight | **Not run.** It needs a cluster with two copies. Two nodes are inside Rama's free licence and fit on this machine in two containers: no money, about half a day. On rented machines: two small ones for a day |
| 12 | The order in which a microbatch runs one partition's records | the base's gate | Seen in October and again in probe 1 (40,900 records, each given its base point in the depot's order); promised by no page |
| 13 | When the copies of `\|all` are written | nothing now: a copy by point never overwrites | — |
| 14 | Another number of tasks | the road of 4.4 | Seen in October for the hop by lane; the depot's copy is not run |
| 15 (new) | A stream topology reads another topology's table as of a point, in one seek, and sees only what is committed | the whole design | **Probe 1** |
| 16 (new) | The door's read and its append never leave a stamp ahead | the guard staying quiet | **Probe 2** |
| 17 (new) | A module update that adds a stream topology to a running module; which code a task runs during an update | the order of starting; the edition's guard | **Probe 3** for the first. The second is not run: the guard makes it a wait |
| 18 (new) | What a task costs at rest, and what a table costs on a task | the number of tasks; the count of tables | **Probe 4** |

Two traps met while writing the probes, both for run 5:

- A range read whose end is an Integer finds nothing in a run keyed by
  Longs. No error. (Probe 1, first run.)
- A call of a Clojure function with 20 arguments from the dataflow fails
  at run time with `NoSuchMethodError`, and the worker starts again for
  ever. (Probe 1, first run.)

### The four probes, in short

`RESULTS.md` beside the probes has each with its log. A stand-in module
ran, not the store; Rama 1.6.0, in process, one copy of each task.

1. **A read as of a point, of another topology's table.** 4,000 reads,
   every one the right entry; the same time for a run of 125 entries and
   of 40,000; in 753 events the copy never moved inside an event, was
   whole up to the point read, and showed nothing of a batch that was
   written and not committed, also around a batch that failed once. Red:
   an Integer stamp reads nothing.
2. **The door's read and its append.** 12,000 acts while 3,936 base points
   were made: no stamp ahead. Red: a door that stamps one point ahead was
   counted 1,783 times in 2,000. A door that reads another task was not
   caught.
3. **A second module over mirrors of the two depots.** The base's gate
   first, the lanes' gate added by a module update: the same tables, 0
   differences, also after a tail of acts that came while it followed (the
   guard fired 6 times). Started together: the launch call failed, the
   workers went down and came back, and after 21 s the tables were the
   same. Red: with no guard, 7,963 of 8,000 answers differ.
4. **The number of tasks.** `R4/builds/H-tasks.md`.

## 11. `rama-pitfalls`, on this design

```
depots
  *streaming-depot   hash-by :lane   R4/shapes.md §7
  *microbatch-depot  hash-by :lane   the same
topologies
  the lanes' gate    stream, from the beginning, retry all after
  the base's gate    microbatch
  queries            door-read; answer; the reads of section 8
PStates, each written by one gate
  both gates         ids, line, things, entries, runs, index
  the base's gate    the copy, on every task; read by the lanes' gate and door-read
partitioners
  the lanes' gate    none
  the base's gate    one |all after the last write
  each query         |hash lane, then |origin
external actors
  doors (append, read); readers (read); none that a gate calls
foreign clients
  the door: door-read, then foreign-append! (:ack to the streaming depot,
  :append-ack to the microbatch depot), then the answer by act id
```

```
RAMA-PITFALLS VERDICT for the store's module as this page designs it

  1. EVENT BOUNDARY & HOP RETRY : PASS — the lanes' gate has no partitioner:
                                  a verdict and all its rows are one event
                                  (4.1). The base's gate has one |all after
                                  its last write, inside a microbatch, which
                                  resets every task when an attempt fails.
                                  The copy is not claimed visible everywhere
                                  at once: "whole" says how far each task is
  2. SIDE-EFFECT RETRY TRACE    : PASS — no gate calls out, appends or
                                  starts anything. The guard's throw touches
                                  nothing outside Rama
  3. PSTATE & MODULE OWNERSHIP  : PASS — 13 tables, one owning gate each. The
                                  lanes' gate and the door's read only read
                                  the copy, and see what is committed (probe
                                  1). A second module mirrors the depots only
  4. BACK-ARROW CHECK           : PASS — doors append and read; readers
                                  read. No actor outside writes a table
  5. RETRY IDEMPOTENCE OF IDs   : PASS — every id is a hash of the record;
                                  a base point is a count of the base's own
                                  acts in the depot's order; no clock and no
                                  random number in a gate
  6. ACK & READ-AFTER-WRITE     : PASS — an ack is never the answer; the
                                  answer is read by act id on the lane's
                                  task. The door never assumes that a base
                                  change is on every task: it reads how far
                                  the lane's own task is
  7. STREAM vs MICROBATCH       : PASS — both, by his rulings. The stream
                                  gate runs a record at least once, and
                                  step 4 answers a repeat. The copy's hop is
                                  in the microbatch, where it cannot be
                                  skipped. Open question 11 is not reached
  8. PROXYSTATE PATH SHAPE      : PASS — a push watches one entry or one
                                  bounded run, as today; never a table.
                                  One function makes every path
  9. SUBINDEXING & BOUNDS       : PASS — every collection that grows is a
                                  run; every read of several entries names
                                  a count under a ceiling (section 7).
                                  `entries` and `runs` have no typed inner
                                  schema: each value is one small item and
                                  never a collection that grows, so no write
                                  rewrites a large value. What it costs is
                                  in 2.2
 10. HASH DETERMINISM & LOCALITY: PASS — by the lane, the unit whose order
                                  matters. The act's id is never a
                                  partitioning key
 11. TASKGLOBAL HANDOFF         : N/A  — none
 12. POLICY & DURABLE OUTCOMES  : PASS — ceilings and pacing before the
                                  depot (brief A); standing decided in the
                                  gate from its tables; every judged act
                                  leaves a row of the line and an entry of
                                  ids, taken or refused; what is not an act
                                  leaves a row with its word
 13. LIFECYCLE & DUPLICATE IDs  : PASS — started and ended are written once;
                                  a repeat is answered; another thing under
                                  a used id gets its word from the kept
                                  digest and overwrites nothing
 14. UNTRUSTED OBS & POISON REC : PASS for every record a door can append:
                                  the ceilings first, the form before any
                                  field is taken apart, one refusal for "not
                                  yours" and "not there" (law 59), no part
                                  of a thing in a word or a throw. FAIL as
                                  the item words it for a record that no
                                  door stamped: a point that never comes, or
                                  a thing deeper than a worker's stack,
                                  stops its task (5.3). The laws assume no
                                  such record (law 58)
 15. RUNTIME PROBE & TEST BAR   : PASS for what this page claims of Rama and
                                  ran: probes 1 to 4, each with a case shown
                                  to fail. The module's own bar is brief H's
                                  21 sentences, each shown red

OVERALL: READY-TO-CODE, on law 58.
RESIDUAL RISKS (acknowledged, deferred):
  14, a record that no door stamped: closed by a door's signature on the
      record and a void by T (5.3). Due before a second program appends to
      a depot. It adds a field kept for good, so it is Sid's when it comes.
  7,  open question 11: a probe on a cluster with two copies (section 10).
      Due before real data is kept on more than one copy.
```

What stands in the way of a verdict with no condition is item 14's one
line. This page does not hide it under PASS: on a strict reading the
module can be stopped by a record that the laws say cannot exist.

## 12. `design-pitfalls`, on this design

Run over the page before it reached you. The inventory, then what it
changed.

| Thing | Its jobs | One thing or two |
|---|---|---|
| A base point | which state of the base a verdict reads; the number of a copy's entry; what a writer learns she was judged at | One: all three are "which state of the base" |
| A rules edition | which judge | One. The form of the tables is kept off it (3.2): an edition never changes once shipped, the tables' form changes with the code |
| "Judged by the microbatch topology" and "the base" | which gate judges a lane; whether its changes go to every task | Two that are one today. Kept apart in the code (section 1) |
| `:lane` | the order of a lane's acts (a depot's partition); where its tables are (a task) | Two that part when the number of tasks changes. 4.4 says where: the hop by lane |
| An entry of `ids` | what the line said to this id: for the gate (a repeat) and for the door (the answer) | One |
| The position in the line, the position in a part, the point a place has reached | — | Three numbers, as `R2/shapes.md` §6a has them; none stands for another |
| "Whole" | the point exists here; the copy is whole up to it | One fact, read from one entry |
| A part's count and its rights point | the position a row carries; which state of the part's rights a row was written under | Two numbers: the first moves at each taken act of the part, the second only when its rights change. Kept apart |
| `entries` and `runs` | storage for each of the judge's keys | Many jobs with one life: written by one gate in one event, rebuilt together. Kept together; `index`, `things` and the record have lives of their own |
| The word "edition" | the core's editions in Lean; the list of fields (`R4/shapes.md` says "edition 1"); the door's stamp | Three things under one word across the pages. This page says "rules edition" for the third only. A row for whoever edits those pages next |

What the questions changed:

- **Decided at write, or drawn at read (5).** The first draft of the copy
  held, for each agent, whether its lend in the base stands. That fixes at
  write what the store everywhere else draws at read, and one end high in
  a chain would have been a write for everything below it. The copy now
  holds items (2.3).
- **A size built as a kind (3), and an either/or (7).** "The copy for
  readers, yes or no" became "when" (question 2). "32 or 64" is two points
  of one range, and the second run is what moves along it.
- **The fix, or building on the fix (10).** Four things were named and
  left out: parking a lane, a door's signature, a void, a record that
  keeps her text. A first draft of section 8 took the pushes of rows out
  and put a signal and a query in their place. That was building on the
  fix, and against your ruling of 11 and 12 October; the fence needs one
  number in a row, and the pushes stay.
- **Code, or a fact someone could set (11).** The table under "What the
  design chooses" is this question, asked of each number and rule.

For each pick of mine, the hostile case:

- **Fail the record.** What every road takes as given: the lanes' gate
  reads a copy that arrives in its own time. Without that, the base's
  changes would sit in the lane's own depot order (the case against, at
  the top). The hostile case: a record with a point that never comes. It
  breaks by standing still, not by writing a wrong row or leaking one.
- **The copy for readers later.** The hostile case: a thousand people open
  the base's parts on the first day. One task serves them, each read one
  event on its thread. It breaks by being slow, and adding the copy then
  needs no second run of the lanes.
- **Two tables for the judge's keys.** The hostile case: a key spelt two
  ways in a read and a write. It breaks quietly: the read finds nothing.
  Brief H's sentence 19 and the pure proofs over the same keys are what
  catch it; Rama will not.

## 13. What run 5 is given

`R4/builds/H.md` is brief H written again from this page. It waits on your
yes here, on the number, on builds A to F on `main`, and on the core's
third edition frozen.
