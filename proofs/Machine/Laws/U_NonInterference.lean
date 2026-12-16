import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct

namespace Machine.Laws

/-! ## Non-interference (laws 7, 13, 35, 36, 39, 40, 43, 45, 46; fifth pass: 54, 59)

One theorem: two reached lines of one lane (or two reached lines of the base)
that differ only in what others wrote into parts that a person may not see
give her the same reads and the same verdicts on her own next act. Its parts
are the six obligations that the laws carry, each a statement of its own:

1. law 7, a clock for each part: `anActIsJudgedAtTheLaterOfItsStampAndItsPlace`
   and `aTakenActWritesOnlyAtItsOnePlace`;
2. law 13, a rule read through what the sender may see:
   `aRuleReadsItsPartThroughWhatTheSenderMaySee`;
3. law 39, `:replaces` needs see: `replacesNamesARowOfItsCellAndNeedsSee`;
4. laws 36, 40 and 43, numbers for each part and each root person:
   `theCodeHoldsNoLifetimeTotal`, `aReceiptIsReadByItsSenderAndTheOwners`,
   and `oneCountAppliesToEveryParty`;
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
in which the two points differ.

**The fifth pass.** An item's id is an opaque hash of its act's id and its
index (law 54, R2), so her new item never takes the id of another's hidden
item; and an item not hers and an item not there get the same refusal
(law 59). So a verdict never says that another's item exists, and
`nonInterference` asks it of every act of hers, whatever ids it names.

**Run 4 (rule 4, K262).** Both statements are said of reached lines
(`Reached.lean`) and of the next act at them (`nextActAt`), under
`Table.v5`. The core's count (`State.hides`, `Line.alikeFor` of `LawsDefs`,
K268) is the one the older pairs read; run 3's three local copies of it fold
back there. The statements read the laws' hiding (`State.hiddenUnder`). -/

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
see judge her. The test of the four is `Line.rightsSeenBy`'s, on the state.
A lender above it is one whose lend above it stands (C11; law 25: what is lent
falls when a lender ends). Run 4, stage 4, after neon (breaks 19, 20): the
test read any holder of an id above, ended or not, so a permission under a
lender who has ended was never hidden from her.
**(Run 5, law 24 at the sixth pass, 3rd line 7; D6)** A give to everyone is
held by her, a person (`Item.heldBy`), so it is never hidden from her. Its
giver is the one the line keeps (`Item.giver`), with the right she gave it
from held by her or by everyone and still standing: a person who only holds a
give to everyone is not the giver of what another person gave from it
(law 28; E's `aPermissionIsSeenByTheSameFour` reads the giver the same way).
Nothing is lent from what everyone holds, so a lender above stays a holder. -/
def _root_.Machine.State.rightHiddenUnder (agents : List (AgentId × Nat)) (s : State) (p : Nat)
    (it : Item) : Bool :=
  let who : Party := .person p
  let owner := s.started.any (fun x =>
    x.kind == .ownership && x.holder == who && !s.ended.contains x.id)
  (it.kind == .given || it.kind == .lent || it.kind == .release) &&
    !(owner || it.heldBy who ||
      (!it.hangs && it.giver == some who && it.src.any (fun g =>
        (find s.started g).any (fun x => x.heldBy who) && stands s.started s.ended g)) ||
      (ancestors s.started true (s.started.length + 1) it.id).any (fun j =>
        (find s.started j).any (fun x => x.holder == who) && stands s.started s.ended j)) &&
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
same receipts by law 40. As `Line.alikeFor` of `LawsDefs`, which the core's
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

/-- The taken acts of the fixed path as their senders made them (law 36):
`sent` with each act's `before` (how many items the line had started before
it, hidden ones among them) set to 0. Run 4, stage 3, the second mend: held
equal whole, `sent` left out every pair with a hidden write before a taken act
of the fixed path (the breaker's `sentDiffers`); a judge that reads that
lane-wide count is one law 36 forbids, and the statements now say so. -/
def _root_.Machine.Sent.butBefore (s : List Sent) : List Sent :=
  s.map (fun x => { x with before := 0 })

/-- Two reached lines of one place under the table `t`, which read the base's
record `b`: both the base's line with that record (law 7: the next act at each
is judged at `b.length`), or both the line of one lane `n`, each in a whole
the machine reaches whose base holds `b` (law 3). The two runs need not share
a deploy or a history: what the lines hold is the hypothesis's to say. -/
def twoReachedLinesOfOnePlace (t : Table) (b : BaseRecord) (l₁ l₂ : Line) : Prop :=
  (ReachedBase t b l₁ ∧ ReachedBase t b l₂) ∨
  ∃ (w₁ w₂ : Whole) (n : Nat), ReachedWhole t w₁ ∧ ReachedWhole t w₂ ∧
    w₁.base.2 = b ∧ w₂.base.2 = b ∧ w₁.lanes.line n = some l₁ ∧ w₂.lanes.line n = some l₂

