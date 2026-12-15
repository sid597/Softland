# I_Beside: break (stage 2)

Statements read: 5 (`proofs/Machine/Laws/I_Beside.lean`, laws 46 to 48), against
the frozen core d7a609cc (`Core.lean` on disk is the same file, `diff` is empty).

Broken: **2, both checked in Lean** (too weak). By hand: 0 breaks, 3 remarks.
Beside the count: **1 statement is false on the frozen core, checked in Lean**
(it says what law 47 asks; the core does not do it).

Judge: `lake env lean .lake/scratch/I_Beside/Mutants.lean` and
`lake env lean .lake/scratch/I_Beside/FalseOnCore.lean`, from `proofs/`: both
exit 0, no error, no `sorry`. The `#guard`s evaluate; the one theorem about a
concrete history uses `native_decide` (compiled evaluation, its axioms are
printed in `FalseOnCore.out`). The three mutant theorems use no evaluation.

## One row per statement

| statement | law | verdict | way | mark | smallest case |
|---|---|---|---|---|---|
| `readingBytesNeedsSee` | 46 | **broken** | too weak | checked in Lean | The conclusion never mentions `b`. A read that, where the core's read gives bytes, hands back the bytes uploaded last under any hold still makes it true (`mutant_passes_reading`). D sees part 5 only; A uploads `[9, 9]` into part 6; D names her own hold 401 and reads `[9, 9]`. |
| `aHoldIsMadeOnlyByUploading` | 46, 47 | not weaker than its law; **false on the frozen core** | - | checked in Lean | Agent 9 holds lend 302 (from D, person 4) and lend 304 (from A, person 1), stands on `[304, 302]`, writes row 410 under 302 and starts hold 411. The judge takes it with holder person 1 and refuses it with holder person 4. The statement asks for person 4. |
| `bytesAreKeptOnlyForATakenUpload` | 46 | holds | - | - | It is true of the mutant step below too, but removal is not its claim. |
| `erasingOneHoldRemovesNoOther` | 47 | **broken** | too weak | checked in Lean | The first half asks only `b.1 ∉ x.1.ends`, whatever the verdict. A step that erases the bytes of every hold an act names in `ends`, taken or refused, still makes it true (`mutant_passes_erasing`). Owner A alone, with no T, sends an erase of D's hold 401: refused `.backed`, hold not ended, bytes gone. |
| `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` | 47, 48, 52 | holds on what I tried | - | - | One remark by hand, below. |

## The two breaks, and a mend for each

**`erasingOneHoldRemovesNoOther`.** Law 47 lets two erase: the writer, and the
owners by T. Statement 5 says who may send a *taken* erase; this statement is
the only one that says bytes stay otherwise, and it lets them go whenever an
act merely names the hold. So a core where anyone erases anyone's bytes by
sending an act that is refused passes all five statements (statements 2 and 5
are about `judge` alone; 3 and 4 are shown in Lean; 1 by hand: the mutant only
removes bytes, so a read gives no more than before).
Mend: in the first half replace `b.1 ∉ x.1.ends` by
`(w.line.answer t base x.1 = .judged .taken → b.1 ∉ x.1.ends)`. True of the
core: an act that is not judged taken leaves `ended` as it was. The mutant
fails it on the case above. The mender's pair "a refused erase removes
nothing" shows the core does right on one history; the statement did not say it.

**`readingBytesNeedsSee`.** "Reading the bytes needs see on the fact that names
them": the statement says the hold she names is one she may see, and nothing
about whose bytes come back. Mend: add `(hold, b) ∈ w.bytes` to the conclusion
(true of the core: `World.read` returns the second half of an entry found under
`hold`). With `bytesAreKeptOnlyForATakenUpload` that ties `b` to the upload
that started the hold. The mutant fails it on the case above.

## False on the frozen core (for the next edition, not a mend of the statement)

