# U_NonInterference: stage 2 break

Against the frozen core `d7a609cc` (`Core.lean` and `LawsDefs.lean` on disk
show no diff to it). Judge: `lake env lean
.lake/scratch/U_NonInterference/breaks.lean` from `proofs/`, clean, no output.

**Statements read: 1. Broken: 1 (checked in Lean: 1, two cases; by hand: 0).**
The break is the hole the mender already keeps as pending P18. No history
that the hypotheses admit was found in which the statement is false: I do not
have a counterexample to `nonInterference` itself.

## Rows

| statement | result | way | mark | smallest case |
|---|---|---|---|---|
| `nonInterference` | **broken**, checked in Lean | too weak: the frozen core does what laws 36 and 39 forbid, and the statement is still true, because `namesNothingHiddenFrom` takes those acts out | B1, B2 | below |

### B1. A new id of hers that meets a hidden id (law 36)

D may write part 6 and may not see part 5. A's row 500 sits in part 5. D
starts a row in part 6 and gives it the id 500. The two histories
`hDark ++ [dWrite6]` and `hDark ++ [aRow, dWrite6]` are alike for D
(`differOnlyInHiddenFor 4` is true). Her act is **taken** in the first and
**refused, `.live`** in the second. She stands on nothing hidden, ends
nothing, replaces nothing: the id she picked for her own new row is enough.
The statement is silent, because `Act.named` holds the ids of what an act
starts, so `namesNothingHiddenFrom` is false in the second history.

The docstring's pending line says "the ids that her act names are what it
stands on, among others". This case is the widest of the "others": it needs
no right in the hidden part and no guess of what the id is, only a number.
It gives taken against refused, where the pair `probe` in
`LawsPairs/U_NonInterference.lean` now gives `R .live` in both.

### B2. A blind `:replaces` is refused in two names (law 39)

D writes into part 5, which she may not see, and names 500 as the row she
replaces. Histories `hDark` and `hDark ++ [aRow]`, alike for D. Refused
**`.live`** where no such row is in the cell, refused **`.backed`** where A's
row is there. Law 39 says `:replaces` needs see; the core refuses her in
both, but the name of the refusal tells her whether that cell of a part she
may not see holds that row. The statement is silent for the same reason as
B1.

### What the mender can do with these

Nothing in the statement closes them while ids are plain numbers: dropping
the hypothesis makes the statement false on the frozen core (B1 and B2 are
then counterexamples). Two things for the next edition, both narrower than
"P18, ids that are not plain numbers":

