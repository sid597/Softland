# Seen and taken: how lanes relate

Status: a proposal for Sid to check, written 22 December 2026. On 22 and 23
December he agreed to the lines under "Agreed so far". The rest of the page, and
its calls a to e, are not approved. It changes no law, contract or code. If he
takes it, it replaces `LANES-UNDER-LANES.md` ("the parents page"), which stays as
it is until then.

Every line is a session's, except where a line of Sid's is quoted with its id.
The page was put together from the answers of two sessions and two reviews of
them (21 and 22 December). `B-results.md`, `E-design.md` and `E-check.md` are in
`target/scratch/lane-tree/`.

## In short

- Lanes do not stand under lanes. A lane is one maker's own sequence: a
  person's, a run's or a group's.
- Owners **open** lanes, groups **take** from them, and limits travel with
  budget. A group governs only what it takes and what it funds.
- Every act records what its maker had **in front of them**. That cannot be
  worked out later, and with it the way acts are split over tasks can change.
- The key stays `hash-by :lane`.

## Agreed so far

| What | When |
|---|---|
| **One queue and one gate.** Every lane's acts go into one depot, the base's too, and one streaming gate judges them into one set of tables. The microbatch depot, its gate and its six tables go | 23 December (‹88dbc304›) |
| **`$$copy` stays**, on every task, for the few rules that are the same for everyone. Facts about people leave it | 21 and 22 December (‹d9c4a074›, ‹19ea7850›) |
| **The sign-in stamp names the person behind an agent**, and the value the agent's id was made from, so the gate checks by hash whose agent it is | 21 December (‹d9c4a074›, ‹cbb2763d›) |
| **A person's lane has an id made from the person alone** | 21 December (‹d9c4a074›, ‹cbb2763d›) |
| **What names a person in Auth can be made unreadable** without touching its log. How is not agreed: the vault and its shapes are brief E's, and 13 breaks in them are open | 21 December (‹d9c4a074›) |

