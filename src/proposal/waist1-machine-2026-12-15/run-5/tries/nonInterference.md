# try5: `nonInterference` (U, K336), on the mended core

**Statement.** `Machine.Laws.nonInterference` (`proofs/Machine/Laws/U_NonInterference.lean:179`). Cause map D12 (line 466): "the statement stands", the mend is the core's (`Line.seenBy`, `Core.lean:2751`, reads a receipt by sender, owner, or an agent's act counted to her). No restatement written. Same for its twin `nonInterferenceForNamesNotHidden`: the same history, so the same result.

**Run 4's history** (`U4.hB ++ [lendR, reactRow]` against `U4.hB ++ [lendR]`; `Ed3/U_NonInterference_Proofs.lean`), run on the mended core, checked in Lean (`#eval`, scratch file):
- The reaction's row is still refused `.backed` (verdicts `[T,T,T,R .backed]` against `[T,T,T]`); the pair still meets every hypothesis (`differOnlyInHiddenUnder`, `butBefore` of `sent`, one base record: all true).
- But `seenBy 4` is now equal in both lines (the reaction's receipt is in the record, and person 4 reads 1 receipt: her own). The first conclusion, which broke, holds; so does the second. So D12 turns the history: **refused as a break**.
- The same history from the empty machine (`Whole.empty`, `firstActs` of road (b), ids at lane 5, `okR = true`: both lines `ReachedWhole`): same verdicts, same equality. Three next acts of person 4 (row in 5 under `G`, row in 6, row on the lend's id) get the same answer in both lines (`[true,true,true]`).
- Note: run 4's pair is no longer a reached start (`Whole.begin`); it needed a lane id picked at lane 5 (D2), a `stamp.base` of 4, and `firstActs` to be taken from the empty machine.

**Verdict: not closed.** No proof. The first three conclusions are reads of `started`/`record` filtered by what is hidden, and `differOnlyInHiddenUnder` fixes `receiptsHersUnder` (so `seenBy` receipts, a filter of it, are equal: worked by hand, not in Lean). The fourth (`answer` equal for every next act) needs a locality lemma on `judge`: for a person's act, `judge` reads only the non-hidden items, her own counts, `hersToLearn`, the point `a.stamp.later (reachedOf ..)`, and the used ids. A separate lemma for each refuser (`live`, `backed`, `rule`, `limit`, `code`). No `decide +kernel` here: the claim is over every history; the lemma, not evaluation, is what it needs. I found no other history that breaks it (three probes by hand and the agent-kept-later case, worked: `receiptsHersUnder` reads the agents of all base points and `root` reads them at the judging point, and the filter still agrees).

Scratch: `proofs/.lake/scratch/try5/nonInterference.lean` (builds with `lake env lean`, no `sorry`; evaluations only, no theorem).

**Recorded (change 2):** the try found, before the freeze, that D12 closes K336 on the history run 4 had; the statement is not yet proved.
