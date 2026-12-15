# Section A (the record, laws 1-4): the statements mended

Frozen core `d7a609cc`. Judge: `lake build Machine.Laws.A_Record Machine.LawsPairs.A_Record`, clean, every `#guard` passing.
Names unchanged; the shapes of six changed, so `Proofs/Laws/ADRecord.lean`, `ADClock.lean`, `ADPersons.lean` and `LawsCheck.lean` must be proved again against them (stage 3).

| statement | row |
|---|---|
| `everyJudgedActIsKept` (2, 54) | **mended.** Three conjuncts now. (1) A judged act is appended, with its root counted through the base's agents at the judging point. The old statement used `actRoot` with no agents, which is false on edition 2 wherever law 60 maps an agent. (2) "By the state before it": with no ids kept, or with a new, own id and a true cause, the answer is `judged (judge t base l.state a)`. This closes neon's "vacuous if answer is always `.used`". (3) "Once": under `idsOnce`, a held id leaves the line as it was. Pairs: v3's answer equals the gate on the state; a held id is not judged twice (same act or `aRow'`); twin: `.page` judges the repeat. |
| `theStateIsAFoldOfTheTakenActs` (1, 2, 4) | **mended.** The fold now passes `j.root`; without it the fold is false where an agent's root comes from the base. Neon is right that it trusted the kept verdicts, so a second conjunct says: running the gate again over the record's acts gives the same line. Pairs: three histories (with repeats and an act under another's id) give their line back; twin: the taken acts alone do not. Not claimed for the base's own line: there an answered repeat still adds a base point when `pointsOnChange` is off. |
| `aTakenActWritesOnlyAtItsOnePlace` (7, 57) | **mended**, **pending kept** (law 57 at step 0, L27). Added: for `v3`/`page`, `ended = s.ended ++ a.ends`, and everything it ends sits at the act's place (neon's `sits := .anywhere` table is out of the claim). For every table, a refused act changes nothing, its clocks included. Neon's ".policy/.person against law 57" is L22's question (still open), so it is left with that mark. Pairs: `endG` taken on part 5 ends only part-5 items; a refused act gives back `lane3`. |
| `anActIsJudgedAtTheLaterOfItsStampAndItsPlace` (7) | **mended**, **pending L22** kept. It was `rfl`. Now it also says that `judge` reads the stamp only through the judging point: another stamp with the same point gets the same verdict on any base. The edition is covered because the point is compared whole. The base's own position is not claimed (it belongs to `baseStep`; see below). Pair: `aRow` stamped 0 or 1 at point 1 gets one verdict; v3 has `signInAtJudging`. |
| `aVerdictReadsTheBaseAtItsJudgingPoint` (3, 7, 30, 32) | unchanged (neon: holds up). |
| `aVerdictReadsOnlyThePersonsItNames` (3) | **mended: it was false on edition 2** (the runner's question). An act on a part reads the base's record of agents: D's lend to agent 9 is taken where the base says 9 is hers and refused where it says C's, with `sameFor []` holding (pair, the same case as `Edition2Pairs.f014RedOwn`). `draftStanding` also reads the sender's rights to make lanes on any place. Two hypotheses added: the two policies hold the same `agents`, and the same `makers` held by the sender. Neon's "order-sensitive lists" only makes the hypothesis stricter; left. |
| `aSecondRunGivesTheSameTables` (3, 4, 5) | **mended (F031, neon's falsification).** New hypothesis `(w.lanes.map (·.1)).Nodup`: each lane has its own number. Pair: `w0`'s numbers are distinct. |
| `aResendChangesNothing` (4, 42, 54) | **mended**, **pending L25** kept (a refused act uses up its id; still unanswered, K023/K194). It now covers any `a'` under the same id that is its sender's own: a fresh door stamp or other content. The line is unchanged, and the answer is `.again` with the kept verdict when the sent part matches, `.used` otherwise. Pairs: `dRow` stamped anew is answered `.again (R .backed)`; `aRow'` gets `.used`; neither changes the line. |

No new law falls to A.

## What the core still needs (next edition)

- `Policy.sameFor` (`LawsDefs.lean`) leaves out `agents`, though edition 2 reads it in `judge` (in `Backed` through `si.agents`, and in the count through `viewOf … pol.agents`). Law 3's list does not name the base's record of agents (law 60) either. The mend puts it in the statement; it belongs in `sameFor` and in law 3's words. That last part is Sid's call.
- Law 7's "the base judges its own acts at its own position" has no statement in A. `baseStep` rewrites the stamp when `baseAtOwnPosition` is set.
- `everyJudgedActIsKept`, conjunct (2), assumes `causeOk`. A person's act with a cause is refused in the code's name, whatever the line holds. That is the core's rule (L26), not law 2's.

## After the break (`A_Record-break.md`: 2 broken, both checked in Lean)

- `aTakenActWritesOnlyAtItsOnePlace`, **false on the core: mended**. The `{ st with place, stamp }` shape left out `root`, `giver`, `givenFrom` and `lentFrom`, which `State.take` writes. Now: `∃ items`, the started list is `s.started ++ items`, `items.map (·.toStartOf) = a.starts`, and every item sits at `a.place` with the judging point as its stamp. This is the breaker's shape. Pairs: the starts of `aRow` and `g1` come back whole, and `aRow`'s item is counted to person 1.
- `everyJudgedActIsKept`, **too weak: mended**. Fourth conjunct, the breaker's own: with no ids kept, an id that is not its sender's own, or an id the line does not hold, the act gets `∃ v, answer = .judged v`, so it is kept. The verdict (`.refused .code`) stays the core's rule (L26). Pair: `dAsA` is judged `R .code` and kept.
- No disagreement. Notes 1-3 are by hand, not breaks, and are left: `s.sound` as a hypothesis is the prover's call; a lane number the store does not hold falls outside `aSecondRunGivesTheSameTables`, so a lane before its making act must be an empty line in `w.lanes`.
- Judge clean after the mend.
