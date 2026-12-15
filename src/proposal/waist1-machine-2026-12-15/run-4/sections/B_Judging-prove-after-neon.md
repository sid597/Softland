# B_Judging, prove after neon (run 4, stage 4)

Given: `anActStandsOnlyOnRightsSheHolds` (five conjuncts, with `namesAsHers`)
and `nobodyElseUsesHerIds` (three conjuncts), as `B_Judging-after-neon.md`
left them. Their tier-1 proofs in `proofs/Machine/Proofs/Ed3/B_Judging_Proofs.lean`
no longer typed, so they were redone in place there (the runner's word: "must
be redone in place"), not in a `_Proofs3` file; nothing else of that file
changed but its header note.

## Proved

- **nobodyElseUsesHerIds** · contract: no (it reads `Line.answer`,
  `Line.step`, `Line.held`, which the contract does not cover; of it only
  `idsOf_id`, `idsOf_sender`). (1) the old proof, now `nobodyElseUsesHerIds_held`;
  (2) `nobodyElseUsesHerIds_gate`: `idOk` false, so `.judged (.refused .code)`,
  and the appended record entry fails `held`'s test (`idsOf_idOk`,
  `List.find?_append`, `Option.or_none`); (3) `nobodyElseUsesHerIds_once`:
  `held a.id` is `some` by `List.find?_isSome`, then `.again` or `.used`.
- **anActStandsOnlyOnRightsSheHolds** · contract: yes (`judge_taken_iff`,
  `judge_refused_live_iff`, `refusedLive_eq_false_iff`, `liveWith_iff`,
  `outsideOf`). Each conjunct closes on one disjunct of the judge's first
  `if`, as the mender's hints said: (1) and (2) on `liveWith`'s stands-on
  test with B6c (`namesAsHers_of`: liveWith's "hers, owner state or voice"
  and B6c's "a voice of another's agrees" give `namesAsHers`); (3) on
  `liveWith`'s ends test and `hiddenIsMissing` (`find_of_contains`); (4) and
  (5) on `namesHers`' source and B6a clauses.

## Proved false / not closed

None. No line added to `next-edition.md`; no statement proved false (rule 4:
0 at an unreached state).

## The judge

From `proofs/`: `timeout 900 lake build Machine.Proofs.Ed3.B_Judging_Proofs`
→ `Build completed successfully (25 jobs).` (warnings only, all in proofs
not touched here). `grep -nE "sorry|native_decide|^axiom"` on the file: only
the header's words. `#print axioms` of both (`proofs/.lake/scratch/B_Judging3/Ax.lean`):
`propext`, `Classical.choice`, `Quot.sound` only. `timeout 1800 lake build
Machine.Proofs.LawsCheck`: first two runs failed in another section's file
(`G_PartsReading_Proofs.lean:462:20`, mended by its own prover at the same
time); once it built, `94 statements of the laws proved, 10 proved false, 17
stuck, of 121` and `Build completed successfully (133 jobs).`
