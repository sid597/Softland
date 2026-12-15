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
which by law 7 is the point she is judged at. Where her act names an id of
another's hidden item, the frozen core lets more through (`nonInterference`
is false on it); `nonInterferenceForNamesNotHidden` is what it keeps. The statement says it with the
law's words and not with the core's `judgingPoint`, so a core that judged her
at another point, the clock of another part among it, would break it.
`theWriterWhoCannotSee` and `herReceiptTellsThePartsClock` are the histories
in which the two points differ. -/

/-- Another's write into a part that `p` may not see now, by the record's own
count (laws 40, 43; Q12): a row that the record did not count to her, or a hold
on bytes that are not hers. A row that a borrower wrote on a right that she
lent is counted to the borrower (an agent's, to the person whose agent it is),
so it is hidden from her. `State.hides` in `LawsDefs.lean` reads instead the
root of the right a row came from, and so keeps the borrower's rows the same:
a weaker hypothesis, kept there for the edition-1 count. -/
def _root_.Machine.State.hiddenFrom (s : State) (p : Nat) (it : Item) : Bool :=
  it.place.isPart && !maySee s (.person p) it.place &&
    ((it.kind == .row && it.root != .person p) ||
      (it.kind == .hold && it.holder != .person p))

/-- An act names nothing that the state hides from `p` (`State.hiddenFrom`). -/
def _root_.Machine.State.namesNothingHiddenFrom (s : State) (p : Nat) (a : Act) : Bool :=
  a.named.all (fun i => !s.started.any (fun it => it.id == i && s.hiddenFrom p it))

/-- Two lines differ only in what others wrote into parts that `p` may not
see (`State.hiddenFrom`), and in the clocks of those parts. They hold the same
things but for those writes, in the same order; the same ends but for the ends
of those writes; the same clock for every place but a part she may not see;
and she reads the same receipts, which carry the one thing let through. -/
def _root_.Machine.Line.differOnlyInHiddenFor (p : Nat) (l₁ l₂ : Line) : Bool :=
  l₁.state.started.filter (fun it => !l₁.state.hiddenFrom p it) ==
    l₂.state.started.filter (fun it => !l₂.state.hiddenFrom p it) &&
  l₁.state.ended.filter (fun i =>
      !l₁.state.started.any (fun it => it.id == i && l₁.state.hiddenFrom p it)) ==
    l₂.state.ended.filter (fun i =>
      !l₂.state.started.any (fun it => it.id == i && l₂.state.hiddenFrom p it)) &&
  (l₁.state.reached ++ l₂.state.reached).all (fun r =>
    (r.1.isPart && !maySee l₁.state (.person p) r.1) ||
      reachedOf l₁.state r.1 == reachedOf l₂.state r.1) &&
  (l₁.seenBy p).receipts == (l₂.seenBy p).receipts

/-- Whether a row is hers by the laws, not by the core's count (laws 43, 60):
she sent it, or an agent sent it that the base keeps as hers (`agents`, pairs
of agent and person); a stored reaction's row is hers where the root of its
lend is her, as the record counts it. An agent that the base keeps for nobody
is someone else's agent (law 60), so a row it writes on her lend is not hers.
The core has no party for a run, so law 43's runs are not told apart here. -/
def _root_.Machine.Item.hersUnder (agents : List (AgentId × Nat)) (p : Nat) (it : Item) : Bool :=
  match it.holder with
  | .person q => q == p
  | .agent n => agents.contains (n, p)
  | _ => it.root == .person p

/-- A permission that is hidden from `p` by the laws (25, 28; arbiter-1
ruling 9): a right given, lent or released, in any part, of which she is none
of the four that law 28 lets see it (its holder, its giver while the right she
gave it from stands, a lender above it, an owner), and from which no right of
hers (`Item.hersUnder`) is lent, the one way law 25 lets a right she cannot
see judge her. The test of the four is `Line.rightsSeenBy`'s, on the state. -/
def _root_.Machine.State.rightHiddenUnder (agents : List (AgentId × Nat)) (s : State) (p : Nat)
    (it : Item) : Bool :=
  let who : Party := .person p
  let owner := s.started.any (fun x =>
    x.kind == .ownership && x.holder == who && !s.ended.contains x.id)
  (it.kind == .given || it.kind == .lent || it.kind == .release) &&
    !(owner || it.holder == who ||
      (!it.hangs && it.src.any (fun g =>
        (find s.started g).any (fun x => x.holder == who) && stands s.started s.ended g)) ||
      (ancestors s.started true (s.started.length + 1) it.id).any (fun j =>
        (find s.started j).any (fun x => x.holder == who))) &&
    !s.started.any (fun x => x.hersUnder agents p &&
      (ancestors s.started true (s.started.length + 1) x.id).contains it.id)

/-- Another's write into a part that `p` may not see now, by the laws (40, 43,
47, 60): in a part she may not see, a row that is not hers (`Item.hersUnder`)
or a hold on bytes that are not hers; and in any part, a permission hidden
from her (`State.rightHiddenUnder`). -/
def _root_.Machine.State.hiddenUnder (agents : List (AgentId × Nat)) (s : State) (p : Nat)
    (it : Item) : Bool :=
  s.rightHiddenUnder agents p it ||
  (it.place.isPart && !maySee s (.person p) it.place &&
    ((it.kind == .row && !it.hersUnder agents p) ||
      (it.kind == .hold && it.holder != .person p)))

