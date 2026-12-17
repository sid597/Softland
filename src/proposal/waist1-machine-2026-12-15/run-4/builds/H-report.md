# Brief H: the report

Each part of `R5/S-brief-H.md` writes its own section here. A fresh session
of another model reads each part before act 1 (`R3/ROADMAP.md`, the cut of
16 December).

## H1: the seam and the join, pure (17 December 2026)

**Closed the same day by H1b: sentence 15 passes with 0 differences. Its
section is at the end of this page, and where the two differ it holds.**
What follows is H1 as it stood at `32e444b9`.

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
  built in H1; built in H1b** (`[:clock person kind]`, below). The join writes `[:clock root]` but reads no kind, so law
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

### H1b: closing sentence 15 (17 December 2026)

**Done.** Sentence 15 passes: 0 histories differ in every set, 1,327
histories and 10,972 acts compared at seed 20261215, 759 of those histories
drawn inside the store's form (the brief asks for 500). Built in one session,
no subagent, by `R5/H1b-finish-H1.md`. Kept output:
`/mnt/data/projects/research/softland/path2-module/h1b/`.

#### Sentence 15, green and red

`clojure -Sdeps '{:aliases {:cmp {:extra-paths ["proofs/compare/src"]}}}'
-M:store:cmp -m softland.store.step-conform 20261215 10000`

| Set | Histories | Not in the store's form | Compared | Acts | Differ | Differ, red run |
|---|---|---|---|---|---|---|
| Sentence 8's pairs | 550 | 217 | 333 | 1,012 | 0 | 8 |
| Sentence 9's drawn histories | 906 | 862 | 44 | 448 | 0 | 0 |
| The base's first acts | 200 | 9 | 191 | 662 | 0 | 0 |
| Drawn in the store's form, a lane already made | 515 | 74 | 441 | 4,982 | 0 | 12 |
| Drawn, a lane being made | 86 | 9 | 77 | 494 | 0 | 0 |
| Drawn, the base | 257 | 16 | 241 | 3,374 | 0 | 0 |

`sentence-15.txt`: PASSED. **Shown red** (`sentence-15-red.txt`): FAILED, 20
histories differ, with one rule of `join.clj` broken (law 21's clock holds
no challenge open). The broken rule was in a copy of `join.clj` put before
the source on the class path (`h1b/red/`), not in the source, so nothing had
to be restored; the green run above is of the source as committed.

**Other seeds.** Twelve more (11 to 22), each 40,000 acts: all PASSED in
their last run (`soak-*.txt`), 36,507 drawn histories compared; the store's
code did not change after the first of those runs, the harness did twice.
They were worth it. The first six seeds had found 8 differing histories in
about 18,000: 5 came from four faults of the store that no pair and no small
draw had reached (below), 3 from the harness. So 0 at one seed of 10,000 acts is not yet much: a change to the
join or the folds should be run at several seeds of 40,000.

#### The other checks

- Seam proof: 20 of 20 PASSED, each shown red (`seam-proof.txt`). New: three
  for law 21 (a removal by silence is taken at the set time and not before;
  her taken act stops the clock, another's or a refused one does not; what
  the entries keep), and one each for an act that breaks a rule of the form,
  a change of the policy without T, a narrowing after a narrowing, whose an
  agent is, and an act that stands on a replaced limit. The red of law 59's
  sentence used to fail by throwing; it now fails by its answer.
- Sentence 11 at `decf56db`: PASSED, 0 differ (906 histories, 10,698 acts,
  10,132 the same; sentence 8's 23 histories, 58 the same).
- act 42, door 48, stands 19, voices 17, editions 19, allowed 13, intents 4,
  cover-fence 13: all pass, the same counts as at `32e444b9`.
- Not run: the four old proofs that did not compile before H1.

#### The 49, by what closed each

38 are named in the brief (25, 8, 3 and 2 below); 11 are of the drawn sets.

**Fixed in the store's code (25).**

- Law 21's clock (7): `capture-10`, `clock-end-remove-5`, `revoked-recW`,
  `timed-0-100`, `timed-100-110`, `g-f002Twin`, `g-f002Twin-2`. `writes`
  keeps `[:clock person kind]`: her latest act of that kind and the earliest
  challenge after it. The join reads, of the kinds that stop her clock, the
  entry of her latest act.
- A's rules, asked inside the edition (4): `key-in-lane`,
  `key-in-unmade-lane`, `b132`, `b142`.
- Everyone as a holder (6): `readNeon5_d6_giverFromEveryoneCannotEnd` and
  `-2`, `readFable4Twin`, `readNeon7Twin`, `readNeon5_d6_agentGiveFromEveryone`,
  `readNeon5_d6_agentWritesOnEveryone`.
- Whose agent the receiver of a lend is (3): `readFable1LendTwin` and `-2`,
  `g-f014RedOwn`.
- A further key signed by one she holds, and its ending (3):
  `roadB4Twin-2`, `roadB4Red-2`, `-3`.
- Whom an act is counted to, for the limit (2): `g-f027Red` and `-2`.

**The harness told the step something other than the history said (8).**

- What the base held at an earlier point and holds no more was not written
  as gone in the lane's copy (4): `signed-voice-after-here`, `drop-rec1`,
  `readFable3Red`, `g-f021Red-3`.
- A case whose ids name several lanes did not say which lane it is (4):
  `readFable1Red`, `-3`, `-4`, `readFable1Twin-2`.

**The store's form cannot say it, so it is counted apart (3).**

- `f-aWriteNeedsTheRightToWrite`: a row written under an id its act does not
  stand on. A row of the store names no source. The Lean says `live`, the
  step would say `backed`; both refuse.
- `k309Red`: an act that starts an item under an id the base already holds.
  The store makes an item's id from its act's id.
- `roadB5Guard-2`: a key held by another than its sender. The store's key
  has no holder; it is its sender's.

**Form faults, kept at the door (2): `g-f006Red` and `e3-k276Guard`.** Each is
a lend to `:system`. The form's holder is a person, an agent, a run or
everyone, so A refuses it (`:payload-not-of-its-kind`), and it holds no id.
The Lean judges it and says `backed` (`payloadOk`: `.lent => st.holder !=
.system`). The door's check was not weakened. The run prints both under
"refused at the door"; they are not counted as differing.

**The 11 of the drawn sets** were the same kinds, and closed with them.

The same line of the run counts the other acts where the door refuses and the
Lean refuses in another word: in the pairs, two strays (`readNeon10Red`,
`readFable1Red-4`); in the drawn set, five strays and four owner states with
T 0, which the form does not have (`s441`, `s209`, `s670`, `s175`). A thing
the Lean takes is never passed this way: it is a difference.

#### Faults of the store beside the 49, all fixed

The new draw found them, but for the second half of 5 and of 8, which were
read in the code.

1. A second narrowing could give back the right to give that the first took
   away (law 26): the fold joined two sets with `and`.
2. A permission whose source had ended could still be narrowed.
3. An act that stood on a limit which a newer one had replaced was taken.
4. An owner who had left could still send a voice that stood on nothing
   (law 59). It counted for nothing, but it was taken.
5. With two records of one agent, ending one forgot whose it was; and a
   second lend of the right to make lanes to one agent wrote over the first.
6. A removal of two silent owners was refused when one had challenged the
   other: her challenge was read as her answer.
7. An act that T must back was judged by an error, not an answer, in a line
   with no owner state.
8. At H1 a person's first key after deploy was refused, and by the code (read,
   not run) a change of the policy passed without its voices. Both now hold.

#### What changed in the shapes (for H2 and H3)

- New entry `[:clock person kind]` → `{:position n :challenge {:id :holder
  :position :time}}`, for seven kinds: here, voice, challenge, owner act,
  close, taking back, other. The design page says six; `other` is an act on
  the fixed path that is none of them, and stops the clock too.
- `[:policy [:agent x]]`, and so the copy's `[:agent x]`, is now a list of
  `[person id]`, one for each live record, and empty when there is none. It
  was a person or `:gone`.
