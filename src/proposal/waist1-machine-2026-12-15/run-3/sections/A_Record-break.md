# Section A (the record, laws 1-4): the statements, broken

Frozen core `d7a609cc` (`Core.lean` and `LawsDefs.lean` unchanged in the tree). Statements read from `proofs/Machine/Laws/A_Record.lean` as the mend left it.

**Statements read: 8. Broken: 2, both checked in Lean** (0 by hand).
Scratch: `proofs/.lake/scratch/A_Record/break3.lean` and `break1.lean`; `lake env lean` on each, from `proofs/`, gives no output (no error, every `#guard` passing).

Six hold up. Three notes on them are worked by hand and do not go back to the mender as breaks.

| statement | verdict | way | mark | smallest case |
|---|---|---|---|---|
| `everyJudgedActIsKept` (2, 54) | **broken** | too weak | checked in Lean | a mutant `Line.answer` that says `.used` to an act whose id is not its sender's own (and to a stored reaction's act with a false cause): the act is not kept, the statement is still true |
| `theStateIsAFoldOfTheTakenActs` (1, 2, 4) | holds | | by hand | |
| `aTakenActWritesOnlyAtItsOnePlace` (7, 57) | **broken** | false on the frozen core (off target: it pins what the gate writes on an item) | checked in Lean | `Table.v3`, `b0`, `lane3`, `aRow`: taken, and what it started is not what the statement says |
| `anActIsJudgedAtTheLaterOfItsStampAndItsPlace` (7) | holds | | by hand | |
| `aVerdictReadsTheBaseAtItsJudgingPoint` (3, 7, 30, 32) | holds | | by hand | |
| `aVerdictReadsOnlyThePersonsItNames` (3) | holds, with note 1 | | by hand | |
| `aSecondRunGivesTheSameTables` (3, 4, 5) | holds, with note 2 | | by hand (one `#guard`) | |
| `aResendChangesNothing` (4, 42, 54) | holds | | by hand | |

## The two breaks

### 1. `aTakenActWritesOnlyAtItsOnePlace`: false on the frozen core

The first part says that a taken act leaves

    started = s.started ++ a.starts.map (fun st => { st with place := a.place, stamp := judgingPoint t s a })

`st` is a `Start`; the result is an `Item`. The fields of `Item` that the term does not name take their defaults: `root := .system`, `giver := none`, `givenFrom := none`, `lentFrom := none` (`Core.lean` 349-360). The core's `State.take` (1906) writes all four: the root person the act is counted to (law 43) and, for a permission, who gave it and what it was given or lent from (law 26). So the equation fails for every taken act that starts anything, unless the act is counted to `system` and starts no permission.

Smallest case: A's row into part 5, `aRow`, on `lane3` with the base `b0`, under `Table.v3`. It is taken; the core's item is counted to person 1, the statement's to `system`.

The pairs did not catch it: they compare `(it.place, it.stamp)` of the started item, not the item.

What the law asks (laws 7, 57: an act has one place; what it starts sits there, at the point it was judged at) can be said without pinning the rest of the item, for instance:

    ∃ items, (step t base s a).1.started = s.started ++ items ∧
      items.map (·.toStartOf) = a.starts ∧
      ∀ it ∈ items, it.place = a.place ∧ it.stamp = judgingPoint t s a

The other parts of the statement (the clocks, `ended = s.ended ++ a.ends`, a refused act changes nothing) were not broken. That what an act ends sits at its own place rests on `placed` (1013), which `Backed` asks under every table; for `Table.page` this was read, not run.

### 2. `everyJudgedActIsKept`: too weak for "every act … is kept"

The three conjuncts cover: (1) an act that the line judges; (2) an act under no kept ids, or with a new id of its own and a true cause; (3) an act under a held id of its own. Two kinds of arrival fall outside (2) and (3), and (1) says something of them only if the line happens to judge them:

- under `idsOnce`, an act whose id is **not its sender's own**;
- under `idsOnce`, a stored reaction's act with a new id of its own whose **cause is not true to the record**.

