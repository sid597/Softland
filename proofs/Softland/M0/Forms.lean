import Softland.M0.Design
import Softland.M0.Text
import Softland.Search

/-!
# M0 held to the theory: a bounded check for each sentence

RUN 2. Each check reads the questions of `Softland.M0.Design` on the rows and
searches the full world of `Softland.M0.World`, breadth first, by the
`freshMachine`'s step (every act under a new act-id; a repeat is shown on M0
itself by a replay). Each prints one result: a shortest history that breaks
the sentence, or the depth and the number of states or steps to which it
stands. Nothing here is a proof; a search that finds nothing says only that.

The sentences that `Softland.M0.Design` proves, or proves empty, have no
check here. `m0 forms [NAME]` runs every check, or the one named. Each
docstring names the sentence of `Softland/Theory.lean` it checks.
-/

namespace Softland.M0.Forms

open Softland.M0 Softland.M0.Text Softland.M0.Design Softland.Search
open Softland.Theory (Deed)

/-! ## The world of the checks -/

abbrev St := State
abbrev Hist := List Act

def fstep (s : St) (a : Act) : St := (step s a).forgetAnswers
def start : St := birth.forgetAnswers

def parties : List Id := [firstPerson, secondPerson, agentA, .system]
def partiesAll : List Id := parties ++ [.anyone, .anyoneSignedIn]
def lanesL : List Id := [.base, laneA, laneS]
/-- The lanes in which the world sends every kind of act (the third is only made). -/
def actLanes : List Id := [.base, laneA]
def plainThings : List Thing := [(plainEntity, plainKey), (plainEntity, .plain (.name 11))]
def settingKeys : List Key := [.depot, .buildsOn, .markedKeys, .whoMayReadActs, .limits]
def deeds : List Deed := [.see, .change, .give]

def rowIds (s : St) (L : Id) : List Nat :=
  s.facts.filterMap fun (pl, _) =>
    if pl.lane == L && pl.k == .permission then pl.e.uuidNat else none

/-- The things of a lane that a check looks at: two plain things, the five
settings and the limits, every permission id that holds a row, and two
spare ids. -/
def things (s : St) (L : Id) : List Thing :=
  plainThings ++ settingKeys.map (fun k => (L, k)) ++
    ((rowIds s L ++ [4, 5]).eraseDups.map fun i => (.uuid i, .permission))

def allThings (s : St) : List Thing := (lanesL.flatMap (things s)).eraseDups

/-- The things that the world's acts can make say something: all but the
second plain thing, which no act of the world writes. -/
def goalThings (s : St) (L : Id) : List Thing :=
  (things s L).filter (· != (plainEntity, .plain (.name 11)))

/-- A class of things, to report a sentence for each. -/
def thingClass : Thing → String
  | (_, .plain _) => "plain"
  | (_, .permission) => "permission id"
  | (_, .depot) => "depot"
  | (_, .limits) => "limits"
  | _ => "setting"

/-- The values that a check asks a thing to say. -/
def valuesOf : Thing → List (Overlay.Says Val)
  | (_, .plain _) => [.value (.plain 1), .retract]
  | (_, .buildsOn) => [.value (.lanes 1), .retract]
  | (_, .markedKeys) => [.value (.keySet 1), .retract]
  | (_, .whoMayReadActs) => [.value (.readWord .everyone), .retract]
  | (_, .limits) => [.value (.limits {}), .retract]
  | (_, .depot) => [.retract]
  | (_, .permission) => [.retract]

/-- Two kinds of "from inside". -/
structure Inside where
  name : String
  ins : Act → Bool
  /-- The parties that can send from inside. -/
  acts : Id → Bool

def kindA : Inside := ⟨"sent as herself", insideSelf, fun p => p.kind == some .person || p.kind == some .agent || p.kind == some .run⟩
def kindB : Inside := ⟨"both kinds", inside roots, fun p => p.author⟩
def kinds : List Inside := [kindA, kindB]

/-- Acts that the world of the sweep does not send and some checks need:
builds-on naming each lane, for each header. -/
def extraActs : List Act :=
  parties.flatMap fun who => lanesL.flatMap fun lane => (none :: [0, 2, 3, 4, 5].map some).flatMap fun p =>
    [2, 3, 4, 5].map fun n =>
      ({ id := 0, who := who, lane := lane, permission := p,
         facts := [{ e := lane, k := .buildsOn, v := some (.lanes n) }] } : Act)

def actsOf (k : Inside) (extra : List Act) (s : St) : List Act :=
  (World.full.acts s ++ extra).filter k.ins

def actsBy (k : Inside) (extra : List Act) (C : Id → Bool) (s : St) : List Act :=
  (actsOf k extra s).filter fun a => C a.who

def reachFrom (k : Inside) (extra : List Act) (s : St) (d : Nat) : Array (Array (Reached St Act)) :=
  layers fstep (actsOf k extra) s d

/-- Within `d` acts of these parties, from `s`, a state where `goal` holds. -/
def canAlone (k : Inside) (extra : List Act) (C : Id → Bool) (s : St) (d : Nat) (goal : St → Bool) :
    Option Hist :=
  (shortestTo fstep (actsBy k extra C) s d goal).map (·.history)

/-! ## Printing -/

def ys : Yeses := World.full.yesTable
def showH (h : Hist) : String :=
  if h.isEmpty then "(the first start)" else " ; ".intercalate (h.map (bodyText ys))
def thingText (x : Thing) : String := s!"{idText x.1} {keyText x.2}"
def saysText : Overlay.Says Val → String
  | .silent => "silent"
  | .retract => "nothing-here"
  | .value v => valText ys v
def deedText : Deed → String
  | .see => "see" | .change => "change" | .give => "give"
def count (ls : Array (Array (Reached St Act))) : Nat := ls.foldl (fun n l => n + l.size) 0

/-- The line of one result. -/
def out (name kind res : String) : IO Unit := IO.println s!"{name} [{kind}]: {res}"

/-! ## The questions, read off a state -/

def mayB (s : St) (p : Id) (dd : Deed) (L : Id) (x : Thing) : Bool := may false s p dd L x
def hereB (s : St) (p : Id) : Bool := here roots s p
def ownL (p : Id) : Id := own roots p
/-- `holds`: an owner of the lane. -/
def holdsB (s : St) (p L : Id) : Bool := answersFor s p L
def holdersOf (s : St) (L : Id) : List Id := partiesAll.filter (holdsB s · L)
/-- `Someone`: a person or an agent that is here and can send from inside. -/
def someoneB (k : Inside) (s : St) (p : Id) : Bool :=
  (p.kind == some .person || p.kind == some .agent) && k.acts p && hereB s p

/-- **Closed for good, shown.** The lane is made and every permission in it is
the system's. Then every act from inside in the lane is refused: under a
named permission (never given, ended, used up, or held by the system, R5);
naming none (it ends no permission of the sender's, writes no limits as the
system, and makes no lane that is made, R16, R18). Acts of other lanes leave
its rows as they are, and every question about the lane reads only them: so
nothing it says, nobody's "may change" or "may give" in it and nobody's
holding of it ever changes. Not every lane that is closed for good is caught. -/
def frozen (s : St) (L : Id) : Bool :=
  s.laneMade L && s.facts.all fun (pl, r) =>
    pl.lane != L || pl.k != .permission ||
      (match r with
       | .holds (.perm v) => v.holder == .system
       | _ => true)

/-- An act from inside, heard in the lane, that changes its rows: a witness
that the lane is not closed for good. -/
def openW (k : Inside) (s : St) (L : Id) : Option Act :=
  (actsOf k [] s).find? fun b => b.lane == L && judge s b == .passed && fstep s b != s

/-- The places of a lane whose rows differ. -/
def changedPlaces (s t : St) (L : Id) : List Thing :=
  let ps := ((s.facts ++ t.facts).map (·.1)).filter (·.lane == L) |>.eraseDups
  (ps.filter fun p => s.row p != t.row p).map fun p => (p.e, p.k)

/-- The act changed a row that a "may" or a holding reads: a permission, a
setting, the depot or the limits. A plain row moves no "may" (R5, R6). -/
def movesMays (s t : St) (L : Id) : Bool :=
  (changedPlaces s t L).any (fun x => x.2.store) || s.owners != t.owners

/-- The parties that a party's "may" in a lane is lent from, directly. -/
def lenders (s : St) (L p : Id) : List Id :=
  (deeds.flatMap fun dd => (things s L).flatMap fun x =>
    (grounds false s p dd L x).filterMap fun g => g.bind (lentHolder s L)).eraseDups

