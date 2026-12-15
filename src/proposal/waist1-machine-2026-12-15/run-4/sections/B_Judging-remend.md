# B_Judging: stage 3, mend again

Judge: `timeout 900 lake build Machine.Laws.B_Judging Machine.LawsPairs.B_Judging`
from `proofs/`: first run, a parse error in a new pair (a `fun` on a broken line);
second run "Build completed successfully (19 jobs)". No proofs.

| Break | Taken as | Row |
|---|---|---|
| aTakenWriteIsWithinTheLimitInForce (weak, checked in Lean) | mended | `countedTo`'s `.agent n` arm: an agent the policy keeps for nobody is counted to the agent itself, not to the root of a lend it uses (law 43: "for an agent she is the person whose agent it is (law 60), not the person at the root of a lend it uses"); runs and stored reactions keep the root of their lend. The statement's words are otherwise kept. |
| aVerdictReadsHerStandingOnlyFromTheIdsItNames (core, checked in Lean) | kept as the law's, and marked | Words kept; its comment says "False on the frozen core (breaker, checked in Lean)" with the history `hStand` (and `giveSee` before the end) of `proofs/.lake/scratch/B_Judging/r4break.lean`, so its prover proves `_false` and writes the next edition's line. |

Pairs (`LawsPairs/B_Judging.lean`):
- B4, new: the breaker's history `hLim` (limit 1 on part 5, person 1's lend to
  agent ⟨4, 9⟩ kept for nobody): the agent's row is a next act, taken; the
  statement's `countedTo` gives `.agent ⟨4, 9⟩`, equal to the core's `actRoot`;
  its held count + 1 ≤ 1 (the breaker's 1 + 1 > 1 is gone); its second row is
  refused `.limit` (`vs = [T, T, T, T, R .limit]`).
- Older `.v3` guards changed to the mend: agent 9 on D's lend counts to itself
  (was asserted `.person 4`); agent 10 on the chain counts to itself, and a
  stored reaction (`.reaction 1`, holding lend 303 in place of agent 10) on the
  same chain counts to D, so `rootOfLend`'s chain is still checked.

What shows it: the build output above (the `#guard`s are evaluated in it).
`Line.countedTo` (LawsDefs, used by H and Edition2Pairs) is another definition,
untouched. No line written to `next-edition.md` (not a file of this brief; the
prover of the marked statement writes it; the breaker's proposed line is in
`B_Judging-break.md`).

For the arbiter: none.
