import Softland.M1.Walks

/-!
# Small worlds for searching M1

A world names the parties that send acts, the layers and things the acts are
about, a history from the first start after which the search begins (`pre`),
and which kinds of act are sent. From each state the world sends every act of
its kinds over its names that is heard, and the acts of `extra` whether heard
or not. The types of M1 are not finite; a world is a finite list of acts over
them.

The "for every" of a sentence is checked over the world's universe: its
parties, a person who never enters (`stranger`), the software's name and
whoever deploys; its layers, G, K, every universe party's own layer and every
layer the state has touched; its things, the bound, and one plain thing that no
act of any world names (`fresh`).
-/

namespace Softland.M1.World

open Softland.M1

/-- The kinds of act a world can send. -/
inductive K where
  | enter | write | write2 | give | lend | endMay
  | letIn | endHolding | setNumber | close | leave | make
  | rest | stay | ask | askAbout | reply | replyCode | letAnswer | bringUp | extra
  deriving DecidableEq, Repr, Inhabited

structure World where
  name : String
  pre : List Act
  persons : List Party
  borrowers : List Party
  /-- The layers acts are put on and name. -/
  layers : List Layer
  /-- The made layers that a make names. -/
  made : List Layer := []
  things : List Thing
  vals : List Nat
  numbers : List Nat := [3]
  kinds : List K
  /-- Acts sent at every state, heard or refused. -/
  extra : List Act := []
  /-- The deeds that a give or a lend names. -/
  deeds : List D := [.see, .change, .give]
  /-- Give and lend over every thing too. -/
  overAll : Bool := true
  depth : Nat
  /-- The depth of the states from which the "can" sentences are searched. -/
  canDepth : Nat := 2
  /-- How many acts a "can" may take, when no one-act witness reaches it. -/
  canSearch : Nat := 2
  /-- The depth of the histories that the sentences over pairs of histories
  take. -/
  pairDepth : Nat := 3
  code : Code := code0

def stranger : Party := ⟨.person, 9⟩
def software : Party := ⟨.software, 0⟩
def fresh : Thing := .plain 9

def World.parties (w : World) : List Party := w.persons ++ w.borrowers

def World.uParties (w : World) : List Party := dedup (w.parties ++ [firstPerson, stranger, software, deployer])

def World.uThings (w : World) : List Thing := dedup (.bound :: w.things ++ [fresh])

def World.uLayers (w : World) (s : St) : List Layer :=
  dedup (w.layers ++ [.ground, .code] ++ (w.uParties.map Layer.own) ++ (s.layers.map (·.1)) ++ [.made 9])

def World.has (w : World) (k : K) : Bool := w.kinds.contains k

/-- Every act on the lines of the state. -/
def allEntries (s : St) : List Entry := s.layers.flatMap (fun e => e.2.line)

def asksOnRecord (s : St) : List Act := dedup ((allEntries s).filterMap (fun e => if e.act.isAsk then some e.act else none))

def overs (w : World) : List (Option Thing) := (w.things.map some) ++ (if w.overAll then [none] else [])

def vals (w : World) : List S := (w.vals.map S.value) ++ [.retract, .silent]

