import Softland.Machine
import Softland.Overlay
import Softland.SharedLane

/-!
# The theory: what any design answers, and the forms as sentences

Provisional, 10 December 2026. No statement is agreed yet; this file follows
`pages/3-statements.md` at version 1 of each id and is stale wherever an id
changes.

A design is a machine (`Softland.Machine`) together with its answers to a fixed
list of questions: who sent an act, what a layer says at a thing, who may do
what, what a read gives, who is shown what, what the software decides by. A
form is a sentence about every history of such a design. It holds no word of
any one design, so that what is built today, a mend, or a sketch can each be
held to it.

Each form's docstring is the form in plain words, then the ids it rests on.
The same names are used on `pages/4-forms.md`.

Nothing here says what Softland must do. A form is a way of saying a statement
exactly; whether the statement is wanted is Sid's word.

What is left out on purpose: the numbers of limits, how a tool is run, how
sign-in finds out who someone is. A sender is who the act says.

No library is used beyond Lean's own.
-/

namespace Softland.Theory

/-! ## The sorts and the questions -/

/-- The kinds of party. An id says its kind and nothing more. -/
inductive Kind where
  /-- A person. -/
  | person
  /-- An agent: it acts for someone. -/
  | agent
  /-- One run of a tool. -/
  | run
  /-- The name the software writes under. -/
  | software
  /-- Whoever deploys: the outside. -/
  | deployer
  deriving DecidableEq

/-- What a party may do with a thing of a layer. -/
inductive Deed where
  /-- Read it. -/
  | see
  /-- Add it, change it, retire it. -/
  | change
  /-- Pass a deed on to another party, and take it back. -/
  | give
  deriving DecidableEq

/-- The three kinds of reply to an ask. A reply names; it carries no value. -/
inductive Reply (L X : Type) where
  /-- It is there: this layer says it at this thing. -/
  | there (l : L) (x : X)
  /-- It is not there and can be made inside, on top of this layer. -/
  | makeHere (l : L)
  /-- It cannot be made inside: it needs new code from outside. -/
  | needsCode

/-- The sorts of a design: its states, acts, parties, layers, things, and the
values a thing can have. A value is opaque: no form looks inside one. -/
structure Sorts where
  State : Type
  Act : Type
  Party : Type
  Layer : Type
  Thing : Type
  Val : Type

/-- **The questions that any design answers.** -/
structure Design (w : Sorts) where
  /-- The machine: one step, the first start, and which acts can be sent from
  inside, with no deploy. -/
  m : Machine w.State w.Act
  /-- Who sent the act. -/
  who : w.Act → w.Party
  /-- The kind of a party. -/
  kind : w.Party → Kind
  /-- The layer whose line the act is put on. -/
  line : w.Act → w.Layer
  /-- The first act names the second. -/
  names : w.Act → w.Act → Prop
  /-- Sent in this state, the act would be heard, not refused. -/
  heard : w.State → w.Act → Prop
  /-- The line of a layer so far: its acts in order, oldest first. -/
  record : w.State → w.Layer → List w.Act
  /-- What a layer says at a thing: nothing (silent), a value, or "nothing
  here". -/
  says : w.State → w.Layer → w.Thing → Overlay.Says w.Val
  /-- The layers that a layer rests on: those a read from it looks through,
  nearest first. -/
  below : w.State → w.Layer → List w.Layer
  /-- What a read from a layer gives at a thing. -/
  reads : w.State → w.Layer → w.Thing → Overlay.Says w.Val
  /-- The common layer. -/
  ground : w.Layer
  /-- The code layer: outside, changed only by a deploy. -/
  code : w.Layer
  /-- The layer that is a party's own. -/
  own : w.Party → w.Layer
  /-- The party has entered. -/
  here : w.State → w.Party → Prop
  /-- The party may do this deed with this thing of this layer. Where the
  layer's line is still empty, this is the design's rule for who may start
  it. -/
  may : w.State → w.Party → Deed → w.Layer → w.Thing → Prop
  /-- This "may" of the first party came from the second: given or lent. -/
  cameFrom : w.State → w.Party → Deed → w.Layer → w.Thing → w.Party → Prop
  /-- It came from the second party as a lend. -/
  lent : w.State → w.Party → Deed → w.Layer → w.Thing → w.Party → Prop
  /-- The party answers for the layer: it is the one asked, and it replies. -/
  answersFor : w.State → w.Party → w.Layer → Prop
  /-- If the act is an ask: the layer it is put to. -/
  asks : w.Act → Option w.Layer
  /-- If the act is a reply: the ask it replies to, and its kind. -/
  replies : w.Act → Option (w.Act × Reply w.Layer w.Thing)
  /-- The party is shown the act: she can read it without asking anyone. -/
  shown : w.State → w.Party → w.Act → Prop
  /-- The software decides by what this layer says at this thing. -/
  decidesBy : w.State → w.Layer → w.Thing → Prop