`aHoldIsMadeOnlyByUploading_false_on_core : ¬ aHoldIsMadeOnlyByUploading`.
The mender wrote "likely false"; it is. `startBacked`'s `.upload` asks
`st.holder == actRoot a started`, and `actRoot` takes the top of the *first*
right the sender stands on. The row's own lend (`row.src`) is another id. So an
agent that holds lends from two persons picks, by the order of `standsOn`,
which of them becomes the writer of bytes it writes under the other's lend: D
lends the write, A becomes the holder, and D cannot erase them without T.
The statement cannot be proved until the core changes or the statement names
the other person. Which person law 47's "its lend" means for an agent with two
lends (the row's lend, the first lend stood on, or law 60's "the person whose
agent it is") is the open question the mender names (K079/K085, Q1, Q5). It is
not mine to pick.

## By hand (not checked, not sent to the mender as breaks)

1. **Statement 5, the voice's holder.** The docstring says each cited voice "is
   held by one of its owners"; the Lean asks only `∃ seat ∈ os.seats, v.src =
   some seat.id`. F040 names the same missing clause for section D's statement
   (`v.holder = .person seat.person`). Whether it is a break depends on whether
   a well-made state can hold a voice whose `src` is a seat and whose holder is
   not that seat's person; `wellMade` is not "reached", and I did not build
   such a state. Steps: `citedVoices` filters by kind only; `votersOf` maps
   `src`; nothing in the statement reads `v.holder`.
2. **"In another lane" (law 47).** The docstring says "a lane is one world, so
   another lane is untouched". `Store` is `List (Nat × Line)`: the core has no
   bytes beside a store of several lanes, so no statement can say it and no
   mutant can break it. It holds by the shape of the model only. If the next
   edition wants it said, `Store` needs the bytes.
3. **"Made only by uploading" (law 46).** `(world [] [g1, up]).bytes ==
   [(401, [])]` (a guard in `Mutants.lean`): an act that uploads nothing starts
   a hold, over empty bytes. The judge never sees the bytes, so no statement
   over `judge` can tell an upload from none. This is the mender's "bytes
   against the digest" row; I add only the case.

## The mender's report, where I differ

- "Ids are not checked fresh (I found no such check in the judge)": there is
  one. `liveWith`, `Core.lean` line 943, "each id it starts is new". Guard: the
  same second upload is taken with hold id 404 and refused `.live` with hold id
  400 (the id of an existing row). So `readingBytesNeedsSee` does not fail by
  an older item under the hold's id, and the core needs nothing there.
- The rest of the report I agree with: law 48's "nothing else can", the salt
  and the door's kept bytes cannot be stated on this core.

## The Lean of each checked claim

Files: `proofs/.lake/scratch/I_Beside/Mutants.lean`,
`proofs/.lake/scratch/I_Beside/FalseOnCore.lean` (outputs beside them, `.out`).
`core-frozen.txt` there is `git show d7a609cc:proofs/Machine/Core.lean`.

### `erasingOneHoldRemovesNoOther`: the mutant step

```lean
def stepM {ι : Type} (t : Table) (base : BaseRecord) (fold : ι → Judged → ι)
    (w : World ι) (x : Act × List Nat) : World ι :=
  let w1 := World.step t base fold w x
  { w1 with bytes := w1.bytes.filter (fun b => !x.1.ends.contains b.1) }

/-- The statement, word for word, over the mutant step. -/
def erasingM : Prop :=
  ∀ (ι : Type) (t : Table) (base : BaseRecord) (fold : ι → Judged → ι) (w : World ι)
    (x : Act × List Nat),
    (∀ b : Id × List Nat, b ∈ w.bytes → b.1 ∉ w.line.state.ended → b.1 ∉ x.1.ends →
      b ∈ (stepM t base fold w x).bytes) ∧
    (w.line.answer t base x.1 = .judged .taken →
      ∀ e ∈ x.1.ends, ∀ b ∈ (stepM t base fold w x).bytes, b.1 ≠ e)

theorem mutant_passes_erasing : erasingOneHoldRemovesNoOther → erasingM := by
  intro h ι t base fold w x
  obtain ⟨h1, h2⟩ := h ι t base fold w x
  refine ⟨?_, ?_⟩
  · intro b hb hne hnx
    show b ∈ List.filter (fun b => !x.1.ends.contains b.1) (World.step t base fold w x).bytes
    rw [List.mem_filter]
    exact ⟨h1 b hb hne hnx, by simpa using hnx⟩
  · intro htk e he b hb
    have hb' : b ∈ List.filter (fun b => !x.1.ends.contains b.1)
        (World.step t base fold w x).bytes := hb
    exact h2 htk e he b (List.mem_filter.mp hb').1

-- the same mutant passes statement 3, word for word over `stepM`
theorem mutant_passes_bytesKept : bytesAreKeptOnlyForATakenUpload → bytesKeptM := by
  intro h ι t base fold w x b hb
  have hb' : b ∈ List.filter (fun b => !x.1.ends.contains b.1)
      (World.step t base fold w x).bytes := hb
  exact h ι t base fold w x b (List.mem_filter.mp hb').1

def worldM (bytes : List Nat) (h : List Act) : World Nat :=
  h.foldl (fun w a => stepM .v3 b0 (fun n _ => n + 1) w (a, bytes)) ⟨⟨lane3, []⟩, [], 0⟩

def refusedErase : Act := endOf 420 (me 1) (.part 5) [401] [101]
#guard (worldM [7] [g1, up, refusedErase]).line.verdicts == [T, T, R .backed]
#guard !(worldM [7] [g1, up, refusedErase]).line.state.ended.contains 401
#guard (worldM [7] [g1, up]).bytes == [(401, [7])]
#guard (worldM [7] [g1, up, refusedErase]).bytes == []
-- the core itself keeps them
#guard (world [7] [g1, up, refusedErase]).bytes == [(401, [7])]
```

### `readingBytesNeedsSee`: the mutant read

```lean
def readM {ι : Type} (w : World ι) (who : Party) (hold : Id) : Option (List Nat) :=
  (w.read who hold).bind (fun _ => w.bytes.getLast?.map (·.2))

-- readingM: the statement, word for word, with `readM w who hold = some b`
theorem mutant_passes_reading : readingBytesNeedsSee → readingM := by
  intro h ι base fold l i hist who hold b
  intro w hr
  cases hw : w.read who hold with
  | none => simp [readM, hw] at hr
  | some b0 => exact h ι base fold l i hist who hold b0 hw

def upO : Act := upload 500 501 (me 1) 6 101
def wB : World Nat :=
  World.run .v3 b0 (fun n _ => n + 1) ⟨⟨lane3, []⟩, [], 0⟩
    [(g1, []), (up, [1, 2, 3]), (upO, [9, 9])]
#guard wB.line.verdicts == [T, T, T]
#guard wB.bytes == [(401, [1, 2, 3]), (501, [9, 9])]
#guard maySee wB.line.state (.person 4) (.part 6) == false
#guard wB.read (.person 4) 501 == none
#guard wB.read (.person 4) 401 == some [1, 2, 3]
#guard readM wB (.person 4) 401 == some [9, 9]
```

### `aHoldIsMadeOnlyByUploading`: false on the frozen core

```lean
def hist1 : List Act := [g1, g2, lend 304 (me 1) 101 (.agent 9) full]

def rowC : Start :=
  { id := 410, kind := .row, holder := .agent 9,
    payload := .body (.row (.value 1) (some 77)), slot := some (1, 1), src := some 302 }
def holdC (p : Nat) : Start :=
  { id := 411, kind := .hold, holder := .person p, payload := .body .none, src := some 410 }
def agentUp2 (p : Nat) : Act :=
  { id := own (agent 9) 410, sender := agent 9, place := .part 5,
    starts := [rowC, holdC p], standsOn := [304, 302] }

#guard verdicts .v3 b0 lane3 hist1 == [T, T, T]
#guard (stateOf hist1).wellMade
#guard judge .v3 b0 (stateOf hist1) (agentUp2 1) == .taken
#guard judge .v3 b0 (stateOf hist1) (agentUp2 4) == .refused .backed
#guard rootHolder (stateOf hist1).started ((stateOf hist1).started.length + 1) 302 == some (.person 4)
#guard rootHolder (stateOf hist1).started ((stateOf hist1).started.length + 1) 304 == some (.person 1)

theorem aHoldIsMadeOnlyByUploading_false_on_core : ¬ aHoldIsMadeOnlyByUploading := by
  intro h
  have h1 := h b0 (stateOf hist1) (agentUp2 1) (by native_decide) (by native_decide)
    (holdC 1) (by simp [agentUp2]) (by rfl)
  obtain ⟨row, hrow, -, hsrc, -, -, -, hroot⟩ := h1
  obtain ⟨r, hr, hrh⟩ := hroot (by rfl)
  have hmem : row = rowC ∨ row = holdC 1 := by simpa [agentUp2] using hrow
  rcases hmem with rfl | rfl
  · have h302 : r = 302 := by
      have : rowC.src = some 302 := rfl
      rw [this] at hr
      exact (Option.some.inj hr).symm
    subst h302
    exact absurd hrh (by native_decide)
  · exact absurd hsrc (by native_decide)
```

The file also holds a second history (`hist2`: A gives to person 2, who lends to
agent 9) with the same result: the upload is taken with holder person 2.

### Ids are fresh

```lean
def upDup : Act :=
  { up2 with starts := up2.starts.map (fun st => if st.kind == .hold then { st with id := 400 } else st) }
#guard verdicts .v3 b0 lane3 [g1, up, up2] == [T, T, T]
#guard verdicts .v3 b0 lane3 [g1, up, upDup] == [T, T, R .live]
```

## Not done

- The mutant step against `readingBytesNeedsSee` is by hand, not in Lean (it
  needs an induction over the run).
- Remark 1 (the voice's holder) is not built as a state.
- I did not read neon's rows in `R2/check-neon.md` beyond what the mender's
  report and `R3/faults.md` (F062 to F066) quote of them.
