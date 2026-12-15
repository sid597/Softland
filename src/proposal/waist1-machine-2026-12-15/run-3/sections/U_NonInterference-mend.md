# U_NonInterference: stage 2 mend

Against the frozen core `d7a609cc`. Judge: `lake build Machine.Laws.U_NonInterference
Machine.LawsPairs.U_NonInterference`, clean (15 jobs). No proofs. One statement, name kept.

## `nonInterference`: mended

| neon's point (R2/check-neon.md:291-297) / fault | row |
|---|---|
| FALSE: standing on her own row probes others' writes into her cell (F010) | closed by the core (law 59: a row is never stood on); the pair `probe` is `R .live` in both histories |
| `State.hides` keeps the lender's count bug: a borrower's rows are not hidden from the lender (F011, F070) | mended: new `State.hiddenFrom` reads the item's `root` (the record's count, laws 40, 43, Q12), not the root of the right a row came from; `Line.differOnlyInHiddenFor` and `State.namesNothingHiddenFrom` are built on it and the statement uses them. Pair `hLend`/`hLend₂`: E writes on D's lend; the new hypothesis holds where `Line.alikeFor` fails; D's verdicts are the same in both, and E is held at E's count, not D's |
| `a.cause = none` leaves out law 45 | mended: hypothesis dropped; any act of hers, with a cause or not. Pair: `probeCause` gets `.judged (R .backed)` in both. A stored reaction's act is not hers; law 45's own statements carry it |
| omits `.rule`/`.limit` | neon wrong: a limit and an act-only rule are hers to learn (law 36, `hersToLearn` in the conclusion); a rule that reads the part refuses a blind writer whatever the part holds (pair kept) |
| omits `.given`/`.lent`/`.release` in blind parts | unchanged, said in the docstring: the hypothesis keeps others' rights the same (a weaker statement, true to what is claimed). Hiding them needs a law on which rights above and beside hers may differ |
| hypothesis assumes her receipts equal | neon wrong: her receipts carry the point she was judged at, the one thing laws 36, 40 let through (pairs `hDark`/`hDark₃`); assuming them is naming that leak, and the rows and rights she reads are still concluded |
| law 46 bytes, `World.read` not mentioned | neon wrong: holds on bytes not hers are in the hiding; reading bytes is `readingBytesNeedsSee` and its siblings |
| `s.wellMade` required | unchanged: every statement from a state needs it |

Pending, kept: **P18** (the ids her act names; the core's ids are plain numbers, so
`namesNothingHiddenFrom` stays a hypothesis) and **section L** "finer counts".

## New definitions (in `Laws/U_NonInterference.lean`, in namespace `Machine`)

`State.hiddenFrom`, `State.namesNothingHiddenFrom`, `Line.differOnlyInHiddenFor`.
`State.hides`, `State.namesNothingHidden`, `Line.alikeFor` in `LawsDefs.lean` are untouched
and no longer used by the statement.

## What the core still needs (next edition)

- `LawsDefs.State.hides` should read `it.root` as `hiddenFrom` does; then the three new
  definitions fold back into it.
- Ids that are not plain numbers (P18): until then an act that names a hidden id can learn
  whether it is started, so the statement keeps the hypothesis.

## After the break (U_NonInterference-break.md)

- B1 and B2 (checked in Lean): mended in the statement. `nonInterference` now says what laws 36 and 39 ask: any act of hers, with no hypothesis on the ids it names. It is **false on the frozen core** and says so in its docstring. The pairs `clash` (B1: taken / `R .live`) and `blindReplaces` (B2: `R .live` / `R .backed`) are its counterexamples. The core change for the next edition: an item's id is its sender's own, as an act's id is (law 54), and a blind `:replaces` is refused in one name whatever the part holds.
- New statement `nonInterferenceForNamesNotHidden`: the old form, with the names hypothesis. It is what the core keeps, pending P18. Its pairs are the existing ones.
- N1 and N2: not breaks. I agree with them, and the docstring already says them.
- For the runner, outside my files: `LawsCheck.lean:66-68` gives `nonInterference` the old reason, "stands on her own row". It should now read "an id is a plain number (B1) and a blind `:replaces` is refused in two names (B2)". `EZFalse.nonInterference_false` was proved against the run-2 statement and needs a new proof from `clash`. `nonInterferenceForNamesNotHidden` is the 100th statement in its count.

## After neon (check-neon-2, section 3 rows 78-79)

- Break 1, B1 and B2: **1, already settled** (`nonInterference_false`, from `clash`).
- Break 2, an agent kept for nobody writes on a blind lender's lend: **2, a new falsity on the frozen core** (laws 43, 60) for both statements. It was out of reach because the hiding followed the core's count. Both statements now stand on the laws' hiding: `Line.differOnlyInHiddenUnder (base.flatMap (·.agents))`. A row is hers if she or an agent the base keeps as hers sent it, and a reaction's row if its lend's root is her. Receipts are compared by law 40 (`Line.receiptsHersUnder`, by sender), and the core's `seenBy` is concluded. Pair `uRunRow`: alike by the laws, D's row taken / `R .limit`, her `seenBy` differs. Docstrings mark it; one line in `next-edition.md`. The old `differOnlyInHiddenFor` stays defined, unused by the statements.
- Break 3: **4, neon wrong**, the run-2 points answered above. Rules, limits and act-only rules are hers to learn or refuse her whatever the part holds. Others' rights are kept the same, and the docstring says so. Reactions are not acts of hers. Bytes are law 46's own statements. The receipts point no longer holds: the hypothesis compares law-40 receipts, and `seenBy` is concluded.
- Changed for the prover: `nonInterference`, `nonInterferenceForNamesNotHidden` (both hypotheses now read `differOnlyInHiddenUnder` / `namesNothingHiddenUnder`; the two `_false` proofs must be redone; `uRunRow` is a witness for both).
- Arbiter-1 ruling 9 (laws 25, 28), applied to both statements, names kept. I had held that others' rights needed a new law; laws 25 and 28 already say which rights are hidden. `State.hiddenUnder` now also hides `State.rightHiddenUnder`: a right given, lent or released, in any part, where she is none of law 28's four and no right of hers is lent from it. Pairs: A's give to B in part 5 is hidden from D and the histories are alike, with the same reads and the same answer for `dBlind 1`. Not hidden from her: her own right, the one she lent, and a right above a lend to her (`uGiveBG`/`uLendBD`); the last is hidden from person 5. Every earlier pair still holds, including `uRunRow`, so both `_false` proofs have to be redone against the new hiding.
