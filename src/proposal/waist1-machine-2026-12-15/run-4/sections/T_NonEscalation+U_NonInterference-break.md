# T_NonEscalation and U_NonInterference: the break (run 4, stage 3, step 2)

Read (3): `T_NonEscalation.nonEscalation`, `U_NonInterference.nonInterference`,
`U_NonInterference.nonInterferenceForNamesNotHidden`.

| Count (rule 7) | Breaks | Checked in Lean | Worked by hand |
|---|---|---|---|
| The statement is weak | 4 (T: 2; U: 1 cause, on both statements) | 3 (T part 4; U `sent`, twice) | 1 (T part 1, ids as sent) |
| The core is wrong | 2 (U: 1 cause, on both statements) | 2 | 0 |
| Settled by the map | 0 | | |

Holds: none of the three as it stands. Each is proved false at a reached line
(`¬ nonEscalation`, `¬ nonInterference`, `¬ nonInterferenceForNamesNotHidden`),
by `decide +kernel`, axioms `[propext]` only.

Judge, from `proofs/`, each file with no error and every `#guard` passing:

- `lake env lean ".lake/scratch/T_NonEscalation+U_NonInterference/breakT.lean"`
  → `'Machine.BreakT.nonEscalation_false' depends on axioms: [propext]`
- `lake env lean ".lake/scratch/T_NonEscalation+U_NonInterference/breakU.lean"`
  → `'Machine.BreakU.nonInterference_false' depends on axioms: [propext]`,
  `'Machine.BreakU.nonInterferenceForNamesNotHidden_false' depends on axioms: [propext]`
- Probes (not breaks): `probe1.lean`, `probe2.lean` in the same folder.

No file of the machine was changed. No line was added to `next-edition.md`
(not a file this brief lets me write): U's core break below needs one.

## One row per statement

| Statement | Verdict | The way | Mark | Smallest case |
|---|---|---|---|---|
| `nonEscalation` | **weak** (off its law: part 4 pins every lend that is not a lent hand to be a lend of a right on a part) | a history the hypotheses admit, at which the statement is false and no law is broken | checked in Lean: `BreakT.nonEscalation_false` | The base of `Reached.lean`'s own `d1` after `giveMaker`, `hers`; next act `lendMaker` (person 4 lends her right to make lanes to her agent 9, law 55), stamped at `b.length = 3`. Taken. It starts one `.lent` with payload `.body .none`, not a piece, so part 4 asks `st.payload = .body (.right r)`: false. |
| `nonEscalation` | **weak** (off its law: part 1 reads the act as sent, the judge reads it with made ids) | by hand | worked by hand, not checked | `backedByTheirOwners l now a` asks each voice `v.payload = .names (contentOf a) (some x)` of the raw `a`. Under `Table.v5` the judge reads `Table.v5.idsOf a` (`madeStarts`), and the pairs' voice names `contentOf (Table.v5.idsOf target)`. For an owner act whose start carries an id other than `⟨a.id, i⟩`, `contentOf a ≠ contentOf (idsOf a)` (evaluated, `probe1.lean`: `false`), so a taken one fails part 1. Not checked: I built no owner act that the lane takes (four tries refused `.backed`, with made ids too), so no reached line shows it. |
| `nonInterference` | **core wrong** (law 40: "and by nobody else") | a pair the hypotheses admit, at which the first conclusion fails | checked in Lean: `BreakU.nonInterference_false` | Lane 5 of the pairs (`U4.hB`), then person 4 lends see and write of part 5 to the stored reaction 3 (taken). Line 1 only: the reaction sends a row into part 6, refused `.backed`. Same state in both lines; line 1's record holds the refused act with `root = .person 4`. `receiptsHersUnder` (her acts and her agents') is equal, `seenBy 4` is not: the core hands her the reaction's receipt. |
| `nonInterference` | **weak** (narrow: the `sent` hypothesis leaves out every pair with a hidden write before a taken act of the fixed path) | a pair that differs only in what is hidden, which the hypotheses do not admit | checked in Lean (the pair; the general claim and the mutant by hand): `breakU.lean`, second `#guard`, `sentDiffers` | `hB ++ [fx]` against `hB ++ [owner's row in part 6, fx]`, `fx` the owner's voice. `differOnlyInHiddenUnder … 4` true, `seenBy 4` equal, `sent` unequal, and equal once `before` is set to 0. |
| `nonInterferenceForNamesNotHidden` | **core wrong** | the same pair (the first conclusion is the same) | checked in Lean: `BreakU.nonInterferenceForNamesNotHidden_false` | as above |
| `nonInterferenceForNamesNotHidden` | **weak** (narrow, `sent`) | the same pair | checked in Lean, as above | as above |

