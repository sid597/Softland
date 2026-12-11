import Softland.Theory
import Softland.M0.World
import Softland.M0.Read

/-!
# M0 as a `Theory.Design`

The store's gate at `f12eebfb` (M0), filled into the questions that every
design answers (`Softland.Theory.Design`), so that each sentence of
`Theory.lean` is stated of M0 in Lean. The reading is the one of the brief
`proofs/pages/briefs/run-1/b2-m0-against-the-forms.md` for the questions of
RUN 1, and of `proofs/pages/briefs/run-2/b1-m0-against-the-theory.md` for the
seven that RUN 2 added; where the code makes a line of it wrong, this file
builds what the code supports and `proofs/pages/6-m0-against-the-theory.md`
says so.

Each question is first a computable function of the rows (`State`), used by
the checks in `Softland.M0.Forms`; the design then reads them off the rows
with the answers kept under act-ids forgotten (`State.forgetAnswers`): no
question but "heard" reads them, and "heard" reads the rows as they are.

The answers, in one line each:

* **State**: the rows, and beside them the line of acts (`DState`). M0 keeps
  rows, not the line: the line is added here and not compared with the code.
* **Party**: an id (`Id`). Kind: a person, an agent, a run; `:system` is the
  software's name. Every id that names no party (anyone, anyone signed in, a
  lane, a bare name) is given the kind `deployer`, the one kind left: M0 has no
  party for whoever deploys, which sends under the system's name. No such id
  is ever here, and an act it sends is refused `who-not-a-party`.
* **Layer**: a lane. **Ground**: the base. **Code**: none in M0; the field holds
  a bare name (`noLane`) that no question reads.
* **Thing**: an entity and a key, in a lane: a plain key, a setting on the
  lane, the lane's limits, a permission's id.
* **Says**: the row at the place: a value; a retract, an end, or a used yes
  ("nothing here"); no row (silent).
* **Below**: the lane's builds-on setting. Its value is opaque in M0 (`lanes n`);
  `lanesOf` reads `n` as a list of lanes (1 is the base).
* **Reads**: not modelled by M0. Defined here from "says" and "below", nearest
  first, leaving out each lane that the lane's reader may not see (R23). The
  reader of a person's own lane is that person; of the base, the system; of
  any other lane, one not signed in. By the documents, not compared with the
  code.
* **Own**: a person's own lane is the one the system makes at her first
  sign-in, `u(99+n)` for `person.n`: `u100` for the first person, `u101` for
  the second. An agent's own is its person's (M0 gives an agent no lane); the
  system's is the base. **Here**: the own lane is made.
* **May see**: R23. **May change**: some act of the party that changes the
  thing and names one of the lane's permissions or none passes the gate's
  check of standing and of that fact (`standing`, `factFault`): for a plain
  thing, a standing permission that allows writing now (or a yes for exactly
  that act); for a setting, an owner over the lane (the depot: nobody, it takes
  one write); for the limits, the system; for a permission's id, whoever may
  give at it, change it, or end it. **May give**: a standing permission whose
  right to give is not empty. In a lane that is not made, change and give are
  the rule for who may make it: a person or the system (`firstPermission`).
  Seeing a lane that is not made follows R23 (nobody), unless `startSees`.
* **Came from**: the giver of the permission that the "may" rests on, and the
  holder of the permission it is lent from. **Lent**: the latter.