/-- An act names nothing that is hidden from `p` (`State.hiddenUnder`). -/
def _root_.Machine.State.namesNothingHiddenUnder (agents : List (AgentId × Nat)) (s : State)
    (p : Nat) (a : Act) : Bool :=
  a.named.all (fun i => !s.started.any (fun it => it.id == i && s.hiddenUnder agents p it))

/-- The receipts that are hers by law 40: of her own acts and her agents'
acts, and as an owner every one. Not the core's `seenBy`, which reads the
record's root, so that a core which hands her a receipt of a borrower's act
is caught by the conclusion. -/
def _root_.Machine.Line.receiptsHersUnder (agents : List (AgentId × Nat)) (l : Line) (p : Nat) :
    List Judged :=
  let owner := l.state.started.any (fun it =>
    it.kind == .ownership && it.holder == .person p && !l.state.ended.contains it.id)
  l.record.filter (fun j => owner ||
    (match j.act.sender.who with
     | .person q => q == p
     | .agent n => agents.contains (n, p)
     | _ => false))

/-- Two lines differ only in what others wrote into parts that `p` may not
see (`State.hiddenUnder`) and in the clocks of those parts, and she holds the
same receipts by law 40. As `Line.differOnlyInHiddenFor`, which the core's
count decides; this one the laws decide. -/
def _root_.Machine.Line.differOnlyInHiddenUnder (agents : List (AgentId × Nat)) (p : Nat)
    (l₁ l₂ : Line) : Bool :=
  l₁.state.started.filter (fun it => !l₁.state.hiddenUnder agents p it) ==
    l₂.state.started.filter (fun it => !l₂.state.hiddenUnder agents p it) &&
  l₁.state.ended.filter (fun i =>
      !l₁.state.started.any (fun it => it.id == i && l₁.state.hiddenUnder agents p it)) ==
    l₂.state.ended.filter (fun i =>
      !l₂.state.started.any (fun it => it.id == i && l₂.state.hiddenUnder agents p it)) &&
  (l₁.state.reached ++ l₂.state.reached).all (fun r =>
    (r.1.isPart && !maySee l₁.state (.person p) r.1) ||
      reachedOf l₁.state r.1 == reachedOf l₂.state r.1) &&
  l₁.receiptsHersUnder agents p == l₂.receiptsHersUnder agents p

/-- Laws 7, 13, 35, 36, 39, 40, 43, 45, 46, as the laws ask (**pending section
L**, "finer counts", for which rows are counted to her). Take two histories of
one line from a well-made state that differ only in what others wrote into
parts that `p` may not see, and in the clocks of those parts
(`Line.differOnlyInHiddenFor`). Then she reads the same rows, receipts,
permissions, limits and act-only rules, and **any** act of her own gets the
same answer from both lines where the later of its stamp and the clock of its
place is the same. Nothing is asked of the ids her act names: an id is a
lane-wide number and must not tell her of a part she may not see (law 36), and
`:replaces` needs see (law 39).

