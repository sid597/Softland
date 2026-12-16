# F_Identity: the mend (stage 3, step 1), on `Frozen: 28c5f962`

Judge: `timeout 900 lake build Machine.Laws.F_Identity Machine.LawsPairs.F_Identity`:
"Build completed successfully (19 jobs)"; one warning, in frozen `Reached.lean:283`. Histories
first run with `lake env lean proofs/.lake/scratch/F_Identity/Try.lean` and `Try2.lean`.
One shared cause runs through the changes: the base now begins as an empty line that says
it is the base (D1, D2), and run 4's texts read "the base" from what a line holds
(`inBase`, `signaturesOn`, `unmade` with the line not said). Read that way, the empty base
looks like a lane that is not made yet. New definition in the file: `signaturesAreOnAt`
(law 32, "in the base, and in lanes that opt in"), read from `State.line`.

| Statement | What | Why |
|---|---|---|
| everyActOnTheFixedPathIsSigned | changed: "signatures on" is `signaturesAreOnAt`, `unmade` reads the line | D1/D2, sixth pass laws 16, 23, 56. Weak before: it let off her seat at deploy whose owner state leaves signatures off. The core asks a key there (Lean: `F5`, taken with key 11, refused with none or 99) |
| anActOnHerKeysIsSigned | unchanged | the deploy's first key is "her first key apart" (`F5`: `firstKey1` taken unsigned) |
| anActOnAPartOrThePolicyIsUnsigned **S** | changed: the same reading of which acts are signed | D1/D2. Run 4's text is **false** on the frozen core at the base's second act. After her key, the seat that leaves signatures off: taken with key 11, refused with none (Lean: `F5`). Stuck: the map's route 10, F's prover |
| severalKeysAreOneVoice | unchanged | |
| anOwnerCountsOnce **S** | unchanged | stuck: route 9 (`tBacked_iff`, `weightOf` counts a person once), F's prover |
| aRevokedKeyStopsWorkingWithinTheDoorsLag | changed: `signaturesAreOnAt` | D1/D2. Weak before at the base before its first owner act: she revokes key 11 at deploy, and her seat signed with it is refused. Run 4's `signaturesOn` was false there (Lean: `F5`). D8 (distances in the policy): words stand, said for every value |
| theBasesRecordIsItsLinesPolicy | unchanged | already of `ReachedBase`, which now starts at the empty base (`[policyOf {line := .base}]`). Law 56's sixth-pass words add no clause. Worked by hand |
| everyKindSitsWhereTheTableSays | changed: "started only in the base" is `l.state.line = .base` (was `inBase … started`) | D1/D2, law 23. Run 4's text is **false** on the frozen core at the base's first act: her first key in her record is taken, and `inBase` with the line not said is false there (Lean: `F5`). D8: the pace and the distances are in `Kind.inThePolicy` (frozen), so the words stand |
| noRightReachesThePolicyOrAPersonsRecord **S** | unchanged | stuck: route 11, F's prover |
| onlyAPersonAddsAKeyForHerself | unchanged | law 56, "(the base's first owner's at deploy)": the deploy's first key is a key she has "never held", so the statement already covers it |
| onlyAPersonSaysWhoseAgentIsHers | unchanged | |
| anAgentIsOnePersonsAgent | unchanged | |
| aLendToAnAgentNotHersNeedsTheRightToGive | unchanged | law 24 (sixth pass): the source is one she holds (`holder = sender`). The map's D6 refuses a lend from a give to everyone |
| theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay | **new** | D1 ("a new statement"); laws 16, 23, 31, 56. An act taken with the deploy's outcome must meet three conditions. It is at the base. The base's line has never started a sign-in way. And either no key is started yet and the act is its sender's first key, or its sender holds the first key the base started |

Rule 4: every statement is said of reached states and `Table.v5` (`nextActAt`), with two
exceptions, as before. `anOwnerCountsOnce`'s first half is said of every weighted family (law 17,
"weight belongs to the owner", is a property of the count). `noRightReachesThePolicyOrAPersonsRecord`'s first half is said of every
item (law 56, "law 28 does not reach them", is said of the kinds).
Rule 6: F has none of the 10. Its three stuck statements are above, each with the map's route. No pending mark was left
to drop (the two in the comments were dropped by run 4).

## The pairs (`LawsPairs/F_Identity.lean`, namespace `F5`, from `Whole.empty` and `ReachedExamples.firstActs`)

For each changed statement and the new one: a taken history and a refused one, and a `#guard`
that its hypotheses hold together at a reached line (`nb`: the act as `nextActAt` stamps it).
The new statement: the four first acts are taken with the deploy's outcome. Refused: person 4's
first key after person 1's, her key 12 at deploy once way 7 is added, and a lane made at deploy.
The twins of these are taken. That the lock stays shut once the way has ended is
`Edition4Pairs.roadB4Red`. The F4 pairs (run 4, beside a written deploy) are kept and pass.

## What the core still needs

No new line. Assumed, not checked: `State.firstOwner` reads the holder of the base's
first item when that item is a key, while the law and the new statement read the holder of
the first key. These agree if the first item a reached base takes is always a key. Worked by hand: before way 7
only the deploy's outcome passes the sign-in test, and with no first owner it passes only a
first key. Not checked: a stored reaction's act at the empty base (`caused` asks no held cause).
For provers: the Ed3 F proofs (and the older `Proofs/Laws/F_Identity_Proofs*`) were written for run 4's texts of the four
changed statements. LawsCheck must add `theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay`.
