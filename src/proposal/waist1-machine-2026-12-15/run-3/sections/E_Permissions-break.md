# Section E (Permissions): the break

Frozen core d7a609cc, the section's mend at 7c5be306. Nothing of the machine was changed.
Scratch: `proofs/.lake/scratch/E_Permissions/break1.lean`, `break2.lean` (both run with
`lake env lean`, from `proofs/`).

**Statements read: 14. Broken: 8.**

- **Checked in Lean: 4.** `aNarrowingKeepsTheIdAndCapsWhatWasLent` (false on the core, and
  too weak), `anOwnerHoldsEveryPartOfHerLane` (false as written), `whoMaySee` (off target),
  `aPermissionIsSeenByTheSameFour` (false on the core: the mender's own finding, confirmed).
- **Part checked: 1.** `passingARightToAPersonNeedsTheRightToGive` (too weak: the forbidden
  case is checked, the mutant is by hand).
- **By hand: 3.** `agentsRunsAndReactionsOnlyBorrow`, `onlyAnOwnerSetsARuleALimitOrASetting`,
  `aPermissionKeepsWhoGaveItAndWhatFrom`. Not for the mender as they stand.

A theorem below that says "false" is proved with `native_decide` (it rests on the compiler,
`#print axioms` shows the `native_decide` axioms and no `sorry`). An `#eval` is marked as one.

## The worst: a later narrowing widens (a fault of the core, for the next edition)

`narrowedTo` (Core 834) reads only the **latest** narrowing of a permission, and `payloadOk`
(Core 1333) asks nothing of a narrowing's right against what is left. A narrowing is started
by whoever may end the permission (`.mayEnd`), its holder among them. So the holder of a
narrowed permission takes it back to the full grant with one more narrowing. Checked on the
frozen core, `Table.v3`, by `#eval`:

| History | Verdicts | What it breaks |
|---|---|---|
| A gives D full on part 5 (301). A narrows 301 to see only. D's row. D narrows 301 to full. D's row. | T, T, **R**, T, **T** | 26 "capped to what is left"; 24 "nobody raises her own standing" |
| A gives D full. A narrows 301 to write only. D's give to person 5. D narrows 301 to full. D's give. | T, T, **R**, T, **T**; `maySee` D part 5: false, then true | the same, for see and for give |
| A gives D full. D lends write and give to agent 9 (302). D narrows 302 to nothing. Agent 9's row. **Agent 9** narrows 302 to write and give. Agent 9's row. | T, T, T, **R**, T, **T** | 25 "capped by what its lenders hold now": the borrower undoes her lender's narrowing |

Four statements of this section are true of these histories, because they read `rightNow`
or `narrowedTo` and so say what the core does: `aNarrowingKeepsTheIdAndCapsWhatWasLent`,
`whoMaySee`, `aWriteNeedsTheRightToWrite`, `passingARightToAPersonNeedsTheRightToGive`.

What the core needs: what is left of a permission is the meet of **every** narrowing of it,
not the latest (or a narrowing wider than what is left is refused). The statement that would
have caught it: after a taken act that starts a narrowing, for every item and place,
`rightNow` gives no flag it did not give before.

## One row per statement

| Statement | Law | Verdict | Way | Mark | Smallest case |
|---|---|---|---|---|---|
| `passingARightToAPersonNeedsTheRightToGive` | 24 | broken | too weak | part checked | The conclusion asks neither that the source stands nor that the act stands on it (`aWriteNeedsTheRightToWrite` asks both). Its conclusion holds of D's give from 301 after 301 was ended; the frozen core refuses that act. A core that does not ask the source to be live leaves the statement true (by hand). Also true of the widening history above. |
| `agentsRunsAndReactionsOnlyBorrow` | 16, 25 | weak, by hand | too weak | by hand | It says who may *receive*. "What a borrower passes on is lent from her borrow" is not in it: its conclusion (and law 24's) holds of agent 9 *giving* from its lend 302 to a person (`#eval`; the core refuses it). The older `noGiveUnderALend` (`Statements.lean` 274) may say it: read by name only. |
| `anOwnerHoldsEveryPartOfHerLane` | 28 | **broken: false as written** | hypotheses too wide | checked (theorem `owner_false`) | `lane3` plus one item: a narrowing that names A's ownership 101 with no see. The state is well made, 101 stands, and `maySee` A part 77 is false. `wellMade` does not ask that a narrowing names a permission; the judge does (`payloadOk`), so the state is not reached. Also: the first conjunct (`rightOn o (.part n) = ...`) is given by the definition from `o.kind = .ownership` alone (`simp [rightOn, h]`), with no use of well made, holder or stands. And "writes, can give" is said as a right read, not as a taken act (by hand). |
| `aPermissionIsEndedByOneOfFour` | 28 | holds | | by hand | The enders of the table are holder, giver by id, one owner (give) and holder, lender above, one owner (lend, release) (`#eval`); `liveWith` gives the "stands". Not tried: a draft lane where an id of `draftStanding` is also an ended id of the lane. |
| `eachOfTheFourCanEndAPermission` | 28 | holds | | by hand | It says `endBacked`, not "taken", and says so itself. |
| `whoMayEndAPermissionMaySeeIt` | 28 | holds | | by hand | `hiddenIsMissing` is on in `Table.v3` (`#eval`), and `seesItem` has the clauses of `rightsSeenBy`. |
| `aPermissionIsSeenByTheSameFour` | 28 | **broken: false on the core** (known) | | checked (`#eval`) | g1, g2, g3, D ends 302: agent 9 still sees 303, 302 does not stand, and 301 above it is D's. The mender's report says the same; the core needs `stands` in the lender-above clause. |
| `anOwnershipIsEndedOnlyByAnOwnerAct` | 28 | holds | | by hand | `endedBy` of an ownership is `[.ownerAct]`. |
| `aPermissionIsOnOnePartAndGivesWhatItSays` | 29 | holds | | by hand | The second conjunct is an unfolding of `rightOn`; the first is kept by `r.within s` on a source read at the act's place. |
| `aPermissionKeepsWhoGaveItAndWhatFrom` | 26 | weak, by hand | too weak | by hand | "An ownership among them": what an ownership keeps is not said. It says `∃ it ∈ started` with the id, not what `find` gives for that id. |
| `aNarrowingKeepsTheIdAndCapsWhatWasLent` | 25, 26 | **broken twice** | false on the core; too weak | checked (theorem `narrowing_false`; `#eval`) | **False:** A gives D 301, B ends 301, D narrows 301 standing on nothing: taken, and 301 is in `ended` after the step, so the first conjunct fails. No hypothesis says `i` was not ended. **Too weak:** it compares what is left only with this act's own `q`, so the widening histories above pass it (at the widening act `q` is the full right). "What was lent from it stays" is not said either: only `i` itself is said not ended (by hand). |
| `whoMaySee` | 25, 29, 35 | broken | off target | checked (`#eval` of the history) | It says "whose see is left by its **latest** narrowing (law 26)". Law 26 says "capped to what is left". Second history above: D may not see part 5, then may, by her own narrowing. The statement is a true unfolding of the core, and it writes the core's fault down as the law. |
| `aWriteNeedsTheRightToWrite` | 29 | holds | | by hand | It holds as said. It reads `rightNow`, so the write that comes back in the first and third histories passes it. |
| `onlyAnOwnerSetsARuleALimitOrASetting` | 50, 52 | weak, by hand | too weak | by hand | Starts only: "lift stored rules" (an end) is not said, and "one owner is enough" is a value of the table, not a taken act. Law 52 is section D's. `isPiece` is false for the three kinds (`#eval`), so no hand of the policy starts one. |

## For the mender (checked claims only)

1. `aNarrowingKeepsTheIdAndCapsWhatWasLent`: add `i ∉ s.ended` (or say `i` is ended after
   exactly when it was before). The stronger sentence, that no flag comes back, is false on
   the frozen core: it goes to the next edition with the fault above.
2. `anOwnerHoldsEveryPartOfHerLane`: claim `maySee` for states that are reached, or add that
   no narrowing names `o.id`. `LawsDefs.lean` is frozen, so `wellMade` cannot take it now.
3. `whoMaySee`: the words "latest narrowing" follow the core; the law's sentence follows only
   after the core's change.
4. `passingARightToAPersonNeedsTheRightToGive`: add `it.id ∈ a.standsOn` and
   `stands s.started s.ended it.id = true`, as `aWriteNeedsTheRightToWrite` has.

## For the next edition (the core)

- `narrowedTo`: the meet of every narrowing, not the latest; or `payloadOk` refuses a
  narrowing wider than what is left. Today a holder, and a borrower, widens back.
- A narrowing of an ended permission is taken (`.mayEnd` asks `endBacked`, which does not
  ask that the id is live).
- `rightsSeenBy`, `seesItem`, `endBacked .lenderAbove`: `stands` for the lender above (the
  mender's item, confirmed).

## The Lean of each checked break

Shared by both files:

```lean
import Machine.Laws.E_Permissions
import Machine.LawsPairs.E_Permissions
open Machine Machine.Pairs Machine.LawsPairs

def narrowTo (id : Id) (s : Sender) (src : Id) (holder : Party) (r : Right) (on : List Id := []) : Act :=
  { id := own s id, sender := s, place := .part r.part,
    starts := [{ id := id, kind := .narrowing, holder := holder, payload := .body (.right r),
                 src := some src }],
    standsOn := on }
def full5 : Right := ⟨5, true, true, true⟩
def seeOnly : Right := ⟨5, true, false, false⟩
def wOnly : Right := ⟨5, false, true, false⟩
def o101 : Item := (lane3.started.filter (fun it => it.id == 101)).headD (Item.ownership ⟨101, 1, 1⟩)
```

### A later narrowing widens (`aNarrowing…` too weak, `whoMaySee` off target)

```lean
def hWidenA : List Act :=
  [g1, narrowTo 350 (me 1) 301 (.person 4) seeOnly [101], rowIn 510 (me 4) 5 301 2,
   narrowTo 351 (me 4) 301 (.person 4) full5 [301], rowIn 511 (me 4) 5 301 3]
#eval (verdicts .v3 b0 lane3 hWidenA).map (· == T)
-- [true, true, false, true, true]      (the same with D's narrowing standing on nothing)
-- rightNow of 301 on part 5 after act 2: see only; after act 4: see, write, give

def hBlindE : List Act :=
  [g1, narrowTo 350 (me 1) 301 (.person 4) wOnly [101], give 306 (me 4) 301 (.person 5) seeOnly,
   narrowTo 351 (me 4) 301 (.person 4) full5 [301], give 307 (me 4) 301 (.person 5) seeOnly]
#eval ((verdicts .v3 b0 lane3 hBlindE).map (· == T),
  maySee (stateOf (hBlindE.take 2)) (.person 4) (.part 5),
  maySee (stateOf (hBlindE.take 4)) (.person 4) (.part 5))
-- ([true, true, false, true, true], false, true)

def hAgent : List Act :=
  [g1, g2, narrowTo 353 (me 4) 302 (.agent 9) ⟨5, false, false, false⟩ [301],
   rowIn 513 (agent 9) 5 302 4,
   narrowTo 354 (agent 9) 302 (.agent 9) ⟨5, false, true, true⟩ [302],
   rowIn 514 (agent 9) 5 302 5]
#eval (verdicts .v3 b0 lane3 hAgent).map (· == T)
-- [true, true, true, false, true, true]
```

### `aNarrowingKeepsTheIdAndCapsWhatWasLent` is false on the core

```lean
def sEnded : State := stateOf [g1, endG]
def aNarrowEndedD : Act := narrowTo 352 (me 4) 301 (.person 4) seeOnly []
def i301 : Item := (sEnded.started.filter (fun it => it.id == 301)).headD o101
def stN : Start :=
  { id := 352, kind := .narrowing, holder := .person 4, payload := .body (.right seeOnly),
    src := some 301 }
theorem narrowing_false : ¬ Machine.Laws.aNarrowingKeepsTheIdAndCapsWhatWasLent := by
  intro h
  have h2 := (h b0 sEnded aNarrowEndedD stN 301 i301 seeOnly (by native_decide) (by native_decide)
    (by native_decide) (by native_decide) (by native_decide) (by native_decide) (by native_decide)
    (by native_decide) (by native_decide)).1
  exact absurd h2 (by native_decide)
-- no error. The same narrowing sent by A, standing on 101, is taken too (#eval).
```

### `anOwnerHoldsEveryPartOfHerLane` is false as written

```lean
def sBad : State :=
  { lane3 with started := lane3.started ++
      [{ id := 900, kind := .narrowing, holder := .person 1,
         payload := .body (.right ⟨77, false, false, false⟩), src := some 101, place := .part 77 }] }
def lBad : Line := { lineOf [] with state := sBad }
#eval (sBad.wellMade, o101.kind == .ownership, o101.holder == .person 1,
  stands sBad.started sBad.ended 101, maySee sBad (.person 1) (.part 77),
  maySee lane3 (.person 1) (.part 77))
-- (true, true, true, true, false, true)
example (o : Item) (n : Nat) (h : o.kind = .ownership) :
    rightOn o (.part n) = some ⟨n, true, true, true⟩ := by simp [rightOn, h]
theorem owner_false : ¬ Machine.Laws.anOwnerHoldsEveryPartOfHerLane := by
  intro h
  have h2 := (h.2 lBad o101 1 77 (by native_decide) (by native_decide) (by native_decide)
    (by native_decide) (by native_decide)).2.1
  exact absurd h2 (by native_decide)
-- no error
```

### `aPermissionIsSeenByTheSameFour` is false on the core (confirmed)

```lean
def hDead : List Act := [g1, g2, g3, endOf 311 (me 4) (.part 5) [302] [301]]
#eval ((lineOf hDead).verdicts.map (· == T), ((lineOf hDead).rightsSeenBy (.agent 9)).map (·.id),
  live hDead 302, live hDead 301,
  ancestors (stateOf hDead).started true ((stateOf hDead).started.length + 1) 303)
-- ([true, true, true, true], [302, 303], false, true, [302, 301])
```

Agent 9 sees 303. The right side of the statement is false for it (by hand, from the values
above): it does not hold 303; 303 hangs; of the two ids above 303, 302 does not stand and 301
is D's; it owns nothing.

### `passingARightToAPersonNeedsTheRightToGive`: the conclusion, of a source that does not stand

```lean
def aGiveFromEnded := give 306 (me 4) 301 (.person 5) seeOnly
example : ∃ it q, it ∈ sEnded.started ∧ some (301 : Id) = some it.id ∧
    it.holder = aGiveFromEnded.sender.who ∧
    rightNow sEnded.started it aGiveFromEnded.place = some q ∧ q.give = true ∧
    stands sEnded.started sEnded.ended it.id = false ∧
    (judge .v3 b0 sEnded aGiveFromEnded == Verdict.taken) = false :=
  ⟨i301, full5, by native_decide⟩
-- no error
```

The mutant is by hand: a core whose `liveWith` does not ask the ids an act stands on to
stand takes this give, and every clause of the statement's conclusion still holds of it.

### Read by `#eval`, for the rows marked by hand

```lean
#eval [Kind.given, .lent, .release, .narrowing].map (fun k => (Table.v3.entry k).endedBy)
-- [[holder, giverById, oneOwner], [holder, lenderAbove, oneOwner], [holder, lenderAbove, oneOwner], []]
#eval (Table.v3.hiddenIsMissing, Table.v3.tInCode)                       -- (true, true)
#eval [Kind.rule, .limit, .setting, .row, .given, .lent].map (isPiece Table.v3)   -- all false
-- agent 9 gives (kind .given) from its lend 302: refused; source held by the sender, give = true, hangs
```

## Not got to

- The pairs of the section (`LawsPairs/E_Permissions.lean`) were read only for their fixtures.
- Draft lanes (`draftStanding`) against `aPermissionIsEndedByOneOfFour` and
  `aWriteNeedsTheRightToWrite`.
- A release under each statement that names `.release`.
- No mutant of the core was built: every "too weak" that needs one is marked by hand.
