# Section J (Limits): statements mended against the frozen core d7a609cc

Judge: `lake build Machine.Laws.J_Limits Machine.LawsPairs.J_Limits` clean. No proofs. No name changed; no new statement. `faults.md` has no row for J; F107 (law 49, the door) is a build's, not a statement's.

| Statement | Neon | Now |
|---|---|---|
| `anActOverTheCeilingIsRefused` (49) | holds up | unchanged. Pending P18 kept (no answer has reached it). The ceiling on one turn and the door's flood stay outside a judge. Pairs: 16 things taken, 17 refused `code`. |
| `aSettingAboveTheCapIsKept` (50) | broken (`tLimitT` passes; refusing every limit act, or clamping the stored limit to the cap, passes) | mended, three conjuncts: (1) table data: `.limit` is started by `.oneOwner` at level `.is 1`, so a table needing T or putting limits under the limit refusers breaks it; (2) the old cap-independence of the verdict, kept; (3) kept as set: a taken act that only starts limits leaves `limitOf a.place` = its last start's number, whatever the cap, so a clamping `State.take` breaks it. Pairs: a limit of 9 under caps 1 and 0 is taken and read back as 9; a second limit replaces the first; D (no ownership) setting the same limit is not taken and nothing is kept. |
| `theCodeHoldsNoLifetimeTotal` (36, 50, 51) | broken (only `.refused .limit`; a lifetime cap refused in the code's name passes; leans on `countFor`) | mended, two conjuncts: (1) a `limit` refusal needs `limitInForce (limitOf place) cap = some n` with `n < count + starts`: now "the lower of the two" (law 50), not either one, and the count is taken with the base's agents at the judging point, as `judge` takes it (the old statement used no agents); (2) for every code, a refuser that objects in the code's name objects under any view (rows, rules, limit, count), so no count of what was taken refuses in the code's name. Pending section L kept. On "leans on countFor": the count is the core's definition (law 43, L5); what it may count is the open section L question, not a statement's to settle. |

Pairs added: the lower of limit and cap is in force both ways (limit 2 under cap 9 refuses the third row; limit 9 under cap 1 refuses the second); the refuser on an act over the ceiling says `code` under an empty view and under a view with count 1000 and limit 0, while a plain row under that full view is refused `limit` and under the empty view passes.

## Others' files that read these names

- `Machine/Proofs/Laws/EZCongruence.lean:46` proves the old `aSettingAboveTheCapIsKept` (cap-independence alone); it now owes the table conjunct (by `decide`) and the kept conjunct.
- `Machine/Proofs/Laws/EZLimits.lean:196` proves the old `theCodeHoldsNoLifetimeTotal`; the new one is the left half strengthened to `limitInForce` with `pol.agents`, plus the refuser conjunct (a case split on `refuser`'s first five branches).
- `Machine/Laws/U_NonInterference.lean:18` names `theCodeHoldsNoLifetimeTotal` in a comment only.

## What the core still needs (next edition)

- A judge-level form of law 51's second half: a `.refused .code` from `judge` can also come from `!placed`, which reads `started`; the statement covers the refuser only. A mutant counting a lifetime total inside `judge` itself, before the refuser, would not be caught by this statement (the pairs would catch a fixed one).
- Law 49's ceiling on one turn has no field in `Code`; it is the door's (F107), and the core has no door.
- Two fixtures share id 340 (`limit2`, `bigLimit` in `Pairs.lean`), so they cannot run in one history: a trap for later pairs, not a fault.
