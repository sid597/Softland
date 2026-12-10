import Softland.M0.Design
import Softland.M0.Text
import Softland.Search

/-!
# M0 held to the forms: a bounded check for each sentence

Each check reads the questions of `Softland.M0.Design` on the rows and
searches the full world of `Softland.M0.World`, breadth first, by the
`freshMachine`'s step (every act under a new act-id; a repeat is shown on M0
itself by a replay). Each prints one result: a shortest history that breaks
the sentence, or the depth and the number of states or steps to which it
stands. Nothing here is a proof; a search that finds nothing says only that.

`m0 forms [NAME]` runs every check, or the one named. Each docstring names
the sentence of `Softland/Theory.lean` it checks.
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

/-! ## Generic searches -/

/-- **Always**, checked: the first state within the layers where `P` fails. -/
def always (ls : Array (Array (Reached St Act))) (P : St → Option String) :
    Option (Hist × String) := _root_.Id.run do
  for l in ls do
    for r in l do
      if let some m := P r.state then return some (r.history, m)
  return none

def resAlways (ls : Array (Array (Reached St Act))) (P : St → Option String) : String :=
  match always ls P with
  | some (h, m) => s!"BROKEN after {h.length} acts: {showH h} || {m}"
  | none => s!"stands to depth {ls.size - 1}: {count ls} states"

/-- **Each act**, checked: states of the layers but the last, each act from inside. -/
def eachAct (ls : Array (Array (Reached St Act))) (acts : St → List Act)
    (R : St → Act → St → Option String) : Option (Hist × String) × Nat := _root_.Id.run do
  let mut n := 0
  for i in [0:ls.size - 1] do
    for r in ls[i]! do
      for a in acts r.state do
        n := n + 1
        if let some m := R r.state a (fstep r.state a) then return (some (r.history ++ [a], m), n)
  return (none, n)

def resEach (ls : Array (Array (Reached St Act))) (acts : St → List Act)
    (R : St → Act → St → Option String) : String :=
  match eachAct ls acts R with
  | (some (h, m), _) => s!"BROKEN at act {h.length}: {showH h} || {m}"
  | (none, n) => s!"stands: every act from inside at every state within depth {ls.size - 2}, {n} steps"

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

/-! ## The questions, read off a state -/

def mayB (s : St) (p : Id) (dd : Deed) (L : Id) (x : Thing) : Bool := may false s p dd L x
def hereB (s : St) (p : Id) : Bool := here roots s p
def ownL (p : Id) : Id := own roots p

/-! ## The record and the step -/