**False on the frozen core** (breaks B1, B2 of the stage-2 break; the pairs
`clash` and `blindReplaces`): the core's item ids are plain numbers, so her new
row under the id of another's hidden row is refused `.live` where that row is
and taken where it is not (B1); and a `:replaces` into a part she may not see
is refused `.backed` where the replaced row is and `.live` where it is not
(B2). The next edition: an item's id is its sender's own, as an act's id is
(law 54); a blind `:replaces` is refused in one name whatever the part holds.
Also false on it by law 43 and 60 (neon, check-neon-2 break 2; pair `uRunRow`):
an agent that the base keeps for nobody writes on her lend in a part she may
not see; the core counts its row to her, so her own row is refused `.limit`
in one history and taken in the other, and she reads its receipt. The next
edition: such an agent's acts are counted to no person of hers. The hiding
here (`State.hiddenUnder`) is the laws', not the core's count. Claimed for
`Table.v3`. -/
def nonInterference : Prop :=
  ∀ (base : BaseRecord) (s : State) (h₁ h₂ : List Act) (p : Nat),
    s.wellMade = true →
    Line.differOnlyInHiddenUnder (base.flatMap (·.agents)) p
      (run Table.v3 base s h₁) (run Table.v3 base s h₂) = true →
    (run Table.v3 base s h₁).seenBy p = (run Table.v3 base s h₂).seenBy p ∧
    (run Table.v3 base s h₁).rightsSeenBy (.person p) =
      (run Table.v3 base s h₂).rightsSeenBy (.person p) ∧
    (∀ pl, (run Table.v3 base s h₁).hersToLearn Table.v3 pl =
      (run Table.v3 base s h₂).hersToLearn Table.v3 pl) ∧
    ∀ a : Act, a.sender.who = .person p →
      a.stamp.later (reachedOf (run Table.v3 base s h₁).state a.place) =
        a.stamp.later (reachedOf (run Table.v3 base s h₂).state a.place) →
      answerAfter Table.v3 base s h₁ a = answerAfter Table.v3 base s h₂ a

/-- `nonInterference` for an act that names nothing hidden from her. Also
false on the frozen core (the prove report: the judge reads `State.sent`, which
the hypothesis does not hold equal; and neon's break 2 above). Laws 7, 13, 35, 36, 39, 40, 43, 45, 46 (**pending P18**: the ids that her
act names are what it stands on, among others; **section L**, "finer counts",
for which rows are counted to her). Take two histories of one line
from a well-made state. Let them differ only in what others wrote into parts
that the person `p` may not see, and in the clocks of those parts
(`Line.differOnlyInHiddenFor`): rows that the record did not count to her (a
borrower's rows on her lend among them, laws 40, 43), and holds on bytes that
are not hers. Then:

- she reads the same: the same rows and the same receipts, the same
  permissions, and for every part the same limit and the same rules that look
  only at the act;
- any act of her own, with a cause or without (law 45: a person's act with a
  cause is refused in one name, whatever the line holds), which names nothing
  that is hidden from her, gets the same answer from both lines, if the later of its own
  stamp and the clock of its own place is the same in both. For an act on a
  place she may see, on the fixed path among them, that always holds: the
  hypothesis keeps those clocks the same.

What the hypothesis keeps the same is more than she may see: every permission,
every rule, limit and setting, every permission that she or one of the four
of law 28 may see or that a right of hers is lent from, and the whole fixed
path. Others' permissions apart from those are hidden (laws 25, 28). A limit and a rule that looks only at the act
are hers to learn (law 36); a rule that reads the part refuses a writer who
may not see it, whatever the part holds. So the statement says
what the content of a part she may not see cannot do; it does not say that her
verdict depends only on what she may see. The judge reads, for her act, the
rules of the part that read the part, her count there, and the chain of lends
above her permission, and no law says that she may learn them. Claimed for
`Table.v3`. -/
def nonInterferenceForNamesNotHidden : Prop :=
  ∀ (base : BaseRecord) (s : State) (h₁ h₂ : List Act) (p : Nat),
    s.wellMade = true →
    Line.differOnlyInHiddenUnder (base.flatMap (·.agents)) p
      (run Table.v3 base s h₁) (run Table.v3 base s h₂) = true →
    (run Table.v3 base s h₁).seenBy p = (run Table.v3 base s h₂).seenBy p ∧
    (run Table.v3 base s h₁).rightsSeenBy (.person p) =
      (run Table.v3 base s h₂).rightsSeenBy (.person p) ∧
    (∀ pl, (run Table.v3 base s h₁).hersToLearn Table.v3 pl =
      (run Table.v3 base s h₂).hersToLearn Table.v3 pl) ∧
    ∀ a : Act, a.sender.who = .person p →
      (run Table.v3 base s h₁).state.namesNothingHiddenUnder (base.flatMap (·.agents)) p a = true →
      (run Table.v3 base s h₂).state.namesNothingHiddenUnder (base.flatMap (·.agents)) p a = true →
      a.stamp.later (reachedOf (run Table.v3 base s h₁).state a.place) =
        a.stamp.later (reachedOf (run Table.v3 base s h₂).state a.place) →
      answerAfter Table.v3 base s h₁ a = answerAfter Table.v3 base s h₂ a

end Machine.Laws