- `[:policy [:makers h]]` holds `[holder person id from]`: a lend stands while
  the right it is lent from does.
- A row of the line has `:broken`, the words of the form's rules it breaks.
- `writes` is also given the act's sender and which ends were used up.
- The step takes A's answer through `seam/arrive`: form, ceilings and strays
  are refused at the door as before; an act that breaks only one of the ten
  rules of `act/rules` is judged, holds its id, and is never taken.

#### Changes beyond the brief

- The join also judges what the new draw can say and H1 did not: a hand and
  its end, a right to make lanes and its lend, recording an agent and ending
  the record, a leave for a new first key, a change of key in one act.
- An owner state's voice defaults and its stop word are kept and read.
- `test-store/softland/store/step_draw.clj` is a new file: the generator
  that draws inside the store's form. 88% of its histories can be compared;
  H1's draw could use 13%.
- The harness lets an act be sent again, and has its own reading of the
  Lean's digest (see G below).

#### Choices made for someone who uses Softland

Each is a default, said here so it can be turned.

- `:anyone` and `:anyone-signed-in` are judged as one holder, everyone. The
  word she wrote is kept beside it (`:everyone-as`).
- The only stop word in the form is "any taken act on the fixed path", so all
  seven kinds stop the clock.
- The judge reads the latest 8 leaves of a person, and the latest 256 items
  counted to her in a part. A limit above 256 would therefore be undercounted:
  no check refuses such a limit yet.
- A voice lent to an agent can be written in an owner state, and is kept, but
  no build judges one: such a voice is refused.

#### Lines for the builds' files (reported, not changed)

- A: none needed. The step reads `act/rule-checks` and
  `declaration/with-texts`, both private; a public way to ask "form only" and
  "rules only" would be cleaner.
- C: when an act switches signatures on, C asks a key of every owner. Law 16
  asks it "when she is seated", and the Lean only of ownerships the act
  starts. The join tells C that each holds one and asks law 16 itself. So an
  owner with no key can be in a lane where signatures are switched on, and
  can then send nothing on the fixed path until she adds one.
- C: has no check for a leave; the join holds it. C's clock reads the holder
  of later items; the join hands it only the challenges that are open.
- F: its table has no `:whose` for a record of an agent; the join gives it.
- G: `conform/join.clj`'s `lean-digest` and `digest` throw when a list of
  ended ids mixes numbers and texts (seed 18, `b90`).
- The list of the clock's kinds is written twice, in `seam.clj`
  (`clock-kinds`) and `join_forms.clj` (`fixed-acts`): an edition may not
  require the seam. One must not change without the other.

A fresh session of another model should read H1's and H1b's diff before
act 1.

## H2: the tables, the two gates, the door's read, the second run (17 December 2026)

**Done.** Sentences 1 to 8, 11 to 14 and 16 to 21 pass, each shown red, and
15 still passes. All of it was run on Rama's in-process cluster on this
machine or with Clojure alone; nothing on a real cluster. Two sentences are
held in a reading that is said below (3 and 20).

Branch `path2/module`, worktree `/mnt/data/projects/Softland-path2-module`,
from `b3d37448`. Code: `523ffb73` and `6e337144`. Kept output:
`/mnt/data/projects/research/softland/path2-module/h2/final/`.

A session does not judge its own build: a fresh session of another model
reads this part before act 1.

### Where the build leaves the approved page

1. **An act whose base point is not on its task yet waits in its lane. It is
   not failed.** The page (5.1) takes "fail and run again" and names "park the
   lane" as the road if the guard ever fires. On Rama 1.6.0 the first road
   cannot be built. Run on 17 December, in process:
   - A throw ends the worker (page 5.2 says so). After the third end within a
     moment Rama's supervisor stops starting it, so the base never brings the
     point.
   - A batch that is failed without a throw runs again after what stood
     behind it. 26 to 28 lanes of 48 were judged out of order, in 4 rounds of
     4. A second run would then give other rows (law 4).
   - An event that waits for the point lets the next record of its batch in:
     39 to 47 lanes of 48 out of order.
   - What is built: the early act goes into a durable run of its lane, and the
     lane's later acts behind it. Each task looks twice a second and judges in
     order what can be judged (`module/waiting.clj`). 0 lanes of 48 out of
     order in 3 rounds; in each the gate met an act that was too early more than
     1,100 times.
   - It is better than the page in one thing: only that lane waits, where the
     page let the whole task wait.
   - So sentence 3 now says "waits in its lane" where the brief says "is
     failed". The rest of it holds as written.
