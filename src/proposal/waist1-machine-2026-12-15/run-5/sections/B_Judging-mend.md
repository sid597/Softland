# B_Judging, stage 3 mend (run 5, on `Frozen: 28c5f962`)

Judge: `timeout 900 lake build Machine.Laws.B_Judging Machine.LawsPairs.B_Judging`
from `proofs/`: "Build completed successfully (19 jobs)" (third run; the first
two failed on a parse error and one guard of the new pairs, both in the pairs).
Every `#guard` of the file passes, run 4's included. No proof, no `sorry`.

## The statements (11)

| Statement | Verdict | How, and why |
|---|---|---|
| theBaseJudgesAnActByItsNewestPolicy | changed | `atBasePoint b.length` -> `b.length - 1`; cause D10 (law 5: "stamps only a base point that exists") |
| anActComesThroughALiveSignInWay | changed | first conjunct gains the deploy's outcome: not deploy and the way in the base's ways at the judging point; or deploy, `line = .base`, no `signInWay` ever started, sender = `State.firstOwner`, or the empty base and the act is her first key; sixth pass law 23 (3rd B), D1 |
| aTakenRowMeetsEveryRule | unchanged | law 39's change (`:based-on` pairs, "points inside the part" dropped) touches no word of it; `rowsFor a` is already D15's |
| aTakenWriteIsWithinTheLimitInForce (S) | changed | `writesCountedTo` counts only what stands (a row while live in its cell), and the act adds its counted starts (`Kind.counted`), not `a.starts.length`; cause D11 (law 51, "no lifetime total"; law 19). Run 4's form is false on edition 4 by J's history (two gives ended, a third under a limit of 2). Pending mark "an ended write still counts" dropped, law 51 named |
| aGlobalRuleLooksOnlyAtTheAct | changed | `inBase Table.v5 l.state.started` -> `l.state.line = .base`; cause D2 (the line says which it is; `inBase` with no line read edition 3's way) |
| anIdIsMadeForItsLane | changed | said of the line's number: a taken picked id carries `Code.baseLane` at the base and `m` at lane `m`; the map's D2 ("can then say 'this lane'"); the judged `j` and run 4's form dropped (they follow) |
| anIdComesFromItsSenderAndItsCause | unchanged | laws 42, 54 did not move; D2 adds a refusal before the judge, not a taken case |
| nobodyElseUsesHerIds | unchanged | `Line.answer` still reads the held id first (D2's lane test comes after) |
| aBasePointCountsTheActsThatChangeThePolicy | unchanged | `baseStep`'s point rule (law 7) did not move; D10 moves the stamp only |
| anActStandsOnlyOnRightsSheHolds | unchanged | clauses 3-5 read `seesItem` (every right); D13's `namesSee` refuses more, so it stays true but says less than law 59 there; its comment's next-edition pointer is now closed by D13. A breaker may tighten it (a statement's, not the core's) |
| aVerdictReadsHerStandingOnlyFromTheIdsItNames (F) | changed | one hypothesis added: an added ownership only for an act not on the fixed path. Why: the map gives K338 to D13 ("stands"), and D13 closes run 4's history (try file, checked in Lean); but the try found a second break, checked in Lean: an unseated ownership of hers makes an owner act `.refused .backed` by law 17's `seatsAccount`, at a state no reached line holds. That is the statement's, not the core's |

Rule 4: none is said of every state. `theBaseJudgesAnActByItsNewestPolicy`
and `aBasePointCountsTheActsThatChangeThePolicy` are said of `ReachedBase`;
part (3) of `anIdComesFromItsSenderAndItsCause` of every act (it reads the
gate alone, as before). All are of `Table.v5`; the next act is `nextActAt`.

## False and stuck (rule 6)

- aVerdictReadsHerStandingOnlyFromTheIdsItNames, F, K338: the map's D13, "the
  statement stands"; run 4's history no longer breaks it. Changed here for
  the try's second break (above); goes to the breaker.
- aTakenWriteIsWithinTheLimitInForce, S: the map's stuck row 1, D10 then
  `judge_taken_refusal` with `limitObjects` and the invariant that each kept
  entry's point existed; B's prover. Its text changed for D11 (above).

## New statements

None.

## Pairs (`LawsPairs/B_Judging.lean`, namespace `Machine.LawsPairs.B5`)

All from `ReachedExamples.firstActs` (the empty base, D1), lane 5 made at
point 4, ids picked at lane 5: D10 stamp (door through way 7 taken, way 8
refused); law 23 (second key signed through way 7 taken, the same with the
deploy's outcome refused; person 4's deploy first key after person 1's
refused; hypotheses at the empty base with `firstKey1`); D11 (two gives
ended then a third taken under limit 2, refused `.limit` without the ends;
`writesCountedTo` 0 and 2); D2 global rule (taken at the base on a voice,
refused at lane 5; hypotheses); D2 ids (lane 5 / lane 0 / base picked at 5);
K338 (an unnamed give of every right to person 4 does not take her row;
person 1's row stays taken beside one more give).

## What the core still needs

Nothing new from this section; no line appended to `next-edition.md`.
