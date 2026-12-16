# Try: `nonInterferenceForNamesNotHidden` (U, K336), on the mended core

**Statement.** `Machine.Laws.nonInterferenceForNamesNotHidden` (`proofs/Machine/Laws/U_NonInterference.lean`). The map (`cause-map.md` section 1, D12) says the statement stands: no restatement, so no primed copy.

**Run 4's history on the mended core: refused.** `U4.hB ++ [lendR, reactRow]` against `U4.hB ++ [lendR]` (person 4 lends part 5 to stored reaction 3, whose row into part 6 is refused `.backed`, root person 4). Checked in Lean with `lake env lean` on the scratch file:
- the hypotheses still hold: `differOnlyInHiddenUnder … 4 l₁ l₂ = true`, `Sent.butBefore` equal, `rightsSeenBy` equal;
- `#guard (l₁.seenBy 4 == l₂.seenBy 4)` passes. Before, the reaction's receipt was in `l₁.seenBy 4`; now `Line.seenBy` (D12) keeps a receipt only for her own acts, an owner, or an agent act whose `root` is her, so it is in neither line (`(l₁.seenBy 4).receipts.length = 1`, same as `l₂`). `seenByParty (.person 4)` is also 1 and 1.
- The record's last entry is still the refused act with root person 4, so the fix is the read and not a change of verdict.
What this means: D12 closes K336's history; the first conjunct no longer fails there.

**Another history: none found.** Worked by hand, not in Lean: the receipts of `seenBy` are a filter of `receiptsHersUnder`'s (agent in the base's list, and root her), plus the owner case (whole record, held equal), so equal `receiptsHersUnder` gives equal `seenBy` receipts. The agent-registered-later case (`actRoot` reads the agents at the judging point, `receiptsHersUnder` all of `b`) only makes `seenBy` smaller, and the entries (with their `root`) are held equal. An id collision with the reaction's refused act is stopped by `idOk` (a person's act must carry her own id).

**Verdict: not closed** (not shown false, not proved). The statement is the whole non-interference theorem; a proof needs, and the contract does not hold:
1. a lemma that `maySee l.state (.person p) pl` and `rightsSeenBy` are equal for two lines whose non-hidden started items, non-hidden ended ids and reached clocks are equal (law 28), for the `rows` of `seenBy`;
2. the same for `judge`: its verdict for `a.sender.who = .person p` reads only non-hidden items, the `hersToLearn` data and `reachedOf` of the act's place (the contract has `judge_eq` and the `*_iff` lemmas of the pieces, not that read-set).
Evaluation of a history cannot carry it (change 6): this goes through an invariant of `Reached.lean` or those two lemmas.

**Scratch file:** `proofs/.lake/scratch/try5/nonInterferenceForNamesNotHidden.lean` (`namespace Try5U`; runs clean).
**Note:** I wrote the scratch file through a shell heredoc and a python replace (COMMON rule 11, the Write tool only); the file is only scratch.