2. **A second run on another number of tasks is a microbatch topology** (page
   4.4 says one hop keeps a lane's order). In a stream it does not when a
   batch fails. Another number must be a power of two; Rama takes no other.
3. **Both gates of a second run may start at once** (page 4.4 needs the base's
   first). The order of the page is still the shorter wait, and is run too.
4. **A cell is one value** `[:cell part [entity key]]`: its latest row, and how
   many live rows count to whom. H1 read up to 256 rows for each cell that an
   act replaced in, and one act of 1,024 such rows took 4.4 s in memory with 30
   rows in a cell. It now takes 0.07 s, and the count is exact past 256 rows.
   This is what the page's section 7 already says ("the judge reads the cell's
   one entry").

### What was built

- `record/tables.clj`, `record/keys.clj`: six tables for each gate, the copy
  on every task, and two for what waits: 15 in all. `keys.clj` is the one place
  that knows both the seam's forms and the tables' keys.
- `gate/seam.clj`: the seam can be stopped at each round of reads, so one code
  runs against the tables and against memory.
- `gate/rules.clj`: the table of rules editions. A gap throws where the module
  is defined.
- `module/walk.clj`, `waiting.clj`, `streaming_gate.clj`,
  `microbatch_gate.clj`, `door_reads.clj`, and `module.clj` around them.
  `module/README.md` says how one act goes, what fails how, how to start a
  second run and what a launch must set.
- Proofs: `gates_proof`, `second_run_proof`, `weight_proof` (cluster);
  `pins_proof` with `editions/edition_1.edn`, and 7 more sentences in
  `seam_proof` (pure); `hand.clj` and `cluster_hand.clj` are what they share.

### The sentences

| Sentence | Proof | What it was run on |
|---|---|---|
| 1 | the verdict below | read, with file and line |
| 2, 3, 4, 6, 7, 8, 11, 12, 13, 14, 16, 21 | `gates-proof`, 13 of 13 | 32 tasks, 8 threads, 2 workers; 10,717 things of lanes, 757 of the base, 401 base points |
| 5, 17, 18, 19 | `second-run-proof`, 4 of 4 | 32 tasks and 8 tasks; 2,976 things of 48 lanes, 159 of the base |
| 20 | `weight-proof`, 1 of 1 | 32 tasks |
| 15 | `step-conform`, 10,000 acts each | seeds 3, 11, 27, 41, 58, 63, 90, 20261215: 0 differences |

Each of these prints `PASSED`, and `FAILED` with its rule broken. Sentence 1
was shown red by the road that the page takes: with it, items 7 and 13 of the
verdict fail, for the runs above.

What holds most of them is one comparison: after all the traffic every table
on every one of the 32 tasks is read and held to what the pure step makes of
the same two depots. No difference, two worker crashes in the middle of an act
among it. The count of strays alone is "at least".

- **3 and 4.** On `Store` no act of 10,000 waited, while the base went through
  347 points. Rama commits a batch on all tasks within milliseconds, so a door
  that reads another task is not caught there. `Uneven`, a module of the proof,
  holds one task a point behind: the wrong door's act and the ten behind it
  waited, ten of another lane on that task did not, and 300 lanes whose point
  never comes held up nobody.
- **5.** The second module had the first written to while it followed. With both
  gates started at once, workers also went down in the middle of two acts. No
  difference in any of the four runs.
- **19.** A second edition in the proof adds a key of the base and a key of the
  lane. Nothing under `module/` changed.

### Sentence 20: the two times

The limit is 3 s, a tenth of Rama's 30 s for a phase.

| What | Slowest |
|---|---:|
| A lane's act: 1,024 permissions given on from 1,024, with 1,024 ended | 848 ms |
| The next: an agent's 1,024 lends from 1,024 lends | 427 ms |
| 18 MiB of text in 1,024 rows | 142 ms |
| A base act that changes 1,024 pieces, with its copies on 32 tasks | 358 ms |
| A thing over one of A's eleven ceilings | middle run at most 2.9 ms, slowest 10.5 ms |

- **The reading.** "Over a ceiling" is held for the eleven ceilings that the
  gate asks first. Brief A has two more, on the bytes of the values' texts
  (1 MiB a value, 18 MiB an act), and asks them when it has made the text.
  Those refusals take **77 and 63 ms** in the middle run, 107 and 68 at the
  slowest. The proof prints them and does not hold them to 10 ms. Only a thing
  that no door let in costs a gate this.
- A refusal is held by the middle of 11 runs. One run in some ten met a stop
  of the JVM; the slowest of any was 10.5 ms.
- **Assumed:** warm tables. An act at the ceiling of 8,192 reads on a disk that
  must be asked each time (0.3 to 0.5 ms a read) would take 2.5 to 4 s in
  reads alone. That is over the 3 s and far under the 30. Not run.
- Some thirty forms of act were timed in memory to find these. An owner act
  with 640 seats and 640 voices took 0.13 s.

### The `rama-pitfalls` verdict of the module as built

Files are under `src-store/softland/store/`.

1. **Event boundary and hop retry: PASS.** A lane's act is one event: no
   partitioner stands between the source (`module/streaming_gate.clj:66`) and
   the last write (`walk.clj:104`, `decide`). The base's act is one event, then
   `|all` for the copies (`microbatch_gate.clj:77`, `:90`), and a microbatch
   commits both or neither. The hop of a second run
   (`streaming_gate.clj:56`) is before the first read.
2. **Side effects: N/A.** No gate appends, calls out or starts anything.
3. **Ownership: PASS.** Each gate writes only its own tables; the copy is the
   base's gate's. The door's reads write nothing.
4. **Back-arrow: PASS.** The door appends and then reads; nothing outside Rama
   is asked by a topology.
5. **Ids: PASS.** None is made in a topology. The row of a thing with no id is
   numbered by its content (`gate/seam.clj:455`), so a second run gives the same
   number.
6. **Ack: PASS, with what it says.** `:ack` on the lanes' depot says that the
   act was processed: its answer is there, or it waits. `:append-ack` on the
   base's says only that it is in the depot.
7. **Stream or microbatch: PASS.** Lanes are a stream, for the few
   milliseconds; a repeat is found by its id. The base is a microbatch, as its
   copies must land on all tasks or none. A stream's order rests on no event
   waiting, and none does; only the base's gate has an event that never
   completes, for a rules edition that is not held (`microbatch_gate.clj:74`).
8. **Proxy paths: N/A.** None here. `pstate.proxy.limit` is set for H3
   (`module.clj:47`).
9. **Bounds: PASS.** Every growing run is stored entry by entry
   (`record/tables.clj:17`). Each read of one names its count. Lists kept as one
   value stop at 256 (`gate/seam.clj:77`, `:256`). What waits has no bound: a
   lane whose point never comes goes on growing, as its depot does.
10. **Hash and locality: PASS.** Both depots partition by `:lane`
    (`module.clj:70`, `:71`); tables are keyed by lane on the same task, and
    every lane's keys were found on its own task alone. A thing with no lane
    is counted on the task where it lands.
11. **Task globals: N/A.**
12. **Policy and outcomes: PASS.** Standing and the policy are judged in the
    event. Each act has a row with its word.
13. **Lifecycle and duplicates: PASS.** An id is judged once; another thing
    under it changes nothing. An act leaves the waiting run in the event that
    judges it (`waiting.clj:90`).
14. **Poison records: PASS, with one limit.** 23 kinds of hostile thing were
    appended to each depot without a door, and both gates went on. A throw in
    the judge refuses the act (`gate/seam.clj:101`). The limit is the page's: a
    thing too deep for Rama's own reader ends the worker before any code here.
15. **Runs: PASS.** All proofs above, through the door and Rama's client.

**OVERALL: READY-TO-CODE** (the module as built).

Residual risks: a record that no door made can make its own lane wait for ever
(law 58); the load on the machine's memory at a launch (below); the read path
(H3) is not in this verdict.

### How far each claim reaches

- **Run, in process, Rama 1.6.0:** everything in the table above. Two workers
  in one process are not two nodes.
- **Run by others, on two nodes** (`R4/night/two-nodes.md`): a batch that
  failed for want of a copy kept the order of every lane.
- **Read in Rama's docs, not run by itself:** that a microbatch is all or
  nothing on every task. The crash at the base's gate agreed with it.
- **Derived:** that what waits survives a worker's end at any moment. Run for
  two moments on each number of tasks.
- **Not run:** a real cluster; a launch for real data; the module's 15 tables on
  two nodes.

### Beyond the brief

- The gate no longer takes a digest of a thing over a text ceiling, which
  halves that refusal.
- `answer-by-act-id` tells a thing's sender the word when it was refused for
  its form, though such a thing holds no id. It says no position in the line
  (law 36).
- Bugs of H1 found and mended: a chain of 32 gives was refused; F's byte
  ceilings counted the text of a text; a limit above 256 was never reached.
- H1's harness took the wrong lane id when two makers tried one lane (seed 27).

### Choices made for someone who uses Softland

Each is a default, and can be turned.

- She has signed in when the base took an act of hers in her own record
  through a live way. The email vault is not built, so nothing else can say it.
- A person can have 256 live keys, one agent's person 256 records of it, and
  the policy 256 sign-in ways.
- A lane that waits is looked at twice a second.
- A refused act is kept up to 256 KiB, or 32 MiB for one with standing.

### Lines for the builds' files (reported, not changed)

- **A:** `declaration/check` makes a text of up to 1 MiB before it asks its two
  text ceilings. `rules-edition` is a constant, so the door always stamps 1. The
  door makes two round trips for each send; `door-read` gives all it needs in
  one.
- **D:** refuses an edition that it lacks; the gate makes the act wait.
- **`bin/land:35`:** has `--tasks 8`. The store's launch needs 32, and no launch
  file says so yet.
- **Launch:** `worker.max.direct.memory.size` has to be set at the launch and at
  each update. 32 tasks with 13 tables failed at Rama's default; this module
  has 15. What value is enough for 15 is not known.

### What comes to Sid

1. **The base's only owner can end her only key with one act.** The act is
   taken, and the Lean agrees. After it nobody can sign in the base, so no
   policy can ever change again. Recommendation: refuse an act that leaves the
   base with no owner who holds a key. It matters more with a root key on a
   stick.
2. **Waiting in place of failing**, as above: it changes a row of the page that
   he approved.
3. **Numbers changed from the page or new:** the reads of one act, 8,192 (page:
   1,024, at which an act could count about 250 voices); a list of the policy,
   256 (new); the persons kept apart in one cell, 256 (new); the longest chain
   of lends, a ceiling of 8 in the code (page: 16, with 8 as the policy's
   default), so a policy that says more than 8 changes nothing.
4. **How many voices one act can count:** 1,023, beside the owner state it
   stands on. With 640 it made 2,577 reads, so 1,023 stay under the ceiling.
5. **Inputs that the build now fixes** and that no one has decided: the latest
   row is the one a write must name; one owner alone may give, and end an
   ordinary permission; an act that does nothing is refused; a chain of lends
   ends at 8 unless the policy says less.
6. **A signature that nobody asks for is not looked at.** An act signed by a
   revoked key is taken where no signature is needed (law 32 asks one on the
   fixed path alone). The row says nothing of it.

### For H3

- **Superseded, left in place:** `record/rows.clj`;
  `gate/{chain,decision,first_act,stamp,walk}.clj`; the read path's `acts`,
  `answer`, `lanes`, `query` and `sources`, and `read_path.clj`; the proofs
  `module`, `run_again` with its fixture, `pure`, `permission`, `mends`,
  `read_path` and `read_path_pure`; `gate_measures`, `read_measures`,
  `permissions.clj`, `line_statements.clj`. They are about the module before
  this one and were not run.
- **Callers that no longer fit:** `src-runtime/softland/runtime/{main,seam,sign_in}.clj`
  and `src-server/softland/server/{main,module,seam,sign_in}.clj`. An act that
  waits has no answer, which a caller has to bear.
- **Not built:** the read path; a person's rights by part for a read; the
  READMEs but `module/README.md`; `src-store/MODEL.md`. `MODEL.md` and
  `src-store/softland/store/README.md` still describe the old module.
- The clock's kinds are still written twice (`seam.clj`, `join_forms.clj`).

## H3: the read path, the pages, every proof (17 December 2026)

**Done.** Sentences 9 and 10 pass, each shown red. Every proof of the store
passes on the code as committed. All of it ran on Rama's in-process cluster on
this machine or with Clojure alone; nothing on a real cluster.

Branch `path2/module`, worktree `/mnt/data/projects/Softland-path2-module`,
from `1ddb670f`. Kept output:
`/mnt/data/projects/research/softland/path2-module/h3/final/`; the costs of
reads: `h3/cost.txt`, made by `h3/cost.clj`.

A session does not judge its own build: a fresh session of another model
reads this part before act 1.

### What was built

- **The index** (`record/tables.clj:36`, `gate/seam.clj:442`): what a reader
  asks for is found without reading the line. For each lane: what is live in a
  part, what was ever said there, the refused acts, and which parts hold rows
  that went stale. Every row in it carries its part's *rights point*: the last
  place in the line at which a right to that part began or ended.
- **One question to one lane** (`module/lane_reads.clj`, the query
  `ask-a-lane`). It looks whether she may see and reads what she is given in
  one turn on the lane's task, so both are of one point of the line.
- **Who may see** (`gate/sight.clj`): one rule, used for a read asked once and
  for a live one. It is in the table of rules editions.
- **The questions** (`read_path/query.clj`, `lanes.clj`, `answer.clj`): facts
  of parts through layers, live or at a past point; and one lane's own matters:
  every row a part ever had, what one party holds, what came of an act, the
  refused acts, and whether the lane is made, closed and whose it is.
  `src-store/MODEL.md` and `read_path/README.md` say each with its answer.
- **Live reads and the fence** (`read_path/live.clj`, `read_path.clj`). A row
  that is pushed is given only when she was found to see the part at a point
  of the line that is not before the row's rights point. When a right to the
  part moves, she is looked at again before anything more is given. A look
  that fails or is late, or a push that ends, ends the read with a word.
- **The pages:** `src-store/MODEL.md` (new text), the part of
  `src-store/README.md` above its first "Decisions of" section, and the
  READMEs of `softland/`, `store/`, `gate/`, `record/`, `read_path/`, `module/`
  and of the proofs. The "Decisions of …" sections are byte for byte as they
  were (checked by digest).

### The sentences

| Sentence | Proof | What it was run on |
|---|---|---|
| 9 | `read-path-proof` | 8 tasks; 610 queries against the record in memory: no difference, 305 of them with something left out |
| 10 | `read-path-proof` | 200 races of five kinds; 265 writes taken before the end, 535 after; 0 of the 535 given |
| 1 to 8, 11 to 14, 16 to 21 | `gates-proof` 13 of 13, `second-run-proof` 4 of 4, `weight-proof` 1 of 1; sentence 1 is the verdicts | run again: the seam and the tables changed |
| 15 | `step-conform`, 10,000 acts each | seeds 3, 11, 27, 41, 58, 63, 90, 20261215: 0 differences |

Each prints `PASSED`, and `FAILED` with its rule broken. With no fence, 40 rows
written after the end were given, in 24 races. In half of the 200 races
the news of the right's end is held back 25 ms, so that the fence and not luck
is what holds. The counts of the races differ a little from run to run; these
are of the run on the code as committed (`final/read-path-as-committed.txt`).

Four sentences more in `read-path-proof`, each shown red: a live read follows
(8 reads through two layers during 60 acts end as a read asked once); one
through a lane and the base follows the base's batches (12 gives and ends, 0
given after); a read past a bound says so and holds nothing; a read that could
not be told of an end does not stay open.

