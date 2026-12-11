import Std.Data.HashMap
import Softland.M1.Check

/-!
# The sentences over pairs of histories, and two witnesses

* `SameInAnyOrder`: every history of a world, from the first start, against
  each history that swaps two neighbouring acts of different layers and is
  still causal (every act after some sending of each act it names). Every reordering with the same lines is reached by
  such swaps, so if every swap leaves every answer alike, so does every
  reordering.
* `NothingByName`: every history, against the same history with two parties
  of one kind (neither of them named) exchanged; the state reached must be the
  renamed state.
* `NothingExposed`: every history, against the same history without the acts
  that a party may not know of (on a layer's line, sent by others, no ask or
  reply, naming none of hers), from the first of them on, where along both she
  may do nothing in the layer.
* `JudgedAtItsPoint`: every two states of a world that are the same in every
  layer but G, and every act of another layer, held to the sentence.
* `DecidesAtThePoint`, `CanBeMadeToDecideBy`: a witness each, checked.
-/

namespace Softland.M1.Pairs

open Std Softland.M1 Softland.M1.World Softland.M1.Check Softland.M1.Text

def report (name w : String) (r : Option (String × String)) (checked met : Nat) (depth : Nat) : IO Unit :=
  match r with
  | some (h, m) => IO.println s!"{name} [{w}]: BROKEN: {h} || {m}"
  | none =>
    if met == 0 then IO.println s!"{name} [{w}]: EMPTY to depth {depth}: premise never met ({checked} checked)"
    else IO.println s!"{name} [{w}]: stands to depth {depth}: {checked} checked, premise met {met}"

/-! ## Alike -/

def shownSet (s : St) (L : Layer) : List (Act × List Party) :=
  (s.get L).line.map fun e => (e.act, shownTo s e.act)

def alikeDiff (w : World) (s t : St) : Option String := Id.run do
  if let some m := unchangedDiff w s t then return some m
  for a in dedup (probes w s ++ probes w t) do
    if judge w.code s a != judge w.code t a then
      return some s!"the verdict on [{actText a}] ({judge w.code s a} and {judge w.code t a})"
  for L in layersOf w s t do
    if shownSet s L != shownSet t L then return some s!"who is shown the acts of {layerText L}'s line"
    if judgedAtL s L != judgedAtL t L then return some s!"the point of {layerText L}"
  return none

/-- `Causal`: every act after the acts it names. With `fromStart`, the first
start's act counts as before every history (it is on G's line from the first
start, and is the first person's entry); `Theory.Causal` as written does not
count it. -/
def causal (h : List Act) (fromStart : Bool := false) : Bool := Id.run do
  let mut seen : List Act := if fromStart then [beginAct firstPerson bound0] else []
  for a in h do
    if !a.named.all (seen.contains ·) then return false
    seen := seen ++ [a]
  return true

def swapAt (h : List Act) (i : Nat) : List Act :=
  match h[i]?, h[i+1]? with
  | some a, some b => (h.take i) ++ [b, a] ++ (h.drop (i + 2))
  | _, _ => h

def pairStates (w : World) : Array (Array (St × List Act)) := statesOf { w with depth := min w.depth w.pairDepth }

def sameInAnyOrder (w : World) (fromStart : Bool := false) : IO Unit := do
  let ls := pairStates w
  let mut checked := 0
  let mut found : Option (String × String) := none
  for layer in ls do
    if found.isSome then break
    for (s, h) in layer do
      if found.isSome then break
      let full := w.pre ++ h
      if !causal full fromStart then continue
      -- a swap of two acts of the world's `pre` is taken once, at the start
      let from_ := if h.isEmpty then 0 else w.pre.length - 1
      for i in [from_:full.length - 1] do
        let a := full[i]!
        let b := full[i+1]!
        -- acts of one line keep their order; the swapped history must still
        -- be causal (an act sent twice may be named after its first sending)
        if a.line == b.line then continue
        let h' := swapAt full i
        if !causal h' fromStart then continue
        checked := checked + 1
        let t := runH w.code h'
        if let some m := alikeDiff w s t then
          found := some (s!"{runText w.code birth full}  AND  {runText w.code birth h'}", s!"the same lines, and they differ in {m}")
          break
  report (if fromStart then "SameInAnyOrder" else "SameInAnyOrder, the first start's act not counted") w.name found checked checked (ls.size - 1)

