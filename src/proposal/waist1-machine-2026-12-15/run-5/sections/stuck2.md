# Stage 3, the stuck tier, tier 2 (opus, max, on Sid's word, not fable), on `Frozen: 28c5f962`

Only: aStoredRuleCanOnlyRefuse, anOwnerActIsJudgedByTheStateItLeaves, aWellMadeStateStaysWellMade,
aRemovalBySilenceIsTaken (the four tier 1 left; `R5/sections/stuck.md`).

**Times (change 5).** Start `Wed Dec 16 08:08:25 PM IST 2026`; last check `08:16:12 PM IST`. Neon's: not read.

**Judge.** From `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.Stuck_Proofs2`: exit 0, no error
(warnings come only from upstream modules). `lake env lean .lake/scratch/stuck5/Axioms2.lean`:
`ownerSlot_reached` and `ownerAct_refusal_none` use only `propext`, `Classical.choice`, `Quot.sound`.
`grep -nE "sorry|native_decide|^axiom"` on the file: only the header's sentence (line 12).
`git diff --stat 28c5f962` on the six frozen files: empty. Tier 1's file imported, not changed.

File: `proofs/Machine/Proofs/Ed4/Stuck_Proofs2.lean`, namespace `Machine.Proofs.Ed4.Stuck2`.

## Proved: 0 of 4. Proved toward rows 3, 4 and 5 (contract: yes for both)

- `ownerSlot_reached`: every owner state of a reached state of `Table.v5` sits on `.fixed` in slot `(0, 0)`.
  By `reached_of_step`: `placed` (owner states sit on the fixed path), `namingOk` (`.must`: the first seat's
  `birth` asks slot `(0, 0)`), `namesOk` (a replacing one takes the slot of the one it replaces). Contract:
  `judge_taken_backed`, `judge_taken_live`, `Backed_placed`, `Backed_starts`, `startBacked_iff`,
  `liveWith_iff`, `mem_take_started`, `Line.step_state`. It is what rows 3 and 5 need for `namesOk` of the
  owner-state start and `stands` of the id `x`, and part of row 4's `oneOwnerSlot`.
- `ownerAct_refusal_none`: for an owner act as law 17 says it, on the fixed path, within the ceiling, whose
  state meets laws 17 and 18, with the statement's owner hypothesis, in a lane not closed: `refusal … = none`.
  Contract: `refuser_none_iff`, `codeObjects` … `ruleObjects`. One hypothesis beyond the statement's:
  `hbase : openFor Table.v5 l.state = .base → inBase Table.v5 l.state.started = true` (below).
- Lemmas the contract lacks, names it could take: `mem_idsOf_v5`, `length_madeStarts`, `idsOf_v5`,
  `placed_ownerState`, `judgingPoint_v5_v3` (`policyFor` reads the judge's point, by `rfl`),
  `ownerAct_starts_kinds`, `oncePerSlot_ownerAct`, `ownership_ok`.

**Settled (tier 1's "not checked"), checked in Lean** (the rule and limit cases of `ownerAct_refusal_none`): no
global rule or limit refuses such an owner act: `ruleObjects` needs a `.row` start, `anOwnerActAsSaid` allows
only owner-state and ownership starts, and `limitObjects` needs a part. Rows 3 and 5 are not false that way.

## Left, each with what it needs (none for memory or time)

- **anOwnerActIsJudgedByTheStateItLeaves** (second half). (1) For `hbase`: the statement asks for the key where
  `inBase Table.v5 l.state.started` (line not said), and the judge asks for it where `openFor … = .base`. The two
  differ only if a reached base holds a `.lane` item. It needs the invariant "a reached base holds no lane item".
  Worked by hand, not checked: `makes` is false where the line is `.base`. If it fails, the statement is false there.
  (2) `refusedLive = false`: the made ids differ (`distinct ((madeStarts x n l).map (·.id))`). The ends are live
  (`inv_reached`'s shapes: an ownership has no slot, so `chainLive`). `x` stands and is named (`ownerSlot_reached`,
  `find_of_mem`, `isLatest` of the last owner state). And `tBacked` by `tBacked_iff`, which reads
  `os.family.wins (os.personsOf srcs)` where the statement gives `wins (votersOf a started)`. These lists differ
  in order and in duplicates (two voices of one seat). So it needs a lemma that `wins` reads its list by
  membership (row 9's "`weightOf` counts a person once"). Not checked: without that lemma the statement may be
  false. (3) `Backed`'s ten conjuncts: `starterOk_winning` (the same `tBacked`), `starterOk_ownerAct`
  (`seatsAccount` plus (2)'s distinct made ids), `endBacked` by `.ownerAct` (`seatsAccount`: an ended id is no
  seat of `os'`), `placed` (`ownershipsSitOnTheFixedPath_v5`), and the sign-in way and `mustSign` from
  `votedAsSaid` through `judgingPoint_v5_v3` (`toSignIns` keeps `ways` and `keys`).
- **aRemovalBySilenceIsTaken**: as row 3's (1) to (3), with `bySilence` in place of `wins`. It also needs a lemma
  `removesBySilence … → bySilence … = true`, and level 0 for a closed lane (`levelAt_of_levelZero` through
  `restsOnSilence`; `closedTakesSilence` is on in v5). The close case of `ownerAct_refusal_none` then takes
  `level = 0` in place of `openOf ≠ .closed`. And `os'.meetsLaws17And18` from `os`'s, with T' = min(T, weight left).
- **aWellMadeStateStaysWellMade**: `inv_reached` (tier 1) gives shapes, distinct ids, ended ids started and
  `ownersAsSaid`. `ownerSlot_reached` gives each owner state's place and slot (`oneOwnerSlot`'s core). Left:
  `State.sound`'s clause that a hanging item's src is found, `hangsOnEarlier s.started []` (road:
  `Ed3/Invariants.lean` `sound_take`), and distinct seat persons (`taken_lawful` with `perPerson`).
- **aStoredRuleCanOnlyRefuse**: not begun here. It needs what tier 1 named:
  `whatHangsHangsOnAnEarlierSource Table.v5`, `ancestors _ false` bounded, and the congruence of `judge`
  over `started ++ [it]`.

## Recorded

Rule 5: 2 lemmas proved through the contract, listed above. Change 6: nothing died by evaluation; the
`#eval`s in `.lake/scratch/stuck5/Probe2.lean` read only the table's entries and flags. Rule 2: no
line in `next-edition.md`, since nothing was proved false. Rule 11: files written with Write and Edit only.
Budget: about 8 of 30 minutes, and all 35 of 35 tool rounds (the limit that bound).
