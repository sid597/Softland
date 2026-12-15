# A_Record: stage 3, step 2, the break

Statements read (7, those whose text changed in this run or are new):
everyJudgedActIsKept, aTakenActWritesOnlyAtItsOnePlace,
anActIsJudgedAtTheLaterOfItsStampAndItsPlace,
aVerdictReadsTheBaseAtItsJudgingPoint, aVerdictReadsOnlyThePersonsItNames,
aResendChangesNothing, anActInTheBaseIsJudgedAtItsOwnPosition.

Counts (rule 7):

| | count | checked in Lean | worked by hand |
|---|---|---|---|
| holds | 4 | 0 (probes only) | 4 |
| the statement is weak | 3 | 3 | 0 |
| the core is wrong | 0 | 0 | 0 |
| settled by the map, next-edition or LawsCheck | 0 | | |

The judge: `cd proofs && lake env lean .lake/scratch/A_Record/r4_break_A.lean`,
exit 0, no error; the three theorems depend on `[propext]` only
(`#print axioms`). No `lake build` was run. No file of the machine was
changed.

## One row per statement

| Statement | Verdict | The way | Mark | The smallest case |
|---|---|---|---|---|
| everyJudgedActIsKept | **weak** (off its law: false of the frozen core) | a history the hypotheses admit | checked in Lean (`everyJudgedActIsKept_false`) | Second conjunct. A line that holds one taken act under a picked id of lane 5; an act under a new picked id of her own, of lane 6, no cause: `idOk`, `held = none`, `causeOk` all true, yet `Line.answer` is `.judged (.refused .code)` (the lane check of `Line.answer`, `Core.lean:2409-2412`, C1) and `judge` gives `.refused .backed`. At a reached lane too (`#eval`): lane 5 after `hWrite` (its ids hold lane 0), the owner's row under a picked id of lane 6: the line answers `.judged (.refused .code)`, `judge` gives `.taken`. |
| aTakenActWritesOnlyAtItsOnePlace | **weak** (says less than its law) | a mutant of the core | checked in Lean (`stmt2_mutant`) | The statement speaks of `started`, `ended` and the clocks, and not of `sent`, the fixed path's record of its taken acts (law 21; the state's fourth component). A step that also writes a taken act on a part into `sent`, as an act of its sender on the fixed path, still makes the statement true. At lane 5 after `hWrite`, a taken row on part 5: the core's `sent` has 1 entry, the mutant's 2. |
| anActIsJudgedAtTheLaterOfItsStampAndItsPlace | holds | by hand | worked by hand, one probe | `Table.v5.blindAtOwnStamp = false`, so the first conjunct is the definition. `judge` reads the act's stamp only in `judgingPoint` and in `si`, and `v5.signInAtJudging = true` (`Core.lean:2275`), so the stamp and the base are read only at the point. `s.reached` is read only by `reachedOf` (`Core.lean:2174, 2181, 2329`), at the act's place. `idsOf` changes only `starts`. |
| aVerdictReadsTheBaseAtItsJudgingPoint | holds | by hand | worked by hand, one probe | `policyFor` is written with `judgingPoint .v3`; `.v3` and `.v5` both have `blindAtOwnStamp = false`, so it is `.v5`'s point (probe: equal). `judge` reads `base` only as `base.at now.base`, twice. It is the third conjunct of the statement above, said again. |
| aVerdictReadsOnlyThePersonsItNames | **weak** (says less than its law) | a mutant of the core | checked in Lean (`stmt5_mutant`) | `Policy.sameByLaw3`'s last clause asks the two bases to agree on the rights to make lanes that the sender holds, for every act. Law 3 lets a verdict read a person's rights to make lanes only when she "signs or is named on the fixed path", and an agent's lend only "in a lane it made while the lane is a draft". A judge that refuses a person's write on a part when she holds a right to make lanes still makes the statement true. At lane 5 after `hWrite`, the owner's row on part 5, two bases that differ only in a right to make lanes of person 1: the core gives taken and taken, the mutant taken and `.refused .policy`. I found no fact the core's judge reads beyond the list (every read of `pol` and `si` in `Core.lean` followed by hand: 1138, 1775, 1781, 1813, 1910, 2062-2070, 2087-2088, 2101, 2109, 2256, 2293). |
| aResendChangesNothing | holds | by hand | worked by hand, seven probes under `.v3` and `.v5` | The record of `run` starts empty, so every kept act is `t.idsOf x`; `madeStarts` gives the same ids when run again (`Core.lean:522`), and `Act.sent` already drops the key (`Core.lean:508`, C16), so the statement's test is the core's (`Core.lean:2408`). An act that arrives is always kept under its own id (also when the lane check refuses it), so `held a.id` is some. Probes: the same act, with another key and sign-in outcome, with another stamp: `.again`; with another written item id: `.again` under `.v5`, `.used` under `.v3`; other content, place or lane: `.used`; each leaves the line as it was. |
| anActInTheBaseIsJudgedAtItsOwnPosition | holds | by hand | worked by hand, four probes | Conjuncts 1 and 2 are `baseStep`'s definition with `v5.baseAtOwnPosition = true` and hold of every line. Conjunct 3: each act of the base is judged at the base's length as it then stands, a taken one sets its place's clock to that, and the record never shortens, so no clock is ahead. Probes: the base after `hEmpty`, `hKey`, `hDraft`, `hWrite` has lengths 1, 2, 4, 1 and clocks none, 1, 3, none. Assumed: that no deploy's first state holds a clock (`d1.state.reached = []`; `State.base3` not read). |