/-! ## Nothing by name -/

def rn (ρ : Party → Party) (p : Party) : Party := ρ p

def rnLayer (ρ : Party → Party) : Layer → Layer
  | .own p => .own (ρ p)
  | L => L

def rnRK (ρ : Party → Party) : RK → RK
  | .there l x => .there (rnLayer ρ l) x
  | .makeHere l => .makeHere (rnLayer ρ l)
  | k => k

def rnVc (ρ : Party → Party) : Vc → Vc
  | .endHolding p => .endHolding (ρ p)
  | .letIn p => .letIn (ρ p)
  | v => v

def rnAct (ρ : Party → Party) : Act → Act
  | .begin w f b => .begin (ρ w) (ρ f) b
  | .write w L ch i => .write (ρ w) (rnLayer ρ L) ch i
  | .give w L q dd o i => .give (ρ w) (rnLayer ρ L) (ρ q) dd o i
  | .lend w L q dd o i => .lend (ρ w) (rnLayer ρ L) (ρ q) dd o i
  | .endMay w L q dd o src i => .endMay (ρ w) (rnLayer ρ L) (ρ q) dd o (ρ src) i
  | .voice w L v i => .voice (ρ w) (rnLayer ρ L) (rnVc ρ v) i
  | .close w L i => .close (ρ w) (rnLayer ρ L) i
  | .leave w L i => .leave (ρ w) (rnLayer ρ L) i
  | .enter w => .enter (ρ w)
  | .make w L i => .make (ρ w) (rnLayer ρ L) i
  | .restOn w L B i => .restOn (ρ w) (rnLayer ρ L) (rnLayer ρ B) i
  | .stopResting w L B i => .stopResting (ρ w) (rnLayer ρ L) (rnLayer ρ B) i
  | .stay w L B b i => .stay (ρ w) (rnLayer ρ L) (rnLayer ρ B) (rnAct ρ b) i
  | .follow w L B i => .follow (ρ w) (rnLayer ρ L) (rnLayer ρ B) i
  | .ask w L i => .ask (ρ w) (rnLayer ρ L) i
  | .askAbout w L b i => .askAbout (ρ w) (rnLayer ρ L) (rnAct ρ b) i
  | .reply w L q k i => .reply (ρ w) (rnLayer ρ L) (rnAct ρ q) (rnRK ρ k) i
  | .replyCode w L q b i => .replyCode (ρ w) (rnLayer ρ L) (rnAct ρ q) (rnAct ρ b) i
  | .letAnswer w L g i => .letAnswer (ρ w) (rnLayer ρ L) (ρ g) i
  | .bringUp w L b i => .bringUp (ρ w) (rnLayer ρ L) (rnAct ρ b) i
  | .extra w L i => .extra (ρ w) (rnLayer ρ L) i

def rnMotion (ρ : Party → Party) : Motion → Motion
  | .voice v => .voice (rnVc ρ v)
  | .close => .close

def rnLS (ρ : Party → Party) (ls : LS) : LS :=
  { line := ls.line.map fun e => { act := rnAct ρ e.act, heard := e.heard }
    says := ls.says
    holders := sortP (ls.holders.map ρ)
    number := ls.number
    below := ls.below.map fun (B, o) => (rnLayer ρ B, o)
    motions := ls.motions.map fun (p, m) => (ρ p, rnMotion ρ m)
    closed := ls.closed
    seers := sortP (ls.seers.map ρ)
    point := ls.point
    grants := ls.grants.map fun g => { g with to := ρ g.to, src := ρ g.src }
    answerers := ls.answerers.map fun (p, i) => (ρ p, i) }

def rnSt (ρ : Party → Party) (s : St) : St :=
  { layers := s.layers.foldl (fun acc (L, ls) => insertL (rnLayer ρ L) (rnLS ρ ls) acc) []
    here := sortP (s.here.map ρ) }

def swapP (p q : Party) (r : Party) : Party := if r == p then q else if r == q then p else r

