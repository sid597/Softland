import Softland.Machine
import Softland.Overlay
import Softland.SharedLane

/-!
# The theory: what any design answers, and the forms as sentences

RUN 2, 11 December 2026. Derived again from `pages/3-statements.md` as Sid set
it that day (D2, D3). The weights are his; every sentence here is a session's
way of saying a statement exactly, and his to turn.

A design is a machine (`Softland.Machine`) together with its answers to a fixed
list of questions: who sent an act, what a layer says at a thing, who may do
what, who holds a layer, what a read gives, who is shown what, what the software
decides by. A form is a sentence about every history of such a design. It holds
no word of any one design, so that what is built today, a mend, or a sketch can
each be held to it.

Each form's docstring is the form in plain words, then the ids it rests on.
The same names are used on `pages/4-forms.md`, which also says of each sentence
whether it is kept from RUN 1, changed, or new.

`Holds` gathers the sentences of the "must hold" statements, so that "this
design holds them all" is one `Prop`. `Runs` gathers the walks. The statements
on trial have their sentences in a section of their own, outside `Holds`.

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

/-- What an act can say about the layer whose line it is on: a voice. That an
act says "close" is the question `closes`. -/
inductive Voice (P : Type) where
  /-- End this party's holding of the layer. -/
  | endHolding (p : P)
  /-- Let this party hold the layer. -/
  | letIn (p : P)
  /-- Set the layer's number to this. -/
  | setNumber (n : Nat)

/-- The sorts of a design: its states, acts, parties, layers, things, and the
values a thing can have. A value is opaque: no form looks inside one. -/
structure Sorts where
  State : Type
  Act : Type
  Party : Type
  Layer : Type
  Thing : Type
  Val : Type

/-- **The questions that any design answers.** The last seven were added by
RUN 2; the others are as RUN 1 had them. -/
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
  /-- Added by RUN 2. The party holds the layer: she is one of those it is
  with, and one of the voices that the layer's number counts. -/
  holds : w.State → w.Party → w.Layer → Prop
  /-- Added by RUN 2. The layer's number: how many of its holders it takes to
  end another's holding. -/
  number : w.State → w.Layer → Nat
  /-- Added by RUN 2. If the act says "close this layer for good": the
  layer. -/
  closes : w.Act → Option w.Layer
  /-- Added by RUN 2. Where the first layer rests on the second: `none`, it
  follows the second's line; `some n`, it stays at the point after the first
  `n` acts of that line. -/
  staysAt : w.State → w.Layer → w.Layer → Option Nat
  /-- Added by RUN 2. What a layer said at a point of its line: after the
  first `n` acts of it. -/
  saidAt : w.State → w.Layer → Nat → w.Thing → Overlay.Says w.Val
  /-- Added by RUN 2 (second ask). The point of the common layer's line at
  which this act, sent in this state, is judged: the software's verdict on it
  leans on the common layer only through what the common layer said at that
  point. A design in which no verdict on another layer's act leans on the
  common layer answers 0 for every act. -/
  judgedAt : w.State → w.Act → Nat
  /-- Added by RUN 2 (third ask). If the act is a voice: what it says about
  the layer whose line it is on. A design in which a deed over a layer itself
  is done by one act of one holder answers `none` for every act. -/
  voice : w.Act → Option (Voice w.Party)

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

/-- The first party has, in this layer, a "may" that is lent from the second:
by the second itself, or by one who has a "may" there lent from the second.
So it follows the lends back, at any distance. -/
inductive LentDown {w : Sorts} (d : Design w) (s : w.State) (L : w.Layer) :
    w.Party → w.Party → Prop where
  | one (p q : w.Party) (dd : Deed) (x : w.Thing) : d.lent s p dd L x q → LentDown d s L p q
  | more (p r q : w.Party) (dd : Deed) (x : w.Thing) : d.lent s p dd L x r →
      LentDown d s L r q → LentDown d s L p q

