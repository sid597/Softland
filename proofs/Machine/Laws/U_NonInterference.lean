import Machine.LawsDefs

namespace Machine.Laws

/-! ## Non-interference (laws 7, 13, 35, 36, 39, 40, 43, 45, 46)

One theorem: two histories that differ only in what others wrote into parts
that a person may not see give her the same reads and the same verdicts on her
own acts. Its parts are the six obligations that the laws carry, each a
statement of its own:

1. law 7, a clock for each part: `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`
   and `aTakenActWritesOnlyAtItsOnePlace`;
2. law 13, a rule read through what the sender may see:
   `aRuleReadsItsPartThroughWhatTheSenderMaySee`;
3. law 39, `:replaces` needs see: `replacesNamesARowOfItsCellAndNeedsSee`;
4. laws 36, 40 and 43, numbers for each part and each root person:
   `theCodeHoldsNoLifetimeTotal`, `aReceiptIsReadByItsSenderAndTheOwners`,
   and `oneCountAppliesToEveryParty`, which the core breaks;
5. law 45, stored code writes where it read: `aReactionWritesWhereItsCauseSat`
   and `aReleaseIsAPersonsToAReaction`, in `Statements.lean`;
6. law 46, holds for each part: `readingBytesNeedsSee`,
   `bytesAreKeptOnlyForATakenUpload`, `verdictsIgnoreBytesAndIndexes`.

**The blanket form is false.** A writer who may not see a part is judged at
the later of her own stamp and the part's clock, and other people's writes
move that clock. Her receipt carries the point (law 40), and law 36 says that
the point she was judged at is hers to learn. That is the one thing let
through, and it is named in the statement: her verdict is the same *where the
later of her own stamp and the clock of her act's own place is the same*,
which by law 7 is the point she is judged at. The statement says it with the
law's words and not with the core's `judgingPoint`, so a core that judged her
at another point, the clock of another part among it, would break it.
`theWriterWhoCannotSee` and `herReceiptTellsThePartsClock` are the histories
in which the two points differ. -/

/-- Laws 7, 13, 35, 36, 39, 40, 43, 45, 46 (**pending P18**: the ids that her
act names are what it stands on, among others; **section L**, "finer counts",
for which rows are counted to her). Take two histories of one line
from a well-made state. Let them differ only in what others wrote into parts
that the person `p` may not see, and in the clocks of those parts
(`Line.alikeFor`): rows that are not counted to her, and holds on bytes that
are not hers. Then:

- she reads the same: the same rows and the same receipts, the same
  permissions, and for every part the same limit and the same rules that look
  only at the act;
- any act of her own, which carries no cause and names nothing that is hidden
  from her, gets the same answer from both lines, if the later of its own
  stamp and the clock of its own place is the same in both. For an act on a
  place she may see, on the fixed path among them, that always holds: the
  hypothesis keeps those clocks the same.

What the hypothesis keeps the same is more than she may see: every permission,
every rule, limit and setting, and the whole fixed path. So the statement says
what the content of a part she may not see cannot do; it does not say that her
verdict depends only on what she may see. The judge reads, for her act, the
rules of the part that read the part, her count there, and the chain of lends
above her permission, and no law says that she may learn them. Claimed for
`Table.v3`. -/
def nonInterference : Prop :=
  ∀ (base : BaseRecord) (s : State) (h₁ h₂ : List Act) (p : Nat),
    s.wellMade = true →
    Line.alikeFor p (run Table.v3 base s h₁) (run Table.v3 base s h₂) = true →
    (run Table.v3 base s h₁).seenBy p = (run Table.v3 base s h₂).seenBy p ∧
    (run Table.v3 base s h₁).rightsSeenBy (.person p) =
      (run Table.v3 base s h₂).rightsSeenBy (.person p) ∧
    (∀ pl, (run Table.v3 base s h₁).hersToLearn Table.v3 pl =
      (run Table.v3 base s h₂).hersToLearn Table.v3 pl) ∧
    ∀ a : Act, a.sender.who = .person p → a.cause = none →
      (run Table.v3 base s h₁).state.namesNothingHidden p a = true →
      (run Table.v3 base s h₂).state.namesNothingHidden p a = true →
      a.stamp.later (reachedOf (run Table.v3 base s h₁).state a.place) =
        a.stamp.later (reachedOf (run Table.v3 base s h₂).state a.place) →
      answerAfter Table.v3 base s h₁ a = answerAfter Table.v3 base s h₂ a

end Machine.Laws
