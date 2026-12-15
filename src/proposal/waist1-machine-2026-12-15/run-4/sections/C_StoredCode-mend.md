# C_StoredCode: stage 3, mend

Judge: `timeout 900 lake build Machine.Laws.C_StoredCode Machine.LawsPairs.C_StoredCode` (from `proofs/`); the second run, after one added pair, printed "Build completed successfully (19 jobs)". The first run was also clean. No proofs.

Form: a verdict is on the next act at a reached line, `nextActAt Table.v5 b l a` (imported from `Machine/NextAct.lean`; no other is defined). Table: `Table.v5`. New definition in the section file: `Laws.StoredCode.rowsNamed s a`, the rows a rule is given: the part's rows where a see right the act names (`stood`) sees the part, `none` otherwise (laws 13, 59; the core's C4).

| Statement | Row |
|---|---|
| aRunWithinItsBudgetEnds | unchanged (body); said of every set of operations and of no state: "each has a bounded cost"; off the core until the interpreters (K274) |
| aRunCostsNoMoreThanItsBudget | unchanged (body); of every set of operations, no state ("each has a bounded cost") |
| aRunGivesTheSameValueEveryTime | unchanged (body); of every set of operations, no state ("none does I/O") |
| aLaterEditionRunsOldCodeTheSame | unchanged (body); of every two sets of operations, no state ("for good", "every shipped rules edition") |
| aStoredRuleCanOnlyRefuse | changed: both halves of `nextActAt .v5` at a reached line, not of every state (K262); the fresh-id hypothesis reads the act's starts as the gate makes their ids (`Table.v5.idsOf a`); `.v3` → `.v5` |
| aRuleRefusesOnlyARowOfItsOwnPart | changed: of `nextActAt .v5`; rules run on `rowsNamed`, not `State.rowsFor` (C4, law 59); global rules at `b.at (judgingPoint .v5 …)`; stale default `Table.v5.stale` |
| aRuleReadsItsPartThroughWhatTheSenderMaySee | changed: `.v5`; part 2 says that at a reached line the judge's rows are `rowsNamed` (was: by `maySee`); parts 4 and 5 of `nextActAt .v5` and on `rowsNamed`; part 3 kept, of every rule and row |

Why `rowsNamed` (checked in Lean, `proofs/.lake/scratch/C_StoredCode/run3-wording.lean`, `lake env lean`, no output, and the same guards in the pairs file as `hM`): at a reached lane under `Table.v5`, person 4 holds write (`GW`) and see (`GS`) in two gives. Her row of 1 that names only `GW` is refused `.rule` by `rowsAtMost 5`. `rowsFor` gives `some []`, on which the rule says nothing. So run 3's wording of aRuleRefusesOnlyARowOfItsOwnPart has no witness. Its part 2 is false too: `viewOf` gives `none`.

Said of every state (rule 4): the four Interp statements, which have no state at all, by the law's words above. Part 3 of aRuleReadsItsPartThroughWhatTheSenderMaySee is said of every rule and row: "on every other act it runs for every sender", "a rule that looks only at the act runs for every sender". Part 1 is a fact of the table. Nothing else.

The 39 of C (rule 6): aStoredRuleCanOnlyRefuse. `R4/cause-map.md` row 7 says "the statement": said of reached states (its state holds a lend that hangs on itself, K262). It is said again so: `nextActAt .v5`. Run 3's two negations (`C_StoredCode_Proofs2`, `_Proofs3`: an item hanging on the fresh rule before it is started, and a lend `{id 20, src 20}`) are not reached states. That is assumed from the map and run 3's prove report, not proved.

Fifth pass: none falls in C (its row names only K262). The made ids enter only through `Table.v5.idsOf a` in aStoredRuleCanOnlyRefuse's hypothesis. Faults of run 3: K262 only, in all three statements on the machine. Pending marks: none in the file.

New statements: none.

Pairs (`LawsPairs/C_StoredCode.lean`): run 3's guards on `.v3`/`lane3` kept as older guards. The new namespace `Machine.LawsPairs.C4` has every history at lane 5 from `cD` (`Deploy.ok`), with `ok h` (the Bool half of `ReachedWhole`) and `next h a` (that plus the judging point `< b.length`, the Bool half of `nextActAt`'s lane case), all under `Table.v5`:
- aStoredRuleCanOnlyRefuse: `fresh` holds with `next`. The row of 3 is taken as is, refused with a fresh rule of at most 1, and taken with one of at most 9. The machine stores such a rule (`[T,T,R rule]` / `[T,T,T]`). A global rule refuses the row or leaves it taken. On a stale write: the default refuses; the part's first stale rule (a setting, not claimed) lets it through; beside a stored `never`, a further `latest` refuses.
- aRuleRefusesOnlyARowOfItsOwnPart: a rule of part 6 refuses a row of 6 and not of 5. The refused act is `next` with its latest-rule witness on `rowsNamed`. A rule lifted in its slot refuses nothing.
- aRuleReadsItsPartThroughWhatTheSenderMaySee: she may see. Naming only `GW` gives `none`, and naming `GS` too gives the rows, equal to `viewOf`'s on three acts. With no see named, a row of 11 is refused and a row of 5 is taken. With see named, the rule says what it says: taken with no rows, refused after the owner's row. Part 4's hypothesis holds at a reached line. An act-only rule gives the same verdict whatever she names. `hM` is above.

What the core still needs: one line in `R4/next-edition.md`. `LawsDefs`' `State.rowsFor` (asked by `maySee`) is no longer what `viewOf` gives (C4). B and G still use it. Nothing in `Core.lean` was asked for.

Assumed, not checked: that aStoredRuleCanOnlyRefuse's first half holds on reached states (no proof tried). That `judgingPoint` reads the same under `.v3` and `.v5` (same flags), so `policyFor`'s `.v3` would agree. I wrote `b.at (judgingPoint Table.v5 …)` to avoid relying on it.
