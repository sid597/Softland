# S_DualSilence: stage 2 break (statements against the frozen core d7a609cc)

**Statements read: 5. Broken: 0** (0 checked in Lean, 0 by hand). Four
notes follow the table: three checked in Lean, one by hand. None of them is
a break to send back; note 1 is the one a mender or Sid may still want to
act on (words, and one sentence the section does not say).

Judge: `lake env lean` from `proofs/` on
`.lake/scratch/S_DualSilence/enum.lean` (6.8 s) and
`.lake/scratch/S_DualSilence/machine.lean` (0.5 s). Both run clean; their
output is copied below. I read the mend report after forming this view; it
agrees with what I found, and I use one fact from it that I did not check
(`silenceIsThePagesRule` in `Statements.lean`, see note 2).

What was not done: I did not build `Proofs/Laws/EZSilence.lean`. It holds a
theorem for each of the five names (grep); whether it still compiles on
edition 2 is the prover's judge, not mine. My own evidence that the five
are true is the enumeration below, which is a bounded search and not a
proof.

## One row per statement

| statement | too weak | empty | off target | verdict |
|---|---|---|---|---|
| `whoCanBlock` | holds | holds | holds; the words "blocks every change" say more than the machine does (note 1) | holds |
| `theBlockersOfWeightsAreANumber` | holds | holds; `T ≤ w(O)` is true of every lawful state and of every state a removal leaves | holds | holds |
| `theBlockersOfTheBlockersAreTheWinners` | holds | holds | holds | holds |
| `vetoesAreKeptByARemoval` | holds, given the bridge of note 2 | holds | holds, with weights ≥ 1 (note 3) | holds |
| `removingTwoSetsIsRemovingTheirUnion` | holds, given the bridge of note 2 | holds; no hypothesis | holds; "does not depend on the order" is a corollary, not the sentence (note 4) | holds |

How each was tried (checked in Lean, `enum.lean`): every statement
evaluated over

- weighted families: weights 0 to 2 on three owners (27), plus `[]`, one
  owner, a doubled id `[(1,1),(1,2),(2,1)]` and four owners; T from 0 to 8;
- every monotone family over {1,2,3} given by its minimal winning sets
  (256), once with owners [1,2,3] and once with owners [1,2], so that the
  family reads a non-owner;
- B, out and S over the subsets of {1,2,3,4} (4 is a non-owner for most);
  for statement 5, out₁ and out₂ over the subsets of {1,2,3}.

No counterexample. Statements 2 and 3 were tried on the weighted families
only (they are claimed only there).

## Note 1 (checked in Lean, on the machine): a set that blocks does not block its own removal

`whoCanBlock` says "a set of owners blocks every change". On the machine a
blocking set blocks only what is judged against the lane's own family. With
the timer on, the others can remove it by silence without any voice of it.