The pure proofs all pass: act, door, stands, voices, editions, allowed,
intents, cover-fence, seam, pins, and read-path-pure (15 sentences, written
anew).

**Two sentences changed their text.** A refused act now also leaves the two
entries by which it is found again (law 36). Sentence 7 of `seam-proof` and of
`gates-proof` say so and hold exactly those two. The pin of edition 1 was
written anew for the index; the counts of its verdicts are what they were.

### The times

Sentence 20's limit of 3 s still holds. With the index these six acts took 3
to 24% longer, each measured in one run of the proof before and one after:

| What | H2's code, same day | Now |
|---|---:|---:|
| 1,024 permissions given on from 1,024, 1,024 ended | 880 ms | 905 ms |
| An agent's 1,024 lends from 1,024 lends | 439 ms | 460 ms |
| 1,024 rows on 1,024 permissions | 135 ms | 159 ms |
| 1,024 rows, each in place of another | 115 ms | 143 ms |
| 18 MiB of text in 1,024 rows | 144 ms | 162 ms |
| A base act of 1,024 agents, copied to 32 tasks | 358 ms | 387 ms |

Those are the slowest runs. A refusal over one of the eleven ceilings takes at
most 2.9 ms in the middle run, 9.3 ms at the slowest; the two on the values'
text 81 and 64 ms, as H2 said.

What a read costs, round trip, in process, 4 tasks, warm tables:

| What | Middle | Slowest |
|---|---:|---:|
| One place | 1.1 ms | 4.4 ms |
| A page of 1,000 short rows, of 8,000 | 13 ms | 19 ms |
| A page of long rows, to the 16 million characters of an answer | 559 ms | 582 ms |
| The same, the question alone | 234 ms | 246 ms |
| What she holds: 64 of 300 | 2.9 ms | 8.6 ms |
| The look at a right, for 32 live readers at once | 1.3 ms | 5.7 ms |
| From the door's send to her function | 12 ms | 55 ms |

So the dearest read holds a lane's task for some 0.2 s, and every other lane of
that task waits as long. It is a quarter of what the heaviest act costs.

### The `rama-pitfalls` verdict of the read path

Files are under `src-store/softland/store/`. This is the part that H2's verdict
left out; the gates' stands, but for the index, which is said here.

1. **Event boundary: PASS.** The query is one event between `|hash`
   (`module/lane_reads.clj:69`) and `|origin` (`:75`), with no yield. The index
   is written in the same event as the judged act's other writes
   (`gate/seam.clj:710`), so no index entry is seen without its act.
2. **Side effects: N/A.** The query writes nothing.
3. **Ownership: PASS.** Each gate writes its own index
   (`record/tables.clj:36`). The read path writes no table.
4. **Back-arrow: PASS.** A read appends nothing. What the client holds for a
   live read is made from pushes and looks, and is gone when the read ends.
5. **Ids: PASS.** None made. A live read's number is a counter of the client
   and is never stored.
6. **Ack: PASS, with what it says.** A read makes no promise about an act that
   was just sent. After `:ack` on the lanes' depot a read sees the act,
   unless it waits for its base point. After the base's `:append-ack` it may
   not yet.
7. **Stream or microbatch: PASS.** One question serves both gates; a row of
   the base reaches a live reader when its batch is committed.
