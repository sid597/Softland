# Brief H: the report

Each part of `R5/S-brief-H.md` writes its own section here. A fresh session
of another model reads each part before act 1 (`R3/ROADMAP.md`, the cut of
16 December).

## H1: the seam and the join, pure (17 December 2026)

**Not done.** Step 0 is done and step 2 is built, but its judge, sentence
15 ("Brief G's harness agrees with the Lean on every history it runs
through the module's step"), fails: 49 histories out of the 2,560 that the
harness runs, after the histories the store's form cannot say are set
aside, still differ from the Lean at some act. The commit that holds this
section begins `H1 not done:`, so the launcher does not start H2. The part
to continue is H1 itself: the groups below say what is left.

Branch `path2/module`, worktree `/mnt/data/projects/Softland-path2-module`,
from `085f8697`. Everything run here was run in that worktree, with Clojure
alone (no cluster, no Rama). Kept output:
`/mnt/data/projects/research/softland/path2-module/h1/`.

### What was traced, run and assumed

- Traced: `R4/builds/H.md`, `R4/H-design.md` with `R5/H-design-note.md`,
  `audit-module-rama.md`, `R4/mend-report.md`, `R5/A2-report.md`,
  `R5/faults-before-act-1.md`; the Lean's `judge`, `Live`/`liveWith`,
  `namesHers`/`namesSee`, `Backed`, `refuser`, `rulesOf`, `viewOf`
  (`proofs/Machine/Core.lean`, read only); the code of builds A to F as
  merged on this branch, and G's harness (`proofs/compare/src/**`).
- Run: the store's pure proofs before and after (`baseline/`, `after-*`);
  the new seam proof; the harness's act-door sentence (11) at A's last
  commit and shown red; sentence 15 through the new step at G's seed
  (20261215, 10,000 acts) and earlier at seed 1.
- Assumed: that the Lean at this branch (`lake build Machine`, green, kept
  in `lake-build.txt`) is the judge; that A at `decf56db` is A's last
  commit (it is an ancestor of this branch, and A's files here equal it).

### Step 0: what is there

**The audit and the design page against the tree.** `src-store/softland/store/module/`
has not changed since `e2aec3b8` (13 December), before the audit
(`dc51b0e5`, 15 December, NEEDS-REVISION, its items 12 to 14 still open).
Since then brief A removed names the old gate read (among them
`declaration/permission-value` and `declaration/held-to`), so
`module/*`, `gate/walk.clj`, `record/rows.clj`, `gate/decision.clj` and
`gate/first_act.clj` no longer compile. That was so before H1 began
(`baseline/`). They are H2's to replace; H1 leaves them as they are.

**Inputs of B to F still "not decided"**, and what the join now gives each:

| Build | Input (in its `defaults`) | What the join gives |
|---|---|---|
| B `stands` | `:max-chain` 8 | the base's longest chain of lends (`[:maxlends]` of the copy), else 8 |
| B | `:chain-ceiling` 32 | 8 (the Lean's) |
| B | `:one-owner-may`, `:covered-by?` | the defaults |
| B | `:own-agent?` | read from the base's agents |
| B | `:outside` | the draft's standing in the base (law 55) |
| C `voices` | `:wins?`, `:answers`, `:takes-T?`, a voice's death, taking back, lending, `:close-takes`, `:margin` 0, `:first-key-means`, `:may-send?`, `:borrows-from?`, `:base?` | the defaults |
| C | `:signed-in?`, `:holds-a-key?` | read from the base's copy |
| D `editions` | `:made-by?` (no default), `:made-from-cause?`, `:reaction?`, `:max-causes` 8, `:released?`, `:refuse-an-act-that-does-nothing?` true, `:kinds`, `:stands?`, `:stale-in-live?`, `:outside`, `:names-hers?`, `:voice-counts?`, `:record-of`, `:base?`, `:lane`, `:base-lane`, `:id-lane`, `:kind-words`, `:points-on-change?`, `:changes-the-policy?` | the defaults, with `:outside`, `:base?` and the lanes from the frame |
| F `allowed` | `:table`, `:ceilings`, `:close-takes`, `:stale` `:latest`, `:who-may-make-a-lane`, `:holds-the-right?`, `:lent-the-right?`, `:signed-in?`, `:person-of`, `:kind-of` | `:stale :latest`; `:signed-in?` and `:person-of` from the copy and the item; the rest the defaults |

The module fixes none of these by being built beyond what the table says:
each is still a value passed in.

**Design section 2.4 against `R4/mend-report.md`.**

- An item's id made from its act's id and its index: built (`ids/item-id`).
- An agent's id that holds its person: the store's form (`:whose-agent`).
- The clock reads the taken acts of the fixed path with their kind: **not
  built in H1.** The join writes `[:clock root]` but reads no kind, so law
  21's removal by silence and the timers are not judged as the Lean judges
  them. This is the largest group of differences left (below).
- The makers hold the standing lends with the person at their root: the
  copy's `[:makers h]` holds rights only; lends are not folded.
- Keys the join reads beyond section 2.4: `[:first-item]`, `[:first-state]`,
  `[:fixed-held]`, `[:ways-ever]`, `[:open]`, `[:replaced id]`,
  `[:counted place root]` (a run), `[:rows place cell]` (a run),
  `[:held-by holder kind]` (a run), `[:policy k]` and the copy's
  `[:copy k point]`.

### Step 2: what was built

- `src-store/softland/store/gate/seam.clj`, the frame. One step for every
  edition, in the Lean's `Line.answer` order: A's check (`declaration/check`;
  a stray gets no answer and no id, a refusal at the door is answered in
  its word and holds no id); the id's record (the same thing again is
  `again` with the kept answer, another thing under a used id is `used`);
  the point; a stamp ahead of the task's copy of the base fails the record
  (`[:fail :ahead-of-the-copy]`), and so does a rules edition the table
  does not hold (`[:fail :edition-not-held]`); then the edition's judge in
  rounds of reads (`needs` → reads → `judge`), under the ceilings 32 rounds,
  1,024 reads, 256 entries of a run; then the writes. Reads come in five
  shapes: `[:entry k]`, `[:at-or-below k n]`, `[:first k n]`,
  `[:last k n]`, and `[:base k]` (the copy at the point's base). `writes`
  turns a taken act's effects into puts, with the folds; it is one
  function of the code, the same for every edition.
- `src-store/softland/store/gate/join.clj`, edition 1 as a value
  `{:edition 1 :needs :judge :copies :pin nil}`. Its judge joins B, C, D and
  F in the Lean's `judge` order: live (D's `live`, then law 59's "may she
  name it", read only from the ids the act stands on, as the Lean's
  `namesSee`; then the voices it counts), placed, standing (sign-in, the
  first seat at deploy, a making act whose lane id must be the hash of its
  maker and pick, birth, then each start and end through B, C and F), the
  code's refusers, then F's levels (policy, close, limit, rule). It reads
  through keys only and names no table.
- `src-store/softland/store/gate/join_forms.clj`: the store's forms put
  into each build's own forms, and the core's form for the harness.
- `src-store/softland/store/record/in_memory.clj`, rewritten: the record in
  memory as plain maps (ids, line, things, entries, runs, index, the copy),
  its five reads and its puts.
- `test-store/softland/store/seam_proof.clj`: the sentences below.
- `test-store/softland/store/step_conform.clj`: sentence 15, G's
  histories through `seam/step`. It is committed failing; H1 continued is
  the part that makes it pass.

### The sentences

**Seam proof** (`clojure -M:store -m softland.store.seam-proof`): 12 of 12
PASSED, each shown red by breaking its one rule (`after-seam-proof.txt`):

1. 6: the same act sent twice is one row and one answer.
2. 6: another thing under a used id gets its own word and changes nothing.
3. 6: a thing whose id is not its sender's is refused and uses no id.
4. 6, the red case of K332: an act whose id was made for another lane is
   refused and uses no id.
5. K280: a making act whose lane id is not the hash of its maker and its
   pick is refused.
6. B9: a cover of one exact act is used up by the act it lets through.
7. Law 59 (the V-report's third check): a voice that names no ownership of
   hers is refused.
8. 3: a record stamped ahead of its task's copy fails, and is judged once
   the point has arrived.
9. 7: a refused act changes nothing but that its id is used; only a taken
   act moves a clock.
10. The rounds of reads stop at the ceiling, and the act is refused in the
    code's name.
11. A record whose rules edition the table does not hold fails and writes
    nothing.
12. 19: edition 1 names no table.

Two of the reds (11 and 12) replace a whole function (`seam/step`,
`slurp`) instead of breaking one rule inside it; they show the proof can
fail, not much more.

**Sentence 11, the act door, at A's last commit (`decf56db`, "A2c done"):
PASSED**, 906 histories, 10,698 acts, 10,132 the same, 0 differ; sentence
8's 23 histories, 58 the same, 0 differ (`sentence-11.txt`). **Shown
red**: with the stray test's sender check taken out of a copy of A's
`declaration.clj`, 419 acts differ and it fails (`sentence-11-red.txt`).
The one change `R5/A2-report.md` names in `a_door.clj` was already made
by the harness's change T7 (`65fbfa12`, `ns-resolve` of
`declaration/rule-checks`), so nothing was edited there.

**Sentence 15: FAILED** (`sentence-15.txt`, seed 20261215, 10,000 acts):

| Set | Histories | Not in the store's form | Differ | Acts the same before a first difference |
|---|---|---|---|---|
| Sentence 8's pairs | 550 | 217 | 36 | 975 of 1,021 |
| Sentence 9's drawn histories | 906 | 879 | 2 | 250 of 261 |
| The base's first acts | 200 | 10 | 2 | 658 of 660 |
| Drawn in the store's form (H1's own) | 904 | 783 | 9 | 1,170 of 1,216 |

At seed 1 before this session's last fixes it was 78 histories differing;
the run at G's seed first crashed (a challenge item reached C's timer with
no time), which is mended.