## T, break 1 (weak, checked): a lend that is neither a right on a part nor a hand

Part 4's hypothesis is `st.kind = .given ∨ (st.kind = .lent ∧ ∀ k, st.payload ≠ .body (.piece k))`,
and its conclusion holds `rightNow l.state.started it a.place = some q` and
`st.payload = .body (.right r)`. Law 24 says a permission comes from someone
who holds it; it does not say that every lend is of a right on a part.
Edition 3 has a third lend: of a right to make lanes (law 55, C3), a `.lent`
with payload `.body .none` whose source is a `.maker`. `Reached.lean` itself
runs it (`hDraft`, all taken). So the statement is false of a lawful act at a
reached base. `takesT` is false of it, so no other part is touched.

Not settled: the map's row 37 is K314 (a begun state no history reaches), and
LawsCheck's `nonEscalation_false` is that one. This one is at a reached line.

What the mend needs: part 4 said of a give or lend whose payload is a right
(or a clause of its own for a lend of a `.maker`: from a live maker right its
sender holds, to her own agent).

```lean
def hTa : List Arrival := [.base giveMaker, .base hers]
def wTa : Whole := Whole.run Table.v5 (Whole.begin d1 [5]) hTa
def lTa : Line := wTa.base.1
def bTa : BaseRecord := wTa.base.2
def aTa : Act := { lendMaker with stamp := { base := bTa.length } }
def s0 : Start :=
  { id := ⟨.picked (.person 4) 0 672, 0⟩, kind := .lent, holder := .agent ⟨4, 9⟩,
    payload := .body .none, src := some ⟨.picked (.person 1) 0 641, 0⟩, hangs := true }

#guard d1.ok && Whole.pointsExist Table.v5 (Whole.begin d1 [5]) hTa &&
  lTa.answer Table.v5 bTa aTa == .judged .taken && voicesAtTheirDefaults lTa.state &&
  aTa.starts == [s0] && aTa.stamp.base == bTa.length && !takesT lTa.state aTa

theorem nonEscalation_false : ¬ nonEscalation := by
  intro h
  have hr : ReachedBase Table.v5 bTa lTa :=
    ⟨wTa, ⟨d1, [5], hTa, d1_ok, by decide +kernel, rfl⟩, rfl⟩
  have hn : nextActAt Table.v5 bTa lTa aTa := Or.inl ⟨hr, fun _ => by decide +kernel⟩
  have hv : voicesAtTheirDefaults lTa.state = true := by decide +kernel
  have ht : lTa.answer Table.v5 bTa aTa = .judged .taken := by decide +kernel
  have h4 := ((h bTa lTa aTa hn hv).1 ht).2.2.2
  have hmem : s0 ∈ aTa.starts := by decide +kernel
  have hnp : ∀ k, s0.payload ≠ .body (.piece k) := by intro k; simp [s0]
  obtain ⟨it, q, r, _, _, _, _, _, hp, _⟩ := h4 s0 hmem (Or.inr ⟨rfl, hnp⟩)
  simp [s0] at hp
```

## U, break 1 (core wrong, checked): the core hands her the receipt of a stored reaction on her lend

