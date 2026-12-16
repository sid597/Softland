# J_Limits, stage 3 mend (run 5, frozen core 28c5f962)

Files: `proofs/Machine/Laws/J_Limits.lean`, `proofs/Machine/LawsPairs/J_Limits.lean`.
Judge: `timeout 900 lake build Machine.Laws.J_Limits Machine.LawsPairs.J_Limits`
from `proofs/`: "Build completed successfully (19 jobs)", after the mend. The
same command before the mend was clean too: the three old statements and their
pairs build on the frozen core unchanged.

## The statements

| Statement | Row | Why |
|---|---|---|
| `anActOverTheCeilingIsRefused` | unchanged; said of every state | law 49's first sentence did not move. Said of every state and table: "the code holds" a ceiling on "one act". A doc paragraph says its new sentences are in the new statement |
| `aRaisedCeilingChangesNoVerdictUnderTheOld` | **new** (sixth pass, law 49, 3rd line 3); said of every table, state and line | 1: under `withCeiling t k` with `t.code.maxAct ≤ k`, an act of at most the old ceiling gets the same `judge` verdict; 2: a history of such acts folds by `Line.step` to the same line (state and record). Of every state: "the code" holds the ceiling and "a new release of the code" raises it |
| `withCeiling` | new definition (section file) | `t` with `code.maxAct := k`: a release that differs only in its ceiling |
| `aSettingAboveTheCapIsKept` | unchanged (stuck **S**) | laws 50 and 52 did not move. Law 53's sixth-pass words (an act's own items named by their place inside what a voice agrees to) leave the number in the voice's content, so point 3 still leaves out an act that names a voice |
| `theCodeHoldsNoLifetimeTotal` | unchanged (false **F** on edition 3) | map: K334 → D11, "the statement stands". Doc only: a paragraph says so. Section L's pending mark stays: section L still lists "what a limit may count" (LAWS.md 653) |

Change 3: one new statement, `aRaisedCeilingChangesNoVerdictUnderTheOld`,
because law 49's words changed at the sixth pass. No statement's text changed.
Rule 4: `anActOverTheCeilingIsRefused`, `aRaisedCeilingChangesNoVerdictUnderTheOld`
and part 2 of `theCodeHoldsNoLifetimeTotal` are said of every state, for the
reasons in the table. Rule 6: `theCodeHoldsNoLifetimeTotal`, K334: the map
gives it to the core (D11, `countHeld := true` in `Table.v5`). The
statement stands. `LawsPairs/J_Limits.lean`'s J4 `hLife` guard checks it:
the third give is taken, `[T, T, T, T, T, T, T]`.

What "never lowered" and "a tenth of a second" leave out: the core holds one
code per table and reads no release, so "never lowered" is said as the
reason only. With `anActOverTheCeilingIsRefused`, a lowered ceiling refuses
what was taken. The 16 of `Table.v5` is not measured.

## Pairs (`LawsPairs/J_Limits.lean`, namespace J4, "Run 5")

Under `Table.v5` and `Table.v3`, from lane 5 of a `Deploy.ok` deploy, all
guards checked in Lean by the build above:
- hypotheses together: the old ceiling is 16 ≤ 20, every act of `hWithin` is
  within 16, and `ok` holds under both tables;
- taken and refused, alike under 16 and 20: a row of 16 things is `T` and
  person 4's limit is `.refused .live`; the whole line is equal (`==` on `Line`);
- one judge at the reached line: the same verdict (`T`) under 16 and 20;
- outside the statement: a row of 17 things is `.refused .code` under 16 and `T` under 20;
- lowered to 15: the row of 16 things that 16 took is `.refused .code`.

## What the core still needs (`R5/next-edition.md`, appended)

- mend J · law 49 · new: no release history (`Stamp.edition` is read by
  no verdict); `Table.v5.code.maxAct = 16` is a session's number, not set from
  the tenth-of-a-second measure. Tags: no / no / no.