8. **Proxy paths: PASS.** Each path names one lane and one run or entry
   (`read_path.clj:189`), never the root. A push is closed when its last read
   leaves (`:252`), also when it opens only after that (`:216`). One that Rama
   ends also ends its reads (`:386`). Open reads and pushes are 0 and 0 after every section.
9. **Bounds: PASS.** Every read of a run names how many
   (`lane_reads.clj:30`, `:35`). A question ends after 200 rounds or 8,192
   reads (`read_path/lanes.clj:286`). A live read has a most of rows and is
   ended when it outgrows it. A client has a most of pushes on a table, under
   Rama's own limit (`module.clj:49`).
10. **Hash and locality: PASS.** A question goes to one lane, so to one task.
    **A limit:** every read of the base goes to the base's one task.
11. **Task globals: N/A.**
12. **Policy and outcomes: PASS.** Sight is judged on the lane's task, from the
    tables. The client withholds what is late and can never grant. A part
    that she may not see is said with one word, the same as for a part that is
    not there.
13. **Lifecycle: PASS.** A read that ended stays ended
    (`read_path.clj:290`); a late push or look after it changes nothing.
14. **Poison: PASS.** A question is checked at the caller and again on the
    task; a throw there becomes an answer (`read_path/lanes.clj:289`) and does
    not end the worker. No call of the read path throws.
15. **Runs: PASS.** The proofs above, through the door and Rama's client.

**OVERALL: READY-TO-CODE** (the read path as built).

Residual risks: reads of the base all fall on one task (road A,
`R5/later.md`); a page of long rows holds a task for some 0.2 s; a reader whose
network is slow has its pushes kept by Rama, with what bound is not known here.

### How far each claim reaches

- **Run, in process, Rama 1.6.0:** all in the tables above. "One turn is one
  state of the task" was read in Rama's docs and agreed with the runs.
- **Not rested on:** the order in which Rama brings pushes of two paths. The
  fence holds in any order; its pure proof draws the orders.
- **A push that Rama ends** was handed to the code by the proof. Rama itself
  was not made to end one.
- **After `leave` returns** her function can still be called once, with one
  change that was on its way. It is a change that she was allowed.
- **"Nothing is given"** is about what the read path tells its caller. What a
  page has already shown to her is the caller's to take away; the read path
  says `{:anew}` or `{:ended}`.
- **Assumed:** a query sees the base's tables only as committed. The runs
  agreed.
- **Not run:** a real cluster, two nodes, a live read while its task moves to
  another worker, a disk that is cold, many clients at once.

### Where it leaves the page, and beyond the brief

- **Two pushes tell of rights, not one:** the part's and the owners', as a new
  owner state changes who sees every part.
- **Who may see, asked for many at once,** is worked out from a first look at 16
  permissions each. Who is not settled by it is named, and asked alone.
- **A person sees by her own right, and an agent by its own.** An agent does not
  see its draft lane by a lend that stands only in the base. The Lean's
  `maySee` says the same.
- A rules edition has a new key, `:sight`, so the second edition that
  `second-run-proof` makes has it too. What an act is judged by did not change.
- `on-base-gate?` (`module/door_reads.clj`) is public, as the query uses it.

### Choices made for someone who uses Softland

Each is a default, and can be turned.

- A read through several lanes stops at one that she is not shown, and says
  where. `:past-what-is-not-shown true` goes on past it.
- Where several rows stand at one place she is shown the newest, with the
  others named as a conflict. Up to 16 are given, and how many there are.
- A text over 65,536 characters is named and not sent, and is read by itself.
- An owner who asks for another's act by its id gets `:no-act-given`, though
  she may see its rows.
- The numbers of a read: 1,000 rows a page, 4,096 rows of a layer kept
  live, 18,000 pushes on a table, a wait of 10 s, and so on
  (`read_path/query.clj`, `default-numbers`). Whoever opens
  a read path can give others.

### What was moved

To `R5/superseded/`, with a README that says what holds its subject now:
`gate/{chain,decision,first_act,stamp,walk}.clj`, `read_path/{acts,sources}.clj`
and, of the proofs, `module`, `run_again` with its fixture, `pure`,
`permission`, `mends`, `gate_measures`, `read_measures`, `permissions.clj`,
`line_statements.clj`. They are of the module before this one; six of the seven
source files no longer loaded before H3 began.

What those proofs held and none holds now:

- that the lanes' gate retries a failed batch with what stood behind it
  (`:all-after`, `module/streaming_gate.clj:66`); the worker crashes of
  `gates-proof` and `second-run-proof` pass through it, and no red case names
  it;
- the door's wait numbers (`door/wait.clj`);
- how long it takes to strip zeros from a decimal (that it is right is held by
  `act-proof`).

### Lines for the builds' files (reported, not changed)

- **A:** names of moved files in `act.clj:64`, `door/declaration.clj:71`
  (`gate-measures`), `door/weight.clj:7` (`gate.decision`), `door/ids.clj:69`
  (`gate.first-act`). `door.clj:33`, `:129` and `door/README.md:71` speak of
  brief H as to come.
- **B, C, D, E, F:** "nothing in the module calls it", "wired into nothing" and
  the like are no longer true in `gate/{allowed,kinds,stands,voices}.clj` and
  `read_path/cover.clj`. They still are in `read_path/fence.clj` and
  `intents.clj`.
- **`deps.edn:40`:** a comment names `softland.store.module-proof`, which is
  moved.
- **`src-store/OPEN-QUESTIONS-rama.md:228`** links `read_path/sources.clj`, and
  three links in the "Decisions of" sections of `src-store/README.md` go to
  moved files. `R5/superseded/README.md` says where they are.

### For C2