def isNamed (p : Party) : Bool := p == firstPerson || p == deployer

def nothingByName (w : World) : IO Unit := do
  let ls := pairStates w
  let ps := (w.uParties).filter (fun p => !isNamed p)
  let pairs := ps.flatMap fun p => (ps.filter fun q => q.kind == p.kind && compare p q == .lt).map (p, ·)
  let mut checked := 0
  let mut found : Option (String × String) := none
  for layer in ls do
    if found.isSome then break
    for (s, h) in layer do
      if found.isSome then break
      let full := w.pre ++ h
      for (p, q) in pairs do
        let ρ := swapP p q
        checked := checked + 1
        let t := runH w.code (full.map (rnAct ρ))
        if t != rnSt ρ s then
          found := some (runText w.code birth full, s!"exchanging {partyText p} and {partyText q} does not carry the state along")
          break
  report "NothingByName" w.name found checked checked (ls.size - 1)

/-! ## Nothing exposed -/

/-- `SeesSame`. With `mended` (X125), the verdict on an act of hers counts only
where each act it names is on its line after both or after neither. -/
def seesSameDiff (w : World) (p : Party) (s t : St) (mended : Bool := false) : Option String := Id.run do
  let Ls := layersOf w s t
  for M in Ls do
    if holdsB s p M then
      for x in w.uThings do
        if readsB s M x != readsB t M x then return some s!"her read from {layerText M} at {thingText x}"
    for y in w.uThings do
      if mayB s p .see M y && saysB s M y != saysB t M y then return some s!"what {layerText M} says at {thingText y}, which she may see"
      for dd in deeds do
        if mayB s p dd M y != mayB t p dd M y then return some s!"whether she may {dText dd} {thingText y} of {layerText M}"
  for e in allEntries s ++ allEntries t do
    if shownB s p e.act != shownB t p e.act then return some s!"whether she is shown [{actText e.act}]"
  for a in dedup (probes w s ++ probes w t) do
    let counts := !mended || a.named.all (fun b => onLine s b == onLine t b)
    if a.who == p && counts && judge w.code s a != judge w.code t a then return some s!"the verdict on her act [{actText a}]"
  return none

def hiddenFor (p : Party) (L : Layer) (a : Act) : Bool :=
  a.line == L && a.who != p && a.asks.isNone && a.replies.isNone && a.named.all (·.who != p)

/-- `ToldTo`: an act on the layer's line, sent by another, that is an ask or
names an ask of hers. -/
def toldTo (p : Party) (L : Layer) (a : Act) : Bool :=
  a.line == L && a.who != p && (a.isAsk || a.named.any (fun q => q.isAsk && q.who == p))

/-- `ToldAlike`, for the two ways on the search compares: `pairs` maps each
place of the first to its place in the second. -/
def toldAlike (w : World) (c h1 h2 : List Act) (pairs : List (Nat × Nat)) (p : Party) (L : Layer) : Bool :=
  pairs.all fun (i, j) => match h1[i]? with
    | some a => !toldTo p L a ||
        judge w.code (runH w.code (c ++ h1.take i)) a == judge w.code (runH w.code (c ++ h2.take j)) a
    | none => true

def mayNothing (w : World) (s : St) (p : Party) (L : Layer) : Bool :=
  deeds.all fun dd => w.uThings.all fun x => !mayB s p dd L x

def along (w : World) (c h : List Act) (p : Party) (L : Layer) : Bool := Id.run do
  let mut s := runH w.code c
  if !mayNothing w s p L then return false
  for a in h do
    s := step w.code s a
    if !mayNothing w s p L then return false
  return true

/-- Which hidden acts the search takes away from a history: each one alone,
each two (when there are at most four), and all of them. -/
def removals (hid : List Nat) : List (List Nat) :=
  let singles := hid.map (fun i => [i])
  let twos := if hid.length ≤ 4 then subsetsOf 2 hid else []
  dedup (singles ++ twos ++ (if 2 ≤ hid.length then [hid] else []))