Not counted, and why: none of the three is on `R4/cause-map.md`, a line of
`R4/next-edition.md` or in LawsCheck's list (LawsCheck lists only
aResendChangesNothing for A, mended by C16).

- everyJudgedActIsKept: the lane check is the core's mend C1 (stage 1). The
  map holds C1 as a cause of `anIdIsMadeForItsLane` (B), and next-edition's
  line 17 is another matter (the lane is held against the line's first taken
  picked id, not the lane's number). Neither says that A's statement is false
  after C1. The mender's report has it as "proved of every state at the end
  of run 3": that was before C1.
- aTakenActWritesOnlyAtItsOnePlace: the map names `sent` under K264 ("`sent`
  holds the fixed path") as what the core's mend must not open; A's
  statement does not say it.

## What a mend could say (the mender's to choose)

- everyJudgedActIsKept: the second conjunct needs the lane among its
  hypotheses (the act's picked id holds no other lane than the line's ids,
  as `Line.answer` reads it), and the sixth could name that case among those
  refused and never taken.
- aTakenActWritesOnlyAtItsOnePlace: a conjunct for `sent`: unchanged by a
  taken act off the fixed path, one entry more for one on it.
- aVerdictReadsOnlyThePersonsItNames: the last clause of `sameByLaw3` asked
  only where law 3 names it (an act off a part, or an agent's act); whether
  it can be narrowed to "an agent in its draft" depends on what `draftPairs`
  and `mayMake` read, which the mender checks.

## The Lean of each checked break

File: `proofs/.lake/scratch/A_Record/r4_break_A.lean` (whole, with the
probes). The three checked claims:

```lean
import Machine.Laws.A_Record
set_option maxRecDepth 200000
set_option maxHeartbeats 4000000
namespace BreakA
open Machine Machine.Laws Machine.ReachedExamples

-- 1. everyJudgedActIsKept
def lH : Line :=
  ⟨{}, [⟨{ id := .picked (.person 1) 5 1, sender := pers 1, place := .fixed }, .taken, {},
          .person 1⟩]⟩
def aH : Act := { id := .picked (.person 1) 6 2, sender := pers 1, place := .fixed }

theorem everyJudgedActIsKept_false : ¬ everyJudgedActIsKept := by
  intro h
  have h2 := (h Table.v5 [] lH aH).2.1 (Or.inr (by decide))
  exact absurd h2 (by decide)

-- at a reached lane (#eval): (judged (refused code), taken)
def b1 : BaseRecord := (wOf Table.v5 hWrite).base.2
def l1 : Line := laneOf Table.v5 hWrite
def rowAt (lane v : Nat) : Act :=
  let i : ActId := .picked (.person 1) lane v
  { id := i, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .person 1,
                 payload := .body (.row (.value 1)), slot := some (2, 1),
                 src := some (seatOf (pers 1) 10) }],
    standsOn := [seatOf (pers 1) 10] }
#eval (l1.answer Table.v5 b1 (rowAt 6 30), judge Table.v5 b1 l1.state (rowAt 6 30))

-- 2. aTakenActWritesOnlyAtItsOnePlace
def stmt2 (stp : Table → BaseRecord → State → Act → State × Verdict) : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (a : Act),
    ((t.blindAtOwnStamp = false → (stp t base s a).2 = .taken →
      (∃ items : List Item, (stp t base s a).1.started = s.started ++ items ∧
        items.map (·.toStartOf) = (t.idsOf a).starts ∧
        ∀ it ∈ items, it.place = a.place ∧ it.stamp = judgingPoint t s a) ∧
      reachedOf (stp t base s a).1 a.place = judgingPoint t s a ∧
      ∀ pl, pl ≠ a.place → reachedOf (stp t base s a).1 pl = reachedOf s pl) ∧
    (t = Table.v5 → (stp t base s a).2 = .taken →
      (stp t base s a).1.ended = s.ended ++ a.ends ∧
      ∀ e ∈ a.ends, ∀ it : Item, find s.started e = some it → it.place = a.place) ∧
    ((stp t base s a).2 ≠ .taken → (stp t base s a).1 = s))

example : stmt2 step ↔ aTakenActWritesOnlyAtItsOnePlace := Iff.rfl

def stepM (t : Table) (base : BaseRecord) (s : State) (a : Act) : State × Verdict :=
  (if (step t base s a).2 = .taken ∧ a.place ≠ .fixed then
     { (step t base s a).1 with
         sent := (step t base s a).1.sent ++
           [{ who := a.sender.who, ends := a.ends, before := s.started.length,
              acts := [(.other, a.sender.who)] }] }
   else (step t base s a).1, (step t base s a).2)

theorem stmt2_mutant (H : stmt2 step) : stmt2 stepM := by
  intro t base s a
  have h := H t base s a
  by_cases c : (step t base s a).2 = .taken ∧ a.place ≠ .fixed
  · have es : (stepM t base s a).1.started = (step t base s a).1.started := by
      simp only [stepM, if_pos c]
    have ee : (stepM t base s a).1.ended = (step t base s a).1.ended := by
      simp only [stepM, if_pos c]
    have er : ∀ pl, reachedOf (stepM t base s a).1 pl = reachedOf (step t base s a).1 pl := by
      intro pl; simp only [stepM, if_pos c, reachedOf]
    refine ⟨?_, ?_, ?_⟩
    · intro hb ht
      have g := h.1 hb ht
      refine ⟨?_, ?_, ?_⟩
      · rw [es]; exact g.1
      · rw [er]; exact g.2.1
      · intro pl hpl; rw [er]; exact g.2.2 pl hpl
    · intro hv ht; rw [ee]; exact h.2.1 hv ht
    · intro hn; exact absurd c.1 hn
  · have e : stepM t base s a = step t base s a := by
      simp only [stepM, if_neg c]
    rw [e]; exact h

-- (taken, 1, 2, 1): the core's sent, the mutant's, the state's before
#eval ((step Table.v5 b1 l1.state (rowAt 0 30)).2,
  (step Table.v5 b1 l1.state (rowAt 0 30)).1.sent.length,
  (stepM Table.v5 b1 l1.state (rowAt 0 30)).1.sent.length, l1.state.sent.length)

-- 5. aVerdictReadsOnlyThePersonsItNames
def judgeM (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  if a.place.isPart &&
      (match a.sender.who with | .person _ => true | _ => false) &&
      !((policyFor base s a).makers.filter (fun m => m.2.1 == a.sender.who)).isEmpty
  then .refused .policy
  else judge Table.v5 base s a

theorem stmt5_mutant (H : aVerdictReadsOnlyThePersonsItNames) :
    ∀ (b₀ base base' : BaseRecord) (l : Line) (a : Act),
      ReachedLane Table.v5 b₀ l →
      Policy.sameByLaw3 a (policyFor base l.state a) (policyFor base' l.state a) →
      judgeM base l.state a = judgeM base' l.state a := by
  intro b₀ base base' l a hr hs
  have hj := H b₀ base base' l a hr hs
  have hm := hs.2.2.2.2.2.2.2
  unfold judgeM
  rw [hm, hj]

def bM : BaseRecord :=
  b1.map (fun p => { p with makers := ((100 : Id), .person 1, 1) :: p.makers })

-- (taken, taken, taken, refused policy)
#eval (judge Table.v5 b1 l1.state (rowAt 0 30), judge Table.v5 bM l1.state (rowAt 0 30),
  judgeM b1 l1.state (rowAt 0 30), judgeM bM l1.state (rowAt 0 30))

end BreakA
```

What each mutant proof shows, and what it does not: `stmt2_mutant` and
`stmt5_mutant` are of the form "if the statement holds of the core, it
holds of the mutant"; neither proves the statement of the core. That the
reached lane of the `#eval`s is reached is `ReachedExamples`' own guard
(`ok Table.v5 hWrite`, evaluated true here), not a proof of `ReachedLane`
in this file.

## Recorded (rule 7)

Section A, fable: weak 3 (3 checked in Lean, 0 by hand); core wrong 0 (0, 0);
settled by the map 0. Holds 4, each worked by hand with probes in the
scratch file.
