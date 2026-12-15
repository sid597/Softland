# E_Permissions: stage 3, prove, tier 2 (opus)

File: `proofs/Machine/Proofs/Ed3/E_Permissions_Proofs2.lean` (namespace `Machine.Proofs.Ed3.E_Permissions2`).
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.E_Permissions_Proofs2` -> "Build completed successfully (19 jobs)".
`grep -nE "sorry|native_decide|^axiom"` on the file: only the word "sorry" in the header comment. `#print axioms` of both theorems (scratch `proofs/.lake/scratch/E_Permissions/t2-axioms.lean`, `lake env lean`): propext, Classical.choice, Quot.sound; no `sorryAx`.

## Proved (2), contract yes/no
- whoMaySee: no. It is `maySee` unfolded and holds of every state; the reached hypothesis is not used. A fold of `Right.meet` keeps `seesPart` exactly when each right it meets has see and covers the same whole part (`seesPart_meet`, `fold_sees`), once over the narrowings (`narrowed_sees`) and once over the ancestors (`rightNow_sees`).
- aPermissionIsOnOnePartAndGivesWhatItSays: partly. (1) yes: an invariant by `Reached.reached_of_step` (`PartP_reached`). It uses `Line.step_state`, `mem_take_started`, `judge_taken_backed`, `Backed_starts` and `startBacked_starterOk`. Under `Table.v5` a give or a lend asks `r.within s` of `rightNow` on the act's place, and `rightNow_place` reads the part off that. (2) no: `rightOn` unfolded (`clause2`). (3) no: `Content.code` is one-to-one (`content_inj`). This is the theorem that the comment at `Core.lean:1237` says the file does not prove. Each code is proved prefix-free (`PF`) for Party, ActId, Id, Place, Covers, Right, RowVal, Rule, Seat, OwnerState, Body, StartOf and Content. `OwnerState.counting` is not in its code, but `Counting` has one value (`rintro ⟨⟩`). This is the assumption that the remend took without proving it (`E_Permissions-remend.md`); it now holds.

## Proved false (0)
None. No line added to `R4/next-edition.md`.

## Not closed (1), left out, no `sorry`
- aNarrowingKeepsTheIdAndCapsWhatWasLent: not written; the budget went to the other two. Clauses 1 and 2 look direct: `State.take` ends `s.ended ++ a.ends` (`Core.lean:2328`, with `idsOf_ends`), though the statement reads the raw `step`, not `Line.step`. Clauses 3 and 4 need three invariants of reached states that nothing in Ed3 gives yet:
  - (a) every item's ids are distinct, and the act's new ids are fresh; tier 1's `distinct_reached` gives the first;
  - (b) every hanging item's `src` is found among earlier items, so `ancestors` is the same list in the state after the step, under fuel `length + 1` both times;
  - (c) a lend's right is on its source's part, so `rightOn i pl` is defined wherever `rightOn x pl` is for an `x` that hangs under `i`. `start_part` and `rightNow_place` here carry most of it.
  The core of clauses 3 and 4 is the order "r' gives no flag r does not, and covers within r when it gives one". Lemmas still to write: `Right.meet` lowers its first argument in that order, and keeps the order in each argument when the covers are comparable (the same part). `Covers.within` is a preorder on one part. No counterexample was seen.

## Rule 4, 5, 2
- Rule 4: nothing proved false.
- Rule 5: whoMaySee contract no; aPermissionIsOnOnePartAndGivesWhatItSays partly (yes for clause 1, no for 2 and 3).
- Rule 2: no line added to `next-edition.md`.

## What shows each claim
The build line and the `#print axioms` run above; each theorem is stated with the full name `Machine.Laws.<name>`. The reasons for the open statement are worked by hand, not checked in Lean.
