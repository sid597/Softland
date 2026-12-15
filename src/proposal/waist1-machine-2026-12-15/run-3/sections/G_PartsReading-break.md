# G_PartsReading: stage 2 break (fable)

Against frozen core `d7a609cc`, the mended `proofs/Machine/Laws/G_PartsReading.lean`.
Scratch: `proofs/.lake/scratch/G_PartsReading/Break.lean`, `Break2.lean`, `Break3.lean`
(`lake env lean`, each clean: no error, no warning).

**Statements read: 16. Broken: 4 checked in Lean, 5 worked by hand. Holding: 7.**

Checked in Lean (these go back to the mender):

1. `aWriteThatNamesNoRowIsTaken`: **false on the frozen core.** Closed theorem `write_false`.
2. `aStaleWriteIsRefusedByDefault`, second half: **false on the frozen core.** Closed theorem `stale_false`.
3. `theCodeDoesNotCheckBasedOn`: **false on the frozen core.** Closed theorem `basedOn_false`.
4. `aVerdictNeverReadsThroughLayers`: **too weak.** Evaluated: a verdict that reads a row of another part leaves it true.

The three theorems use `native_decide` for the closed facts (`#print axioms`: `propext`,
`Classical.choice`, `Quot.sound` and the `native_decide` axioms, nothing else). They are
`¬ statement` for the statement as it is on disk.

What I did not check: the two states with a narrowing (breaks 1 and 2) are built by adding
the narrowing item to a reached state by hand, not by a history. The statements are claimed
for every state, so they admit it. I did not build the act that starts a narrowing. The
exact-act right (breaks 1 and 3) is reached by a history.

## One row per statement