/-- The candidate acts from a state: every act of the world's kinds over its
names, heard or not. -/
def candidates (w : World) (s : St) : List Act := Id.run do
  let ps := w.parties
  let mut out : Array Act := #[]
  if w.has .enter then
    for p in ps do out := out.push (.enter p)
  if w.has .write then
    for p in ps do for L in w.layers do for x in w.things do for v in vals w do
      out := out.push (.write p L [(x, v)])
  if w.has .write2 then
    for p in ps do for L in w.layers do
      match w.things, w.vals with
      | x :: y :: _, v :: _ => out := out.push (.write p L [(x, .value v), (y, .value v)])
      | _, _ => pure ()
  if w.has .give then
    for p in w.persons do for L in w.layers do for q in ps do for dd in w.deeds do for o in overs w do
      out := out.push (.give p L q dd o)
  if w.has .lend then
    for p in ps do for L in w.layers do for q in w.borrowers do for dd in w.deeds do for o in overs w do
      out := out.push (.lend p L q dd o)
  if w.has .endMay then
    for p in ps do for L in w.layers do for g in (s.get L).grants do
      out := out.push (.endMay p L g.to g.deed g.over g.src)
  for p in w.persons do
    for L in w.layers do
      if w.has .letIn then for q in w.persons do out := out.push (.voice p L (.letIn q))
      if w.has .endHolding then for q in w.persons do out := out.push (.voice p L (.endHolding q))
      if w.has .setNumber then for n in w.numbers do out := out.push (.voice p L (.setNumber n))
      if w.has .close then out := out.push (.close p L)
      if w.has .leave then out := out.push (.leave p L)
  if w.has .make then
    for p in w.persons do for L in w.made do out := out.push (.make p L)
  if w.has .rest then
    for p in ps do for L in w.layers do for B in w.layers do
      if L != B then
        out := out.push (.restOn p L B)
        out := out.push (.stopResting p L B)
        out := out.push (.follow p L B)
  if w.has .stay then
    for p in ps do for L in w.layers do
      for (B, _) in (s.get L).below do
        let line := (s.get B).line
        let mut i := 0
        for e in line do
          i := i + 1
          out := out.push (.stay p L B e.act i)
  if w.has .ask then
    for p in ps do for L in w.layers ++ [.code] do out := out.push (.ask p L)
  if w.has .askAbout then
    let asks := asksOnRecord s
    for p in ps do
      for L in w.layers ++ [.code] do
        for b in asks do out := out.push (.askAbout p L b)
        for e in (s.get L).line do
          if !e.heard && e.act.who == p then out := out.push (.askAbout p L e.act)
  if w.has .reply then
    for p in ps do for q in asksOnRecord s do
      match q.asks with
      | some L =>
        out := out.push (.reply p L q (.there L (w.things.headD fresh)))
        out := out.push (.reply p L q (.makeHere L))
        out := out.push (.reply p L q .needsCode)
      | none => pure ()
  if w.has .replyCode then
    let asks := asksOnRecord s
    for p in ps do for q in asks do
      if q.asks == some .ground then
        for b in asks do
          if b.asks == some .code && b.named.contains q then out := out.push (.replyCode p .ground q b)
  if w.has .letAnswer then
    for p in w.persons do for L in w.layers do for g in w.borrowers do
      if g.kind == .agent then out := out.push (.letAnswer p L g)
  if w.has .bringUp then
    let gl := (s.get .ground).line
    let n := gl.length
    for p in ps do for L in w.layers do
      if L != .ground then
        match gl.getLast? with
        | some e => out := out.push (.bringUp p L e.act n)
        | none => pure ()
  if w.has .extra then
    for p in ps do for L in w.layers do out := out.push (.extra p L)
  return out.toList.filter (insideB w.code)

/-- The acts the search sends from a state: the heard candidates, and the
world's extra acts. -/
def expand (w : World) (s : St) : List Act :=
  (candidates w s).filter (judge w.code s) ++ w.extra.filter (insideB w.code)

/-- The acts probed at each state for the "each act" sentences: every
candidate, heard or refused, and the extra acts. -/
def probes (w : World) (s : St) : List Act := candidates w s ++ w.extra.filter (insideB w.code)

def World.start (w : World) : St := runH w.code w.pre

/-! ## The worlds -/