- Lane 3,1,1,1 with T = 5, timer 10 (the mender's `lane3111`). A (seat 101)
  blocks alone: `W3111.blockers.wins [101] = true`.
- B challenges A. B, C and D (weight 3, below T) give their voices to an
  owner act that ends A's ownership and sets T = 3. At time 10 it is taken;
  at time 9 it is refused (`backed`). No voice of A is in it.
- In the math: `(F.silence B).wins (owners without B) = true` for every
  family tried (the line "the rest wins in silence B").

This is law 21 working as written, so no statement is false. What is
missing is in the words and in what the section says of the dual game:

- `whoCanBlock`'s docstring could say "blocks every change that takes T,
  for as long as one of its owners keeps her clock stopped";
- the section has no sentence for the other half: every blocking set can be
  removed by the rest once it is silent. In Lean:
  `∀ F B, (F.silence B).wins (F.owners.filter (fun o => !B.contains o)) = true`.
  It is true by the definition of `silence`, and it is what the owner tool
  of section L would have to show beside "who could then block every
  change" when the timer is on.

Worked by hand, not checked: law 52's defaults let one owner alone write
settings and limits, set and lift stored rules and end an ordinary
permission. Those changes are not blocked by any set either. "Every change"
in the docstring means every act that takes T.

## Note 2 (checked in Lean): statements 4 and 5 do not pin what silence does

Two mutants of `Family.silence` keep statements 4 and 5 true on every
family tried:

- `silNobody`: removes nobody;
- `silNoLower`: removes them, and never lowers what is needed (the clause
  "with R itself added" is gone, so law 21's "the lower of T and the weight
  of the owners who remain" is broken: owners whose weight is below T can
  never remove anyone).

Statements 1 to 3 do not mention `silence`. So within this section alone,
a core whose silence breaks law 21 in either way passes all five. I do not
mark this a break: statement 4 is one-way by design (a veto is kept), and
the mend report says `silenceIsThePagesRule` (`Statements.lean`) ties
`Family.silence` to law 21's rule. That statement kills both mutants if it
says what the report says. I did not read it (other sections are not mine
to read); the runner or the D breaker should confirm it is still in force
on edition 2.

Also by reading, not by a Lean check: the five statements name only
`Family`, `Family.Monotone`, `Family.weighted`, `Family.blockers`,
`Family.silence`, `weightOf` and `blockersT` (`Core.lean` 55-88,
`LawsDefs.lean` 214). None of these calls the judge, `bySilence` or `run`.
A change to the judge cannot make any of the five false. What ties them to
the machine is the mender's pairs, which are single histories.

## Note 3 (checked in Lean): "after a removal" is the family the removal is judged by

`vetoesAreKeptByARemoval` is about `F.silence out`. The state a removal
leaves is `Family.pageRule`.

- With weights ≥ 1 the two agree on every set tried (weights 1 to 3 on
  three owners, one owner, four owners; T from 0 to 8).
- With a weight of 0 they part. Owners 1 (weight 0), 2 (5), 3 (5), T = 10:
  {1,3} blocks before, and blocks in `silence [3]`, but does not block in
  `pageRule ... [3]` (2 alone reaches the new T = 5).

Law 17 forbids a weight of 0, so this is not a break. It is the mender's
own note for the next edition, confirmed: a later proof that composes the
two needs weights ≥ 1.

Also checked: the statement is one-way and should stay so. A removal can
make a new veto. Weights 3,1,1 with T = 4: owner 2 does not block alone;
after owner 1 is removed (T becomes 2) she does.

## Note 4 (worked by hand): order

`removingTwoSetsIsRemovingTheirUnion`'s docstring says "the result does not
depend on the order". The Lean says one-after-the-other equals the union.
Order follows only with a second fact, that `silence (out₁ ++ out₂)` and
`silence (out₂ ++ out₁)` have the same owners and winners. It is true (the
same filter), and the mender's pair evaluates both orders on one family.
Nothing to mend unless the docstring is to be exact.

## The Lean

`proofs/.lake/scratch/S_DualSilence/enum.lean` answered:

```
("1 whoCanBlock", true, true)
("2 number", true)
("3 blockers of blockers", true)
("4 vetoes kept", true, true)
("5 union", true, true)
("mutant nobody: 4, 5", true, true, true, true)
("mutant noLower: 4, 5", true, true, true, true)
("silence = pageRule, weights >= 1", true)
("weight 0", true, true, false)
("the rest wins in silence B", true)
("new veto", false, true)
```

The mutants and the weight-0 case, from that file:

```lean
def silNobody (F : Family) (_ : List Nat) : Family :=
  ⟨F.owners, fun S => F.wins (S.filter F.owners.contains) || F.owners.all S.contains⟩
def silNoLower (F : Family) (out : List Nat) : Family :=
  let R := F.owners.filter (fun o => !out.contains o)
  ⟨R, fun S => F.wins (S.filter R.contains)⟩

#eval ("weight 0", (Family.weighted [(1,0),(2,5),(3,5)] 10).blockers.wins [1,3],
  ((Family.weighted [(1,0),(2,5),(3,5)] 10).silence [3]).blockers.wins [1,3],
  (Family.pageRule [(1,0),(2,5),(3,5)] 10 [3]).blockers.wins [1,3])
#eval ("the rest wins in silence B", weightedFs.all fun F => S4.all fun B =>
  (F.silence B).wins (F.owners.filter fun o => !B.contains o))
```

`proofs/.lake/scratch/S_DualSilence/machine.lean` (note 1) answered `true`,
`[taken, taken, taken, taken, taken]`, `refused backed`:

```lean
def removeA (v : List Id) (time : Nat) : Act :=
  ownerAct 370 (me 2) 100
    { seats := [⟨102, 2, 1⟩, ⟨103, 3, 1⟩, ⟨104, 4, 1⟩], T := 3, timer := some 10, signatures := false }
    v [] [101] { time := time }
def hA : List Act :=
  [challenge 361 2 102 1,
   voice 363 2 102 (removeA [] 0) (some 100), voice 364 3 103 (removeA [] 0) (some 100),
   voice 365 4 104 (removeA [] 0) (some 100)]
#eval W3111.blockers.wins [101]
#eval verdicts .v3 b0 lane3111 (hA ++ [removeA [363, 364, 365] 10])
#eval verdictAfter .v3 b0 lane3111 hA (removeA [363, 364, 365] 9)
```

## Left

- `EZSilence.lean` not built by me against edition 2.
- `silenceIsThePagesRule` not read; note 2 rests on the mend report's word
  for it.
- A try at listing, in Lean, the constants each statement reads did not
  work (the list came back empty) and was taken out of the scratch file;
  that point is by reading only.
