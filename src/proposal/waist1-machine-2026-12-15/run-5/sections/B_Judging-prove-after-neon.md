# B_Judging, prove after neon (run 5, stage 4)

Frozen core `28c5f962`. File: `proofs/Machine/Proofs/Ed4/B_Judging_Proofs3.lean`
(namespace `Machine.Proofs.Ed4.B_Judging3`).

- Proved false: `anActComesThroughALiveSignInWay_false`, at a reached lane
  (F's deploy history: reaction 3's row with `deploy := true` taken at lane 5);
  cause already on next-edition ("prove F tier 1"), no line added. Kernel
  `decide`, fast.
- Proved false: `aTakenWriteIsWithinTheLimitInForce_false`, at a reached lane
  (B5N's `hSetup`, `rxWriteP4First`; `ReachedLane` and the counts by kernel
  `decide`, under a second). Cause new to this statement: neon's Bug2,
  `actRoot` across parts; one line appended to `next-edition.md` ("after neon B").
- Not closed: `aGlobalRuleLooksOnlyAtTheAct`. Clauses 1 and 2 are the old
  proof (it built for them); clause 3 needs the judge carried from `b` to
  `b.map (globalRules := rs)` for an act that starts no row: `siOf` and
  `rootsOf` unchanged, `polOf` unchanged but for `globalRules` (`BaseRecord.at`
  of a mapped list, `atDeploy` keeps it), and `refuserW` reading the rules only
  in its row branch. Not tried in the budget.
- Not closed: `aVerdictReadsHerStandingOnlyFromTheIdsItNames` (not begun; may
  be false by D6's `maySee`).

Taken out: `aGlobalRuleLooksOnlyAtTheAct` from `B_Judging_Proofs.lean`;
`anActComesThroughALiveSignInWay` from `B_Judging_Proofs2.lean` (block
comments, marked). Neither proved false only at an unreached state.
Steps that died by evaluation: none.