`Line.seenBy` gives a person every judged act whose `root` is she, and
`actRoot` gives a stored reaction's act the root of the first lend it stands
on. Law 40: a refused act is read "by its sender, the lane's owners and, for
an agent's act, the person whose agent it is (law 60), and by nobody else".
The statement's `Line.receiptsHersUnder` says law 40 as written (its comment:
"so that a core which hands her a receipt of a borrower's act is caught by the
conclusion"), and the conclusion catches it. The core's own comment at
`Line.seenBy` says it departs: "Here the receipt goes to the root person the
act is counted to (law 43)".

Why not settled: C12 names this job ("the reader of a refusal (law 40:
`Judged.root`, `Line.seenBy`)"), and edition 3 holds C12's change, which keeps
a reaction's act at the root of its lend ("as now") for the count and leaves
the reader on the same function. The map's turn for U is the agent the base
keeps for nobody (`uRunRow`); this pair has no agent. `next-edition.md` has no
line for it. So the statements are false on the frozen core by a cause the map
names and its change did not mend.

The other reading, which is not mine to pick: law 43 has her answer for her
reactions, so their receipts are hers; then the fault is the statement's
(`receiptsHersUnder` would count a reaction's act on a lend whose root is she,
and the pair no longer meets the hypothesis). Either way the two statements
are false as they stand.

```lean
def LR : Id := mid (pers 4) 30
def lendR : Act :=
  { id := aid (pers 4) 30, sender := pers 4, place := .part 5,
    starts := [{ id := LR, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some G, hangs := true }],
    standsOn := [G] }
def rid : ActId := .caused (.reaction 3) (aid (pers 4) 99)
def reactRow : Act :=
  { id := rid, sender := { who := .reaction 3 }, place := .part 6,
    starts := [{ id := ⟨rid, 0⟩, kind := .row, holder := .reaction 3,
                 payload := .body (.row (.value 1)), slot := some (2, 2), src := some LR }],
    standsOn := [LR], cause := some { act := aid (pers 4) 99, place := none, depth := 1 } }
def hRB : List Act := hB ++ [lendR]
def hRA : List Act := hRB ++ [reactRow]
def b : BaseRecord := bOf hRB
def l₁ : Line := lineOf hRA
def l₂ : Line := lineOf hRB

#guard ok hRA && ok hRB && bOf hRA == b &&
  l₁.verdicts == [.taken, .taken, .taken, .refused .backed] &&
  (l₁.record.map (·.root)).getLast? == some (.person 4) &&
  l₁.state == l₂.state &&
  Line.differOnlyInHiddenUnder (b.flatMap (·.agents)) 4 l₁ l₂ &&
  l₁.state.sent == l₂.state.sent &&
  l₁.rightsSeenBy (.person 4) == l₂.rightsSeenBy (.person 4) &&
  l₁.seenBy 4 != l₂.seenBy 4 &&
  (l₁.seenBy 4).receipts.length == (l₂.seenBy 4).receipts.length + 1

theorem hyps : twoReachedLinesOfOnePlace Table.v5 b l₁ l₂ ∧
    Line.differOnlyInHiddenUnder (b.flatMap (·.agents)) 4 l₁ l₂ = true ∧
    l₁.state.sent = l₂.state.sent ∧ l₁.seenBy 4 ≠ l₂.seenBy 4 := by
  refine ⟨Or.inr ⟨wOf hRA, wOf hRB, 5,
    ⟨tD, [5], hRA.map (.lane 5), by decide +kernel, by decide +kernel, rfl⟩,
    ⟨tD, [5], hRB.map (.lane 5), by decide +kernel, by decide +kernel, rfl⟩,
    by decide +kernel, rfl, by decide +kernel, by decide +kernel⟩,
    by decide +kernel, by decide +kernel, by decide +kernel⟩

theorem nonInterference_false : ¬ nonInterference := fun h =>
  hyps.2.2.2 (h b l₁ l₂ 4 hyps.1 hyps.2.1 hyps.2.2.1).1

theorem nonInterferenceForNamesNotHidden_false : ¬ nonInterferenceForNamesNotHidden := fun h =>
  hyps.2.2.2 (h b l₁ l₂ 4 hyps.1 hyps.2.1 hyps.2.2.1).1
```