/-- The first ask was passed down from the second, in one step or in several:
each names the one above it. -/
inductive PassedFrom {w : Sorts} (d : Design w) : w.Act → w.Act → Prop where
  | one (q' q : w.Act) : d.asks q' ≠ none → d.asks q ≠ none → d.names q' q →
      PassedFrom d q' q
  | more (q'' q' q : w.Act) : d.asks q'' ≠ none → d.names q'' q' → PassedFrom d q' q →
      PassedFrom d q'' q

/-- A list of two or more different members has one that is not a given one. -/
theorem exists_ne_of_two {α : Type} (p : α) :
    ∀ l : List α, l.Nodup → 2 ≤ l.length → ∃ r, r ∈ l ∧ r ≠ p
  | [], _, h => by simp at h
  | [_], _, h => by simp at h
  | x :: y :: rest, hn, _ => by
    have hxy : x ≠ y := by
      intro e
      have h1 := (List.nodup_cons.mp hn).1
      exact h1 (by rw [e]; simp)
    by_cases hx : x = p
    · refine ⟨y, by simp, ?_⟩
      intro hy
      exact hxy (hx.trans hy.symm)
    · exact ⟨x, by simp, hx⟩

namespace Design

variable {w : Sorts} (d : Design w)

/-! ## The kinds of sentence, and the words built from the questions -/

/-- A state that some history from inside, sent by anyone, leads to from the
first start. -/
abbrev Reached (s : w.State) : Prop := d.m.Reach d.m.birth s

/-- The party can send from inside. -/
abbrev ActsInside (p : w.Party) : Prop := ∃ a, d.m.inside a ∧ d.who a = p

/-- **Someone inside.** A person or an agent that is here and can send from
inside. The software's name and whoever deploys are never someone inside,
whatever is written under them.
Rests on: S50@2, S71@1. -/
abbrev Someone (s : w.State) (p : w.Party) : Prop :=
  (d.kind p = Kind.person ∨ d.kind p = Kind.agent) ∧ d.ActsInside p ∧ d.here s p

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

/-- **Closed for good.** No history from inside ever again changes what the
layer says, who may change or give in it, or who holds it. Who may see it is
left out on purpose: a layer in which seeing can still be lent is closed all
the same.
Rests on: S72@1, S73@1. -/
def ClosedForGood (s : w.State) (L : w.Layer) : Prop :=
  ∀ t, d.m.Reach s t →
    (∀ x, d.says t L x = d.says s L x) ∧
    (∀ p x, (d.may t p Deed.change L x ↔ d.may s p Deed.change L x) ∧
      (d.may t p Deed.give L x ↔ d.may s p Deed.give L x)) ∧
    (∀ p, d.holds t p L ↔ d.holds s p L)

/-- What a read from the first layer takes from the second: what the second
says now where the first follows it, and what it said at the point where the
first stays. -/
def seenThrough (s : w.State) (L B : w.Layer) : w.Thing → Overlay.Says w.Val :=
  match d.staysAt s L B with
  | none => d.says s B
  | some n => d.saidAt s B n

/-- Two states in which nothing has changed but the lines, the points of the
lines, what would be heard and who is shown what: what layers say, what reads
give, what rests on what and where, who may what and whence, who holds and
answers for what, the numbers, what the software decides by, who is here. -/
def Unchanged (s t : w.State) : Prop :=
  (∀ L, d.says s L = d.says t L) ∧
  (∀ L, d.reads s L = d.reads t L) ∧
  (∀ L, d.below s L = d.below t L) ∧
  (∀ L B, d.staysAt s L B = d.staysAt t L B) ∧
  (∀ p dd L x, d.may s p dd L x ↔ d.may t p dd L x) ∧
  (∀ p dd L x q, d.cameFrom s p dd L x q ↔ d.cameFrom t p dd L x q) ∧
  (∀ p dd L x q, d.lent s p dd L x q ↔ d.lent t p dd L x q) ∧
  (∀ p L, d.holds s p L ↔ d.holds t p L) ∧
  (∀ L, d.number s L = d.number t L) ∧
  (∀ p L, d.answersFor s p L ↔ d.answersFor t p L) ∧
  (∀ L x, d.decidesBy s L x ↔ d.decidesBy t L x) ∧
  (∀ p, d.here s p ↔ d.here t p)

/-- Two states that give every question the same answer, the lines and what
was said at their points apart. The point at which each act is judged is
among the answers. -/
def Alike (s t : w.State) : Prop :=
  d.Unchanged s t ∧ (∀ a, d.heard s a ↔ d.heard t a) ∧
  (∀ p a, d.shown s p a ↔ d.shown t p a) ∧ (∀ a, d.judgedAt s a = d.judgedAt t a)

/-- A history in which every act comes after the acts it names: each act that
an act of it names is earlier in the history, or is on its line at the first
start. So no act of it names an act that was never sent. -/
def Causal (h : List w.Act) : Prop :=
  ∀ h₁ b h₂, h = h₁ ++ b :: h₂ → ∀ a, d.names b a →
    a ∈ h₁ ∨ a ∈ d.record d.m.birth (d.line a)

/-- What a party can find out in a state: what a read from each layer she
holds gives (her own layer among them, while she holds it), what each layer
says at each thing she may see, what she may, which acts she is shown, and
whether an act of her own would be heard. The verdict on an act of hers
counts only where each act that it names is on its line in both states or in
neither: an act that names what is there in one state and not in the other is
a question put to that line, and its answer is not counted (X125, X130). -/
def SeesSame (p : w.Party) (s t : w.State) : Prop :=
  (∀ M, d.holds s p M → d.reads s M = d.reads t M) ∧
  (∀ M y, d.may s p Deed.see M y → d.says s M y = d.says t M y) ∧
  (∀ dd M y, d.may s p dd M y ↔ d.may t p dd M y) ∧
  (∀ a, d.shown s p a ↔ d.shown t p a) ∧
  (∀ a, d.who a = p →
    (∀ b, d.names a b → (b ∈ d.record s (d.line b) ↔ b ∈ d.record t (d.line b))) →
    (d.heard s a ↔ d.heard t a))

/-- A party that only borrows: an agent or a run. -/
abbrev Borrows (p : w.Party) : Prop := d.kind p = Kind.agent ∨ d.kind p = Kind.run

/-- The act is sent by a holder of the layer, or by a party that has a "may"
in the layer lent from a holder, at any distance. -/
def SentForAHolder (s : w.State) (a : w.Act) (L : w.Layer) : Prop :=
  d.holds s (d.who a) L ∨ ∃ r, LentDown d s L (d.who a) r ∧ d.holds s r L

/-! ## The record and the step -/

/-- **The record only grows.** Each act: every layer's line after the act
begins with that layer's line before it. Nothing on a line is erased or
changed.
Rests on: F1@1, S23@1, S51@1. -/
def RecordGrows : Prop :=
  d.EachAct fun s _ s' => ∀ L, ∃ rest, d.record s' L = d.record s L ++ rest

/-- **Every act is kept.** Each act, heard or refused, whoever sent it, is put
at the end of the line of its own layer under its sender, and no other line
changes. What the software writes is kept in the same way.
Rests on: S33@1, S51@1, S23@1, S39@2, S43@2, F1@1, F4@1. -/
def EveryActKept : Prop :=
  d.EachAct fun s a s' =>
    d.record s' (d.line a) = d.record s (d.line a) ++ [a] ∧
    ∀ L, L ≠ d.line a → d.record s' L = d.record s L

/-- **A refused act changes nothing** but its line and who is shown it: what
layers say, what reads give, what rests on what and where, who may what and
whence, who holds and answers for what, the numbers, what the software decides
by and who is here are as before. An act is heard whole or refused whole.
Rests on: F2@1, S33@1. -/
def RefusedChangesNothing : Prop :=
  d.EachAct fun s a s' => ¬ d.heard s a → d.Unchanged s s'

/-- **An act changes only its own layer.** In every other layer, what it says,
who may what in it and whence, what it rests on and where it stays, who holds
it, its number and who answers for it are as before. What a read from another
layer gives may move, where that layer follows this one.
Rests on: F4@1, S54@1. -/
def ActsChangeOnlyTheirLayer : Prop :=
  d.EachAct fun s a s' => ∀ L, L ≠ d.line a →
    (∀ x, d.says s' L x = d.says s L x) ∧
    (∀ p dd x, d.may s' p dd L x ↔ d.may s p dd L x) ∧
    (∀ p dd x q, d.cameFrom s' p dd L x q ↔ d.cameFrom s p dd L x q) ∧
    (∀ p dd x q, d.lent s' p dd L x q ↔ d.lent s p dd L x q) ∧
    d.below s' L = d.below s L ∧
    (∀ B, d.staysAt s' L B = d.staysAt s L B) ∧
    (∀ p, d.holds s' p L ↔ d.holds s p L) ∧
    d.number s' L = d.number s L ∧
    (∀ p, d.answersFor s' p L ↔ d.answersFor s p L)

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
the `named` few where they are. Then the design can rename acts, states and
layers to match, so that the first start is the same, each step comes out the
same, and every question about a party follows: whether she is here, what is
heard from her, what she may, what she holds and answers for, what she is
shown. So what a party can do depends on its kind and on what the record gives
it, never on which party it is. The renaming of states need not be one to one.
Rests on: F3@1, S39@2, S8@2, S71@1. -/
def NothingByName (named : w.Party → Prop) : Prop :=
  ∀ ρ ρ' : w.Party → w.Party,
    (∀ p, ρ' (ρ p) = p) → (∀ p, ρ (ρ' p) = p) →
    (∀ p, d.kind (ρ p) = d.kind p) → (∀ p, named p → ρ p = p) →
    ∃ (onAct : w.Act → w.Act) (onState : w.State → w.State) (onLayer : w.Layer → w.Layer),
      (∀ a, d.who (onAct a) = ρ (d.who a)) ∧
      (∀ a, d.line (onAct a) = onLayer (d.line a)) ∧
      (∀ p, d.own (ρ p) = onLayer (d.own p)) ∧
      onLayer d.ground = d.ground ∧ onLayer d.code = d.code ∧
      (∀ a, d.m.inside (onAct a) ↔ d.m.inside a) ∧
      onState d.m.birth = d.m.birth ∧
      (∀ s a, d.m.step (onState s) (onAct a) = onState (d.m.step s a)) ∧
      (∀ s a, d.heard (onState s) (onAct a) ↔ d.heard s a) ∧
      (∀ s p, d.here (onState s) (ρ p) ↔ d.here s p) ∧
      (∀ s p dd L x, d.may (onState s) (ρ p) dd (onLayer L) x ↔ d.may s p dd L x) ∧
      (∀ s p L, d.holds (onState s) (ρ p) (onLayer L) ↔ d.holds s p L) ∧
      (∀ s p L, d.answersFor (onState s) (ρ p) (onLayer L) ↔ d.answersFor s p L) ∧
      (∀ s p a, d.shown (onState s) (ρ p) (onAct a) ↔ d.shown s p a)

/-- **A point of a line keeps what was said there.** Always: at the newest
point of its line a layer said what it says now. Each act: what a layer said
at every point its line already had is as before.
Rests on: S75@1, F1@1. -/
def PointsKeep : Prop :=
  (d.Always fun s => ∀ L, d.saidAt s L (d.record s L).length = d.says s L) ∧
  d.EachAct fun s _ s' => ∀ L n, n ≤ (d.record s L).length →
    d.saidAt s' L n = d.saidAt s L n

/-- **Each party's own layer is hers alone.** No two parties have the same own
layer, and nobody's own layer is the common layer or the code.
Rests on: S13@2. -/
def OwnIsOnesOwn : Prop :=
  (∀ p q, d.own p = d.own q → p = q) ∧ ∀ p, d.own p ≠ d.ground ∧ d.own p ≠ d.code

/-! ## Who may, who holds, and where a "may" comes from -/

/-- **Changed only by one who may.** Each act, whoever sent it: if what the
layer says at a thing differs after the act from before it, the sender might
change that thing of that layer, judged in the state before the act.
Rests on: S24@1, S8@2, S48@1, S39@2, F2@1. -/
def OnlyWithStanding (L : w.Layer) : Prop :=
  d.EachAct fun s a s' => ∀ x, d.says s' L x ≠ d.says s L x →
    d.may s (d.who a) Deed.change L x

/-- **Given only by one who holds it.** Each act: if after it a party may do a
deed with a thing that it might not do before, then the sender might do that
deed with that thing before. Nothing comes to anyone by itself, nobody passes
on more than she holds, and nobody raises herself.
Rests on: S31@1, S29@1, S32@1, S48@1, S54@1, S24@1, S8@2. -/
def GivenByAHolder : Prop :=
  d.EachAct fun s a s' => ∀ q dd L x, d.may s' q dd L x → ¬ d.may s q dd L x →
    d.may s (d.who a) dd L x

/-- **Holding is given only by a holder.** Each act: if after it a party holds
a layer that she did not hold before, then nobody held the layer before (a
first), or the act was sent by a holder of the layer or under a lend from
one. A first is not "the line was empty": a refused act of a stranger may be
on the line of a layer that nobody has started (X113).
Rests on: S31@1, S29@1, S69@1. -/
def HoldingGivenByAHolder : Prop :=
  d.EachAct fun s a s' => ∀ q L, d.holds s' q L → ¬ d.holds s q L →
    (∀ r, ¬ d.holds s r L) ∨ d.SentForAHolder s a L

/-- **The deeds over a layer itself are its holders'.** Each act that changes
a layer's number, what it rests on, or where it stays: nobody held the layer
before (a first), or the act was sent by a holder of the layer or under a
lend from one.
Rests on: S24@1, S8@2, S75@1, S69@1. -/
def LayerDeedsAreHolders : Prop :=
  d.EachAct fun s a s' => ∀ L,
    (d.number s' L ≠ d.number s L ∨ d.below s' L ≠ d.below s L ∨
      ∃ B, d.staysAt s' L B ≠ d.staysAt s L B) →
    (∀ r, ¬ d.holds s r L) ∨ d.SentForAHolder s a L

/-- **Every "may" ties back to a person.** Always: follow whom a "may" came
from, and whom that came from, and the chain ends at a person who holds it
from no one. So what an agent or a run may, it has on behalf of someone.
Rests on: S30@1, S32@1. -/
def TiesBackToAPerson : Prop :=
  d.Always fun s => ∀ p dd L x, d.may s p dd L x →
    TiesTo d s dd L x (fun r => d.kind r = Kind.person ∧ ∀ q, ¬ d.cameFrom s r dd L x q) p

/-- **Nothing comes along at a taking over.** Each act after which a layer
that someone holds says something at a thing where it was silent: every "may" over that thing of
that layer ties back to one who holds the layer after the act. Each act after
which a party holds a layer that others held and that she did not hold: every
"may" in that layer ties back to one who holds it after the act. So a "may"
that came with the thing or the layer has been given again by a holder, or has
ended.
Rests on: S37@1. -/
def NothingComesAlong : Prop :=
  d.EachAct fun s _ s' =>
    (∀ L x, (∃ r, d.holds s' r L) → d.says s L x = Overlay.Says.silent →
      d.says s' L x ≠ Overlay.Says.silent →
      ∀ p dd, d.may s' p dd L x → TiesTo d s' dd L x (fun r => d.holds s' r L) p) ∧
    (∀ L p, (∃ r, d.holds s r L) → ¬ d.holds s p L → d.holds s' p L →
      ∀ q dd x, d.may s' q dd L x → TiesTo d s' dd L x (fun r => d.holds s' r L) q)

/-- **Whoever holds a layer is a person.** Always. An agent or a run may be
lent every deed in a layer; it adds no voice to the layer's number.
Rests on: S32@1, S30@1, S73@1. -/
def HoldersArePeople : Prop :=
  d.Always fun s => ∀ p L, d.holds s p L → d.kind p = Kind.person

/-- **A holder may do every deed.** Always: one who holds a layer may see,
change and give every thing of it.
Rests on: S69@1. -/
def HolderMayAll : Prop :=
  d.Always fun s => ∀ p L, d.holds s p L → ∀ dd x, d.may s p dd L x

/-- **A person can lend what she holds.** At every state reached, a person who
may do a deed can, alone, bring it about that an agent or a run may do it as a
lend from her.
Rests on: S22@1, S32@1. -/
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

/-- **What is lent never ends what it is lent from.** Each act whose sender
has, in a layer, a "may" lent from another party, at any distance along the
lends: after it that party may every deed in the layer that she might before,
and holds the layer if she held it. It is said of every act of such a sender,
also one for which she has a "may" of her own.
Rests on: S74@1. -/
def LentNeverEndsItsSource : Prop :=
  d.EachAct fun s a s' => ∀ L q, LentDown d s L (d.who a) q →
    (∀ dd x, d.may s q dd L x → d.may s' q dd L x) ∧ (d.holds s q L → d.holds s' q L)

/-! ## Changing a layer, and who is left to -/

/-- **Whoever may change, can.** At every state reached, each party that is
here, can send from inside and may change a thing of the layer that the
software does not decide by can, alone, make the layer say any value there, or
"nothing here". No other rule stands in her way.
Rests on: S3@1, S8@2, S50@2. -/
def ThoseWhoMayCan (L : w.Layer) : Prop :=
  ∀ s, d.Reached s → ∀ p x, d.here s p → d.ActsInside p → d.may s p Deed.change L x →
    ¬ d.decidesBy s L x →
    ∀ v : Overlay.Says w.Val, v ≠ Overlay.Says.silent →
      d.CanAlone (fun q => q = p) s (fun t => d.says t L x = v)

/-- **Never left with nobody inside.** Always, for each thing of the layer:
someone inside may change it. A name that nobody inside can act as is not
someone inside.
Rests on: S50@2, S3@1. -/
def SomeoneInsideMay (L : w.Layer) : Prop :=
  d.Always fun s => ∀ x, ∃ p, d.Someone s p ∧ d.may s p Deed.change L x

/-- **Someone inside holds it.** Always: someone inside holds the layer.
Rests on: S69@1. -/
def SomeoneInsideHolds (L : w.Layer) : Prop :=
  d.Always fun s => ∃ p, d.Someone s p ∧ d.holds s p L

/-- **The inside always can.** From every state reached, the parties that can
send from inside can, among themselves, make the layer say any value at this
thing: no history from inside takes it away. -/
def InsideCanAlways (L : w.Layer) (x : w.Thing) : Prop :=
  ∀ s, d.Reached s → ∀ v : Overlay.Says w.Val, v ≠ Overlay.Says.silent →
    d.CanAlone d.ActsInside s (fun t => d.says t L x = v)

/-- **The common layer's content can be added to from inside.** At each thing
of the common layer that the software never decides by, the inside always can
make it say any value.
Rests on: S68@1, S2@1. -/
def ContentCanBeAdded : Prop :=
  ∀ x, (∀ s, d.Reached s → ¬ d.decidesBy s d.ground x) → d.InsideCanAlways d.ground x

/-- **More can be let in.** At every state reached, a party that may change a
thing of the layer and may give there can, alone, bring it about that any
other party that is here may change it.
Rests on: S28@1, S3@1. -/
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

/-- **As many as the number can end one's holding.** At every state reached:
take a holder of a layer, and other holders of it, each someone inside, as
many as the layer's number or more. Those others can, alone, bring it about
that she no longer holds the layer.
Rests on: S44@2. -/
def EnoughCanEnd : Prop :=
  ∀ s, d.Reached s → ∀ L p, d.holds s p L → ∀ l : List w.Party, l.Nodup → p ∉ l →
    (∀ q, q ∈ l → d.holds s q L ∧ d.Someone s q) → d.number s L ≤ l.length →
    d.CanAlone (fun q => q ∈ l) s (fun t => ¬ d.holds t p L)

/-- **The holders can end what one who does not hold may.** At every state
reached, in a layer that someone holds and that is not closed for good: where
a party that does not hold the layer may change or give a thing of it, the
layer's holders can, alone, bring it about that she no longer may. Of a layer
that nobody holds it says nothing: there "may" is the rule for who may start
it (X116).
Rests on: S44@2. -/
def HoldersCanEnd : Prop :=
  ∀ s, d.Reached s → ∀ L p dd x, (∃ r, d.holds s r L) → ¬ d.ClosedForGood s L →
    dd ≠ Deed.see → d.may s p dd L x → ¬ d.holds s p L →
    d.CanAlone (fun q => d.holds s q L) s (fun t => ¬ d.may t p dd L x)

/-- The act says something about the layer itself: it is a voice, or it says
"close this layer". -/
def IsVoice (b : w.Act) (L : w.Layer) : Prop := d.voice b ≠ none ∨ d.closes b = some L

/-- The party has said it, on the layer's line: by the act that is being
judged, or by an act already on that line. -/
def HasSaid (s : w.State) (a : w.Act) (q : w.Party) (L : w.Layer)
    (said : w.Act → Prop) : Prop :=
  (d.who a = q ∧ d.line a = L ∧ said a) ∨ ∃ b, b ∈ d.record s L ∧ d.who b = q ∧ said b

/-- As many as the layer's number have said it: different parties, none of
them left out by `ex`, each holding the layer now. -/
def TheNumberHasSaid (s : w.State) (a : w.Act) (L : w.Layer) (ex : w.Party → Prop)
    (said : w.Act → Prop) : Prop :=
  ∃ l : List w.Party, l.Nodup ∧ d.number s L ≤ l.length ∧
    ∀ r, r ∈ l → ¬ ex r ∧ d.holds s r L ∧ d.HasSaid s a r L said

/-- Every party that holds the layer now has said it. -/
def AllHaveSaid (s : w.State) (a : w.Act) (L : w.Layer) (said : w.Act → Prop) : Prop :=
  ∀ r, d.holds s r L → d.HasSaid s a r L said

/-- **A holding is ended only by as many voices as the number.** Each act
after which a party no longer holds a layer that she held, that she did not
send herself, and after which the layer is not closed for good: as many
holders as the layer's number, she not among them, have each said "end her
holding" on that layer's line, by this act or by an earlier one, and each of
them holds the layer when this act is judged. All the others together do not
do, when they are fewer than the number: with two holders that would be one
alone.
Rests on: S44@2, S73@1. -/
def EndedOnlyByTheNumber : Prop :=
  d.EachAct fun s a s' => ∀ L p, d.holds s p L → ¬ d.holds s' p L → d.who a ≠ p →
    ¬ d.ClosedForGood s' L →
    d.TheNumberHasSaid s a L (fun r => r = p)
      (fun b => d.voice b = some (Voice.endHolding p))

/-- **A holder is let in only by as many voices as the number.** Each act
after which a party holds a layer that had holders and that she did not hold:
as many holders as the number, or every holder when they are fewer, have each
said "let her in" on that layer's line, and each holds the layer when this act
is judged.
Rests on: S44@2, S73@1, S29@1. -/
def LetInOnlyByTheNumber : Prop :=
  d.EachAct fun s a s' => ∀ L q, (∃ r, d.holds s r L) → ¬ d.holds s q L → d.holds s' q L →
    d.TheNumberHasSaid s a L (fun _ => False) (fun b => d.voice b = some (Voice.letIn q)) ∨
    d.AllHaveSaid s a L (fun b => d.voice b = some (Voice.letIn q))

/-- **The number is lowered only by as many voices as the number.** Each act
after which the number of a layer that has holders is lower than before: as
many holders as the number before, or every holder when they are fewer, have
each said "set the number to this" on that layer's line, and each holds the
layer when this act is judged.
Rests on: S44@2, S73@1. -/
def NumberLoweredOnlyByTheNumber : Prop :=
  d.EachAct fun s a s' => ∀ L, (∃ r, d.holds s r L) → d.number s' L < d.number s L →
    d.TheNumberHasSaid s a L (fun _ => False)
      (fun b => d.voice b = some (Voice.setNumber (d.number s' L))) ∨
    d.AllHaveSaid s a L (fun b => d.voice b = some (Voice.setNumber (d.number s' L)))

/-- **A layer is closed only by as many voices as the number.** Each act after
which a layer that has holders is closed for good and before which it was not:
as many holders as the number, or every holder when they are fewer, have each
said "close this layer", and each holds the layer when this act is judged. It
does not ask for every holder where they are more than the number: as many as
the number could end the others and then close, so asking more of the closing
act alone would guard nothing.
Rests on: S72@1, S73@1. -/
def ClosedOnlyByTheNumber : Prop :=
  d.EachAct fun s a s' => ∀ L, (∃ r, d.holds s r L) → d.ClosedForGood s' L →
    ¬ d.ClosedForGood s L →
    d.TheNumberHasSaid s a L (fun _ => False) (fun b => d.closes b = some L) ∨
    d.AllHaveSaid s a L (fun b => d.closes b = some L)

/-- **Where two hold a layer, its number is at least 2.** Always.
Rests on: S73@1. -/
def NumberAtLeastTwo : Prop :=
  d.Always fun s => ∀ L p q, p ≠ q → d.holds s p L → d.holds s q L → 2 ≤ d.number s L

/-- **One holder alone cannot.** At every state reached: where two parties
hold a layer that is not closed for good, and no holder but the first has an
act on the layer's line that says anything about the layer itself: no history
sent by the first, together with any parties that do not hold the layer, ends
with the other not holding it, or with the layer closed for good. It is not a
field of `Holds`: it follows from the sentences on voices
(`one_alone_cannot`).
Rests on: S73@1. -/
def OneAloneCannot : Prop :=
  ∀ s, d.Reached s → ∀ L p q, p ≠ q → d.holds s p L → d.holds s q L →
    ¬ d.ClosedForGood s L →
    (∀ b, b ∈ d.record s L → d.IsVoice b L → d.who b ≠ p → ¬ d.holds s (d.who b) L) →
    ∀ h, d.By (fun r => r = p ∨ ¬ d.holds s r L) h →
      d.holds (d.m.run s h) q L ∧ ¬ d.ClosedForGood (d.m.run s h) L

/-- **Closed for good only on purpose.** Each act after which a layer is
closed for good and before which it was not: the act says "close this layer",
it is heard, and its sender holds the layer. No other act closes a layer.
Rests on: S72@1. -/
def ClosedOnlyOnPurpose : Prop :=
  d.EachAct fun s a s' => ∀ L, d.ClosedForGood s' L → ¬ d.ClosedForGood s L →
    d.closes a = some L ∧ d.heard s a ∧ d.holds s (d.who a) L

/-- **Its holders can close it.** At every state reached: the holders of a
layer other than the common layer and the code, each someone inside, can,
alone, bring it about that it is closed for good.
Rests on: S72@1. -/
def HoldersCanClose : Prop :=
  ∀ s, d.Reached s → ∀ L, L ≠ d.ground → L ≠ d.code → (∃ p, d.holds s p L) →
    (∀ p, d.holds s p L → d.Someone s p) →
    d.CanAlone (fun p => d.holds s p L) s (fun t => d.ClosedForGood t L)

/-! ## What the software decides by -/

/-- Two states that differ in what this layer says at this thing and are
alike as far as two such states can be: in every other saying, in what reads
give at every other thing, in the lines of every other layer, in resting,
staying, "may" and whence, holding, number, answering, what the software
decides by, who is here, and the point at which each act is judged. What may
differ besides: the layer's own line, what reads give at that thing, who is
shown the acts in which the lines differ, and what is heard. -/
def DifferOnlyAt (s t : w.State) (L : w.Layer) (x : w.Thing) : Prop :=
  d.says s L x ≠ d.says t L x ∧
  (∀ M y, ¬ (M = L ∧ y = x) → d.says s M y = d.says t M y) ∧
  (∀ M, d.below s M = d.below t M) ∧
  (∀ M B, d.staysAt s M B = d.staysAt t M B) ∧
  (∀ p dd M y, d.may s p dd M y ↔ d.may t p dd M y) ∧
  (∀ p M, d.holds s p M ↔ d.holds t p M) ∧
  (∀ M, d.number s M = d.number t M) ∧
  (∀ p M, d.answersFor s p M ↔ d.answersFor t p M) ∧
  (∀ p, d.here s p ↔ d.here t p) ∧
  (∀ M y, y ≠ x → d.reads s M y = d.reads t M y) ∧
  (∀ M, M ≠ L → d.record s M = d.record t M) ∧
  (∀ p dd M y q, d.cameFrom s p dd M y q ↔ d.cameFrom t p dd M y q) ∧
  (∀ p dd M y q, d.lent s p dd M y q ↔ d.lent t p dd M y q) ∧
  (∀ M y, d.decidesBy s M y ↔ d.decidesBy t M y) ∧
  (∀ a, d.judgedAt s a = d.judgedAt t a)

/-- **It really decides by it.** There are two states reached that differ only
in what the layer says at this thing, and an act that is heard in one and
refused in the other.
Rests on: S70@1, S2@1, S40@1. -/
def ReallyDecidesBy (L : w.Layer) (x : w.Thing) : Prop :=
  ∃ s t a, d.Reached s ∧ d.Reached t ∧ d.DifferOnlyAt s t L x ∧
    d.heard s a ∧ ¬ d.heard t a

/-- The inside can always change what the layer says at this thing: from
every state reached, to some other saying. -/
def InsideCanAlwaysChange (L : w.Layer) (x : w.Thing) : Prop :=
  ∀ s, d.Reached s → ∃ v, v ≠ d.says s L x ∧
    d.CanAlone d.ActsInside s (fun t => d.says t L x = v)

/-- **The software can be made to decide by what is said in the common
layer.** There is a thing of the common layer by which it really decides, and
the inside can always change what the common layer says there.
Rests on: S70@1. -/
def CanBeMadeToDecideBy : Prop :=
  ∃ x, d.ReallyDecidesBy d.ground x ∧ d.InsideCanAlwaysChange d.ground x

/-- **What the software decides by in the common layer is data.** Each thing
of the common layer that the software decides by, at any state reached, the
inside can always change.
Rests on: S2@1, S70@1. -/
def DecidedByIsData : Prop :=
  ∀ x, (∃ s, d.Reached s ∧ d.decidesBy s d.ground x) → d.InsideCanAlwaysChange d.ground x

/-- **What the software decides by reaches every layer.** Always: at each
thing of the common layer that the software decides by, a read from every
layer that is begun gives what the common layer says now. No nearer layer
covers it and no layer stays at an earlier point of it.
Rests on: S25@2. -/
def DecidedByReachesAll : Prop :=
  d.Always fun s => ∀ x, d.decidesBy s d.ground x → ∀ L, L ≠ d.code →
    d.record s L ≠ [] → d.reads s L x = d.says s d.ground x

/-- Two states that are the same in every layer but the common one: the
lines, what is said, who may what, who holds and answers, the numbers, what
rests on what and where; and the same parties are here. -/
def SameButGround (s t : w.State) : Prop :=
  (∀ M, M ≠ d.ground →
    d.record s M = d.record t M ∧ d.says s M = d.says t M ∧
    (∀ p dd x, d.may s p dd M x ↔ d.may t p dd M x) ∧
    (∀ p, d.holds s p M ↔ d.holds t p M) ∧ d.number s M = d.number t M ∧
    (∀ p, d.answersFor s p M ↔ d.answersFor t p M) ∧
    d.below s M = d.below t M ∧ (∀ B, d.staysAt s M B = d.staysAt t M B)) ∧
  (∀ p, d.here s p ↔ d.here t p)

/-- **Judged at its point.** Take two histories from inside, each with every
act after the acts it names, that put the same acts in the same order on
every line but the common layer's. Take an act on the line of another layer.
If the common layer's line has the point at which the act is judged, after
both; if the common layer said the same at that point, after both; and if the
acts of the common layer's line that the act names are on that line after
both or after neither: then the act is heard after both or refused after
both. So the verdict on an act of another layer never leans on what the
common layer says now. It is said of two histories, not of two states: two
states can agree in every answer that is asked of another layer and still
differ in which "may"s were given there, so that an end of one of them is
judged differently for a reason that has nothing to do with the common layer
(X140).
Rests on: S25@2, S49@1, F4@1. -/
def JudgedAtItsPoint : Prop :=
  ∀ h h', d.m.Inside h → d.m.Inside h' → d.Causal h → d.Causal h' →
    (∀ M, M ≠ d.ground →
      d.record (d.m.run d.m.birth h) M = d.record (d.m.run d.m.birth h') M) →
    ∀ a, d.line a ≠ d.ground →
      d.judgedAt (d.m.run d.m.birth h) a ≤ (d.record (d.m.run d.m.birth h) d.ground).length →
      d.judgedAt (d.m.run d.m.birth h') a ≤ (d.record (d.m.run d.m.birth h') d.ground).length →
      (∀ x, d.saidAt (d.m.run d.m.birth h) d.ground (d.judgedAt (d.m.run d.m.birth h) a) x =
        d.saidAt (d.m.run d.m.birth h') d.ground (d.judgedAt (d.m.run d.m.birth h') a) x) →
      (∀ b, d.names a b → d.line b = d.ground →
        (b ∈ d.record (d.m.run d.m.birth h) d.ground ↔
          b ∈ d.record (d.m.run d.m.birth h') d.ground)) →
      (d.heard (d.m.run d.m.birth h) a ↔ d.heard (d.m.run d.m.birth h') a)

/-- **The point is read off the layer's own line, and never goes back.** Each
act: an act on another layer's line leaves the point at which every act of
this layer would be judged as it was; no act would afterwards be judged at an
older point than before; and if the act is heard, it is judged at a point
that the common layer's line has, and after it every act of its line is
judged at a point no older than that.
Rests on: S25@2, S49@1. -/
def PointNeverGoesBack : Prop :=
  d.EachAct fun s b s' =>
    (∀ a, d.line a ≠ d.line b → d.judgedAt s' a = d.judgedAt s a) ∧
    (∀ a, d.judgedAt s a ≤ d.judgedAt s' a) ∧
    (d.heard s b → d.judgedAt s b ≤ (d.record s d.ground).length ∧
      ∀ a, d.line a = d.line b → d.judgedAt s b ≤ d.judgedAt s' a)

/-- **Any layer that someone holds can always be brought up.** At every state
reached: someone inside who holds the common layer can, alone, bring it about
that every act of a layer that someone holds is judged at the point where the
common layer's line now ends, or a newer one. Nobody who holds or acts in
that layer can keep it behind.
Rests on: S25@2. -/
def CanAlwaysBringUp : Prop :=
  ∀ s, d.Reached s → ∀ L, L ≠ d.ground → L ≠ d.code → (∃ r, d.holds s r L) →
    ∀ p, d.Someone s p → d.holds s p d.ground →
      d.CanAlone (fun q => q = p) s
        (fun t => ∀ a, d.line a = L → (d.record s d.ground).length ≤ d.judgedAt t a)

/-- Two states that are the same in every layer but the common one, in which
the common layer says the same now, and that differ in what the common layer
said at this thing at the point at which this act is judged; and alike as far
as two such states can be: in what the common layer said at every other thing
at every point, in every read, in who may what in the common layer and
whence, who holds and answers for it, its number, what the software decides
by, and the point at which each act is judged. What may differ besides: the
common layer's line, who is shown its acts, and what is heard. -/
def DifferOnlyAtThePoint (s t : w.State) (a : w.Act) (x : w.Thing) : Prop :=
  d.SameButGround s t ∧ (∀ y, d.says s d.ground y = d.says t d.ground y) ∧
  d.saidAt s d.ground (d.judgedAt s a) x ≠ d.saidAt t d.ground (d.judgedAt t a) x ∧
  (∀ n y, y ≠ x → d.saidAt s d.ground n y = d.saidAt t d.ground n y) ∧
  (∀ M, d.reads s M = d.reads t M) ∧
  (∀ p dd y, d.may s p dd d.ground y ↔ d.may t p dd d.ground y) ∧
  (∀ p, d.holds s p d.ground ↔ d.holds t p d.ground) ∧
  d.number s d.ground = d.number t d.ground ∧
  (∀ p, d.answersFor s p d.ground ↔ d.answersFor t p d.ground) ∧
  (∀ p dd M y q, d.cameFrom s p dd M y q ↔ d.cameFrom t p dd M y q) ∧
  (∀ p dd M y q, d.lent s p dd M y q ↔ d.lent t p dd M y q) ∧
  (∀ M y, d.decidesBy s M y ↔ d.decidesBy t M y) ∧
  (∀ b, d.judgedAt s b = d.judgedAt t b)

/-- **It really decides at the point.** There is a thing of the common layer
that the software decides by, an act on the line of another layer, and two
states reached that differ only in what the common layer said at that thing
at the point at which the act is judged: the act is heard in one and refused
in the other.
Rests on: S25@2, S70@1. -/
def DecidesAtThePoint : Prop :=
  ∃ x a s t, d.line a ≠ d.ground ∧ d.Reached s ∧ d.Reached t ∧
    d.decidesBy s d.ground x ∧ d.DifferOnlyAtThePoint s t a x ∧
    d.heard s a ∧ ¬ d.heard t a

/-- **A choice is the layer's, by those it takes.** `q` is a question that a
layer answers for itself (its number, what it rests on), `range` the answers
it may have, and `setters` says which parties it takes to set it: one holder,
or as many as the number. At every state reached, for a layer that someone
holds and that is not closed for good: such parties can, alone, bring the
layer's answer to any value of the range. It is `TheirsToSet` for a choice
that one who answers must not be able to make alone (X114).
Rests on: S40@1, S44@2. -/
def LayersToSet {V : Type} (q : w.State → w.Layer → V) (range : V → Prop)
    (setters : w.State → w.Layer → (w.Party → Prop) → Prop) : Prop :=
  ∀ s, d.Reached s → ∀ L, (∃ p, d.holds s p L) → ¬ d.ClosedForGood s L →
    ∀ C, setters s L C → ∀ v, range v → d.CanAlone C s (fun t => q t L = v)

/-- **A choice is theirs.** The software always decides by what the layer says
at this thing, and at every state reached each party inside that answers for
the layer can, alone, set it to any value of the range.
Rests on: S40@1. -/
def TheirsToSet (L : w.Layer) (c : w.Thing) (range : Overlay.Says w.Val → Prop) : Prop :=
  (d.Always fun s => d.decidesBy s L c) ∧
  ∀ s, d.Reached s → ∀ p, d.answersFor s p L → d.ActsInside p → ∀ v, range v →
    d.CanAlone (fun q => q = p) s (fun t => d.says t L c = v)

/-- **The wall is tight.** `must` is the list of things that must never be.
None of them ever is. And each act that cannot be sent from inside is one
that, opened to the inside, would let one of them be. So nothing is kept
outside without a reason that can be named.
Rests on: S35@1. -/
def TightWall (must : (w.State → Prop) → Prop) : Prop :=
  (∀ P, must P → d.Never P) ∧
  ∀ a, ¬ d.m.inside a →
    ∃ P, must P ∧ ¬ (d.m.widen (fun b => b = a)).Never d.m.birth P

/-! ## Reading, resting on, following and staying -/

/-- **A read is nearest first, each layer at its point.** Always, at each
thing that the software does not decide by in the common layer, for a layer
that someone holds, and where its holders may see that thing in every layer
it rests on: what a read
from the layer gives is the layer itself over the layers it rests on, the
nearest that says anything winning; a layer that it follows is taken as it
says now, and one that it stays at a point of is taken as it said at that
point. What a read gives through a layer that the reader may not see is not
said here: `NothingExposed` binds it.
Rests on: F5@1, S75@1, S34@2. -/
def ReadIsNearestFirst : Prop :=
  d.Always fun s => ∀ L x, ¬ d.decidesBy s d.ground x → (∃ p, d.holds s p L) →
    (∀ B, B ∈ d.below s L → ∀ p, d.holds s p L → d.may s p Deed.see B x) →
    d.reads s L x = Overlay.read (d.says s L :: (d.below s L).map (d.seenThrough s L)) x

/-- **Everyone may see the common layer.** Always: each party that is here may
see every thing of it.
Rests on: S1@1. -/
def EveryoneMaySeeGround : Prop :=
  d.Always fun s => ∀ p, d.here s p → ∀ x, d.may s p Deed.see d.ground x

/-- The party's own layer rests on the common layer, and she may see all of
it. -/
def RestsOnGround (s : w.State) (p : w.Party) : Prop :=
  d.ground ∈ d.below s (d.own p) ∧ ∀ x, d.may s p Deed.see d.ground x

/-- **Anyone can rest on the common layer, alone.** At every state reached,
each party that is here and can send from inside, and whose own layer is not
closed for good, can bring it about by acts of her own. She asks nobody.
Rests on: S1@1, S4@1, S72@1. -/
def AnyoneCanRestOnGround : Prop :=
  ∀ s, d.Reached s → ∀ p, d.here s p → d.ActsInside p → ¬ d.ClosedForGood s (d.own p) →
    d.holds s p (d.own p) →
    d.CanAlone (fun q => q = p) s (fun t => d.RestsOnGround t p)

/-- **A new own layer follows the common layer.** Each act at which a person
enters: after it her own layer rests on the common layer and follows it.
Rests on: S75@1, S1@1. -/
def EntryFollowsGround : Prop :=
  d.EachAct fun s _ s' => ∀ p, d.kind p = Kind.person → ¬ d.here s p → d.here s' p →
    d.ground ∈ d.below s' (d.own p) ∧ d.staysAt s' (d.own p) d.ground = none

/-- **A layer can stay, and follow again.** At every state reached: the
holders of a layer that someone holds, that rests on the common layer and is
not closed for good can, alone, make it stay at a point that the common
layer's line has and at which the common layer said what it says now; and
they can, alone, make it follow again. It asks for what the common layer said
at the point, not for the number of the point: an act can be on a line more
than once, and an act that names another knows the act and not its place, so
the place where a line now ends cannot always be named (X127).
Rests on: S75@1, F4@1. -/
def CanStayOrFollow : Prop :=
  ∀ s, d.Reached s → ∀ L, L ≠ d.ground → d.ground ∈ d.below s L → ¬ d.ClosedForGood s L →
    (∃ p, d.holds s p L) →
    d.CanAlone (fun p => d.holds s p L) s
      (fun t => ∃ n, n ≤ (d.record t d.ground).length ∧ d.staysAt t L d.ground = some n ∧
        ∀ x, d.saidAt t d.ground n x = d.says s d.ground x) ∧
    d.CanAlone (fun p => d.holds s p L) s (fun t => d.staysAt t L d.ground = none)

/-- **Her reads move only with what she follows.** Each act on another layer's
line: a read from a layer that does not rest on that layer, or that stays at a
point of the common layer when the act is on the common layer's line, gives,
at each thing that the software does not decide by in the common layer, what
it gave before. So a layer that stays at a point of the common layer reads the
same until its holders move it.
Rests on: S75@1. -/
def ReadsMoveOnlyWithWhatSheFollows : Prop :=
  d.EachAct fun s a s' => ∀ L, L ≠ d.line a →
    (d.line a ∉ d.below s L ∨ (d.line a = d.ground ∧ d.staysAt s L d.ground ≠ none)) →
    ∀ x, ¬ d.decidesBy s d.ground x → d.reads s' L x = d.reads s L x

/-- **Entering gives a layer of her own.** Each act at which a person enters:
after it she holds her own layer and may do every deed with every thing of it,
she answers for it, and no other party holds it or may do anything in it.
Rests on: S13@2, S31@1. -/
def EntryGivesOwnLayer : Prop :=
  d.EachAct fun s _ s' => ∀ p, d.kind p = Kind.person → ¬ d.here s p → d.here s' p →
    d.holds s' p (d.own p) ∧ (∀ dd x, d.may s' p dd (d.own p) x) ∧
    d.answersFor s' p (d.own p) ∧
    (∀ q, d.holds s' q (d.own p) → q = p) ∧ (∀ q dd x, d.may s' q dd (d.own p) x → q = p)

/-- **A person can always enter.** At every state reached, a person who is not
here can be brought here by acts of her own and acts under the software's
name. Nothing that others have done stands in her way.
Rests on: S13@2. -/
def CanAlwaysEnter : Prop :=
  ∀ s, d.Reached s → ∀ p, d.kind p = Kind.person → ¬ d.here s p →
    d.CanAlone (fun q => q = p ∨ d.kind q = Kind.software) s (fun t => d.here t p)

/-- **She can always add to her own layer, alone.** At every state reached, a
person who is here, who holds her own layer, and whose own layer is not closed
for good can make it say any value at any thing where it is silent and that
the software does not decide by, in the common layer or in her own. However
much she has added, she can add one more. What the software decides by in the
common layer is left out because no nearer layer covers it
(`DecidedByReachesAll`): a word of her own there would be given by no read.
What it decides by in her own layer is left out because such a thing has a
range (`TheirsToSet`).
Rests on: S12@1, S7@1, S4@1, S26@2, S72@1, S25@2. -/
def CanAddToOwn : Prop :=
  ∀ s, d.Reached s → ∀ p x, d.kind p = Kind.person → d.here s p →
    ¬ d.ClosedForGood s (d.own p) → d.holds s p (d.own p) →
    ¬ d.decidesBy s d.ground x → ¬ d.decidesBy s (d.own p) x →
    d.says s (d.own p) x = Overlay.Says.silent →
    ∀ v : Overlay.Says w.Val, v ≠ Overlay.Says.silent →
      d.CanAlone (fun q => q = p) s (fun t => d.says t (d.own p) x = v)

/-- **She can always make one more layer.** At every state reached, for a
person who is here there is a layer whose line is empty and that nobody holds,
and she can, alone, bring it about that she holds it and nobody else does.
Rests on: S12@1, S7@1. -/
def CanMakeALayer : Prop :=
  ∀ s, d.Reached s → ∀ p, d.kind p = Kind.person → d.here s p →
    ∃ L, d.record s L = [] ∧ (∀ q, ¬ d.holds s q L) ∧
      d.CanAlone (fun q => q = p) s (fun t => d.holds t p L ∧ ∀ q, d.holds t q L → q = p)

/-- **She can take back what her own layer says.** At every state reached, a
party whose own layer is not closed for good can, alone, make it silent at a
thing again, so that her reads there are again those of the layers beneath.
Rests on: S26@2, S72@1. -/
def CanTakeBackOwn : Prop :=
  ∀ s, d.Reached s → ∀ p x, d.here s p → d.ActsInside p → ¬ d.ClosedForGood s (d.own p) →
    d.holds s p (d.own p) →
    d.CanAlone (fun q => q = p) s (fun t => d.says t (d.own p) x = Overlay.Says.silent)

/-- **One party can rest on another's layer.** At every state reached, two
different parties can, with no one else, bring it about that the first one's
own layer rests on the second one's, while the first holds her own layer and
it is not closed for good. A layer does not rest on itself.
Rests on: S36@1, S72@1. -/
def CanRestOnAnother : Prop :=
  ∀ s, d.Reached s → ∀ p q, p ≠ q → d.here s p → d.here s q →
    ¬ d.ClosedForGood s (d.own p) → d.holds s p (d.own p) →
    d.CanAlone (fun r => r = p ∨ r = q) s (fun t => d.own q ∈ d.below t (d.own p))

/-- **A party's thing can come into the common layer.** At every state
reached, at a thing that the software does not decide by in the common layer:
she, together with those who may change the common layer at that thing, can
bring it about that the common layer says the value her own layer says there.
Rests on: S27@2. -/
def CanMoveToGround : Prop :=
  ∀ s, d.Reached s → ∀ p x v, d.here s p → d.says s (d.own p) x = Overlay.Says.value v →
    ¬ d.decidesBy s d.ground x →
    d.CanAlone (fun r => r = p ∨ d.may s r Deed.change d.ground x) s
      (fun t => d.says t d.ground x = Overlay.Says.value v)

/-- **A change can be tried first.** At every state reached: someone inside
who may change a thing of the common layer that the software does not decide
by, and any party that is here, can, with no one else, reach a state in which
the common layer says there what it said, the party's own layer says there
what it said, she reads the new value there if her own layer is silent there,
and every third party reads what she read. So the new value comes to her from
beside the common layer, and has reached nobody else.
Rests on: S46@1, S75@1. -/
def CanBeTriedFirst : Prop :=
  ∀ s, d.Reached s → ∀ p q x (v : Overlay.Says w.Val), v ≠ Overlay.Says.silent →
    d.Someone s p → d.may s p Deed.change d.ground x → ¬ d.decidesBy s d.ground x →
    d.here s q → d.ActsInside q → ¬ d.ClosedForGood s (d.own q) →
    d.holds s q (d.own q) →
    d.CanAlone (fun r => r = p ∨ r = q) s (fun t =>
      d.says t d.ground x = d.says s d.ground x ∧
      d.says t (d.own q) x = d.says s (d.own q) x ∧
      (d.says s (d.own q) x = Overlay.Says.silent → d.reads t (d.own q) x = v) ∧
      ∀ r, r ≠ p → r ≠ q → d.reads t (d.own r) = d.reads s (d.own r))

/-! ## Who is shown what -/

/-- An act that a party is not to find out about: on the layer's line, sent
by another, neither an ask nor a reply, and naming no act of hers. -/
def HiddenFrom (p : w.Party) (L : w.Layer) (a : w.Act) : Prop :=
  d.line a = L ∧ d.who a ≠ p ∧ d.asks a = none ∧ d.replies a = none ∧
    ∀ b, d.names a b → d.who b ≠ p

/-- What the layer's line tells a party: an act on that line, sent by another,
that is an ask, or that names an ask of hers (a reply to her ask among them).
When such an act is heard she may be shown it (`AskIsShown`, `AnswerIsShown`),
so that it was heard is told to her on purpose. -/
def ToldTo (p : w.Party) (L : w.Layer) (a : w.Act) : Prop :=
  d.line a = L ∧ d.who a ≠ p ∧
    (d.asks a ≠ none ∨ ∃ q, d.names a q ∧ d.asks q ≠ none ∧ d.who q = p)

/-- Two ways on from a state tell her alike: at each place where they share
an act that the layer's line tells her, after beginnings that are the same
but for hidden acts, that act is heard in both or refused in both. -/
def ToldAlike (p : w.Party) (L : w.Layer) (s : w.State) (h h' : List w.Act) : Prop :=
  ∀ h₁ a h₂ h₁' h₂', h = h₁ ++ a :: h₂ → h' = h₁' ++ a :: h₂' →
    SameBut (d.HiddenFrom p L) h₁ h₁' → d.ToldTo p L a →
    (d.heard (d.m.run s h₁) a ↔ d.heard (d.m.run s h₁') a)

/-- **She cannot tell.** Take a history from inside, and two ways it goes on,
each with it a history in which every act comes after the acts it names. Let
the two be the same but for acts on this layer's line that others sent, that
are neither asks nor replies and name no act of hers; and let them tell her
alike: each ask that another put on that line, and each act of another on it
that names an ask of hers, is heard in both or refused in both. If at no point
of either way on she may do anything in the layer, then after both she finds
out the same: her reads, what the layers she may see say, what she may, the
acts she is shown, and whether each act of her own would be heard, where the
acts it names are on their lines after both or after neither. It covers one
who never might, and one whose last "may" in the layer has ended: what happens
there afterwards, she cannot tell. Since her reads go through whatever her
layer rests on, it covers what depends on what, and a layer that stays at a
point of another.

Three things are not counted as finding out, and each is said above. A history
in which an act names an act that was never sent is not compared (that a
person has entered is known to whoever is let name her entry: X125, X132).
What the layer's own line tells her is told: a reply that is heard tells her
that its sender answers for the layer, and an ask that is heard tells those
who answer that its sender is here (X133). And the verdict on an act of hers
that names an act which is there after one way on and not after the other is
the answer to a guess, and is not counted (X130).
Rests on: S34@2, S55@1. -/
def CannotTell (p : w.Party) (L : w.Layer) : Prop :=
  ∀ c h h', d.m.Inside c → d.m.Inside h → d.m.Inside h' →
    d.Causal (c ++ h) → d.Causal (c ++ h') →
    SameBut (d.HiddenFrom p L) h h' →
    d.ToldAlike p L (d.m.run d.m.birth c) h h' →
    d.Along (d.m.run d.m.birth c) h (fun s => ∀ dd x, ¬ d.may s p dd L x) →
    d.Along (d.m.run d.m.birth c) h' (fun s => ∀ dd x, ¬ d.may s p dd L x) →
    d.SeesSame p (d.m.run d.m.birth (c ++ h)) (d.m.run d.m.birth (c ++ h'))

/-- **Nothing is exposed.** No party can tell what is in a layer in which she
may do nothing, for every party and every layer.
Rests on: S34@2. -/
def NothingExposed : Prop := ∀ p L, d.CannotTell p L

/-- **Shown only what is hers to see.** Always: a party is shown an act only if
she sent it, or she may see something of the layer whose line it is on, or it
is an ask put to a layer she answers for, or it names an act of her own.
Rests on: S34@2, S15@1, S33@1, S55@1. -/
def ShownOnlyIfHers : Prop :=
  d.Always fun s => ∀ p a, d.shown s p a →
    d.who a = p ∨ (∃ x, d.may s p Deed.see (d.line a) x) ∨
    (∃ L, d.asks a = some L ∧ d.answersFor s p L) ∨
    (∃ q, d.names a q ∧ d.who q = p)

/-- **Whoever answers for a layer sees all of it.** Always.
Rests on: S16@1. -/
def WhoAnswersSees : Prop :=
  d.Always fun s => ∀ p L, d.answersFor s p L → ∀ x, d.may s p Deed.see L x

/-- **Those who answer for the common layer are those who maintain it.**
Always: a party answers for the common layer exactly when it is a person or an
agent that is here and may change a thing of it.
Rests on: S71@1, S3@1. -/
def GroundAnswerersAreItsMaintainers : Prop :=
  d.Always fun s => ∀ p, d.answersFor s p d.ground ↔
    ((d.kind p = Kind.person ∨ d.kind p = Kind.agent) ∧ d.here s p ∧
      ∃ x, d.may s p Deed.change d.ground x)

/-- **The software's name is only a name.** Always: a party of the software's
kind answers for no layer and holds no layer; and whatever it may do with a
thing of a layer that someone holds and that is not closed for good, someone
inside may do too. Nothing is behind the name alone.
Rests on: S71@1, S39@2. -/
def SoftwareIsOnlyAName : Prop :=
  d.Always fun s => ∀ p, d.kind p = Kind.software →
    (∀ L, ¬ d.answersFor s p L ∧ ¬ d.holds s p L) ∧
    (∀ dd L x, d.may s p dd L x → (∃ r, d.holds s r L) → ¬ d.ClosedForGood s L →
      ∃ q, d.Someone s q ∧ d.may s q dd L x)

/-- **The common layer is changed by a party as itself.** Each act that
changes what the common layer says is not sent under the software's name: its
line names the person, the agent or the run that sent it.
Rests on: S43@2, S71@1. -/
def GroundChangedAsOneself : Prop :=
  d.EachAct fun s a s' => ∀ x, d.says s' d.ground x ≠ d.says s d.ground x →
    d.kind (d.who a) ≠ Kind.software

/-! ## Asks and replies -/

/-- Where the road is open to a party: to a layer other than her own that her
own layer rests on, or of which she may see something; and to the code, for
one who answers for the common layer. -/
def RoadOpen (s : w.State) (p : w.Party) (L : w.Layer) : Prop :=
  L ≠ d.own p ∧ (L ∈ d.below s (d.own p) ∨ (∃ x, d.may s p Deed.see L x) ∨
    (L = d.code ∧ d.answersFor s p d.ground))

/-- **She can always ask, alone.** At every state reached, a party that is
here has one act of her own, from inside, that puts an ask to the layer and is
heard. `to` says which layers; `RoadOpen` is the one the statements name.
Rests on: S15@1, S14@1, S19@1, S20@1. -/
def CanAlwaysAsk (to : w.State → w.Party → w.Layer → Prop) : Prop :=
  ∀ s, d.Reached s → ∀ p L, d.here s p → d.ActsInside p → to s p L →
    ∃ a, d.m.inside a ∧ d.who a = p ∧ d.asks a = some L ∧ d.heard s a

/-- **An ask changes nothing** but its line and who is shown it. It gives no
"may" and no holding, and moves no read.
Rests on: S54@1. -/
def AskChangesNothing : Prop :=
  d.EachAct fun s a s' => d.asks a ≠ none → d.Unchanged s s'

/-- **A reply names its ask.** Each reply that is heard names the ask it
replies to, that ask is already on its line, and the sender answers for the
layer the ask was put to.
Rests on: S51@1, S17@1, S22@1, S23@1. -/
def ReplyNamesItsAsk : Prop :=
  d.EachAct fun s a _ => ∀ q k, d.replies a = some (q, k) → d.heard s a →
    d.names a q ∧ q ∈ d.record s (d.line q) ∧
    ∃ L, d.asks q = some L ∧ d.answersFor s (d.who a) L

/-- At this state some party that answers for the layer has a reply of this
kind to the ask, from inside, that would be heard. -/
def CanReplyNow (s : w.State) (q : w.Act) (L : w.Layer) (k : Reply w.Layer w.Thing) : Prop :=
  ∃ r, d.m.inside r ∧ d.answersFor s (d.who r) L ∧ d.replies r = some (q, k) ∧ d.heard s r

/-- **While someone answers, each kind of reply can be given.** At every state
reached, for every ask on the record, while someone inside answers for the
asked layer: a reply "it is there" and a reply "make it here" can be given at
once, and those who answer for the layer can, alone, come to where a reply
"needs code" can be given. An earlier reply does not close an ask.
Rests on: S52@2, S16@1, S17@1, S18@1, S20@1, S21@1. -/
def CanReplyWhileAnswered : Prop :=
  ∀ s, d.Reached s → ∀ q L, q ∈ d.record s (d.line q) → d.asks q = some L →
    (∃ p, d.Someone s p ∧ d.answersFor s p L) →
    (∃ l x, d.CanReplyNow s q L (Reply.there l x)) ∧
    (∃ l, d.CanReplyNow s q L (Reply.makeHere l)) ∧
    d.CanAlone (fun p => d.answersFor s p L) s (fun t => d.CanReplyNow t q L Reply.needsCode)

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

/-- **She can raise an act of her own.** At every state reached: for an act of
hers that is on the line of a layer other than her own, heard or refused, she
has an act from inside that puts an ask to that layer, names the act, and is
heard. A refused act is raised in this way to the place it was for.
Rests on: S33@1. -/
def CanRaiseOwnAct : Prop :=
  ∀ s, d.Reached s → ∀ a, a ∈ d.record s (d.line a) → d.line a ≠ d.own (d.who a) →
    d.here s (d.who a) →
    ∃ b, d.m.inside b ∧ d.who b = d.who a ∧ d.asks b = some (d.line a) ∧ d.names b a ∧
      d.heard s b

/-- **An ask is never lost, and what names it stays with the asker.** Each ask
that is heard: after it, and after every later history from inside, its
sender is shown it, and so is every party that then answers for the layer it
was put to, also one who came to answer after it was put. Each act that is
heard and names an ask (a reply, an ask that passes it on, a change that
answers it): after it, and after every later history from inside, the sender
of that ask is shown it. `AskIsShown` and `AnswerIsShown` are its first
moment. Who is shown an ask follows who answers now: one who no longer answers
for the layer need not be shown its asks, and by `ShownOnlyIfHers` she is not,
unless they are hers for another reason (X126).
Rests on: S51@1, S23@1, S21@1, S20@1, S56@1. -/
def RoadStaysShown : Prop :=
  (d.EachAct fun s a s' => ∀ L, d.asks a = some L → d.heard s a →
    ∀ t, d.m.Reach s' t →
      d.shown t (d.who a) a ∧ ∀ p, d.answersFor t p L → d.shown t p a) ∧
  d.EachAct fun s a s' => d.heard s a → ∀ q, d.names a q → d.asks q ≠ none →
    ∀ t, d.m.Reach s' t → d.shown t (d.who q) a

/-- **Passing down never comes back.** Each ask that is heard and was passed
down from an ask above it is put to a layer that no ask above it was put to,
and not to the layer that any ask above it came from. So a chain of asks is
no longer than the number of layers.
Rests on: S53@1. -/
def NoChainRevisits : Prop :=
  d.EachAct fun s a _ => d.heard s a → ∀ q, PassedFrom d a q →
    d.asks a ≠ d.asks q ∧ d.asks a ≠ some (d.line q)

/-- **"Needs code" names the request that went to the code.** Each reply
"needs code" that is heard, to an ask put to the common layer, names an ask
put to the code that is already on its line and that names the ask replied
to.
Rests on: S19@1, S18@1. -/
def NeedsCodeNamesARequest : Prop :=
  d.EachAct fun s a _ => ∀ q, d.replies a = some (q, Reply.needsCode) → d.heard s a →
    d.asks q = some d.ground →
    ∃ b, d.names a b ∧ d.asks b = some d.code ∧ b ∈ d.record s (d.line b) ∧ d.names b q

/-! ## A deploy: one design, then another, over the same sorts -/

/-- **A deploy keeps the old answers.** The first start is the same, and at
every state that the old design could reach, each act that it took from inside
is stepped and judged by the new design as it was. So every act already on a
line keeps its verdict and what it did.
Rests on: S66@2. -/
def KeepsOldAnswers (d' : Design w) : Prop :=
  d'.m.birth = d.m.birth ∧
  ∀ s, d.Reached s → ∀ a, d.m.inside a →
    d'.m.step s a = d.m.step s a ∧ (d'.heard s a ↔ d.heard s a)

/-- **A deploy takes nothing from the inside.** Every act that could be sent
from inside before can be sent from inside after.
Rests on: S68@1, S50@2. -/
def TakesNothingFromInside (d' : Design w) : Prop :=
  ∀ a, d.m.inside a → d'.m.inside a

/-! ## Designs on trial: sentences that only say what one design answers

None of these is a sentence of the theory. Each says what a design would have
to answer for a statement on trial to be so. -/

/-- **Only people, agents and runs send from inside.** No act from inside is
sent under the software's name or by whoever deploys.
Rests on: S58@2. -/
def InsideIsPeopleAgentsRuns : Prop :=
  ∀ a, d.m.inside a → d.kind (d.who a) ≠ Kind.software ∧ d.kind (d.who a) ≠ Kind.deployer

/-- **Only parties of one kind may.** Always: whoever may do this deed with one
of these things of the layer is of this kind.
Rests on: S10@2, S57@2, S61@2. -/
def OnlyKindMay (k : Kind) (dd : Deed) (L : w.Layer) (X : w.Thing → Prop) : Prop :=
  d.Always fun s => ∀ p x, X x → d.may s p dd L x → d.kind p = k

/-- **Only parties of one kind change these things.** At every state reached,
any act at all that changes what the layer says at one of these things is sent
by a party of this kind.
Rests on: S61@2. -/
def OnlyKindChanges (k : Kind) (L : w.Layer) (X : w.Thing → Prop) : Prop :=
  ∀ s, d.Reached s → ∀ a x, X x → d.says (d.m.step s a) L x ≠ d.says s L x →
    d.kind (d.who a) = k

/-- **Only parties of one kind hold it.** Always: whoever holds the layer is
of this kind.
Rests on: S57@2, S10@2. -/
def OnlyKindHolds (k : Kind) (L : w.Layer) : Prop :=
  d.Always fun s => ∀ p, d.holds s p L → d.kind p = k

/-- The same as `OnlyWithStanding` for a named deed and a named set of things
of the layer.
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

/-- **An agent or a run only borrows.** Always: each "may" of such a party in a
layer is lent, at some distance, from a party that is neither.
Rests on: S59@1. -/
def BorrowersOnlyBorrow : Prop :=
  d.Always fun s => ∀ p, d.Borrows p → ∀ dd L x, d.may s p dd L x →
    ∃ q, ¬ d.Borrows q ∧ LentDown d s L p q

/-- **What is lent is capped at each moment.** Always: while an agent or a run
may do a deed, some party that is neither, from which it is lent at some
distance, may still do it.
Rests on: S59@1. -/
def LentIsCapped : Prop :=
  d.Always fun s => ∀ p, d.Borrows p → ∀ dd L x, d.may s p dd L x →
    ∃ q, ¬ d.Borrows q ∧ LentDown d s L p q ∧ d.may s q dd L x

/-- Some party may change each thing of the layer, counting also one that
cannot send from inside.
Rests on: S60@1. -/
def SomeoneMay (L : w.Layer) : Prop :=
  d.Always fun s => ∀ x, ∃ p, d.may s p Deed.change L x

/-- **Any one can end any other.** At every state reached, one party that may
give in the layer can, alone, end another party's "may give" there.
Rests on: S60@1. -/
def AnyOneCanEnd (L : w.Layer) : Prop :=
  ∀ s, d.Reached s → ∀ p q x, q ≠ p → d.ActsInside q → d.may s q Deed.give L x →
    d.may s p Deed.give L x →
    d.CanAlone (fun r => r = q) s (fun t => ¬ d.may t p Deed.give L x)

/-- **A "may" covers a whole layer.** Always: a party that may do a deed with
one thing of a layer may do it with every thing of that layer.
Rests on: S63@1. -/
def StandingIsWholeLayer : Prop :=
  d.Always fun s => ∀ p dd L x y, d.may s p dd L x → d.may s p dd L y

/-- **A new layer rests on nothing.** Each act at which a party enters: her own
layer rests on no layer after it.
Rests on: S64@1. -/
def NewLayerRestsOnNothing : Prop :=
  d.EachAct fun s _ s' => ∀ p, ¬ d.here s p → d.here s' p → d.below s' (d.own p) = []

/-- **Acts of the old kinds are judged as before.** The first start is the
same, and for every act of the `old` kinds the step and the verdict are the
same in every state. It is one means to `KeepsOldAnswers`.
Rests on: S76@1. -/
def OldKindsJudgedAsBefore (d' : Design w) (old : w.Act → Prop) : Prop :=
  d'.m.birth = d.m.birth ∧
  ∀ s a, old a → d'.m.step s a = d.m.step s a ∧ (d'.heard s a ↔ d.heard s a)

/-- RUN 1's form of "the common layer can be extended from inside", kept for
comparison and not a sentence of the theory: it asks more than S69 does (a
"may" for a party that is not here). At every state reached, take any one act
at all, also one that only the outside can send. Whatever that act would make
the layer say at a thing, and whatever "may" in the layer it would give, the
parties inside can bring about among themselves.
Rests on: S69@1. -/
def NoWallAround (L : w.Layer) : Prop :=
  ∀ s, d.Reached s → ∀ a,
    (∀ x, d.CanAlone d.ActsInside s (fun t => d.says t L x = d.says (d.m.step s a) L x)) ∧
    (∀ p dd x, d.may (d.m.step s a) p dd L x →
      d.CanAlone d.ActsInside s (fun t => d.may t p dd L x))

/-! ## Four small consequences

No proof is asked of this file. These four are kept from RUN 1 because each
shows that the forms say enough to be reasoned with, and each is a point that
a finding turns on. -/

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
it, no act leaves its own sender with a "may" she did not have.
Rests on: S29@1. -/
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
of them may. "Changed only by one who may" does not give this by itself.
Rests on: S24@1. -/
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

/-- **One holder alone cannot,** from the sentences on voices. Where every act
is kept on its line, where ending a holding, letting a holder in, lowering the
number and closing each take as many voices as the number (or every holder,
for the last three), and where the number is at least 2 wherever two hold a
layer: from a state in which no holder but the first has said anything about
the layer itself, the first, with any parties that do not hold the layer,
never ends the other's holding and never closes the layer.
Rests on: S73@1, S44@2. -/
theorem one_alone_cannot (kept : d.EveryActKept) (ended : d.EndedOnlyByTheNumber)
    (letIn : d.LetInOnlyByTheNumber) (lowered : d.NumberLoweredOnlyByTheNumber)
    (closed : d.ClosedOnlyByTheNumber) (two : d.NumberAtLeastTwo) : d.OneAloneCannot := by
  intro s₀ hs₀ L p q hpq hp₀ hq₀ hopen quiet
  have key : ∀ (h : List w.Act) (t : w.State), d.Reached t →
      (d.holds t q L ∧ ¬ d.ClosedForGood t L ∧ 2 ≤ d.number t L ∧
        (∀ r, d.holds t r L → d.holds s₀ r L) ∧
        (∀ b, b ∈ d.record t L → d.IsVoice b L → d.who b ≠ p →
          ¬ d.holds s₀ (d.who b) L)) →
      d.By (fun r => r = p ∨ ¬ d.holds s₀ r L) h →
      d.holds (d.m.run t h) q L ∧ ¬ d.ClosedForGood (d.m.run t h) L := by
    intro h
    induction h with
    | nil =>
      intro t _ inv _
      exact ⟨inv.1, inv.2.1⟩
    | cons a h ih =>
      intro t ht inv hby
      obtain ⟨hq, hno, hnum, hsub, hquiet⟩ := inv
      have ha : d.m.inside a ∧ (d.who a = p ∨ ¬ d.holds s₀ (d.who a) L) := hby a (by simp)
      have ht' : d.Reached (d.m.step t a) := d.m.reach_trans ht (d.m.reach_step t a ha.1)
      -- nobody who held the layer at the start, other than `p`, has said anything
      have silent : ∀ (said : w.Act → Prop), (∀ b, said b → d.IsVoice b L) →
          ∀ r, r ≠ p → d.holds s₀ r L → ¬ d.HasSaid t a r L said := by
        intro said hsaid r hrp hr hhas
        rcases hhas with ⟨hwho, _, _⟩ | ⟨b, hb, hwho, hsb⟩
        · rcases ha.2 with h1 | h1
          · exact hrp (hwho.symm.trans h1)
          · exact h1 (by rw [hwho]; exact hr)
        · have h2 := hquiet b hb (hsaid b hsb) (by rw [hwho]; exact hrp)
          exact h2 (by rw [hwho]; exact hr)
      -- so neither as many as the number nor all the holders have said it
      have notNumber : ∀ (ex : w.Party → Prop) (said : w.Act → Prop),
          (∀ b, said b → d.IsVoice b L) → ¬ d.TheNumberHasSaid t a L ex said := by
        intro ex said hsaid hhas
        obtain ⟨l, hnd, hlen, hall⟩ := hhas
        obtain ⟨r, hrl, hrp⟩ := exists_ne_of_two p l hnd (Nat.le_trans hnum hlen)
        obtain ⟨_, hrh, hrs⟩ := hall r hrl
        exact silent said hsaid r hrp (hsub r hrh) hrs
      have notAll : ∀ (said : w.Act → Prop), (∀ b, said b → d.IsVoice b L) →
          ¬ d.AllHaveSaid t a L said := by
        intro said hsaid hhas
        exact silent said hsaid q (fun e => hpq e.symm) (hsub q hq) (hhas q hq)
      have ofVoice : ∀ (v : Voice w.Party) (b : w.Act), d.voice b = some v → d.IsVoice b L := by
        intro v b hb
        refine Or.inl ?_
        intro e
        rw [hb] at e
        cases e
      -- the act does not close the layer
      have hno' : ¬ d.ClosedForGood (d.m.step t a) L := by
        intro hc
        rcases closed t ht a ha.1 L ⟨q, hq⟩ hc hno with h1 | h1
        · exact notNumber _ _ (fun b hb => Or.inr hb) h1
        · exact notAll _ (fun b hb => Or.inr hb) h1
      -- the other still holds it
      have hq' : d.holds (d.m.step t a) q L := by
        apply Classical.byContradiction
        intro hnq
        have hwho : d.who a ≠ q := by
          intro e
          rcases ha.2 with h1 | h1
          · exact hpq (h1.symm.trans e)
          · exact h1 (by rw [e]; exact hsub q hq)
        exact notNumber _ _ (fun b hb => ofVoice _ b hb)
          (ended t ht a ha.1 L q hq hnq hwho hno')
      -- the number is not lowered
      have hnum' : 2 ≤ d.number (d.m.step t a) L := by
        apply Classical.byContradiction
        intro hlt
        have hlow : d.number (d.m.step t a) L < d.number t L := by omega
        rcases lowered t ht a ha.1 L ⟨q, hq⟩ hlow with h1 | h1
        · exact notNumber _ _ (fun b hb => ofVoice _ b hb) h1
        · exact notAll _ (fun b hb => ofVoice _ b hb) h1
      -- nobody is let in
      have hsub' : ∀ r, d.holds (d.m.step t a) r L → d.holds s₀ r L := by
        intro r hr
        apply Classical.byContradiction
        intro hnr
        have hnt : ¬ d.holds t r L := fun h => hnr (hsub r h)
        rcases letIn t ht a ha.1 L r ⟨q, hq⟩ hnt hr with h1 | h1
        · exact notNumber _ _ (fun b hb => ofVoice _ b hb) h1
        · exact notAll _ (fun b hb => ofVoice _ b hb) h1
      -- what is said on the line is still hers, or of parties that did not hold it
      have hquiet' : ∀ b, b ∈ d.record (d.m.step t a) L → d.IsVoice b L → d.who b ≠ p →
          ¬ d.holds s₀ (d.who b) L := by
        intro b hb hv hbp
        have hk := kept t ht a ha.1
        by_cases hl : d.line a = L
        · have hrec : d.record (d.m.step t a) L = d.record t L ++ [a] := by
            rw [← hl]
            exact hk.1
          rw [hrec] at hb
          rcases List.mem_append.mp hb with h1 | h1
          · exact hquiet b h1 hv hbp
          · have hba : b = a := by simpa using h1
            rcases ha.2 with h2 | h2
            · exact absurd (by rw [hba]; exact h2) hbp
            · rw [hba]
              exact h2
        · have hrec : d.record (d.m.step t a) L = d.record t L :=
            hk.2 L (fun e => hl e.symm)
          rw [hrec] at hb
          exact hquiet b hb hv hbp
      exact ih (d.m.step t a) ht' ⟨hq', hno', hnum', hsub', hquiet'⟩
        (fun b hb => hby b (by simp [hb]))
  intro h hby
  exact key h s₀ hs₀ ⟨hq₀, hopen, two s₀ hs₀ L p q hpq hp₀ hq₀, fun r hr => hr, quiet⟩ hby

/-- **An old record runs the same after a deploy** that keeps the old answers:
every history that the old design could take from inside leads the new design
to the same state.
Rests on: S66@2. -/
theorem old_record_runs_the_same (d' : Design w) (keeps : d.KeepsOldAnswers d') :
    ∀ (h : List w.Act) (s : w.State), d.Reached s → d.m.Inside h →
      d'.m.run s h = d.m.run s h := by
  intro h
  induction h with
  | nil =>
    intro s _ _
    rfl
  | cons a h ih =>
    intro s hs hin
    have ha : d.m.inside a := hin a (by simp)
    have hstep : d'.m.step s a = d.m.step s a := (keeps.2 s hs a ha).1
    have hs' : d.Reached (d.m.step s a) :=
      d.m.reach_trans hs (d.m.reach_step s a ha)
    show d'.m.run (d'.m.step s a) h = d.m.run (d.m.step s a) h
    rw [hstep]
    exact ih (d.m.step s a) hs' (fun b hb => hin b (by simp [hb]))

/-! ## The walks: each as a history that a design must be able to run

A walk sentence says that there is a state reached and acts from inside, one
for each step, heard or refused as the step says, with what holds after each.
It is true of a design that can run the walk. It says nothing of every
history: the "must hold" sentences do that. -/

/-- **W1.** A user puts an ask to the common layer and it is heard; one who
answers for the common layer is shown it; she replies "it is there", naming
where, and could as well reply "make it here"; the user is shown the reply.
The third ending is `W9`.
Rests on: W1@1. -/
def W1 : Prop :=
  ∃ s u m ask rep rep' l x l', d.Reached s ∧ d.m.inside ask ∧ d.m.inside rep ∧
    d.m.inside rep' ∧ d.kind u = Kind.person ∧ d.here s u ∧
    d.ground ∈ d.below s (d.own u) ∧
    d.who ask = u ∧ d.asks ask = some d.ground ∧ d.heard s ask ∧
    ∃ s₁, s₁ = d.m.step s ask ∧ d.answersFor s₁ m d.ground ∧ d.shown s₁ m ask ∧
      d.who rep = m ∧ d.replies rep = some (ask, Reply.there l x) ∧ d.heard s₁ rep ∧
      d.who rep' = m ∧ d.replies rep' = some (ask, Reply.makeHere l') ∧ d.heard s₁ rep' ∧
      d.shown (d.m.step s₁ rep) u rep

/-- **W2.** A person who may change the common layer makes it say a value at a
thing where it was silent: one act of her own, heard, on the common layer's
line. A user whose own layer is silent there reads the value at once. The
user's own act on the common layer's line is refused and changes nothing.
Rests on: W2@1. -/
def W2 : Prop :=
  ∃ s m u a b x v, d.Reached s ∧ d.m.inside a ∧ d.m.inside b ∧ m ≠ u ∧
    d.kind m = Kind.person ∧ d.here s m ∧ d.here s u ∧
    d.says s d.ground x = Overlay.Says.silent ∧
    d.says s (d.own u) x = Overlay.Says.silent ∧
    d.who a = m ∧ d.line a = d.ground ∧ d.heard s a ∧
    ∃ s₁, s₁ = d.m.step s a ∧ d.says s₁ d.ground x = Overlay.Says.value v ∧
      a ∈ d.record s₁ d.ground ∧ d.reads s₁ (d.own u) x = Overlay.Says.value v ∧
      d.who b = u ∧ d.line b = d.ground ∧ ¬ d.heard s₁ b ∧
      d.says (d.m.step s₁ b) d.ground x = Overlay.Says.value v

/-- **W3.** One person alone holds the common layer. By one act she makes a
second person a holder. By one act she lets a third change one thing of it and
not another. The two holders end what the third may. Then an act of the first
is refused, and both still hold the layer.
Rests on: W3@1. -/
def W3 : Prop :=
  ∃ s p₁ p₂ p₃ a₂ a₃ h₄ a₅ x y, d.Reached s ∧ d.m.inside a₂ ∧ d.m.inside a₃ ∧
    d.m.inside a₅ ∧ p₁ ≠ p₂ ∧ p₁ ≠ p₃ ∧ p₂ ≠ p₃ ∧ x ≠ y ∧
    d.holds s p₁ d.ground ∧ (∀ q, d.holds s q d.ground → q = p₁) ∧
    d.here s p₂ ∧ d.here s p₃ ∧
    ¬ d.may s p₃ Deed.change d.ground x ∧ ¬ d.may s p₃ Deed.change d.ground y ∧
    d.who a₂ = p₁ ∧ d.heard s a₂ ∧
    ∃ s₂, s₂ = d.m.step s a₂ ∧ d.holds s₂ p₂ d.ground ∧
      d.who a₃ = p₁ ∧ d.heard s₂ a₃ ∧
      ∃ s₃, s₃ = d.m.step s₂ a₃ ∧ d.may s₃ p₃ Deed.change d.ground x ∧
        ¬ d.may s₃ p₃ Deed.change d.ground y ∧ ¬ d.holds s₃ p₃ d.ground ∧
        d.By (fun r => r = p₁ ∨ r = p₂) h₄ ∧
        ∃ s₄, s₄ = d.m.run s₃ h₄ ∧ ¬ d.may s₄ p₃ Deed.change d.ground x ∧
          d.who a₅ = p₁ ∧ ¬ d.heard s₄ a₅ ∧
          d.holds (d.m.step s₄ a₅) p₁ d.ground ∧ d.holds (d.m.step s₄ a₅) p₂ d.ground

/-- **W4.** A person who holds her own layer lends her agent the changing of a
thing of it. The agent changes the thing. The agent passes the lend on to a
run. She ends what she lent: neither the agent nor the run may change the
thing. An act of the agent on her layer's line is then refused, and she still
holds her layer.
Rests on: W4@1. -/
def W4 : Prop :=
  ∃ s p g r a₁ a₂ a₃ a₄ a₅ x v, d.Reached s ∧ d.m.inside a₁ ∧ d.m.inside a₂ ∧
    d.m.inside a₃ ∧ d.m.inside a₄ ∧ d.m.inside a₅ ∧
    d.kind p = Kind.person ∧ d.kind g = Kind.agent ∧ d.kind r = Kind.run ∧
    d.holds s p (d.own p) ∧ d.who a₁ = p ∧ d.heard s a₁ ∧
    ∃ s₁, s₁ = d.m.step s a₁ ∧ d.may s₁ g Deed.change (d.own p) x ∧
      d.lent s₁ g Deed.change (d.own p) x p ∧
      d.who a₂ = g ∧ d.line a₂ = d.own p ∧ d.heard s₁ a₂ ∧
      ∃ s₂, s₂ = d.m.step s₁ a₂ ∧ d.says s₂ (d.own p) x = Overlay.Says.value v ∧
        d.who a₃ = g ∧ d.heard s₂ a₃ ∧
        ∃ s₃, s₃ = d.m.step s₂ a₃ ∧ d.may s₃ r Deed.change (d.own p) x ∧
          d.lent s₃ r Deed.change (d.own p) x g ∧
          d.who a₄ = p ∧ d.heard s₃ a₄ ∧
          ∃ s₄, s₄ = d.m.step s₃ a₄ ∧ ¬ d.may s₄ g Deed.change (d.own p) x ∧
            ¬ d.may s₄ r Deed.change (d.own p) x ∧
            d.who a₅ = g ∧ d.line a₅ = d.own p ∧ ¬ d.heard s₄ a₅ ∧
            d.holds (d.m.step s₄ a₅) p (d.own p)

/-- **W5.** A person who is not here enters by one act that is heard. After it
she is here and holds her own layer, which rests on the common layer and
follows it: she reads at every thing what the common layer says. One act of
her own then makes her own layer say a value.
Rests on: W5@1. -/
def W5 : Prop :=
  ∃ s p a b x v, d.Reached s ∧ d.m.inside a ∧ d.m.inside b ∧
    d.kind p = Kind.person ∧ ¬ d.here s p ∧ d.heard s a ∧
    ∃ s₁, s₁ = d.m.step s a ∧ d.here s₁ p ∧ d.holds s₁ p (d.own p) ∧
      d.ground ∈ d.below s₁ (d.own p) ∧ d.staysAt s₁ (d.own p) d.ground = none ∧
      (∀ y, d.reads s₁ (d.own p) y = d.says s₁ d.ground y) ∧
      d.who b = p ∧ d.line b = d.own p ∧ d.heard s₁ b ∧
      d.says (d.m.step s₁ b) (d.own p) x = Overlay.Says.value v

/-- **W6.** One person's own layer says a value at a thing. By one act she
lets a second person see it. By one act the second makes her own layer rest on
the first one's, and reads the value. The first changes it, and the second
reads the new value. The second puts an ask to the first one's layer; it is
heard, and the first is shown it.
Rests on: W6@1. -/
def W6 : Prop :=
  ∃ s p b a₁ a₂ a₃ a₄ x v v', d.Reached s ∧ d.m.inside a₁ ∧ d.m.inside a₂ ∧
    d.m.inside a₃ ∧ d.m.inside a₄ ∧ p ≠ b ∧ v ≠ v' ∧ d.here s p ∧ d.here s b ∧
    d.says s (d.own p) x = Overlay.Says.value v ∧
    d.says s (d.own b) x = Overlay.Says.silent ∧
    d.who a₁ = p ∧ d.heard s a₁ ∧
    ∃ s₁, s₁ = d.m.step s a₁ ∧ d.may s₁ b Deed.see (d.own p) x ∧
      d.who a₂ = b ∧ d.heard s₁ a₂ ∧
      ∃ s₂, s₂ = d.m.step s₁ a₂ ∧ d.own p ∈ d.below s₂ (d.own b) ∧
        d.reads s₂ (d.own b) x = Overlay.Says.value v ∧
        d.who a₃ = p ∧ d.heard s₂ a₃ ∧
        ∃ s₃, s₃ = d.m.step s₂ a₃ ∧ d.says s₃ (d.own p) x = Overlay.Says.value v' ∧
          d.reads s₃ (d.own b) x = Overlay.Says.value v' ∧
          d.who a₄ = b ∧ d.asks a₄ = some (d.own p) ∧ d.heard s₃ a₄ ∧
          d.shown (d.m.step s₃ a₄) p a₄

/-- **W7.** A person's own layer says a value at a thing where the common
layer is silent, and she may not change the common layer there. One act of
another party, heard, on the common layer's line, makes the common layer say
that value. After it she still may not change it there, and every "may" over
that thing of the common layer ties back to one who holds the common layer.
Rests on: W7@1. -/
def W7 : Prop :=
  ∃ s p m a x v, d.Reached s ∧ d.m.inside a ∧ p ≠ m ∧ d.here s p ∧
    d.says s (d.own p) x = Overlay.Says.value v ∧
    d.says s d.ground x = Overlay.Says.silent ∧
    ¬ d.may s p Deed.change d.ground x ∧
    d.who a = m ∧ d.line a = d.ground ∧ d.heard s a ∧
    ∃ s₁, s₁ = d.m.step s a ∧ d.says s₁ d.ground x = Overlay.Says.value v ∧
      ¬ d.may s₁ p Deed.change d.ground x ∧
      ∀ q dd, d.may s₁ q dd d.ground x →
        TiesTo d s₁ dd d.ground x (fun r => d.holds s₁ r d.ground) q

/-- **W8.** By acts of her own a party brings it about that a layer beside the
common layer says a value at a thing, while the common layer is silent there.
She and a second party bring it about that the second reads the value, while a
third still reads nothing there and the common layer is still silent. One act
of hers makes the common layer say the value, and the third reads it. One more
act of hers makes the common layer no longer say it, and the third reads what
the common layer then says.
Rests on: W8@1. -/
def W8 : Prop :=
  ∃ s m t u P h₁ h₂ a₃ a₅ x v, d.Reached s ∧ m ≠ t ∧ m ≠ u ∧ t ≠ u ∧ P ≠ d.ground ∧
    d.here s t ∧ d.here s u ∧ d.says s d.ground x = Overlay.Says.silent ∧
    d.reads s (d.own t) x = Overlay.Says.silent ∧
    d.reads s (d.own u) x = Overlay.Says.silent ∧
    d.By (fun r => r = m) h₁ ∧
    ∃ s₁, s₁ = d.m.run s h₁ ∧ d.says s₁ P x = Overlay.Says.value v ∧
      d.says s₁ d.ground x = Overlay.Says.silent ∧
      d.By (fun r => r = m ∨ r = t) h₂ ∧
      ∃ s₂, s₂ = d.m.run s₁ h₂ ∧ d.reads s₂ (d.own t) x = Overlay.Says.value v ∧
        d.reads s₂ (d.own u) x = Overlay.Says.silent ∧
        d.says s₂ d.ground x = Overlay.Says.silent ∧
        d.m.inside a₃ ∧ d.who a₃ = m ∧ d.heard s₂ a₃ ∧
        ∃ s₃, s₃ = d.m.step s₂ a₃ ∧ d.says s₃ d.ground x = Overlay.Says.value v ∧
          d.reads s₃ (d.own u) x = Overlay.Says.value v ∧
          d.m.inside a₅ ∧ d.who a₅ = m ∧ d.heard s₃ a₅ ∧
          d.says (d.m.step s₃ a₅) d.ground x ≠ Overlay.Says.value v ∧
          d.reads (d.m.step s₃ a₅) (d.own u) x = d.says (d.m.step s₃ a₅) d.ground x

/-- **W9.** The record holds a user's ask to the common layer, and an ask to
the code, by one who answers for the common layer, that names it. A deploy
brings a second design that keeps the old answers and takes nothing from the
inside. Under it, an act of hers that the first design would refuse is heard,
and then her reply to the waiting ask is heard and the user is shown it.
Rests on: W9@1. -/
def W9 (d' : Design w) : Prop :=
  ∃ s u m q b a r l x, d.Reached s ∧ d.who q = u ∧ d.asks q = some d.ground ∧
    q ∈ d.record s (d.line q) ∧ d.who b = m ∧ d.asks b = some d.code ∧ d.names b q ∧
    b ∈ d.record s (d.line b) ∧ d.answersFor s m d.ground ∧
    d.KeepsOldAnswers d' ∧ d.TakesNothingFromInside d' ∧
    d'.m.inside a ∧ d'.who a = m ∧ ¬ d.heard s a ∧ d'.heard s a ∧
    ∃ s₁, s₁ = d'.m.step s a ∧ d'.m.inside r ∧ d'.who r = m ∧
      d'.replies r = some (q, Reply.there l x) ∧ d'.heard s₁ r ∧
      d'.shown (d'.m.step s₁ r) u r

/-- **W10.** A party's act on the line of a layer in which she may not change
a thing is refused, and is on that line. Her ask to that layer, naming the
refused act, is heard, and one who answers for the layer is shown it. One act
of that one then lets her change the thing.
Rests on: W10@1. -/
def W10 : Prop :=
  ∃ s u h L a b c x, d.Reached s ∧ d.m.inside a ∧ d.m.inside b ∧ d.m.inside c ∧
    u ≠ h ∧ L ≠ d.own u ∧ ¬ d.may s u Deed.change L x ∧
    d.who a = u ∧ d.line a = L ∧ ¬ d.heard s a ∧
    ∃ s₁, s₁ = d.m.step s a ∧ a ∈ d.record s₁ L ∧
      d.who b = u ∧ d.asks b = some L ∧ d.names b a ∧ d.heard s₁ b ∧
      ∃ s₂, s₂ = d.m.step s₁ b ∧ d.answersFor s₂ h L ∧ d.shown s₂ h b ∧
        d.who c = h ∧ d.heard s₂ c ∧ d.may (d.m.step s₂ c) u Deed.change L x

end Design

/-! ## The theory, gathered

`Holds d named` says that the design holds every sentence of the "must hold"
statements. `named` are the few parties that the code knows by name (F3).
Two sentences have no field because they need a list that a design brings:
`TheirsToSet` (S40: which settings are theirs; `LayersToSet` is its form for
a choice that takes several holders) and `TightWall` (S35: what must never
be). Two are about a deploy and are gathered in `Deploy`. -/

/-- **This design holds them all.** One field for each sentence. -/
structure Holds {w : Sorts} (d : Design w) (named : w.Party → Prop) : Prop where
  recordGrows : d.RecordGrows
  everyActKept : d.EveryActKept
  refusedChangesNothing : d.RefusedChangesNothing
  actsChangeOnlyTheirLayer : d.ActsChangeOnlyTheirLayer
  namesOnlyEarlier : d.NamesOnlyEarlier
  sameInAnyOrder : d.SameInAnyOrder
  nothingByName : d.NothingByName named
  pointsKeep : d.PointsKeep
  ownIsOnesOwn : d.OwnIsOnesOwn
  onlyWithStanding : ∀ L, d.OnlyWithStanding L
  givenByAHolder : d.GivenByAHolder
  holdingGivenByAHolder : d.HoldingGivenByAHolder
  layerDeedsAreHolders : d.LayerDeedsAreHolders
  tiesBackToAPerson : d.TiesBackToAPerson
  nothingComesAlong : d.NothingComesAlong
  holdersArePeople : d.HoldersArePeople
  holderMayAll : d.HolderMayAll
  canLend : d.CanLend
  agentCanAnswerFor : d.AgentCanAnswerFor
  lentNeverEndsItsSource : d.LentNeverEndsItsSource
  thoseWhoMayCan : d.ThoseWhoMayCan d.ground
  someoneInsideMay : d.SomeoneInsideMay d.ground
  someoneInsideHolds : d.SomeoneInsideHolds d.ground
  contentCanBeAdded : d.ContentCanBeAdded
  canGive : d.CanGive d.ground
  canGiveJustThis : d.CanGiveJustThis d.ground
  enoughCanEnd : d.EnoughCanEnd
  endedOnlyByTheNumber : d.EndedOnlyByTheNumber
  letInOnlyByTheNumber : d.LetInOnlyByTheNumber
  numberLoweredOnlyByTheNumber : d.NumberLoweredOnlyByTheNumber
  closedOnlyByTheNumber : d.ClosedOnlyByTheNumber
  numberAtLeastTwo : d.NumberAtLeastTwo
  holdersCanEnd : d.HoldersCanEnd
  closedOnlyOnPurpose : d.ClosedOnlyOnPurpose
  holdersCanClose : d.HoldersCanClose
  canBeMadeToDecideBy : d.CanBeMadeToDecideBy
  decidedByIsData : d.DecidedByIsData
  decidedByReachesAll : d.DecidedByReachesAll
  judgedAtItsPoint : d.JudgedAtItsPoint
  pointNeverGoesBack : d.PointNeverGoesBack
  canAlwaysBringUp : d.CanAlwaysBringUp
  decidesAtThePoint : d.DecidesAtThePoint
  readIsNearestFirst : d.ReadIsNearestFirst
  everyoneMaySeeGround : d.EveryoneMaySeeGround
  anyoneCanRestOnGround : d.AnyoneCanRestOnGround
  entryFollowsGround : d.EntryFollowsGround
  canStayOrFollow : d.CanStayOrFollow
  readsMoveOnlyWithWhatSheFollows : d.ReadsMoveOnlyWithWhatSheFollows
  entryGivesOwnLayer : d.EntryGivesOwnLayer
  canAlwaysEnter : d.CanAlwaysEnter
  canAddToOwn : d.CanAddToOwn
  canMakeALayer : d.CanMakeALayer
  canTakeBackOwn : d.CanTakeBackOwn
  canRestOnAnother : d.CanRestOnAnother
  canMoveToGround : d.CanMoveToGround
  canBeTriedFirst : d.CanBeTriedFirst
  nothingExposed : d.NothingExposed
  shownOnlyIfHers : d.ShownOnlyIfHers
  whoAnswersSees : d.WhoAnswersSees
  groundAnswerersAreItsMaintainers : d.GroundAnswerersAreItsMaintainers
  softwareIsOnlyAName : d.SoftwareIsOnlyAName
  groundChangedAsOneself : d.GroundChangedAsOneself
  canAlwaysAsk : d.CanAlwaysAsk d.RoadOpen
  askChangesNothing : d.AskChangesNothing
  replyNamesItsAsk : d.ReplyNamesItsAsk
  canReplyWhileAnswered : d.CanReplyWhileAnswered
  askIsShown : d.AskIsShown
  answerIsShown : d.AnswerIsShown
  canRaiseOwnAct : d.CanRaiseOwnAct
  roadStaysShown : d.RoadStaysShown
  noChainRevisits : d.NoChainRevisits
  needsCodeNamesARequest : d.NeedsCodeNamesARequest

/-- **A deploy that the statements allow.** It keeps the old answers and takes
nothing from the inside. -/
structure Deploy {w : Sorts} (d d' : Design w) : Prop where
  keepsOldAnswers : d.KeepsOldAnswers d'
  takesNothingFromInside : d.TakesNothingFromInside d'

/-- **This design can run every walk.** W9 needs a second design, the one
that a deploy brings. -/
structure Runs {w : Sorts} (d : Design w) : Prop where
  w1 : d.W1
  w2 : d.W2
  w3 : d.W3
  w4 : d.W4
  w5 : d.W5
  w6 : d.W6
  w7 : d.W7
  w8 : d.W8
  w9 : ∃ d' : Design w, d.W9 d'
  w10 : d.W10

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
holds it, answers for it, may see, change and give in it exactly when it is
one of the owners. -/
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
  holds := fun g p _ => p ∈ g.owners
  number := fun _ _ => 1
  closes := fun _ => none
  staysAt := fun _ _ _ => none
  saidAt := fun g _ _ _ => Overlay.Says.value g.setting
  judgedAt := fun _ _ => 0
  voice := fun _ => none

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
  refine ⟨p, ⟨?_, ⟨⟨p, Act.setting 0⟩, hne, rfl⟩, trivial⟩, hp⟩
  cases p with
  | system => exact absurd rfl hne
  | person n => exact Or.inl rfl

end Sketch

end Softland.Theory
