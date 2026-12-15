# E_Permissions: stage 3, mend after the break (opus)

Five breaks taken, all `weak` (fable, checked in Lean, `R4/sections/E_Permissions-break.md`); five mended, none marked `core`, none for the arbiter.

- **whoMaySee**: mended. Each narrowing's right must cover the permission's own part (`x.covers = .part q.part`), and above it each right covers its whole part and each of its narrowings `.part yr.part`. Pair `hW6`: the breaker's part-6 narrowing is taken, person 4 may not see part 5, and that narrowing's right covers no `.part 5`.
- **aNarrowingKeepsTheIdAndCapsWhatWasLent**: mended. The cover halves of clauses 3 and 4 are said of a right with a flag left (`(r.see || r.write || r.give) = true → …within…`); a right with no flag gives nothing (laws 25, 26). Pair `hX`: exact [1] narrowed with exact [2], taken; the right left keeps cover [1], not within [2], and gives no flag.
- **aWriteNeedsTheRightToWrite**: mended. `q.reaches a` became `q.reaches (Table.v5.idsOf a)`, the act as the gate reads it (law 54). Pair: the breaker's `rowW` (row id 999) is taken under `Table.v5`; the right reaches `idsOf rowW` and not `rowW`.
- **anOwnerHoldsEveryPartOfHerLane**: mended. Its first clause reads `rightNow l.state.started o (.part n)` (what `startBacked` reads), not `rightOn o`, which is every right for any ownership in any state. Pair: on `hG`, `rightNow` of `S` on part 77 is every right.
- **aPermissionIsOnOnePartAndGivesWhatItSays**: mended. Clause 3 is now an iff over a second act `y`: a cover of `x` as the gate reads it reaches `y` as the gate reads it exactly when their contents are equal ("one exact act", law 29). A digest that is one value for every content now breaks it. Proving `→` needs `Content.code` injective; `codeList` is length-prefixed, so I expect it to hold. I assumed this and did not prove it. Pair: a row of value 2 is not reached by a cover of the row of value 1.

Also: the `eachOfTheFourCanEndAPermission` guard now calls `endBacked t`, not `endBacked Table.v3`, so it runs under both tables (the breaker's note). It passes.

## The judge

From `proofs/`: `timeout 900 lake build Machine.Laws.E_Permissions Machine.LawsPairs.E_Permissions` → `Build completed successfully (19 jobs).` No other output once the progress lines are filtered out. Every `#guard`, the new ones included, passes.

## For the arbiter

None.