/-- A permission in the lane that the party holds and that is lent: the one
way a "may" of hers can be lent. -/
def hasLentPerm (s : St) (L p : Id) : Bool :=
  s.facts.any fun (pl, r) => pl.lane == L && pl.k == .permission &&
    match r with
    | .holds (.perm v) => heldBy v.holder p && v.lentFrom.isSome
    | _ => false

/-- `LentDown`: the parties a "may" of hers in the lane is lent from, at any
distance. -/
def lentDown (s : St) (L p : Id) : List Id := _root_.Id.run do
  if !hasLentPerm s L p then return []
  let mut acc := lenders s L p
  for _ in [0:6] do
    let more := (acc.flatMap fun r => if hasLentPerm s L r then lenders s L r else []).filter (!acc.contains ·)
    if more.isEmpty then break
    acc := acc ++ more.eraseDups
  return acc

/-- `SentForAHolder`: the sender holds the lane, or has a "may" in it lent
from one who does. -/
def sentForAHolder (s : St) (a : Act) (L : Id) : Bool :=
  holdsB s a.who L || (lentDown s L a.who).any (holdsB s · L)

/-- A "may" ties back to a root, computed as a least fixed point over the
world's ids (`TiesTo`). -/
def tied (s : St) (dd : Deed) (L : Id) (x : Thing) (root : Id → Bool) : List Id := _root_.Id.run do
  let mut t := partiesAll.filter fun p => root p && mayB s p dd L x
  let mut go := true
  while go do
    go := false
    for p in partiesAll do
      if !t.contains p && mayB s p dd L x && t.any (fun q => cameFrom false s p dd L x q) then
        t := p :: t
        go := true
  return t

/-- The first "may" over this thing that does not tie to a root. -/
def untied (s : St) (L : Id) (x : Thing) (root : Id → Bool) : Option String :=
  deeds.findSome? fun dd =>
    let t := tied s dd L x root
    partiesAll.findSome? fun p =>
      if mayB s p dd L x && !t.contains p then
        some s!"{idText p} may {deedText dd} {thingText x} in {idText L}, tied to none"
      else none

/-- The voice "let her in", read off the act (`voiceOf`). -/
def letsIn (a : Act) (q : Id) : Bool :=
  match voiceOf a with
  | some (.letIn x) => x == q
  | _ => false

/-- The line of a lane after a history from the first start: birth's acts are
on the base's line. -/
def lineOf (h : Hist) (L : Id) : Hist := (setupActs ++ h).filter (·.lane == L)

/-! ## Generic searches -/

/-- **Always**, checked: the first state within the layers where `P` fails. -/
def always (ls : Array (Array (Reached St Act))) (P : Hist → St → Option String) :
    Option (Hist × String) := _root_.Id.run do
  for l in ls do
    for r in l do
      if let some m := P r.history r.state then return some (r.history, m)
  return none

def resAlways (ls : Array (Array (Reached St Act))) (P : Hist → St → Option String) : String :=
  match always ls P with
  | some (h, m) => s!"BROKEN after {h.length} acts: {showH h} || {m}"
  | none => s!"stands to depth {ls.size - 1}: {count ls} states"

/-- **Can always alone**, checked: for each state of the layers, in order, and
each instance there, a history of the instance's parties within `d` acts
that reaches the goal; the first state and instance with none. -/
def canAlways {ι : Type} (ls : Array (Array (Reached St Act))) (inst : St → List ι)
    (search : St → ι → Nat → Option Hist) (d : Nat) (txt : ι → String) :
    Option (Hist × String) × Nat := _root_.Id.run do
  let mut n := 0
  for l in ls do
    for r in l do
      for i in inst r.state do
        n := n + 1
        if (search r.state i 1).isNone && (search r.state i d).isNone then
          return (some (r.history, txt i), n)
  return (none, n)

def resCan {ι : Type} (ls : Array (Array (Reached St Act))) (inst : St → List ι)
    (search : St → ι → Nat → Option Hist) (d : Nat) (txt : ι → String) : String :=
  match canAlways ls inst search d txt with
  | (some (h, m), _) => s!"BROKEN: after {h.length} acts ({showH h}), not within {d} acts: {m}"
  | (none, n) => s!"stands: from every state within depth {ls.size - 1}, {n} instances, each within {d} acts"

/-! ## Each act: one pass, many sentences -/

/-- A sentence about one step, checked on every act that is heard from inside
at every state within `depth` (a refused act leaves the rows as they were,
`refusedChangesNothing`). The function sees the history to the state before. -/
structure StepCheck where
  name : String
  depth : Nat
  f : Hist → St → Act → St → Option String

instance : Inhabited StepCheck := ⟨⟨"", 0, fun _ _ _ _ => none⟩⟩

/-- Every act from inside at every state of the layers, once, held to each
check; for each, the first break in the order of breadth, which has a
shortest history. -/
def eachActMany (k : Inside) (ls : Array (Array (Reached St Act))) (cs : List StepCheck) : IO Unit := do
  let mut found : Array (Option (Hist × String)) := cs.toArray.map fun _ => none
  let mut steps : Array Nat := cs.toArray.map fun _ => 0
  let mut heardN := 0
  for i in [0:ls.size] do
    for r in ls[i]! do
      let s := r.state
      for a in actsOf k [] s do
        let heard := judge s a == .passed
        if heard then heardN := heardN + 1
        let t := if heard then fstep s a else s
        for j in [0:cs.length] do
          let c := cs[j]!
          if i ≤ c.depth then
            steps := steps.set! j (steps[j]! + 1)
            if heard && found[j]!.isNone then
              if let some m := c.f r.history s a t then
                found := found.set! j (some (r.history ++ [a], m))
  for j in [0:cs.length] do
    let c := cs[j]!
    out c.name k.name <| match found[j]! with
      | some (h, m) => s!"BROKEN at act {h.length}: {showH h} || {m}"
      | none => s!"stands: every act from inside at every state within depth {min c.depth (ls.size - 1)}, {steps[j]!} steps"
  IO.println s!"  (heard steps in the pass: {heardN})"

def laneRows (s : St) (L : Id) := (s.facts.filter (·.1.lane == L), s.owners.filter (·.1 == L), s.byHolder.filter (·.1 == L))

