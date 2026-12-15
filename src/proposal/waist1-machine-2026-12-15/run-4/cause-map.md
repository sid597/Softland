# The cause map of run 4 (stage 1)

Written 15 December 2026 from `R3/next-edition.md` (37 lines), the core's
rows of `R3/ledger.md`, the 39 `_false` theorems of `LawsCheck.lean`, and
`proofs/LAWS.md` at its fifth pass. Lines are of `Core.lean` and
`LawsDefs.lean` at `d7a609cc` (the working tree has no diff from it:
`git diff --stat d7a609cc -- proofs/Machine/Core.lean proofs/Machine/LawsDefs.lean`
prints nothing). No Lean of the tree was changed.

## Recorded (rule 1)

**24 causes.** 22 are mended in this edition, 2 are left out (C21, C22).
Of the 39 statements proved false, **31 go to a cause** and **8 to their
statement**. What each cause must turn:

| Cause | What it is, in a line | Of the 39 |
|---|---|---|
| C1 | An id is not what it was made from (act's lane, agent, item) | 2 |
| C2 | A hand lent to her own agent has no one reading | 2 |
| C3 | A draft lane's standing is let through whole | 6 |
| C4 | What an act stands on is not held to the ids it names | 2 |
| C5 | "Not hers" and "not there" are two refusals | 0 |
| C6 | Who may hold a kind is not asked | 2 |
| C7 | `:system` passes by exemption | 2 |
| C8 | Who must sign an act on keys is wider than law 32 | 1 |
| C9 | What is left of a permission is not its lowest | 2 |
| C10 | A release is not read as the lend it is | 1 |
| C11 | "A lender above it" sees without standing | 1 |
| C12 | Whose an act is: one function for three jobs | 3 |
| C13 | What a limit counts is two lists | 2 |
| C14 | "Only takes away" has no one definition | 2 |
| C15 | Her clock reads kinds of item, not her taken acts | 1 |
| C16 | What was sent, and what a voice or a cover names | 2 |
| C17 | One seat for a person is asked of acts, not of a begun state | 0 |
| C18 | A voice is not held to an act of its own | 0 |
| C19 | Law 3's list in `Policy.sameFor` leaves out the agent | 0 |
| C20 | What is hers to learn leaves out what the base judges her by | 0 |
| C21 | Bytes are not held against their digest (left out) | 0 |
| C22 | The ceiling on one turn has no field (left out) | 0 |
| C23 | A sound state may hang on itself | 0 |
| C24 | `takesT` leaves out the owners' leave | 0 |
| | the statement | 8 |

**How a claim here is marked.** "Checked in Lean" names a scratch file
under `proofs/.lake/scratch/map/`, run with `lake env lean` from `proofs/`.
Everything else is worked by hand from the lines cited. Three files:

- `CoreIdStruct.lean` (a copy of `Core.lean` with `Id` a structure):
  0 errors (output in `CoreIdStruct.out`, empty).
- `MakerLend.lean`: in the base, a right to make lanes given to person 4 is
  taken, "agent 9 is hers" is taken, her lend of that right to agent 9 is
  refused `.backed` in each of the three payloads a lend can carry; the
  policy then holds `makers = [(641, person 4, 4)]`.
- `Reseat.lean`: at `lane3` (three owners of weight 1, T = 2) owner 2
  challenges owner 1, owners 2 and 3 give voices for an owner act that
  seats person 1 under a new ownership id; all four are taken; `timedOut`
  for person 1 is `true` before that act and `false` after.

The mends are written as rules or as Lean text to write from. None of that
text was compiled, except what `CoreIdStruct.lean` holds.

**Two things the runner should know before the mend starts.**

1. Some older guards hold a fault as their expected value, and the mend
   turns them: `LawsPairs/H_Reactions.lean:181` (C10),
   `LawsPairs/U_NonInterference.lean:186–192` (C12),
   `LawsPairs/A_Record.lean:243–245` (C16) and
   `LawsPairs/B_Judging.lean:166–168` (C1, the lane). The laws that turn
   them are not of the fifth pass (45, 43, 32, 54 by Q9). `OPENER.md` lets
   a guard that a law turns be changed and named; `briefs/1-mend.md` says
   "a law of the fifth pass". The opener's wording is the one the map
   needs. `LawsPairs/F_Identity.lean:143–146` (two persons for agent 9)
   turns only where the fifth pass's field is on (section 4).
2. The check that an item's id is made from its act (C1) turns every older
   guard whose history starts an item under a plain number: the three older
   sets hold 1340 guards (`Pairs.lean` 461, `Edition2Pairs.lean` 69,
   `LawsPairs/` 810). Section 4 says how the map keeps them standing.

## The causes

Each cause: what is wrong and where; the change; the laws, in their words;
what it must not open (the two causes of rule 1, C2 and C3, are read
against it where it touches a lend, a draft lane or a hand); what it
closes; the `_false` theorems it turns, with the step; the guards.

"Lines" under "Closes" are lines of `R3/next-edition.md` as the file stands
(5 to 41). A line number beside an F number of `Edition2Pairs.lean` is its
heading or its red guard: those guards are on the same laws and stay green;
none of them is a guard for the fault unless the text says so.

### C1. An id is not what it was made from

**Wrong.**
- `Id` (`Core.lean:33`) is a `Nat` that the sender picks. `liveWith`
  (`:944`) asks only that it is new in the line. So another party can start
  an item under the id her act will use (`nonInterference_false_clash`,
  pair at `LawsPairs/U_NonInterference.lean:146`), and an item of a lane
  can carry the number of an item of the base (every history of C3 rests
  on that).
- `Party.agent (n : Nat)` (`:98`). `payloadOk`'s `.agentOf` arm (`:1351`)
  asks only that the holder is an agent, and `policyOf.agents` (`:2029`)
  lists `(n, p)` for every live record: two persons record agent 9.
- `ActId.picked sender lane value` (`:196`): no definition reads `lane`.
  `Act.idOk` (`:440`) checks the sender's half only, and `Line` (`:1940`)
  does not know its lane.

**Change.** Section 4 gives the types. In short:
- `structure Id where act : ActId; index : Nat`, placed after `ActId`.
  `liveWith` asks that the i-th start of `a` has the id `⟨a.id, i⟩`, in
  place of `distinct (a.starts.map (·.id))`; "new in the line" stays.
- `Party.agent (id : AgentId)` with
  `structure AgentId where person : Nat; value : Nat`. `payloadOk`'s
  `.agentOf` arm asks `st.holder = .agent ⟨p, _⟩` where the sender is
  `.person p`. `SignIns.agents` and its three readers (`actRoot` `:865`,
  `startBacked` `:1465` and `:1477`) are keyed by the agent's whole id. The
  base still keeps the fact (law 60: "Until it is kept for an agent, a lend
  to that agent is a lend to someone else's agent"): the id alone makes
  nothing hers.
- The lane of an act's id: `Line.answer` (`:1973`), after `idOk`, refuses
  in the code's name an act with a picked id whose lane differs from the
  lane of the picked ids its record already holds. A caused id is left out
  of the test: it takes its lane from its cause, which may sit in another
  lane. No field is added to `Line` (so `⟨s, []⟩` in `run` and `runBase`
  stays).

**Laws.** 54: "one hash of the sender, the lane and the value she picks";
"Each item that an act starts … has an id of its own: one 16-byte hash of
the act's id and the item's index in the act … the same act sent again
gives the same ids." 60: "the gate checks the id against the person who
records the fact, and a record under an id not made from her is refused."

**Must not open.** An id made by one act accepted from another: the test is
on the whole act id, not its sender. A number that stands for a begun
state's id (section 4) accepted as made by a later act: it is
`.picked .system …`, `idOk` ties an act's id to its sender, and C7 leaves
`:system` only the door's kinds. Against C3: with made ids a lane's item
never carries a base item's id in a reached lane, but C3's mend must not
rest on that, since statements are also said of states. Against C2: a lent
hand's id is its lend act's, nothing more.

**Closes.** K269, K271 (ids fresh), K276 (no made id), K283 (the id; the
refusal is C5), K286 (first half), K313. Lines 9, 11 (second point), 15
(second), 20 (second), 21 (first), 41. The lane's own id (K280, second
half) is left out: section 3.

**Turns.**
- `anIdIsMadeForItsLane_false` (`B_Judging_Proofs4.lean:21`): the second
  row, `r7`, with id `.picked (.person 1) 7 531`, after `r3` on lane 3, is
  no longer judged taken: `.refused .code`.
- `anAgentIsOnePersonsAgent_false` (`F_Identity_Proofs6.lean:20`): the
  second act of the history, `agentIsHers 672 2 9 (me 2) 2`, is refused;
  the policy holds one person for the agent.

**Guards.** They hold the fault today: `LawsPairs/B_Judging.lean:166–168`
(two rows for lanes 3 and 7, both taken), `LawsPairs/F_Identity.lean:143–146`
(both records taken, the policy holds two persons),
`LawsPairs/U_NonInterference.lean:146–152` (the clash). None in
`Edition2Pairs.lean`.

### C2. A hand lent to her own agent has no one reading (rule 1)

**Wrong.** The lend is an item of kind `lent` whose payload is a piece
(`payloadOk`, `:1331`; `startBacked`'s lend arm, `:1474–1478`). Each
definition that reads a hand or a lend decides alone whether this is one:
- the piece arm of the lend (`:1474`) asks no `lendMax`; the right arm
  does (`:1469`). K287.
- `startBacked`'s `.winningOrHanded` (`:1496–1498`) reads it as a hand.
  `endBacked`'s `.handed` (`:1411–1412`) does not, and neither do
  `standsOnHandOf` (`LawsDefs.lean:132`) and so `takesT` (`:142`). K308
  (second half), K311.
- `placed` (`:1016–1017`) lets any start that hangs sit where its source
  sits; its comment says a lend. K292.
- `hangsOnEarlier` (`LawsDefs.lean:102–108`) lets a thing hang only on an
  ownership, a given or a lent, so after the lend the base is not
  `wellMade`. K293 (fourth point).

**Change.** One definition in `Core.lean`, and every reader uses it:

```lean
/-- The piece of the base's policy that an item is a hand of (law 22): a
hand, or a lend of one to its holder's own agent (laws 24, 60). -/
def handOf (it : Item) : Option Kind :=
  if it.kind == .hand || (it.kind == .lent && it.hangs) then
    (match it.payload with
     | .body (.piece k) => some k
     | _ => none)
  else none
```

- `.winningOrHanded`: `mine.any (fun it => handOf it == some st.kind)`.
- `.handed`: `(stood a started).any (fun h => handOf h == some it.kind)`.
- `standsOnHandOf s a k`:
  `(stood a s.started).any (fun it => handOf it == some k)`; `takesT`
  follows.
- the piece arm of the lend: its source has `handOf it == some k`, and it
  gains the right arm's clause
  `chainLength started it.id + 1 ≤ n` under `lendMax`.
- `placed`: the escape holds only for `st.kind == .lent || st.kind == .release`.
- `hangsOnEarlier`: a start whose payload is a piece may hang on a `hand`
  (or on a `lent`).

The kind stays `lent`: law 25's rules for a lend (narrows, capped, falls)
then hold for it with no second copy.

**Laws.** 22: "A hand is a permission on that piece, given by T." 24:
"lending what one holds to one's own agent or run (law 60) comes with
holding it." 25: "What is lent only narrows, is capped by what its lenders
hold now, and falls when a lender ends. Agents, runs and stored reactions
only borrow." 44: "A chain of lends has a maximum length too." 57, by K259:
the lend sits where the hand sits, in the policy.

**Must not open.** A hand lent to someone else's agent or to a person (the
arm asks the base's record of the agent, `:1477`; a hand carries no right
to give). A lent hand lent on by the agent (the sender must be a person).
An agent holding a hand outright (`payloadOk`'s `.hand` asks a person,
`:1350`). A lent hand that outlives its hand (`stands` walks the chain).
`handOf` must not read a lent right as a hand: it asks the payload. The
`placed` escape must still let a lend from an ownership sit on the fixed
path, where an owner state lets a voice be lent (law 53): it is a `lent`.
Against C3: an outside id is a right to make lanes, never a hand.

**Closes.** K287, K292, K293 (fourth), K308 (second half), K311, on K259's
reading. Lines 22, 27, 28 (fourth), 36 (second), 39.

**Turns.**
- `aChainOfLendsHasAMaximum_false` (`H_Reactions_Proofs.lean:107`): under
  `v3WithMaxChain 0` and the base `bAg`, `actL` (person 1 lends her hand of
  the cap to agent 9) is taken; it becomes `.refused .backed`.
- `aWellMadeStateStaysWellMade_false` (`D_Owners_Proofs.lean:217`, break
  `b4a`): after `hHand` on `aBase3` (the hand to person 4 by T, then
  `lendHand`) the state is again `wellMade`. The change is in `LawsDefs`.

Three statements follow K259 and are restated, not turned by the core: F's
two (section 1, rows 25 and 30) and T's (row 37).

**Guards.** On the same laws in `Edition2Pairs.lean`: F008's second half
(`:500`), F016 (law 44, `:539`), F019 (`:625`), F014 (`:438`). None for the
four faults.

### C3. A draft lane's standing is let through whole (rule 1)

**Wrong.** `draftStanding` (`:1871`) gives `outside`, the ids of the base's
rights to make lanes that the agent holds. Each reader lets an outside id
through whole:
- `liveWith` (`:950–951`): `outside.contains i || (stands … && not a row)`.
  An id that the lane itself has started skips `stands` and the row test
  when a base id has the same number. K294, K309 (first half).
- `startBacked` (`:1423`): `writeOk … || st.src.any outside.contains`. The
  act need not name the id in `standsOn`. K307 (second half).
- `startBacked` (`:1424–1425`): `seeOk … || !outside.isEmpty`: see for any
  act in the draft, while `maySee` (`:881`) and `viewOf` (`:1840`) give the
  agent none. K295 (first half).
- `actRoot` (`:868–870`) finds no stood item under an outside id and falls
  back to the agent, so a hold's holder is the agent. K305.
- **New, found by the map.** The base as a line cannot hold the lend at
  all. A lend's payload must be a right or a piece (`payloadOk`
  `:1329–1331`); a right to make lanes gives no `rightOn`; the piece arm
  asks a hand; and `policyOf.makers` (`:2033–2036`) keeps only rows held by
  a person. Checked in Lean (`MakerLend.lean`). So `Policy.makers`' row
  `(id, agent n, p)` (`:1583`) exists only in a `BaseRecord` written by
  hand, and no draft lane is reached beside a base that a base's line
  reaches. `briefs/1-reached.md` asks that one is.

