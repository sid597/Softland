# A note on brief H's design, 16 December 2026

Written in sitting 3, for Sid to read with his yes to
`R4/H-design.md`, and for the sessions that build brief H. S3's page is
not edited: where this note and the page differ, this note stands. Every
line is a session's. His answers are in `R5/sitting-3-answers.md`.
Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

## What came after the page was written

1. **Two nodes, two copies** (`R4/night/two-nodes.md`).
   - 32 tasks stand: a change of the base reaches a task in 724 ms at
     the median (747 ms in one process). 64 is at 1,418 ms.
   - The deploy must set `worker.max.direct.memory.size`, with
     `--configOverrides`, at the launch and again at every update. With
     Rama's default of 500 MB an update of 32 tasks with 13 tables
     failed twice, and the store stood closed to writes for about 11
     minutes each time; 64 tasks did not start. It cannot be raised
     through `worker.child.opts`.
   - On the cluster one microbatch topology is no faster than two: the
     page's lower row for 32 tasks (609 ms) does not carry over.
   - Open question 11 is answered: a stream batch can fail with no
     restart of its worker, and the order of every lane's acts was kept
     (72 lanes, about 100,000 acts). Section 10's "Not run" and the
     verdict's residual risk 7 are closed by that run.
2. **The review of brief A's build** (`R4/night/act-door-review.md`,
   "For brief H and for the core"): the stray test before the record of
   ids; a gate that takes the digest again pays what the door paid; the
   ceilings as numbers of the rules edition; whether a cover of one
   exact act is used up; a voice act stands on one ownership; the base
   holds several sign-in ways, each ended by name; the caps on what
   everyone holds.
3. **The sign-in way is read at the point the act is judged at**
   (law 30; `R4/night/sign-in.md`, "The check"), not at the act's own
   base point. Section 6's "live at the point" means that point.

## What sitting 3 changes for the build

- **The base's first acts are judged** (road (b) of `R4/shapes.md`, F1).
  The first owner sends them herself at deploy: her key, then her seat
  and the base's first owner state, signed. They carry a sign-in stamp
  that says "at deploy" in place of a sign-in way. The gate takes that
  stamp only in the base, only from the base's first owner, and only until the base's policy has ever held a sign-in way: once one is added, `:deploy` is refused for good. It is a lock that closes once: ending every
  sign-in way later does not open it again.
- **A closed lane takes any voice.** The act a voice is for is what is
  judged. A voice gains no field.
- **Giving to everyone.** In edition 1 `:give` passes a right to named
  parties. A permission whose holder is everyone is started only by an
  owner, standing on her ownership, under the caps of 26 to 28 November
  (entry 7).
- **The lend rule of `fix/store-confirmed-bugs` is left out** (S4's
  named change N2); laws 24 and 60 take its place. S4's N1 is carried.
- **Section 7's first paragraph no longer holds** where it says that
  the ceilings of one thing "keep today's numbers": three are lowered
  on `path2/act-door` (`R5/A2-report.md`, part 2).
- **The number of tasks stays a setting of the launch**, with his
  number as its default, and is written nowhere in the module's code.
