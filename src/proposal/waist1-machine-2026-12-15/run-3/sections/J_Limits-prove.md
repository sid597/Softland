# Section J (Limits), stage 2 prove: first try

File: `proofs/Machine/Proofs/Laws/J_Limits_Proofs.lean` (namespace `Machine.Proofs.Laws.JL`).
Judge: `timeout 900 lake build Machine.Proofs.Laws.J_Limits_Proofs` clean. No `sorry`, no axiom, no `native_decide`.
Written from scratch against the frozen core (the run-2 `EZ*` files are not imported).

## Proved

- `anActOverTheCeilingIsRefused` (law 49): from a taken verdict the refuser is `none`; its first branch is the ceiling.
- `aSettingAboveTheCapIsKept` (law 50), all four conjuncts:
  1. table data: `rfl`.
  2. cap-independence: `judge_single` (a one-policy base `[P]` gives the same verdict when signInAtJudging), `judge_cap` (level < 2 so `refuser_cap` drops the cap), `cap_free`.
  3. kept: `limitOf_take_set` (the taken act's last limit start), `limitOf_take_same`, `limitOf_line_step`, `limitOf_run` (a later history that starts no limit in the place leaves `limitOf` alone).
  4. taken: witness `capC c`, `lane3`, `limitN n`, part 5, by `rfl` on `judge ... = .taken` for symbolic `c` and `n` (the judge never reads them); `ownsLive` by `decide +kernel` at n = 0.

## Not closed

- `theCodeHoldsNoLifetimeTotal` (laws 36, 50, 51): the statement is left out of the file. Its parts 1 and 2 are proved as helpers, and joined as `theCodeHoldsNoLifetimeTotal_firstTwo`:
  - part 1: `limitRefusalIsByData` (via `refuser_limit`, `limitInForce_spec`, `count_le`, `judge_refused_limit`).
  - part 2: `codeRefusalReadsNoView`.
  - part 3 (for every n, n rows of one person into part p are all taken; witness `lane3`, `b0`, part 5, `rowsN n`): stuck. It needs an induction on n: the state after k rows is `lane3` with k more row items, and the judge on it must be shown `.taken` for row k. That needs `liveWith`, `Backed`, `placed`, `draftStanding`, `viewOf`, `levelAt` and `stands` to be shown unchanged by appended row items of part 5 (and `reached` and the ids to stay clean): a lemma "extra rows of the place change no verdict" that is not in this file. Guards pass for n = 0, 3, 40 (LawsPairs); nothing false was found.
  - A next session: prove `judge_rows_invariant` (appending `.row` items to `started` leaves `judge` of a fresh row of the same sender unchanged, given no limit/rule items), then the induction with `Line.step`.

## Second try (opus): `theCodeHoldsNoLifetimeTotal` proved

File: `proofs/Machine/Proofs/Laws/J_Limits_Proofs2.lean` (namespace `Machine.Proofs.Laws.JL2`), imports the first file and does not change it. Judge: `timeout 900 lake build Machine.Proofs.Laws.J_Limits_Proofs2` clean; `#print axioms`: propext, Classical.choice, Quot.sound only. No `sorry`, no `native_decide`.

- Parts 1, 2: `JL.theCodeHoldsNoLifetimeTotal_firstTwo`.
- Part 3, witness: base `b0`, state `s0 = { lane3 with reached := [(.part 5, {})] }` (so the reached list is the same before and after each take), part 5, sender `me 1`, rows `rowK c = rowIn (500 + c) (me 1) 5 101 c`.
- Induction (`run_k`): `run .v3 b0 s0 (rows n) = ⟨SK n, recK n⟩`, where `SK k` is lane3's items ++ k row items and `recK k` is k taken entries. `step_k` from `judge_rowK`, `take_k`, `held_k` (ids 500 + c are fresh in the record).
- `judge_rowK` piece by piece, the appended rows meeting no filter/find/any that matters: `find_St`, `stands_101`, `fresh`, `live_k`, `draft_person`, `narrowed_k`, `rightNow_k`, `stood_k`, `sb_k`, `backed_k`, `maySee_k`, `view_k` (limit none, rules = the code's default stale rule, rows seen), `openFor_k`, `refuser_k` (no refuser objects at any level: no limit or cap, the stale rule says nothing of a row that replaces nothing). The level is never computed.
- Not the general lemma the first try suggested (any extra rows leave every verdict alone). This proof is for this witness only.