open Softland.M1 in
/-- **Holders and the number**: four persons, an agent and a run around the
holders of one layer and its number. made0 is held by p0, p1 and p2; p3 is a
friend of p0; every act that touches the holders is sent. -/
def holders : World where
  name := "holders"
  pre := [.enter p1, .enter p2, .enter p3, .enter g0, .enter r0, .make p0 (.made 0),
    .voice p0 (.made 0) (.letIn p1), .voice p0 (.made 0) (.letIn p2), .voice p1 (.made 0) (.letIn p2)]
  persons := [p0, p1, p2, p3]
  borrowers := [g0, r0]
  layers := [.made 0]
  things := [x0]
  vals := [1]
  numbers := [3]
  kinds := [.letIn, .endHolding, .setNumber, .close, .leave]
  extra := [.lend p0 (.made 0) g0 .change none, .lend p1 (.made 0) g0 .change none]
  depth := 4
  canDepth := 2

/-- **G's holders**: who holds G, who answers for it, and who is let in from
outside; p1 is here, p2 and p3 are not. -/
def ground : World where
  name := "ground"
  pre := [.enter p1, .enter g0]
  persons := [p0, p1, p2]
  borrowers := [g0]
  layers := [.ground]
  things := [x0]
  vals := [1]
  numbers := [3]
  kinds := [.letIn, .endHolding, .setNumber, .leave, .give, .lend, .endMay, .write]
  deeds := [.change, .give]
  overAll := false
  depth := 3
  canDepth := 2

/-- **Giving, lending and ending**: a chain of lends three long (p0 to agent0
to agent1 to run0), an agent with lends from two persons, and the ends. -/
def lending : World where
  name := "lending"
  pre := [.enter p1, .enter p2, .enter g0, .enter g1, .enter r0, .voice p0 .ground (.letIn p1)]
  persons := [p0, p1, p2]
  borrowers := [g0, g1, r0]
  layers := [.ground]
  things := [x0]
  vals := [1]
  kinds := [.give, .lend, .endMay, .write, .endHolding, .leave]
  deeds := [.change, .give]
  overAll := false
  depth := 3
  canDepth := 2

/-- **Resting, staying, un-saying and the bound**: own(p1) rests on made0,
which rests on G; G's bound can be set; a two-thing write tests it. -/
def resting : World where
  name := "resting"
  pre := [.enter p1, .make p0 (.made 0), .give p0 (.made 0) p1 .see none, .restOn p1 (.own p1) (.made 0),
    .write p0 (.made 0) [(x0, .value 1)]]
  persons := [p0, p1]
  borrowers := []
  layers := [.ground, .made 0, .own p1]
  things := [x0, .bound]
  vals := [1, 2]
  kinds := [.write, .write2, .rest, .stay, .bringUp]
  depth := 3
  canDepth := 1

/-- **The road**: asks, an ask passed down twice, replies, K and whoever
answers for it, an agent let answer, a refused act raised. -/
def road : World where
  name := "road"
  pre := [.enter p1, .enter p2, .enter g0, .give p0 (.own p0) p1 .see none, .write p1 (.own p0) [(x0, .value 1)]]
  persons := [p0, p1, p2]
  borrowers := [g0]
  layers := [.ground, .own p0, .own p1]
  things := [x0]
  vals := [1]
  kinds := [.ask, .askAbout, .reply, .replyCode, .letAnswer]
  depth := 3
  canDepth := 2

/-- **Entering and first acts**: persons and an agent who are not here, made
layers nobody has started, and a stranger's act on the line of a layer that
nobody has started (sent whether heard or not). -/
def entering : World where
  name := "entering"
  pre := []
  persons := [p0, p1, p2]
  borrowers := [g0]
  layers := [.made 0, .own p1]
  made := [.made 0]
  things := [x0]
  vals := [1]
  kinds := [.enter, .make, .write, .give, .lend, .ask]
  deeds := [.see, .change]
  overAll := false
  extra := [.write p2 (.made 0) [(x0, .value 1)], .write p2 (.own p1) [(x0, .value 1)]]
  depth := 3
  canDepth := 2

def all : List World := [holders, ground, lending, resting, road, entering]

end Softland.M1.World