**Change.** One reading of the standing, in four places.

```lean
/-- What an agent stands on in its draft (laws 3, 55): for each lend in the
base of a right to make lanes that it holds, the lend's id and the person
at its root. (As now, keeping the person.) -/
def draftStanding (pol : Policy) (s : State) (a : Act) : List (Id × Nat)

/-- The outside ids that the act names and the lane has not started. -/
def draftNamed (a : Act) (started : List Item) (outside : List (Id × Nat)) :
    List (Id × Nat) :=
  outside.filter (fun o => a.standsOn.contains o.1 && (find started o.1).isNone)
```

- `liveWith`: an id the lane has started is the lane's item and must stand:
  `(outside.any (·.1 == i) && (find started i).isNone) || (stands started ended i && !row)`.
- `startBacked`: `writeOk := srcRight.any (…) || st.src.any (fun i => (draftNamed a started outside).any (·.1 == i))`.
- `startBacked`: `seeOk := mine.any (… see)`, with no clause for `outside`.
  The standing carries write and no see: section 5, row L2.
- the root of an outside id is the person in its pair: C12 reads it.
- the base: a lend of a right to make lanes. `payloadOk` takes
  `.lent, .body .none`, and `startBacked`'s lend gains a third arm beside
  the right and the piece: the source is a `maker` (or a lend of one) held
  by the sender, a person, the holder an agent the base keeps as hers,
  under `lendMax`; it sits in her record (C2's `placed` covers it); and
  `policyOf.makers` adds `(it.id, .agent n, p)` for each such lend that
  stands (`stands`, not only "not ended"), `p` the person at its root.
  K027 already says the lend sits in the base, where the right sits.

**Laws.** 55: "while it is a draft, the agent stands in it on its lend in
the base (law 3), and that standing ends when the lend ends or the draft is
taken over." 59: "refuses an act that names a right she does not hold, or
none where it needs one … A row is never something an act stands on." 25:
"falls when a lender ends." 39: "`:replaces` … needs see."

**Must not open.** An agent standing in a lane it did not make, or for a
person who holds no seat (`draftStanding`'s two tests stay). Standing on a
lend that has ended in the base: the policy lists it only while it stands,
at the point the act is judged at. An owner's powers: with
`(find started i).isNone` asked, `stood`, `ownsNow`, `tBacked`,
`.giverById` and `.lenderAbove` find no lane item under an outside id, so
the standing gives writes into parts and nothing else. Against C2: a hand
is never outside. Against C1: the mend holds at unreached states too.

**Closes.** K294, K295 (first half), K305, K307 (second half), K309 (first
half). Lines 29, 30 (first), 33, 35 (second), 37 (first).

**Turns.**
- `anActThatTakesTPassesInOneWay_false` (`D_Owners_Proofs6.lean:62`): the
  last act, agent 9's erase citing A's voice 421 (a lane item, taken back,
  under a base maker's id), is taken; 421 is now the lane's item and must
  stand: `.refused .live`.
- `bytesAndAVaultEntryAreErasedByTheirPersonOrByT_false`
  (`I_Beside_Proofs2.lean:63`): the same step.
- `aPermissionIsEndedByOneOfFour_false` (`E_Permissions_Proofs2.lean:187`):
  `aE`, agent 9 ends 78 standing on the ended 77: `.refused .live`.
- `passingARightToAPersonNeedsTheRightToGive_false` (`:173`): `aL`, agent 9
  lends 80 from the ended 77: `.refused .live`.
- `aWriteNeedsTheRightToWrite_false` (`:96`): `eDraftWrite []`, a row from
  777 that names nothing: `.refused .backed`.
- `replacesNamesARowOfItsCellAndNeedsSee_false`
  (`G_PartsReading_Proofs2.lean:65`): agent 9's row 501 that replaces 500,
  with no see: `.refused .backed`.

Neon's `not_aHoldIsMadeOnlyByUploading_draft` and
`not_anActStandsOnlyOnRightsSheHolds_draftRow` (`R3/check-neon-2.md`,
section 6) turn with it.

**Guards.** `LawsPairs/E_Permissions.lean:236–254`: the twin
`eDraftWrite [777]` (`:254`) stays taken; the refused half is a comment
(`:252`). `Edition2Pairs.lean` F021 (laws 3, 55; `:677`) stays green.

### C4. What an act stands on is not held to the ids it names

**Wrong.** `Backed` (`:1558–1560`) asks "she holds each right she stands
on" of three kinds (ownership, given, lent); `stood` (`:855`) drops what
she does not hold, so a release, a hand or a right to make lanes that
another holds is named and passed over (K291, K276 first point). And see
inside a verdict is read from every right she holds: `viewOf.rows`
(`:1840`) asks `maySee` (`:881`) (K252).

**Change.**
- Each id of `a.standsOn` that the lane has started is an item she holds,
  an owner state or a voice apart:
  `(find started i).all (fun it => it.holder == a.sender.who || it.kind == .ownerState || it.kind == .voice)`.
  It sits with `liveWith`'s test of `standsOn`, so that its refusal is
  C5's. `Backed`'s three-kind line goes.
- `viewOf`: `rows` are given where
  `(stood a s.started).any (fun it => (rightNow s.started it a.place).any seesPart)`
  (C9's `seesPart`), the test `startBacked`'s `seeOk` makes. `maySee` stays
  for reads, where see is asked each time (Q1).

**Laws.** 59: "A verdict reads her standing from those ids and nowhere
else, and refuses an act that names a right she does not hold." 13: "A rule
reads its part only through what the act's sender may see."

**Must not open.** A voice or the owner state named and refused (law 59's
list names both). A rule that reads its part running for a sender who named
no see right: it refuses, and that is law 13 (her tool names the right:
K252). Against C3: an outside id is not started in the lane, so the holder
test does not reach it. Against C2: an agent that names its lent hand holds
it.

**Not mended here.** K309's second half (`seatsAccount`): section 5,
row L1.

**Closes.** K252, K276 (first), K291. Lines 15 (first), 26.

**Turns.**
- `anActStandsOnlyOnRightsSheHolds_false` (`B_Judging_Proofs.lean:333`):
  A's row that names a release B holds is no longer taken.
- `aVerdictReadsHerStandingOnlyFromTheIdsItNames_false` (`:318`): with D's
  unnamed see right in the state, her act stays refused `.rule`, as without
  it.

**Guards.** `Edition2Pairs.lean` F017 (law 59, `:570`), F010 (`:354`).
None for the two faults.

### C5. "Not hers" and "not there" are two refusals

**Wrong.** In `judge` (`:1890–1899`) an id that is not started is
`.refused .live` (`liveWith` `:946`, `:951`; `namesOk` `:928`); an id that
is started and not hers to use is `.refused .backed` (`Backed`,
`endBacked`, `startBacked`'s `srcItem`, the `.may` arm `:1441`). The word
says that another's item exists. `hiddenIsMissing` (`:1891`) mends it for
ends only.

**Change.** One test in `judge`'s first branch, before `Backed`: every id
the act names is one she may name, and one that is another's is answered as
one that is not there, `.refused .live`. By place: `standsOn` (C4's test);
`ends` (as `:1892` now); a start's `src` (an item she stands on, a start of
the same act, or for a narrowing or an end an item she sees by `seesItem`);
a start's `replaces` (where the rights she names give no see of the part,
refused before `namesOk` reads the cell: K282). `Backed` then never refuses
for whose an item is.

**Laws.** 59: "An act that names an item that is not hers is refused in the
same words as one that names an item that is not there, so a refusal never
says that another's item exists." 39: "`:replaces` … needs see." 36.

**Must not open.** A refusal she is owed for her own items turned into
`.live`: what she holds and may not use this way stays `.backed` (law 36:
"What judges a writer is hers to learn").

**Closes.** K282, K283 (the refusal). Line 20 (first, and the refusal).

**Turns.** None of the 39. U's `blindReplaces` and `_clash` witnesses are
not the listed negations.

**Guards.** `LawsPairs/U_NonInterference.lean:146` holds the fault. None in
`Edition2Pairs.lean`.

### C6. Who may hold a kind is not asked

**Wrong.** `payloadOk` (`:1373–1378`) answers `true` for `maker`, `hold`,
`ownership`, `lane` and `vault`, and `placed` (`:1018–1019`) sends a holder
that is no person to the sender's record. So a right to make lanes held by
`:system` or by an agent is taken.

**Change.** `| .maker, _ => st.holder.isPerson` and
`| .vault, _ => st.holder.isPerson`. `placed`, line 1019: a kind of a
person's record sits in its holder's record, `agentOf` apart (its holder is
the agent, and it sits in the sender's): no fallback to the sender for any
other kind. A hold's holder is C12's.

**Laws.** 23: "`:system` owns nothing and holds nothing." 25: "Agents, runs
and stored reactions only borrow."

**Must not open.** C3's lend of a right to make lanes is a `lent`, not a
`maker` held by an agent. A begun state's lane and owner state written
under `:system` (`Pairs.lean:1103`) are no starts.

**Closes.** K289, K293 (second). Lines 24, 28 (second).

**Turns.**
- `agentsRunsAndReactionsOnlyBorrow_false` (`E_Permissions_Proofs.lean:122`):
  A's start of a `maker` held by agent 9, in her own record on `aBase3`, is
  refused.
- `systemOwnsNothingAndWritesNoFact_false` (`D_Owners_Proofs2.lean:241`):
  `sysMaker` is refused.

**Guards.** `Edition2Pairs.lean` F006 (`:238`), F012 (`:413`), F008
(`:295`). None for the faults.

### C7. `:system` passes by exemption

**Wrong.** `Backed` (`:1548`) asks no sign-in way of `:system`, and
`mustSign` (`:1233`) no signature. An act sent as `:system` then does what
any act can that needs no standing of its sender: it closes a lane on
others' voices, unsigned, and passes through a way that has ended.

**Change.** `:system` sends only what the table gives the door. In
`Backed`:
`a.sender.who != .system || (a.ends.isEmpty && a.standsOn.isEmpty && a.starts.all (fun st => (t.entry st.kind).startedBy == .door))`.
Both exemptions go: the way its act names (the way the person signed in by,
law 31) is live at the judging point, and `mustSign` no longer names
`:system`, which has no act on a fixed path. In `Table.v3` the door's one
kind is `vault` (`:2241`).

**Laws.** 23: "it is only the name the software writes under." 30:
"Revoking it stops sign-ins through it from that point on." 5, 31, 32.

**Must not open.** A stored reaction keeps its own clause (`:1548`). The
deploy's begun state is no act. An older history in which `:system` writes
a vault entry and names no live way (a `Sender` with `who := .system` has
way 0) turns with this; how many there are was not counted.

**Closes.** K279 (first: K129), K286 (second half), K276 (third). Lines 15
(third), 17 (first), 21 (second).

**Turns.**
- `everyActOnTheFixedPathIsSigned_false` (`F_Identity_Proofs.lean:30`):
  `aS`, the close sent as `:system` on voices 811 and 812, is refused.
- `anActComesThroughALiveSignInWay_false` (`B_Judging_Proofs.lean:301`):
  the `:system` vault act through way 99, after way 8 has ended, is
  refused.

**Guards.** `Edition2Pairs.lean` F006, F012. None for the faults.

### C8. Who must sign an act on keys is wider than law 32

**Wrong.** `Backed` (`:1554`) lets off every sender who holds no live key.
Law 32's one exception is her own first key.

**Change.**
`!(t.signFixed && onKeys a started) || signed a si || firstKey a started ended`:

```lean
/-- Law 32's one exception: she adds a key for herself while she holds none
(law 56). -/
def firstKey (a : Act) (started : List Item) (ended : List Id) : Bool :=
  a.ends.isEmpty && !a.starts.isEmpty &&
  a.starts.all (fun st => st.kind == .key && st.holder == a.sender.who) &&
  a.place.owner? == some a.sender.who && !holdsKey a.sender.who started ended
```

**Laws.** 32: "for every act on a person's keys, her first key apart
(law 56)." 56.

**Must not open.** A new first key on the owners' leave stays unsigned (she
holds none). The owners' revoke of another's key is then signed by its
sender's key; whose key law 32 means there is section 5, row L5.

**Closes.** K290, K279 (third). Lines 17 (third), 25.

**Turns.** `anActOnHerKeysIsSigned_false` (`F_Identity_Proofs.lean:47`):
`a2`, the unsigned revoke of B's key by A after `dropA`, is refused.

**Guards.** `Edition2Pairs.lean` F018 (`:593`), F029 (`:987`).

### C9. What is left of a permission is not its lowest

**Wrong.** `Right.meet` (`:830`) keeps the first right's cover.
`narrowedTo` (`:834`) reads the latest narrowing only. `payloadOk`'s
narrowing arm (`:1333–1335`) does not ask that the permission stands.
`maySee` (`:881–883`) reads `see` whatever the right covers.

**Change.**

```lean
def Covers.meet (c d : Covers) : Option Covers :=
  if c.within d then some c else if d.within c then some d else none

def Right.meet (r s : Right) : Right :=
  match r.covers.meet s.covers with
  | some c => { covers := c, see := r.see && s.see, write := r.write && s.write,
                give := r.give && s.give }
  | none => { r with see := false, write := false, give := false }

def narrowedTo (started : List Item) (it : Item) (r : Right) : Right :=
  (started.filter (fun n => n.kind == .narrowing && n.src == some it.id)).foldl
    (fun acc n => match n.payload with
                  | .body (.right x) => acc.meet x
                  | _ => acc) r

/-- See of a part (law 35): a right on one exact act is no see of its part. -/
def seesPart (r : Right) : Bool :=
  r.see && (match r.covers with | .part _ => true | _ => false)
```

`maySee`, `seeOk` and C4's `viewOf` ask `seesPart`. The narrowing arm of
`payloadOk` adds `stands started ended it.id`.

**Laws.** 25: "What is lent only narrows, is capped by what its lenders
hold now." 26: "Ended is ended … a narrowed permission keeps its id, and
what was lent from it stays, capped to what is left." 29: "one exact act is
one value of it." 35: "A part is read whole."

**Must not open.** A later narrowing that widens (the fold only lowers). A
borrower's narrowing that lifts her lender's (`rightNow` meets every
permission above). A write on one exact act still reaches that act
(`Right.reaches` is unchanged). Against C2: a narrowing names a right, never
a piece.

**Closes.** K265, K281, K307 (first half). Lines 6 (second), 19, 35
(first).

**Turns.**
- `whoMaySee_false` (`E_Permissions_Proofs.lean:70`): after
  `eGiveExactSee`, `maySee` of D on part 5 is false. Its first witness,
  `hWide`, turns too.
- `aNarrowingKeepsTheIdAndCapsWhatWasLent_false` (`:104`): after
  `eNarrowToA`, `rightNow` of 301 covers the one act. `hN` and `aN` turn
  too.

**Guards.** None holds the fault: at `LawsPairs/E_Permissions.lean:228–231`
the refused half (`!maySee (stateOf [eGiveExactSee]) …`) is a comment, to
be made a guard. `Edition2Pairs.lean` F025 (`:848`), F026 (`:884`), F002
(`:101`), F009 (`:323`).

### C10. A release is not read as the lend it is

**Wrong.** `released` (`:1240–1245`) reads the release's own payload.
`rightOn` (`:822`) gives no right for a release, so `rightNow`'s cap by the
permissions above (`:846–852`) never reaches it.

**Change.** `released a started src`: the release she stands on is from the
part `src`, and the see it was lent from is still there:
`it.src.any (fun j => (find started j).any (fun x => (rightNow started x src).any seesPart))`.
`rightOn` stays: a release gives its holder no see and no write of the
source.

**Laws.** 45: "The release is lent, and ends when the see it was lent from
ends."

**Must not open.** A release counted as see or write of the source for the
stored reaction. `releasedHere` (`:1251`) cannot read the source's lane
(law 3) and is unchanged.

**Closes.** K306. Line 34.

**Turns.** `storedCodeWritesOnlyWhereItsCauseSat_false`
(`H_Reactions_Proofs.lean:189`): after A narrows D's right to no see, the
reaction's row into part 1 on D's release is refused.

**Guards.** `LawsPairs/H_Reactions.lean:156–184` (`hExfil`); the guard at
`:181` holds `.judged T` and turns. `Edition2Pairs.lean` F001 (`:56`), F015
(`:517`).

### C11. "A lender above it" sees without standing

**Wrong.** `seesItem` (`:895–896`) and `Line.rightsSeenBy` (`:2099–2100`)
take as a lender above any holder of an id above, whether it stands.

**Change.** In both:
`(ancestors …).any (fun j => (find s.started j).any (fun x => x.holder == who) && stands s.started s.ended j)`.

**Laws.** 28: "by a lender above it … The same four can see it." 25: "falls
when a lender ends."

**Must not open.** Nothing on the ending side: `endBacked`'s `.lenderAbove`
rests on `liveWith`'s `stands` of the id she names, whose one hole is C3's.

**Closes.** K267. Line 7.

**Turns.** `aPermissionIsSeenByTheSameFour_false`
(`E_Permissions_Proofs.lean:36`): after g1, g2, g3 and D's end of 302,
agent 9 no longer sees 303.

**Guards.** `Edition2Pairs.lean` F009. None for the fault.

### C12. Whose an act is: one function for three jobs

**Wrong.** `actRoot` (`:860–874`) is the party a limit counts to (law 43:
`countFor` `:1824`, `Item.root` `:1909`), the reader of a refusal (law 40:
`Judged.root` `:1993`, `Line.seenBy` `:2077`) and the writer of bytes
(law 47: `.upload` `:1482`). It reads "the first right she stands on"
(`:868`, `:872`), and for an agent that the base keeps for nobody it falls
back to the root of that lend (`:867–870`).

**Change.** Two functions.

```lean
/-- Laws 40, 43: the party an act is counted to. A person: herself. An
agent: the person the base keeps it for (law 60), else the agent itself. A
run or a stored reaction: the person at the root of the lend it stands on
(as now). -/
def actRoot (a : Act) (started : List Item) (agents : …) : Party

/-- Law 47: the writer of a hold's bytes: the person at the root of the lend
its row is written under, a lend in the base among them (C3's pair). -/
def writerOf (a : Act) (started : List Item) (outside : List (Id × Nat)) (row : Start) : Party
```

`.upload`: `st.holder == writerOf a started outside x`, `x` the row the
hold names. `State.hides` (`LawsDefs.lean:354–358`) reads `it.root` in
place of the lend's root (K268), so U's three local definitions fold back.

**Laws.** 40: "for an agent's act, the person whose agent it is (law 60),
and by nobody else." 43: "For an agent she is the person whose agent it is
(law 60), not the person at the root of a lend it uses." 47: "The writer of
bytes that an agent or a run uploaded is the person at the root of its
lend." 60: "Until it is kept for an agent, a lend to that agent is a lend
to someone else's agent."

**Must not open.** A person's own act counted to another. For a run or a
stored reaction on two lends the count still takes the first right:
section L of `LAWS.md` leaves that open, and the map does not settle it.

**Closes.** K255, K268, K272, K305 (the holder), K310. Lines 8, 11 (third),
33, 38.

**Turns.**
- `aHoldIsMadeOnlyByUploading_false` (`I_Beside_Proofs.lean:277`): agent 9
  on two lends, 302 with person 4 at its top and 304 from A: a hold on a
  row written under 304 is taken only with A as holder.
- `nonInterference_false` (`U_NonInterference_Proofs.lean:27`) and
  `nonInterferenceForNamesNotHidden_false` (`U_NonInterference_Proofs2.lean:65`):
  `uRunRow`, the row of an agent the base keeps for nobody on D's lend, is
  counted to the agent; D's `uDRow` is taken in both runs and she reads no
  receipt of the agent's.

**Guards.** `LawsPairs/U_NonInterference.lean:183–192`; `:191` and `:192`
hold the fault and turn. `Edition2Pairs.lean` F011 (`:384`), F027 (`:932`).

### C13. What a limit counts is two lists

**Wrong.** `countFor` (`:1827`) and `Line.countedTo` (`LawsDefs.lean:388`)
each list `row`, `given`, `lent`. A release is a thing started in the part
and is not counted.

**Change.** `def Kind.counted : Kind → Bool` in `Core.lean` (row, given,
lent, release), read by both. The refuser's own `a.starts.length`
(`:1736`) is not a ledger row and is left.

**Laws.** 43: "One count applies to every party." 19; K218's default (items
started).

**Must not open.** A release counted twice. An ended thing counted
(`countHeld` stays).

**Closes.** K273. Line 12.

**Turns.**
- `oneCountAppliesToEveryParty_false` (`H_Reactions_Proofs.lean:119`):
  after `[limit2, install 330 7 5, release 332 …]`, `install 331` is
  refused `.limit`.
- `aTakenWriteIsWithinTheLimitInForce_false` (`B_Judging_Proofs2.lean:37`):
  under the cap of 1, A's row 502 after her release 333 is refused
  `.limit`.

**Guards.** `Edition2Pairs.lean` F005 (`:211`).

### C14. "Only takes away" has no one definition

**Wrong.** A level is a column of the table for each kind of start, and an
end has a level only where its kind's row gives `endLevel` (`:1756`; three
rows: `:2207`, `:2212`, `:2221`). So `narrowing`'s row (`:2246`,
`level := .is 2`) puts a narrowing under limits and close, and a voice that
names the end of an owner state, a challenge or an "I am here" is at
level 0 (`contentLevel`, `:1763`), which a closed lane takes.

**Change.** `narrowing`'s row: `level := .is 0`. `Kind.endsFreely`
(`LawsDefs.lean:80`) moves into `Core.lean`, and `endLevel` gives at least
1 for an end of a kind that does not end freely:
`if it.kind.endsFreely then (t.entry it.kind).endLevel else max 1 (t.entry it.kind).endLevel`.

**Laws.** 19: "an act that only takes away." 20: "nothing else changes its
owners." 26: "Narrowing is not ending."

**Must not open.** A removal by silence and the switching on of the timer
in a closed lane stay at level 0 (`levelAt` and `contentLevel` answer
before `endLevel`). The taking back of a voice in a closed lane stays (a
voice ends freely). That a closed lane takes a narrowing: section 5,
row L6.

**Closes.** K293 (first, third). Line 28.

**Turns.**
- `aLimitAppliesOnlyToWritesAndGives_false` (`D_Owners_Proofs.lean:206`,
  `b1`): D's narrowing of her own 301 under a limit of 0 is taken.
- `whatAClosedLaneTakes_false` (`D_Owners_Proofs2.lean:266`, `b7`): in the
  closed `lane3`, A's voice for "end the owner state 100" is refused
  `.close`.

**Guards.** `Edition2Pairs.lean` F007 and F013 (`:261–281`), F030
(`:1027`).

### C15. Her clock reads kinds of item, not her taken acts

**Wrong.** `answers` (`:1048–1055`) reads items by kind and holder, and
`stoppedBySent` (`:1084–1091`) two kinds of end. A taken act of hers on the
fixed path that starts none of four kinds and ends neither a voice of hers
nor the lane does not stop her clock.

**Change.** The clock reads `State.sent`. `Sent` (`:367`) gains what the
act was, drawn at `State.take` (`:1916`): `acts : List (FixedAct × Party)`,
one pair for each of here, voice, challenge, owner act (the item's holder),
taking back (the voice's holder), close (the sender), and `(.other, sender)`
for every taken act on the fixed path. `FixedAct` gains `other`, and
`FixedAct.all` holds it. In `timedOut` (`:1114–1116`) a challenge is
answered by an entry after it with a pair `(k, .person p)`, `k` in `stops`.
`answers` no longer answers.

**Laws.** 21: "Any taken act of hers on the fixed path stops the clock …
This is the default of a setting of the owner state."

**Must not open.** Another's act stopping her clock (only pairs whose party
is she). A refused act (`sent` holds taken acts). An act in a part (K264:
`sent` holds the fixed path). A dead voice still stops it (law 53).

**Closes.** K264, and line 32, which has no ledger row. Line 6 (first).

**Turns.** `herAnswerStopsHerClock_false` (`D_Owners_Proofs5.lean:212`):
owner 1's taken act on the fixed path that ends her lend to her agent stops
her clock.

**Guards.** `Edition2Pairs.lean` F020 (`:640`).

### C16. What was sent, and what a voice or a cover names

**Wrong.** `Act.sent` (`:435`) keeps `sender.key`. `contentOf` (`:991`)
drops every start with no body, so every voice act of a lane has one
content. `Content.digest` (`:995`) is the printed text, on which the
kernel's `decide` sticks.

**Change.**
- `Act.sent`: also `key := none`.
- `contentOf` keeps every start: `Body` gains
  `| voiceFor (d : Digest) (under : Option Id)`, `bodyOf` maps
  `.names c u` to `.voiceFor c.digest u` and is total, and
  `contentOf a := ⟨a.place, a.starts.map bodyOf, a.ends⟩`. `tBacked`'s
  "starts no voice" (`:1197`) is then said as `st.kind != .voice`.
- `Digest`: `structure Digest where code : List Nat`, made by one total
  function `Content.code` written by recursion on the content, with a
  theorem that it is injective. This is the heaviest member and turns none
  of the 39; if it is not closed in two tries it waits (section 3).

**Laws.** 54: "The digest covers what she sent, without the door's stamps."
32: "the signature rides beside the act on the record … and says which key;
it signs the act's digest." 53: "A voice is used up by the one act it lets
through, whoever sends that act."

**Must not open.** Another act under the same id answered as a repeat
(`sent` compares the rest).

**Closes.** K263, K296, K312, K279 (second: the key rides beside). Lines 5,
17 (second), 31, 40. K288 (line 23) and K266 (line 6, third point) are the
statements', by the ledger: an act with another `:based-on` is another act,
and seeing one exact act is seeing its id.

**Turns.**
- `aResendChangesNothing_false` (`A_Record_Proofs.lean:306`): `hereA` sent
  again with key 99 is answered `.again`.
- `aVoiceIsUsedUpByTheActItLetsThrough_false` (`D_Owners_Proofs.lean:194`):
  the voice acts 351 and 352 no longer share a content.

**Guards.** `LawsPairs/A_Record.lean:241` holds `.used`.
`Edition2Pairs.lean` F028 (`:962`), F003 (`:155`).

### C17 to C24, the small ones (none turns one of the 39)

- **C17. One seat for a person** (K256; law 18: "a person holds one
  ownership in a lane at a time"). `lawfulState` (`:1683`) already asks it
  of every owner state an act says, under `Code.perPerson`, which
  `Table.v3` sets (`:2249`). What is missing is the begun state:
  `State.wellMade` (`LawsDefs.lean:120`) gains
  `(ownerState s.started).all (fun x => distinct (x.2.seats.map (·.person)))`.
  The invariant over a reached lane is `Reached.lean`'s.
- **C18. A voice is an act of its own** (K280, first half; law 53). Where
  an act starts a voice it starts nothing else and ends nothing, asked in
  `Backed`. Line 18.
- **C19. Law 3's list** (K275). `Policy.sameFor` (`LawsDefs.lean:238`) also
  holds equal, for each agent the act names, the base's record of it
  (`agents`) and the rows of `makers` it holds. Line 14.
- **C20. Hers to learn** (K277, two of four points; law 36: "What judges a
  writer is hers to learn"). `Line.hersToLearn` (`:2083`) takes the policy
  and also gives the base's cap and global rules. An agent's person reads
  its receipts through C12. Line 16.
- **C21. Bytes against their digest** (K271, first point). Left out:
  section 3.
- **C22. The ceiling on one turn** (K270). Left out: section 3.
- **C23. A sound state may hang on itself** (K295, second half).
  `State.sound` (`:910`) asks `hangsOnEarlier` (moved from `LawsDefs`, with
  C2's clause). Line 30 (second).
- **C24. `takesT` leaves out the owners' leave** (K308, first half; law 56:
  "once the base's owners allow it, by T"). `takesT`
  (`LawsDefs.lean:142`) adds a start of kind `keyLeave`. Line 36 (first).

### Every line of `next-edition.md`, by cause

5 C16 · 6 C15, C9, the statements (K266) · 7 C11 · 8 C12 · 9 C1 · 10 C22
(left out) · 11 C21 (left out), C1, C12 · 12 C13 · 13 left out (K274) ·
14 C19 · 15 C4, C1, C7 · 16 C20, and left out (K278, two points of K277) ·
17 C7, C16, C8 · 18 C18, and the lane's id left out · 19 C9 · 20 C5, C1 ·
21 C1, C7 · 22 C2 · 23 the statements (K288) · 24 C6 · 25 C8 · 26 C4 ·
27 C2 · 28 C14, C6, C14, C2 · 29 C3 · 30 C3, C23 · 31 C16 · 32 C15 ·
33 C3, C12 · 34 C10 · 35 C9, C3 · 36 C24, C2 · 37 C3, and row L1 ·
38 C12 · 39 C2 · 40 C16 · 41 C1.

## 1. The 39, one row each

| # | Statement | Section | Goes to | In one line |
|---|---|---|---|---|
| 1 | `aResendChangesNothing` | A | C16 | |
| 2 | `anActStandsOnlyOnRightsSheHolds` | B | C4 | |
| 3 | `anIdIsMadeForItsLane` | B | C1 | |
| 4 | `aTakenWriteIsWithinTheLimitInForce` | B | C13 | |
| 5 | `aVerdictReadsHerStandingOnlyFromTheIdsItNames` | B | C4 | Neon's second negation (`seatsAccount`) is row L1 of section 5. |
| 6 | `anActComesThroughALiveSignInWay` | B | C7 | |
| 7 | `aStoredRuleCanOnlyRefuse` | C | the statement | Said of reached states: its state holds a lend that hangs on itself (K262). |
| 8 | `herAnswerStopsHerClock` | D | C15 | |
| 9 | `aSecondChallengeChangesNothing` | D | the statement | Said of an act that starts a challenge against an owner already challenged and nothing else (law 21's sentence), from a lawful first state. As it stands, any owner act by T that changes her seat breaks it (checked in Lean, `Reseat.lean`). |
| 10 | `aWellMadeStateStaysWellMade` | D | C2 | The change is in `LawsDefs`. |
| 11 | `aLimitAppliesOnlyToWritesAndGives` | D | C14 | |
| 12 | `anActThatTakesTPassesInOneWay` | D | C3 | |
| 13 | `whoMayMakeALaneIsThePolicys` | D | the statement | Said beside a base that a base's line reaches: no row of `makers` is `:system`'s. C7 refuses the making act as well. |
| 14 | `aVoiceIsUsedUpByTheActItLetsThrough` | D | C16 | |
| 15 | `onlyAnOwnerChallengesAnother` | D | the statement | Said of a reached lane: its state holds an ended ownership, held by an agent, under a base maker's id. C1 and C3 take the clash out of the core. |
| 16 | `whatAClosedLaneTakes` | D | C14 | |
| 17 | `systemOwnsNothingAndWritesNoFact` | D | C6 | |
| 18 | `aPermissionIsEndedByOneOfFour` | E | C3 | |
| 19 | `passingARightToAPersonNeedsTheRightToGive` | E | C3 | |
| 20 | `whoMaySee` | E | C9 | |
| 21 | `agentsRunsAndReactionsOnlyBorrow` | E | C6 | |
| 22 | `aPermissionIsSeenByTheSameFour` | E | C11 | |
| 23 | `aNarrowingKeepsTheIdAndCapsWhatWasLent` | E | C9 | |
| 24 | `aWriteNeedsTheRightToWrite` | E | C3 | |
| 25 | `everyKindSitsWhereTheTableSays` | F | the statement | A lend sits where what it is lent from sits, so a hand lent to her own agent sits in the policy (laws 22, 24, 57; K259). |
| 26 | `anAgentIsOnePersonsAgent` | F | C1 | |
| 27 | `anOwnerCountsOnce` | F | the statement | Its second half is said of reached states: its state holds a permission given from a voice, which no act can start. |
| 28 | `anActOnHerKeysIsSigned` | F | C8 | |
| 29 | `everyActOnTheFixedPathIsSigned` | F | C7 | |
| 30 | `noRightReachesThePolicyOrAPersonsRecord` | F | the statement | A lent hand is a hand of a piece (C2's `handOf`), not a right on a part (K259). |
| 31 | `replacesNamesARowOfItsCellAndNeedsSee` | G | C3 | |
| 32 | `oneCountAppliesToEveryParty` | H | C13 | |
| 33 | `storedCodeWritesOnlyWhereItsCauseSat` | H | C10 | |
| 34 | `aChainOfLendsHasAMaximum` | H | C2 | |
| 35 | `aHoldIsMadeOnlyByUploading` | I | C12 | The listed negation (two lends). Neon's draft one is C3's. |
| 36 | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` | I | C3 | |
| 37 | `nonEscalation` | T | the statement | Said of reached states whose begun state holds a hand only for a person (K314). |
| 38 | `nonInterference` | U | C12 | Its `_clash` negation is C1's. |
| 39 | `nonInterferenceForNamesNotHidden` | U | C12 | Its `_bySent` negation is the statement's: the hypothesis holds `sent` equal (K260). |

How the rows were read: from each theorem's own comment and history in
`proofs/Machine/Proofs/Laws/`, and the section's prove report. The text of
a statement was read for row 9 only. Rows 7, 13, 15, 27 and 37 rest on the
prove reports' word that the state is one no history reaches.

## 2. The order of mending

1. **C1**, then **C16** and **C15**: they change types (`Id`,
   `Party.agent`, `Body`, `Sent`, `FixedAct`), which every later definition
   names. C1 first: its `Id` is in 38 definitions.
2. **C12 with C3**: `draftStanding` returns pairs, and the root of a lend
   in the base is read from them. C3 is one of rule 1's two causes and
   comes before any other change to a lend.
3. **C2**, the other cause of rule 1.
4. **C4, then C5**: they change the clause of `liveWith` that C3 has just
   changed, in that order, so it is written once more each and not undone.
5. **C9, C10, C11**: rights. C10 and C4 call C9's `seesPart`.
6. **C6, C7, C8**: lines of `payloadOk` and `Backed`.
7. **C13, C14**: the count and one row of the table.
8. **C17, C18, C23**, and in `LawsDefs` **C19, C20, C24** with C2's and
   C12's halves there.

Each of steps 4 to 7 touches a lend, a hand or a draft lane somewhere; the
"must not open" lines of C2 and C3 are read after each.

## 3. What is left out of this edition, and why

- **The interpreters** (K274, K278). The core holds no interpreter and no
  runner; C's four statements stand off it, and a stored reaction's receipt
  waits on whose its count is (section L: "chosen when the interpreters are
  merged").
- **C22, the ceiling on one turn** (K270; law 49). A turn is the door's or
  the runner's, and the core has neither. A field that no definition reads
  would only let J's statement pass.
- **C21, bytes against their digest** (K271, first point; law 46). It needs
  a model of a salted digest, which is brief A's bytes; no verdict reads
  the bytes, so no statement of the judge turns on it.
- **A lane's id made from its maker** (K280, second half; law 55). The
  model's store finds a lane by number (`Store`, `Whole`, `Arrival`). To
  say "nobody else can make it first" the store must be keyed by maker and
  value, and every history that makes a lane changes. C1 mends the half the
  judge can hold: one line, one lane in its ids. `aLaneIsMadeOnce` stays
  half said.
- **Of K277:** no hidden count on a receipt and "she can raise it", and
  layers inside a line's read. They are reads that no verdict makes; G's
  statements carry them in `LawsDefs`.
- **`Digest`'s type** (K263, in C16), only if two tries do not close it.
- **Open in section L of `LAWS.md`, not the map's to settle:** whose count
  a run's or a stored reaction's acts go to on two lends (C12 keeps the
  first right); who may send an act that takes T.

## 4. The fifth pass in the model

An id is the data it was made from, with no hash, as `ActId` already is.

**An item's id: `Id` becomes a structure.**

```lean
structure Id where
  act : ActId
  index : Nat
deriving DecidableEq, Repr, Inhabited
```

The judge checks it as it checks an act's id: the i-th start of `a` has the
id `⟨a.id, i⟩`. Two ids made from different things are then unequal by the
structure's own injectivity, in a line and across lines, with nothing to
prove. The same act sent again gives the same ids.

The other road, **`Id` stays a `Nat` with a maker the judge checks**, needs
a function from an act's id and an index into `Nat` that is injective: an
encoding of `ActId` (which is recursive, and holds a `Party`), a pairing,
and a theorem that the whole is injective, with no library. Without that
function the number stays the sender's pick, another party can start it
first, and U's clash stays.

| | Structure | `Nat` with a maker |
|---|---|---|
| Definitions of `Core.lean` changed by the type | 5: `Id`, `distinct`, `OwnerState.family`, `bySilence`, `tBacked`; 1 added (checked in Lean, `CoreIdStruct.lean`: 0 errors) | 0 |
| Definitions that name `Id` and keep their text | 38 in `Core.lean`, 3 in `LawsDefs.lean` (counted by script over the digest's entries; `LawsDefs` not compiled) | all |
| Definitions added | the check | the check, and at least 3 for the encoding |
| New theorems the statements lean on | none | the encoding is injective |
| Proofs the judge's check turns | every history that starts an item under a plain number: 130 literal `id := n` under `Machine/`, and the helpers of `Pairs.lean` | the same |
| Proofs the type turns | those that read `distinct` over ids (10 proof files name it) and the family over ownership ids (2 files) | none |

The check turns the same proofs on both roads. Beyond it the `Nat` road
turns fewer of the proofs that exist; it adds a proof that does not exist
and that every statement about ids then cites. **The map's choice is the
structure**: it is the smaller change to the core, it needs no theorem, and
it is the only one of the two that makes a base's id and a lane's id
unequal without a statement saying so, which is where C3's histories came
from. The runner can turn this.

In the scratch core two things keep the change at five definitions.
`distinct` is made generic. The family is keyed by person, not by ownership
id: `Family` stays on `Nat`, so S's five proofs keep their types, and it is
law 18's own word ("Owners are counted by person"). With one seat for a
person (C17) the two keys name the same owners.

**An agent's id.** `Party.agent (id : AgentId)`,
`structure AgentId where person : Nat; value : Nat`. A record under an id
whose person is not its sender is refused (law 60). The base still keeps
the fact, and the judge reads the fact, not the id. `.agent n` is written
225 times in 27 files under `Machine/`.

**The older fixtures.** A number stands for an id that no act of the line
made: `instance : OfNat Id n := ⟨⟨.picked .system 0 n, 0⟩⟩` (in the scratch
core), and `instance : OfNat AgentId n := ⟨⟨0, n⟩⟩`. With these the older
files still read. The two checks (an item's id is made from its act; an
agent's record is under an id made from its person) are then false of
nearly every older history. The map's fork: both sit behind one field of
`Table`, as `idsOnce` and `signFixed` do; `Table.v3` leaves it off, and
`Table.v5 := { Table.v3 with madeIds := true }` is the table of the fifth
pass, which `Edition3Pairs.lean`'s three guards and stage 3's statements on
ids are claimed for. The field only refuses, so one lemma (an act taken
under `v5` is taken under `v3`, and so a history of `v5` is one of `v3`)
would carry every statement of the form "a taken act …" from `v3` to `v5`;
this is worked by hand and not checked. Under `Table.v3` a second person's
record of an agent is then still taken: K313 is closed in `v5`. The other
way is to move 1340 guards to made ids inside the mend's 90 minutes. This
too is the runner's to turn.

**The two refusals** are one (C5): an act that names an item not hers and
one that names an item not there both get `.refused .live`. This needs no
field: it is on in every table. R2's own line holds: the made id does not
make an id hard to guess; what closes the leak is the one refusal.

**The bytes** (16 bytes, the hash, whether it takes the kind of id) are
brief A's.

## 5. For the ledger

Where two laws pull apart. Each is a row, not a choice of the map's.

- **L1.** Law 59, "A verdict reads her standing from those ids and nowhere
  else", against law 17, "the owner act, which states the whole change at
  once: each ownership it keeps, ends or starts, by its id". `seatsAccount`
  (`:1209`) refuses an owner act for a live ownership it does not account
  for, named or not. K309 marks that a fault under law 59; under law 17 the
  refusal is the law's. The map leaves `seatsAccount` as it is.
- **L2.** Law 55, "the agent stands in it on its lend in the base", against
  law 39, "`:replaces` … needs see", with law 29, "See and write are
  separate rights". The lend is of a right to make lanes; no law says
  whether standing on it in the draft carries see. K295 took "no see", and
  C3 follows it: an agent then cannot replace a row in its own draft
  without a lend of see from its person.
- **L3.** Law 47, "The writer of bytes that an agent or a run uploaded is
  the person at the root of its lend", against law 43, "For an agent she is
  the person whose agent it is (law 60), not the person at the root of a
  lend it uses". One upload by an agent then has two persons: its bytes are
  the lender's, its count and refusals its person's. Section L still lists
  "whose bytes an agent uploaded" as open, while K305 reads law 47 as
  settling it. C12 follows law 47.
- **L4.** Law 18, "Owners are counted by person", and law 21, "A challenge
  against an owner already challenged changes nothing", against law 26,
  "Ended is ended: giving again is a new permission with a new id". The
  core holds a challenge against her ownership (`challengesOwnership`,
  `:1109`), so an owner act by T that seats her under a new id clears an
  open challenge (checked in Lean, `Reseat.lean`). Whether a challenge is
  against the person or her seat is not said.
- **L5.** Law 32 by Q2, "an act on a person's keys is signed by a key of
  hers", against law 56, "A key is revoked by its person, or by the base's
  owners by T". The owners' revoke cannot be signed by a key of the person
  whose key it ends; the core reads "a key of the sender's" (`:1552`). C8
  keeps that reading.
- **L6.** Law 20, "still takes acts that only take away: the ending of a
  permission and the erasing of bytes beside the line", against law 26,
  "Narrowing is not ending". K293 reads a narrowing as taking away under
  law 19, so a limit does not reach it; with C14 a closed lane takes it
  too, which law 20's list does not name.

Found while mapping, not law against law:

- The base cannot hold an agent's lend of a right to make lanes (C3;
  checked in Lean). No ledger row says so; K027 says where the lend sits
  and K233 that no history holds a base's act.
- Line 32 of `next-edition.md` (`stoppedBySent`, D's fifth prover) has no
  ledger row; C15 closes it. The file has changed since the rows were
  taken: K284 and K285 cite a line 21 (build B's) that it no longer holds,
  and K286 to K296 cite a number one higher than where their text now
  stands.