**What follows from one queue** (a session's reading): the door no longer asks
which depot a lane uses, so `depot-of-lane` goes; a lane's `:depot` setting names
nothing any more and leaves the stored shapes; a second run reads one depot.

**The number of tasks is leaning to 64, not locked.** Sid said 128, then asked for
less because he pays for the server (‹88dbc304›). With one gate a task holds about
nine tables and not fifteen, so 64 tasks come to about 576 table pieces, against
the 480 that were rehearsed on 16 GB. Rama fixes the number at launch.

**To be shown before launch:**

- One gate copies a changed rule to every task, keeps the older rules, and
  finishes after a crash. A small test did it on 16 tasks for the newest rules
  only (`B-results.md`, M6 and M9).
- Launch, update and a killed worker, rehearsed with this number of tasks on the
  machine that is picked.

## Why not parents

The parents page asks one verdict to satisfy every lane above. No key makes that
local. If all acts under one rule must share a partition, then one person in two
groups joins the groups, and a group that holds everyone joins everything.

Sid's line of 2 October describes another relation: "an individual is always a
part of a groups, a group is part of another group ... world is the open group
that every group if make open their data publishes to" (‹56a55527›). Work travels
outward.

## The design

### Four moves

| Move | What happens | Recorded in |
|---|---|---|
| Say | A maker puts an act in their own lane, or in one that lets them write | That lane |
| Open | An owner lets someone look, with or without the right to pass it on | The opened lane |
| Reach | Someone looks into another lane, up to a point. A group that decides to hold something **takes** it | Looking: the maker's trail. Taking: the group's lane |
| Share | Something counted, such as a budget, is cut and handed down. What is left comes back when the run ends | The giver's lane, then the holder's |

**A taking has two halves.** The pointer is the decision: which lane and part,
from which point to which. The copies are the rows it points at, each naming the
row it came from. Copies need no order, so they can follow later and sit on many
tasks.

**Only what was opened with the right to pass it on may be copied**, and that
copy stays. Without the right a group can look, and what it looked at goes dark
when sight is withdrawn.

**Groups can be made late.** A new lane can take chosen rows from many lanes,
years after they were written.

### The one fixed link

The making act names the one lane it was **made on**, for good. The link carries
budget. It carries sight by default only for the maker's own runs; for any other
lane the maker says at birth. It never carries approval. A lane must exist before
another can be made on it, so no loop can form and no level is needed.

### What needs one place

What is copied can sit anywhere. What is counted must be in one place at a time,
and each count has its own key: a cell's current value, who got a task, a budget.
The world counts nothing, so it needs no lane. Publishing to it is opening your
own lane to everyone (this answers K14 in `POST-ACT-1.md`).

### What must never be lost

The founding question is "What are the known knowns, known unknowns, and unknown
unknowns about xyz?" (`vision/LOG.md`, 3 July). Two facts answer it:

| About xyz | A group I trust has taken it | None has |
|---|---|---|
| I have had it in front of me | Known known | Known unknown |
| I have not | We know it, I don't | Unknown unknown |

## The stored shapes

Names are placeholders. All five are free to add until the first act is kept,
since until then the act's list of fields is "number 1, made again" (law 5).

1. **The pair, on every act:** `:trail [count n]`.
   - `count` is 16 bytes, made when a device, tab or run opens. For a run it is
     the run's id. A command line keeps its count from one call to the next.
   - `n` starts at 1 and goes up by one with each act sent, taken or refused.
     The maker's tool writes it, and a resend carries the same pair.
   - It is never shown to other readers. In a shared lane it would tell how much
     someone did elsewhere (law 36).
2. **A trail entry**, in a depot of its own, keyed by `count`:

   ```
   {:count id :n 7
    :new {[lane part] point ...}}   ; newly in front of the maker since entry 6
   ```

   - A run's first entry adds who asked, the model, the tool, and the lane the
     run was made on. The model comes from a known list: free text there can hold
     a name (`E-check.md`, break 2).
   - A last entry, when a sitting or run ends, holds what was read after the last
     act. Its number belongs to no act.
3. **The making act** gains the lane it was made on, and whether that link
   carries sight. Today its `:open` holds nothing.
4. **A thing's id** holds 16 bytes: a uuid, or a party such as `:person.<uuid>`.
   Its readable name is a fact about it. A part's id can stay a word, since a
   part is always named with its lane.
5. **The sign-in stamp** (agreed): `:signed-in` becomes
   `{:who :verifier :person :pick}`. The pick is there for an agent, and the gate
   checks that `who` is the hash of the two. In December the person was left out
   because the gate would have had to believe the door (F3 of the archived
   `run-4/shapes.md`); with the pick beside it, it does not. A run is known by
   what its person lent it (law 43). Whether its stamp carries anything more is
   open.

## The rules, one line each

1. An ordinary write is judged by its own lane and the root policy, and reads no
   other lane.
2. Four acts read one other lane, once, and record the point they read it at:
   making a lane on someone else's, taking, starting to spend a share, and making
   someone an owner. The last looks whether that person's own lane exists, since it
   is made at their first sign-in (law 16). A lane once made stays made, so looking
   early cannot be wrong.
3. A missing number shows a lost act. A lower number after a higher one shows a
   swap.
4. The door fills a trail entry from what it served. The tool says which answer
   it had last seen when it wrote.
5. When the trail cannot be written, the act still goes in and its entry reads
   "not recorded". It never holds a guess.
6. `:based-on` stays what the maker says the act stands on, and nothing fills it
   by itself. Sid kept the two apart on 20 November, and gave the reason: "general
   scrolling around is recorded as reading not based on because we can also say if
   things are recorded as read and then action happens like at Read-N Action-M
   happens we can also say in based on the whole read session before Action-M and
   that would be much more useful" (typed to another model; kept in the paste of
   ‹d691ed5a›). The pair in `:trail` is that pointer to the whole reading before
   the act.
7. When a claim turns out wrong, a group that took it decides again, an act that
   stands on it is flagged, and a maker who only had it in front of them gets a
   quiet note.
8. Nothing new is ever said inside a finished lane. Opening or handing over many
   finished runs is one act on the lane they were made on.
9. "Taken" always says by whom. One group can hold what another refused.

## Before the first kept act

Sid's test of 21 December: what would need a stop and redeploy "is not acceptable
and actually comes before act 1" (‹45fffd26›). Two more tests stand beside it.

| Test | What falls under it |
|---|---|
| Lost if it is not written | The five shapes above, and the trail for runs |
| Stuck once it is written | In Auth: Google's account number, guessable labels, free text (`E-design.md`, and the 13 breaks in `E-check.md`) |
| Needs a stop and redeploy to change | The number of tasks; one queue, one gate and one set of tables; people out of the copy on every task |

These pass all three and can wait:

| What | Until |
|---|---|
| A person's own trail | The first page where a person reads and writes. Today a program is never signed in as the person, and the browser client is not built |
| Takings, and groups that can be given sight | The first group |
| Shares | The first budget split over many runs |
| Published answers of the judge | An old edition is retired, or lanes are split anew |
| A cap on how much a person's runs may store (law 49; `door/pacing.clj` is written and nothing calls it) | Any run works unattended |
| Letting only a few of the runs' acts into the queue at once, so that a person's own act comes back quickly | A test with many runs shows that it helps |

## What was tested