`softland.server.seam` and `softland.runtime.seam` do not load on this branch.
The first did not before H3 (`declaration/ceiling` is gone with A's change);
the second needs `gate/first_act`, which did not load before H3 either.

- `first-act/system` is `:system`. `first-act/depot-at-making` is
  `softland.store.door.additions/depot-at-making`. The old making act is now
  three things: a lane's opening, an ownership, an owner state.
- `open`, `read-once`, `read-live`, `leave`, `open-count` keep their names, and
  a live read still tells `{:anew}`, `{:changed}` and `{:ended}`.
- `{:lanes [l]}` becomes `{:through [[l part]]}`. The part is always named.
- "Is the base made?" is `{:asks [:lane] :lane base}`.
- What someone holds is `{:asks [:held who] :lane l :asker …}`. It answers
  `{:lane :holder :held […]}`, with `:more true` when there are more. Each entry
  has `:id :kind :holder`, what it was given or lent from, `:part` and the
  rights; an ownership has its weight.
- `:stores-own-facts`, `:with`, `:from-lane`, `:points-at` and asking for acts
  by their stamp are gone.

### What comes to Sid

1. **Whether someone can read back the act that she sent.** The store keeps it
   whole. Law 39 says that what it was based on can be given back, and no
   question gives it: an act by its id gives who sent it, whether it was taken
   or refused, the word, its place, and what judged it. Recommendation: build
   it, for the act's sender and for those who see
   every part that it touched.
2. **Nobody can ask who may see a part.** What one named party holds can be
   asked, and a list of all who see a part cannot. It needs a run of its own in
   the tables. An owner will want it.
3. **A few things of the base and of a lane are taken and cannot be read:** the
   policy, a lane's settings, its limits, voices and challenges. The four
   settings (`:depot`, `:builds-on`, `:marked-keys`, `:who-may-read-acts`) are
   also followed by no code: someone can set one and nothing happens.
4. **The words of the read path are this session's,** and the numbers of a read
   are new. One word is his: a "layer" in a question is one lane's part, which
   is narrower than what he means by it. `MODEL.md` says so; it can take another
   word while nothing outside the store uses it.

### Not built here

- The readers' copy of the base (`R5/later.md`).
- A read by value, or a search.
- A count of pushes over all the clients of the store: each counts its own.

With this, sentences 2 to 21 of the brief each have a proof that passes, and
sentence 1 its two verdicts. Nothing here was started for real data.

## H4a: judge, seam, voices, stands and red-first harness mend (17 December 2026)

**Done.** The harness was made to fail on the store of `b19682b1` before any
line of the store was changed. Every bug of `RH1` that the brief lists is
fixed, and Sid's three calls of 17 December are in. On the machine's inputs the
store and the Lean agree on 28,167 compared histories of eight seeds.

Branch `path2/module`, from `b19682b1`. Kept output:
`/mnt/data/projects/research/softland/path2-module/h4a/`.

A session does not judge its own build: a fresh session of another model
reads H4a (or H4a and H4b together) before act 1.

### The harness, red first

Build G's drawn histories held none of the shapes that `RH1` broke, so 0
differences said nothing about them. `step_draw` now draws them, `step_conform`
translates and compares them, and a run in which one of the shapes is not
reached fails.

| The store of `b19682b1`, seed 20261215, 10,000 acts | Histories that differ |
|---|---|
| the harness as H3 left it | 0 (it did not see them) |
| the harness of step 1 (`before-red.txt`) | 134: 3 pairs, 104 in lanes, 27 in the base |
| the harness as committed now (`red-final-harness-on-b19682b1.txt`) | 125: 3 pairs, 100 in lanes, 22 in the base |

First differences of the last run by what the act does; one act can be in
several rows.

| The act | First differences | Doing nothing else of this list |
|---|---|---|
| stands on a permission narrowed to one exact act | 59 | 11 |
| ... narrowed to another part than its own | 52 | 32 |
| ... that one act narrowed more than once | 48 | 6 |
| ... narrowed again after an exact act | 45 | 0 |
| removes an owner and starts a mark beside it, closed lane | 7 | 7 |
| the same, open lane | 4 | 4 |
| names a voice that outlives its owner state | 7 | 7 |

**The first harness was itself wrong in four places.** With the store fixed,
two histories still differed for a fault of the drawing: a flaw that changed an
act's sender left its item named from the old id. Seeds of 40,000 acts then found three kinds of history that
only the two *forms* tell apart. They are counted as "not expressible" under a
word each, over the eight seeds:

- 13: a row under a lowered right with another right beside it. The machine's
  row names the right it is written under; the store's does not (H1). Where the
  machine *takes* such a row, it is still compared.
- 6: a lane that two makers would make. The store's id of a lane holds its
  maker (R2), so there they are two lanes.
- 1: an act under an id that the machine holds for a thing the door refused.

A reviewer should look at these three first: each takes histories out of the
comparison (`row-beside-another-right?`, `lane-of-another-maker?`,
`:refused-at-the-door` in `step_conform.clj`).

### What was fixed

| `RH1` | What was wrong | Now | Held by |
|---|---|---|---|
| 2 (4a, 4a-2, 4a-3) | the frame's fold dropped the one exact act of a narrowing, so any act passed | `seam/b-right` keeps it; `seam/narrower` and `stands/meet-rights` follow the machine's `Right.meet` | `seam-proof`, `stands-proof` |
| 6 (4b) | of two narrowings in one act the last won | narrowings of one permission are folded in their order, from what was left before | `seam-proof` |
| 7 (4c) | a narrowing to another part still left the first part | two parts have nothing in common: nothing is left, and nothing gives it back | `seam-proof`, `stands-proof` |
| 8 (3d, 3d-2) | a removal by silence with an "I am here" beside it was taken, by the order of the two, and always in a closed lane | a removal starts one item of the whole act (`:starts-in-all`) | `seam-proof` |
| 12 (4g) | where voices outlive their state, a voice was read by a seat in the state it was given under | it counts for the ownership it was given from, while the current state seats it. The store fills that only with an ownership of the sender's own that the act names | `voices-proof`, sentence 4 |
| 13.2 (2c) | a thing with a broken rule and a value over 1 MiB got the rule's word, and was digested | the bound is the word, and no digest is made | `seam-proof` |

`gate/sight.clj` needed no change: it reads the same folds. A sentence in
`read-path-pure-proof` holds that someone narrowed to one exact act no longer
sees the part. Build B's own proof had no case of a narrowing at all; it has
ten now.

### Sid's calls of 17 December

- **Chains of lends: 16 in the code, 8 where the base's policy says none.**
  Policy 10 takes 10 lends and refuses the eleventh; policy 16 and policy 17
  both take 16 and refuse the seventeenth. An act that *sets* the policy to 17
  is taken, and 16 is in force. I read "17 refused" as the seventeenth lend:
  refusing the act that sets it would be a new rule. The Lean's is 8
  (`Table.v3`, `maxChain := some 8`), so `as-the-lean` stays at 8.
- **`:keep-base-signed-T?`.** An act of the base that ends a key or states the
  owners anew is refused (`:code`) when the owners left with a live key weigh
  less than T. Proved: the one owner's last key is refused; with two keys the
  first end is taken and the second refused; of A, B, C at T 2, once C has
  ended their key, A and B may not remove A and may remove C.
- **`:live-way-counts-as-signed-in?`.** Right after a road (b) deploy, person 1
  makes a lane, and so does person 3, who has no key and no record. Person 1
  may not seat person 4, of whom the base holds nothing. Besides, the first
  owner's key at deploy now records `[:came-in]`.

Both rules are inputs of `join/deployed` and off in `as-the-lean`. With **one
rule on** beside the machine's inputs, seed 20261215, 10,000 acts:

| The rule | Histories that differ | First at an act the rule is about | At another act | Acts it is about that were answered as the Lean does |
|---|---|---|---|---|
| `:keep-base-signed-T?` | 35 | 35 | 0 | 0 |
| `:live-way-counts-as-signed-in?` | 12 | 12 | 0 | 0 |

What a rule is about is read by the harness itself, from the record before the
act (`triggers`), and not by the store's own function.

### Sentence 15, green

| Seeds | Histories compared | Acts | Differences |
|---|---|---|---|
| 20261215, 10,000 acts | 1,304 | 11,069 | 0 |
| 20261216 to 20261223, 40,000 acts each | 28,167 | 307,683 | 0 |

Of 60,823 histories in the eight seeds 32,656 are not expressible in the
store's form; most are build G's own draws, of kinds the store does not have.
Shown red twice: the same harness on the old store (125), and the new store
with a content digest that leaves out a row's value (7). All of it is in
`sentence-15-green.txt`.

### `RH1`'s scripts, run again unedited

1f, 2c, 3d (both orders), 3d-2, 4a, 4a-2, 4a-3, 4b, 4c and 4g all give the
right answer now (`rh1-rerun.txt`). The scripts print `BREAK` whatever the
answer is, so read the answers.

### Every proof

| Proof | |
|---|---|
| act, door | 42 and 48 checks |
| stands | 20 (19 before) |
| voices | 17 of 17, 52 red copies (51 before) |
| editions, allowed, intents, cover-fence | 19, 13, 4, 13 |
| seam | 38 (27 before), each shown red |
| read-path-pure | 16 (15 before), each shown red |
| pins | passes, the pin written anew |
| gates-proof, second-run-proof, weight-proof | 13 of 13, 4 of 4, 1 of 1, on the in-process cluster |
| read-path-proof | 6 of 6, each shown red, on the in-process cluster |

The heaviest act is decided in 0.86 s of the 3 s (0.85 s at H2).

**Two sentences changed their text.** Sentence 16 of `seam-proof` said that
someone who sent nothing into their own record may not make a lane. That is no
longer so; it now says it of someone whom *another* seats. Sentence 4 of
`voices-proof` names the ownership a voice says.

**The pin of edition 1 was written anew**, from `c342a931…` to `94ce3d15…`. The
whole move comes from the two sign-in changes: the fixture's persons 1 and 5
make their lanes before the base holds a record of theirs, which was refused
and is taken, and their later acts in those lanes follow. With the live-way
rule off and the deploy key not recorded, the digest is `c342a931…` again, so
no other change of this build touches an act of the fixture. That is also its
limit: it holds no narrowing, no removal by silence and no chain of lends.

### For H4b, or for Sid

1. **An agent cannot speak with a voice that was lent to it.** The machine has
   this (`voiceLent`); the join never passes `:voice-can-be-lent?`, and the
   harness draws no such voice. The store refuses, so it errs to the safe side.
2. **The base can still be locked between the first key and the first seat.**
   Run: at deploy, the first key is taken, its end is taken, and a new first
   key is then refused (`:backed`), from that person and from any other. The
   rule as Sid gave it speaks of the owners and T, and there are none yet. Only
   a base that holds nothing but a key is lost, by a deploy that ends what it
   just set. Recommendation: refuse that end too, as a line of H4b, once Sid
   has said so; it is a new rule, so it was not added here.
3. **The pin's fixture** could hold a narrowing, a removal by silence and a
   chain of lends before act 1; after that it may not be written again.
4. Left for H4b as the brief says: the read path's additions, "layer" to
   "part", and what RH2 and RH3 report.

### `git diff --stat b19682b1..HEAD`

At `e77e7d68`, before the commit that adds this section to this file.

```
 .../compare/src/softland/compare/conform/text.clj  |  46 +-
 src-store/softland/store/gate/join.clj             |  88 +++-
 src-store/softland/store/gate/join_forms.clj       |   9 +-
 src-store/softland/store/gate/seam.clj             |  52 ++-
 src-store/softland/store/gate/stands.clj           |  19 +-
 src-store/softland/store/gate/voices.clj           |  19 +-
 test-store/softland/store/editions/edition_1.edn   |   2 +-
 test-store/softland/store/read_path_pure_proof.clj |  16 +
 test-store/softland/store/seam_proof.clj           | 216 +++++++++-
 test-store/softland/store/stands_proof.clj         |  35 +-
 test-store/softland/store/step_conform.clj         | 472 +++++++++++++++++----
 test-store/softland/store/step_draw.clj            | 245 +++++++++--
 test-store/softland/store/voices_proof.clj         |  11 +-
 13 files changed, 1062 insertions(+), 168 deletions(-)
```

## H4m: the store's mend before act 1 (17 December 2026)

**Built, with the cluster proofs owed.** The five things of
`R5/H4m-store-mend-act-1.md`, each shown red on `1546126a` with the review's
own case, then green, each held by a sentence of a proof that is shown red.
Every proof that needs Clojure alone passes but one sentence with a time limit,
which this machine cannot measure. Nothing that needs a cluster or the Lean's
program was run.

Run in a cloud clone while Sid's machine was off (`R5/CLOUD.md`). Step 0: the
clone was at `85356a1` (`main`); the build branches from `1546126a`
(`path2/module`). `java` 21 runs. `clojure` was not there: github.com refused
its installer (403), so the same tarball came from download.clojure.org, its
SHA-256 checked, installed under the home folder. `lake` was not there, and
github.com refused `elan`: `step-conform` is not run.

Branch `claude/sweet-newton-ai4ieo`, from `1546126a`, in the clone's root.
That is the branch this session was given; the session can push no other, so
it is not `cloud/h4m-…`. Kept output, with the scripts that made it:
`R5/reviews/h4m/` on this branch.

A session does not judge its own build: a fresh session of another model reads
H4m before act 1.

### The five

| # | From | What was wrong | Now | Held by |
|---|---|---|---|---|
| 1 | RH2 4 | the door let in a keyword of 65,536 characters; Rama's writer throws from 32,768 bytes | a keyword in a value is held to `keyword-bytes`, 1,024 bytes of the UTF-8 of its printed text (colon, namespace, slash, name); the door says it could not fit the ceilings and names `:keyword-bytes` (it named `:token-text`), the gate's check says `:number-or-keyword-too-long`, as before; no caller's code names the old one | `door-proof`, a new sentence |
| 2 | RH2 1, RH3 P0-1 | the index's reads were counted with the judge's, so an act at the ceiling was refused for what only the index needs | the index is worked out once the verdict's writes have all their reads, and its reads are counted apart, against `:index-rounds` 32 and `:index-reads` 8,192; past them, or if its fold throws, its parts are stale and the act is taken | `seam-proof`, two sentences |
| 3 | RH2 10 | an edition's copies and a read with no number threw past the seam | the copies are made under the guard before the act is settled; a read must be a vector of the judge's shapes whose number, where it has one, is a whole number a long holds; the third place: the judge's answer is checked for its form | `seam-proof`, three sentences |
| 4 | Sid's call of 17 December | the door's read had no sign-in ways | `door-read` gives `:ways`, the live ways at its base point, in the order added, each `{:id :word}` | `seam-proof`, one sentence; `gates-proof`, one (owed) |
| 5 | RH3 P1-2 | the index put `[e :user]` after `[e :user-1]`: its `]` stands after `-`, `/`, the digits and the capitals | each id in a cell's text is ended by a space, `[e :user ]`, so an id comes before every other that begins with its text | `read-path-pure-proof`, one sentence |

### The reds, and the same cases green

`red-1546126a.txt` and `green-2b48b563.txt`, made by `h4m_reds.clj`. It runs
RH2's functions from its script unedited (`rh2_pure_attack.clj`, a copy), RH3's
attacks 1 and 6 cut from its script unedited (`rh3_cases.clj`), and H4m's own
probes beside them, each marked. In the red file the letter `あ` shows as `?`:
that run did not write UTF-8. RH3's script prints its labels ("OMITS …",
"INCLUDES …") whatever it finds: read the keys.