(`open Machine.LawsPairs.U4`: `pers`, `aid`, `mid`, `G`, `hB`, `tD`, `wOf`,
`ok`, `lineOf`, `bOf` are the pairs'.)

## U, break 2 (weak, checked on a pair): `sent` held equal is narrow

The mend's report left this as assumed. It is not so: `Sent.before` is "how
many items the line had started before it" (`Core.lean:434`), every item
counted, a hidden row among them. So two lines that differ in a hidden write
made before a later taken act of the fixed path never have equal `sent`, and
the statement says nothing of them. What it still says is of hidden writes
after the last taken act of the fixed path (the pairs' `hA`/`hB`), or of
lines that hold the same number of items before each such act.

Checked in Lean: the pair below is reached, differs only in what the laws hide
from person 4, she reads the same, and `sent` differs in `before` alone.
By hand: that this is so of every such pair (`before` is the length of
`started` when the act is taken); and the mutant: a judge that refused her
act by the parity of a `before` is a judge that reads a lane-wide count of
writes she may not see (law 36: "Every lane-wide number is per part or
hidden"), and both statements hold of it, since the hypothesis gives it the
same `sent` in both lines.

Not settled: K260 (map row 39, "the statement") is the mend that added the
hypothesis; that the hypothesis is this narrow is new, and the mender's report
names it as not checked. Whether the mend is the statement's (hold `sent`
equal but for `before`, or but for the hidden items it counts) or the core's
(`before` counted another way) I did not work out: `timedOut` reads it.

```lean
def fx : Act := Machine.LawsPairs.T4.vote (Machine.LawsPairs.T4.shut [Machine.LawsPairs.T4.V])
def hSB : List Act := hB ++ [fx]
def hSA : List Act := hB ++ [row (pers 1) 50 6 S, fx]
def noBefore (s : List Sent) : List Sent := s.map (fun x => { x with before := 0 })

#guard ok hSA && ok hSB && bOf hSA == bOf hSB &&
  (lineOf hSA).verdicts.all (· == .taken) && (lineOf hSB).verdicts.all (· == .taken) &&
  Line.differOnlyInHiddenUnder ((bOf hSA).flatMap (·.agents)) 4 (lineOf hSA) (lineOf hSB) &&
  (lineOf hSA).seenBy 4 == (lineOf hSB).seenBy 4 &&
  (lineOf hSA).state.sent != (lineOf hSB).state.sent &&
  noBefore (lineOf hSA).state.sent == noBefore (lineOf hSB).state.sent &&
  (lineOf hSA).state.sent.map (·.before) != (lineOf hSB).state.sent.map (·.before)

theorem sentDiffers : (lineOf hSA).state.sent ≠ (lineOf hSB).state.sent := by decide +kernel
```

## Tried and held (`probe1.lean`, evaluated; not proofs)

- The mender's question: `makes Table.v5 a s = makes Table.v3 a s` by `rfl`
  (`makes` reads `lanesAreMade` and the kinds, no id). `isPiece` not checked.
- T part 4 on the owner's own give from her seat: `rightNow` of the ownership
  at part 5 is some right with `give`, and the given right is within it.
- U, the one refusal (laws 54, 59), person 4 against the pairs' `hA`/`hB`
  (the owner's hidden row `R6` in part 6): ten acts of hers in part 5 and ten
  in part 6 that name `R6` as an end, as what she stands on, as a source, as
  `:replaces`, as her new row's id, on the fixed path: 20 answers, each the
  same in both lines.
- U, the writer who cannot see: person 4 given write and not see on part 6,
  the owner's row there or not: 10 answers the same (her row taken in both,
  also where she writes `R6` as its id, which the gate makes again; each
  other act that names `R6` refused `.live` in both).
- U, a hidden permission (the owner's give to person 5, on part 6 and on
  part 5): the hypotheses hold, and 14 + 14 answers are the same in both.

## Not tried (budget)

T part 5 (the clock: an act that ends a challenge, a second challenge), part
3 (a lend of a lent hand), part 1's signature clause (`mustSign` read at the
line's state now, not at the voice's point). U with an agent (C12's ground),
and an act judged where the two clocks differ.
