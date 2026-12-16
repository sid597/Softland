# E_Permissions: the break (stage 3, step 2; fable), on `Frozen: 28c5f962`

Statements read (7, those the mend changed or added):
passingARightToAPersonNeedsTheRightToGive, onlyAnOwnerGivesToEveryone,
agentsRunsAndReactionsOnlyBorrow, aPermissionIsEndedByOneOfFour,
eachOfTheFourCanEndAPermission, aPermissionIsSeenByTheSameFour, whoMaySee.

Counts (rule 7):

- **The statement is weak: 1** (checked in Lean 1, by hand 0).
- **The core is wrong: 0** not settled (checked in Lean 0, by hand 0).
- **Settled by the map or `next-edition.md`: 3** (not counted; each read again
  in Lean on one history).
- Holds: 3 (worked by hand).

Judge: from `proofs/`,
`timeout 540 lake env lean .lake/scratch/E_Permissions/r5-break.lean`: exit 0,
one deprecation warning (`if_neg`), and
`'R5BreakE.the_three_stand_of_the_mutant' depends on axioms: [propext, Quot.sound]`.
That a false `#guard` fails here was checked through `lake env lean --stdin`
with two guards turned (both answered "did not evaluate to `true`").

One thing assumed, for every history below: they run on E4's lane 5 from
`Whole.begin eD [5]`, which no longer witnesses `ReachedWhole` (a line of
`next-edition.md`, "mend · stage 1 · law 23 · D1"). The guards show the
verdicts on that line; that the line is `ReachedLane Table.v5` is not shown.
The theorem of break 1 does not depend on it.

## One row per statement

| Statement | Verdict | Way | Mark | Smallest case |
|---|---|---|---|---|
| passingARightToAPersonNeedsTheRightToGive | holds | by hand | — | `startBacked`'s `.give` and `.lend` arms take a start held by a person only with `srcItem` from `stood` (held by her or everyone, named) and `s.give`; `liveWith` gives `stands`; `Table.idsOf` changes only the ids of starts (`madeStarts`), so `st.src` is read as sent |
| onlyAnOwnerGivesToEveryone | **the statement is weak** (says less than its law) | checked in Lean | break 1 | a lend to everyone by someone who is not an owner is said by none of law 24's three: a judge that takes person 4's lend of see to everyone, from a give that carries the right to give, keeps all three true |
| agentsRunsAndReactionsOnlyBorrow | holds | by hand | — | `.give` takes a holder that is a person or everyone and nothing else; an ownership by `.ownerAct` (`st.holder == .person s.person`); `.hand`, `.maker` by `payloadOk` (`isPerson`); `.lent`, `.release` by `lasts = whileSource` |
| aPermissionIsEndedByOneOfFour | false on the frozen core, **settled** (D6; `next-edition.md`, "mend E (pilot) · law 28", first line); the new D7 half holds by hand | settled half read again in Lean | settled 1 | person 4 ends person 5's give to person 6, naming the give to everyone: taken |
| eachOfTheFourCanEndAPermission | holds | by hand | — | each of the four arms gives its `endBacked` ender (`.holder`, `.giverById`, `.lenderAbove`, `.oneOwner`) and its arm of `namesSee`; the statement's giver (`it.giver`) is narrower than the core's, so it stays true |
| aPermissionIsSeenByTheSameFour | false on the frozen core, **settled** (D6; `next-edition.md`, "mend E (pilot) · law 28", second line) | read again in Lean | settled 2 | person 7, who holds nothing, sees person 5's give to person 6 |
| whoMaySee | false on the frozen core, **settled** (D6; `next-edition.md`, "mend after the read · laws 25, 35") | read again in Lean | settled 3 | agent ⟨4, 9⟩ may see part 5 by the give to everyone and holds no item |

## Break 1: a lend to everyone (weak, checked in Lean)

**The law.** Law 24, sixth pass: "Passing a right to another person needs the
right to give it ... The right to give reaches named parties. Giving to
everyone is apart from it: until a permission can carry that, only an owner
gives to everyone."