/-- `Theory.Design.ActsChangeOnlyTheirLayer`: every row of every other lane,
its owners and its order by holder, as before; each question about a lane
reads only these. -/
def actsChangeOnlyTheirLayer (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 3
  let laneRows (s : St) (L : Id) :=
    (s.facts.filter (·.1.lane == L), s.owners.filter (·.1 == L), s.byHolder.filter (·.1 == L))
  out "ActsChangeOnlyTheirLayer" k.name <| resEach ls (actsOf k []) fun s a t =>
    match (lanesL ++ [laneA, .uuid 102]).find? (fun L => L != a.lane && laneRows s L != laneRows t L) with
    | some L => some s!"lane {idText L} changed"
    | none => none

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

/-! ## Under other names -/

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

/-- `Theory.Design.NothingByName`, with the natural renaming: rename every id
of the acts and the rows, and test that the first start is kept, each step
comes out the same, each verdict is the same, "here" and "from inside" are
kept, over every state within depth 1 by every act of the world. -/
def nothingByName : IO Unit := do
  let cases : List (String × List (Id × Id)) := [
    ("the second person for a third, their own lanes with them (the system and the first person named)",
      [(secondPerson, Id.person 3), (laneS, Id.uuid 102)]),
    ("the first person for the second, their own lanes with them (nobody named)",
      [(firstPerson, secondPerson), (laneA, laneS)]),
    ("the agent for another agent (the system and the first person named)",
      [(agentA, Id.agent 2)])]
  -- the second person's acts heard at the first start, by kind: a making act,
  -- a give at an empty id, or anything else
  let heard2 := (World.full.acts start).filter fun a => a.who == secondPerson && judge start a == .passed
  let making := heard2.filter fun a => makesTheLane start a
  let gives := heard2.filter fun a => !makesTheLane start a &&
    a.facts.all fun f => f.k == .permission && f.v.isSome && (start.row (placeOf a f)).isNone
  out "NothingByName" "the second person's acts heard at the first start" <|
    s!"{heard2.length} of the world's acts: {making.length} make a lane, {gives.length} give at an empty id, {heard2.length - making.length - gives.length} other"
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
        if bad.isNone && (partiesAll ++ [Id.person 3, Id.agent 2]).any (fun p => hereB (ρ.state s) (ρ.f p) != hereB s p) then
          bad := some s!"here differs after {showH r.history}"
    out "NothingByName" name <| match bad with
      | some m => s!"the natural renaming fails: {m}"
      | none => s!"the natural renaming keeps everything: {count ls} states within depth 1, {n} acts"

/-! ## Who may, and where a "may" comes from -/

/-- The places of a lane whose rows differ. -/
def changedPlaces (s t : St) (L : Id) : List Thing :=
  let ps := ((s.facts ++ t.facts).map (·.1)).filter (·.lane == L) |>.eraseDups
  (ps.filter fun p => s.row p != t.row p).map fun p => (p.e, p.k)

/-- `Theory.Design.OnlyWithStanding` (and `OnlyWith`, `BelowOnlyWith`): a thing
of the act's lane that changes is one its sender might change before. -/
def onlyWithStanding (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 3
  out "OnlyWithStanding" k.name <| resEach ls (actsOf k []) fun s a t =>
    match (changedPlaces s t a.lane).find? (fun x => !mayB s a.who .change a.lane x) with
    | some x => some s!"{idText a.who} changed {thingText x} in {idText a.lane}, and might not before"
    | none => none
  let setting (x : Thing) := x.2 == .buildsOn || x.2 == .whoMayReadActs || x.2 == .markedKeys
  out "OnlyWith give, settings" k.name <| resEach ls (actsOf k []) fun s a t =>
    match ((changedPlaces s t a.lane).filter setting).find? (fun x => !mayB s a.who .give a.lane x) with
    | some x => some s!"{idText a.who} changed {thingText x} in {idText a.lane} and might not give there"
    | none => none
  out "BelowOnlyWith give" k.name <| resEach ls (actsOf k []) fun s a t =>
    if below s a.lane != below t a.lane && !mayB s a.who .give a.lane (plainEntity, plainKey) then
      some s!"{idText a.who} changed what {idText a.lane} rests on and might not give there"
    else none

/-- `Theory.Design.GivenByAHolder`, with `startSees` as given. -/
def givenByAHolder (k : Inside) (startSees : Bool) : IO Unit := do
  let ls := reachFrom k [] start (if startSees then 3 else 2)
  let tag := if startSees then ", a lane not made may be seen by whoever may make it" else ""
  out s!"GivenByAHolder{tag}" k.name <|
    resEach ls (actsOf k []) fun s a t =>
      if judge s a != .passed then none else
      let L := a.lane
      let xs := things t L
      let hit := partiesAll.findSome? fun q => deeds.findSome? fun dd => xs.findSome? fun x =>
        if may startSees t q dd L x && !may startSees s q dd L x && !may startSees s a.who dd L x then
          some s!"{idText q} came to {deedText dd} {thingText x} in {idText L}, which {idText a.who} might not"
        else none
      hit

/-- A "may" ties back to a root, computed as a least fixed point over the
world's ids. -/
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

def tiesCheck (s : St) (root : St → Id → Deed → Id → Thing → Bool) (keep : Id → Thing → Bool) : Option String :=
  lanesL.findSome? fun L => (things s L).findSome? fun x => if !keep L x then none else
    deeds.findSome? fun dd =>
      let t := tied s dd L x (fun r => root s r dd L x)
      partiesAll.findSome? fun p =>
        if mayB s p dd L x && !t.contains p then
          some s!"{idText p} may {deedText dd} {thingText x} in {idText L}, tied to none"
        else none

/-- `Theory.Design.TiesBackToAPerson` and `TiesBackToWhoAnswers`; for the
second, also with lanes not made left out, and with the limits left out. -/
def tiesBack (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  let person (s : St) (r : Id) (dd : Deed) (L : Id) (x : Thing) : Bool :=
    r.kind == some .person && !partiesAll.any (fun q => cameFrom false s r dd L x q)
  out "TiesBackToAPerson" k.name <| resAlways ls fun s => tiesCheck s person (fun _ _ => true)
  let answers (s : St) (r : Id) (_ : Deed) (L : Id) (_ : Thing) : Bool := answersFor s r L
  out "TiesBackToWhoAnswers" k.name <| resAlways ls fun s => tiesCheck s answers (fun _ _ => true)
  out "TiesBackToWhoAnswers, lanes made" k.name <| resAlways ls fun s =>
    tiesCheck s answers (fun L _ => s.laneMade L)
  out "TiesBackToWhoAnswers, lanes made, limits aside" k.name <| resAlways ls fun s =>
    tiesCheck s answers (fun L x => s.laneMade L && x.2 != .limits)

/-- `Theory.Design.BorrowersOnlyBorrow` and `LentIsCapped`, for the agent. -/
def borrowers (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  let each (P : St → Deed → Id → Thing → Option String) (s : St) : Option String :=
    lanesL.findSome? fun L => (things s L).findSome? fun x => deeds.findSome? fun dd =>
      if mayB s agentA dd L x then P s dd L x else none
  out "BorrowersOnlyBorrow" k.name <| resAlways ls <| each fun s dd L x =>
    if partiesAll.any (fun q => lent false s agentA dd L x q && cameFrom false s agentA dd L x q) then none
    else some s!"agent.1 may {deedText dd} {thingText x} in {idText L}, lent by nobody"
  out "LentIsCapped" k.name <| resAlways ls <| each fun s dd L x =>
    if partiesAll.any (fun q => lent false s agentA dd L x q && mayB s q dd L x) then none
    else
      let ls := partiesAll.filter (fun q => lent false s agentA dd L x q)
      some s!"agent.1 may {deedText dd} {thingText x} in {idText L}; lent by {ls.map idText}, none of whom may"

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

/-! ## Changing a layer, and who is left to -/

/-- `Theory.Design.ThoseWhoMayCan`. -/
def thoseWhoMayCan (k : Inside) (cls : Thing → Bool) (tag : String) : IO Unit := do
  let ls := reachFrom k [] start 1
  let inst (s : St) : List (Id × Id × Thing × Overlay.Says Val) :=
    parties.flatMap fun p => if !(hereB s p && k.acts p) then [] else
      actLanes.flatMap fun L => ((goalThings s L).filter cls).flatMap fun x =>
        if mayB s p .change L x then (valuesOf x).map fun v => (p, L, x, v) else []
  out s!"ThoseWhoMayCan, {tag}" k.name <| resCan ls inst (fun s (p, L, x, v) d =>
      canAlone k [] (· == p) s d (fun t => says t L x == v)) 2
    (fun (p, L, x, v) => s!"{idText p} may change {thingText x} in {idText L} and cannot make it say {saysText v}")

/-- `Theory.Design.SomeoneInsideMay` and `SomeoneMay`, by class of thing. -/
def someoneMay (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  for cls in ["plain", "setting", "depot", "limits", "permission id"] do
    for L in [Id.base, laneA] do
      out s!"SomeoneInsideMay {idText L}, {cls}" k.name <| resAlways ls fun s =>
        if !s.laneMade L then none else
        ((things s L).filter (thingClass · == cls)).findSome? fun x =>
          if parties.any (fun p => k.acts p && hereB s p && mayB s p .change L x) then none
          else some s!"nobody inside may change {thingText x}"
  for L in [Id.base, laneA] do
    out s!"SomeoneInsideMay {idText L}, plain, 'here' left out" k.name <| resAlways ls fun s =>
      if !s.laneMade L then none else
      ((things s L).filter (thingClass · == "plain")).findSome? fun x =>
        if parties.any (fun p => k.acts p && mayB s p .change L x) then none
        else some s!"nobody inside may change {thingText x}"
  for cls in ["plain", "setting", "depot", "limits", "permission id"] do
    out s!"SomeoneMay base and {idText laneA}, {cls}" k.name <| resAlways ls fun s =>
      [Id.base, laneA].findSome? fun L => if !s.laneMade L then none else
        ((things s L).filter (thingClass · == cls)).findSome? fun x =>
          if partiesAll.any (fun p => mayB s p .change L x) then none
          else some s!"nobody may change {thingText x} in {idText L}"

/-- `Theory.Design.InsideCan` and `InsideCanAlways` for the base, by class,
and the wall: which changes of the base the inside can make from the first
start. -/
def insideCan (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  for x in goalThings start .base do
    for v in valuesOf x do
      let hit := always ls fun s => if says s .base x == v then some "" else none
      out s!"InsideCan base {thingText x} = {saysText v}" k.name <| match hit with
        | some (h, _) => s!"can, in {h.length} acts: {showH h}"
        | none => s!"not within 2 acts ({count ls} states)"
  let ls1 := reachFrom k [] start 1
  let inst (s : St) : List (Thing × Overlay.Says Val) :=
    (plainThings.take 1).flatMap fun x => (valuesOf x).map fun v => (x, v)
  out "InsideCanAlways base, plain" k.name <| resCan ls1 inst (fun s (x, v) d =>
      canAlone k [] (fun _ => true) s d (fun t => says t .base x == v)) 2
    (fun (x, v) => s!"the base cannot be made to say {saysText v} at {thingText x}")
  let s6 := fstep start { id := 0, who := firstPerson, lane := .base, facts := [endOf firstPersonsBasePermission] }
  let r3 := canAlone k [] (fun _ => true) s6 3 (fun t => says t .base (plainEntity, plainKey) == .value (.plain 1))
  out "InsideCanAlways base, plain, from the state after h6" k.name <| match r3 with
    | some h => s!"reached: {showH h}"
    | none => s!"not within 3 acts from inside, every sender"

/-- The wall around the base: what a history from inside does from the first
start, for each kind of change. -/
def wall (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 3
  let base := Id.base
  let p1Base (s : St) := heldPermission (s.row (permPlace base firstPersonsBasePermission))
  let anyPerm (s : St) (P : Perm → Bool) : Bool :=
    s.facts.any fun (pl, r) => pl.lane == base && pl.k == .permission &&
      match heldPermission (some r), pl.e.uuidNat with
      | some v, some id => P v && v.holder != .system && pl.e != .uuid basePermission && pl.e != .uuid baseAnyone &&
          pl.e != .uuid firstPersonsBasePermission && stands s base id
      | _, _ => false
  let goals : List (String × (St → Bool)) := [
    ("a plain fact", fun s => says s base (plainEntity, plainKey) == .value (.plain 1)),
    ("give seeing", fun s => anyPerm s (fun v => v.allows.see)),
    ("give writing", fun s => anyPerm s (fun v => v.allows.write)),
    ("give the right to give", fun s => anyPerm s (fun v => !v.allows.give.isEmpty)),
    ("make an owner", fun s => anyPerm s (fun v => v.allows.owner) || (s.owners.filter (·.1 == base)).length > 1),
    ("builds-on", fun s => (s.row ⟨base, base, .buildsOn⟩).isSome),
    ("marked keys", fun s => (s.row ⟨base, base, .markedKeys⟩).isSome),
    ("who may read acts", fun s => (s.row ⟨base, base, .whoMayReadActs⟩).isSome),
    ("the depot", fun s => s.row (depotPlace base) != some (.holds (.depot .microbatch))),
    ("the limits", fun s => (s.row (limitsPlace base)).isSome)]
  for (name, g) in goals do
    let hit := always ls fun s => if g s then some "" else none
    out s!"wall: {name}" k.name <| match hit with
      | some (h, _) => s!"done in {h.length}: {showH h}"
      | none => s!"not within 3 acts ({count ls} states)"
  let others := layers fstep (actsBy k [] (· != firstPerson)) start 3
  let hit := always others fun s =>
    if s.row (permPlace base firstPersonsBasePermission) == some .cleared then some "" else none
  out "wall: end the first person's permission, by another" k.name <| match hit with
    | some (h, _) => s!"done in {h.length}: {showH h}"
    | none => s!"not within 3 acts of the others ({count others} states)"

/-- `Theory.Design.NoWallAround` for the base, at the first start: each act
of the world, also from outside, against what the inside reaches within two
acts. -/
def insideWord (k : Inside) (a : Act) : String := if k.ins a then "inside" else "outside"

def noWallAround (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  let states := ls.toList.flatMap (fun l => l.toList.map (·.state))
  let xs := things start .base ++ [(.uuid 4, .permission)]
  let reach (x : Thing) : List (Overlay.Says Val) := (states.map fun s => says s .base x).eraseDups
  let table := xs.map fun x => (x, reach x)
  let mays := (states.flatMap fun s => parties.flatMap fun p => deeds.filterMap fun dd =>
    xs.findSome? fun x => if mayB s p dd .base x then some (p, dd, x) else none).eraseDups
  let mut res : Option String := none
  for a in World.full.acts start do
    if res.isNone && a.lane == .base then
      let t := fstep start a
      for (x, vs) in table do
        if res.isNone && !vs.contains (says t .base x) then
          res := some s!"{bodyText ys a} ({insideWord k a}) makes {thingText x} say {saysText (says t .base x)}"
  out "NoWallAround base" k.name <| match res with
    | some m => s!"BROKEN at the first start: {m}; the inside reaches no such state within 2 acts ({states.length} states)"
    | none => s!"stands at the first start ({mays.length} mays)"

/-- `Theory.Design.CanGive`, `CanGiveJustThis`, `OthersCanEnd`, `AnyOneCanEnd`. -/
def giving (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 1
  let xs := plainThings.take 1
  let inst (s : St) : List (Id × Id × Id × Thing) :=
    parties.flatMap fun p => if !k.acts p then [] else actLanes.flatMap fun L => xs.flatMap fun x =>
      if mayB s p .give L x && mayB s p .change L x then
        (parties.filter fun q => q != p && hereB s q).map fun q => (p, q, L, x)
      else []
  out "CanGive" k.name <| resCan ls inst (fun s (p, q, L, x) d =>
      canAlone k [] (· == p) s d (fun t => mayB t q .change L x)) 2
    (fun (p, q, L, x) => s!"{idText p} cannot let {idText q} change {thingText x} in {idText L}")
  out "CanGiveJustThis" k.name <| resCan ls inst (fun s (p, q, L, x) d =>
      canAlone k [] (· == p) s d (fun t => mayB t q .change L x &&
        (things t L).all fun y => y == x || !mayB t q .change L y || mayB s q .change L y)) 2
    (fun (p, q, L, x) => s!"{idText p} cannot let {idText q} change {thingText x} in {idText L} and nothing else")
  let inst2 (s : St) : List (Id × Id × Thing) :=
    parties.flatMap fun p => actLanes.flatMap fun L => xs.flatMap fun x =>
      if mayB s p .change L x && parties.any (fun q => q != p && k.acts q && mayB s q .give L x) then [(p, L, x)] else []
  out "OthersCanEnd, the first person" k.name <| resCan ls (fun s => (inst2 s).filter (·.1 == firstPerson)) (fun s (p, L, x) d =>
      canAlone k [] (fun q => q != p && mayB s q .give L x) s d (fun t => !mayB t p .change L x)) 2
    (fun (p, L, x) => s!"the others who may give in {idText L} cannot end {idText p}'s change of {thingText x}")
  -- the yes for one act, after her first sign-in: just this thing, for each party a yes of the world names
  let s1 := fstep start firstSignIn
  for q in [secondPerson, agentA] do
    let x := (plainEntity, plainKey)
    let r := canAlone k [] (· == firstPerson) s1 2 (fun t => mayB t q .change laneA x &&
        (things t laneA).all fun y => y == x || !mayB t q .change laneA y || mayB s1 q .change laneA y)
    out s!"CanGiveJustThis, in her lane after her first sign-in, to {idText q}" k.name <| match r with
      | some h => s!"done: {showH h}"
      | none => "not within 2 acts"
  out "OthersCanEnd" k.name <| resCan ls inst2 (fun s (p, L, x) d =>
      canAlone k [] (fun q => q != p && mayB s q .give L x) s d (fun t => !mayB t p .change L x)) 2
    (fun (p, L, x) => s!"the others who may give in {idText L} cannot end {idText p}'s change of {thingText x}")
  let inst3 (s : St) : List (Id × Id × Id × Thing) :=
    parties.flatMap fun p => parties.flatMap fun q => if q == p || !k.acts q then [] else
      actLanes.flatMap fun L => xs.flatMap fun x =>
        if mayB s q .give L x && mayB s p .give L x then [(p, q, L, x)] else []
  out "AnyOneCanEnd" k.name <| resCan ls inst3 (fun s (p, q, L, x) d =>
      canAlone k [] (· == q) s d (fun t => !mayB t p .give L x)) 2
    (fun (p, q, L, x) => s!"{idText q} cannot end {idText p}'s give in {idText L}")

/-! ## What the software decides by -/

/-- `Theory.Design.ReallyDecidesBy`: two states within depth 2 that differ
at one place only, with the same "may"s, and an act heard in one only. -/
def reallyDecidesBy (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  let states := ls.toList.flatMap (fun l => l.toList.map (·.state))
  let cands : List (Id × Key) := [(laneS, .limits), (laneS, .buildsOn), (laneA, .buildsOn), (laneA, .markedKeys), (laneA, .whoMayReadActs)]
  for (L, key) in cands do
    let pl : Place := ⟨L, L, key⟩
    let strip (s : St) : St := { s with facts := s.facts.filter (·.1 != pl) }
    let mut found : Option String := none
    let mut pairs := 0
    let mut groups : Std.HashMap St (List St) := {}
    for s in states do
      groups := groups.insert (strip s) (s :: (groups.getD (strip s) []))
    for (_, g) in groups.toList do
      if found.isNone && g.length ≥ 2 then
        for s in g do
          for t in g do
            if found.isNone && s.row pl != t.row pl then
              pairs := pairs + 1
              let sameMay := lanesL.all fun M => (things s M).all fun y => partiesAll.all fun p => deeds.all fun dd =>
                mayB s p dd M y == mayB t p dd M y
              if sameMay then
                match ((World.full.acts s) ++ extraActs).find? (fun a => (judge s a == .passed) != (judge t a == .passed)) with
                | some a => found := some s!"{saysText (saysOf (s.row pl))} and {saysText (saysOf (t.row pl))}: {bodyText ys a}"
                | none => pure ()
    out s!"ReallyDecidesBy {idText L} {keyText key}" k.name <| match found with
      | some m => s!"yes: {m}"
      | none => s!"no witness among {states.length} states within depth 2 ({pairs} pairs that differ there alone)"

/-- `:make-lane` in `u101`, with the limits given or not. -/
def makeLaneWith (lim : Option Limits) : Act :=
  { id := 0, who := .system, lane := laneS,
    facts := [{ e := laneS, k := .depot, v := some (.depot .streaming) },
      permFactOf 6 { holder := firstPerson, allows := ownerAllows, covers := .defaultGroup laneS, givenBy := .system },
      permFactOf 13 (mkPerm agentA allowsSW (.defaultGroup laneS) .system (some 6) (some 6))] ++
      (match lim with
       | some l => [{ e := laneS, k := .limits, v := some (.limits l) }]
       | none => []) }

/-- Five facts of the agent in `u101`, under its lend. -/
def fiveFacts : Act :=
  { id := 0, who := agentA, lane := laneS, permission := some 13,
    facts := (List.range 5).map fun i => { e := plainEntity, k := .plain (.name (20 + i)), v := some (.plain 1) } }

/-- `ReallyDecidesBy` at a lane's limits: two `:make-lane`s that differ in
their limits alone (`L{}` and `L{facts=4}`), and the agent's act of five facts. -/
def reallyDecidesByLimits : IO Unit := do
  let a := makeLaneWith (some {})
  let b := makeLaneWith (some { facts := some 4 })
  let s := fstep start a
  let t := fstep start b
  let pl := limitsPlace laneS
  let onlyThere := (s.facts.filter (·.1 != pl)) == (t.facts.filter (·.1 != pl)) && s.owners == t.owners && s.byHolder == t.byHolder
  let sameMay := lanesL.all fun M => (things s M).all fun y => partiesAll.all fun p => deeds.all fun dd =>
    mayB s p dd M y == mayB t p dd M y
  out "ReallyDecidesBy u101 limits, two :make-lane" "both kinds" <|
    s!"{verdictText (judge start a)} and {verdictText (judge start b)}, from inside {inside roots a && inside roots b}; differ there alone {onlyThere}; the same mays {sameMay}; the agent's act of five facts is {verdictText (judge s fiveFacts)} after the first and {verdictText (judge t fiveFacts)} after the second"

/-- `Theory.Design.TheirsToSet`, for builds-on and for the limits of a lane. -/
def theirsToSet (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 1
  for (key, v) in [(Key.buildsOn, Overlay.Says.value (Val.lanes 1)), (Key.limits, .value (.limits {}))] do
    let inst (s : St) : List (Id × Id) :=
      parties.flatMap fun p => if !k.acts p then [] else actLanes.filterMap fun L => if answersFor s p L then some (p, L) else none
    out s!"TheirsToSet {keyText key}" k.name <| resCan ls inst (fun s (p, L) d =>
        canAlone k [] (· == p) s d (fun t => says t L (L, key) == v)) 2
      (fun (p, L) => s!"{idText p} answers for {idText L} and cannot set its {keyText key}")

/-- `Theory.Design.OnlyKindMay` (the software, change, the base) and
`OnlyKindChanges` (the software, each lane, the limits; every act at all). -/
def onlyKind (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  for cls in ["permission id", "setting", "depot", "limits"] do
    out s!"OnlyKindMay software change base, {cls}" k.name <| resAlways ls fun s =>
      ((things s .base).filter (thingClass · == cls)).findSome? fun x =>
        partiesAll.findSome? fun p => if mayB s p .change .base x && p != .system then
          some s!"{idText p} may change {thingText x}" else none
  let ls1 := reachFrom k [] start 2
  out "OnlyKindChanges software, limits" k.name <| resEach ls1 (fun s => World.full.acts s) fun s a t =>
    if lanesL.any (fun L => s.row (limitsPlace L) != t.row (limitsPlace L)) && a.who != .system then
      some s!"{idText a.who} changed limits" else none

/-! ## Reading, and resting on -/

def restsOnGround (s : St) (p : Id) : Bool :=
  (below s (ownL p)).contains .base && mayB s p .see .base (plainEntity, plainKey)

def reading (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  out "ReadIsNearestFirst" k.name <| resAlways ls fun s =>
    lanesL.findSome? fun L => (allThings s).findSome? fun x =>
      let all := Overlay.read (((L :: below s L)).map (fun M y => says s M y)) x
      if reads s L x != all then some s!"a read from {idText L} at {thingText x} gives {saysText (reads s L x)}, the lanes say {saysText all}" else none
  for p in parties do
    out s!"EveryoneRestsOnGround, {idText p}" k.name <| resAlways ls fun s =>
      if hereB s p && !restsOnGround s p then
        some s!"{idText p} is here; own {idText (ownL p)} rests on {(below s (ownL p)).map idText}, sees the base: {mayB s p .see .base (plainEntity, plainKey)}"
      else none
  for p in parties do
    out s!"NewLayerRestsOnNothing, {idText p}" k.name <| resEach ls (actsOf k []) fun s _ t =>
      if !hereB s p && hereB t p && !(below t (ownL p)).isEmpty then
        some s!"{idText p} enters, and own {idText (ownL p)} rests on {(below t (ownL p)).map idText}" else none
  out "GroundReachesAll" k.name <| resAlways ls fun s =>
    parties.findSome? fun p => if !hereB s p then none else (allThings s).findSome? fun x =>
      let near := (ownL p :: below s (ownL p)).filter (· != .base)
      if near.all (fun L => says s L x == .silent) && reads s (ownL p) x != says s .base x then
        some s!"{idText p}: a read from {idText (ownL p)} at {thingText x} gives {saysText (reads s (ownL p) x)}; the base says {saysText (says s .base x)}"
      else none
  out "OwnReadsMoveOnlyByOwnActs" k.name <| resEach ls (actsOf k []) fun s a t =>
    parties.findSome? fun p => if a.who == p then none else (allThings t).findSome? fun x =>
      if reads s (ownL p) x != reads t (ownL p) x then
        some s!"{idText a.who}'s act moves {idText p}'s read at {thingText x}: {saysText (reads s (ownL p) x)} to {saysText (reads t (ownL p) x)}"
      else none
  out "EntryGivesOwnLayer" k.name <| resEach ls (actsOf k []) fun s _ t =>
    [firstPerson, secondPerson].findSome? fun p =>
      if !(!hereB s p && hereB t p) then none else
      let L := ownL p
      let xs := things t L
      match xs.findSome? (fun x => deeds.findSome? fun dd => if !mayB t p dd L x then some (x, dd) else none) with
      | some (x, dd) => some s!"{idText p} enters and may not {deedText dd} {thingText x} of {idText L}"
      | none =>
        if !answersFor t p L then some s!"{idText p} enters and does not answer for {idText L}" else
        match partiesAll.findSome? (fun q => if q == p then none else
            xs.findSome? fun x => deeds.findSome? fun dd => if mayB t q dd L x then some (q, x, dd) else none) with
        | some (q, x, dd) => some s!"{idText p} enters; {idText q} may {deedText dd} {thingText x} of {idText L}"
        | none => none

def restingCan (k : Inside) (which : String) : IO Unit := do
  let ls := reachFrom k extraActs start 1
  let lsNo := reachFrom k [] start 1
  if which == "anyoneCanRest" then
    out "AnyoneCanRestOnGround" k.name <| resCan lsNo
      (fun s => parties.filter fun p => hereB s p && k.acts p)
      (fun s p d => canAlone k [] (· == p) s d (fun t => restsOnGround t p)) 2
      (fun p => s!"{idText p} cannot make own {idText (ownL p)} rest on the base and see it")
  if which == "canAddToOwn" then
    out "CanAddToOwn" k.name <| resCan lsNo
      (fun s => [firstPerson, secondPerson].flatMap fun p => if !hereB s p then [] else
        (plainThings.take 1).flatMap fun x => if says s (ownL p) x != .silent then [] else (valuesOf x).map fun v => (p, x, v))
      (fun s (p, x, v) d => canAlone k [] (· == p) s d (fun t => says t (ownL p) x == v)) 2
      (fun (p, x, v) => s!"{idText p} cannot make own {idText (ownL p)} say {saysText v} at {thingText x}")
  if which == "canAddToOwn" then
    let lsSign := layers fstep (actsOf k []) (fstep start firstSignIn) 1
    out "CanAddToOwn, from her first sign-in" k.name <| resCan lsSign
      (fun s => [firstPerson].flatMap fun p => if !hereB s p then [] else
        (plainThings.take 1).flatMap fun x => if says s (ownL p) x != .silent then [] else (valuesOf x).map fun v => (p, x, v))
      (fun s (p, x, v) d => canAlone k [] (· == p) s d (fun t => says t (ownL p) x == v)) 2
      (fun (p, x, v) => s!"{idText p} cannot make own {idText (ownL p)} say {saysText v} at {thingText x}")
  if which == "canTakeBackOwn" then
    out "CanTakeBackOwn, a plain thing" k.name <| resCan (reachFrom k [] start 2)
      (fun s => [firstPerson].flatMap fun p => if !(hereB s p && k.acts p) then [] else
        (plainThings.take 1).map fun x => (p, x))
      (fun s (p, x) d => canAlone k [] (· == p) s d (fun t => says t (ownL p) x == .silent)) 2
      (fun (p, x) => s!"{idText p} cannot make own {idText (ownL p)} silent at {thingText x}; it says something")
  if which == "canTakeBackOwn" then
    out "CanTakeBackOwn" k.name <| resCan lsNo
      (fun s => parties.flatMap fun p => if !(hereB s p && k.acts p) then [] else
        (things s (ownL p)).map fun x => (p, x))
      (fun s (p, x) d => canAlone k [] (· == p) s d (fun t => says t (ownL p) x == .silent)) 2
      (fun (p, x) => s!"{idText p} cannot make own {idText (ownL p)} silent at {thingText x}; it says something")
  if which == "canRestOnAnother" then
    out "CanRestOnAnother, the first a person" k.name <| resCan ls
      (fun s => [firstPerson, secondPerson].flatMap fun p => parties.filterMap fun q =>
        if p != q && ownL p != ownL q && hereB s p && hereB s q then some (p, q) else none)
      (fun s (p, q) d => canAlone k extraActs (fun r => r == p || r == q) s d (fun t => (below t (ownL p)).contains (ownL q))) 2
      (fun (p, q) => s!"{idText p} and {idText q} cannot make {idText (ownL p)} rest on {idText (ownL q)}")
  if which == "canRestOnAnother" then
    out "CanRestOnAnother" k.name <| resCan ls
      (fun s => parties.flatMap fun p => parties.filterMap fun q =>
        if p != q && ownL p != ownL q && hereB s p && hereB s q then some (p, q) else none)
      (fun s (p, q) d => canAlone k extraActs (fun r => r == p || r == q) s d (fun t => (below t (ownL p)).contains (ownL q))) 2
      (fun (p, q) => s!"{idText p} and {idText q} cannot make {idText (ownL p)} rest on {idText (ownL q)}")
  if which == "canMoveToGround" then
    out "CanMoveToGround" k.name <| resCan lsNo
      (fun s => parties.flatMap fun p => if !hereB s p then [] else
        (things s (ownL p)).filterMap fun x => match says s (ownL p) x with
          | .value v => some (p, x, v)
          | _ => none)
      (fun s (p, x, v) d => canAlone k [] (fun r => r == p || mayB s r .change .base x) s d
        (fun t => says t .base x == .value v)) 2
      (fun (p, x, v) => s!"{idText p}'s own says {valText ys v} at {thingText x}; the base cannot be brought to")
  if which == "canMoveToGroundPlain" then
    out "CanMoveToGround, plain things" k.name <| resCan (reachFrom k [] start 2)
      (fun s => parties.flatMap fun p => if !hereB s p then [] else
        (plainThings.take 1).filterMap fun x => match says s (ownL p) x with
          | .value v => some (p, x, v)
          | _ => none)
      (fun s (p, x, v) d => canAlone k [] (fun r => r == p || mayB s r .change .base x) s d
        (fun t => says t .base x == .value v)) 2
      (fun (p, x, v) => s!"{idText p}'s own says {valText ys v} at {thingText x}; the base cannot be brought to")
  if which == "canBeTriedFirst" then
    let lsSign := layers fstep (actsOf k []) (fstep start firstSignIn) 1
    out "CanBeTriedFirst, from her first sign-in" k.name <| resCan lsSign
      (fun s => (plainThings.take 1).flatMap fun x => (valuesOf x).map fun v => (x, v))
      (fun s (x, v) d => canAlone k [] (fun r => (things s .base).any (mayB s r .change .base)) s d fun t =>
        let T := parties.filter fun p => reads t (ownL p) x == v
        !T.isEmpty && says t .base x == says s .base x &&
          parties.all fun q => T.contains q || reads t (ownL q) x == reads s (ownL q) x) 2
      (fun (x, v) => s!"those who may change the base cannot have some read {saysText v} at {thingText x} with the base as it was")

/-! ## Who is shown what -/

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
act tells a party that a lane she may not see is made. Two histories that
differ only in another's making act in that lane. -/
def nothingExposed : IO Unit := do
  let other := otherMakes
  let hers := herMaking
  for ss in [false, true] do
    for p in [firstPerson, agentA] do
      let s0 := start
      let s1 := fstep start other
      let never (s : St) := !(things s laneS).any (fun x => may ss s p .see laneS x)
      let hyp := never s0 && never s1
      let probes := if p == firstPerson then [hers] else
        ((World.full.acts s1).filter (fun a => a.who == p && a.lane == laneS))
      let tells := probes.find? fun a => (judge s0 a == .passed) != (judge s1 a == .passed)
      let tag := if ss then ", seeing a lane not made = may make it" else ""
      out s!"NothingExposed, {idText p}{tag}" "sent as herself" <|
        if !hyp then s!"the hypothesis fails: {idText p} may see {idText laneS} along one of the two histories (empty; {bodyText ys other})"
        else match tells with
          | some a => s!"BROKEN: histories (empty) and ({bodyText ys other}), {idText p} may see nothing of {idText laneS} along either; her act {bodyText ys a} is {verdictText (judge s0 a)} after the first and {verdictText (judge s1 a)} after the second"
          | none => s!"stands for this probe: {probes.length} acts of {idText p}, the same verdict after both"

/-- `Theory.Design.WhoAnswersSees`. -/
def whoAnswersSees (k : Inside) : IO Unit := do
  let ls := reachFrom k [] start 2
  out "WhoAnswersSees" k.name <| resAlways ls fun s =>
    lanesL.findSome? fun L => partiesAll.findSome? fun p =>
      if answersFor s p L && !mayB s p .see L (plainEntity, plainKey) then some s!"{idText p} answers for {idText L} and may not see it" else none

/-! ## A given history, held to a sentence -/

def runH (h : Hist) : St := h.foldl fstep start

def tiesOn (name : String) (h : Hist) : IO Unit := do
  let s := runH h
  let answers (s : St) (r : Id) (_ : Deed) (L : Id) (_ : Thing) : Bool := answersFor s r L
  out name "history" <| match tiesCheck s answers (fun L x => s.laneMade L && x.2 != .limits) with
    | some m => s!"BROKEN after {h.length} acts: {showH h} || {m}"
    | none => s!"holds after {showH h}"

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
  run "reallyDecidesBy" reallyDecidesByLimits
  run "tiesBack" (tiesOn "TiesBackToWhoAnswers, lanes made, limits aside: the brief's history" [firstSignIn,
    { id := 0, who := firstPerson, lane := laneA, permission := some 3,
      facts := [permFactOf 4 (mkPerm secondPerson ownerAllows (.defaultGroup laneA) firstPerson (some 3))] },
    { id := 0, who := firstPerson, lane := laneA, permission := some 3,
      facts := [permFactOf 5 (mkPerm .system allowsSW (.defaultGroup laneA) firstPerson (some 3))] },
    { id := 0, who := secondPerson, lane := laneA, permission := some 4, facts := [endOf 3] }])
  for k in kinds do
    run "actsChangeOnlyTheirLayer" (actsChangeOnlyTheirLayer k)
    run "sameInAnyOrder" (sameInAnyOrder k)
    run "onlyWithStanding" (onlyWithStanding k)
    run "givenByAHolder" (givenByAHolder k false)
    run "givenByAHolder" (givenByAHolder k true)
    run "tiesBack" (tiesBack k)
    run "borrowers" (borrowers k)
    run "canLend" (canLend k)
    run "agentCanAnswerFor" (agentCanAnswerFor k)
    run "thoseWhoMayCan" (thoseWhoMayCan k (thingClass · == "plain") "plain")
    run "thoseWhoMayCan" (thoseWhoMayCan k (fun _ => true) "every thing")
    run "someoneMay" (someoneMay k)
    run "insideCan" (insideCan k)
    run "wall" (wall k)
    run "noWallAround" (noWallAround k)
    run "giving" (giving k)
    run "reallyDecidesBy" (reallyDecidesBy k)
    run "theirsToSet" (theirsToSet k)
    run "onlyKind" (onlyKind k)
    run "reading" (reading k)
    for n in ["anyoneCanRest", "canAddToOwn", "canTakeBackOwn", "canRestOnAnother", "canMoveToGround", "canMoveToGroundPlain", "canBeTriedFirst"] do
      run n (restingCan k n)
    run "whoAnswersSees" (whoAnswersSees k)

end Softland.M0.Forms
