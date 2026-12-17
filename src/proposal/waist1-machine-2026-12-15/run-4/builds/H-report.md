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
