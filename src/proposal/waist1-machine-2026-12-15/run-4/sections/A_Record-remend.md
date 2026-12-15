# A_Record: stage 3, step 3, the second mend

Breaks taken: the three of `A_Record-break.md`, each `weak`, each checked in Lean there. All three mended; none marked as core; none for the arbiter.

| Break | Row |
|---|---|
| everyJudgedActIsKept | mended: the second conjunct now asks the lane among "new to the line" (`∀ x, a.id.lane? = some x → ∀ y, l.laneOf = some y → x = y`; law 54, "the lane is in the id"; C1), and the sixth names that case among the refused, never taken. Pair: the breaker's `lH`/`aH` and the reached lane 5 after `hWrite` (row under lane 6): the lane hypothesis is shown false (`example`), the line refuses in the code's name, the act is in the new refused case. |
| aTakenActWritesOnlyAtItsOnePlace | mended: a conjunct for `sent` (law 21, the fixed path's record), for every table: a taken act off the fixed path leaves `sent` as it was; one on it adds one entry (its sender, its ends, the items started before it, `fixedActsOf (t.idsOf a) s.started`, C15). Pair: the breaker's `stepM` at lane 5 after `hWrite`, taken row on part 5: core's `sent` unchanged, the mutant's not (`#guard`). |
| aVerdictReadsOnlyThePersonsItNames | mended in `Policy.sameByLaw3`: the sender's rights to make lanes are asked only for a person off a part or for an agent (law 3, "signs or is named on the fixed path"; "an agent in a lane it made while the lane is a draft"). Pair: the breaker's `b1`/`bM` and `judgeM`: `sameByLaw3` now holds of them (`#guard decide`), the core gives taken and taken, `judgeM` taken and `.refused .policy`, so the mutant breaks the statement. |

Left wider than law 3: an agent's rights to make lanes are asked at any place, not only in its own draft; `sameByLaw3` takes no state, so it cannot see whose draft the lane is. The prover or a later pass may narrow it with the state (`draftPairs` reads the first owner state's holder, `Core.lean:2251`; `mayMake` is read only for an act that makes a lane, `Core.lean:2092`).

Not checked: that the three mended statements are true of the frozen core (the prover's). Worked by hand only: `Line.answer` (`Core.lean:2401-2416`) gives `judge` once held is none, the lane agrees and the cause is true; `State.take` (`Core.lean:2321-2333`) writes `sent` only for `.fixed`, and `Table.idsOf` (`Core.lean:800`) changes only `starts`, so place, sender and ends are the act's.

The judge, from `proofs/`: `timeout 900 lake build Machine.Laws.A_Record Machine.LawsPairs.A_Record`: "Build completed successfully (19 jobs)", no warning shown. Pairs in a new namespace `Machine.LawsPairs.ARemend` at the end of `LawsPairs/A_Record.lean`. No core file touched; nothing staged or committed.
