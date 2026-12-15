# T_NonEscalation + U_NonInterference: after neon (run 4, stage 4)

Neon's breaks in these sections (`R4/check-neon-3.md`): 9, 19, 20, all "the
statement is weak", all checked in Lean (`proofs/.lake/scratch/neon-3/Break_G_H_I_J_T_U.lean`,
EXIT 0 in the runner's run). None is on the cause map, in `next-edition.md`,
or LawsCheck's falsity: the settled falsities of these statements (next-edition
lines 22, 23, 29, 30) are part 1 of T and C12's receipt in U, not these.

## After neon

- Break 9, `T_NonEscalation.nonEscalation`: **3, the statement is weak.**
  (a) `lendsHerMakerRight` read her own agent from the agent's id
  (`n.person == p`); law 60: "Until it is kept for an agent, a lend to that
  agent is a lend to someone else's agent". (b) Part 4 asked the right to give
  only of a start to a person (`st.holder.isPerson = true → …`); law 24 lets
  only "one's own agent or run" go without it, so a lend to a stored reaction,
  to someone else's agent or to an agent the base keeps for nobody needs it.
  Mend: a new `toHerOwnAgent b s a st` (sender a person `p`, holder an agent
  `n`, `(n, p)` in `(policyFor b s a).agents`); `lendsHerMakerRight` takes `b`
  and reads it; part 4's clause is now
  `st.holder ≠ a.sender.who → toHerOwnAgent b l.state a st = false → q.give = true`.
  Pairs: `LawsPairs.T5` `hTn` (`[.base giveMaker]`, no `hers`): `aTn` refused
  `.backed`, agents `[]`, `makerOk` false; `LawsPairs.T4` `hGv true/false ++ [toR7]`
  (person 4 lends see+write of part 5 to `.reaction 7`): with give taken and
  `passOk` true, without give refused `.backed` and `passOk` false.
- Breaks 19 and 20, `U_NonInterference.nonInterference` and
  `nonInterferenceForNamesNotHidden`: **3, the statement is weak.**
  `State.rightHiddenUnder` took any holder of an id above as "a lender above
  it", ended or not, so a permission under a lender who has ended was never
  hidden from her. Law 28 ("a lender above it … The same four can see it") with
  law 25 ("falls when a lender ends"), as C11 reads it. Mend: the ancestor test
  is now `(find s.started j).any (fun x => x.holder == who) && stands s.started s.ended j`.
  Both statements change through this one definition; their own text is
  unchanged. Pair: `LawsPairs.U4` `dlWith` / `dlWithout` (neon's `hU1`/`hU2`
  at lane 5 of `tD`: 1 gives 2, 2 lends to 4, 4 to 5, [5 lends see to 6], 1
  ends 2's lend to 4): all taken, the lend 5→6 hidden from 4, the lines
  differ only in hidden for 4, same `sent`, same `rightsSeenBy 4`; and before
  the end (`dlUpTo45 ++ [dl56]` vs `dlUpTo45`) not alike for 4 and her reads
  differ.

Worked-by-hand breaks: none in these sections.

## The settled falsities

Unchanged. `T_NonEscalation2.nonEscalation_false` uses part 1 only; the mend
touches part 4. `U_NonInterference.nonInterference_false` and `…ForNamesNotHidden_false`
compare two lines with equal states (the refused row starts nothing), so the
wider hiding leaves the hypothesis true; its `decide +kernel` re-ran.
`lake build Machine.Proofs.Ed3.T_NonEscalation_Proofs2 Machine.Proofs.Ed3.U_NonInterference_Proofs`:
"Build completed successfully (27 jobs)". LawsCheck's three entries stand.

## Judge

`timeout 900 lake build Machine.Laws.T_NonEscalation Machine.LawsPairs.T_NonEscalation Machine.Laws.U_NonInterference Machine.LawsPairs.U_NonInterference`:
"Build completed successfully (23 jobs)". The guards run: a scratch file
(`proofs/.lake/scratch/T_NonEscalation+U_NonInterference/after-neon-check.lean`)
with `#guard false` beside the three new checks fails only on `#guard false`.

## For the prover

- Changed text: `T_NonEscalation.nonEscalation` (part 4: the give clause and
  `lendsHerMakerRight b …`), new def `toHerOwnAgent`, `lendsHerMakerRight`
  (signature now `b s a st`); `State.rightHiddenUnder` (U), and through it
  `nonInterference` and `nonInterferenceForNamesNotHidden`.
- To prove false: none new (all three already false in LawsCheck, unchanged).
- Seen, not taken (assumed, not checked): the core's maker lend also accepts a
  source `.lent` with payload `.body .none` (`Core.lean`, `.lend`, `.body .none`
  branch), while `lendsHerMakerRight` asks a `.maker` source; whether a person
  can stand on such a lend is not checked.

## For the arbiter

Nothing: neon is right on all three.

## Recorded (rule 7)

Neon's checked breaks here: 3. Settled 0, core wrong 0, weak 3, neon wrong 0.