The frozen core judges both (refused in the code's name) and keeps them. A core that gives them the word `.used` and keeps nothing still makes the statement true, word for word (`mutantKeepsTheStatement`). Under that mutant an act that arrives leaves no trace in the line (`mutantDrops`), against law 2, "Every act is judged once … and is kept whether taken or refused". Every other statement of the section holds of the mutant too, by hand: the fold and the second run see neither record nor state change, and `aResendChangesNothing` assumes `a.idOk`.

A conjunct that closes it: an act that arrives under an id the line does not hold for it is judged, whatever else is wrong with it.

    (t.idsOnce = false ∨ a.idOk = false ∨ l.held a.id = none) → ∃ v, l.answer t base a = .judged v

Which verdict the two cases get (the core says `.refused .code`) is the core's rule (L26, law 54's "the gate checks the sender's half"); the statement can name it or leave it.

## Notes on statements that hold (worked by hand; not breaks)

1. **`aVerdictReadsOnlyThePersonsItNames` is claimed for every state `s`, sound or not.** `placed` lets a start that hangs sit wherever its source sits. In a state no line reaches (an ownership stored on a part), a voice or an ownership could then be started on a part, and `signed` or the refuser's law-16 check would read keys and sign-in standing that `sameFor []` leaves free. I did not build the case, so it is not a checked break; the prover may need `s.sound`/`wellMade` or a reached state as a hypothesis. The mend's two added hypotheses (the whole `agents`, the sender's `makers`) read more of the base than law 3's words list; the mender already reports this as Sid's call.
2. **`aSecondRunGivesTheSameTables` says nothing of an act that arrives at a lane number the store does not hold.** `Store.step` maps over the lanes it has, so the arrival is dropped, and `Whole.pointsExist` asks nothing of it (two `#guard`s at the end of `break3.lean`). A lane before its making act has to be in `w.lanes` as an empty line for the statement to speak of it. With that, the statement holds: the base's record only grows, a lane act reads it at a point that exists in both orders, and nothing in `judge` or `Line.step` reads the record's length.
3. **`anActIsJudgedAtTheLaterOfItsStampAndItsPlace`, second half.** `a.stamp` is read in `Core.lean` only at 1804-1805 (`judgingPoint`), 1888 (`judge`, and under `signInAtJudging`, which `Table.v3` has, only through the point) and 2041 (`baseStep`). So the verdict reads the stamp only through the point. The first half is the definition of `judgingPoint` with `blindAtOwnStamp` off.

`theStateIsAFoldOfTheTakenActs`, `aVerdictReadsTheBaseAtItsJudgingPoint` and `aResendChangesNothing`: each was held against a core that does what its law forbids (a refused act that changes the state; a verdict read at the act's own stamp, below the place's clock; a held id judged again) and each such core makes the statement false. Their hypotheses can hold together (the section's pairs show cases).

## The Lean of each checked break

### `break3.lean`

```lean
import Machine.Laws.A_Record
import Machine.LawsPairs.Fixtures

open Machine Machine.Pairs Machine.Laws

/-- What the statement says a taken act has started. -/
def said (t : Table) (s : State) (a : Act) : List Item :=
  s.started ++ a.starts.map (fun st => { st with place := a.place, stamp := judgingPoint t s a })

-- the hypotheses hold: v3 judges at the later of stamp and clock; A's row is taken
#guard Table.v3.blindAtOwnStamp == false
#guard (step .v3 b0 lane3 aRow).2 == .taken
-- the conclusion fails: the core's item is counted to person 1, the statement's to `system`
#guard (step .v3 b0 lane3 aRow).1.started != said .v3 lane3 aRow
#guard ((step .v3 b0 lane3 aRow).1.started.getLast?.map (·.root)) == some (.person 1)
#guard ((said .v3 lane3 aRow).getLast?.map (·.root)) == some .system
-- a permission: the giver too
#guard (step .v3 b0 lane3 g1).2 == .taken
#guard ((step .v3 b0 lane3 g1).1.started.getLast?.map (·.giver)) != ((said .v3 lane3 g1).getLast?.map (·.giver))

theorem a3False : ¬ aTakenActWritesOnlyAtItsOnePlace := fun h =>
  absurd ((h .v3 b0 lane3 aRow).1 (by native_decide) (by native_decide)).1 (by native_decide)

-- aSecondRunGivesTheSameTables, a remark: an arrival at a lane number the
-- store does not hold is dropped, and `pointsExist` asks nothing of it
def wNone : Whole := { base := (⟨lane3, []⟩, b0), lanes := [] }
#guard Whole.run .v3 wNone [.lane 7 aRow] == wNone
#guard wNone.pointsExist .v3 [.lane 7 { aRow with stamp := { base := 99 } }]
```

`a3False` uses `native_decide` for the three closed facts; the `#guard`s say the same by evaluation.

### `break1.lean`

```lean
import Machine.Laws.A_Record

open Machine

namespace BreakA1

def answer' (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Answer :=
  if !t.idsOnce then .judged (judge t base l.state a)
  else if !a.idOk then .used                      -- mutant: was `.judged (.refused .code)`
  else
    match l.held a.id with
    | some j => if j.act.sent == a.sent then .again j.verdict else .used
    | none =>
      if t.causes && a.sender.who.isReaction && !l.causeOk a then .used   -- mutant: the same
      else .judged (judge t base l.state a)

def step' (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Line :=
  match answer' t base l a with
  | .judged v =>
    let now := judgingPoint t l.state a
    let root := actRoot a l.state.started (base.at now.base).agents
    { state := if v == .taken then l.state.take a now root else l.state,
      record := l.record ++ [⟨a, v, now, root⟩] }
  | _ => l

/-- `everyJudgedActIsKept`, word for word, of the mutant. -/
theorem mutantKeepsTheStatement :
    ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act),
    (∀ v : Verdict, answer' t base l a = .judged v →
      (step' t base l a).record =
        l.record ++ [⟨a, v, judgingPoint t l.state a,
          actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩]) ∧
    ((t.idsOnce = false ∨ (a.idOk = true ∧ l.held a.id = none ∧ l.causeOk a = true)) →
      answer' t base l a = .judged (judge t base l.state a)) ∧
    (t.idsOnce = true → a.idOk = true → l.held a.id ≠ none → step' t base l a = l) := by
  intro t base l a
  refine ⟨?_, ?_, ?_⟩
  · intro v h
    simp [step', h]
  · intro h
    rcases h with h | ⟨h1, h2, h3⟩
    · simp [answer', h]
    · by_cases hi : t.idsOnce = true
      · simp [answer', hi, h1, h2, h3]
      · simp [answer', hi]
  · intro h1 h2 h3
    cases hh : l.held a.id with
    | none => exact absurd hh h3
    | some j =>
      have ha : answer' t base l a =
          (if j.act.sent == a.sent then .again j.verdict else .used) := by
        simp [answer', h1, h2, hh]
      unfold step'
      rw [ha]
      by_cases hs : (j.act.sent == a.sent) = true <;> simp [hs]

/-- Under the mutant an act under an id that is not its sender's own is not kept. -/
theorem mutantDrops (t : Table) (base : BaseRecord) (l : Line) (a : Act)
    (h1 : t.idsOnce = true) (h2 : a.idOk = false) : step' t base l a = l := by
  simp [step', answer', h1, h2]

/-- The frozen core keeps it, refused in the code's name. -/
theorem coreKeeps (t : Table) (base : BaseRecord) (l : Line) (a : Act)
    (h1 : t.idsOnce = true) (h2 : a.idOk = false) :
    (l.step t base a).record = l.record ++ [⟨a, .refused .code, judgingPoint t l.state a,
      actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents⟩] := by
  simp [Line.step, Line.answer, h1, h2]

end BreakA1
```

## Not done

- The unsound-state case of note 1 was not built.
- `Table.page` in the second part of `aTakenActWritesOnlyAtItsOnePlace` was read, not run.
- `proofs/Machine/LawsPairs/A_Record.lean` was read only for its fixtures and the pairs of the third and fourth statements.
