# I_Beside: stage 3, break (fable)

Read: four statements of `proofs/Machine/Laws/I_Beside.lean` as the file
stands (readingBytesNeedsSee, aHoldIsMadeOnlyByUploading,
bytesAreKeptOnlyForATakenUpload,
bytesAndAVaultEntryAreErasedByTheirPersonOrByT; erasingOneHoldRemovesNoOther
is unchanged and was not read), laws 46 to 48 (`LAWS.md` 454-471),
`Reached.lean`, `NextAct.lean`, and the frozen core (`af839ec6`) in the
windows the statements read (`World.step`, `World.read`, `liveWith`,
`holdRow`, `writerOf`, `startBacked`'s `.upload`, `endBacked`, `codeEnders`,
`draftPairs`, `judge`). The section's pairs were not opened: the cases here
are built on `Reached.lean`'s own examples. `I_Beside-mend.md` was read
after the views below were formed.

## Counts (rule 7)

| | Count | Checked in Lean | By hand |
|---|---|---|---|
| Read | 4 | | |
| Holds (no break found) | 3 | 0 | 3 |
| The statement is weak | 1 | 1 | 0 |
| The core is wrong | 0 | 0 | 0 |
| Settled by the map, `next-edition.md` or LawsCheck | 1 | 0 | |

The one checked is false at a line a history reaches (a theorem
`¬ statement`).

What shows it: from `proofs/`,
`lake env lean .lake/scratch/I_Beside/Break4.lean`, exit 0, no error line,
every `#guard` passing. The `#print axioms` line:

```
'Break4I.aHoldIsMadeOnlyByUploading_false_in_a_draft' depends on axioms: [propext, … native_decide …]
```

The theorem evaluates the machine by `native_decide` (the reached whole, the
verdict, the root); the scratch is not kept. Each value it leans on is also
a `#guard` of the file. `decide` was not tried.

## The statements

| Statement | Verdict | The way | Mark | The smallest case |
|---|---|---|---|---|
| readingBytesNeedsSee | holds | by hand | | Bytes come only from `World.step`, under the made id of a hold a taken act starts, and are filtered by the line's ended list at every step. `liveWith` asks each id an act starts to be new to the line and the act's ids to differ (`Core.lean:1080`), so even from a line no history reaches, `find` under the hold's id gives the hold, and under its `src` the row of the same act (`holdRow`), in the same place (`State.take`). `World.read` asks `maySee` of that place. The second clause is `World.read`'s definition. |
| aHoldIsMadeOnlyByUploading | **weak** (off its law: it looks for the lend's root among the lane's own items) | false at a reached line | checked in Lean | `hDraft` of `Reached.lean`: agent ⟨4, 9⟩ made lane 5 on its lend in the base. It uploads: a row under that lend, and the hold held by person 4. The core takes it, and refuses it with the agent as holder. The statement's last clause asks `rootHolder l.state.started … r = some st.holder`; the lend is the base's, the lane has not started it, so `rootHolder` gives `none`. |
| bytesAreKeptOnlyForATakenUpload | holds | by hand | | First clause: `added` holds `(st.id, x.2)` for each hold of `t.idsOf x.1`, and the filter drops it only if the line ended its id. Second: what the filter keeps is not ended, and is of `w.bytes` or of `added`; `added` is empty unless the answer is `.judged .taken`. Under `.v5` a taken act passed `Backed`, whose `.upload` asks `holdRow` (`Core.lean:1831`): a row of the same act, of the hold's `src`, with a digest. None of it reads whether the world is reached. |
| bytesAndAVaultEntryAreErasedByTheirPersonOrByT | holds | by hand, the T half not run | | The table lets a hold be ended by `.holder` or `.winning` (`Core.lean:2673-2674`); `.holder` is the left disjunct. A vault entry sits in its holder's record (`placed`, C6), so its record's owner is its holder. The right disjunct is `tBacked` as D and T say it; no history was run through it here, and no break was found by reading. |

### aHoldIsMadeOnlyByUploading

Law 47: "The writer of bytes that an agent or a run uploaded is the person
at the root of its lend." In a draft lane (law 55) the agent's lend is in
the base, and edition 3's core follows it there: `writerOf` reads `roots`,
the draft's standing in the base, when the lane has not started the row's
source (`Core.lean:978-988`, C3 and C12). The statement was moved to reached
lines, which a draft lane is, and still asks for the root in
`l.state.started`. So it is false where the core does what the law says.

Not settled: LawsCheck lists this name false by C12 (an agent on two lends)
and neon's draft negation by C3; both were of the core, on edition 2, and
are mended. This falsity is on edition 3, of the statement's last clause.

**Settled, C21** (`next-edition.md`, first line): none of the four can say
that the bytes kept are the bytes the row's digest names, so "naming a
digest gives nothing" is said only as "the hold's act carries a row with a
digest". Not counted.

## The Lean of the checked break

`proofs/.lake/scratch/I_Beside/Break4.lean` (whole file there).

```lean
import Machine.Laws.I_Beside
namespace Break4I
open Machine Machine.Laws Machine.ReachedExamples

def lendMk : Id := ⟨.picked (.person 4) 0 672, 0⟩
def upId : ActId := .picked (.agent ⟨4, 9⟩) 0 50
def upRow : Start :=
  { id := ⟨upId, 0⟩, kind := .row, holder := .agent ⟨4, 9⟩,
    payload := .body (.row (.value 1) (some 77)), slot := some (1, 1), src := some lendMk }
def upHold : Start :=
  { id := ⟨upId, 1⟩, kind := .hold, holder := .person 4, payload := .body .none,
    src := some ⟨upId, 0⟩ }
def up : Act :=
  { id := upId, sender := ag9, place := .part 5, stamp := { base := 3 },
    starts := [upRow, upHold], standsOn := [lendMk] }
def upAgent : Act := { up with starts := [upRow, { upHold with holder := .agent ⟨4, 9⟩ }] }

def wD : Whole := Whole.run Table.v5 (Whole.begin d1 [5]) hDraft
def bD : BaseRecord := wD.base.2
def lD : Line := (wD.lanes.line 5).getD ⟨{}, []⟩

#guard lD.record.map (·.verdict) == [.taken]
#guard judge Table.v5 bD lD.state up == .taken
#guard judge Table.v5 bD lD.state upAgent != .taken
#guard (find lD.state.started lendMk).isNone
#guard rootHolder lD.state.started (lD.state.started.length + 1) lendMk == none

theorem reachedD : nextActAt Table.v5 bD lD up := by
  unfold nextActAt
  exact Or.inr ⟨⟨wD, 5, ⟨d1, [5], hDraft, d1_ok, by native_decide, rfl⟩, rfl, by native_decide⟩,
    by native_decide⟩

theorem aHoldIsMadeOnlyByUploading_false_in_a_draft : ¬ aHoldIsMadeOnlyByUploading := by
  intro h
  obtain ⟨row, hrow, hk, -, -, -, -, hroot⟩ :=
    h bD lD up reachedD (by native_decide) upHold (by native_decide) rfl
  obtain ⟨r, hr, hrh⟩ := hroot (by native_decide)
  have hs : (Table.v5.idsOf up).starts = [upRow, upHold] := by native_decide
  rw [hs] at hrow
  have hmem : row = upRow ∨ row = upHold := by simpa using hrow
  rcases hmem with rfl | rfl
  · have h2 : some r = some lendMk := hr.symm.trans rfl
    cases h2
    exact absurd hrh (by native_decide)
  · exact absurd hk (by decide)
end Break4I
```