/-- Two histories that are the same but for the acts that `hidden` marks. -/
inductive SameBut {α : Type} (hidden : α → Prop) : List α → List α → Prop where
  | nil : SameBut hidden [] []
  | both (a : α) {h h' : List α} : SameBut hidden h h' → SameBut hidden (a :: h) (a :: h')
  | left (a : α) {h h' : List α} : hidden a → SameBut hidden h h' → SameBut hidden (a :: h) h'
  | right (a : α) {h h' : List α} : hidden a → SameBut hidden h h' → SameBut hidden h (a :: h')

/-- A "may" ties to a root: the party is a root, or the "may" came from a party
whose own "may" ties to a root. It is the smallest such set, so a circle of
givers ties to nothing. -/
inductive TiesTo {w : Sorts} (d : Design w) (s : w.State) (dd : Deed) (L : w.Layer)
    (x : w.Thing) (root : w.Party → Prop) : w.Party → Prop where
  | atRoot (p : w.Party) : root p → d.may s p dd L x → TiesTo d s dd L x root p
  | through (p q : w.Party) : d.may s p dd L x → d.cameFrom s p dd L x q →
      TiesTo d s dd L x root q → TiesTo d s dd L x root p

/-- The first ask was passed down from the second, in one step or in several:
each names the one above it. -/
inductive PassedFrom {w : Sorts} (d : Design w) : w.Act → w.Act → Prop where
  | one (q' q : w.Act) : d.asks q' ≠ none → d.asks q ≠ none → d.names q' q →
      PassedFrom d q' q
  | more (q'' q' q : w.Act) : d.asks q'' ≠ none → d.names q'' q' → PassedFrom d q' q →
      PassedFrom d q'' q

namespace Design

variable {w : Sorts} (d : Design w)

/-! ## The kinds of sentence -/

/-- A state that some history from inside, sent by anyone, leads to from the
first start. -/
abbrev Reached (s : w.State) : Prop := d.m.Reach d.m.birth s

/-- The party can send from inside. -/
abbrev ActsInside (p : w.Party) : Prop := ∃ a, d.m.inside a ∧ d.who a = p

/-- A history from inside in which every act is sent by one of these parties. -/
abbrev By (C : w.Party → Prop) (h : List w.Act) : Prop :=
  ∀ a ∈ h, d.m.inside a ∧ C (d.who a)

/-- **Always.** After every history from inside, whoever sent its acts. -/
abbrev Always (P : w.State → Prop) : Prop := ∀ s, d.Reached s → P s

/-- **Never.** After no history from inside, whoever sent its acts. -/
abbrev Never (P : w.State → Prop) : Prop := ∀ s, d.Reached s → ¬ P s

/-- **Each act.** A sentence about one step: the state before, the act, the
state after. It is said of every act from inside, at every state reached. -/
abbrev EachAct (R : w.State → w.Act → w.State → Prop) : Prop :=
  ∀ s, d.Reached s → ∀ a, d.m.inside a → R s a (d.m.step s a)

/-- **Can alone.** From this state, these parties have a history of their own
acts that ends in `P`. Nobody else needs to act, and nobody else does. -/
abbrev CanAlone (C : w.Party → Prop) (s : w.State) (P : w.State → Prop) : Prop :=
  ∃ h, d.By C h ∧ P (d.m.run s h)

/-- "Never" here is the machine's "never" from the first start. -/
theorem never_iff (P : w.State → Prop) : d.Never P ↔ d.m.Never d.m.birth P := Iff.rfl

/-- At every point along a history from a state. -/
def Along (s : w.State) (h : List w.Act) (Q : w.State → Prop) : Prop :=
  ∀ h₁ h₂, h = h₁ ++ h₂ → Q (d.m.run s h₁)

/-- Two states that give every question the same answer, the lines apart. -/
def Alike (s t : w.State) : Prop :=
  (∀ L, d.says s L = d.says t L) ∧
  (∀ L, d.reads s L = d.reads t L) ∧
  (∀ L, d.below s L = d.below t L) ∧
  (∀ p dd L x, d.may s p dd L x ↔ d.may t p dd L x) ∧
  (∀ a, d.heard s a ↔ d.heard t a) ∧
  (∀ p a, d.shown s p a ↔ d.shown t p a) ∧
  (∀ p L, d.answersFor s p L ↔ d.answersFor t p L) ∧
  (∀ L x, d.decidesBy s L x ↔ d.decidesBy t L x) ∧
  (∀ p, d.here s p ↔ d.here t p)

/-- A history in which every act comes after the acts it names. -/
def Causal (h : List w.Act) : Prop :=
  ∀ h₁ b h₂, h = h₁ ++ b :: h₂ → ∀ a, d.names b a → a ∈ h₁

/-- What a party can find out in a state: what a read from her own layer gives,
which acts she is shown, and whether an act of her own would be heard. -/
def SeesSame (p : w.Party) (s t : w.State) : Prop :=
  d.reads s (d.own p) = d.reads t (d.own p) ∧
  (∀ a, d.shown s p a ↔ d.shown t p a) ∧
  (∀ a, d.who a = p → (d.heard s a ↔ d.heard t a))

/-- A party that only borrows: an agent or a run. -/
abbrev Borrows (p : w.Party) : Prop := d.kind p = Kind.agent ∨ d.kind p = Kind.run

/-! ## The record and the step -/

/-- **The record only grows.** Each act: every layer's line after the act
begins with that layer's line before it. Nothing on a line is erased or
changed.
Rests on: F1@1, S67@1, S23@1. -/
def RecordGrows : Prop :=
  d.EachAct fun s _ s' => ∀ L, ∃ rest, d.record s' L = d.record s L ++ rest

/-- **Every act is kept.** Each act, heard or refused, is put at the end of the
line of its own layer, and no other line changes.
Rests on: S33@1, S51@1, S23@1, F1@1, F4@1. -/
def EveryActKept : Prop :=
  d.EachAct fun s a s' =>
    d.record s' (d.line a) = d.record s (d.line a) ++ [a] ∧
    ∀ L, L ≠ d.line a → d.record s' L = d.record s L

/-- **A refused act changes nothing** but the record: what layers say, what
reads give, what rests on what, who may what, and what the software decides
by are as before. An act is heard whole or refused whole.
Rests on: F2@1, S33@1. -/
def RefusedChangesNothing : Prop :=
  d.EachAct fun s a s' => ¬ d.heard s a →
    (∀ L x, d.says s' L x = d.says s L x) ∧
    (∀ L x, d.reads s' L x = d.reads s L x) ∧
    (∀ L, d.below s' L = d.below s L) ∧
    (∀ p dd L x, d.may s' p dd L x ↔ d.may s p dd L x) ∧
    (∀ L x, d.decidesBy s' L x ↔ d.decidesBy s L x)

/-- **An act changes only its own layer.** In every other layer, what it says,
who may what in it, and what it rests on are as before.
Rests on: F4@1, S43@1, S54@1. -/
def ActsChangeOnlyTheirLayer : Prop :=
  d.EachAct fun s a s' => ∀ L, L ≠ d.line a →
    (∀ x, d.says s' L x = d.says s L x) ∧
    (∀ p dd x, d.may s' p dd L x ↔ d.may s p dd L x) ∧
    d.below s' L = d.below s L

/-- **An act names only what is already on the record.** An act that is heard
names only acts that are on their lines before it. This is the one order there
is between layers.
Rests on: F4@1, S51@1, S53@1. -/
def NamesOnlyEarlier : Prop :=
  d.EachAct fun s a _ => d.heard s a → ∀ b, d.names a b → b ∈ d.record s (d.line b)

/-- **The same in any order.** Take two histories from inside in which every
act comes after the acts it names. If they leave every layer with the same
line, they leave every question with the same answer. So nothing depends on
how the acts of different layers fell between each other, and which version of
a thing judged an act can be read off the lines.
Rests on: F4@1, S49@1. -/
def SameInAnyOrder : Prop :=
  ∀ h h', d.m.Inside h → d.m.Inside h' → d.Causal h → d.Causal h' →
    (∀ L, d.record (d.m.run d.m.birth h) L = d.record (d.m.run d.m.birth h') L) →
    d.Alike (d.m.run d.m.birth h) (d.m.run d.m.birth h')

/-- **Nothing by name.** Exchange parties of one kind for each other, leaving
the `named` few where they are. Then the design can rename acts and states to
match, so that the first start is the same, each step comes out the same, and
each act is heard exactly when it was. So what a party can do depends on its
kind and on what the record gives it, never on which party it is. With nobody
named, no party at all has power by name, the software's name included.
Rests on: F3@1, S39@1, S8@1. -/
def NothingByName (named : w.Party → Prop) : Prop :=
  ∀ ρ ρ' : w.Party → w.Party,
    (∀ p, ρ' (ρ p) = p) → (∀ p, ρ (ρ' p) = p) →
    (∀ p, d.kind (ρ p) = d.kind p) → (∀ p, named p → ρ p = p) →
    ∃ (onAct : w.Act → w.Act) (onState : w.State → w.State),
      (∀ a, d.who (onAct a) = ρ (d.who a)) ∧
      (∀ a, d.m.inside (onAct a) ↔ d.m.inside a) ∧
      onState d.m.birth = d.m.birth ∧
      (∀ s a, d.m.step (onState s) (onAct a) = onState (d.m.step s a)) ∧
      (∀ s a, d.heard (onState s) (onAct a) ↔ d.heard s a) ∧
      (∀ s p, d.here (onState s) (ρ p) ↔ d.here s p)

/-! ## Who may, and where a "may" comes from -/

/-- **Changed only by one who may.** Each act: if what the layer says at a
thing differs after the act from before it, the sender might change that thing
of that layer, judged in the state before the act.
Rests on: S24@1, S8@1, S48@1, S43@1, F2@1. -/
def OnlyWithStanding (L : w.Layer) : Prop :=
  d.EachAct fun s a s' => ∀ x, d.says s' L x ≠ d.says s L x →
    d.may s (d.who a) Deed.change L x

/-- The same for a named deed and a named set of things of the layer.
Rests on: S62@1. -/
def OnlyWith (dd : Deed) (L : w.Layer) (X : w.Thing → Prop) : Prop :=
  d.EachAct fun s a s' => ∀ x, X x → d.says s' L x ≠ d.says s L x →
    d.may s (d.who a) dd L x

/-- What a layer rests on changes only by an act whose sender holds this deed
in that layer.
Rests on: S62@1. -/
def BelowOnlyWith (dd : Deed) : Prop :=
  d.EachAct fun s a s' => ∀ L, d.below s' L ≠ d.below s L →
    ∃ x, d.may s (d.who a) dd L x

/-- **Given only by one who holds it.** Each act: if after it a party may do a
deed with a thing that it might not do before, then the sender might do that
deed with that thing before. Nothing comes to anyone by itself, nobody passes
on more than she holds, and nobody raises herself.
Rests on: S31@1, S29@1, S32@1, S48@1, S54@1, S24@1. -/
def GivenByAHolder : Prop :=
  d.EachAct fun s a s' => ∀ q dd L x, d.may s' q dd L x → ¬ d.may s q dd L x →
    d.may s (d.who a) dd L x

/-- **Every "may" ties back to a person.** Always: follow whom a "may" came
from, and whom that came from, and the chain ends at a person who holds it
from no one.
Rests on: S30@1, S32@1, S43@1. -/
def TiesBackToAPerson : Prop :=
  d.Always fun s => ∀ p dd L x, d.may s p dd L x →
    TiesTo d s dd L x (fun r => d.kind r = Kind.person ∧ ∀ q, ¬ d.cameFrom s r dd L x q) p

/-- **Every "may" in a layer ties back to one who answers for that layer.**
Always. So when a thing comes into a layer from elsewhere, a "may" that came
with it and ties to nobody who answers for the new layer has ended.
Rests on: S37@1. -/
def TiesBackToWhoAnswers : Prop :=
  d.Always fun s => ∀ p dd L x, d.may s p dd L x →
    TiesTo d s dd L x (fun r => d.answersFor s r L) p

/-- **An agent or a run only borrows.** Always: each "may" of such a party is
lent to it by someone.
Rests on: S32@1, S59@1, S48@1. -/
def BorrowersOnlyBorrow : Prop :=
  d.Always fun s => ∀ p, d.Borrows p → ∀ dd L x, d.may s p dd L x →
    ∃ q, d.lent s p dd L x q ∧ d.cameFrom s p dd L x q

/-- **What is lent is capped at each moment.** Always: while an agent or a run
may do a deed, some party that lent it that deed may still do it. When the
last such lender no longer may, the borrower no longer may.
Rests on: S59@1, S48@1. -/
def LentIsCapped : Prop :=
  d.Always fun s => ∀ p, d.Borrows p → ∀ dd L x, d.may s p dd L x →
    ∃ q, d.lent s p dd L x q ∧ d.may s q dd L x

/-- **A person can lend what she holds.** At every state reached, a person who
may do a deed can, alone, bring it about that an agent or a run may do it as a
lend from her.
Rests on: S22@1, S3@1, S32@1. -/
def CanLend : Prop :=
  ∀ s, d.Reached s → ∀ p g dd L x, d.kind p = Kind.person → d.ActsInside p →
    d.Borrows g → d.may s p dd L x →
    d.CanAlone (fun q => q = p) s (fun t => d.may t g dd L x ∧ d.lent t g dd L x p)

/-- **An agent can answer for a layer.** At every state reached, a person who
answers for a layer can, alone, bring it about that an agent answers for it.
Rests on: S22@1. -/
def AgentCanAnswerFor : Prop :=
  ∀ s, d.Reached s → ∀ p g L, d.kind p = Kind.person → d.ActsInside p →
    d.kind g = Kind.agent → d.answersFor s p L →
    d.CanAlone (fun q => q = p) s (fun t => d.answersFor t g L)

/-! ## Changing a layer, and who is left to -/

/-- **Whoever may change, can.** At every state reached, each party that is
here, can send from inside and may change a thing of the layer can, alone,
make the layer say any value there, or "nothing here". No other rule stands in
her way.
Rests on: S3@1, S8@1, S6@1, S47@1. -/
def ThoseWhoMayCan (L : w.Layer) : Prop :=
  ∀ s, d.Reached s → ∀ p x, d.here s p → d.ActsInside p → d.may s p Deed.change L x →
    ∀ v : Overlay.Says w.Val, v ≠ Overlay.Says.silent →
      d.CanAlone (fun q => q = p) s (fun t => d.says t L x = v)

/-- **Never left with nobody inside.** Always, for each thing of the layer:
some party that is here and can send from inside may change it.
Rests on: S50@1, S3@1. -/
def SomeoneInsideMay (L : w.Layer) : Prop :=
  d.Always fun s => ∀ x, ∃ p, d.ActsInside p ∧ d.here s p ∧ d.may s p Deed.change L x

/-- The same, counting every party, also one that cannot send from inside.
Rests on: S60@1. -/
def SomeoneMay (L : w.Layer) : Prop :=
  d.Always fun s => ∀ x, ∃ p, d.may s p Deed.change L x

/-- **The inside can.** From the first start, the parties that can send from
inside can, among themselves, make the layer say any value at this thing.
Rests on: S11@1, S2@1. -/
def InsideCan (L : w.Layer) (x : w.Thing) : Prop :=
  ∀ v : Overlay.Says w.Val, v ≠ Overlay.Says.silent →
    d.CanAlone d.ActsInside d.m.birth (fun t => d.says t L x = v)

/-- **The inside always can.** The same from every state reached: no history
from inside takes it away.
Rests on: S50@1, S2@1, S11@1. -/
def InsideCanAlways (L : w.Layer) (x : w.Thing) : Prop :=
  ∀ s, d.Reached s → ∀ v : Overlay.Says w.Val, v ≠ Overlay.Says.silent →
    d.CanAlone d.ActsInside s (fun t => d.says t L x = v)

/-- **No wall around the layer.** At every state reached, take any one act at
all, also one that only the outside can send. Whatever that act would make the
layer say at a thing, and whatever "may" in the layer it would give, the
parties inside can bring about among themselves.
Rests on: S11@1. -/
def NoWallAround (L : w.Layer) : Prop :=
  ∀ s, d.Reached s → ∀ a,
    (∀ x, d.CanAlone d.ActsInside s (fun t => d.says t L x = d.says (d.m.step s a) L x)) ∧
    (∀ p dd x, d.may (d.m.step s a) p dd L x →
      d.CanAlone d.ActsInside s (fun t => d.may t p dd L x))

/-- **More can be let in.** At every state reached, a party that may change a
thing of the layer and may give there can, alone, bring it about that any
other party that is here may change it.
Rests on: S28@1. -/
def CanGive (L : w.Layer) : Prop :=
  ∀ s, d.Reached s → ∀ p x, d.ActsInside p → d.may s p Deed.give L x →
    d.may s p Deed.change L x → ∀ q, d.here s q →
      d.CanAlone (fun r => r = p) s (fun t => d.may t q Deed.change L x)

/-- **Over a part only.** The same, and the other party comes to no "may
change" over any other thing of the layer that it did not have.
Rests on: S45@1. -/
def CanGiveJustThis (L : w.Layer) : Prop :=
  ∀ s, d.Reached s → ∀ p x, d.ActsInside p → d.may s p Deed.give L x →
    d.may s p Deed.change L x → ∀ q, d.here s q →
      d.CanAlone (fun r => r = p) s (fun t =>
        d.may t q Deed.change L x ∧
        ∀ y, y ≠ x → d.may t q Deed.change L y → d.may s q Deed.change L y)

/-- **The others can end one.** At every state reached: where a party may
change a thing of the layer and some other party inside may give there, those
others can, alone, bring it about that the first no longer may. It says what
they can do if she stays still, not what they can do whatever she does.
Rests on: S44@1. -/
def OthersCanEnd (L : w.Layer) : Prop :=
  ∀ s, d.Reached s → ∀ p x, d.may s p Deed.change L x →
    (∃ q, q ≠ p ∧ d.ActsInside q ∧ d.may s q Deed.give L x) →
    d.CanAlone (fun q => q ≠ p ∧ d.may s q Deed.give L x) s
      (fun t => ¬ d.may t p Deed.change L x)

/-- **Any one can end any other.** At every state reached, one party that may
give in the layer can, alone, end another party's "may give" there.
Rests on: S60@1. -/
def AnyOneCanEnd (L : w.Layer) : Prop :=
  ∀ s, d.Reached s → ∀ p q x, q ≠ p → d.ActsInside q → d.may s q Deed.give L x →
    d.may s p Deed.give L x →
    d.CanAlone (fun r => r = q) s (fun t => ¬ d.may t p Deed.give L x)

/-! ## What the software decides by -/

/-- **It really decides by it.** There are two states reached that give every
party the same "may" and say the same everywhere but at this thing of this
layer, and an act that is heard in one and refused in the other.
Rests on: S2@1, S40@1, S11@1. -/
def ReallyDecidesBy (L : w.Layer) (x : w.Thing) : Prop :=
  ∃ s t a, d.Reached s ∧ d.Reached t ∧
    (∀ p dd M y, d.may s p dd M y ↔ d.may t p dd M y) ∧
    (∀ M y, ¬ (M = L ∧ y = x) → d.says s M y = d.says t M y) ∧
    d.heard s a ∧ ¬ d.heard t a

/-- **What the software decides by can be set from inside.** Whatever the
software decides by, at any state reached, the parties inside can always make
say any value.
Rests on: S2@1, S11@1, S35@1. -/
def DecidedByIsData : Prop :=
  ∀ L x, (∃ s, d.Reached s ∧ d.decidesBy s L x) → d.InsideCanAlways L x

/-- **The inside can add to what the software decides by.** There is a thing
that the software does not decide by at the first start, and the parties
inside can bring it about that it does.
Rests on: S11@1, S40@1. -/
def CanComeToBeDecidedBy : Prop :=
  ∃ L x, ¬ d.decidesBy d.m.birth L x ∧
    d.CanAlone d.ActsInside d.m.birth (fun t => d.decidesBy t L x)

/-- **What the software decides by is fixed at the first start.** Always: it
decides by nothing that it did not decide by then.
Rests on: S65@1. -/
def DecidedByIsFixed : Prop :=
  d.Always fun s => ∀ L x, d.decidesBy s L x → d.decidesBy d.m.birth L x

/-- **A choice is theirs.** The software always decides by what the layer says
at this thing, and at every state reached each party inside that answers for
the layer can, alone, set it to any value of the range.
Rests on: S40@1, S26@1. -/
def TheirsToSet (L : w.Layer) (c : w.Thing) (range : Overlay.Says w.Val → Prop) : Prop :=
  (d.Always fun s => d.decidesBy s L c) ∧
  ∀ s, d.Reached s → ∀ p, d.answersFor s p L → d.ActsInside p → ∀ v, range v →
    d.CanAlone (fun q => q = p) s (fun t => d.says t L c = v)

/-- **The wall is tight.** `must` is the list of things that must never be.
Each act that cannot be sent from inside is one that, opened to the inside,
would let one of them be. So nothing is kept outside without a reason that can
be named.
Rests on: S35@1, S42@1. -/
def TightWall (must : (w.State → Prop) → Prop) : Prop :=
  ∀ a, ¬ d.m.inside a →
    ∃ P, must P ∧ ¬ (d.m.widen (fun b => b = a)).Never d.m.birth P

/-! ## Reading, and resting on -/

/-- **A read is nearest first.** Always: what a read from a layer gives is the
layer itself over the layers it rests on, the nearest that says anything
winning at each thing.
Rests on: F5@1, S64@1. -/
def ReadIsNearestFirst : Prop :=
  d.Always fun s => ∀ L, d.reads s L = Overlay.read ((L :: d.below s L).map (d.says s))

/-- The party's own layer rests on the common layer, and she may see all of
it. -/
def RestsOnGround (s : w.State) (p : w.Party) : Prop :=
  d.ground ∈ d.below s (d.own p) ∧ ∀ x, d.may s p Deed.see d.ground x

/-- **Everyone rests on the common layer.** Always, for every party that is
here.
Rests on: S1@1. -/
def EveryoneRestsOnGround : Prop :=
  d.Always fun s => ∀ p, d.here s p → d.RestsOnGround s p

/-- **Anyone can rest on the common layer, alone.** At every state reached,
each party that is here and can send from inside can bring it about by acts of
her own. She asks nobody.
Rests on: S1@1, S4@1. -/
def AnyoneCanRestOnGround : Prop :=
  ∀ s, d.Reached s → ∀ p, d.here s p → d.ActsInside p →
    d.CanAlone (fun q => q = p) s (fun t => d.RestsOnGround t p)

/-- **A new layer rests on nothing.** Each act at which a party enters: her own
layer rests on no layer after it.
Rests on: S64@1. -/
def NewLayerRestsOnNothing : Prop :=
  d.EachAct fun s _ s' => ∀ p, ¬ d.here s p → d.here s' p → d.below s' (d.own p) = []

/-- **What the common layer says reaches everyone.** Always, for each party
that is here and each thing: where none of her nearer layers says anything, a
read from her own layer gives what the common layer says now.
Rests on: S25@1. -/
def GroundReachesAll : Prop :=
  d.Always fun s => ∀ p x, d.here s p →
    (∀ L, L ∈ d.own p :: d.below s (d.own p) → L ≠ d.ground →
      d.says s L x = Overlay.Says.silent) →
    d.reads s (d.own p) x = d.says s d.ground x

/-- **Her reads move only when she acts.** Each act sent by another party
leaves what a read from her own layer gives as it was.
Rests on: S9@1, S26@1. -/
def OwnReadsMoveOnlyByOwnActs : Prop :=
  d.EachAct fun s a s' => ∀ p, d.who a ≠ p → d.reads s' (d.own p) = d.reads s (d.own p)

/-- **Entering gives a layer of her own.** Each act at which a person enters:
after it she may do every deed with every thing of her own layer, she answers
for it, and no other party may do anything in it.
Rests on: S13@1, S31@1. -/
def EntryGivesOwnLayer : Prop :=
  d.EachAct fun s _ s' => ∀ p, d.kind p = Kind.person → ¬ d.here s p → d.here s' p →
    (∀ dd x, d.may s' p dd (d.own p) x) ∧ d.answersFor s' p (d.own p) ∧
    (∀ q dd x, d.may s' q dd (d.own p) x → q = p)

/-- **She can always add to her own layer, alone.** At every state reached, a
person who is here can make her own layer say any value at any thing where it
is silent. However much she has added, she can add one more.
Rests on: S12@1, S7@1, S4@1, S13@1. -/
def CanAddToOwn : Prop :=
  ∀ s, d.Reached s → ∀ p x, d.kind p = Kind.person → d.here s p →
    d.says s (d.own p) x = Overlay.Says.silent →
    ∀ v : Overlay.Says w.Val, v ≠ Overlay.Says.silent →
      d.CanAlone (fun q => q = p) s (fun t => d.says t (d.own p) x = v)

/-- **She can take back what her own layer says.** At every state reached, a
party can, alone, make her own layer silent at a thing again, so that her
reads there are again those of the layers beneath.
Rests on: S26@1. -/
def CanTakeBackOwn : Prop :=
  ∀ s, d.Reached s → ∀ p x, d.here s p → d.ActsInside p →
    d.CanAlone (fun q => q = p) s (fun t => d.says t (d.own p) x = Overlay.Says.silent)

/-- **One party can rest on another's layer.** At every state reached, the two
of them can, with no one else, bring it about that the first one's own layer
rests on the second one's.
Rests on: S36@1. -/
def CanRestOnAnother : Prop :=
  ∀ s, d.Reached s → ∀ p q, d.here s p → d.here s q →
    d.CanAlone (fun r => r = p ∨ r = q) s (fun t => d.own q ∈ d.below t (d.own p))

/-- **A party's thing can come into the common layer.** At every state
reached: she, together with those who may change the common layer at that
thing, can bring it about that the common layer says the value her own layer
says there.
Rests on: S27@1. -/
def CanMoveToGround : Prop :=
  ∀ s, d.Reached s → ∀ p x v, d.here s p → d.says s (d.own p) x = Overlay.Says.value v →
    d.CanAlone (fun r => r = p ∨ d.may s r Deed.change d.ground x) s
      (fun t => d.says t d.ground x = Overlay.Says.value v)

/-- **A change can be tried first.** At every state reached, for any thing and
value: those who may change the common layer can, alone, reach a state in
which some parties read the new value there, while the common layer says what
it said and every other party reads what she read.
Rests on: S46@1. -/
def CanBeTriedFirst : Prop :=
  ∀ s, d.Reached s → ∀ x (v : Overlay.Says w.Val), v ≠ Overlay.Says.silent →
    ∃ T : w.Party → Prop, (∃ p, T p) ∧
      d.CanAlone (fun r => ∃ y, d.may s r Deed.change d.ground y) s (fun t =>
        d.says t d.ground x = d.says s d.ground x ∧
        (∀ p, T p → d.reads t (d.own p) x = v) ∧
        (∀ q, ¬ T q → d.reads t (d.own q) x = d.reads s (d.own q) x))

/-! ## Who is shown what -/

/-- **She cannot tell.** Take two histories from inside that are the same but
for acts on this layer's line sent by others. If at no point of either she may
see anything of the layer, then after both she finds out the same: her reads,
the acts she is shown, and whether each act of her own would be heard. Since a
history holds every earlier moment, this covers reading as of an earlier
moment; since her reads go through whatever her layer rests on, it covers what
depends on what.
Rests on: S34@1, S55@1. -/
def CannotTell (p : w.Party) (L : w.Layer) : Prop :=
  ∀ h h', d.m.Inside h → d.m.Inside h' →
    SameBut (fun a => d.line a = L ∧ d.who a ≠ p) h h' →
    d.Along d.m.birth h (fun s => ∀ x, ¬ d.may s p Deed.see L x) →
    d.Along d.m.birth h' (fun s => ∀ x, ¬ d.may s p Deed.see L x) →
    d.SeesSame p (d.m.run d.m.birth h) (d.m.run d.m.birth h')

/-- **Nothing is exposed.** No party can tell what is in a layer she may not
see, for every party and every layer.
Rests on: S34@1. -/
def NothingExposed : Prop := ∀ p L, d.CannotTell p L

/-- **Shown only what is hers to see.** Always: a party is shown an act only if
she sent it, or she may see something of the layer whose line it is on, or it
is an ask put to a layer she answers for, or it names an act of her own.
Rests on: S34@1, S15@1, S33@1, S55@1. -/
def ShownOnlyIfHers : Prop :=
  d.Always fun s => ∀ p a, d.shown s p a →
    d.who a = p ∨ (∃ x, d.may s p Deed.see (d.line a) x) ∨
    (∃ L, d.asks a = some L ∧ d.answersFor s p L) ∨
    (∃ q, d.names a q ∧ d.who q = p)

/-- **Whoever answers for a layer sees all of it.** Always.
Rests on: S16@1. -/
def WhoAnswersSees : Prop :=
  d.Always fun s => ∀ p L, d.answersFor s p L → ∀ x, d.may s p Deed.see L x

/-! ## Asks and replies -/

/-- **She can always ask, alone.** At every state reached, a party that is
here has one act of her own, from inside, that puts an ask to the layer and is
heard. `to` says which layers: those her own layer rests on, any other layer,
or the code layer from one who answers for the common layer.
Rests on: S15@1, S14@1, S19@1, S20@1. -/
def CanAlwaysAsk (to : w.State → w.Party → w.Layer → Prop) : Prop :=
  ∀ s, d.Reached s → ∀ p L, d.here s p → d.ActsInside p → to s p L →
    ∃ a, d.m.inside a ∧ d.who a = p ∧ d.asks a = some L ∧ d.heard s a

/-- **An ask changes nothing.** Each act that is an ask: what every layer says,
what every read gives and who may what are as before. It is on the record and
that is all.
Rests on: S54@1. -/
def AskChangesNothing : Prop :=
  d.EachAct fun s a s' => d.asks a ≠ none →
    (∀ L x, d.says s' L x = d.says s L x) ∧
    (∀ p dd L x, d.may s' p dd L x ↔ d.may s p dd L x) ∧
    (∀ L x, d.reads s' L x = d.reads s L x)

/-- **A reply names its ask.** Each reply that is heard names the ask it
replies to, that ask is already on its line, and the sender answers for the
layer the ask was put to.
Rests on: S51@1, S17@1, S22@1, S23@1. -/
def ReplyNamesItsAsk : Prop :=
  d.EachAct fun s a _ => ∀ q k, d.replies a = some (q, k) → d.heard s a →
    d.names a q ∧ q ∈ d.record s (d.line q) ∧
    ∃ L, d.asks q = some L ∧ d.answersFor s (d.who a) L

/-- **Every ask can always be replied to, in each of the three kinds.** At
every state reached, for every ask on the record: some party that answers for
the asked layer has an act from inside that replies to it in that kind and is
heard. So an asked layer is never left with nobody inside to answer for it,
and an earlier reply does not close an ask.
Rests on: S52@1, S16@1, S17@1, S18@1, S20@1, S21@1. -/
def CanAlwaysReply : Prop :=
  ∀ s, d.Reached s → ∀ q L, q ∈ d.record s (d.line q) → d.asks q = some L →
    ∀ k : Reply w.Layer w.Thing,
      ∃ r, d.m.inside r ∧ d.answersFor s (d.who r) L ∧ d.replies r = some (q, k) ∧
        d.heard s r

/-- The weaker form: the same, only while some party inside answers for the
asked layer.
Rests on: S52@1. -/
def CanReplyWhileAnswered : Prop :=
  ∀ s, d.Reached s → ∀ q L, q ∈ d.record s (d.line q) → d.asks q = some L →
    (∃ p, d.ActsInside p ∧ d.answersFor s p L) →
    ∀ k : Reply w.Layer w.Thing,
      ∃ r, d.m.inside r ∧ d.answersFor s (d.who r) L ∧ d.replies r = some (q, k) ∧
        d.heard s r

/-- **An ask is shown to those who answer.** Each ask that is heard: after it,
every party that answers for the asked layer is shown it.
Rests on: S15@1, S19@1, S20@1. -/
def AskIsShown : Prop :=
  d.EachAct fun s a s' => ∀ L, d.asks a = some L → d.heard s a →
    ∀ p, d.answersFor s' p L → d.shown s' p a

/-- **What names an ask is shown to the asker.** Each act that is heard and
names an ask, a reply or a change that answers it: after it, the sender of the
ask is shown it. She does not ask again.
Rests on: S56@1, S20@1. -/
def AnswerIsShown : Prop :=
  d.EachAct fun s a s' => d.heard s a → ∀ q, d.names a q → d.asks q ≠ none →
    d.shown s' (d.who q) a

/-- **A refused act is raised.** Each act that is refused: after it, every
party that answers for the layer whose line it is on is shown it.
Rests on: S33@1. -/
def RefusedIsRaised : Prop :=
  d.EachAct fun s a s' => ¬ d.heard s a →
    ∀ p, d.answersFor s' p (d.line a) → d.shown s' p a

/-- **Asks and replies stay shown.** A party that is shown an ask or a reply is
shown it after every later history from inside.
Rests on: S23@1, S51@1, S21@1. -/
def RoadStaysShown : Prop :=
  ∀ s, d.Reached s → ∀ a p, (d.asks a ≠ none ∨ d.replies a ≠ none) → d.shown s p a →
    ∀ t, d.m.Reach s t → d.shown t p a

/-- **Passing down never comes back.** Each ask that is heard and was passed
down from an ask above it is put to a layer that no ask above it was put to,
and not to the layer that any ask above it came from. So a chain of asks is
no longer than the number of layers.
Rests on: S53@1. -/
def NoChainRevisits : Prop :=
  d.EachAct fun s a _ => d.heard s a → ∀ q, PassedFrom d a q →
    d.asks a ≠ d.asks q ∧ d.asks a ≠ some (d.line q)

/-! ## A design on trial: forms that only say what one design answers -/

/-- **Only people, agents and runs send from inside.** No act from inside is
sent under the software's name or by whoever deploys.
Rests on: S58@1, S43@1. -/
def InsideIsPeopleAgentsRuns : Prop :=
  ∀ a, d.m.inside a → d.kind (d.who a) ≠ Kind.software ∧ d.kind (d.who a) ≠ Kind.deployer

/-- **Only parties of one kind may.** Always: whoever may do this deed with one
of these things of the layer is of this kind.
Rests on: S10@1, S57@1. -/
def OnlyKindMay (k : Kind) (dd : Deed) (L : w.Layer) (X : w.Thing → Prop) : Prop :=
  d.Always fun s => ∀ p x, X x → d.may s p dd L x → d.kind p = k

/-- **Only parties of one kind change these things.** At every state reached,
any act at all that changes what the layer says at one of these things is sent
by a party of this kind.
Rests on: S61@1. -/
def OnlyKindChanges (k : Kind) (L : w.Layer) (X : w.Thing → Prop) : Prop :=
  ∀ s, d.Reached s → ∀ a x, X x → d.says (d.m.step s a) L x ≠ d.says s L x →
    d.kind (d.who a) = k

/-- **A "may" covers a whole layer.** Always: a party that may do a deed with
one thing of a layer may do it with every thing of that layer.
Rests on: S63@1. -/
def StandingIsWholeLayer : Prop :=
  d.Always fun s => ∀ p dd L x y, d.may s p dd L x → d.may s p dd L y

/-! ## A deploy: one design, then another, over the same sorts -/

/-- **A deploy keeps the old answers.** The first start is the same, and for
every act of the `old` kind the step and the verdict are the same in every
state. So a record of old acts, run again after the deploy, comes out as it
did.
Rests on: S66@1, S49@1, S9@1. -/
def KeepsOldAnswers (d' : Design w) (old : w.Act → Prop) : Prop :=
  d'.m.birth = d.m.birth ∧
  ∀ s a, old a → d'.m.step s a = d.m.step s a ∧ (d'.heard s a ↔ d.heard s a)

/-- **A deploy takes nothing from the inside.** Every act that could be sent
from inside before can be sent from inside after.
Rests on: S11@1, S9@1. -/
def TakesNothingFromInside (d' : Design w) : Prop :=
  ∀ a, d.m.inside a → d'.m.inside a

/-! ## Four small consequences

No proof is asked of this file. These four are here because each shows that
the forms say enough to be reasoned with, and each is a point that a finding
turns on. -/

/-- **Behind the wall.** If a layer changes only by one who may change it, and
no party that can send from inside ever may change a thing of it, then that
thing is, after every history from inside, as the first start left it. -/
theorem behind_the_wall (L : w.Layer) (x : w.Thing)
    (guard : d.OnlyWithStanding L)
    (nobody : d.Never fun s => ∃ a, d.m.inside a ∧ d.may s (d.who a) Deed.change L x) :
    d.Always fun s => d.says s L x = d.says d.m.birth L x := by
  intro s hs
  obtain ⟨h, hin, rfl⟩ := hs
  have hI : d.m.Invariant
      (fun t => d.Reached t ∧ d.says t L x = d.says d.m.birth L x) := by
    intro t a ht ha
    obtain ⟨hr, he⟩ := ht
    refine ⟨d.m.reach_trans hr (d.m.reach_step t a ha), ?_⟩
    apply Classical.byContradiction
    intro hne
    have hch : d.says (d.m.step t a) L x ≠ d.says t L x := by
      rw [he]
      exact hne
    exact nobody t hr ⟨a, ha, guard t hr a ha x hch⟩
  have key := d.m.invariant_run hI h d.m.birth ⟨d.m.reach_refl _, rfl⟩ hin
  exact key.2

/-- **Nobody raises herself.** Where a "may" is given only by one who holds
it, no act leaves its own sender with a "may" she did not have. -/
theorem nobody_raises_herself (given : d.GivenByAHolder) :
    d.EachAct fun s a s' => ∀ dd L x,
      d.may s' (d.who a) dd L x → d.may s (d.who a) dd L x := by
  intro s hs a ha dd L x hmay
  apply Classical.byContradiction
  intro hno
  exact hno (given s hs a ha (d.who a) dd L x hmay hno)

/-- **Those who may not, alone, never do and never come to.** Where a layer
changes only by one who may change it, and a "may" is given only by one who
holds it: take any parties of whom none may change a thing of the layer. No
history of their own acts changes what the layer says there, and after it none
of them may. "Changed only by one who may" does not give this by itself. -/
theorem outsiders_alone_never (L : w.Layer) (x : w.Thing)
    (guard : d.OnlyWithStanding L) (given : d.GivenByAHolder) (C : w.Party → Prop) :
    ∀ (h : List w.Act) (s : w.State), d.Reached s →
      (∀ p, C p → ¬ d.may s p Deed.change L x) → d.By C h →
      d.says (d.m.run s h) L x = d.says s L x ∧
        ∀ p, C p → ¬ d.may (d.m.run s h) p Deed.change L x := by
  intro h
  induction h with
  | nil =>
    intro s _ hC _
    exact ⟨rfl, hC⟩
  | cons a h ih =>
    intro s hs hC hby
    have ha : d.m.inside a ∧ C (d.who a) := hby a (by simp)
    have hno : ¬ d.may s (d.who a) Deed.change L x := hC _ ha.2
    have hsame : d.says (d.m.step s a) L x = d.says s L x := by
      apply Classical.byContradiction
      intro hne
      exact hno (guard s hs a ha.1 x hne)
    have hC' : ∀ p, C p → ¬ d.may (d.m.step s a) p Deed.change L x := by
      intro p hp hmay
      exact hno (given s hs a ha.1 p Deed.change L x hmay (hC p hp))
    have hs' : d.Reached (d.m.step s a) :=
      d.m.reach_trans hs (d.m.reach_step s a ha.1)
    have key := ih (d.m.step s a) hs' hC' (fun b hb => hby b (by simp [hb]))
    exact ⟨key.1.trans hsame, key.2⟩

/-- **An old record runs the same after a deploy** that keeps the old
answers. -/
theorem old_record_runs_the_same (d' : Design w) (old : w.Act → Prop)
    (keeps : d.KeepsOldAnswers d' old) :
    ∀ (h : List w.Act) (s : w.State), (∀ a ∈ h, old a) → d'.m.run s h = d.m.run s h := by
  intro h
  induction h with
  | nil =>
    intro s _
    rfl
  | cons a h ih =>
    intro s hold
    have ha : d'.m.step s a = d.m.step s a := (keeps.2 s a (hold a (by simp))).1
    show d'.m.run (d'.m.step s a) h = d.m.run (d.m.step s a) h
    rw [ha]
    exact ih (d.m.step s a) (fun b hb => hold b (by simp [hb]))

end Design

/-! ## One small design that answers the questions

The sketch of `SharedLane.lean`, given the answers. It is one layer with one
thing, and it keeps no record, so it is not a design that the forms about the
record or the asks can hold of. It is here to show that the structure can be
filled and that a consequence above applies to a design as it stands. -/

namespace Sketch

open Softland.SharedLane

/-- The sorts of the sketch. -/
abbrev sorts : Sorts where
  State := Shared
  Act := Sent
  Party := SharedLane.Party
  Layer := Unit
  Thing := Unit
  Val := Nat

/-- The sketch as a design: its one layer is the common layer, and a party
answers for it, may see, change and give in it exactly when it is one of the
owners. -/
def design (keeps : List SharedLane.Party → Bool) (birth : Shared) : Design sorts where
  m := machine keeps birth
  who := fun a => a.who
  kind := fun p =>
    match p with
    | SharedLane.Party.system => Kind.software
    | SharedLane.Party.person _ => Kind.person
  line := fun _ => ()
  names := fun _ _ => False
  heard := fun g a => a.who ∈ g.owners
  record := fun _ _ => []
  says := fun g _ _ => Overlay.Says.value g.setting
  below := fun _ _ => []
  reads := fun g _ _ => Overlay.Says.value g.setting
  ground := ()
  code := ()
  own := fun _ => ()
  here := fun _ _ => True
  may := fun g p _ _ _ => p ∈ g.owners
  cameFrom := fun _ _ _ _ _ _ => False
  lent := fun _ _ _ _ _ _ => False
  answersFor := fun g p _ => p ∈ g.owners
  asks := fun _ => none
  replies := fun _ => none
  shown := fun _ _ _ => False
  decidesBy := fun _ _ _ => False

/-- The sketch's layer changes only by one who may change it. -/
theorem guard (keeps : List SharedLane.Party → Bool) (birth : Shared) :
    (design keeps birth).OnlyWithStanding () := by
  intro s _ a _ x hx
  show a.who ∈ s.owners
  apply Classical.byContradiction
  intro hn
  apply hx
  show Overlay.Says.value (step keeps s a).setting = Overlay.Says.value s.setting
  rw [step_of_not_owner keeps s a hn]

/-- **The sketch's wall, from the theory.** Where the software's name alone
owns the layer, what the layer says is, after every history from inside, as
the first start left it. -/
theorem setting_stays (keeps : List SharedLane.Party → Bool) :
    (design keeps today).Always fun s =>
      (design keeps today).says s () () = (design keeps today).says today () () := by
  apply Design.behind_the_wall (design keeps today) () () (guard keeps today)
  intro s hs hex
  obtain ⟨a, ha, hmay⟩ := hex
  have hst : s = today := wall keeps today s hs
  have h1 : a.who ∈ s.owners := hmay
  rw [hst] at h1
  have h2 : a.who ≠ SharedLane.Party.system := ha
  simp [today] at h1
  exact h2 h1

/-- **The sketch is never left with nobody inside,** once its rule for ends
leaves an owner that someone inside can act as. -/
theorem someone_inside_may (keeps : List SharedLane.Party → Bool)
    (rule : LeavesAnActor keeps) :
    (design keeps mended).SomeoneInsideMay () := by
  intro s hs x
  obtain ⟨p, hp, hne⟩ := someone_can_act keeps rule mended s hs
  exact ⟨p, ⟨⟨p, Act.setting 0⟩, hne, rfl⟩, trivial, hp⟩

end Sketch

end Softland.Theory
