# Try: `nonEscalation` (T, K337) on the mended core

**Statement.** `Laws/T_NonEscalation.lean`, five parts; run 4 proved it false (`Proofs/Ed3/T_NonEscalation_Proofs2.lean`): part 1 reads the act as sent, the judge reads `Table.v5.idsOf a`. Map: the mend is the statement's.

**Restatement `nonEscalation'`** (scratch, under the same name with `'`; `Laws/` untouched): `backedByTheirOwners l (judgingPoint Table.v5 l.state a) (Table.v5.idsOf a)` in part 1, and part 1's second clause by kind, `a.starts.all (fun st => st.kind != .voice) = true` (the map's "starts no voice by kind"; `tBacked` checks exactly that, `Core.lean:1598`). Parts 2 to 5 are copied unchanged.

**Run 4's history on the mended core.** Translated: the base's six first acts (`ReachedExamples.firstActs`), then lane 5 made at the base's newest point (4), person 1's voice, the owner act (timer 5) whose one start is sent as `⟨lid 999, 0⟩` where the gate makes `⟨lid 75, 0⟩`. Taken: verdicts `[taken, taken, taken]` (`#guard`), `ReachedLane` and `nextActAt` by `decide +kernel`, `takesT` true, law 53's defaults hold. So the history is not refused and **the old statement is still false of the mended core** (`nonEscalation_false_still`). Against `nonEscalation'` it does not break: part 1's clause holds there (`backedHolds`, `voicesNameMade`, by `decide +kernel`, under a second).

**Verdict: not closed.** Checked in Lean: old statement still false; the one history of run 4 no longer breaks the restatement. Not shown: that the restatement is true of every reached line. No other breaking history found (none searched beyond run 4's).

**Where a proof sticks** (no step died by evaluation; `decide +kernel` only on the one closed history):
- Part 1: `judge_taken_backed` and `Backed_*` carry the voices' content, state and seat; the clause "a taken act of that seat's person in the record started it" needs the invariant *every started item has a taken act of the record that started it* (not among `Reached.lean`'s six; provable by induction on `Line.step` now that the base begins empty, D1), and `tBacked_iff` (named by the map, not in `Contract.lean`). The signature clause needs the same invariant plus `mustSign` at that act's point.
- Part 5: the clock's items (`answers`, `openChallengesBy`) followed through `Line.step`; no lemma for it yet.
- Parts 2 and 3a go through the contract as in `Proofs/Ed3/T_NonEscalation_Proofs.lean` (`keys_of_taken`, `handsToPersons_of_taken`), to copy.

**Scratch.** `proofs/.lake/scratch/try5/nonEscalation.lean` (judge: `lake env lean`, passes; no sorry; axioms propext, Quot.sound). `ne_ax.lean` beside it is the same file plus `#print axioms`.