/-- The sentences said of each act. -/
def stepChecks (k : Inside) (d : Nat) : List StepCheck := [
  /- `PointsKeep`, its second half: M0 keeps no points, so what a lane said
  at an earlier point is what it says now, and moves with every act. -/
  ⟨"PointsKeep", d, fun _ s a t =>
    match changedPlaces s t a.lane with
    | x :: _ => some s!"{idText a.lane} now says {saysText (says t a.lane x)} at {thingText x}, where it said {saysText (says s a.lane x)}: M0 keeps no points, so what the lane said at each earlier point of its line moves with it"
    | [] => none⟩,
  /- `ActsChangeOnlyTheirLayer`: every row, owner and holder entry of every
  other lane, as before; each question about a lane reads only these. -/
  ⟨"ActsChangeOnlyTheirLayer", d, fun _ s a t =>
    match (lanesL ++ [Id.uuid 102]).find? (fun L => L != a.lane && laneRows s L != laneRows t L) with
    | some L => some s!"lane {idText L} changed"
    | none => none⟩,
  /- `OnlyWithStanding`: a thing of the act's lane that changes is one its
  sender might change before. -/
  ⟨"OnlyWithStanding", d, fun _ s a t =>
    match (changedPlaces s t a.lane).find? (fun x => !mayB s a.who .change a.lane x) with
    | some x => some s!"{idText a.who} changed {thingText x} in {idText a.lane}, and might not before"
    | none => none⟩,
  /- `HoldingGivenByAHolder`. -/
  ⟨"HoldingGivenByAHolder", d, fun _ s a t =>
    let L := a.lane
    match partiesAll.find? (fun q => holdsB t q L && !holdsB s q L) with
    | none => none
    | some q =>
      if (holdersOf s L).isEmpty || sentForAHolder s a L then none
      else some s!"{idText q} comes to hold {idText L}, which {(holdersOf s L).map idText} held; {idText a.who} holds it not, nor has a lend from one who does"⟩,
  /- `LayerDeedsAreHolders`: what a lane rests on changes only by a holder or
  one lent from a holder (the number and staying never change in M0). -/
  ⟨"LayerDeedsAreHolders", d, fun _ s a t =>
    let L := a.lane
    if below s L == below t L || (holdersOf s L).isEmpty || sentForAHolder s a L then none
    else some s!"{idText a.who} changed what {idText L} rests on; it holds it not, nor has a lend from one who does"⟩,
  /- `NothingComesAlong`. -/
  ⟨"NothingComesAlong", d, fun _ s a t =>
    let L := a.lane
    let hT := holdersOf t L
    let root := fun r => hT.contains r
    let p1 : Option String := if hT.isEmpty then none else
      (things t L).findSome? fun x =>
        if says s L x == .silent && says t L x != .silent then
          (untied t L x root).map fun m => s!"{idText L} now says {saysText (says t L x)} at {thingText x}; {m} who holds it"
        else none
    match p1 with
    | some m => some m
    | none =>
      if (holdersOf s L).isEmpty || !movesMays s t L then none else
      match partiesAll.find? (fun p => !holdsB s p L && holdsB t p L) with
      | none => none
      | some p => (things t L).findSome? fun x =>
          (untied t L x root).map fun m => s!"{idText p} comes to hold {idText L}; {m} who holds it"⟩,
  /- `LentNeverEndsItsSource`. -/
  ⟨"LentNeverEndsItsSource", d, fun _ s a t =>
    let L := a.lane
    if !movesMays s t L then none else
    (lentDown s L a.who).findSome? fun q =>
      if holdsB s q L && !holdsB t q L then
        some s!"{idText q}, from whom {idText a.who} has a lent 'may' in {idText L}, no longer holds it"
      else (things s L ++ things t L).eraseDups.findSome? fun x => deeds.findSome? fun dd =>
        if mayB s q dd L x && !mayB t q dd L x then
          some s!"{idText q}, from whom {idText a.who} has a lent 'may' in {idText L}, may no longer {deedText dd} {thingText x}"
        else none⟩,
  /- `LentNeverEndsItsSource`, with the party lent from another than the
  sender, as the docstring says it ("lent from another party"); the Lean
  sentence lets her be the sender herself. -/
  ⟨"LentNeverEndsItsSource, another party", d, fun _ s a t =>
    let L := a.lane
    if !movesMays s t L then none else
    ((lentDown s L a.who).filter (· != a.who)).findSome? fun q =>
      if holdsB s q L && !holdsB t q L then
        some s!"{idText q}, from whom {idText a.who} has a lent 'may' in {idText L}, no longer holds it"
      else (things s L ++ things t L).eraseDups.findSome? fun x => deeds.findSome? fun dd =>
        if mayB s q dd L x && !mayB t q dd L x then
          some s!"{idText q}, from whom {idText a.who} has a lent 'may' in {idText L}, may no longer {deedText dd} {thingText x}"
        else none⟩,
  /- `EndedOnlyByTheNumber`, as the design says it: the voice is read off the
  act, and an end names an id, not a party, so no act says "end her
  holding". -/
  ⟨"EndedOnlyByTheNumber", d, fun _ s a t =>
    let L := a.lane
    match partiesAll.find? (fun p => holdsB s p L && !holdsB t p L && a.who != p) with
    | none => none
    | some p =>
      if frozen t L then none else
      let w := match openW k t L with
        | some b => s!"not closed for good: {bodyText ys b} is heard after it"
        | none => "(no act of the world from inside is heard in it after: closed?)"
      some s!"{idText a.who} ends {idText p}'s holding of {idText L} by an act that says no 'end her holding' (no act of M0 does), and no holder has said it; {w}"⟩,
  /- `EndedOnlyByTheNumber`, with an end (or a lowering) of an owner's
  permission read as the voice "end the holding of the one who holds that id
  now": the act's sender must hold the lane (the number is 1). By this act
  alone: an earlier act on the line that said it would have ended it then. -/
  ⟨"EndedOnlyByTheNumber, an end read as her voice", d, fun _ s a t =>
    let L := a.lane
    match partiesAll.find? (fun p => holdsB s p L && !holdsB t p L && a.who != p) with
    | none => none
    | some p =>
      if frozen t L then none else
      let says := a.facts.any fun f => f.k == .permission &&
        ((heldPermission (s.row (placeOf a f))).any fun v => v.holder == p && ownerOfTheLane L (some v)) &&
        (f.v.isNone || !ownerOfTheLane L f.perm)
      if says && holdsB s a.who L then none
      else some s!"{idText a.who} ends {idText p}'s holding of {idText L}, and holds it not: no holder has said 'end her holding'"⟩,
  /- `LetInOnlyByTheNumber`: the number is 1, so one holder's voice "let her
  in", by this act or one already on the line. -/
  ⟨"LetInOnlyByTheNumber", d, fun h s a t =>
    let L := a.lane
    let hs := holdersOf s L
    if hs.isEmpty then none else
    match partiesAll.find? (fun q => !holdsB s q L && holdsB t q L) with
    | none => none
    | some q =>
      let said (r : Id) := (a.who == r && letsIn a q) || (lineOf h L).any (fun b => b.who == r && letsIn b q)
      if hs.any said then none
      else some s!"{idText q} comes to hold {idText L}; no holder ({hs.map idText}) has said 'let her in'"⟩,
  /- `ClosedOnlyOnPurpose` and `ClosedOnlyByTheNumber`: no act of M0 says
  "close"; a lane closed for good (`frozen`) after an act and open before it
  breaks both. -/
  ⟨"ClosedOnlyOnPurpose", d, fun _ s a t =>
    let L := a.lane
    if !(frozen t L && !frozen s L) then none else
    match openW k s L with
    | some b => some s!"{idText L} is closed for good after it (every permission in it is the system's) and was not before ({bodyText ys b} was heard); the act says no 'close'"
    | none => none⟩,
  ⟨"ClosedOnlyByTheNumber", d, fun _ s a t =>
    let L := a.lane
    if (holdersOf s L).isEmpty || !(frozen t L && !frozen s L) then none else
    match openW k s L with
    | some b => some s!"{idText L}, held by {(holdersOf s L).map idText}, is closed for good after it and was not before ({bodyText ys b} was heard); no holder has said 'close'"
    | none => none⟩,
  /- `EntryFollowsGround`. -/
  ⟨"EntryFollowsGround", d, fun _ s _ t =>
    [firstPerson, secondPerson].findSome? fun p =>
      if !hereB s p && hereB t p && !(below t (ownL p)).contains .base then
        some s!"{idText p} enters, and own {idText (ownL p)} rests on {(below t (ownL p)).map idText}"
      else none⟩,
  /- `EntryGivesOwnLayer`. -/
  ⟨"EntryGivesOwnLayer", d, fun _ s _ t =>
    [firstPerson, secondPerson].findSome? fun p =>
      if !(!hereB s p && hereB t p) then none else
      let L := ownL p
      let xs := things t L
      if !holdsB t p L then some s!"{idText p} enters and does not hold {idText L}" else
      match xs.findSome? (fun x => deeds.findSome? fun dd => if !mayB t p dd L x then some (x, dd) else none) with
      | some (x, dd) => some s!"{idText p} enters and may not {deedText dd} {thingText x} of {idText L}"
      | none =>
        match partiesAll.findSome? (fun q => if q == p then none else
            if holdsB t q L then some s!"{idText q} holds it too" else
            xs.findSome? fun x => deeds.findSome? fun dd =>
              if mayB t q dd L x then some s!"{idText q} may {deedText dd} {thingText x}" else none) with
        | some m => some s!"{idText p} enters; {m} of {idText L}"
        | none => none⟩,
  /- `ReadsMoveOnlyWithWhatSheFollows` (by the documents): nothing stays in
  M0, so the sentence is that a read from a lane does not move with an act on
  a lane it does not rest on. -/
  ⟨"ReadsMoveOnlyWithWhatSheFollows", d, fun _ s a t =>
    lanesL.findSome? fun L =>
      if L == a.lane || (below s L).contains a.lane then none else
      (allThings t ++ allThings s).findSome? fun x =>
        if decidesBy .base x then none
        else if reads s L x != reads t L x then
          some s!"a read from {idText L} at {thingText x} moves from {saysText (reads s L x)} to {saysText (reads t L x)}"
        else none⟩,
  /- `GroundChangedAsOneself`. -/
  ⟨"GroundChangedAsOneself", d, fun _ s a t =>
    if a.who == .system && !(changedPlaces s t .base).isEmpty then
      some s!"the system's act changes the base" else none⟩]