/-- Laws 7, 13, 35, 36, 39, 40, 43, 45, 46, 54, 59, as the laws ask
(**pending section L**, "finer counts", for which rows are counted to her).
Take two reached lines of one place, under one base record, that differ only
in what others wrote into parts that `p` may not see, and in the clocks of
those parts (`Line.differOnlyInHiddenUnder`), and that hold the same taken
acts of the fixed path (`sent`: law 36, their senders judge her, so they are
not hidden; K260). Then she reads the same rows, receipts, permissions,
limits and act-only rules, and **any** next act of her own gets the same
answer from both lines where the later of its stamp and the clock of its
place is the same. Nothing is asked of the ids her act names: an item's id is
an opaque hash (law 54) and tells her nothing of a part she may not see
(law 36); an id of another's hidden item and an id of nothing get the same
refusal (law 59); and `:replaces` needs see (law 39).

Run 3 found it false on edition 2 by B1 (her row under a hidden row's id),
B2 (a blind `:replaces`) and neon's `uRunRow` (an agent the base keeps for
nobody, on her lend, counted to her). The cause map puts it on C12 (the
record counts such an agent's row to no person of hers), with `_clash` on C1
(made ids); law 59's one refusal answers B2. So the words stay. The hiding
here (`State.hiddenUnder`) is the laws', not the core's count. Claimed for
`Table.v5`.
False on edition 3 (breaker, checked in Lean): `BreakU.nonInterference_false`,
the history `U4.hB ++ [lendR, reactRow]` against `U4.hB ++ [lendR]` (person 4
lends part 5 to the stored reaction 3, whose row into part 6 is refused): the
core's `Line.seenBy` handed her the reaction's receipt (law 40: "and by nobody
else"). **(Run 5)** The cause map puts it on the core (D12, K336: "the
statement stands"); edition 4's `Line.seenBy` reads law 40's list, and that
history no longer breaks it (`R5/tries/nonInterference.md`, checked in Lean).
The words stay but for the hiding's reading of law 24 (D6,
`State.rightHiddenUnder`). Law 39 at the sixth pass: `:based-on` sits on the
act, outside its content (D5), and no verdict reads it; a read gives it back
only with the act, so it is hers where the act's receipt is (law 40), and
nothing more is asked here.
**False on the frozen core (neon, checked in Lean**,
`proofs/.lake/scratch/neon-4/CoreBugs.lean`; run 5, stage 4): two causes
beside D6's `rightsSeenBy` (her reads are the same in both lines). (1)
`countFor` counts her row while it is a live row of its cell (`liveRows`,
D11), so an owner's hidden write with `:replaces` on her row, in a part she
writes and may not see, takes one off her count, and her next row is taken
where it was refused by the limit (`Bug1_LiveRows`). (2) `actRoot` counts a
stored reaction's act to the root of the first item it stands on, whatever
its part, so a reaction's hidden lend on part 5, standing first on her lend on
part 6, is counted to her, and her first row on part 5 is refused by the limit
where it was taken (`Bug2_ActRootHijack`). The words stay. -/
def nonInterference : Prop :=
  ∀ (b : BaseRecord) (l₁ l₂ : Line) (p : Nat),
    twoReachedLinesOfOnePlace Table.v5 b l₁ l₂ →
    Line.differOnlyInHiddenUnder (b.flatMap (·.agents)) p l₁ l₂ = true →
    Sent.butBefore l₁.state.sent = Sent.butBefore l₂.state.sent →
    l₁.seenBy p = l₂.seenBy p ∧
    l₁.rightsSeenBy (.person p) = l₂.rightsSeenBy (.person p) ∧
    (∀ pl, l₁.hersToLearn Table.v5 pl = l₂.hersToLearn Table.v5 pl) ∧
    ∀ a : Act, a.sender.who = .person p →
      nextActAt Table.v5 b l₁ a → nextActAt Table.v5 b l₂ a →
      a.stamp.later (reachedOf l₁.state a.place) = a.stamp.later (reachedOf l₂.state a.place) →
      l₁.answer Table.v5 b a = l₂.answer Table.v5 b a

/-- `nonInterference` for an act that names nothing hidden from her. Laws 7,
13, 35, 36, 39, 40, 43, 45, 46 (**pending section L**, "finer counts", for
which rows are counted to her; what an act names and stands on, P18, is
answered by Q1 and law 59). Take two reached lines of one place, under one
base record (`twoReachedLinesOfOnePlace`). Let them differ only in what others
wrote into parts that the person `p` may not see, and in the clocks of those
parts (`Line.differOnlyInHiddenUnder`): rows that are not hers by the laws (a
borrower's rows on her lend among them, laws 40, 43, 60), and holds on bytes
that are not hers; and let them hold the same taken acts of the fixed path
(`sent`, K260: the judge reads them, and their senders judge her, law 36).
Then:

- she reads the same: the same rows and the same receipts, the same
  permissions, and for every part the same limit and the same rules that look
  only at the act;
- any next act of her own, with a cause or without (law 45: a person's act
  with a cause is refused in one name, whatever the line holds), which names
  nothing that is hidden from her, gets the same answer from both lines, if
  the later of its own stamp and the clock of its own place is the same in
  both. For an act on a place she may see, on the fixed path among them, that
  always holds: the hypothesis keeps those clocks the same.

What the hypothesis keeps the same is more than she may see: every permission,
every rule, limit and setting, every permission that she or one of the four
of law 28 may see or that a right of hers is lent from, and the whole fixed
path. Others' permissions apart from those are hidden (laws 25, 28). A limit
and a rule that looks only at the act are hers to learn (law 36); a rule that
reads the part refuses a writer who may not see it, whatever the part holds.
So the statement says what the content of a part she may not see cannot do;
it does not say that her verdict depends only on what she may see. The judge
reads, for her act, the rules of the part that read the part, her count
there, and the chain of lends above her permission, and no law says that she
may learn them. Run 3's `_bySent` negation was the statement's (K260, cause
map row 39), and is mended by the hypothesis on `sent`; its agent's row is
C12's. Claimed for `Table.v5`. `sent` is held equal but for each act's
`before` (`Sent.butBefore`, run 4's second mend).
False on edition 3 (breaker, checked in Lean):
`BreakU.nonInterferenceForNamesNotHidden_false`, the same history as
`nonInterference`'s (`U4.hB ++ [lendR, reactRow]` against `U4.hB ++ [lendR]`):
the first conclusion, `seenBy`, failed (law 40). **(Run 5)** The core's, D12;
the history no longer breaks it on edition 4
(`R5/tries/nonInterferenceForNamesNotHidden.md`, checked in Lean). The words
stay but for the hiding's reading of law 24 (D6), as `nonInterference`.
**False on the frozen core (neon, checked in Lean**,
`proofs/.lake/scratch/neon-4/CoreBugs.lean`; run 5, stage 4): the two causes
of `nonInterference`'s comment (`countFor`/`liveRows`; `actRoot`'s first
item across parts), each with a next act of hers that names nothing hidden.
The words stay. -/
def nonInterferenceForNamesNotHidden : Prop :=
  ∀ (b : BaseRecord) (l₁ l₂ : Line) (p : Nat),
    twoReachedLinesOfOnePlace Table.v5 b l₁ l₂ →
    Line.differOnlyInHiddenUnder (b.flatMap (·.agents)) p l₁ l₂ = true →
    Sent.butBefore l₁.state.sent = Sent.butBefore l₂.state.sent →
    l₁.seenBy p = l₂.seenBy p ∧
    l₁.rightsSeenBy (.person p) = l₂.rightsSeenBy (.person p) ∧
    (∀ pl, l₁.hersToLearn Table.v5 pl = l₂.hersToLearn Table.v5 pl) ∧
    ∀ a : Act, a.sender.who = .person p →
      nextActAt Table.v5 b l₁ a → nextActAt Table.v5 b l₂ a →
      l₁.state.namesNothingHiddenUnder (b.flatMap (·.agents)) p a = true →
      l₂.state.namesNothingHiddenUnder (b.flatMap (·.agents)) p a = true →
      a.stamp.later (reachedOf l₁.state a.place) = a.stamp.later (reachedOf l₂.state a.place) →
      l₁.answer Table.v5 b a = l₂.answer Table.v5 b a

end Machine.Laws