What is left, by group, for the 38 first differences of the pairs and
the base (`diffs-8.txt` lists each; the 11 of the drawn sets fall in the
same kinds, as `sentence-15.txt` counts them):

1. **Law 21, the clock** (7: `timed-0-100`, `timed-100-110`,
   `clock-end-remove-5`, `capture-10`, `revoked-recW`, `g-f002Twin`,
   `g-f002Twin-2`): an owner state that removes seats by
   silence, which the Lean takes and the join refuses as not backed. The
   join does not read the clock's taken acts by kind (step 0 above).
2. **A's door words against the Lean's order** (8: `key-in-lane`,
   `key-in-unmade-lane`, `e4b-roadB5Guard-2`, `b132`, `b142`,
   `e3-readFable1Red-3`, `g-f006Red`, `e3-k276Guard`): the door refuses
   for its form or its rules (`:place-only-in-the-base`, `:empty-act`,
   a form fault) before anything is judged, so the answer is the code's;
   the Lean asks `Backed` first and answers `backed` when the act is both
   ill-placed or empty and not backed. Either the frame hands A's rule
   words to the edition to place in the Lean's order, or these words are
   a difference the harness should hold apart. This is a choice of design
   for H1 continued, not made here.
3. **Taken by the Lean, refused by the join** (14): the end of a
   permission given from everyone (`readNeon5_d6_giverFromEveryoneCannotEnd`
   and `-2`), lends (`readFable1LendTwin` and `-2`, `g-f014RedOwn`), rows
   and a lane (`e3-k309Red`, `readFable4Twin`, `readNeon7Twin`,
   `readFable1Red`, `-4`, `readFable1Twin-2`), a key (`roadB4Twin-2`),
   ends (`roadB4Red-2`, `-3`). Not yet traced one by one.