- **A voice that stands on nothing** (`R5/V-report.md`, "A third check
  of the same kind, not mended"). Build C takes a voice from a person
  with a seat in the owner state it is given under, whatever the act
  names; the machine refuses a voice that names no ownership of hers
  (law 59). The join holds law 59: a voice stands on one ownership of
  hers, named in the act, with its sentence. What of a voice given
  under a replaced state stays "dead and taken" (law 53) is read
  against the machine's `herself` before the rule is written, and the
  difference is a line for C's file.

## A session's lines, his to stop

- **Before a new rules edition is deployed, the kept depots are run
  again on a copy and every old answer is compared.** Section 3.4 holds
  law 6 by a fixture for each edition; the cut of 16 December rests on
  it. The kept history is the fixture that covers the acts that exist.
  It is a step of the deploy, for brief D and after.
- **The readers' copy of the base has a named trigger**: before the
  base's parts hold what every client reads live, or when live reads of
  the base pass a quarter of Rama's bound for one table on one task,
  whichever comes first.

## What is later, each with what it waits on

Kept whole in `R5/later.md`. From this design:

- a piece of the policy that lets the base's owners hold a rules
  edition back (the page, "Two things this page does not ask");
- a door's signature on the record and a void by T, due before a
  second program appends to a depot (section 5.3);
- a record that keeps the text she signed (section 9, row 10), with
  the next list of fields;
- a lane that chooses its speed (section 1);
- the readers' copy of the base (above).

## Addendum of 17 December 2026 (Sid's answers after H2 and RH1/RC1)

Approved by Sid ("Yes to all", 17 December 2026). Stands where it differs
from `R4/H-design.md` or earlier notes:

- **Waiting in the lane in place of failing a batch (section 5.1).** An act
  whose base point has not reached its task yet (or whose rules edition is
  not held) is parked in a durable per-lane waiting run
  (`$$streaming-waiting` / `$$streaming-waiting-lanes`, 15 tables in all) and
  drained in order on a tick (`module/waiting.clj`). Forced by Rama 1.6.0
  (throws end the worker after 3 retries; non-throw stream batch fails run
  acts out of order). Sentence 3 of brief H reads "waits in its lane" in
  place of "is failed".
- **Gate ceilings (section 7).**
  - `:reads` of one act: raised from `1,024` to **`8,192`** (lets an act
    count up to 1,023 voices; heaviest act ~0.91 s against 3 s limit).
  - `:policy-list`: **`256`** (new ceiling on live sign-in ways, one
    person's live keys, one agent's live records, one holder's rights to make
    lanes — copied whole to all 32 tasks on change).
  - `persons-of-a-cell`: **`256`** (new ceiling on distinct writers tracked
    in one un-replaced cell's `:held` map; conservative overcount beyond 256).
  - `:chain-ceiling` (longest chain of lends): restored to **`16`** in code
    (policy default stays **`8`**), matching section 7, instead of H2's `8`.
- **Base key-lockout invariant.** After any taken act in the base (whether
  revoking a key OR changing the owner state via an owner act), the base's
  current owners who hold a live key must still be able to reach `T` (total
  weight `>= T`); any base act that breaks this invariant is refused. Held
  in edition 1's `deployed` inputs (off in `as-the-lean`), and carried into
  Lean edition 4 (`R5/later.md`).
- **Pre-vault "has signed in" rule (laws 16, 55).** Until the email vault is
  built, a sender whose act just passed `signed-in?` through a live sign-in
  way counts as signed-in for seating herself and making her own lane (same
  as `c-judge` already holds for a person's first key), and the first
  owner's deploy key marks `[:policy [:came-in first-owner]]` so she counts
  as signed-in immediately after deploy. Seating another keyless person
  still waits on the email vault.
- **Verification of deployed-only rules.** Every rule that lives in
  `join/deployed` and is off in `as-the-lean` (key-lockout invariant,
  pre-vault live-way sender) must have (a) its own proof, shown red, and
  (b) a `step_conform` comparison run with only that rule switched on in
  which every differing history contains that rule's exact trigger.
- **Form faults at the door (RH1 #9).** Accepted as declared for Act 1:
  door-refused form faults (including the two lend-to-`:system` cases) hold
  no id in `:ids`, and write content-hashed rows to `[:refused-unheld]`.
  `answer-by-act-id` always prioritizes `:ids` over `:form`.
- **H3 read-path calls (17 December 2026, after `b19682b1`):**
  - **Reading back her act (`:based-on`, law 39):** build in `H4b`, for the
    act's sender and for those who see every part it touched.
  - **Base live sign-in ways:** expose live `:ways` (each with its `:word`
    value) in `door-read` in `H4b`, since the door stamps the verifier and
    `serve` needs them (C2 Sentence 7).
  - **Listing who may see a part, and unfollowed lane settings:** deferred
    to `R5/later.md` (before the second person; note that any taken setting
    act stays in the permanent log).
  - **The word `"layer"` in `MODEL.md` / `read_path/query.clj`:** rename to
    `"part"` in `H4b` with no new noun (a read goes through parts; `:through`
    stays).