| Question | Result |
|---|---|
| Do each lane's own rules hold for any web of lanes? | Yes, in Lean, on a small model with members, a cap, and each act taken once. Loops included |
| Does a group need an order? | One that takes everything does not; one with a cap does. Same model |
| Sid's case of 14 December (‹33235a5e›): A and B, their own lanes, a shared product | Private parts stay private, and shared work and a taking up to a point work today |
| B withdraws sight after a taking that only points | What was taken goes dark. Copied rows stay |
| B gives sight without the right to pass it on | The gate refuses A's attempt to pass it on. With the right, B can still end any sight, so only a copy lasts |
| A lane is given a permission | Refused: only a person, an agent, a run or everyone can hold one |
| Two people each write `:todo-1` for different things | Read together, one covers the other and nothing says so |
| A's home lane is handed to B | A still sees the finished run's lane and B does not (call c) |
| One count for each open device, against one for each person | 0 of 2,000 numbers used twice, against 345. Every swap and loss showed |
| A trail entry for each act, against one for each read | Same answer on 35,222 pairs, with 9 to 57 times fewer entries |

Rows 3 to 8 ran on the store's own pure code (`gate/seam.clj`, `read_path/`), in
memory, with the helpers in `test-store/softland/store/hand.clj`. The rest are
small models. No run was saved. **Nothing here ran on Rama, and nothing measured
speed.**

## What stays of the parents page

- **Stays:** the id formulas and `person-lane`; agents checked by hash; the root
  policy on every task; `:builds-on`; one judge; `:made-on`, now one lane;
  theorems 1, 3, 9, 10 and 12.
- **Goes:** `:parents`, `:level`, `:parents-epoch`, leaving and dropping, the cap
  beneath, a closed ancestor, reading ancestors on every write; theorems 2, 4 to
  8, and 11.
- **Narrows:** `[:beneath]` gives sight only.

## Calls on this page, for Sid to turn

- a. **A group governs only what it takes and what it funds.** The parents page
  says that a parent governs permissions and caps beneath it. The record holds
  that line only as session text he pasted.
- b. **A person's trail is theirs alone; a run's is not.** Whoever may see a run
  may see its trail, but only the lanes in it that they may see. A person's is
  sealed under their key, and erasing it means deleting the key, since a Rama
  record cannot be erased on demand (`E-design.md`, section 1).
- c. **A run's lane seats no owner of its own.** Its owners are those of the lane
  it was made on. Without this, rule 8 fails for handing over.
- d. **A copy stays when its maker leaves.** A group may choose otherwise.
- e. **Things have 16-byte ids from the first act.** Keys such as `:status` have
  the same problem and still need a default (K5 in `POST-ACT-1.md`).

## Laws whose words would change

- **3:** people leave the base's copy, and the four acts of rule 2 are named.
- **5:** the act's list of fields gains the pair.
- **55:** the lane it was made on, and call c.
- **31:** the sign-in outcome names the person behind an agent.
- **48:** the vault widens as brief E proposes. No third place that can erase is
  needed.
- **Section K:** "two depots and two gates, and a lane's speed as its own choice"
  is retired. **Section L:** the number of tasks.

## The order

1. Sid turns or takes the calls.
2. **Test one log against two.** The parents page writes every act twice, mainly
   to record what was read from parents. Without parents and with one queue, the
   lane log only notes the policy version and what the acts of rule 2 read. Brief B
   puts its ceiling, about 2,000 acts a second, down to "the two appends and the
   judge per act" (`B-results.md`). The result decides the tables, so it comes
   before anything is built. On 21 December Sid said yes to a text that had the
   second log in it (‹d9c4a074›); its reason was reading parents on every write,
   which this page drops, so the question is open again. `:base-point`, the
   waiting tables and their tick stay with one log and go with two.
3. Move what names a person out of Auth's Rama records.
4. Build the five shapes and the trail for runs, with their Lean and contracts.
5. Keep the first act.
6. Takings by hand on real work, then sight for groups, then shares.

Until step 1 the parent proofs stay paused and gate 2 stays unfrozen.

## What could sink it

- **A group nobody takes for goes dark.** Each needs a default, such as taking
  whatever its members open.
- **Rows are stored again** in every lane that takes them.
- **A strict group too busy for one task** must be split by what it counts, and
  its membership has to reach every piece.
- **An agent that works for two groups** can carry one's facts to the other.
  Nothing here stops that; the trail only makes it visible.
- **"In front of" is not "read",** and agents know things from outside Softland.
  What a trail shows as missing is a lead and not a proof.
- **Browser pages act in no session today,** so a person's trail has nothing to
  hang on until that is built.

## Not on this page

The form of a taking and of a share, Auth's shapes, and the wording of any law.