| statement | laws | verdict | way | mark | smallest case |
|---|---|---|---|---|---|
| `aPartIsServedWholeToThoseWhoMaySeeIt` | 35, 37 | holds | | by hand | First half says `Line.seenBy`'s filter back, and so pins it. Second half follows from the first and from `started` only growing. Persons only (the mender's known core need). |
| `readersWithTheSameClearanceSeeTheSame` | 35 | holds | | by hand | Weak alone: it asks the same clearance at every place, so says nothing of two readers who agree on one part and differ on another. The iff of the statement above closes that. |
| `aReadOfAPastPointNeedsSeeNow` | 37 | broken | too weak | by hand | Only the first conjunct (prefix) is about the core. The second is `Line.rowsAt`'s own definition once the prefix holds: `rowsAt` is in `LawsDefs`, written for this statement, and the core has no read of a past point. No core can break "needs see now". Next edition: a read of a past point in the core. |
| `aReadThroughLayersServesOnlyWhatSheMaySee` | 37 | broken | too weak | by hand | Names nothing of `Core.lean` but `RowVal`. True of every core (the mender's known core need: no line read puts layers together). |
| `aVerdictNeverReadsThroughLayers` | 37 | **broken** | too weak | **checked** | Break 4 below. |
| `theLayersOfARead` | 37, 38 | holds | | by hand | Holds as algebra of `LawsDefs`' own `over` and `readLayers`. Not about the core (known). |
| `aRowHasThreeStates` | 38 | holds | | by hand | First conjunct is a real demand on `payloadOk`. Second pins `RowVal` to three constructors. |
| `replacesNamesARowOfItsCellAndNeedsSee` | 39 | holds, one doubt | | by hand | `startBacked` asks `seeOk`, which is also true when `outside` is not empty (an agent in a draft lane, law 55), while the statement concludes `maySee s a.sender.who a.place`. An agent in a draft that names a row may be taken without `maySee`: the statement would then be false. Not built, not checked. |
| `aStaleWriteIsRefusedByDefault` | 39 | **broken** | off target (false) | **checked** | Break 2 below. First half holds by hand. |
| `aWriteThatNamesNoRowIsTaken` | 29, 39 | **broken** | off target (false) | **checked** | Break 1 below. |
| `withoutReplacesBothWritesAreKept` | 39 | holds | | by hand | Parts 2 and 3 are about `liveRows` on a bare list (pending L29, known). Nothing is "raised": the read gives every live row, which is what the core has. |
| `theCodeDoesNotCheckBasedOn` | 39 | **broken** | off target (false) | **checked** | Break 3 below. Also by hand: "is kept on every act" and "a read can give it back" are not said (only `judge` is named, a `State.take` that dropped `:based-on` leaves it true; the pair guards it, the statement does not). |
| `aReceiptIsReadByItsSenderAndTheOwners` | 40 | holds | | by hand | "Nobody else" is said of the one entry whose root is `.person q`. On the core one step writes one entry, and `actRoot` gives `.person q` in both cases the statement takes, so it is enough here. |
| `herReceiptCarriesThePointSheWasJudgedAt` | 36, 40 | holds | | by hand | Follows from the statement above with `p = q`. |
| `whatJudgesAWriterIsHersToLearn` | 36 | broken | too weak | by hand | First half is `Line.hersToLearn`'s definition held against two fields of `viewOf`, which are the same expressions. `hersToLearn` takes no reader: the statement cannot say that it is the writer who learns it, or that one with no right in the lane does not. Known: the cap and the global rules. |
| `anActHasOnePlace` | 57 | broken | too weak | by hand | Second half names `State.take` and `reachedOf` only. "So the point an act is judged at reads no other place's clock" is not said: a `judgingPoint` that read every clock leaves it true. "In the base also": nothing says a lane takes no act at the policy or at a person's keys. The core does refuse them (evaluated in `Break.lean`: both `.refused .code` in `lane3`), no statement says so. |

## The checked breaks

### Break 1. `aWriteThatNamesNoRowIsTaken` is false (laws 26, 29)

The statement asks `rightOn it (.part n) = some q` and `q.write = true`. `rightOn` is the
right as the item was given. The judge asks more (`startBacked`, `Core.lean:1421-1423`):
`rightNow`, the right as narrowed and as capped by what it hangs on, and `r.reaches a`.
So the hypotheses admit two acts that the judge refuses, and that laws 26 and 29 say it
must refuse:

- **a narrowed right (law 26).** A gives D see, write and give on part 5 (`g1`, id 301). A
  narrowing of 301 leaves see alone. D's row on 301: `rightOn` still says write,
  `rightNow` does not. Verdict `.refused .backed`. Closed theorem `write_false`.
- **a right that covers one exact act (law 29).** A gives D a right that covers the one act
  `aD0` (row 521). D's other row, 520, on that right: `rightOn` gives the right for part 5
  with write. Verdict `.refused .backed`. Evaluated (`Break.lean`, `[gx, aD]`), no closed
  theorem.

The mend: ask `rightNow s.started it (.part n) = some q`, and `q.reaches a = true`. The
same two lines are in the second half of `aStaleWriteIsRefusedByDefault`.

### Break 2. `aStaleWriteIsRefusedByDefault`, second half, is false (law 26)

The same hypothesis. The part stores `.stale .never`; A writes row 501; D's right is
narrowed to see alone. D may see (`maySee = true`), `rightOn` says write, every other
hypothesis holds, and her row naming 501 is `.refused .backed`. Without the narrowing the
same act is taken. Closed theorem `stale_false`.

### Break 3. `theCodeDoesNotCheckBasedOn` is false (laws 29, 39)

The statement leaves out an act that stands on a voice, because a voice agrees to the whole
content, `:based-on` with it. A right that covers one exact act does the same: `Right.reaches`
compares `(contentOf a).digest`, and the digest is the content written out flat, `:based-on`
included (`bodyOf` keeps the row's payload whole). A gives D a right that covers the exact
act `aD0`. `aD0` is taken; `aD0.withBasedOn (fun _ => some 999)` is `.refused .backed`. It
stands on no voice. Closed theorem `basedOn_false`.

Two ways to mend, and the choice is not mine: the statement also leaves out an act that
stands on a right covering one exact act (as it does a voice); or `:based-on` is not part of
what an exact-act right covers, which is a change to the frozen core and so the next
edition's.

### Break 4. `aVerdictNeverReadsThroughLayers` is too weak (law 37)

It says what the field `rows` of `viewOf` holds. The judge does not read rows only through
that field: `liveWith` reads `s.started` whole (each id an act starts is new). D holds a
right on part 5 only. Her row under id 520 into part 5 is taken. Put a row of A's under
id 520 into part 6, which D may not see: the same act is `.refused .live`. The two states
hold the same things but for that row (evaluated), and `viewOf … .rows` is the same in both
(evaluated). So the verdict read a row of another part and the statement is true.

The stronger sentence: the verdict on an act is the same in two states that differ only in
rows of other parts. On this core it is false as it stands, by the id channel that
`State.namesNothingHidden` (`LawsDefs`) already names; the statement would carry that
proviso, or the core's ids would be per part (next edition).

## The Lean

`proofs/.lake/scratch/G_PartsReading/Break.lean` (output after each `#eval`):

```lean
import Machine.Laws.G_PartsReading
import Machine.LawsPairs.G_PartsReading
namespace Machine.Break.G
open Machine Machine.Pairs Machine.LawsPairs

def aD0 : Act := rowIn 521 (me 4) 5 301 1
def aD : Act := rowIn 520 (me 4) 5 301 1
def gx : Act := give 301 (me 1) 101 (.person 4) ⟨.exact 5 (contentOf aD0).digest, true, true, false⟩

#eval verdicts .v3 b0 lane3 [gx, aD0]                                      -- [taken, taken]
#eval verdicts .v3 b0 lane3 [gx, aD0.withBasedOn (fun _ => some 999)]      -- [taken, refused backed]
#eval verdicts .v3 b0 lane3 [gx, aD]                                       -- [taken, refused backed]

theorem basedOn_false : ¬ Machine.Laws.theCodeDoesNotCheckBasedOn := by
  intro h
  exact absurd (h b0 (stateOf [gx]) aD0 (fun _ => some 999) (by native_decide)) (by native_decide)

def narrowing : Item :=
  { id := 900, kind := .narrowing, holder := .person 1, payload := .body (.right ⟨5, true, false, false⟩),
    src := some 301, place := .part 5 }
def sN : State := { stateOf [g1] with started := (stateOf [g1]).started ++ [narrowing] }
def it301 : Item := ((stateOf [g1]).started.find? (·.id == 301)).getD narrowing

#eval judge .v3 b0 (stateOf [g1]) aD                          -- taken
#eval judge .v3 b0 sN aD                                      -- refused backed
#eval (rightOn it301 (.part 5)).map (·.write)                 -- some true
#eval (rightNow sN.started it301 (.part 5)).map (·.write)     -- some false
#eval stands sN.started sN.ended 301                          -- true

def other : Act := row 520 (me 1) 6 101 3
#eval judge .v3 b0 (stateOf [g1]) aD                          -- taken
#eval judge .v3 b0 (stateOf [g1, other]) aD                   -- refused live
#eval maySee (stateOf [g1, other]) (.person 4) (.part 6)      -- false
#eval (viewOf .v3 (stateOf [g1]) aD []).rows == (viewOf .v3 (stateOf [g1, other]) aD []).rows  -- true
#eval (stateOf [g1, other]).started.filter (fun it => !(it.kind == .row && it.place == .part 6)) ==
  (stateOf [g1]).started                                      -- true

def atPolicy : Act := { id := own (me 4) 700, sender := me 4, place := .policy }
def atKeys : Act := { id := own (me 4) 701, sender := me 4, place := .person 9 }
#eval verdicts .v3 b0 lane3 [atPolicy, atKeys]                -- [refused code, refused code]
end Machine.Break.G
```

`Break2.lean` (same `aD`, `narrowing`, `sN`, `it301`):

```lean
theorem write_false : ¬ Machine.Laws.aWriteThatNamesNoRowIsTaken := by
  intro h
  have hcap : (policyFor b0 sN aD).cap = none := by native_decide
  have hlim : sN.limitOf aD.place = none := by native_decide
  have hnr : ∀ x ∈ sN.started, x.kind ≠ .rule := by native_decide
  have hgr : (policyFor b0 sN aD).globalRules = [] := by native_decide
  have ht := h b0 sN aD it301 full 5 (firstStart aD) (.value 1) none none
    (by native_decide) (by native_decide) (by native_decide) (by native_decide) (by native_decide)
    (by native_decide) (by native_decide) (by native_decide) (by native_decide) (by native_decide)
    (by native_decide) (by native_decide) (by native_decide) (by native_decide) (by native_decide)
    (by native_decide) (by native_decide) (by native_decide) (by native_decide) (by native_decide)
    (by native_decide)
    (by intro c hc; rw [hcap] at hc; cases hc)
    (by intro m hm; rw [hlim] at hm; cases hm)
    (by intro x hx r hk; exact absurd hk (hnr x hx))
    (by intro r hr; rw [hgr] at hr; cases hr)
  exact absurd ht (by native_decide)
```

`Break3.lean`:

```lean
def hS : List Act := [g1, staleRule .never, r1]
def aS : Act := row 505 (me 4) 5 301 3 (some 501)
def sSN : State := { stateOf hS with started := (stateOf hS).started ++ [narrowing] }
def it301 : Item := (sSN.started.find? (·.id == 301)).getD narrowing
def r501 : Item := (sSN.started.find? (·.id == 501)).getD narrowing
def ru : Item := (sSN.started.find? (·.kind == .rule)).getD narrowing

theorem stale_false : ¬ Machine.Laws.aStaleWriteIsRefusedByDefault := by
  intro h
  have hcap : (policyFor b0 sSN aS).cap = none := by native_decide
  have hlim : sSN.limitOf aS.place = none := by native_decide
  have hru : ∀ x ∈ sSN.started, x.kind = .rule → x.payload = .body (.rule (.stale .never)) := by
    native_decide
  have hgr : (policyFor b0 sSN aS).globalRules = [] := by native_decide
  have ht := h.2 b0 sSN aS it301 full 5 (firstStart aS) (.value 3) none none 501 .never
    (by native_decide) (by native_decide) (by native_decide) (by native_decide) (by native_decide)
    (by native_decide) (by native_decide) (by native_decide) (by native_decide) (by native_decide)
    (by native_decide) (by native_decide) (by native_decide) (by native_decide) (by native_decide)
    (by native_decide) (by native_decide) (by native_decide) (by native_decide) (by native_decide)
    (by native_decide)
    ⟨r501, by native_decide, by native_decide, by native_decide, by native_decide⟩
    (by native_decide)
    ⟨ru, by native_decide, by native_decide, by native_decide, by native_decide, by native_decide⟩
    (by intro c hc; rw [hcap] at hc; cases hc)
    (by intro m hm; rw [hlim] at hm; cases hm)
    (by
      intro x hx r hk _ _ hp
      have e := (hru x hx hk).symm.trans hp
      cases e
      native_decide)
    (by intro r hr; rw [hgr] at hr; cases hr)
  exact absurd ht (by native_decide)
```

(In `Break2.lean`, evaluated beside the theorem: `verdicts .v3 b0 lane3 (hS ++ [aS])` is
all taken; `judge .v3 b0 sSN aS` is `refused backed`; `maySee sSN (.person 4) (.part 5)` is
`true`.)

## Not reached

- The doubt on `replacesNamesARowOfItsCellAndNeedsSee` in a draft lane: not built.
- No mutant of the core was built for the five breaks worked by hand.
- The pairs (`LawsPairs/G_PartsReading.lean`) were read for their fixtures only, not broken.