| Case | On `1546126a` | Now |
|---|---|---|
| RH2 10d, a keyword of 25,000 `あ` (75,000 bytes) | the door appends it | turned away, `:keyword-bytes` |
| 32,767 and 32,768 letters; 1,024 letters; 342 `あ` | appended | turned away |
| 1,023 letters; 341 `あ` (1,024 bytes with the colon) | appended | appended |
| RH2 P1, 340 chains of 7 and 6 single stands-on | refused at 8,188 reads; taken at 8,192 with no index | taken at 8,192, the same with no index |
| RH3 attack 1, at a ceiling of 16 | refused with the index, taken without | taken both ways |
| RH3 attack 1, at 8,192 | k = 908 with 6 rows: refused with the index | no such act found |
| RH2 P4, copies that throw | thrown out of `seam/step` | refused, `:the-judge-threw` |
| RH2 P4b, `[:first k nil]` | NullPointerException out of the seam | refused, `:reads-over-a-ceiling` |
| RH2 P4b, `[:at-or-below k nil]`, as the module makes its address | NullPointerException in `keys/address` (memory alone forgave it) | refused |
| H4m: `[:last k "2"]`, `[:at-or-below k 1e30]`, a read that is no vector | thrown out of the seam | refused |
| H4m: the judge's notes no map; its effects a vector | thrown out of the seam | refused, `:the-judge-threw` |
| H4m: the judge answers a vector | `[:judged nil]` kept in the line | refused, `:the-judge-threw` |
| RH3 attack 6, the order of keys | `:user-1 :user/a :user1 :userA :user :user_ :usera` | `:user :user-1 :user/a :user1 :userA :user_ :usera` |
| RH3 attack 6, `[:range [:e :user] [:e :user/a]]` | turned away, ends out of order | taken |
| RH3 attack 6, `[:range [:e :user] [:e]]` | 3 keys | all 7 |
| RH3 attack 6, `[:range [:e] [:e :user]]` | 5 keys | `:user` alone |

Item 4 has no review case. Its sentence on the seam of `7ef135f7`, before the
fold kept the words: false (`red-item-4.txt`). `door-proof` with item 1's two
files as they were: 44 passed, 5 failed, the sentence with 250 ms among them
(`door-proof-red.txt`). Each new
sentence is also shown red in its proof by a `with-redefs` of the one function
that holds it.

### Every proof, at `2b48b563`

`proofs-at-2b48b563/`, made by `run-proofs.sh`.