* **Answers for**: holds an owner's permission over the lane's default group
  that stands on its own (the gate's owners table).
* **Decides by**: the store's own things that the gate or the read reads: a
  permission's id, every setting on the lane, the limits. Fixed by the code.
* **Asks, replies, names, shown**: M0 has none.

The seven of RUN 2:

* **Holds**: an owner of the lane, as answers for (the gate's owners table):
  an owner's permission over the lane's default group that stands on its own.
  The software's name can hold; an agent cannot, since what it has is lent.
* **Number**: 1 in every lane: one owner alone does each deed over the lane.
* **Closes**: no act says "close".
* **Stays at**: nothing stays at a point. **Said at**: M0 keeps no past; a
  lane "said at" every point what it says now. Every result that leans on it
  is marked "M0 keeps no points".
* **Judged at**: 0 for every act: the gate judges an act by its own lane's
  rows alone.
* **Voice**: read off the act alone, as the theory asks. A fact that writes an
  owner's permission of the lane (a give, or a change that raises one) names
  its holder: "let her in". An end names a permission's id and no party, so
  M0's act cannot say "end her holding": no act of M0 has that voice. Nothing
  sets a number.
-/

namespace Softland.M0.Design

open Softland.M0

deriving instance DecidableEq for Softland.Overlay.Says

/-! ## The questions, on the rows -/

/-- An entity and a key: a thing of a lane. -/
abbrev Thing := Id × Key

/-- The kind of a party. -/
def kindOf : Id → Softland.Theory.Kind
  | .person _ => .person
  | .agent _ => .agent
  | .run _ => .run
  | .system => .software
  | _ => .deployer

/-- The own lane of `person.n`. -/
def ownOfPerson (n : Nat) : Id := .uuid (99 + n)

/-- No lane: what `own` gives to an id that has no lane of its own, and the
code layer, which M0 does not have. -/
def noLane : Id := .name 0

/-- The lane that is a party's own. -/
def own (r : Roots) : Id → Id
  | .person n => ownOfPerson n
  | .agent n =>
    match r.rootOf n with
    | some m => ownOfPerson m
    | none => noLane
  | .system => .base
  | _ => noLane

/-- The party has entered: its own lane is made. -/
def here (r : Roots) (s : State) (p : Id) : Bool := own r p != noLane && s.laneMade (own r p)

/-- What a row says. -/
def saysOf : Option Row → Overlay.Says Val
  | none => .silent
  | some (.holds v) => .value v
  | some .cleared => .retract
  | some .used => .retract

def says (s : State) (L : Id) (x : Thing) : Overlay.Says Val := saysOf (s.row ⟨L, x.1, x.2⟩)

/-- The lanes that an opaque builds-on value names. -/
def lanesOf : Nat → List Id
  | 0 => []
  | 1 => [.base]
  | 2 => [laneA]
  | 3 => [laneS]
  | 4 => [laneA, .base]
  | 5 => [laneS, .base]
  | n => [.uuid n]

/-- What a lane rests on: its builds-on setting. -/
def below (s : State) (L : Id) : List Id :=
  match s.row ⟨L, L, .buildsOn⟩ with
  | some (.holds (.lanes n)) => lanesOf n
  | _ => []

/-- Who reads a read from a lane. -/
def readerOf : Id → Option Id
  | .base => some .system
  | .uuid m => if 100 ≤ m then some (.person (m - 99)) else none
  | _ => none

def seesLane (s : State) (L : Id) (asker : Option Id) : Bool := maySee s L asker == .yes

/-- The lanes a read from `L` looks through, nearest first, each one that its
reader may see. -/
def readStack (s : State) (L : Id) : List Id :=
  (L :: below s L).filter (fun M => seesLane s M (readerOf L))

def reads (s : State) (L : Id) (x : Thing) : Overlay.Says Val :=
  Overlay.read ((readStack s L).map (fun M y => says s M y)) x

/-- What the gate lets make a lane: a person or the system as the first
owner, sent by that owner or the system (`firstPermission`). -/
def mayStart (p : Id) : Bool := p == .system || p.kind == some .person

/-- The permission ids of a lane that hold a permission. -/
def permIds (s : State) (L : Id) : List Nat :=
  s.facts.filterMap fun (pl, r) =>
    if pl.lane == L && pl.k == .permission then
      match pl.e, r with
      | .uuid n, .holds (.perm _) => some n
      | _, _ => none
    else none

/-- One fact of one party in one lane, under a permission or none. -/
def probe (p L : Id) (perm : Option Nat) (f : Fact) : Act :=
  { id := 0, who := p, lane := L, permission := perm, facts := [f] }

/-- The gate's checks of standing and of the one fact pass. -/
def passes (s : State) (a : Act) (f : Fact) : Bool :=
  declaration a == none && standing s a == none && factFault s a (under s a) f == none

def holdersC : List Id := [firstPerson, secondPerson, agentA, .system, .anyone, .anyoneSignedIn]
def allowsC : List Allows := [seeOnly, allowsSW, allowsSWG, ownerAllows]

/-- The facts that change a thing, as a party under a permission would send
them: for a plain thing a value and a retract; for a setting its one kind of
value; for the limits, the default limits; at an empty permission id, every
give of the world (yeses included); at a permission, its end and its change to
each allows of the world. -/
def cands (s : State) (p L : Id) (perm : Option Nat) (x : Thing) : List Fact :=
  match x with
  | (e, .plain k) => [{ e := e, k := .plain k, v := some (.plain 1) }, { e := e, k := .plain k }]
  | (e, .permission) =>
    match e with
    | .uuid n =>
      match s.row (permPlace L n) with
      | none =>
        (holdersC.flatMap fun h => allowsC.flatMap fun al => [none, perm].map fun l =>
          permFactOf n (mkPerm h al (.defaultGroup L) p perm l)) ++
        ([secondPerson, agentA].flatMap fun h => yesTargets.flatMap fun (_, t) => [none, perm].map fun l =>
          permFactOf n (mkPerm h allowsSW (.exactAct (hexOf t)) p perm l))
      | some r =>
        match heldPermission (some r) with
        | some t => endOf n :: allowsC.map fun al => permFactOf n { t with allows := al }
        | none => []
    | _ => []
  | (e, .depot) => if e == L then [{ e := e, k := .depot, v := some (.depot (depotAtMaking L)) }] else []
  | (e, .buildsOn) => if e == L then [{ e := e, k := .buildsOn, v := some (.lanes 1) }] else []
  | (e, .markedKeys) => if e == L then [{ e := e, k := .markedKeys, v := some (.keySet 1) }] else []
  | (e, .whoMayReadActs) => if e == L then [{ e := e, k := .whoMayReadActs, v := some (.readWord .everyone) }] else []
  | (e, .limits) => if e == L then [{ e := e, k := .limits, v := some (.limits {}) }] else []

/-- The permission ids under which a party's act in a lane has standing. -/
def ownIds (s : State) (p L : Id) : List Nat :=
  (permIds s L).filter fun n => standing s (probe p L (some n) { e := plainEntity, k := plainKey }) == none

/-- What a "may change" rests on: for each way the gate would let the party
change the thing, the permission named (or, for her own permission ended with
none named, that permission), or none for a rule of the code. -/
def changeGrounds (s : State) (p L : Id) (x : Thing) : List (Option Perm) :=
  if !p.author then [] else
  let viaNone := (cands s p L none x).filterMap fun f =>
    if passes s (probe p L none f) f then
      some (if endFact f then heldPermission (s.row (placeOf (probe p L none f) f)) else none)
    else none
  let viaOwn := (permIds s L).filterMap fun n =>
    if (cands s p L (some n) x).any (fun f => passes s (probe p L (some n) f) f) then
      some (heldPermission (s.row (permPlace L n)))
    else none
  viaNone ++ viaOwn

/-- What a "may see" rests on: the permission that lets her see (R23). -/
def seeGrounds (s : State) (L p : Id) : List (Option Perm) := _root_.Id.run do
  if !s.laneMade L then return []
  for h in seePlan (some p) do
    let ids := (s.byHolder.filter (fun x => x.1 == L && x.2.1 == h)).map (·.2.2)
    if maxHolderPermissions < ids.length then return []
    for id in ids do
      let (vs, whole) := climb s L id
      if whole && seesUnder L (some p) (vs.map (·.2)) then
        return [heldPermission (s.row (permPlace L id))]
  return []

/-- What a "may give" rests on: her standing permissions over the lane whose
right to give, now, is not empty. -/
def giveGrounds (s : State) (p L : Id) : List (Option Perm) :=
  if !p.author then [] else
  (ownIds s p L).filterMap fun n =>
    match under s (probe p L (some n) { e := plainEntity, k := plainKey }) with
    | some o => if o.says.covers == .defaultGroup L && !o.allows.give.isEmpty then some (some o.says) else none
    | none => none

/-- All that a "may" rests on; it holds when the list is not empty. In a lane
not made: the rule for who may make it (seeing too, if `startSees`). -/
def grounds (startSees : Bool) (s : State) (p : Id) (dd : Softland.Theory.Deed) (L : Id) (x : Thing) :
    List (Option Perm) :=
  if !s.laneMade L then
    (if mayStart p && (startSees || dd != .see) then [none] else [])
  else
    match dd with
    | .see => seeGrounds s L p
    | .change => changeGrounds s p L x
    | .give => giveGrounds s p L

def may (startSees : Bool) (s : State) (p : Id) (dd : Softland.Theory.Deed) (L : Id) (x : Thing) : Bool :=
  !(grounds startSees s p dd L x).isEmpty

/-- The holder of the permission that a permission is lent from. -/
def lentHolder (s : State) (L : Id) (v : Perm) : Option Id :=
  v.lentFrom.bind fun l => (heldPermission (s.row (permPlace L l))).map (·.holder)

def cameFrom (startSees : Bool) (s : State) (p : Id) (dd : Softland.Theory.Deed) (L : Id) (x : Thing)
    (q : Id) : Bool :=
  (grounds startSees s p dd L x).any fun g =>
    match g with
    | some v => v.givenBy == q || lentHolder s L v == some q
    | none => false

def lent (startSees : Bool) (s : State) (p : Id) (dd : Softland.Theory.Deed) (L : Id) (x : Thing)
    (q : Id) : Bool :=
  (grounds startSees s p dd L x).any fun g =>
    match g with
    | some v => lentHolder s L v == some q
    | none => false

/-- An owner of the lane, as the gate's owners table keeps them. -/
def answersFor (s : State) (p L : Id) : Bool :=
  s.owners.any fun (l, n) => l == L && (heldPermission (s.row (permPlace L n))).map (·.holder) == some p

/-- The store's own things, which the gate or the read reads. -/
def decidesBy (L : Id) (x : Thing) : Bool :=
  x.2.store && (if x.2 == .permission then x.1.isUuid else x.1 == L)

/-- What an act says about its lane itself, read off the act: the first fact
that writes an owner's permission of the lane lets its holder in. An end
names an id, not a party, and says nothing. -/
def voiceOf (a : Act) : Option (Softland.Theory.Voice Id) :=
  a.facts.findSome? fun f =>
    if f.k == .permission then
      match f.perm with
      | some v => if ownerOfTheLane a.lane (some v) then some (.letIn v.holder) else none
      | none => none
    else none

/-! ## The design -/

/-- The design's state: the rows, and the line of every act, heard or
refused, beside them. -/
structure DState where
  rows : State
  line : List Act
  deriving DecidableEq

abbrev sorts : Softland.Theory.Sorts where
  State := DState
  Act := Act
  Party := Id
  Layer := Id
  Thing := Thing
  Val := Val

/-- The rows that the questions read: all but the answers under act-ids. -/
abbrev DState.view (s : DState) : State := s.rows.forgetAnswers

/-- M0 with the line beside it. `ins` says which acts are from inside:
`insideSelf` (sent as herself) or `inside r` (both kinds). -/
def dmachine (ins : Act → Bool) : Machine DState Act where
  step := fun s a => ⟨step s.rows a, s.line ++ [a]⟩
  birth := ⟨birth, setupActs⟩
  inside := fun a => ins a = true

/-- **M0 as a design.** -/
def design (r : Roots) (ins : Act → Bool) (startSees : Bool := false) : Softland.Theory.Design sorts where
  m := dmachine ins
  who := fun a => a.who
  kind := kindOf
  line := fun a => a.lane
  names := fun _ _ => False
  heard := fun s a => judge s.rows a = .passed
  record := fun s L => s.line.filter (fun a => a.lane == L)
  says := fun s L x => says s.view L x
  below := fun s L => below s.view L
  reads := fun s L x => reads s.view L x
  ground := .base
  code := noLane
  own := own r
  here := fun s p => here r s.view p = true
  may := fun s p dd L x => may startSees s.view p dd L x = true
  cameFrom := fun s p dd L x q => cameFrom startSees s.view p dd L x q = true
  lent := fun s p dd L x q => lent startSees s.view p dd L x q = true
  answersFor := fun s p L => answersFor s.view p L = true
  asks := fun _ => none
  replies := fun _ => none
  shown := fun _ _ _ => False
  decidesBy := fun _ L x => decidesBy L x = true
  holds := fun s p L => answersFor s.view p L = true
  number := fun _ _ => 1
  closes := fun _ => none
  staysAt := fun _ _ _ => none
  saidAt := fun s L _ x => says s.view L x
  judgedAt := fun _ _ => 0
  voice := voiceOf

/-- The roots of the small and the full world: agent 1 is the first person's. -/
abbrev roots : Roots := World.full.roots

/-- From inside, sent as herself. -/
abbrev dSelf : Softland.Theory.Design sorts := design roots insideSelf
/-- From inside, both kinds. -/
abbrev dBoth : Softland.Theory.Design sorts := design roots (inside roots)

/-! ## What holds by the shape of the design -/

section
variable (r : Roots) (ins : Act → Bool) (ss : Bool)

/-- A refused act, or a repeat, leaves the rows the questions read as they were. -/
theorem view_of_not_passed (s : State) (a : Act) (h : judge s a ≠ .passed) :
    (step s a).forgetAnswers = s.forgetAnswers := by
  unfold step
  cases hj : judge s a with
  | passed => exact absurd hj h
  | refused w => rfl
  | «repeat» => rfl

/-- **The record only grows** (the line is added, not compared). -/
theorem recordGrows : (design r ins ss).RecordGrows := by
  intro s _ a _ L
  refine ⟨[a].filter (fun b => b.lane == L), ?_⟩
  show (s.line ++ [a]).filter _ = _
  rw [List.filter_append]
  rfl

/-- **Every act is kept** (the line is added, not compared). -/
theorem everyActKept : (design r ins ss).EveryActKept := by
  intro s _ a _
  constructor
  · show (s.line ++ [a]).filter (fun b => b.lane == a.lane) = s.line.filter (fun b => b.lane == a.lane) ++ [a]
    rw [List.filter_append]
    simp
  · intro L hL
    show (s.line ++ [a]).filter (fun b => b.lane == L) = s.line.filter (fun b => b.lane == L)
    rw [List.filter_append]
    have : (a.lane == L) = false := by
      simp only [beq_eq_false_iff_ne, ne_eq]
      exact fun h => hL h.symm
    simp [this]


/-- Every question but "heard", "shown" and the line reads the rows with the
answers forgotten: two states with the same such rows answer them alike. -/
theorem unchanged_of_view (s t : DState) (e : t.rows.forgetAnswers = s.rows.forgetAnswers) :
    (design r ins ss).Unchanged s t := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro L; funext x; show says s.view L x = says t.view L x; simp only [DState.view, e]
  · intro L; funext x; show reads s.view L x = reads t.view L x; simp only [DState.view, e]
  · intro L; show below s.view L = below t.view L; simp only [DState.view, e]
  · intro _ _; rfl
  · intro p dd L x
    show may ss s.view p dd L x = true ↔ may ss t.view p dd L x = true
    simp only [DState.view, e]
  · intro p dd L x q
    show cameFrom ss s.view p dd L x q = true ↔ cameFrom ss t.view p dd L x q = true
    simp only [DState.view, e]
  · intro p dd L x q
    show lent ss s.view p dd L x q = true ↔ lent ss t.view p dd L x q = true
    simp only [DState.view, e]
  · intro p L
    show answersFor s.view p L = true ↔ answersFor t.view p L = true
    simp only [DState.view, e]
  · intro _; rfl
  · intro p L
    show answersFor s.view p L = true ↔ answersFor t.view p L = true
    simp only [DState.view, e]
  · intro _ _; exact Iff.rfl
  · intro p
    show here r s.view p = true ↔ here r t.view p = true
    simp only [DState.view, e]

/-- **A refused act changes nothing** but the record: every question reads
the rows, and a refused act writes none of them. -/
theorem refusedChangesNothing : (design r ins ss).RefusedChangesNothing := by
  intro s _ a _ hn
  exact unchanged_of_view r ins ss s ((dmachine ins).step s a) (view_of_not_passed s.rows a hn)

/-! Empty on M0: M0 has no names, asks, replies, nor anyone shown an act; its
number never moves, and no act is judged at a point. Each of these holds only
for that. -/

theorem empty_namesOnlyEarlier : (design r ins ss).NamesOnlyEarlier := by
  intro _ _ _ _ _ b hb; exact hb.elim
theorem empty_shownOnlyIfHers : (design r ins ss).ShownOnlyIfHers := by
  intro _ _ _ _ h; exact h.elim
theorem empty_askChangesNothing : (design r ins ss).AskChangesNothing := by
  intro _ _ _ _ h; exact absurd rfl h
theorem empty_replyNamesItsAsk : (design r ins ss).ReplyNamesItsAsk := by
  intro _ _ _ _ q k h; cases h
theorem empty_canReplyWhileAnswered : (design r ins ss).CanReplyWhileAnswered := by
  intro _ _ q L _ h; cases h
theorem empty_askIsShown : (design r ins ss).AskIsShown := by
  intro _ _ _ _ L h; cases h
theorem empty_answerIsShown : (design r ins ss).AnswerIsShown := by
  intro _ _ _ _ _ q h; exact h.elim
theorem empty_roadStaysShown : (design r ins ss).RoadStaysShown := by
  constructor
  · intro _ _ _ _ L h; cases h
  · intro _ _ _ _ _ q h; exact h.elim
theorem empty_noChainRevisits : (design r ins ss).NoChainRevisits := by
  intro _ _ _ _ _ q hp
  cases hp with
  | one _ _ h _ _ => exact absurd rfl h
  | more _ _ _ h _ _ => exact absurd rfl h
theorem empty_needsCodeNamesARequest : (design r ins ss).NeedsCodeNamesARequest := by
  intro _ _ _ _ q h; cases h
/-- The number is 1 in every state, so it is never lowered. -/
theorem empty_numberLoweredOnlyByTheNumber : (design r ins ss).NumberLoweredOnlyByTheNumber := by
  intro _ _ _ _ L _ h; exact absurd h (Nat.lt_irrefl 1)
/-- Every act is judged at the point 0, which never moves. -/
theorem empty_pointNeverGoesBack : (design r ins ss).PointNeverGoesBack := by
  intro _ _ _ _
  exact ⟨fun _ _ => rfl, fun _ => Nat.le_refl 0, fun _ => ⟨Nat.zero_le _, fun _ _ => Nat.le_refl 0⟩⟩

/-- **No verdict at a point** (M0 keeps no points): what the base said at a
point is what it says now, so two states in which the base says the same now
never differ in what it said at the point where an act is judged. -/
theorem not_decidesAtThePoint : ¬ (design r ins ss).DecidesAtThePoint := by
  rintro ⟨x, a, s, t, _, _, _, _, ⟨_, hsays, hsaid, _⟩, _, _⟩
  exact hsaid (hsays x)

/-- **Not one's own alone**: the software's name has the base as its own. M0
gives the system no lane but the base, and an agent none (its own is its
person's). -/
theorem not_ownIsOnesOwn : ¬ (design r ins ss).OwnIsOnesOwn := fun h => (h.2 .system).1 rfl

/-- From inside, sent as herself: never under the software's name. -/
theorem insideIsPeopleAgentsRuns_self : (design r insideSelf ss).InsideIsPeopleAgentsRuns := by
  intro a ha
  have ha' : insideSelf a = true := ha
  show kindOf a.who ≠ _ ∧ kindOf a.who ≠ _
  unfold insideSelf at ha'
  cases hw : a.who <;> simp_all [Id.kind, kindOf]

/-- From inside, sent as herself, no act is under the software's name, so none
that changes the base. -/
theorem groundChangedAsOneself_self : (design r insideSelf ss).GroundChangedAsOneself := by
  intro _ _ a ha _ _
  exact (insideIsPeopleAgentsRuns_self r ss a ha).1

end

/-! ## Breaks, as theorems about the concrete design -/

/-- The making act of her own lane, at her first sign-in, is from inside (of
the second kind) and sent under the software's name. -/
theorem not_insideIsPeopleAgentsRuns_both : ¬ dBoth.InsideIsPeopleAgentsRuns := by
  intro h
  have hin : dBoth.m.inside firstSignIn := by
    show inside roots firstSignIn = true
    decide
  exact (h firstSignIn hin).1 rfl

/-- **Not whole-lane.** At the first start, the first person may change a plain
thing of the base and not the base's limits. -/
theorem not_standingIsWholeLayer (ins : Act → Bool) :
    ¬ (design roots ins).StandingIsWholeLayer := by
  intro h
  have hr : (design roots ins).Reached (design roots ins).m.birth := (design roots ins).m.reach_refl _
  have h1 : may false birth.forgetAnswers firstPerson .change .base (plainEntity, plainKey) = true := by
    decide
  have h2 : may false birth.forgetAnswers firstPerson .change .base (.base, .limits) = false := by
    decide
  have h3 : may false birth.forgetAnswers firstPerson .change .base (.base, .limits) = true :=
    h _ hr firstPerson .change .base (plainEntity, plainKey) (.base, .limits) h1
  rw [h2] at h3
  cases h3

/-- At the first start the system holds the base: it is the base's one owner. -/
theorem system_holds_base_at_birth : answersFor birth.forgetAnswers .system .base = true := by
  decide

/-- **A holder that is no person**: at the first start the software's name
holds the base. -/
theorem not_holdersArePeople (ins : Act → Bool) : ¬ (design roots ins).HoldersArePeople := by
  intro h
  have hr : (design roots ins).Reached (design roots ins).m.birth := (design roots ins).m.reach_refl _
  have := h _ hr .system .base system_holds_base_at_birth
  cases this

/-- **The software's name is more than a name**: at the first start it holds
the base. -/
theorem not_softwareIsOnlyAName (ins : Act → Bool) : ¬ (design roots ins).SoftwareIsOnlyAName := by
  intro h
  have hr : (design roots ins).Reached (design roots ins).m.birth := (design roots ins).m.reach_refl _
  exact ((h _ hr .system rfl).1 .base).2 system_holds_base_at_birth

/-- **The base's answerer is no maintainer**: at the first start the system
answers for the base, and it is no person and no agent. -/
theorem not_groundAnswerersAreItsMaintainers (ins : Act → Bool) :
    ¬ (design roots ins).GroundAnswerersAreItsMaintainers := by
  intro h
  have hr : (design roots ins).Reached (design roots ins).m.birth := (design roots ins).m.reach_refl _
  have hk := ((h _ hr .system).mp system_holds_base_at_birth).1
  rcases hk with hk | hk <;> cases hk

/-- **A holder may not do every deed**: at the first start the system holds
the base and may not change its depot, which takes one write. -/
theorem not_holderMayAll (ins : Act → Bool) : ¬ (design roots ins).HolderMayAll := by
  intro h
  have hr : (design roots ins).Reached (design roots ins).m.birth := (design roots ins).m.reach_refl _
  have h1 : may false birth.forgetAnswers .system .change .base (.base, .depot) = false := by
    decide
  have h2 : may false birth.forgetAnswers .system .change .base (.base, .depot) = true :=
    h _ hr .system .base system_holds_base_at_birth .change (.base, .depot)
  rw [h1] at h2
  cases h2

/-- **No ask at all**: at the first start the system is here, sends from
inside (both kinds) and answers for the base, so the road to the code is open
to it, and no act of M0 is an ask. -/
theorem not_canAlwaysAsk_both : ¬ dBoth.CanAlwaysAsk dBoth.RoadOpen := by
  intro h
  have hr : dBoth.Reached dBoth.m.birth := dBoth.m.reach_refl _
  have hhere : here roots birth.forgetAnswers .system = true := by decide
  have hin : dBoth.ActsInside .system := ⟨firstSignIn, by show inside roots firstSignIn = true; decide, rfl⟩
  have hroad : dBoth.RoadOpen dBoth.m.birth .system noLane :=
    ⟨by decide, Or.inr (Or.inr ⟨rfl, system_holds_base_at_birth⟩)⟩
  obtain ⟨a, _, _, ha, _⟩ := h _ hr .system noLane hhere hin hroad
  cases ha

/-- **No act can be raised**: after her first sign-in, the system's making act
is on her lane's line, the system is here, and no act of M0 is an ask. -/
theorem not_canRaiseOwnAct_both : ¬ dBoth.CanRaiseOwnAct := by
  intro h
  have hin : dBoth.m.inside firstSignIn := by
    show inside roots firstSignIn = true
    decide
  have hr : dBoth.Reached (dBoth.m.step dBoth.m.birth firstSignIn) :=
    dBoth.m.reach_trans (dBoth.m.reach_refl _) (dBoth.m.reach_step _ _ hin)
  have hmem : firstSignIn ∈ dBoth.record (dBoth.m.step dBoth.m.birth firstSignIn) (dBoth.line firstSignIn) := by
    show firstSignIn ∈ (setupActs ++ [firstSignIn]).filter (fun b => b.lane == firstSignIn.lane)
    decide
  have hown : dBoth.line firstSignIn ≠ dBoth.own (dBoth.who firstSignIn) := by decide
  have hhere : dBoth.here (dBoth.m.step dBoth.m.birth firstSignIn) (dBoth.who firstSignIn) := by
    show here roots (step birth firstSignIn).forgetAnswers .system = true
    decide
  obtain ⟨b, _, _, hb, _⟩ := h _ hr firstSignIn hmem hown hhere
  cases hb

/-- What the system's "may" over the base's limits came from, at the first
start: the system alone. -/
theorem cameFrom_system_limits (q : Id)
    (h : cameFrom false birth.forgetAnswers .system .change .base (.base, .limits) q = true) :
    q = .system := by
  have hg : grounds false birth.forgetAnswers .system .change .base (.base, .limits) =
      [none, some { holder := .system, allows := ownerAllows, covers := .defaultGroup .base, givenBy := .system }] := by
    decide
  unfold cameFrom at h
  rw [hg] at h
  simp [lentHolder] at h
  exact h.symm

/-- **The chain ends at the system**, at the first start: the system's "may"
over the base's limits ties back to no person. -/
theorem not_tiesBackToAPerson (ins : Act → Bool) : ¬ (design roots ins).TiesBackToAPerson := by
  intro h
  let d := design roots ins
  have hr : d.Reached d.m.birth := d.m.reach_refl _
  have hmay : d.may d.m.birth .system .change .base (.base, .limits) := by
    show may false birth.forgetAnswers .system .change .base (.base, .limits) = true
    decide
  have ht := h _ hr .system .change .base (.base, .limits) hmay
  have key : ∀ p, Softland.Theory.TiesTo d d.m.birth .change .base (.base, .limits)
      (fun r => d.kind r = .person ∧ ∀ q, ¬ d.cameFrom d.m.birth r .change .base (.base, .limits) q) p →
      p = .system → False := by
    intro p hp
    induction hp with
    | atRoot p hroot _ =>
      intro hp; subst hp; exact absurd hroot.1 (by simp [d, design, kindOf])
    | through p q _ hcf _ ih =>
      intro hp; subst hp
      exact ih (cameFrom_system_limits q hcf)
  exact key _ ht rfl

end Softland.M0.Design
