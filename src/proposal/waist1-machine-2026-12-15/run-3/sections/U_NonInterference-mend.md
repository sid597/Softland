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