| Proof | |
|---|---|
| act | 42 checks |
| door | 48 of 49: the one that fails is the door's whole step under 250 ms, which this machine cannot measure (`R5/CLOUD.md`: no claim about time) |
| allowed, cover-fence, editions, intents | 13, 13, 19, 4 |
| stands, voices | 20, 17 (52 red copies) |
| seam | 44 (38 before), each shown red |
| read-path-pure | 17 (16 before), each shown red; three runs in a row |
| pins | passes, the pin written anew twice (below) |
| step-conform | not run: no `lake`, github.com refused |
| gates, second-run, weight, read-path | not run: cloud. Owed |

**The pin of edition 1 moved twice, and nothing else moved it.** Item 4's new
entry: with `[:policy [:ways-with-words]]` and its copies taken out of every
table, the fixture gives the pin as it was, `94ce3d15…` (`pin-item-4.txt`,
`pin_check.clj`). Item 5's cell text: with the old text the fixture gives
`dcbee26a…`, the pin after item 4 (`pin-item-5.txt`). So no answer of the
fixture moved, and no table but those two. It is now `c277a34b…`.

### The keyword, and what Rama's writer bounds

Rama 1.6.0 writes a record with Nippy 3.2.0. `h4m_writer_bounds.clj` froze and
thawed each kind of value the door lets in, at the door's own bounds
(`writer-bounds.txt`):

| Kind | At the door's bound | Rama's writer |
|---|---|---|
| keyword | 32,768 bytes of namespace, slash and name | throws `Keyword too long`: its count is 16 bits |
| string | 1 MiB of 4-byte letters; 24 MiB | writes it |
| whole number | 256 bits; 217,706 bits | writes it |
| decimal | 256 bits, scale at both ends of an int | writes it |
| double, long, uuid, nil, true, false | the extremes | writes it |
| vector, set, map | 65,536 parts; 65,535; 32,767 entries | writes it |
| depth | 260 deep, on the main thread | writes it |

Only the keyword has a bound of the writer that the door did not hold. Not
probed, and owed: Rama's own framing of an append with the heaviest thing the
door lets in, and the depth on a task's own thread.

### Every change beyond the page

1. **Item 1.** The door's ceiling `:token-text` (65,536 characters) is now
   `:keyword-bytes`, and counts bytes. `declaration/max-token-text` keeps
   65,536 as its own number: it bounds the text of a number, which the reader
   needs, and the callers' wire reads it. `weight-proof`'s case is now a
   keyword of 1,025 bytes (a cluster proof, not run).
2. **Item 2.** Two new numbers of the seam, `:index-rounds` and
   `:index-reads`, the same as the act's. The notes of an outcome give
   `:index-reads`. The red of "the rounds stop at the ceiling" was a whole map
   of the seam's numbers; it now raises the two it is about and keeps the
   others, the new ones among them.
3. **Item 3.** Copies that throw, and an answer of no form, refuse with
   `:why :the-judge-threw`, not RH2's `:a-fold-threw`: the copies are the
   edition's step, as `:needs` is, and a fold is the code's. An answer of no
   form gives `:threw "clojure.lang.ExceptionInfo"`. What an edition may ask is
   narrower than before in two ways edition 1 never uses: a read written as a
   list is refused (it worked), and a number that is no whole number (1.5) is
   refused where memory read it.
4. **Item 4.** The base keeps the ways in the door's form as one entry,
   `[:policy [:ways-with-words]]`, beside `[:ways]`, which the judge reads by
   id. Both are written by the one fold from the same lists, and copied to
   every task at each point, so the door's read costs one seek more, not one
   per way. When the base has no way, `:ways` is `[]`. A copy of the base made
   before H4m holds no such entry and gives `[]`: such a store is made again
   from its depots. A sentence was added to `gates-proof` for the read on a
   task one point behind (owed).
5. **Item 5.** A note at `rows/cell-text` says what a store that already holds
   rows must do (below).
6. **`160154ea` does not load**: the note of item 5 left a docstring open.
   `2b48b563` closes it. The proofs were run at `2b48b563`.
7. **`read-path-pure-proof` ran one global break beside its other
   sentences.** `s14-a-fold-that-throws` redefines `rows/row` for the whole
   process while it runs, and `-main` ran every sentence in `pmap` beside it.
   Any sentence that stepped a gate meanwhile had its index marked stale and
   failed: 2 of 4 runs here. Shown directly: `s-as-the-reference` is false
   beside it and true alone (`race.txt`). Since H3. Its sentence is marked
   `:alone` and runs after the others. This mends no finding of the cut; it
   makes "every proof passes" checkable. Sid can turn it back.

### A store that already holds rows

The index is made again from the depots (law 4), so its keys may change, and
they do: a row under the old text `[e k] 0…` lies outside every range a read
now asks, so an old index is not read wrong, it is not read at all. Rama does
not make a table again when a module is updated. So a store that holds rows is
deployed afresh with its depots' records sent again in their order (the second
run of law 4), or, being a rehearsal, dropped. No store keeps acts for good
yet. The same holds for item 4's entry in a copy of the base. And for item 1:
a thing with a keyword between 1,025 and 32,767 bytes that a store appended
before H4m stays in its depot, and a second run judges it with the check of
H4m, which refuses it where it was taken.

### Owed on Sid's machine

- `gates-proof`, with its new sentence on `:ways`; `second-run-proof`;
  `weight-proof`, with its keyword of 1,025 bytes; `read-path-proof`, which
  reads the new keys of the index.
- Sentence 20's two times, and `door-proof`'s sentence with 250 ms.
- One act at each of the door's ceilings sent through a cluster, a keyword of
  1,024 bytes among them, and the heaviest thing the door lets in through
  Rama's append.
- `step-conform` at 0 differences on the machine's inputs.

### What comes to Sid

1. **The keyword's number: 1,024 bytes.** A session's number, shown to you and
   not typed by you; `door-ceilings/keyword-bytes`, one place. Anything under
   32,768 is writable. Every keyword the door takes as an id (256 characters,
   so at most 766 bytes) fits under 1,024.
2. **Rama's writer has no other bound the door does not hold**, by Nippy
   alone. Its framing of an append and the depth on a task's thread are owed.
3. **Found, not among the five, and sorted by the cut's tests:**
   - The other half of RH2 1: the verdict's own writes still count against
     the act's ceiling. RH2's case, 310 chains of 7 and 1,024 rows, is judged
     taken at 7,450 reads and refused when its writes would pass 8,192. Not
     the index, and it needs hundreds of lends: "later" by "what does not
     count". Not mended.
   - What an edition puts is written as it is given: a value Rama's writer
     cannot write, a function say, would throw at the write. An edition is
     the code's own, and no person reaches it. Later, if ever.
4. **For the reviewer, first:** `an-answer` and `read-over?` in
   `gate/seam.clj` (what they let through), the `:why` of item 3,
   `[:policy [:ways-with-words]]` as a second entry, and the `:alone` mark in
   `read-path-pure-proof`.

### `git diff --stat 1546126a..2b48b563`

```
 src-store/softland/store/door/ceilings.clj         |  53 +++++--
 src-store/softland/store/door/declaration.clj      |   9 +-
 src-store/softland/store/gate/seam.clj             | 174 ++++++++++++++++-----
 src-store/softland/store/module/door_reads.clj     |  17 +-
 src-store/softland/store/read_path/query.clj       |   7 +-
 src-store/softland/store/record/keys.clj           |   5 +-
 src-store/softland/store/record/rows.clj           |  25 ++-
 test-store/softland/store/door_proof.clj           |  32 +++-
 test-store/softland/store/editions/edition_1.edn   |   2 +-
 test-store/softland/store/gates_proof.clj          |  13 +-
 test-store/softland/store/read_path_pure_proof.clj |  40 ++++-
 test-store/softland/store/seam_proof.clj           | 131 +++++++++++++++-
 test-store/softland/store/weight_proof.clj         |  11 +-
 13 files changed, 426 insertions(+), 93 deletions(-)
```