**What the three say.** `passingARightToAPersonNeedsTheRightToGive` reads a
give or a lend whose holder is a person. `onlyAnOwnerGivesToEveryone` reads a
start of kind `.given` held by everyone. `agentsRunsAndReactionsOnlyBorrow`
asks of a lend only that it hangs on a source. So a start of kind `.lent`
held by everyone falls through all three: whoever sends it, whatever it
stands on.

**Why that is less than the law.** The mend's comment says the law is silent
on a lend to everyone. It is silent on whether an *owner* may lend to
everyone. It is not silent on someone who is not an owner: a lend to another
party needs the right to give (the first statement says so of a lend to a
person), and that right "reaches named parties". A lend to everyone from a
permission is the right to give reaching everyone. The frozen core refuses
every lend to everyone (D6), so the core is right; the statements would not
see a core that stopped refusing.

**The mutant** (`r5-break.lean`): `judge'` is the core's judge, but an act
whose starts are all lends to everyone that hang on a source is taken.
`the_three_stand_of_the_mutant`: if the three statements hold of the core's
judge, they hold of `judge'` (each statement with the judge a parameter is
its statement by `rfl`: `P1_is`, `P2_is`, `P3_is`). The mutant changes one
verdict of the judge and not the reached lines (`nextActAt` is the frozen
core's): it shows what the text of the three leaves out, not a whole second
core.

**What the mutant takes.** Owner 1 makes lane 5 and gives person 4 see, write
and give on part 5 (`gFull`, id `G`). Person 4, who owns nothing, lends see of
part 5 to everyone from `G` (`lendAll`). The core: `.refused .backed`. The
mutant: `.taken`. After `State.take` of it, person 7, who holds nothing, may
see part 5 (`maySee`), where before she may not.

**For the next mend.** A clause that does not pin the open half: a taken
lend to everyone comes from a live ownership of its sender's own, which she
names (true on the core for want of any taken lend to everyone, and still
true if an owner's lend to everyone is opened later). Not checked: whether a
statement outside the seven I read (`noStartExceedsItsSource`, which the
first statement's comment names) already holds such a lend to its source's
width; it would not hold it to an owner, and person 4's lend above is within
its source.

```lean
def lendsToAll (a : Act) : Bool :=
  !a.starts.isEmpty && a.starts.all (fun st =>
    decide (st.kind = .lent) && decide (st.holder = .everyone) && st.hangs && st.src.isSome)

def judge' (b : BaseRecord) (s : State) (a : Act) : Verdict :=
  if lendsToAll a = true then .taken else judge Table.v5 b s a

theorem P1_is : P1 (judge Table.v5) = passingARightToAPersonNeedsTheRightToGive := rfl
theorem P2_is : P2 (judge Table.v5) = onlyAnOwnerGivesToEveryone := rfl
theorem P3_is : P3 (judge Table.v5) = agentsRunsAndReactionsOnlyBorrow := rfl

theorem the_three_stand_of_the_mutant
    (h1 : passingARightToAPersonNeedsTheRightToGive) (h2 : onlyAnOwnerGivesToEveryone)
    (h3 : agentsRunsAndReactionsOnlyBorrow) : P1 judge' ∧ P2 judge' ∧ P3 judge' :=
  ⟨P1_mutant (P1_is ▸ h1), P2_mutant (P2_is ▸ h2), P3_mutant (P3_is ▸ h3)⟩

def hP : List Act := h0 ++ [gFull]
def sP : State := (lineOf Table.v5 hP).state
def bP : BaseRecord := (wOf Table.v5 hP).base.2
def lendAll : Act := eLend (pers 4) 40 G .everyone see

#guard ok Table.v5 hP && vs Table.v5 hP == [T, T]
#guard vs Table.v5 (hP ++ [lendAll]) == [T, T, R .backed]
#guard judge Table.v5 bP sP lendAll == .refused .backed
#guard judge' bP sP lendAll == .taken
#guard !sP.started.any (fun it => it.kind == .ownership && it.holder == .person 4)
#guard (find sP.started G).any (fun it =>
  it.holder == .person 4 && (rightNow sP.started it (.part 5)).any (·.give))
#guard !maySee sP (.person 7) (.part 5)
#guard maySee (sP.take (Table.v5.idsOf lendAll) (judgingPoint Table.v5 sP lendAll))
  (.person 7) (.part 5)
```

`P1`, `P2`, `P3`, `P1_mutant`, `P2_mutant`, `P3_mutant` are in the file
(`proofs/.lake/scratch/E_Permissions/r5-break.lean`, lines 17 to 101).

## Settled (not counted), read again on `E5`'s history

All three are the mend's own finding ("False on the frozen core" in
`E_Permissions-mend.md`) and lines of `R5/next-edition.md` under D6. The
history: owner 1 gives everyone see and give on part 5 (`All`); person 5
gives person 6 see from it (`G56`). The tags are the lines' own.

1. `aPermissionIsEndedByOneOfFour`, first half. `endBacked`'s `.giverById`
   and `namesSee` read the giver as whoever holds the source
   (`x.heldBy who`), so person 4 ends `G56`. One person and her agents reach
   it: no. Wrongly takes an act: yes.
2. `aPermissionIsSeenByTheSameFour`. `Line.rightsSeenBy`'s giver branch
   reads `x.heldBy who`, so person 7 sees `G56`. One person and her agents
   reach it: no. Takes an act or touches a stored form: no. The same cause
   answers `who = .everyone` (by hand).
3. `whoMaySee`. `maySee` reads `it.holder == .everyone` for any party, the
   statement `it.heldBy who`, which reaches persons only. One person and her
   agents reach it: yes. Takes an act or touches a stored form: no. The line
   itself says which reading is right "is not said"; the statement takes law
   25's. For a person and for `.everyone` the two sides agree; the rest of the
   right side follows `rightNow`'s fold of `Right.meet` clause by clause (by
   hand: a cover that does not meet leaves no flag, and no later meet lifts
   it).

```lean
#guard (find lA.state.started G56).map (·.giver) == some (some (.person 5))
#guard (find lA.state.started G56).all (fun it => it.holder == .person 6 && !it.hangs)
#guard vs Table.v5 (hAll ++ [eEnd (pers 4) 33 (.part 5) [G56] [All]]) == [T, T, T, T]

#guard (lA.rightsSeenBy (.person 7)).any (fun it => it.id == G56)
#guard !lA.state.started.any (fun it => it.holder == .person 7)

#guard maySee lA.state (.agent ⟨4, 9⟩) (.part 5)
#guard !lA.state.started.any (fun it => it.heldBy (.agent ⟨4, 9⟩))
```

These three stay false until the next edition reads `it.giver` and
`Item.heldBy` in those four definitions; no proof of them can close on the
frozen core.

## Worked by hand (no break; not for the mender as checked)

Assumed in every "holds, by hand" above and below: `Table.v5`'s entries for
`.given`, `.lent` and `.release` (their `startedBy`, `lasts` and `endedBy`)
were not opened. They are read from the arms of `startBacked` and
`endBacked` and their comments, and from `E5`'s guards (a give and an end by
each of the four taken). That a release is started through the `.lend` arm
is the largest of these.

- **The D7 half of `aPermissionIsEndedByOneOfFour`.** `step` ends
  `s.ended ++ a.ends ++ usedBy s (Table.v5.idsOf a)` (`State.take`,
  `Core.lean:2593`). An id of `usedBy` that is a right (`isRight`, so not a
  voice) is a source of a write that the act stands on, whose `rightNow` at
  the act's place covers one exact act and reaches the act as the gate reads
  it, or an id above it whose `rightNow` there has the same cover.
  `Right.reaches` reads the cover alone (`Core.lean:1410`), so the one above
  reaches the act too. `idsOf` leaves `standsOn`, `ends` and `place` as sent.
  The clause follows.
- **Sources everyone holds, under lends and releases.** `.giverById` would
  also pass for a lend or a release whose source everyone holds, which the
  statement's lender arm (`x.holder = sender`) would not cover. No such item
  is started: the `.lend` arm refuses a source held by everyone
  (`it.holder != .everyone`), for a release too (the same arm).
- **`eachOfTheFourCanEndAPermission` stops at `endBacked` and `namesSee`**, as
  in run 4; its comment says the rest of the judge is not this law's. Not
  tried with a mutant of the rest of the judge.
