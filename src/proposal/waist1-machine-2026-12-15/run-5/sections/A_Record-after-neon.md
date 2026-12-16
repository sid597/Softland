# A_Record after neon (run 5, stage 4)

Frozen core `28c5f962`. Neon's report: `R5/check-neon-4.md`, breaks W1 and W2,
both checked in Lean (`proofs/.lake/scratch/neon-4/WeakABEFG.lean`,
namespaces `W1_A_EveryJudged`, `W2_A_Law3Makers`). Neither is on
`R5/cause-map.md`, `R5/next-edition.md` or LawsCheck's list.

## After neon

- `everyJudgedActIsKept` (W1): **3, the statement is weak.** Clause 2 asked
  "judged by the state before it" only where `l.causeOk a = true`; clause 6
  asked a refusal of an untrue cause only of a stored reaction. A person's or
  an agent's act with a cause the record does not hold fell between them, so
  a line that took it unjudged passed. Mended: clause 2 now holds for every
  act the code's own checks let through, `(t.causes = false ∨
  a.sender.who.isReaction = false ∨ l.causeOk a = true)`, which is the
  core's `Line.answer` test read whole (Core.lean 2686). Law 2: "Every act is
  judged once, by the state before it". Pair: `LawsPairs/A_Record.lean`,
  `A5N` (neon's `strangerFakeCause` at lane 5: in the old gap, and the line's
  answer is `judge`'s, `.refused .backed`).
- `aVerdictReadsOnlyThePersonsItNames` (W2): **3, the statement is weak.**
  `Act.readsItsMakers` (frozen `LawsDefs.lean`) reads the rights to make
  lanes of any sender off a part, so an agent's fixed path act in a lane a
  person made had them asked to agree, and a judge refusing it for such a
  right passed. Law 3 names those rights "for a person who signs or is named
  on the fixed path" and, for an agent, only "in a lane it made while the
  lane is a draft (law 55)". Mended in A's file (LawsDefs is frozen): new
  `Act.readsItsMakersByLaw3` (a person: off a part; any other sender: only
  where the lane's first owner state is its own or no lane is made yet), and
  `Policy.sameByLaw3` now has its own body, a copy of `Policy.sameFor` with
  that one test. Pair: `A5N` (bases that differ only in agent ⟨4, 9⟩'s right
  to make lanes agree under the new relation and not the frozen one; the
  core's verdict on `agFixedAct` is the same under both).

Worked by hand: none in A.

## The judge

`timeout 900 lake build Machine.Laws.A_Record Machine.LawsPairs.A_Record`
(run with B, F, G's eight modules): `Build completed successfully (33 jobs)`.
Every new `#guard` passed.

Not built: `Machine/Proofs/Ed4/A_Record_Proofs.lean` proves both statements
in their old words and will need them again (the prover's).

## Recorded (rule 7)

Of neon's checked breaks in A: settled 0, core wrong 0, weak 2, neon wrong 0.

## For the prover

Changed: `everyJudgedActIsKept`, `aVerdictReadsOnlyThePersonsItNames`.
To prove false: none. The second may be false on the core if a verdict
reads an agent's rights to make lanes outside its draft lane; I did not find
one (`judge` is the same on neon's two bases, `A5N`).

## For the arbiter

Nothing.
