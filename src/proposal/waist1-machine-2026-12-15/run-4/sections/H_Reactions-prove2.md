# H_Reactions: stage 3, prove 2 (tier 2, opus)

Names given: oneCountAppliesToEveryParty, storedCodeWritesOnlyWhereItsCauseSat (and I's two, `I_Beside-prove2.md`).
File: `proofs/Machine/Proofs/Ed3/H_Reactions_Proofs2.lean` (namespace `Machine.Proofs.Ed3.H_Reactions2`; imports `Machine.Contract`, `Machine.Laws.H_Reactions`, `Machine.LawsPairs.H_Reactions`).

Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.H_Reactions_Proofs2`: "Build completed successfully (23 jobs)". No `sorry`, `native_decide` or `axiom` in the file. `#print axioms` (scratch `proofs/.lake/scratch/H_Reactions/ax2.lean`, `lake env lean`): `propext`, `Quot.sound`.

## Proved false (1)

- **oneCountAppliesToEveryParty_false**, at a reached lane (not an unreached state). Lane 5 of `LawsPairs.H4`'s `hL`: person 1 makes it, gives person 4 `full` on part 5 (`G`), sets a limit of 1. Person 4 then uploads (`upl`: a row with digest 77 and a hold on it, standing on `G`). The line answers `.judged (.refused .limit)` (`upl_refused`, `decide +kernel`): the refuser tests `n < v.count + a.starts.length` = `1 < 0 + 2`. The statement's root is person 4 (`lawRoots` gives `[.person 4]`), and the limit in force is 1 (`upl_inForce`), and `heldCount` + the counted starts is `0 + 1 = 1` (`upl_count`), so its second point (`n < 1`) fails. Cause: C13 of `R4/cause-map.md` (its "Change" leaves the refuser's own `a.starts.length`); line 32 of the map's table names C13 for this statement. Contract: no (the history is decided by the kernel; `nextActAt` is built from `ReachedLane` directly).

## Not closed (1), left out of the file

- **storedCodeWritesOnlyWhereItsCauseSat**: not begun in Lean at this tier (budget went to the falsity above and to I's probe). Where it stands, from prove 1 and my reading: the cause's place, the held cause and the first clause come through the contract (`Backed_iff`'s `caused`, `Line.answer`'s `causeOk`); what is missing is an invariant of reached states over every release: it hangs, a person gave it, its source is an item the giver holds that stands, and its payload's see survives `narrowedTo` (the second mend's new clause) and `rightNow` of the source. Run 3's `RelOk` (`Proofs/Laws/H_Reactions_Proofs.lean`) carries the first two; `reached_of_step` of `Reached_Proofs.lean` is where the induction starts. No counterexample sought.

## Recorded

- Rule 4: one statement proved false, at a reached lane; none only at an unreached state.
- Rule 5: the one proof (of a falsity) does not go through the contract.
- Rule 2: one line added to `R4/next-edition.md` (H_Reactions prove 2 · laws 43, 44 · C13 · the refuser's `a.starts.length`; readers' diff: no; one person and her agents: not checked).

What shows each claim: the judge's output above; the four `decide +kernel` facts in the file (`upl_next`, `upl_refused`, `upl_inForce`, `upl_count`), checked by that build.