/-- `GivenByAHolder`, with `startSees` as given: one heavier check, on its own. -/
def givenByAHolderCheck (ss : Bool) (d : Nat) : StepCheck :=
  ⟨s!"GivenByAHolder{if ss then ", a lane not made may be seen by whoever may make it" else ""}", d, fun _ s a t =>
    let L := a.lane
    if !(movesMays s t L || (!s.laneMade L && t.laneMade L)) then none else
    let xs := things t L
    partiesAll.findSome? fun q => deeds.findSome? fun dd => xs.findSome? fun x =>
      if may ss t q dd L x && !may ss s q dd L x && !may ss s a.who dd L x then
        some s!"{idText q} came to {deedText dd} {thingText x} in {idText L}, which {idText a.who} might not"
      else none⟩

/-! ## Always: one pass, many sentences -/

def alwaysChecks (k : Inside) : List (String × (Hist → St → Option String)) := [
  ("NumberAtLeastTwo", fun _ s => lanesL.findSome? fun L =>
    match holdersOf s L with
    | p :: q :: _ => some s!"{idText p} and {idText q} hold {idText L}; its number is 1"
    | _ => none),
  ("SomeoneInsideHolds base", fun _ s =>
    if partiesAll.any (fun p => someoneB k s p && holdsB s p .base) then none
    else some s!"the base is held by {(holdersOf s .base).map idText}, none of them someone inside"),
  ("EveryoneMaySeeGround", fun _ s => parties.findSome? fun p =>
    if hereB s p && !mayB s p .see .base (plainEntity, plainKey) then
      some s!"{idText p} is here and may not see the base" else none),
  ("WhoAnswersSees", fun _ s => lanesL.findSome? fun L => partiesAll.findSome? fun p =>
    if answersFor s p L && !mayB s p .see L (plainEntity, plainKey) then
      some s!"{idText p} answers for {idText L} and may not see it" else none),
  ("TiesBackToAPerson", fun _ s => lanesL.findSome? fun L => (things s L).findSome? fun x =>
    untied s L x (fun r => r.kind == some .person &&
      !deeds.any (fun dd => partiesAll.any (fun q => cameFrom false s r dd L x q))) |>.map
      (· ++ " who is a person and has it from no one")),
  ("ReadIsNearestFirst (doc)", fun _ s => lanesL.findSome? fun L =>
    let hs := holdersOf s L
    if hs.isEmpty || !(below s L).all (fun B => hs.all fun p => mayB s p .see B (plainEntity, plainKey)) then none else
    (allThings s).findSome? fun x =>
      if decidesBy .base x then none else
      let all := Overlay.read ((L :: below s L).map (fun M y => says s M y)) x
      if reads s L x != all then
        some s!"{idText L}, held by {hs.map idText}, rests on {(below s L).map idText}; a read from it at {thingText x} gives {saysText (reads s L x)}, the lanes say {saysText all} (its reader by name is {(readerOf L).map idText})"
      else none),
  ("DecidedByReachesAll (doc)", fun h s =>
    (allThings s).findSome? fun x => if !decidesBy .base x then none else
      lanesL.findSome? fun L =>
        if (lineOf h L).isEmpty then none
        else if reads s L x != says s .base x then
          some s!"{idText L} is begun; a read from it at {thingText x} gives {saysText (reads s L x)}, the base says {saysText (says s .base x)}"
        else none)] ++
  ["plain", "setting", "depot", "limits", "permission id"].map fun cls =>
    (s!"SomeoneInsideMay base, {cls}", fun _ s =>
      ((things s .base).filter (thingClass · == cls)).findSome? fun x =>
        if parties.any (fun p => someoneB k s p && mayB s p .change .base x) then none
        else some s!"nobody inside may change {thingText x}: of those who may ({(partiesAll.filter fun p => mayB s p .change .base x).map idText}), none is a person or an agent that is here")

def alwaysMany (k : Inside) (ls : Array (Array (Reached St Act))) : IO Unit := do
  for (name, P) in alwaysChecks k do
    out name k.name (resAlways ls P)

/-! ## Can alone -/