/-- `NothingExposed`, in three forms over the same pairs of ways on: as it
stood before X125's mend; X125's form (both ways on causal, and the verdict
rule), without `ToldAlike`; and the sentence as it stands (with `ToldAlike`).
A history is compared with the same history with some of its hidden acts
taken away, at any places (`removals`). -/
def nothingExposed (w : World) : IO Unit := do
  let ls := pairStates w
  let names : Array String := #["NothingExposed, as before the mend (X125)",
    "NothingExposed, X125's form without ToldAlike (X133)", "NothingExposed"]
  let mut checked := 0
  let mut met : Array Nat := #[0, 0, 0]
  let mut found : Array (Option (String × String)) := #[none, none, none]
  for layer in ls do
    if found.all (·.isSome) then break
    for (_, h) in layer do
      let full := w.pre ++ h
      for p in w.parties ++ [stranger] do
        for L in w.uLayers birth do
          let hid := (List.range full.length).filter (fun k => match full[k]? with
            | some a => hiddenFor p L a
            | none => false)
          if hid.isEmpty then continue
          checked := checked + 1
          for S in removals hid do
            let i0 := S.foldl min full.length
            let c := full.take i0
            let h1 := full.drop i0
            let keptIdx := (List.range h1.length).filter (fun k => !S.contains (k + i0))
            let h2 := keptIdx.filterMap (fun k => h1[k]?)
            let prs := keptIdx.zip (List.range keptIdx.length)
            if !(along w c h1 p L && along w c h2 p L) then continue
            let cz := causal (c ++ h1) true && causal (c ++ h2) true
            let told := cz && toldAlike w c h1 h2 prs p L
            let s := runH w.code (c ++ h1)
            let t := runH w.code (c ++ h2)
            for v in [0, 1, 2] do
              let inForm := v == 0 || (v == 1 && cz) || (v == 2 && told)
              if !inForm || found[v]!.isSome then continue
              met := met.set! v (met[v]! + 1)
              if let some m := seesSameDiff w p s t (v != 0) then
                found := found.set! v (some (s!"{runText w.code birth (c ++ h1)}  AND  {runText w.code birth (c ++ h2)}",
                  s!"{partyText p} may do nothing in {layerText L} along both, and can tell them apart by {m}"))
  for v in [0, 1, 2] do
    report names[v]! w.name found[v]! checked met[v]! (ls.size - 1)

/-! ## Judged at its point -/