4. **Refused by the Lean, taken by the join** (6): a limit counted
   (`g-f027Red`), the policy on making a lane (`readFable3Red`), a voice
   and an "I am here" after another (`signed-voice-after-here`,
   `drop-rec1`), a row (`g-f021Red-3`).
5. **Refused by both, in other words** (3: `f-aWriteNeedsTheRightToWrite`,
   `readNeon5_d6_agentGiveFromEveryone`, `readNeon5_d6_agentWritesOnEveryone`):
   live against backed, an agent and what everyone holds.

What the store's form cannot say, and so is set aside and counted (the
counts are in `sentence-15.txt`): a release, a hold, a vault, a stored
rule or global rule (these wait for a later edition in A's form), a cause,
a stored reaction, a row that names bytes, a cover of one exact act in the
harness's own form, a row, voice, "I am here" or challenge held by another
than its sender, a voice under no item, a voice on a content in no act's
form, an id sent again naming its items otherwise (the store makes an
item's id from its act's id), a start of an id already started, an owner
state of another slot. **Of G's 906 drawn histories, only 27 can be said
in the store's form**, so sentence 9's set tests little of the step; H1's
own drawn set (904, of which 121 can be said) was added for that reason
and needs a draw that stays inside the form.

### Every proof of the store

After H1, the same as before it: act, door, stands, voices, editions,
allowed, intents and cover-fence pass, and the new seam proof passes;
pure-proof, mends-proof, permission-proof and read-path-pure-proof fail
to compile (`record/rows.clj:219`, `gate/first_act.clj:102`: no var
`declaration/permission-value`), as they did at `085f8697` before H1
touched anything. The brief asks that a part be committed only when every
proof passes; these four failed before H1 and are H2's to replace, and
H1 is committed (as not done) so its work is not lost.

### Changes beyond the brief

- `proofs/compare/builds.edn` (G's file): `:A` pinned again from
  `c65e9157` to `decf56db`, A's last commit, with the SHA-256 of its four
  files, so that sentence 11 runs at A's last commit as the part asks.
- The pinned copies of A were written by a script (`git show` and a check
  of each SHA-256), since `proofs/compare/run copy` stopped on the old gate
  that no longer compiles.
- To show sentence 11 red, the generated copy of A's `declaration.clj`
  under `proofs/compare/out/builds/A/` was replaced for one run by a copy
  with the sender check taken out, then put back; `sha256sum -c` gave OK
  (`5f0c127b…`). Nothing of A's own was changed.
- `record/in_memory.clj` rewritten whole; its old users were already
  failing to compile.

### Choices made for someone who uses Softland

Each is a default of the code, said here so it can be turned:

- A row names no source in the store's form, so a row is written under
  what the act stands on: any id it stands on that gives write, and every
  cover of one exact act it stands on that reaches the row is used up.
- A sign-in way is named by its item's id (the sign-in's `:verifier`).
- A voice is given from her ownership among the ids the act stands on (the
  first such); with none, it is refused (law 59).
- A challenge names the seat's ownership of the person it challenges.
- A narrowing is held by the holder of the permission it narrows.
- A kind that lasts until replaced (a piece, a limit, the owner state)
  sits in one slot, `[0 0]`; an owner state replaces the state it stands on.
- A stray or malformed thing holds no id. So a thing re-sent under an id
  made for another lane is judged again each time, where the Lean holds
  the id once.
- The cap is read from its `:at-most`.
- The base's copy at a new point holds every entry of the policy written
  at that point.
- An item's stamp carries its act's door time: a part's point holds no
  time (law 7), and the timer reads the time a challenge was judged at.

### Lines for the builds' files (reported, not changed)

- B: `used-by` reads each write's `:src`; the store's rows name none, so
  the join passes the ids the act stands on as the sources.
- C: compares contents as values; the store's voices hold a digest, so
  the join maps the digest of the judged act to C's content.
- C (the V-report's third check): C reads her seat in the owner state the
  voice is given under; the join holds law 59 instead (seam proof 7).
- D: `placed?` and `live` hold; the "may she name it" of law 59 and the
  voices an act counts are held by the join, from the ids the act stands on.
- F: the code step holds only the ceilings; the Lean's other code
  refusers (the most an act holds, counted with what it stands on; a
  lawful owner state, per person; each ownership started is held by a
  person signed in, or the deploy's first owner, holding a key where the
  base or the state asks signatures) are held by the join. F's
  `seat-persons` needs `:person-of`.
- No build holds a birth's standing (the first seat at deploy, the making
  of a lane): the join holds it.
- G: its own `conform/join.clj` is unchanged; `step_conform.clj` takes its
  place for sentence 15.
- A: see group 2 above, the door's words before `Backed`.

### What comes to Sid

- **How many voices one act can count.** A's ceiling on `:stands-on` is
  1,024. But edition 1's `needs` reads four entries for each id an act
  names (`[:started id]`, `[:ended id]`, `[:narrowed id]`, `[:replaced id]`),
  and the seam's ceiling is 1,024 reads in all, so an act counts at most
  about 250 voices before it is refused for its reads. Worked out from
  the code, not measured. Either the reads ceiling or the keys of an id
  have to change for 1,024; that is H's to propose, not a number fixed here.
- No ceiling's number was changed from the design page.
- Nothing found where two laws, or a law and his ruling, cannot both be
  built.
- Nothing here changes what a depot holds; H1 has no depot. The fold keys
  listed under step 0 are entries in the tables beyond section 2.4.

### Not built here

The interpreter for stored rules, index folds and stored reactions, and
the core's runner; the store of bytes and the email vault; a lane that
chooses its speed; the readers' copy of the base's rows; a door's
signature and a void; the copy of the depots for a cut-over; the runtime,
the wire and the command line. All of Rama (H2), the read path (H3).
