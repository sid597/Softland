# Try: `oneCountAppliesToEveryParty` (H, K340), on the mended core

**Statement.** `Machine.Laws.oneCountAppliesToEveryParty` (`proofs/Machine/Laws/H_Reactions.lean:79`). The map (D11) says the statement stands: no restatement. This try finds that it does not stand, for a reason the map did not name (below).

**Run 4's history on the mended core: refused no more, taken.** Person 4's upload (a row and a hold) under a limit of 1 with nothing counted to her: the answer is `.judged .taken` (`#eval` on `LawsPairs.H4.hL`, which is not a reached start from edition 4; and the reached form in the scratch file below). D11 closed it: the refuser counts one counted start, and the statement agrees (k = 1, held 0, 0 + 1 <= 1). So K340's history no longer breaks the statement.

**Another history breaks it (checked in Lean).** `heldCount` (`H_Reactions.lean:56`) counts every item started by the root in the part, ended or not, a lifetime total. The mended core counts what stands (`countFor`, `countHeld := true`, law 51), and the first conjunct asks `heldCount + k <= n` of every taken act. History on the machine begun empty (`firstActs`, persons 1 and 4 signed in): person 1 makes lane 5 and owns it; gives person 4 every right on part 5 (`G`); person 4 gives person 1 a see from `G` and ends it; person 1 sets a limit of 1; person 4 writes one row. All six taken (`#guard`), her count is 0 (the give is ended), `heldCount = 1`, `k = 1`, `n = 1`, so `1 + 1 <= 1` fails. Twin without the end: the row is refused `.limit`.

**Verdict: still false**, `oneCountAppliesToEveryParty_false` in the scratch file, `#print axioms`: propext, Quot.sound only. Reached through `ReachedLane` from `firstActs`, with `decide +kernel` on a short history, 0.6 s.

**Cause: the statement's, not the core's** (the core now says law 51; K334's `theCodeHoldsNoLifetimeTotal` is the sibling). One-line restatement for the mender: make `heldCount` count what stands, as `countFor` does, by adding `&& stands s.started s.ended it.id` to its filter; `heldCount` is read only by this statement (`grep`), so nothing else moves. Not yet proved after that change (the proof needs `countFor` unfolded against `heldCount` under `lawRoots`, and `Contract.lean`'s `refuser_limit_iff` for part 2); the map's guard `LawsPairs.H4 hL` does not catch this and a guard for the history above would.

**Scratch file:** `proofs/.lake/scratch/try5/oneCountAppliesToEveryParty.lean` (`lake env lean`, runs clean; namespace `Machine.Try5.H`).