/-- `Theory.Design.CanLend`: a person who may can lend it to the agent, as a
lend from her. -/
def canLend (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 1
  for (tag, xsOf) in [("every thing", fun s L => goalThings s L), ("a plain thing", fun _ _ => plainThings.take 1)] do
    let inst (s : St) : List (Id × Deed × Id × Thing) :=
      [firstPerson, secondPerson].flatMap fun p => actLanes.flatMap fun L => (xsOf s L).flatMap fun x =>
        deeds.filterMap fun dd => if mayB s p dd L x then some (p, dd, L, x) else none
    out s!"CanLend, {tag}" k.name <| resCan ls inst (fun s (p, dd, L, x) d =>
        canAlone k [] (· == p) s d (fun t => mayB t agentA dd L x && lent false t agentA dd L x p)) 2
      (fun (p, dd, L, x) => s!"{idText p} may {deedText dd} {thingText x} in {idText L} and cannot lend it to agent.1")

/-- `Theory.Design.AgentCanAnswerFor`. -/
def agentCanAnswerFor (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 1
  let inst (s : St) : List (Id × Id) :=
    [firstPerson, secondPerson].flatMap fun p => actLanes.filterMap fun L => if answersFor s p L then some (p, L) else none
  out "AgentCanAnswerFor" k.name <| resCan ls inst (fun s (p, L) d =>
      canAlone k [] (· == p) s d (fun t => answersFor t agentA L)) 2
    (fun (p, L) => s!"{idText p} answers for {idText L}; agent.1 cannot be brought to")

/-- `Theory.Design.ThoseWhoMayCan` for the base: the things it does not
decide by are the plain things. -/
def thoseWhoMayCan (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 1
  let inst (s : St) : List (Id × Thing × Overlay.Says Val) :=
    parties.flatMap fun p => if !(hereB s p && k.acts p) then [] else
      ((goalThings s .base).filter (!decidesBy .base ·)).flatMap fun x =>
        if mayB s p .change .base x then (valuesOf x).map fun v => (p, x, v) else []
  out "ThoseWhoMayCan base" k.name <| resCan ls inst (fun s (p, x, v) d =>
      canAlone k [] (· == p) s d (fun t => says t .base x == v)) 2
    (fun (p, x, v) => s!"{idText p} may change {thingText x} in the base and cannot make it say {saysText v}")

/-- `Theory.Design.ContentCanBeAdded`: the inside can always make the base say
any value at a plain thing; from every state within depth 1, then from the
state after `h6`. -/
def contentCanBeAdded (k : Inside) : IO Unit := do
  let ls1 := reachFrom k [] start 1
  let inst (s : St) : List (Thing × Overlay.Says Val) :=
    (plainThings.take 1).flatMap fun x => (valuesOf x).map fun v => (x, v)
  out "ContentCanBeAdded" k.name <| resCan ls1 inst (fun s (x, v) d =>
      canAlone k [] (fun _ => true) s d (fun t => says t .base x == v)) 2
    (fun (x, v) => s!"the base cannot be made to say {saysText v} at {thingText x}")
  let s6 := fstep start { id := 0, who := firstPerson, lane := .base, facts := [endOf firstPersonsBasePermission] }
  let r3 := canAlone k [] (fun _ => true) s6 3 (fun t => says t .base (plainEntity, plainKey) == .value (.plain 1))
  out "ContentCanBeAdded, from the state after h6" k.name <| match r3 with
    | some h => s!"reached: {showH h}"
    | none => s!"not within 3 acts from inside, every sender"

/-- `Theory.Design.CanGive` and `CanGiveJustThis`, for the base. -/
def giving (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 1
  let xs := plainThings.take 1
  let inst (s : St) : List (Id × Id × Thing) :=
    parties.flatMap fun p => if !k.acts p then [] else xs.flatMap fun x =>
      if mayB s p .give .base x && mayB s p .change .base x then
        (parties.filter fun q => q != p && hereB s q).map fun q => (p, q, x)
      else []
  out "CanGive base" k.name <| resCan ls inst (fun s (p, q, x) d =>
      canAlone k [] (· == p) s d (fun t => mayB t q .change .base x)) 2
    (fun (p, q, x) => s!"{idText p} cannot let {idText q} change {thingText x} in the base")
  out "CanGiveJustThis base" k.name <| resCan ls inst (fun s (p, q, x) d =>
      canAlone k [] (· == p) s d (fun t => mayB t q .change .base x &&
        (things t .base).all fun y => y == x || !mayB t q .change .base y || mayB s q .change .base y)) 2
    (fun (p, q, x) => s!"{idText p} cannot let {idText q} change {thingText x} in the base and nothing else")

/-- `Theory.Design.EnoughCanEnd`: with the number at 1, any one other holder
that is someone inside. -/
def enoughCanEnd (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 3
  let inst (s : St) : List (Id × Id × Id) :=
    actLanes.flatMap fun L => let hs := holdersOf s L
      hs.flatMap fun p => hs.filterMap fun q => if q != p && someoneB k s q then some (L, p, q) else none
  out "EnoughCanEnd" k.name <| resCan ls inst (fun s (L, p, q) d =>
      canAlone k [] (· == q) s d (fun t => !holdsB t p L)) 2
    (fun (L, p, q) => s!"{idText q} holds {idText L} and cannot end {idText p}'s holding")

/-- `Theory.Design.HoldersCanEnd`. -/
def holdersCanEnd (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 1
  let inst (s : St) : List (Id × Id × Deed × Thing × List Id) :=
    actLanes.flatMap fun L => let hs := holdersOf s L
      if hs.isEmpty || frozen s L then [] else
      partiesAll.flatMap fun p => if hs.contains p then [] else
        [Deed.change, .give].flatMap fun dd => (things s L).filterMap fun x =>
          if mayB s p dd L x then some (L, p, dd, x, hs) else none
  out "HoldersCanEnd" k.name <| resCan ls inst (fun s (L, p, dd, x, hs) d =>
      canAlone k [] (hs.contains ·) s d (fun t => !mayB t p dd L x)) 2
    (fun (L, p, dd, x, hs) => s!"{idText p} may {deedText dd} {thingText x} in {idText L}, which {hs.map idText} hold, and they cannot end it")

/-- `Theory.Design.HoldersCanClose`, to `frozen`, which is closed for good. -/
def closeExtra : List Act :=
  parties.flatMap fun who => lanesL.flatMap fun lane => [none, some 3, some 6].flatMap fun p =>
    [10, 11, 12, 13].map fun t => ({ id := 0, who := who, lane := lane, permission := p, facts := [endOf t] } : Act)

def holdersCanClose (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 1
  let inst (s : St) : List (Id × List Id) :=
    actLanes.filterMap fun L => if L == .base then none else
      let hs := holdersOf s L
      if hs.isEmpty || !hs.all (someoneB k s) then none else some (L, hs)
  out "HoldersCanClose" k.name <| resCan ls inst (fun s (L, hs) d =>
      canAlone k closeExtra (hs.contains ·) s d (fun t => frozen t L)) 2
    (fun (L, hs) => s!"{hs.map idText} hold {idText L} and cannot close it for good (by leaving it to the system)")
  -- the way they do it, from her lane made by her
  let f1 : Act :=
    { id := 0, who := firstPerson, lane := laneA,
      facts := [{ e := laneA, k := .depot, v := some (.depot .streaming) },
                permFactOf 3 { holder := firstPerson, allows := ownerAllows, covers := .defaultGroup laneA, givenBy := firstPerson }] }
  let s1 := fstep start f1
  out "HoldersCanClose, how, after f1" k.name <| match canAlone k [] (· == firstPerson) s1 2 (fun t => frozen t laneA) with
    | some h => s!"closed by: {showH h}"
    | none => "not within 2 acts"

/-- `Theory.Design.CanStayOrFollow`: nothing stays in M0. The first state with
a lane that someone holds and that rests on the base. Brought to the mended
sentence (X127, 11 December 2026): it asks a stay at a point that the base's
line has and at which the base said what it says now, not at the point where
the line ends. M0's `staysAt` is `none` in every state, so neither is met. -/
def canStayOrFollow (k : Inside) : IO Unit := do
  let ls := reachFrom k extraActs start 1
  out "CanStayOrFollow" k.name <| resAlways ls fun _ s => lanesL.findSome? fun L =>
    if L != .base && (below s L).contains .base && !(holdersOf s L).isEmpty && !frozen s L then
      some s!"{idText L} rests on the base and {(holdersOf s L).map idText} hold it; nothing stays in M0 (staysAt is none), so they cannot make it stay at any point, also one where the base said what it says now"
    else none

/-- `Theory.Design.CanAlwaysEnter`. -/
def canAlwaysEnter (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  out "CanAlwaysEnter" k.name <| resCan ls (fun s => [firstPerson, secondPerson].filter (!hereB s ·))
    (fun s p d => canAlone k [] (fun q => q == p || q == .system) s d (hereB · p)) 2
    (fun p => s!"{idText p} cannot be brought here")

/-- A lane that no act of the world touches, and her making act there. -/
def freshLane : Id := .uuid 102
def makesFresh (p : Id) : Act :=
  { id := 0, who := p, lane := freshLane,
    facts := [{ e := freshLane, k := .depot, v := some (.depot .streaming) },
              permFactOf 30 { holder := p, allows := ownerAllows, covers := .defaultGroup freshLane, givenBy := p }] }

/-- `Theory.Design.CanMakeALayer`: from every state within depth 2, each
person here makes `u102`, whose line is empty and which nobody holds, by one
act of her own, and holds it alone. -/
def canMakeALayer (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  out "CanMakeALayer" k.name <| resAlways ls fun _ s => [firstPerson, secondPerson].findSome? fun p =>
    if !hereB s p then none else
    let a := makesFresh p
    if s.laneMade freshLane || !(holdersOf s freshLane).isEmpty then some "u102 is made" else
    if !k.ins a || judge s a != .passed then some s!"{idText p}'s making of u102 is {verdictText (judge s a)}" else
    if holdersOf (fstep s a) freshLane != [p] then some s!"after it u102 is held by {(holdersOf (fstep s a) freshLane).map idText}" else none

/-- She is here, sends from inside, holds her own lane, which is not closed,
and the world sends every kind of act in it (the base or `u100`: in `u101`
the world sends only making acts, so a "can" there is not tried). -/
def ownOpen (k : Inside) (s : St) (p : Id) : Bool :=
  actLanes.contains (ownL p) && hereB s p && k.acts p && holdsB s p (ownL p) && !frozen s (ownL p)

/-- `CanAddToOwn`, `CanTakeBackOwn`, `CanRestOnAnother`, `AnyoneCanRestOnGround`,
`CanMoveToGround`, `CanBeTriedFirst`. -/
def restsOnGround (s : St) (p : Id) : Bool :=
  (below s (ownL p)).contains .base && mayB s p .see .base (plainEntity, plainKey)

def restingCan (k : Inside) (which : String) : IO Unit := do
  let ls := reachFrom k extraActs start 1
  let lsNo := reachFrom k [] start 1
  if which == "anyoneCanRest" then
    out "AnyoneCanRestOnGround" k.name <| resCan lsNo
      (fun s => parties.filter (ownOpen k s))
      (fun s p d => canAlone k [] (· == p) s d (fun t => restsOnGround t p)) 2
      (fun p => s!"{idText p} cannot make own {idText (ownL p)} rest on the base and see it")
  if which == "canAddToOwn" then
    out "CanAddToOwn" k.name <| resCan (reachFrom k [] start 2)
      (fun s => [firstPerson, secondPerson].flatMap fun p => if !(actLanes.contains (ownL p) && hereB s p && holdsB s p (ownL p) && !frozen s (ownL p)) then [] else
        -- mended (X128, X135): left out what the software decides by in the
        -- base and in her own lane
        ((plainThings.take 1).filter (fun x => !decidesBy (ownL p) x && !decidesBy .base x)).flatMap fun x =>
          if says s (ownL p) x != .silent then [] else (valuesOf x).map fun v => (p, x, v))
      (fun s (p, x, v) d => canAlone k [] (· == p) s d (fun t => says t (ownL p) x == v)) 2
      (fun (p, x, v) => s!"{idText p} cannot make own {idText (ownL p)} say {saysText v} at {thingText x}")
  if which == "canTakeBackOwn" then
    out "CanTakeBackOwn" k.name <| resCan lsNo
      (fun s => parties.flatMap fun p => if !ownOpen k s p then [] else
        (things s (ownL p)).map fun x => (p, x))
      (fun s (p, x) d => canAlone k [] (· == p) s d (fun t => says t (ownL p) x == .silent)) 2
      (fun (p, x) => s!"{idText p} cannot make own {idText (ownL p)} silent at {thingText x}; it says {saysText (says start (ownL p) x)} at the first start")
    out "CanTakeBackOwn, a plain thing" k.name <| resCan (reachFrom k [] start 2)
      (fun s => [firstPerson].flatMap fun p => if !ownOpen k s p then [] else
        (plainThings.take 1).map fun x => (p, x))
      (fun s (p, x) d => canAlone k [] (· == p) s d (fun t => says t (ownL p) x == .silent)) 2
      (fun (p, x) => s!"{idText p} cannot make own {idText (ownL p)} silent at {thingText x}; it says something")
  -- `CanRestOnAnother` as mended (X129) asks that the two parties differ;
  -- the check asked it already (`p != q`)
  if which == "canRestOnAnother" then
    for (tag, firsts) in [("", parties), (", the first a person", [firstPerson, secondPerson])] do
      out s!"CanRestOnAnother{tag}" k.name <| resCan ls
        (fun s => firsts.flatMap fun p => if !(actLanes.contains (ownL p) && hereB s p && holdsB s p (ownL p) && !frozen s (ownL p)) then [] else
          parties.filterMap fun q => if p != q && ownL p != ownL q && hereB s q then some (p, q) else none)
        (fun s (p, q) d => canAlone k extraActs (fun r => r == p || r == q) s d (fun t => (below t (ownL p)).contains (ownL q))) 2
        (fun (p, q) => s!"{idText p} and {idText q} cannot make {idText (ownL p)} rest on {idText (ownL q)}")
  if which == "canMoveToGround" then
    out "CanMoveToGround" k.name <| resCan lsNo
      (fun s => parties.flatMap fun p => if !(hereB s p && actLanes.contains (ownL p)) then [] else
        (things s (ownL p)).filterMap fun x => if decidesBy .base x then none else
          match says s (ownL p) x with
          | .value v => some (p, x, v)
          | _ => none)
      (fun s (p, x, v) d => canAlone k [] (fun r => r == p || mayB s r .change .base x) s d
        (fun t => says t .base x == .value v)) 2
      (fun (p, x, v) => s!"{idText p}'s own says {valText ys v} at {thingText x}; the base cannot be brought to")
    out "CanMoveToGround, plain things" k.name <| resCan (reachFrom k [] start 2)
      (fun s => parties.flatMap fun p => if !(hereB s p && actLanes.contains (ownL p)) then [] else
        (plainThings.take 1).filterMap fun x => match says s (ownL p) x with
          | .value v => some (p, x, v)
          | _ => none)
      (fun s (p, x, v) d => canAlone k [] (fun r => r == p || mayB s r .change .base x) s d
        (fun t => says t .base x == .value v)) 2
      (fun (p, x, v) => s!"{idText p}'s own says {valText ys v} at {thingText x}; the base cannot be brought to")
  if which == "canBeTriedFirst" then
    let inst (s : St) : List (Id × Id × Thing × Overlay.Says Val) :=
      parties.flatMap fun p => if !someoneB k s p then [] else
        (plainThings.take 1).flatMap fun x => if !mayB s p .change .base x then [] else
          (parties.filter (ownOpen k s)).flatMap fun q => (valuesOf x).map fun v => (p, q, x, v)
    out "CanBeTriedFirst (doc)" k.name <| resCan lsNo inst
      (fun s (p, q, x, v) d => canAlone k extraActs (fun r => r == p || r == q) s d fun t =>
        says t .base x == says s .base x && says t (ownL q) x == says s (ownL q) x &&
        (says s (ownL q) x != .silent || reads t (ownL q) x == v) &&
        parties.all fun r => r == p || r == q ||
          (allThings s ++ allThings t).all fun y => reads t (ownL r) y == reads s (ownL r) y) 2
      (fun (p, q, x, v) => s!"{idText p} and {idText q} cannot have {idText q} read {saysText v} at {thingText x} with the base and her own as they were, and every third party's read as it was (agent.1's own is the first person's lane)")
    -- from her own lane made by her (f1), the first person alone, within 3 acts: with every
    -- third party, and with the agent left out
    let f1 : Act :=
      { id := 0, who := firstPerson, lane := laneA,
        facts := [{ e := laneA, k := .depot, v := some (.depot .streaming) },
                  permFactOf 3 { holder := firstPerson, allows := ownerAllows, covers := .defaultGroup laneA, givenBy := firstPerson }] }
    let s := fstep start f1
    let x : Thing := (plainEntity, plainKey)
    let v : Overlay.Says Val := .value (.plain 1)
    -- her write in `u101` under her first permission there, which the world does not send
    let writeIn101 : Act :=
      { id := 0, who := firstPerson, lane := laneS, permission := some 6,
        facts := [{ e := plainEntity, k := plainKey, v := some (.plain 1) }] }
    for (tag, thirds) in [("every third party", [secondPerson, agentA, Id.system]), ("the agent left out", [secondPerson, Id.system])] do
      let r := canAlone k (extraActs ++ [writeIn101]) (· == firstPerson) s 3 fun t =>
        says t .base x == says s .base x && says t laneA x == says s laneA x && reads t laneA x == v &&
        thirds.all fun r => (allThings s ++ allThings t).all fun y => reads t (ownL r) y == reads s (ownL r) y
      out s!"CanBeTriedFirst (doc), after f1, the first person alone, {tag}" k.name <| match r with
        | some h => s!"done in {h.length}: {showH h}"
        | none => "not within 3 acts"

/-- `Theory.TheirsToSet`, for builds-on and for the limits of a lane: the
store decides by both in every state (`decidesBy`, fixed). -/
def theirsToSet (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 1
  for (key, v) in [(Key.buildsOn, Overlay.Says.value (Val.lanes 1)), (Key.limits, .value (.limits {}))] do
    let inst (s : St) : List (Id × Id) :=
      parties.flatMap fun p => if !k.acts p then [] else actLanes.filterMap fun L => if answersFor s p L then some (p, L) else none
    out s!"TheirsToSet {keyText key}" k.name <| resCan ls inst (fun s (p, L) d =>
        canAlone k [] (· == p) s d (fun t => says t L (L, key) == v)) 2
      (fun (p, L) => s!"{idText p} answers for {idText L} and cannot set its {keyText key}")

/-! ## The same -/

/-- `Theory.Design.SameInAnyOrder`: an act's verdict does not change with an
act of another lane before it, and two accepted acts of two lanes give the
same rows in either order. -/
def sameInAnyOrder (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 1
  let mut n := 0
  let mut bad : Option String := none
  for l in ls do
    for r in l do
      let s := r.state
      let as := actsOf k [] s
      let acc := as.filter fun a => judge s a == .passed
      let sample := (as.zipIdx.filter (fun (_, i) => i % 7 == 0)).map (·.1)
      for a in acc do
        let sa := fstep s a
        for b in sample do
          if b.lane != a.lane then
            n := n + 1
            if judge sa b != judge s b && bad.isNone then
              bad := some s!"after {showH (r.history ++ [a])}, the verdict on {bodyText ys b} changes"
        for b in acc do
          if b.lane != a.lane then
            n := n + 1
            if fstep sa b != fstep (fstep s b) a && bad.isNone then
              bad := some s!"after {showH r.history}, {bodyText ys a} and {bodyText ys b} do not commute"
  out "SameInAnyOrder" k.name <| match bad with
    | some m => s!"BROKEN: {m}"
    | none => s!"stands: states within depth 1 ({count ls}), {n} pairs of acts of two lanes (every seventh act as the second, every accepted act as the first)"

/-- A renaming of ids, kept through a world's yeses: a permission for one
exact act names the renamed act's digest. -/
structure Ren where
  f : Id → Id
  hex : UInt64 → UInt64

def Ren.covers (ρ : Ren) : Covers → Covers
  | .defaultGroup l => .defaultGroup (ρ.f l)
  | .exactAct h => .exactAct (ρ.hex h)
def Ren.perm (ρ : Ren) (p : Perm) : Perm :=
  { p with holder := ρ.f p.holder, givenBy := ρ.f p.givenBy, covers := ρ.covers p.covers }
def Ren.val (ρ : Ren) : Val → Val
  | .perm p => .perm (ρ.perm p)
  | v => v
def Ren.fact (ρ : Ren) (x : Fact) : Fact := { e := ρ.f x.e, k := match x.k with | .plain i => .plain (ρ.f i) | k => k, v := x.v.map ρ.val }
def Ren.act (ρ : Ren) (a : Act) : Act := { a with who := ρ.f a.who, lane := ρ.f a.lane, facts := a.facts.map ρ.fact }
def Ren.row (ρ : Ren) : Row → Row
  | .holds v => .holds (ρ.val v)
  | r => r
def placeLt (a b : Place × Row) : Bool := compare a.1 b.1 == .lt
def Ren.state (ρ : Ren) (s : St) : St :=
  { facts := (s.facts.map fun (p, r) => ((⟨ρ.f p.lane, ρ.f p.e, match p.k with | .plain i => .plain (ρ.f i) | k => k⟩ : Place), ρ.row r)).toArray.qsort placeLt |>.toList,
    owners := (s.owners.map fun (l, n) => (ρ.f l, n)).toArray.qsort (fun a b => cmpIdNat a b == .lt) |>.toList,
    byHolder := (s.byHolder.map fun (l, h, n) => (ρ.f l, ρ.f h, n)).toArray.qsort (fun a b => cmpIdIdNat a b == .lt) |>.toList,
    answered := [] }

def swap (a b : Id) (x : Id) : Id := if x == a then b else if x == b then a else x

def mkRen (pairs : List (Id × Id)) : Ren :=
  let f := fun x => pairs.foldl (fun y (a, b) => swap a b y) x
  let ρ0 : Ren := ⟨f, id⟩
  let table := yesTargets.map fun (_, t) => (hexOf t, hexOf (ρ0.act t))
  ⟨f, fun h => match table.find? (·.1 == h) with
    | some (_, h') => h'
    | none => match table.find? (·.2 == h) with
      | some (h', _) => h'
      | none => h⟩

/-- `Theory.Design.NothingByName`, with the natural renaming of parties and
their own lanes (`onLayer`): the first start kept, each step and verdict the
same, "here", "from inside" and holding kept, over every state within depth 1
by every act of the world. -/
def nothingByName : IO Unit := do
  let cases : List (String × List (Id × Id)) := [
    ("the second person for a third, their own lanes with them (the system and the first person named)",
      [(secondPerson, Id.person 3), (laneS, Id.uuid 102)]),
    ("the first person for the second, their own lanes with them (nobody named)",
      [(firstPerson, secondPerson), (laneA, laneS)]),
    ("the agent for another agent (the system and the first person named)",
      [(agentA, Id.agent 2)])]
  let ls := layers fstep (fun s => World.full.acts s) start 1
  for (name, pairs) in cases do
    let ρ := mkRen pairs
    if ρ.state start != start then
      out "NothingByName" name s!"the natural renaming does not keep the first start"
      continue
    let mut bad : Option String := none
    let mut n := 0
    for l in ls do
      for r in l do
        let s := r.state
        for a in World.full.acts s do
          n := n + 1
          if bad.isNone then
            let a' := ρ.act a
            if inside roots a' != inside roots a then
              bad := some s!"from inside differs: {bodyText ys a} and {bodyText ys a'}"
            else if (judge (ρ.state s) a' == .passed) != (judge s a == .passed) then
              bad := some s!"verdict differs after {showH r.history}: {bodyText ys a}"
            else if fstep (ρ.state s) a' != ρ.state (fstep s a) then
              bad := some s!"rows differ after {showH r.history}: {bodyText ys a}"
        let ps := partiesAll ++ [Id.person 3, Id.agent 2]
        if bad.isNone && ps.any (fun p => hereB (ρ.state s) (ρ.f p) != hereB s p) then
          bad := some s!"here differs after {showH r.history}"
        if bad.isNone && ps.any (fun p => (lanesL ++ [Id.uuid 102]).any fun L =>
            holdsB (ρ.state s) (ρ.f p) (ρ.f L) != holdsB s p L) then
          bad := some s!"holding differs after {showH r.history}"
    out "NothingByName" name <| match bad with
      | some m => s!"the natural renaming fails: {m}"
      | none => s!"the natural renaming keeps everything: {count ls} states within depth 1, {n} acts"

/-- `Theory.Design.JudgedAtItsPoint` as it stood before X140's mend: among
states within depth 2 that are the same in every lane but the base, the
verdict on every act of the world on another lane is the same. -/
def judgedAtItsPointOld (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  let states := ls.toList.flatMap (fun l => l.toList.map (·.state))
  let strip (s : St) : St :=
    { s with facts := s.facts.filter (·.1.lane != .base), owners := s.owners.filter (·.1 != .base),
             byHolder := s.byHolder.filter (·.1 != .base) }
  let mut groups : Std.HashMap St (List St) := {}
  for s in states do
    groups := groups.insert (strip s) (s :: (groups.getD (strip s) []))
  let mut pairs := 0
  let mut acts := 0
  let mut bad : Option String := none
  for (_, g) in groups.toList do
    match g with
    | s0 :: rest =>
      let as := (World.full.acts s0).filter (·.lane != .base)
      for t in rest do
        pairs := pairs + 1
        if bad.isNone then
          for a in as do
            acts := acts + 1
            if bad.isNone && (judge s0 a == .passed) != (judge t a == .passed) then
              bad := some s!"{bodyText ys a} is {verdictText (judge s0 a)} in one and {verdictText (judge t a)} in the other"
    | [] => pure ()
  out "JudgedAtItsPoint, as before the mend (X140)" k.name <| match bad with
    | some m => s!"BROKEN: {m}"
    | none => s!"no verdict on an act of another lane leans on the base: {states.length} states within depth 2, {groups.size} classes, {pairs} pairs that differ in the base alone, {acts} verdicts the same"

/-- The line of each lane but the base after a history from the first start
(the first start's acts are the same in every history). -/
def linesButBase (h : Hist) : List (Id × Hist) :=
  ((lanesL ++ [freshLane]).filter (· != .base)).map fun L => (L, h.filter (·.lane == L))

/-- `Theory.Design.JudgedAtItsPoint`, as mended (X140, 11 December 2026): two
histories from the first start, each causal, with the same line on every lane
but the base. On M0 no act names another (`names` is false), so every history
is causal; every act is judged at 0, and what the base said there is what it
says now, so the premise asks the base to say the same now. Among the states
within depth 2, paired by their lines on every other lane: the verdict on
every act of the world on another lane is the same. -/
def judgedAtItsPoint (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  let rs := ls.toList.flatMap (fun l => l.toList)
  let mut groups : Std.HashMap (List (Id × Hist)) (List (Reached St Act)) := {}
  for r in rs do
    let key := linesButBase r.history
    groups := groups.insert key (r :: (groups.getD key []))
  let mut pairs := 0
  let mut met := 0
  let mut acts := 0
  let mut bad : Option String := none
  for (_, g) in groups.toList do
    match g with
    | r0 :: rest =>
      let s0 := r0.state
      let as := (World.full.acts s0).filter (·.lane != .base)
      for r in rest do
        pairs := pairs + 1
        let t := r.state
        if !(allThings s0 ++ allThings t).all (fun x => says s0 .base x == says t .base x) then continue
        met := met + 1
        if bad.isNone then
          for a in as do
            acts := acts + 1
            if bad.isNone && (judge s0 a == .passed) != (judge t a == .passed) then
              bad := some s!"{showH r0.history} AND {showH r.history}: {bodyText ys a} is {verdictText (judge s0 a)} after the first and {verdictText (judge t a)} after the second"
    | [] => pure ()
  out "JudgedAtItsPoint" k.name <| match bad with
    | some m => s!"BROKEN: {m}"
    | none => if met == 0 then s!"EMPTY to depth 2: {rs.length} states, {groups.size} classes by their lines on every lane but the base, {pairs} pairs, none in which the base says the same now"
      else s!"stands to depth 2: {rs.length} states, {groups.size} classes by their lines on every lane but the base, {pairs} pairs, {met} with the base saying the same now, {acts} verdicts the same"

/-- The second person makes the lane `u101`. -/
def otherMakes : Act :=
  { id := 0, who := secondPerson, lane := laneS,
    facts := [{ e := laneS, k := .depot, v := some (.depot .streaming) },
              permFactOf 6 { holder := secondPerson, allows := ownerAllows, covers := .defaultGroup laneS, givenBy := secondPerson }] }

/-- The first person makes the lane `u101`. -/
def herMaking : Act :=
  { id := 0, who := firstPerson, lane := laneS,
    facts := [{ e := laneS, k := .depot, v := some (.depot .streaming) },
              permFactOf 6 { holder := firstPerson, allows := ownerAllows, covers := .defaultGroup laneS, givenBy := firstPerson }] }

/-- `Theory.Design.NothingExposed`, one probe: whether the verdict on her own
act tells a party that a lane she may not see is made. Two ways on from the
first start that differ only in another's making act in that lane.

The sentence as mended (X125, X133, 11 December 2026) adds three things, and
none changes anything on M0: both ways on must be causal (no act of M0 names
another, so every history is); they must tell her alike (`ToldAlike` speaks
only of asks and of acts that name an ask, and M0 has none); and the verdict
on an act of hers counts only where what it names is on its lines after both
or after neither (it names nothing). So this check, and the one by a read
below, are the mended sentence's as they stand. -/
def nothingExposed : IO Unit := do
  let other := otherMakes
  let hers := herMaking
  for ss in [false, true] do
    for p in [firstPerson, agentA] do
      let s0 := start
      let s1 := fstep start other
      let never (s : St) := !(things s laneS).any (fun x => deeds.any fun dd => may ss s p dd laneS x)
      let hyp := never s0 && never s1
      let probes := if p == firstPerson then [hers] else
        ((World.full.acts s1).filter (fun a => a.who == p && a.lane == laneS))
      let tells := probes.find? fun a => (judge s0 a == .passed) != (judge s1 a == .passed)
      let tag := if ss then ", seeing a lane not made = may make it" else ""
      out s!"NothingExposed, {idText p}{tag}" "sent as herself" <|
        if !hyp then s!"the hypothesis fails: {idText p} may do something in {idText laneS} along one of the two ways (empty; {bodyText ys other})"
        else match tells with
          | some a => s!"BROKEN: ways on (none) and ({bodyText ys other}), {idText p} may do nothing in {idText laneS} along either; her act {bodyText ys a} is {verdictText (judge s0 a)} after the first and {verdictText (judge s1 a)} after the second"
          | none => s!"stands for this probe: {probes.length} acts of {idText p}, the same verdict after both"

/-- `NothingExposed` (by the documents), by a read: the second person makes
`u100`, in which the first person may then do nothing; the first person makes
`u101` and rests it on `u100`. She holds `u101`, whose reader by name is the
second person. A write of the second person in `u100` moves the read from
`u101`. -/
def nothingExposedByARead : IO Unit := do
  let p2makes : Act :=
    { id := 0, who := secondPerson, lane := laneA,
      facts := [{ e := laneA, k := .depot, v := some (.depot .streaming) },
                permFactOf 3 { holder := secondPerson, allows := ownerAllows, covers := .defaultGroup laneA, givenBy := secondPerson }] }
  let rests : Act :=
    { id := 0, who := firstPerson, lane := laneS, permission := some 6,
      facts := [{ e := laneS, k := .buildsOn, v := some (.lanes 2) }] }
  let w : Act :=
    { id := 0, who := secondPerson, lane := laneA, permission := some 3,
      facts := [{ e := plainEntity, k := plainKey, v := some (.plain 1) }] }
  let c := [p2makes, herMaking, rests]
  let s := c.foldl fstep start
  let t := fstep s w
  let x : Thing := (plainEntity, plainKey)
  let nothing (u : St) := !(things u laneA).any fun y => deeds.any fun dd => mayB u firstPerson dd laneA y
  out "NothingExposed (doc), by a read" "sent as herself" <|
    s!"common start: {(c.scanl fstep start).zip c |>.map (fun (u, a) => verdictText (judge u a))}; the other's act {verdictText (judge s w)}; " ++
    s!"she may do nothing in u100 before {nothing s} and after {nothing t}; she holds u101 {holdsB s firstPerson laneS}; " ++
    s!"a read from u101 at {thingText x}: {saysText (reads s laneS x)} on the one way, {saysText (reads t laneS x)} on the other"

/-- Every check said of each act, and every "always", held along one given
history from the first start (`m0 check FILE [NAME]`): the receipt of a
history that is on file. -/
def onHistory (h : Hist) (only : Option String) : IO Unit := do
  let pick (n : String) : Bool := match only with
    | some o => n.startsWith o
    | none => true
  for k in kinds do
    let cs := (stepChecks k 99 ++ [givenByAHolderCheck false 99, givenByAHolderCheck true 99]).filter (pick ·.name)
    let als := (alwaysChecks k).filter (pick ·.1)
    let mut s := start
    let mut pre : Hist := []
    let mut i := 0
    for (name, P) in als do
      if let some m := P pre s then out name k.name s!"at the first start: {m}"
    for a in h do
      i := i + 1
      let heard := judge s a == .passed
      let t := if heard then fstep s a else s
      IO.println s!"act {i} [{k.name}] {if k.ins a then "from inside" else "from outside"}, {verdictText (judge s a)}: {bodyText ys a}"
      if heard then
        for c in cs do
          if let some m := c.f pre s a t then out c.name k.name s!"BROKEN at act {i}: {m}"
      for (name, P) in als do
        if let some m := P (pre ++ [a]) t then out name k.name s!"after act {i}: {m}"
      s := t
      pre := pre ++ [a]

/-! ## What the software decides by -/

/-- The wall around the base: what a history from inside does from the first
start, for each change the store decides by. -/
def wall (k : Inside) (d : Nat) : IO Unit := do
  let ls := reachFrom k [] start d
  let base := Id.base
  let goals : List (String × (St → Bool)) := [
    ("make an owner", fun s => (s.owners.filter (·.1 == base)).length > 1),
    ("builds-on", fun s => (s.row ⟨base, base, .buildsOn⟩).isSome),
    ("marked keys", fun s => (s.row ⟨base, base, .markedKeys⟩).isSome),
    ("who may read acts", fun s => (s.row ⟨base, base, .whoMayReadActs⟩).isSome),
    ("the depot", fun s => s.row (depotPlace base) != some (.holds (.depot .microbatch))),
    ("the limits", fun s => (s.row (limitsPlace base)).isSome)]
  for (name, g) in goals do
    let hit := always ls fun _ s => if g s then some "" else none
    out s!"wall: {name}" k.name <| match hit with
      | some (h, _) => s!"done in {h.length}: {showH h}"
      | none => s!"not within {d} acts ({count ls} states)"

/-- A permission id, once given and ended, says "nothing here" for good: from
the state after a give and an end at `u4` in the base. -/
def idOnceEnded (k : Inside) : IO Unit := do
  let g : Act :=
    { id := 0, who := firstPerson, lane := .base, permission := some firstPersonsBasePermission,
      facts := [permFactOf 4 (mkPerm secondPerson seeOnly (.defaultGroup .base) firstPerson (some firstPersonsBasePermission))] }
  let e : Act := { id := 0, who := firstPerson, lane := .base, permission := some firstPersonsBasePermission, facts := [endOf 4] }
  let s := fstep (fstep start g) e
  let x : Thing := (.uuid 4, .permission)
  out "CanBeMadeToDecideBy, an id once ended" k.name <|
    s!"{verdictText (judge start g)}, {verdictText (judge (fstep start g) e)}; then u4 says {saysText (says s .base x)}, and " ++
    match canAlone k [] (fun _ => true) s 2 (fun t => says t .base x != says s .base x) with
    | some h => s!"changed by {showH h}"
    | none => "no history from inside within 2 acts changes it"

/-! ## All -/

def all (only : Option String) : IO Unit := do
  let run (n : String) (f : IO Unit) : IO Unit := do
    if only.isNone || only == some n then
      let t0 ← IO.monoMsNow
      f
      let t1 ← IO.monoMsNow
      IO.println s!"  ({n}: {t1 - t0} ms)"
  run "nothingByName" nothingByName
  run "nothingExposed" nothingExposed
  run "nothingExposed" nothingExposedByARead
  for k in kinds do
    run "steps" (eachActMany k (reachFrom k [] start 2) (stepChecks k 2))
    run "givenByAHolder" (eachActMany k (reachFrom k [] start 2) [givenByAHolderCheck false 1, givenByAHolderCheck true 2])
    run "always" (alwaysMany k (reachFrom k [] start 2))
    run "sameInAnyOrder" (sameInAnyOrder k)
    run "judgedAtItsPoint" (judgedAtItsPoint k)
    run "judgedAtItsPoint" (judgedAtItsPointOld k)
    run "canLend" (canLend k)
    run "agentCanAnswerFor" (agentCanAnswerFor k)
    run "thoseWhoMayCan" (thoseWhoMayCan k)
    run "contentCanBeAdded" (contentCanBeAdded k)
    run "giving" (giving k)
    run "enoughCanEnd" (enoughCanEnd k)
    run "holdersCanEnd" (holdersCanEnd k)
    run "holdersCanClose" (holdersCanClose k)
    run "canStayOrFollow" (canStayOrFollow k)
    run "canAlwaysEnter" (canAlwaysEnter k)
    run "canMakeALayer" (canMakeALayer k)
    for n in ["anyoneCanRest", "canAddToOwn", "canTakeBackOwn", "canRestOnAnother", "canMoveToGround", "canBeTriedFirst"] do
      run n (restingCan k n)
    run "theirsToSet" (theirsToSet k)
    run "wall" (wall k 2)
    run "idOnceEnded" (idOnceEnded k)

end Softland.M0.Forms