/-- Acts of other layers than G, probed for `JudgedAtItsPoint`: every
candidate of the world's kinds and of every kind, on every layer of the
universe but G, and a bring-up to each act of G's line. -/
def jProbes (w : World) (s : St) : List Act :=
  let Ls := (w.uLayers s).filter (· != .ground)
  let w' : World := { w with layers := Ls, kinds := [.write, .write2, .give, .lend, .letIn, .endHolding,
    .setNumber, .close, .leave, .rest, .ask, .letAnswer, .endMay] }
  let gl := (s.get .ground).line
  let ups := (w.parties.flatMap fun p => Ls.flatMap fun L =>
    (dedup (gl.map (·.act))).map fun b => Act.bringUp p L b)
  (candidates w' s ++ ups).filter (·.line != .ground)

/-- The lines of every layer but G: the acts, heard or refused (a line is
its acts; the verdicts are not part of it). -/
def linesKey (s : St) : UInt64 :=
  hash ((s.layers.filter (fun e => e.1 != .ground && !e.2.line.isEmpty)).map (fun e => (e.1, e.2.line.map (·.act))))

def sameLinesButGround (w : World) (s t : St) : Bool :=
  (layersOf w s t).all fun L => L == .ground || recordOf s L == recordOf t L

/-- `SameButGround` as the old form of the sentence asked it: in every layer
but G the same lines, sayings, "may"s, holders, number, answerers and
resting; and the same here. Read over the world's universe. -/
def sameButGroundAnswers (w : World) (s t : St) : Bool :=
  let ps := dedup (partiesOf w s ++ partiesOf w t)
  s.here == t.here && (layersOf w s t).all fun M => M == .ground ||
    (recordOf s M == recordOf t M && (s.get M).below == (t.get M).below &&
      (s.get M).number == (t.get M).number &&
      w.uThings.all (fun x => saysB s M x == saysB t M x) &&
      ps.all (fun p => holdsB s p M == holdsB t p M && answersForB s p M == answersForB t p M &&
        deeds.all (fun dd => w.uThings.all (fun x => mayB s p dd M x == mayB t p dd M x))))

/-- `JudgedAtItsPoint` in two forms over the states of a world, paired when
their lines are the same on every layer but G: the sentence as it stands
(two causal histories from the first start with the same line on every layer
but G, X140), and as it stood (two states that `SameButGround` pairs). -/
def judgedAtItsPoint (w : World) : IO Unit := do
  let ls := statesOf w
  let mut groups : HashMap UInt64 (Array (St × List Act)) := {}
  for layer in ls do
    for (s, h) in layer do
      groups := groups.insert (linesKey s) ((groups.getD (linesKey s) #[]).push (s, h))
  let mut checked := 0
  let mut met : Array Nat := #[0, 0]
  let mut found : Array (Option (String × String)) := #[none, none]
  for (_, g) in groups.toList do
    if found.all (·.isSome) then break
    if g.size < 2 then continue
    let mut pairsHere := 0
    for i in [0:g.size] do
      for j in [i+1:g.size] do
        if found.all (·.isSome) || pairsHere ≥ 400 then break
        pairsHere := pairsHere + 1
        let (s, hs) := g[i]!
        let (t, ht) := g[j]!
        let formNow := sameLinesButGround w s t && causal (w.pre ++ hs) true && causal (w.pre ++ ht) true
        let formOld := sameButGroundAnswers w s t
        if !formNow && !formOld then continue
        for a in dedup (jProbes w s ++ jProbes w t) do
          checked := checked + 1
          let ja := judgedAtL s a.line
          let jt := judgedAtL t a.line
          let gs := (recordOf s .ground).length
          let gt := (recordOf t .ground).length
          if !(decide (ja ≤ gs) && decide (jt ≤ gt)) then continue
          if !w.uThings.all (fun x => saidAtB s .ground ja x == saidAtB t .ground jt x) then continue
          if !a.named.all (fun b => b.line != .ground || (recordOf s .ground).contains b == (recordOf t .ground).contains b) then continue
          let differs := judge w.code s a != judge w.code t a
          for (v, inForm) in [(0, formNow), (1, formOld)] do
            if !inForm || found[v]!.isSome then continue
            met := met.set! v (met[v]! + 1)
            if differs then
              found := found.set! v (some (s!"{runText w.code birth (w.pre ++ hs)}  AND  {runText w.code birth (w.pre ++ ht)}, then [{actText a}]",
                s!"G said the same at the act's point {ja}, and the act is {if judge w.code s a then "heard" else "refused"} after the first and {if judge w.code t a then "heard" else "refused"} after the second"))
  report "JudgedAtItsPoint" w.name found[0]! checked met[0]! (ls.size - 1)
  report "JudgedAtItsPoint, as before the mend (X140)" w.name found[1]! checked met[1]! (ls.size - 1)

/-! ## The two witnesses -/

def gb : Thing := .bound
def b3 : Act := .write p0 .ground [(x0, .value 1)]
def dapS : List Act := [.write p0 .ground [(gb, .value 2)], b3, .write p0 .ground [(gb, .value 2)] 1, .bringUp p0 (.own p0) b3]
def dapT : List Act := [.write p0 .ground [(gb, .value 1)], b3, .write p0 .ground [(gb, .value 2)] 1, .bringUp p0 (.own p0) b3]
def dapA : Act := .write p0 (.own p0) [(x0, .value 1), (x1, .value 1)]

def witnessWorld : World := { World.resting with name := "witness", persons := [p0, p1], borrowers := [] }

/-- `DifferOnlyAtThePoint s t a bound`, over the witness world's universe. -/
def differOnlyAtThePoint (w : World) (s t : St) (a : Act) : List (String × Bool) :=
  let Ls := layersOf w s t
  let ps := dedup (partiesOf w s ++ partiesOf w t)
  let xs := w.uThings
  let ja := judgedAtL s a.line
  let jt := judgedAtL t a.line
  let n := max (recordOf s .ground).length (recordOf t .ground).length
  [("the same in every layer but G, and the same here",
      s.here == t.here && Ls.all fun L => L == .ground || (recordOf s L == recordOf t L && layerDiff w s t L == none)),
   ("G says the same now", xs.all fun y => saysB s .ground y == saysB t .ground y),
   ("G said differently at the bound at the act's point", saidAtB s .ground ja .bound != saidAtB t .ground jt .bound),
   ("G said the same at every other thing at every point",
      (List.range (n + 1)).all fun k => xs.all fun y => y == .bound || saidAtB s .ground k y == saidAtB t .ground k y),
   ("every read the same", Ls.all fun M => xs.all fun y => readsB s M y == readsB t M y),
   ("the same may, holders, number and answerers in G, and whence every may",
      layerDiff w s t .ground == none),
   ("every act judged at the same point", Ls.all fun L => judgedAtL s L == judgedAtL t L),
   ("decides by the bound", true),
   ("the act is on another layer's line", a.line != .ground),
   ("the act is heard in the first", judge code0 s a),
   ("the act is refused in the second", !judge code0 t a)]

def ronlyS : List Act := [.write p0 .ground [(gb, .value 2)]]
def ronlyT : List Act := [.write p0 .ground [(gb, .value 1)]]
def ronlyA : Act := .write p0 .ground [(x0, .value 1), (x1, .value 1)]

/-- `DifferOnlyAt s t G bound`. -/
def differOnlyAt (w : World) (s t : St) : List (String × Bool) :=
  let Ls := layersOf w s t
  let xs := w.uThings
  [("G says differently at the bound", saysB s .ground .bound != saysB t .ground .bound),
   ("every other saying the same", Ls.all fun M => xs.all fun y => (M == .ground && y == .bound) || saysB s M y == saysB t M y),
   ("every layer the same in may, whence, lent, below, holders, number, answerers",
      Ls.all fun M => match layerDiff w s t M with
        | none => true
        | some m => M == .ground && m.startsWith "what G says at bound"),
   ("the same here", s.here == t.here),
   ("every read the same at every other thing", Ls.all fun M => xs.all fun y => y == .bound || readsB s M y == readsB t M y),
   ("every other line the same", Ls.all fun M => M == .ground || recordOf s M == recordOf t M),
   ("every act judged at the same point", Ls.all fun L => judgedAtL s L == judgedAtL t L),
   ("the act is heard in the first", judge code0 s ronlyA),
   ("the act is refused in the second", !judge code0 t ronlyA)]

def witnesses : IO Unit := do
  let w := witnessWorld
  let s := runH code0 dapS
  let t := runH code0 dapT
  let r := differOnlyAtThePoint w s t dapA
  let ok := r.all (·.2)
  IO.println s!"DecidesAtThePoint [witness]: {if ok then "HOLDS" else "NOT SHOWN"}: {runText code0 birth dapS}  AND  {runText code0 birth dapT}, then [{actText dapA}]"
  for (d, b) in r do IO.println s!"  [{if b then "ok" else "FAILS"}] {d}"
  let s2 := runH code0 ronlyS
  let t2 := runH code0 ronlyT
  let r2 := differOnlyAt w s2 t2
  let ok2 := r2.all (·.2)
  IO.println s!"CanBeMadeToDecideBy [witness, ReallyDecidesBy G bound]: {if ok2 then "HOLDS" else "NOT SHOWN"}: {runText code0 birth ronlyS}  AND  {runText code0 birth ronlyT}, then [{actText ronlyA}]; that the inside can always change it is DecidedByIsData's check"
  for (d, b) in r2 do IO.println s!"  [{if b then "ok" else "FAILS"}] {d}"

def runPairs (only : String → Bool) (ws : List World := World.all) : IO Unit := do
  for w in ws do
    if only "SameInAnyOrder" then
      sameInAnyOrder w (fromStart := true)
    if only "NothingByName" then nothingByName w
    if only "NothingExposed" then nothingExposed w
    if only "JudgedAtItsPoint" then judgedAtItsPoint w
  if only "DecidesAtThePoint" || only "CanBeMadeToDecideBy" then witnesses

end Softland.M1.Pairs