- B2 is not only an id question. A `:replaces` from a sender who may not see
  the part could be refused in one name whatever the part holds (the order of
  `liveWith`'s `namesOk` and the see check), as law 45's cause now is. That is
  a change to `judge`, not to the ids.
- B1 goes away if an item's id is the sender's own, as an act's id already is
  (`ActId`, `Act.idOk`, law 54): then no two senders can meet on one.

The pairs file could carry B1 and B2 next to `probe`, as "not a statement"
lines, so the pending mark shows what it costs today.

## Held: what was tried and did not break

All in `breaks.lean` or the two probe files, checked in Lean.

- **Her count.** `countHeld` is off in `Table.v3`, so another's later row in
  her cell does not lower her count. With it on I expect the statement to be
  false (a row "stands" only while it is the latest of its slot); read from
  `countFor` and `stands`, not run.
- **Ending her own row, and replacing her own row,** after another's later
  write into its cell: the same answer in both histories.
- **Naming a digest** that another uploaded into the part: taken in both.
- **`sent` is not compared by `differOnlyInHiddenFor`.** An empty act on the
  fixed path is refused `.code`, and every other taken act there leaves an
  item or an end that the hypothesis compares, so `sent` cannot differ
  between two admitted lines. Worked by hand past the empty act.
- **Empty.** The hypotheses hold together: the pairs `hDark`/`hDark₂` and
  `hLend`/`hLend₂` are admitted and are not trivial.

## Narrow, and said in the docstring (not counted as broken)

- **N1.** Another's right, and another's rule that reads the part, in a part
  she may not see are not "hidden": such a pair is not admitted, though she
  reads the same rows, rights and `hersToLearn`. The rule changes her
  verdict (`T` against `R .rule` for `dBlind 1`), and law 36 does not make a
  rule that reads the part hers to learn. The statement does not say her
  verdict hides that such a rule exists. Checked; the mender's report and
  the docstring both say it.
- **N2.** The receipts half of "she reads the same" is the fourth conjunct of
  the hypothesis, for any two lines and any core (`receiptsAreAssumed`,
  proved). Only the rows are concluded in `seenBy`. I agree with the mender
  that this is naming the one leak, not hiding one: a core that leaked
  through an earlier verdict of hers is caught by the fourth conclusion on
  the prefix before that act.

## Worked by hand (not for the mender)

- The fourth conclusion speaks only of acts whose sender is the person. Law
  40 gives her the receipts of her agents' acts too. An agent of hers that
  holds see on a part she does not (lent by another) is judged by a rule that
  reads that part, and she reads the receipt. Laws 13, 37 and 40 together
  seem to allow it (a holder can retell what she read); the statement says
  nothing either way. Not built as a case.
- After a taken act of hers that was judged at a point which hidden writes
  moved, her own row carries that point as its stamp, so the two lines are
  no longer alike and the statement says nothing of what follows. That is
  the right shape for "the same where what she may learn is the same", and
  I leave it.

## The Lean of the checked break

`proofs/.lake/scratch/U_NonInterference/breaks.lean`:

```lean
import Machine.LawsPairs.U_NonInterference
open Machine Machine.Pairs Machine.LawsPairs Machine.Laws

-- B1
def clash : Act := rowIn 500 (me 4) 6 373 1
#guard Line.differOnlyInHiddenFor 4 (lineOf (hDark ++ [dWrite6])) (lineOf (hDark ++ [aRow, dWrite6]))
#guard answerAfter .v3 b0 lane3 (hDark ++ [dWrite6]) clash == .judged T
#guard answerAfter .v3 b0 lane3 (hDark ++ [aRow, dWrite6]) clash == .judged (R .live)
#guard (stateOf (hDark ++ [dWrite6])).namesNothingHiddenFrom 4 clash
#guard !(stateOf (hDark ++ [aRow, dWrite6])).namesNothingHiddenFrom 4 clash

-- B2
def repl : Act := row 522 (me 4) 5 372 1 (some 500)
#guard Line.differOnlyInHiddenFor 4 (lineOf hDark) (lineOf (hDark ++ [aRow]))
#guard answerAfter .v3 b0 lane3 hDark repl == .judged (R .live)
#guard answerAfter .v3 b0 lane3 (hDark ++ [aRow]) repl == .judged (R .backed)
#guard !(stateOf (hDark ++ [aRow])).namesNothingHiddenFrom 4 repl

-- N1
def gB : Act := give 380 (me 1) 101 (.person 2) ⟨5, true, true, false⟩
def rl : Act := control 341 (me 1) 101 5 .rule (.rule (.rowsAtMost 9))
#guard !Line.differOnlyInHiddenFor 4 (lineOf hDark) (lineOf (hDark ++ [gB]))
#guard (lineOf hDark).seenBy 4 == (lineOf (hDark ++ [gB])).seenBy 4
#guard (lineOf hDark).rightsSeenBy (.person 4) == (lineOf (hDark ++ [gB])).rightsSeenBy (.person 4)
#guard !Line.differOnlyInHiddenFor 4 (lineOf hDark) (lineOf (hDark ++ [rl]))
#guard (lineOf hDark).hersToLearn .v3 (.part 5) == (lineOf (hDark ++ [rl])).hersToLearn .v3 (.part 5)
#guard answerAfter .v3 b0 lane3 hDark (dBlind 1) == .judged T
#guard answerAfter .v3 b0 lane3 (hDark ++ [rl]) (dBlind 1) == .judged (R .rule)

-- N2
theorem receiptsAreAssumed (p : Nat) (l₁ l₂ : Line)
    (h : Line.differOnlyInHiddenFor p l₁ l₂ = true) :
    (l₁.seenBy p).receipts = (l₂.seenBy p).receipts := by
  unfold Line.differOnlyInHiddenFor at h
  simp only [Bool.and_eq_true] at h
  exact eq_of_beq h.2
```

The file also holds the guards of "Held" (her own row ended, a named digest,
the empty act on the fixed path). `probe1.lean` and `probe2.lean` beside it
are the `#eval` runs these were drawn from.

## Scratch written

`proofs/.lake/scratch/U_NonInterference/{probe1,probe2,breaks}.lean`, and one
file outside my folder by mistake: `proofs/.lake/scratch/U_core_frozen.lean`
(a copy of the frozen `Core.lean`, git-ignored, not read by anything). It is
left where it is.
