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
  /-- The ids the world's acts carry (d5): 0 only, unless the world is about
  saying the same thing twice. -/
  ids : List Nat := [0]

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
    for p in ps do for L in w.layers do for q in ps do for dd in w.deeds do for o in overs w do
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
        for b in dedup ((s.get B).line.map (·.act)) do
          out := out.push (.stay p L B b)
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
    let gacts := dedup ((s.get .ground).line.map (·.act))
    for p in ps do for L in w.layers do
      if L != .ground then
        for b in gacts do out := out.push (.bringUp p L b)
  if w.has .extra then
    for p in ps do for L in w.layers do out := out.push (.extra p L)
  return dedup ((out.toList.filter (insideB w.code)).flatMap (fun a => w.ids.map a.withId))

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
  pre := [.enter p1, .enter p2, .enter p3, .make p0 (.made 0),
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
  pre := [.enter p1]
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
  pre := [.enter p1, .enter p2, .voice p0 .ground (.letIn p1)]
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
answers for it, an agent let answer, a refused act raised. (d4: the agent is
here from the first start; the world's `pre` no longer enters it.) -/
def road : World where
  name := "road"
  pre := [.enter p1, .enter p2, .give p0 (.own p0) p1 .see none, .write p1 (.own p0) [(x0, .value 1)]]
  persons := [p0, p1, p2]
  borrowers := [g0]
  layers := [.ground, .own p0, .own p1]
  things := [x0]
  vals := [1]
  kinds := [.ask, .askAbout, .reply, .replyCode, .letAnswer]
  depth := 3
  canDepth := 2

/-- **Entering and first acts**: persons who are not here, an agent (here from
the first start; its entry is sent and refused), made layers nobody has
started, and a stranger's act on the line of a layer that nobody has started
(sent whether heard or not). -/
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

/-- **The road mixed with holders (X126)**: three persons hold G, p3 has put
an ask to G, and the holders can end one another; an agent can be let answer
by a lend. Who is shown the ask after a holder who was shown it is ended. -/
def roadHolders : World where
  name := "roadHolders"
  pre := [.enter p1, .enter p2, .enter p3, .voice p0 .ground (.letIn p1),
    .voice p0 .ground (.letIn p2), .voice p1 .ground (.letIn p2), .ask p3 .ground]
  persons := [p0, p1, p2, p3]
  borrowers := [g0]
  layers := [.ground]
  things := [x0]
  vals := [1]
  kinds := [.endHolding, .ask, .reply, .lend, .askAbout]
  deeds := [.change]
  overAll := false
  depth := 3
  canDepth := 2

/-- **A repeated act on G's line (X127, X137)**: p0 says x0=1, then 2, then
sends the first act again. On d5 the second sending is refused, and kept on
G's line, which so ends with an act it already had. own(p1) and made0 rest on
G; stays and bring-ups name any act of G's line. -/
def repeatG : World where
  name := "repeatG"
  pre := [.enter p1, .write p0 .ground [(x0, .value 1)], .write p0 .ground [(x0, .value 2)],
    .write p0 .ground [(x0, .value 1)], .make p0 (.made 0)]
  persons := [p0, p1]
  borrowers := []
  layers := [.ground, .own p1, .made 0]
  things := [x0]
  vals := [1, 2]
  kinds := [.write, .rest, .stay, .bringUp]
  depth := 3
  canDepth := 2

/-- **An agent that may give (d4: whoever has the deed and may give, gives)**:
p0 has lent agent0 the giving and the changing of every thing of G; agent0
gives to persons, to the run and to itself. -/
def agentGives : World where
  name := "agentGives"
  pre := [.enter p1, .lend p0 .ground g0 .give none, .lend p0 .ground g0 .change none]
  persons := [p0, p1]
  borrowers := [g0, r0]
  layers := [.ground]
  things := [x0]
  vals := [1]
  kinds := [.give, .lend, .endMay, .write]
  deeds := [.change, .give]
  overAll := false
  depth := 3
  canDepth := 2

/-- **A person who has not entered, named in a give and a let-in**: p2 has
not entered; gives to p2 and let-ins of p2 are sent before and after her
entry. -/
def unentered : World where
  name := "unentered"
  pre := [.enter p1, .voice p0 .ground (.letIn p1)]
  persons := [p0, p1, p2]
  borrowers := []
  layers := [.ground]
  things := [x0]
  vals := [1]
  kinds := [.enter, .give, .letIn, .endHolding]
  deeds := [.change]
  overAll := false
  depth := 3
  canDepth := 2

/-- **A closed layer** (not in the brief; added for the corrected second bullet
of d4: a closed layer is not a layer before its start): made0 is held by p0
and p1, agent0 answers for it, p2 has put an ask to it; its holders can close
it, and seeing can be lent and asks replied to after the close. -/
def closing : World where
  name := "closing"
  pre := [.enter p1, .enter p2, .make p0 (.made 0), .voice p0 (.made 0) (.letIn p1),
    .letAnswer p0 (.made 0) g0, .ask p2 (.made 0)]
  persons := [p0, p1, p2]
  borrowers := [g0]
  layers := [.made 0]
  things := [x0]
  vals := [1]
  kinds := [.close, .lend, .reply, .ask, .endMay]
  deeds := [.see]
  overAll := false
  depth := 3
  canDepth := 2

/-- **X140, judged at its point**: p1 gives p3 the changing of x0 of her own
layer and then of every thing of it, with p3's entry before both or between
them (the first give then refused). The two states have the same lines. -/
def x140 : World where
  name := "x140"
  pre := [.enter p1]
  persons := [p1, p3]
  borrowers := []
  layers := [.own p1]
  things := [x0]
  vals := [1]
  kinds := [.enter, .give, .endMay]
  deeds := [.change]
  extra := [.give p1 (.own p1) p3 .change (some x0)]
  depth := 3
  canDepth := 1

/-- **X133, told by the layer's own line**: p1 has made made0 and p2 has asked
it; p1 can let agent0 answer, and agent0 can reply. -/
def x133 : World where
  name := "x133"
  pre := [.enter p1, .make p1 (.made 0), .enter p2, .ask p2 (.made 0)]
  persons := [p1, p2]
  borrowers := [g0]
  layers := [.made 0]
  things := [x0]
  vals := [1]
  kinds := [.letAnswer, .reply]
  depth := 2
  canDepth := 2

/-- **X138, the lend-back, the builder's history**: p0 gave agent0 the giving
of x0 of G, agent0 gave it to p1, p1 lent it back; agent0 can end its own. -/
def lendBack : World where
  name := "lendBack"
  pre := [.enter p1, .give p0 .ground g0 .give (some x0), .give g0 .ground p1 .give (some x0),
    .lend p1 .ground g0 .give (some x0)]
  persons := [p0, p1]
  borrowers := [g0]
  layers := [.ground]
  things := [x0]
  vals := [1]
  kinds := [.endMay, .give, .lend]
  deeds := [.give]
  overAll := false
  depth := 2
  canDepth := 2

/-- **X138, the lend-back, the maths side's six acts**: p2 lent agent0 the
seeing of x0 of G; p0 lent it the changing and the giving of every thing;
agent0 gave p2 the changing of every thing; agent0 can end its own. -/
def lendBack6 : World where
  name := "lendBack6"
  pre := [.enter p2, .lend p2 .ground g0 .see (some x0), .lend p0 .ground g0 .change none,
    .lend p0 .ground g0 .give none, .give g0 .ground p2 .change none]
  persons := [p0, p2]
  borrowers := [g0]
  layers := [.ground]
  things := [x0]
  vals := [1]
  kinds := [.endMay, .write]
  depth := 2
  canDepth := 2

/-- **X139, a holder given something**: p0 lent agent0 the giving of x0 of G,
agent0 gave p1 the seeing of x0; p0 can let p1 in and leave. -/
def x139 : World where
  name := "x139"
  pre := [.enter p1, .lend p0 .ground g0 .give (some x0), .give g0 .ground p1 .see (some x0)]
  persons := [p0, p1]
  borrowers := [g0]
  layers := [.ground]
  things := [x0]
  vals := [1]
  kinds := [.letIn, .leave, .endMay, .give, .lend]
  deeds := [.see, .give]
  overAll := false
  depth := 3
  canDepth := 2

/-- **The same words twice**: every act can be sent with id 0 or 1, so the
same words go on a line as two acts, and one act can be sent a second time
(refused). own(p1) rests on G and can stay at, or be brought up to, any act of
G's line. -/
def twice : World where
  name := "twice"
  pre := [.enter p1]
  persons := [p0, p1]
  borrowers := []
  layers := [.ground, .own p1]
  things := [x0]
  vals := [1]
  kinds := [.write, .stay, .bringUp, .rest]
  ids := [0, 1]
  depth := 3
  canDepth := 2

/-- **A voice of a holder who is ended and let in again**: made0 is held by
p0, p1 and p2 (number 2); p1's voice to let p3 in is open; p0 and p2 have
ended p1's holding. They can let p1 in again (ids 0 and 1, since p0's let-in
of p1 is on the line already). -/
def voiceAgain : World where
  name := "voiceAgain"
  pre := [.enter p1, .enter p2, .enter p3, .make p0 (.made 0), .voice p0 (.made 0) (.letIn p1),
    .voice p0 (.made 0) (.letIn p2), .voice p1 (.made 0) (.letIn p2), .voice p1 (.made 0) (.letIn p3),
    .voice p0 (.made 0) (.endHolding p1), .voice p2 (.made 0) (.endHolding p1)]
  persons := [p0, p1, p2, p3]
  borrowers := []
  layers := [.made 0]
  things := [x0]
  vals := [1]
  kinds := [.letIn, .endHolding]
  ids := [0, 1]
  depth := 3
  canDepth := 2

/-- **The number lowered** (added after the d4 run, in which no world could
lower a number): made0 is held by p0 and p1 with its number raised to 3; its
holders can set it to 2 or 4, let p2 in and end one another. -/
def numberDown : World where
  name := "numberDown"
  pre := [.enter p1, .enter p2, .make p0 (.made 0), .voice p0 (.made 0) (.letIn p1),
    .voice p0 (.made 0) (.setNumber 3), .voice p1 (.made 0) (.setNumber 3)]
  persons := [p0, p1, p2]
  borrowers := []
  layers := [.made 0]
  things := [x0]
  vals := [1]
  numbers := [2, 4]
  kinds := [.setNumber, .letIn, .endHolding, .close]
  depth := 4
  canDepth := 2

def all : List World := [holders, ground, lending, resting, road, entering, roadHolders, repeatG,
  agentGives, unentered, closing, x140, x133, lendBack, lendBack6, x139, twice, voiceAgain]

/-- Worlds run on their own (`m1 world NAME`), not in `m1 all`. -/
def more : List World := [numberDown]

end Softland.M1.World
