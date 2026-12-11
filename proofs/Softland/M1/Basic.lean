import Softland.Machine

/-!
# M1: the first mend, as a machine that can be run

RUN 2, 11 December 2026. The design of `proofs/pages/m1.md` at **d5**, built
as that page says. Where the page is silent or loose, the plainest answer that
the sentences allow is taken; each such place is marked **Filled in** below and
listed on `proofs/pages/6-m1-against-the-theory.md`.

What d4 changed from d3 (the page's "What changed from d3"): no verdict looks
at another layer as it is now; a give to a person, a let-in and a making name
her entry; an agent or a run is here from the first start and never enters;
whoever has the deed and may give can give; no give or lend to oneself or to a
holder; an ask is heard whenever its sender is here; a raise can name a heard
act; who is shown an act is read off the lines and who answers now; anyone can
bring a layer up; a stay and a bring-up name an act and no place; in a layer
before its start nothing is heard but its start (asks and bring-ups apart).

What d5 changed from d4 (the page's "What changed from d4"): each act but an
entry and the first start carries an id, and a second sending of an act that
is on its line is refused; an end is refused when anything that falls with it
is a party's the sender borrows from; a given "may" hangs on its giver's deed
and on her right to give, a lent one on its lender's deed; one who is let in
has what she was given there ended, and what she gave from it hangs on her
holding; every ask is heard, from whoever sends it; a voice falls with its
sender's holding.

The types are not finite: any number of persons, agents, runs, layers and
things. A state keeps, for each layer that an act has touched, its line (every
act put to it, heard or refused), what it says, its holders, its number, what
it rests on, its open voices, whether it is closed, who saw it at its close,
its point of G's line, its "may"s given or lent, and the agents that answer
for it; and which persons are here.

No library is used beyond Lean's own. Every function is total and structural,
so that the kernel can run it (the walks are proved by evaluation).
-/

namespace Softland.M1

/-! ## The sorts -/

/-- The kinds of party. -/
inductive PKind where
  | person | agent | run | software | deployer
  deriving DecidableEq, Hashable, Ord, Repr, Inhabited

/-- A party: its kind and a number. The id says its kind and no more. -/
structure Party where
  kind : PKind
  n : Nat
  deriving DecidableEq, Hashable, Ord, Repr, Inhabited

/-- A person, an agent or a run: the parties that send from inside. -/
def Party.insider (p : Party) : Bool :=
  p.kind == .person || p.kind == .agent || p.kind == .run

def Party.isPerson (p : Party) : Bool := p.kind == .person

/-- An agent or a run: it only borrows. -/
def Party.borrows (p : Party) : Bool := p.kind == .agent || p.kind == .run

/-- Whoever deploys. **Filled in**: one party of that kind, the one that
answers for K. -/
def deployer : Party := ⟨.deployer, 0⟩

/-- The person that whoever deploys names at the first start. -/
def firstPerson : Party := ⟨.person, 0⟩

/-- A layer: G, K, the own layer of each party, and layers that a person can
make. -/
inductive Layer where
  | ground
  | code
  | own (p : Party)
  | made (n : Nat)
  deriving DecidableEq, Hashable, Ord, Repr, Inhabited

/-- A thing: the bound (the one thing of G that the software decides by: how
many things one act may say) and plain things. -/
inductive Thing where
  | bound
  | plain (n : Nat)
  deriving DecidableEq, Hashable, Ord, Repr, Inhabited

/-- What a layer says at a thing, as the state keeps it. -/
inductive S where
  | silent
  | value (v : Nat)
  | retract
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- Nearer over farther. -/
def S.over : S → S → S
  | .silent, far => far
  | near, _ => near

/-- The three deeds. -/
inductive D where
  | see | change | give
  deriving DecidableEq, Hashable, Ord, Repr, Inhabited

/-- A voice: what an act says about the layer itself (closing is its own act). -/
inductive Vc where
  | endHolding (p : Party)
  | letIn (p : Party)
  | setNumber (n : Nat)
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- The kinds of reply. -/
inductive RK where
  | there (l : Layer) (x : Thing)
  | makeHere (l : Layer)
  | needsCode
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- **The acts.** The first argument is always the sender. The layer whose line
an act is on is `Act.line`: the layer the act names, except for an entry and an
ask, which are on the sender's own line, and the first start, which is on G's.

An act names another by carrying it (a stay, a raise, a pass-down, a reply, a
bring-up), or, for a give to a person, a let-in and a making, by whom it is
for: see `Act.named`. A stay and a bring-up name an act and no place (d4).

**Each act is sent once** (d5): every act but the first start and an entry
carries an id (`id`, last; 0 where none is given) beside what it says. Two
acts that say the same with different ids are two acts; a second sending of
the same act is refused (`judge`). -/
inductive Act where
  /-- The first start (whoever deploys; never from inside). -/
  | begin (who first : Party) (b0 : Nat)
  /-- Say (`value`), retire (`retract`) and un-say (`silent`), one or more
  things. -/
  | write (who : Party) (L : Layer) (ch : List (Thing × S)) (id : Nat := 0)
  /-- Give a deed over one thing (`some x`) or every thing (`none`). -/
  | give (who : Party) (L : Layer) (q : Party) (dd : D) (over : Option Thing) (id : Nat := 0)
  /-- Lend a deed she has. -/
  | lend (who : Party) (L : Layer) (q : Party) (dd : D) (over : Option Thing) (id : Nat := 0)
  /-- End a "may" that is not a holding: the one given or lent to `q`, of this
  deed and reach, that came from `src`. -/
  | endMay (who : Party) (L : Layer) (q : Party) (dd : D) (over : Option Thing) (src : Party) (id : Nat := 0)
  /-- A voice over the layer itself. -/
  | voice (who : Party) (L : Layer) (v : Vc) (id : Nat := 0)
  /-- The voice "close this layer". -/
  | close (who : Party) (L : Layer) (id : Nat := 0)
  /-- A holder ends her own holding. -/
  | leave (who : Party) (L : Layer) (id : Nat := 0)
  /-- Enter: on the sender's own line. -/
  | enter (who : Party)
  /-- Make a layer that nobody holds. -/
  | make (who : Party) (L : Layer) (id : Nat := 0)
  /-- Make `L` rest on `B`, nearest. -/
  | restOn (who : Party) (L B : Layer) (id : Nat := 0)
  | stopResting (who : Party) (L B : Layer) (id : Nat := 0)
  /-- Make `L` stay at the point just after the first place of act `b` on
  `B`'s line. -/
  | stay (who : Party) (L B : Layer) (b : Act) (id : Nat := 0)
  | follow (who : Party) (L B : Layer) (id : Nat := 0)
  /-- Ask a layer: on the asker's own line. -/
  | ask (who : Party) (L : Layer) (id : Nat := 0)
  /-- Ask a layer, naming an act: an act of hers on that layer's line, heard or
  refused (a raise), or an ask that this one passes down. -/
  | askAbout (who : Party) (L : Layer) (b : Act) (id : Nat := 0)
  /-- Reply on `L`'s line to ask `q`. -/
  | reply (who : Party) (L : Layer) (q : Act) (k : RK) (id : Nat := 0)
  /-- Reply "needs code" on G's line to ask `q`, naming the ask `b` put to K. -/
  | replyCode (who : Party) (L : Layer) (q : Act) (b : Act) (id : Nat := 0)
  /-- Let an agent answer for `L`, lending it the seeing of every thing. -/
  | letAnswer (who : Party) (L : Layer) (g : Party) (id : Nat := 0)
  /-- Bring `L` up to the point just after the first place of act `b` on G's
  line. -/
  | bringUp (who : Party) (L : Layer) (b : Act) (id : Nat := 0)
  /-- The one more kind of act that a deployed code knows (W9). **Filled in**:
  it changes nothing but its line. -/
  | extra (who : Party) (L : Layer) (id : Nat := 0)
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- The bound at the first start. **Filled in**: 2. -/
def bound0 : Nat := 2

/-- The first start's act. -/
def beginAct (first : Party) (b0 : Nat) : Act := .begin deployer first b0

/-- **Her entry**: the act `enter p` on her own line; for the first person, the
first start's act on G's line (she never sends an entry). -/
def entryOf (p : Party) : Act := if p == firstPerson then beginAct firstPerson bound0 else .enter p

namespace Act

def who : Act → Party
  | .begin w _ _ => w
  | .write w _ _ _ => w
  | .give w _ _ _ _ _ => w
  | .lend w _ _ _ _ _ => w
  | .endMay w _ _ _ _ _ _ => w
  | .voice w _ _ _ => w
  | .close w _ _ => w
  | .leave w _ _ => w
  | .enter w => w
  | .make w _ _ => w
  | .restOn w _ _ _ => w
  | .stopResting w _ _ _ => w
  | .stay w _ _ _ _ => w
  | .follow w _ _ _ => w
  | .ask w _ _ => w
  | .askAbout w _ _ _ => w
  | .reply w _ _ _ _ => w
  | .replyCode w _ _ _ _ => w
  | .letAnswer w _ _ _ => w
  | .bringUp w _ _ _ => w
  | .extra w _ _ => w

/-- The act's id (0 for the first start and an entry, which carry none). -/
def ident : Act → Nat
  | .begin .. => 0
  | .enter _ => 0
  | .write _ _ _ i => i
  | .give _ _ _ _ _ i => i
  | .lend _ _ _ _ _ i => i
  | .endMay _ _ _ _ _ _ i => i
  | .voice _ _ _ i => i
  | .close _ _ i => i
  | .leave _ _ i => i
  | .make _ _ i => i
  | .restOn _ _ _ i => i
  | .stopResting _ _ _ i => i
  | .stay _ _ _ _ i => i
  | .follow _ _ _ i => i
  | .ask _ _ i => i
  | .askAbout _ _ _ i => i
  | .reply _ _ _ _ i => i
  | .replyCode _ _ _ _ i => i
  | .letAnswer _ _ _ i => i
  | .bringUp _ _ _ i => i
  | .extra _ _ i => i

/-- The same act with another id (the first start and an entry are left as
they are). -/
def withId (a : Act) (i : Nat) : Act :=
  match a with
  | .begin .. => a
  | .enter _ => a
  | .write w L ch _ => .write w L ch i
  | .give w L q dd o _ => .give w L q dd o i
  | .lend w L q dd o _ => .lend w L q dd o i
  | .endMay w L q dd o src _ => .endMay w L q dd o src i
  | .voice w L v _ => .voice w L v i
  | .close w L _ => .close w L i
  | .leave w L _ => .leave w L i
  | .make w L _ => .make w L i
  | .restOn w L B _ => .restOn w L B i
  | .stopResting w L B _ => .stopResting w L B i
  | .stay w L B b _ => .stay w L B b i
  | .follow w L B _ => .follow w L B i
  | .ask w L _ => .ask w L i
  | .askAbout w L b _ => .askAbout w L b i
  | .reply w L q k _ => .reply w L q k i
  | .replyCode w L q b _ => .replyCode w L q b i
  | .letAnswer w L g _ => .letAnswer w L g i
  | .bringUp w L b _ => .bringUp w L b i
  | .extra w L _ => .extra w L i

/-- The layer whose line the act is put on. -/
def line : Act → Layer
  | .begin _ _ _ => .ground
  | .write _ L _ _ => L
  | .give _ L _ _ _ _ => L
  | .lend _ L _ _ _ _ => L
  | .endMay _ L _ _ _ _ _ => L
  | .voice _ L _ _ => L
  | .close _ L _ => L
  | .leave _ L _ => L
  | .enter w => .own w
  | .make _ L _ => L
  | .restOn _ L _ _ => L
  | .stopResting _ L _ _ => L
  | .stay _ L _ _ _ => L
  | .follow _ L _ _ => L
  | .ask w _ _ => .own w
  | .askAbout w _ _ _ => .own w
  | .reply _ L _ _ _ => L
  | .replyCode _ L _ _ _ => L
  | .letAnswer _ L _ _ => L
  | .bringUp _ L _ _ => L
  | .extra _ L _ => L

/-- The acts this act names. A give to a person, a let-in of a person, and a
making name that person's entry (**Filled in**: by whom they are for, since
her entry is one act that her name fixes; the act need not carry it). -/
def named : Act → List Act
  | .give _ _ q _ _ _ => if q.isPerson then [entryOf q] else []
  | .voice _ _ (.letIn p) _ => if p.isPerson then [entryOf p] else []
  | .make w _ _ => [entryOf w]
  | .stay _ _ _ b _ => [b]
  | .askAbout _ _ b _ => [b]
  | .reply _ _ q _ _ => [q]
  | .replyCode _ _ q b _ => [q, b]
  | .bringUp _ _ b _ => [b]
  | _ => []

/-- If an ask: the layer it is put to. -/
def asks : Act → Option Layer
  | .ask _ L _ => some L
  | .askAbout _ L _ _ => some L
  | _ => none

def isAsk (a : Act) : Bool := a.asks.isSome

/-- If a reply: the ask and the kind. -/
def replies : Act → Option (Act × RK)
  | .reply _ _ q k _ => some (q, k)
  | .replyCode _ _ q _ _ => some (q, .needsCode)
  | _ => none

def closes : Act → Option Layer
  | .close _ L _ => some L
  | _ => none

def voiceOf : Act → Option Vc
  | .voice _ _ v _ => some v
  | _ => none

/-- The layers an ask's chain has been through: for it and each ask above it,
the layer it was put to and the layer whose line it is on. -/
def chain : Act → List Layer
  | .ask w L _ => [L, .own w]
  | .askAbout w L b _ => [L, .own w] ++ (match b with
      | .ask .. => chain b
      | .askAbout .. => chain b
      | _ => [])
  | _ => []

/-- The act that starts a layer: an entry or a making. -/
def startsIt : Act → Bool
  | .enter _ => true
  | .make _ _ _ => true
  | _ => false

/-- A bring-up: heard for every layer. -/
def isBringUp : Act → Bool
  | .bringUp .. => true
  | _ => false

end Act

/-! ## The state -/

/-- One act on a line: the act and its verdict. Who is shown it is not kept
(d4): it is read off the lines and who answers now (`shownTo`). -/
structure Entry where
  act : Act
  heard : Bool
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- One thing a given or lent "may" hangs on: the giver's holding, a rule that
never ends (every party sees G and K; who saw a layer at its close still sees
it), or another given or lent "may" (by the index of the act that made it). -/
inductive Parent where
  | holding
  | rule
  | grant (id : Nat)
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- A "may" given or lent in a layer. `id` is the index, on the layer's line,
of the act that made it. `over = none`: every thing of the layer. -/
structure Grant where
  id : Nat
  to : Party
  deed : D
  over : Option Thing
  src : Party
  lent : Bool
  /-- What it hangs on (d5): for a give, what the giver's deed hangs on and
  what her right to give there hangs on; for a lend, what the lender's deed
  hangs on. It lives while each lives. -/
  hangs : List Parent
  deriving DecidableEq, Hashable, Repr, Inhabited

def Grant.covers (g : Grant) (dd : D) (x : Thing) : Bool :=
  g.deed == dd && (g.over.isNone || g.over == some x)

def Grant.coversAll (g : Grant) (dd : D) : Bool := g.deed == dd && g.over.isNone

def Grant.coversScope (g : Grant) (dd : D) : Option Thing → Bool
  | some x => g.covers dd x
  | none => g.coversAll dd

/-- An open voice. -/
inductive Motion where
  | voice (v : Vc)
  | close
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- What the state keeps of one layer. The default is a layer that no act has
touched: empty line, silent, nobody holds it, number 2, resting on nothing,
judged at the first start's point. -/
structure LS where
  line : List Entry := []
  says : List (Thing × S) := []
  holders : List Party := []
  number : Nat := 2
  below : List (Layer × Option Nat) := []
  motions : List (Party × Motion) := []
  closed : Bool := false
  seers : List Party := []
  point : Nat := 1
  grants : List Grant := []
  answerers : List (Party × Nat) := []
  deriving DecidableEq, Hashable, Repr, Inhabited

/-- The state: each layer that an act has touched, sorted by layer, and which
persons are here, sorted. -/
structure St where
  layers : List (Layer × LS) := []
  here : List Party := []
  deriving DecidableEq, Hashable, Repr, Inhabited

/-! ## Small helpers on lists, all structural -/

def insertL (L : Layer) (ls : LS) : List (Layer × LS) → List (Layer × LS)
  | [] => [(L, ls)]
  | (M, m) :: rest =>
    if L == M then (L, ls) :: rest
    else match compare L M with
      | .lt => (L, ls) :: (M, m) :: rest
      | _ => (M, m) :: insertL L ls rest

def insertP (p : Party) : List Party → List Party
  | [] => [p]
  | q :: rest =>
    if p == q then q :: rest
    else match compare p q with
      | .lt => p :: q :: rest
      | _ => q :: insertP p rest

def sortP : List Party → List Party
  | [] => []
  | p :: rest => insertP p (sortP rest)

def setSays (x : Thing) (v : S) : List (Thing × S) → List (Thing × S)
  | [] => if v == .silent then [] else [(x, v)]
  | (y, w) :: rest =>
    if x == y then (if v == .silent then rest else (x, v) :: rest)
    else match compare x y with
      | .lt => if v == .silent then (y, w) :: rest else (x, v) :: (y, w) :: rest
      | _ => (y, w) :: setSays x v rest

def lookupS : List (Thing × S) → Thing → S
  | [], _ => .silent
  | (y, v) :: rest, x => if y == x then v else lookupS rest x

def applyCh (says : List (Thing × S)) : List (Thing × S) → List (Thing × S)
  | [] => says
  | (x, v) :: rest => applyCh (setSays x v says) rest

def nodupB {α : Type} [BEq α] : List α → Bool
  | [] => true
  | x :: xs => !xs.contains x && nodupB xs

/-- Add to a list unless already there. -/
def addNew {α : Type} [BEq α] (x : α) (l : List α) : List α := if l.contains x then l else l ++ [x]

def dedup {α : Type} [BEq α] (l : List α) : List α := l.foldl (fun acc x => addNew x acc) []

/-- The point just after the first place of the act on the line (`k` counts the
entries passed). -/
def firstPlace (b : Act) : List Entry → Nat → Option Nat
  | [], _ => none
  | e :: rest, k => if e.act == b then some (k + 1) else firstPlace b rest (k + 1)

namespace St

def get (s : St) (L : Layer) : LS :=
  match s.layers.find? (fun e => e.1 == L) with
  | some e => e.2
  | none => {}

def set (s : St) (L : Layer) (ls : LS) : St := { s with layers := insertL L ls s.layers }

def modify (s : St) (L : Layer) (f : LS → LS) : St := s.set L (f (s.get L))

end St

/-! ## Who holds, who is here, who may -/

def holdsB (s : St) (p : Party) (L : Layer) : Bool := (s.get L).holders.contains p

/-- An agent or a run is here from the first start; a person once she has
entered (or is the first person). -/
def hereB (s : St) (p : Party) : Bool := p.borrows || s.here.contains p

def closedB (s : St) (L : Layer) : Bool := (s.get L).closed

/-- The layer is before its start: a person's own layer before her entry, or a
made layer before its making. A closed layer and K are not (the page, second
bullet under "The acts"): nobody holds them and nothing starts them. Nor is
the own layer of a party that is not a person, which nothing starts. -/
def beforeStartLS (ls : LS) (L : Layer) : Bool :=
  !ls.closed && ls.holders.isEmpty &&
    match L with
    | .made _ => true
    | .own q => q.isPerson
    | _ => false

/-- **The rule for who may start a layer** (forced 14), answered by `may`; no
verdict goes by it. A made layer before its making: any person. Her own layer
before her entry: the person herself. -/
def startMayLS (ls : LS) (p : Party) (L : Layer) : Bool :=
  beforeStartLS ls L &&
    match L with
    | .made _ => p.isPerson
    | .own q => q == p
    | _ => false

/-- Every party may see every thing of G. **Filled in**: and of K, which the
page gives to nobody; whoever deploys answers for K, and the asks to K need a
road. -/
def seeRule (dd : D) (L : Layer) : Bool := dd == .see && (L == .ground || L == .code)

/-- The party may do the deed with the thing. -/
def mayB (s : St) (p : Party) (dd : D) (L : Layer) (x : Thing) : Bool :=
  let ls := s.get L
  ls.holders.contains p || startMayLS ls p L || seeRule dd L ||
    (dd == .see && ls.seers.contains p) ||
    ls.grants.any (fun g => g.to == p && g.covers dd x)

/-- The party may do the deed with every thing of the layer. -/
def mayAllB (s : St) (p : Party) (dd : D) (L : Layer) : Bool :=
  let ls := s.get L
  ls.holders.contains p || startMayLS ls p L || seeRule dd L ||
    (dd == .see && ls.seers.contains p) ||
    ls.grants.any (fun g => g.to == p && g.coversAll dd)

def mayScopeB (s : St) (p : Party) (dd : D) (L : Layer) : Option Thing → Bool
  | some x => mayB s p dd L x
  | none => mayAllB s p dd L

/-- The party may do the deed with some thing of the layer. -/
def maySomeB (s : St) (p : Party) (dd : D) (L : Layer) : Bool :=
  let ls := s.get L
  ls.holders.contains p || startMayLS ls p L || seeRule dd L ||
    (dd == .see && ls.seers.contains p) ||
    ls.grants.any (fun g => g.to == p && g.deed == dd)

/-- Whom this "may" came from: the giver or lender of a "may" that covers it;
for seeing G, G's holders, for a party that does not hold G; for seeing K, the
first person, for any other party (**Filled in**). A holder's "may" from her
holding, the right to start a layer, and seeing a closed layer one held, come
from nobody. -/
def cameFromB (s : St) (p : Party) (dd : D) (L : Layer) (x : Thing) (q : Party) : Bool :=
  (s.get L).grants.any (fun g => g.to == p && g.covers dd x && g.src == q) ||
    (dd == .see && L == .ground && !holdsB s p .ground && holdsB s q .ground) ||
    (dd == .see && L == .code && p != firstPerson && q == firstPerson)

def lentB (s : St) (p : Party) (dd : D) (L : Layer) (x : Thing) (q : Party) : Bool :=
  (s.get L).grants.any (fun g => g.to == p && g.covers dd x && g.src == q && g.lent)

def lendersOf (ls : LS) (r : Party) : List Party :=
  (ls.grants.filter (fun g => g.to == r && g.lent)).map (·.src)

def reachLent (ls : LS) : Nat → List Party → List Party → List Party
  | 0, _, seen => seen
  | n + 1, frontier, seen =>
    let next := dedup ((frontier.flatMap (lendersOf ls)).filter (fun r => !seen.contains r))
    if next.isEmpty then seen else reachLent ls n next (seen ++ next)

/-- The parties from which `p` has, in the layer, a "may" lent at any
distance. -/
def lentFromAll (ls : LS) (p : Party) : List Party := reachLent ls (ls.grants.length + 1) [p] []

def lentDownB (ls : LS) (p q : Party) : Bool := (lentFromAll ls p).contains q

/-- The agents that a holder let answer, while the seeing lent with it lives. -/
def agentAnswerers (ls : LS) : List Party :=
  (ls.answerers.filter (fun e => ls.grants.any (fun g => g.id == e.2))).map (·.1)

/-- Who answers for the layer, as a verdict reads it (on the layer's own
line). G: a person or an agent that may change a thing of it. K: whoever
deploys. Any other: its holders, and the agents a holder let answer.
**Filled in**: the verdict on a reply does not read whether its sender is
here (that is another layer's present); for G it follows, since every person
with a "may" in G is here (holders and those given to name their entry) and
every agent is here. -/
def answersRule (s : St) (p : Party) (L : Layer) : Bool :=
  match L with
  | .ground => (p.kind == .person || p.kind == .agent) && maySomeB s p .change .ground
  | .code => p == deployer
  | _ => holdsB s p L || (agentAnswerers (s.get L)).contains p

/-- Who answers for the layer, as the page says: for G, a person or an agent
that is here and may change a thing of it. -/
def answersForB (s : St) (p : Party) (L : Layer) : Bool :=
  answersRule s p L && (L != .ground || hereB s p)

/-- The parties that answer for the layer (a finite list). For G, every party
that may change a thing of it, agents among them, filtered by the rule. -/
def answerersOf (s : St) (L : Layer) : List Party :=
  match L with
  | .ground =>
    let ls := s.get .ground
    (sortP (ls.holders ++ (ls.grants.filter (·.deed == .change)).map (·.to))).filter
      (fun p => answersForB s p .ground)
  | .code => [deployer]
  | _ => sortP ((s.get L).holders ++ agentAnswerers (s.get L))

/-! ## What a layer says, said, and what a read gives -/

def saysB (s : St) (L : Layer) (x : Thing) : S := lookupS (s.get L).says x

/-- Replay the heard acts of a stretch of a line. -/
def replay : List Entry → List (Thing × S) → List (Thing × S)
  | [], acc => acc
  | e :: rest, acc =>
    replay rest
      (if e.heard then
        match e.act with
        | .write _ _ ch _ => applyCh acc ch
        | .begin _ _ b0 => setSays .bound (.value b0) acc
        | _ => acc
      else acc)

/-- What the layer said at the point after the first `n` acts of its line. -/
def saidAtB (s : St) (L : Layer) (n : Nat) (x : Thing) : S :=
  lookupS (replay ((s.get L).line.take n) []) x

def stayOf (ls : LS) (B : Layer) : Option Nat :=
  match ls.below.find? (fun e => e.1 == B) with
  | some e => e.2
  | none => none

def beneath (s : St) (holders : List Party) (x : Thing) : List (Layer × Option Nat) → S
  | [] => .silent
  | (B, o) :: rest =>
    let near :=
      if holders.all (fun h => mayB s h .see B x) then
        match o with
        | none => saysB s B x
        | some n => saidAtB s B n x
      else .silent
    near.over (beneath s holders x rest)

/-- A read: at the bound, what G says now; elsewhere the layer's own word
first, then each layer it rests on, in order, as it says now or as it said at
the point, each taken only where every holder of the reading layer may see
it. -/
def readsB (s : St) (L : Layer) (x : Thing) : S :=
  if x == .bound then saysB s .ground .bound
  else
    let ls := s.get L
    (lookupS ls.says x).over (beneath s ls.holders x ls.below)

/-! ## The bound -/

def boundOf : S → Option Nat
  | .value n => some n
  | _ => none

/-- G's bound now for an act on G's line; G's bound at the layer's point for
any other. -/
def boundFor (s : St) (L : Layer) : Option Nat :=
  if L == .ground then boundOf (saysB s .ground .bound)
  else boundOf (saidAtB s .ground (s.get L).point .bound)

/-- At the bound, only in G and only a value of its range. **Filled in**: the
range is 1 and up (at 0 no act could say anything, the act that would change
the bound included). -/
def okAt (L : Layer) (x : Thing) (v : S) : Bool :=
  x != .bound || (L == .ground && match v with
    | .value n => decide (1 ≤ n)
    | _ => false)

/-! ## Lines, points, and acts not yet on a line -/

/-- The code: whether it knows the one more kind of act. -/
structure Code where
  extra : Bool := false
  deriving DecidableEq, Repr, Inhabited

/-- The act is on its line (heard or refused). -/
def onLine (s : St) (b : Act) : Bool := (s.get b.line).line.any (fun e => e.act == b)

/-- The act is on its line with the verdict "heard". -/
def heardOn (s : St) (b : Act) : Bool := (s.get b.line).line.any (fun e => e.act == b && e.heard)

/-- The point just after the place where `b` was first put on `B`'s line (0
if it is not there; no heard act asks for it then). -/
def pointOf (s : St) (B : Layer) (b : Act) : Nat := (firstPlace b (s.get B).line 0).getD 0

/-- An id that no act on the layer's line has. -/
def freshId (s : St) (L : Layer) : Nat := (s.get L).line.foldl (fun m e => max m (e.act.ident + 1)) 0

/-- **An act that is not yet on its line**: the same act with an id that no act
on that line has. Every "can" witness of the checks puts its acts through it
(d5: a second sending of an act is refused). -/
def newAct (s : St) (a : Act) : Act := a.withId (freshId s a.line)

/-- A holder of the layer, or an agent that a holder lent the changing of every
thing of it. -/
def restSender (s : St) (w : Party) (L : Layer) : Bool :=
  let ls := s.get L
  ls.holders.contains w ||
    (w.kind == .agent &&
      ls.grants.any (fun g => g.to == w && g.lent && g.coversAll .change && ls.holders.contains g.src))

def restsOnB (s : St) (L B : Layer) : Bool := (s.get L).below.any (fun e => e.1 == B)

def isMade : Layer → Bool
  | .made _ => true
  | _ => false

/-! ## What a "may" hangs on, and what falls with it -/

/-- What a "may" of the sender, of this deed and reach, hangs on: her holding;
a rule; or the given or lent "may" she has it from. -/
def parentFor (s : St) (p : Party) (dd : D) (L : Layer) (over : Option Thing) : Parent :=
  let ls := s.get L
  if ls.holders.contains p then .holding
  else if seeRule dd L || (dd == .see && ls.seers.contains p) then .rule
  else match ls.grants.find? (fun g => g.to == p && g.coversScope dd over) with
    | some g => .grant g.id
    | none => .rule

def hangAlive (ls : LS) (gs : List Grant) (src : Party) : Parent → Bool
  | .holding => ls.closed || ls.holders.contains src
  | .rule => true
  | .grant i => gs.any (fun h => h.id == i)

/-- A given or lent "may" lives while each thing it hangs on lives. In a closed
layer only seeing lives, and seeing that hung on a holding stays. -/
def Grant.alive (ls : LS) (gs : List Grant) (g : Grant) : Bool :=
  (!ls.closed || g.deed == .see) && g.hangs.all (hangAlive ls gs g.src)

def pruneGs (ls : LS) : Nat → List Grant → List Grant
  | 0, gs => gs
  | n + 1, gs =>
    let gs' := gs.filter (Grant.alive ls gs)
    if gs'.length == gs.length then gs else pruneGs ls n gs'

/-- **What hangs on a "may" that ends falls**, in the same act, at any
distance. **Filled in**: this is said of every way a "may" ends (an end, a
holder ended or leaving, a close), not only of an end. -/
def prune (ls : LS) : LS :=
  let gs := pruneGs ls (ls.grants.length + 1) ls.grants
  { ls with grants := gs, answerers := ls.answerers.filter (fun e => gs.any (fun g => g.id == e.2)) }

/-- The layer after an end of the "may" given or lent to `q`, of this deed and
reach, from `src`, and all that falls with it. -/
def endResult (ls : LS) (q : Party) (dd : D) (over : Option Thing) (src : Party) : LS :=
  prune { ls with grants := ls.grants.filter (fun g =>
    !(g.to == q && g.deed == dd && g.over == over && g.src == src)) }

/-- The parties whose "may" an end would end: the one it names, and every one
whose "may" falls with it. -/
def endVictims (ls : LS) (q : Party) (dd : D) (over : Option Thing) (src : Party) : List Party :=
  let after := (endResult ls q dd over src).grants
  dedup ((ls.grants.filter (fun g => !after.any (fun h => h.id == g.id))).map (·.to))

/-! ## The verdict -/

/-- The rule of each kind of act, by the state before. Nothing here reads
another layer as it is now: only the act's own line and the lines of the acts
it names (`onLine`, `pointOf`), and, for an entry, whether the sender is
here, on the sender's own line. -/
def judgeRule (c : Code) (s : St) (a : Act) : Bool :=
  match a with
  | .begin _ _ _ => false
  | .write w L ch _ =>
    !ch.isEmpty && nodupB (ch.map (·.1)) && !closedB s L &&
      ch.all (fun e => mayB s w .change L e.1 && okAt L e.1 e.2) &&
      (match boundFor s L with
        | some n => decide (ch.length ≤ n)
        | none => true)
  | .give w L q dd over _ =>
    q != w && !holdsB s q L &&
      (if q.isPerson then onLine s (entryOf q) else q.borrows) &&
      mayScopeB s w dd L over && mayScopeB s w .give L over
  | .lend w L q dd over _ =>
    q.borrows && q != w && mayScopeB s w dd L over
  | .endMay w L q dd over src _ =>
    let ls := s.get L
    ls.grants.any (fun g => g.to == q && g.deed == dd && g.over == over && g.src == src) &&
      (ls.holders.contains w || w == src || w == q) &&
      (endVictims ls q dd over src).all (fun v => !lentDownB ls w v)
  | .voice w L v _ =>
    let ls := s.get L
    ls.holders.contains w &&
      (match v with
        | .letIn p => p.isPerson && !ls.holders.contains p && onLine s (entryOf p)
        | .endHolding p => ls.holders.contains p
        | .setNumber n => decide (2 ≤ n))
  | .close w L _ => L != .ground && L != .code && holdsB s w L
  | .leave w L _ =>
    let hs := (s.get L).holders
    hs.contains w && hs.any (fun h => h != w)
  | .enter w => w.isPerson && !hereB s w
  | .make w L _ =>
    isMade L && w.isPerson && onLine s (entryOf w) && (s.get L).holders.isEmpty && !closedB s L
  | .restOn w L B _ =>
    restSender s w L && B != L && !restsOnB s L B
  | .stopResting w L B _ => restSender s w L && restsOnB s L B
  | .stay w L B b _ =>
    restSender s w L && restsOnB s L B && b.line == B && onLine s b
  | .follow w L B _ => restSender s w L && restsOnB s L B
  | .ask _ _ _ => true
  | .askAbout w L b _ =>
    onLine s b &&
      ((b.who == w && b.line == L) || b.isAsk) &&
      (!b.isAsk || !(b.chain.contains L))
  | .reply w L q k _ =>
    q.asks == some L && onLine s q && answersRule s w L &&
      (match k with
        | .needsCode => L != .ground
        | _ => true)
  | .replyCode w L q b _ =>
    L == .ground && q.asks == some .ground && onLine s q && answersRule s w .ground &&
      b.asks == some .code && onLine s b && b.named.contains q
  | .letAnswer w L g _ => L != .ground && L != .code && holdsB s w L && g.kind == .agent
  | .bringUp _ _ b _ => b.line == .ground && onLine s b
  | .extra w L _ => c.extra && maySomeB s w .change L

/-- **Heard or refused**, by the state before. A second sending of an act that
is on its line is refused (d5). In a layer before its start, only the act that
starts it is heard (asks and bring-ups apart: an ask is on its sender's own
line and changes no layer; a bring-up is heard for every layer). -/
def judge (c : Code) (s : St) (a : Act) : Bool :=
  !onLine s a &&
    (a.startsIt || a.isAsk || a.isBringUp || !beforeStartLS (s.get a.line) a.line) &&
    judgeRule c s a

/-! ## What a heard act does -/

/-- The same "may" already there: same party, deed, reach, giver and kind. -/
def sameGrant (g : Grant) (q : Party) (dd : D) (over : Option Thing) (w : Party) (lent : Bool) : Bool :=
  g.to == q && g.deed == dd && g.over == over && g.src == w && g.lent == lent

/-- **Filled in**: a give or lend of a "may" that is already there adds
nothing. What is given hangs on the giver's deed and on her right to give
there; what is lent, on the lender's deed (d5). -/
def addGrant (s : St) (L : Layer) (w q : Party) (dd : D) (over : Option Thing) (lent : Bool) : St :=
  let ls := s.get L
  if ls.grants.any (fun g => sameGrant g q dd over w lent) then s
  else
    let hangs := if lent then [parentFor s w dd L over]
      else dedup [parentFor s w dd L over, parentFor s w .give L over]
    let g : Grant := { id := ls.line.length, to := q, deed := dd, over := over, src := w,
                       lent := lent, hangs := hangs }
    s.set L { ls with grants := ls.grants ++ [g] }

def addMotion (w : Party) (m : Motion) (ms : List (Party × Motion)) : List (Party × Motion) :=
  addNew (w, m) ms

/-- The holders, other than `ex`, with this open voice. -/
def votersFor (ls : LS) (m : Motion) (ex : Option Party) : List Party :=
  ls.holders.filter (fun h => ls.motions.contains (h, m) && some h != ex)

def dropMotion (m : Motion) (ls : LS) : LS :=
  { ls with motions := ls.motions.filter (fun e => e.2 != m) }

/-- A holding ends: she no longer holds, her open voices go (d5), and what
hangs on her holding falls. -/
def endHoldingLS (ls : LS) (p : Party) : LS :=
  prune { ls with holders := ls.holders.erase p, motions := ls.motions.filter (fun e => e.1 != p) }

/-- A person is let in: she holds, what she was given in the layer ends (as a
holder she has every deed from nobody), and what she gave or lent from it
hangs on her holding from then on (d5). -/
def letInLS (ls : LS) (p : Party) : LS :=
  let ids := (ls.grants.filter (·.to == p)).map (·.id)
  let rehang := fun (h : Parent) => match h with
    | .grant i => if ids.contains i then Parent.holding else h
    | _ => h
  let gs := (ls.grants.filter (·.to != p)).map (fun g => { g with hangs := dedup (g.hangs.map rehang) })
  prune { ls with holders := insertP p ls.holders, grants := gs }

/-- A voice: on the line as an open voice; the deed takes effect at the voice
that brings the open voices of present holders to what it takes, and then
those voices are used up. **Filled in**: a deed is looked at only at a voice
for it. A voice falls with its sender's holding (d5, `endHoldingLS`). -/
def voiceEffect (s : St) (w : Party) (L : Layer) (v : Vc) : St :=
  let ls0 := s.get L
  let m : Motion := .voice v
  let ls := { ls0 with motions := addMotion w m ls0.motions }
  match v with
  | .letIn p =>
    if min ls.number ls.holders.length ≤ (votersFor ls m none).length then
      s.set L (letInLS (dropMotion m ls) p)
    else s.set L ls
  | .setNumber n =>
    if min ls.number ls.holders.length ≤ (votersFor ls m none).length then
      s.set L (dropMotion m { ls with number := n })
    else s.set L ls
  | .endHolding p =>
    if ls.number ≤ (votersFor ls m (some p)).length then
      s.set L (endHoldingLS (dropMotion m ls) p)
    else s.set L ls

/-- Closing takes every holder. After it nobody holds the layer or may change
or give in it; seeing stays as it was. -/
def closeEffect (s : St) (w : Party) (L : Layer) : St :=
  let ls0 := s.get L
  let ls := { ls0 with motions := addMotion w .close ls0.motions }
  if ls.holders.all (fun h => ls.motions.contains (h, .close)) then
    let closedLs : LS :=
      { ls with
        closed := true
        seers := ls.holders
        holders := []
        motions := []
        grants := ls.grants.filter (fun g => g.deed == .see) }
    s.set L (prune closedLs)
  else s.set L ls

def setStay (B : Layer) (o : Option Nat) (below : List (Layer × Option Nat)) :
    List (Layer × Option Nat) :=
  below.map (fun e => if e.1 == B then (e.1, o) else e)

def effect (s : St) (a : Act) : St :=
  match a with
  | .write _ L ch _ => s.modify L (fun ls => { ls with says := applyCh ls.says ch })
  | .give w L q dd over _ => addGrant s L w q dd over false
  | .lend w L q dd over _ => addGrant s L w q dd over true
  | .endMay _ L q dd over src _ => s.set L (endResult (s.get L) q dd over src)
  | .voice w L v _ => voiceEffect s w L v
  | .close w L _ => closeEffect s w L
  | .leave w L _ => s.set L (endHoldingLS (s.get L) w)
  | .enter w =>
    let s1 := { s with here := insertP w s.here }
    s1.modify (.own w) (fun ls => { ls with holders := [w], below := [(.ground, none)] })
  | .make w L _ => s.modify L (fun ls => { ls with holders := [w], below := [(.ground, none)] })
  | .restOn _ L B _ => s.modify L (fun ls => { ls with below := (B, none) :: ls.below })
  | .stopResting _ L B _ => s.modify L (fun ls => { ls with below := ls.below.filter (fun e => e.1 != B) })
  | .stay _ L B b _ =>
    let n := pointOf s B b
    s.modify L (fun ls => { ls with below := setStay B (some n) ls.below })
  | .follow _ L B _ => s.modify L (fun ls => { ls with below := setStay B none ls.below })
  | .letAnswer w L g _ =>
    let s1 := addGrant s L w g .see none true
    let ls := s1.get L
    match ls.grants.find? (fun h => sameGrant h g .see none w true) with
    | some h => s1.set L { ls with answerers := addNew (g, h.id) ls.answerers }
    | none => s1
  | .bringUp _ L b _ =>
    let n := pointOf s .ground b
    s.modify L (fun ls => { ls with point := max ls.point n })
  | _ => s

/-- **One step.** Judged by the state before; heard, it does what it says;
heard or refused, it is put at the end of its line. -/
def step (c : Code) (s : St) (a : Act) : St :=
  let h := judge c s a
  let s1 := if h then effect s a else s
  s1.modify a.line (fun ls => { ls with line := ls.line ++ [⟨a, h⟩] })

/-! ## Who is shown what (read off the lines and who answers now) -/

/-- The parties shown an act that is on its line: its sender; if it is an ask,
those who answer for the asked layer now (d5: every ask on its line, so that
whoever can reply to it can read it); if it was heard and names asks, their
senders. -/
def shownTo (s : St) (a : Act) : List Party :=
  if !onLine s a then [] else
  let toAnswerers := match a.asks with
    | some L => answerersOf s L
    | none => []
  let toAskers := if heardOn s a then (a.named.filter Act.isAsk).map Act.who else []
  sortP ([a.who] ++ toAnswerers ++ toAskers)

def shownB (s : St) (p : Party) (a : Act) : Bool := (shownTo s a).contains p

/-! ## The first start, and from inside -/

/-- **The first start.** G is begun (its line holds the first start's act,
which makes G say the bound `b0`), and one person is here and holds it.
**Filled in**: her own layer is started as at an entry (she holds it, and it
rests on G and follows it). Every layer's point is the first start's: just
after that act. -/
def birthWith (first : Party) (b0 : Nat) : St :=
  let g : LS := { line := [⟨beginAct first b0, true⟩],
                  says := [(.bound, .value b0)], holders := [first] }
  let o : LS := { holders := [first], below := [(.ground, none)] }
  { layers := insertL .ground g (insertL (.own first) o []), here := [first] }

def birth : St := birthWith firstPerson bound0

/-- From inside: every act the code knows, sent by a person, an agent or a
run. -/
def insideB (c : Code) (a : Act) : Bool :=
  a.who.insider && match a with
    | .begin _ _ _ => false
    | .extra _ _ _ => c.extra
    | _ => true

/-- **M1 as a machine**, for a code. -/
@[reducible] def machine (c : Code) : Machine St Act where
  step := step c
  birth := birth
  inside := fun a => insideB c a = true

/-- The code before a deploy, and after: it knows one more kind of act. -/
def code0 : Code := {}
def code1 : Code := { extra := true }

/-- What a history from the first start leads to. -/
def runH (c : Code) (h : List Act) : St := h.foldl (step c) birth

end Softland.M1
