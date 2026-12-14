/-!
# The machine under the laws of Waist 1 — the core

`proofs/MACHINE.md`, sections 3 to 9, as computable Lean. Definitions only:
the statements are in `Machine/Statements.lean`, their test pairs in
`Machine/Pairs.lean`. No library is used.

Every line here is a session's. `proofs/LAWS.md` is the authority. Where a
definition follows an open question of `proofs/PASS-3.md` the comment carries
its number, **(P n)** or **(L n)**.

A line is a growing list of acts. Each act is judged once, at the later of its
own stamp and what its place has reached. It is taken when `Live`, `Backed`
and `Allowed` hold. A taken act starts items, ends ids and moves its place's
clock. A refused act changes nothing. The rest is one table of kinds.
-/

namespace Machine

/-! ## Stamps (§2) -/

/-- An id of an item or of an act. -/
abbrev Id := Nat

/-- A stamp: base point and rules edition; `time` is the door's time, read
only on the fixed path. -/
structure Stamp where
  base : Nat := 0
  edition : Nat := 0
  time : Nat := 0
deriving DecidableEq, Repr, Inhabited

/-- "Later of", coordinate by coordinate. -/
def Stamp.later (a b : Stamp) : Stamp :=
  ⟨max a.base b.base, max a.edition b.edition, max a.time b.time⟩

/-- `a` is at or before `b` in every coordinate. -/
def Stamp.le (a b : Stamp) : Prop :=
  a.base ≤ b.base ∧ a.edition ≤ b.edition ∧ a.time ≤ b.time

/-! ## Winning families (§2 "W", §9) -/

/-- A winning family: the owners who vote, and which sets of them win. The
voters of a lane are its ownership ids. -/
structure Family where
  owners : List Nat
  wins : List Nat → Bool

/-- The weight of the members of `S`, each counted once. -/
def weightOf (ws : List (Nat × Nat)) (S : List Nat) : Nat :=
  (ws.filter (fun w => S.contains w.1)).foldl (fun n w => n + w.2) 0

/-- The weighted instance (law 17): a set wins when its weights reach `T`. -/
def Family.weighted (ws : List (Nat × Nat)) (T : Nat) : Family :=
  ⟨ws.map (·.1), fun S => decide (T ≤ weightOf ws S)⟩

/-- Silence (§9): removing `out` leaves R. The winning sets are those of the
family that lie inside R, with R itself added. -/
def Family.silence (F : Family) (out : List Nat) : Family :=
  let R := F.owners.filter (fun o => !out.contains o)
  ⟨R, fun S => F.wins (S.filter R.contains) || R.all S.contains⟩

/-- Law 21's own rule for the same removal: the weights of those who remain,
against the lower of `T` and their total weight. -/
def Family.pageRule (ws : List (Nat × Nat)) (T : Nat) (out : List Nat) : Family :=
  let rest := ws.filter (fun w => !out.contains w.1)
  Family.weighted rest (min T (weightOf rest (rest.map (·.1))))

/-! ## Parties, places, rights -/

/-- Who holds or sends. Agents, runs and stored reactions are `agent`: they
only borrow. `system` is the name the software writes under (law 23). -/
inductive Party where
  | person (n : Nat)
  | agent (n : Nat)
  | system
deriving DecidableEq, Repr, Inhabited

/-- A place: a part, or the fixed path (law 7). Every act has one **(P11)**. -/
inductive Place where
  | part (n : Nat)
  | fixed
deriving DecidableEq, Repr, Inhabited

/-- A right on one part: see and write are separate (law 29); `give` is the
right to give it to a person (law 24). -/
structure Right where
  part : Nat
  see : Bool := false
  write : Bool := false
  give : Bool := false
deriving DecidableEq, Repr

/-- `r` is no wider than `s`. -/
def Right.within (r s : Right) : Bool :=
  r.part == s.part && (!r.see || s.see) && (!r.write || s.write) && (!r.give || s.give)

/-! ## Kinds, payloads, items (§3) -/

/-- The kinds of item: the rows of the table of §11. -/
inductive Kind where
  | row | given | lent | hold
  | rule | limit | setting
  | ownership | ownerState | lane
  | voice | challenge | here
  | globalRule | key | signInWay | cap | vault
deriving DecidableEq, Repr

/-- A fact row has three states (law 38). -/
inductive RowVal where
  | value (n : Nat)
  | hide
  | inherit
deriving DecidableEq, Repr

/-- A stored rule can only refuse (law 13). `valueAtMost` looks only at the
act; `rowsAtMost` reads its part. -/
inductive Rule where
  | valueAtMost (n : Nat)
  | rowsAtMost (n : Nat)
deriving DecidableEq, Repr

/-- One seat of an owner state: the ownership's id, its person, her weight. -/
structure Seat where
  id : Id
  person : Nat
  weight : Nat
deriving DecidableEq, Repr

/-- The owner state, as an owner act states it whole (law 17). -/
structure OwnerState where
  seats : List Seat
  T : Nat
  timer : Option Nat := none
  signatures : Bool := false
deriving DecidableEq, Repr

/-- The winning family of an owner state, over its ownership ids. -/
def OwnerState.family (os : OwnerState) : Family :=
  Family.weighted (os.seats.map (fun s => (s.id, s.weight))) os.T

/-- What an item holds, a voice apart. -/
inductive Body where
  | none
  | right (r : Right)
  | row (v : RowVal) (digest : Option Nat := none) (basedOn : Option Id := none)
  | owners (os : OwnerState)
  | rule (r : Rule)
  | num (n : Nat)
  | person (p : Nat)
deriving DecidableEq, Repr

/-- An item as an act starts it: id, kind, holder, slot, payload, the id it
came from (`src`), whether it hangs on that id, and the item of its slot that
it names as the latest (`replaces`, §7). -/
structure StartOf (β : Type) where
  id : Id
  kind : Kind
  holder : Party
  payload : β
  slot : Option (Nat × Nat) := none
  src : Option Id := none
  hangs : Bool := false
  replaces : Option Id := none
deriving DecidableEq, Repr

/-- The content of an act, as a voice names it (§8): its place, what it
starts and ends, and the owner state it stands on. -/
structure Content where
  state : Option Id
  place : Place
  starts : List (StartOf Body)
  ends : List Id
deriving DecidableEq, Repr

/-- A payload: a body, or for a voice the content it names. -/
inductive Payload where
  | body (b : Body)
  | names (c : Content)
deriving DecidableEq, Repr

abbrev Start := StartOf Payload

/-- A started item: what the act said, with the act's place and the point it
was judged at. -/
structure Item extends StartOf Payload where
  place : Place
  stamp : Stamp := {}
deriving DecidableEq, Repr

/-- The three things the judge reads (§3), each a fold of the taken acts. -/
structure State where
  started : List Item := []
  ended : List Id := []
  reached : List (Place × Stamp) := []
deriving DecidableEq, Repr

/-! ## An act (§4) -/

/-- The sender with her sign-in outcome (law 31), and the key she signs with
where the kind asks. No check reads `signedAt`: §5 reads the base at the
judging point. -/
structure Sender where
  who : Party
  verifier : Nat := 0
  signedAt : Nat := 0
  key : Option Nat := none
deriving DecidableEq, Repr

structure Act where
  id : Id
  sender : Sender
  place : Place
  stamp : Stamp := {}
  starts : List Start := []
  ends : List Id := []
  standsOn : List Id := []
deriving DecidableEq, Repr

/-- The verdict, with the function or refuser that refused. -/
inductive Why where
  | live | backed | code | close | limit | rule
deriving DecidableEq, Repr

inductive Verdict where
  | taken
  | refused (why : Why)
deriving DecidableEq, Repr

/-! ## The table of kinds (§11) — plain data -/

/-- Who backs the start of an item. -/
inductive Starter where
  | write            -- the sender's write on the part
  | give             -- the sender's right, with the right to give
  | lend             -- the sender's right
  | upload           -- the upload, with its row
  | oneOwner         -- any one owner
  | ownerAct         -- only inside an owner act
  | winning          -- W of the owner state
  | winningOrWrite   -- W, or a write on the part (law 22 read with law 28)
  | winningOrHanded  -- W, or a right that W handed out (P7)
  | herself          -- the owner herself
  | door             -- the door
  | nobody           -- not on the page
deriving DecidableEq, Repr

/-- Who may end an item by name. -/
inductive Ender where
  | holder
  | giverByName      -- its giver, while she holds a right that covers it (law 28 as written)
  | giverById        -- its giver, while the id she gave from is live (L3)
  | lenderAbove
  | oneOwner
  | winning
  | ownerAct
deriving DecidableEq, Repr

/-- How long an item lasts. `untilReplaced` items sit in a slot. -/
inductive Lasts where
  | once | whileSource | untilReplaced | mark
deriving DecidableEq, Repr

/-- Whether a start into a slot names the item it found latest (§7).
`mustUnlessEmpty` is on no page: it is the core before the mend of 15
December, where a start into an empty slot named nothing. -/
inductive Naming where
  | must | may | never
  | mustUnlessEmpty
deriving DecidableEq, Repr

/-- Where a kind sits (§11): on the fixed path (law 17), or on a part (law
34). `anywhere` is on no page: it is the core before the mend, where the
sender chose the place. -/
inductive Sits where
  | fixed | part
  | anywhere
deriving DecidableEq, Repr

/-- Whether a kind that sits there may be started at this place. -/
def Sits.admits : Sits → Place → Bool
  | .fixed, .fixed => true
  | .part, .part _ => true
  | .anywhere, _ => true
  | _, _ => false

/-- A level, or for a voice "the level of the act it names". -/
inductive Lvl where
  | is (n : Nat)
  | named
deriving DecidableEq, Repr

/-- One row of the table. -/
structure Entry where
  startedBy : Starter := .nobody
  sits : Sits := .part
  level : Lvl := .is 3
  lasts : Lasts := .once
  naming : Naming := .never
  endedBy : List Ender := []
  endLevel : Nat := 0
  baseOnly : Bool := false
deriving DecidableEq, Repr

/-- What "stale" means for a row that names another (law 39, **P5**).
`latest`: the named row is the latest of its cell (§7). `notReplaced`: no
row names it yet. `allLive`: it is the only row since the last replacing
write. -/
inductive Stale where
  | latest | notReplaced | allLive
deriving DecidableEq, Repr

/-- The code's constants (law 49), and how it counts owners (**L4**). -/
structure Code where
  maxAct : Nat := 16
  perPerson : Bool := true
  /-- An act starts at most one item into a slot, and every owner state it
  starts is checked. Off is on no page: it is the core before the mend of 15
  December, which checked the first owner state alone. -/
  eachStart : Bool := true
deriving DecidableEq, Repr

/-- The table: one entry for each kind, and the readings of the page that
the machine has to fix. `Table.page` is the page as written; `Table.machine`
is the table of §11. -/
structure Table where
  kinds : List (Kind × Entry)
  code : Code := {}
  /-- **P5.** -/
  stale : Stale := .latest
  /-- **P2.** Every T-act stands on the owner state, and its voices are signed
  where signatures are on. Off: only the owner act names the state, and only
  voices on the owner act and the close are signed (law 17's fixed path). -/
  tActsOnState : Bool := true
  /-- **L1.** Sign-in ways and keys are read at the judging point. Off: at
  the act's own base point. -/
  signInAtJudging : Bool := true
  /-- **L2.** The base judges its own acts at their own position. -/
  baseAtOwnPosition : Bool := true
  /-- **P4.** Any voice of hers answers a challenge. Off: only her voice on
  an owner act. -/
  anyVoiceAnswers : Bool := true
  /-- **L17.** The writer of uploaded bytes is the root person. -/
  holdOfRoot : Bool := true
  /-- **L6.** The longest chain of lends. -/
  maxChain : Option Nat := some 8
  /-- Not on any page: limits count things held, not acts. A variant for the
  third hypothesis of the level-0 lemma (§6). -/
  countHeld : Bool := false
  /-- Not on any page: a writer who cannot see is judged at her own stamp
  (P1, option B). A variant for the fourth hypothesis of the level-0 lemma. -/
  blindAtOwnStamp : Bool := false
deriving DecidableEq, Repr

/-- The entry of a kind. A kind with no row is "not on the page". -/
def Table.entry (t : Table) (k : Kind) : Entry :=
  match t.kinds.find? (fun e => e.1 == k) with
  | some e => e.2
  | none => {}

/-! ## Folds of the three (§3) -/

def find (started : List Item) (i : Id) : Option Item :=
  started.find? (fun it => it.id == i)

/-- The items of one slot, in order. -/
def slotItems (started : List Item) (k : Kind) (pl : Place) (sl : Option (Nat × Nat)) :
    List Item :=
  started.filter (fun it => it.kind == k && it.place == pl && it.slot == sl)

/-- A slot's value is its latest item (§7). -/
def isLatest (started : List Item) (it : Item) : Bool :=
  ((slotItems started it.kind it.place it.slot).getLast?.map (·.id)) == some it.id

/-- The rows of a cell since its last replacing write (§7). -/
def liveRows (rows : List Item) : List Item :=
  (rows.reverse.takeWhile (fun r => r.replaces.isNone)).reverse ++
    (match rows.reverse.find? (fun r => r.replaces.isSome) with
     | some r => [r]
     | none => [])

/-- The current owner state, with its id. -/
def ownerState (started : List Item) : Option (Id × OwnerState) :=
  match (started.filter (fun it => it.kind == .ownerState)).getLast? with
  | some it =>
    (match it.payload with
     | .body (.owners os) => some (it.id, os)
     | _ => none)
  | none => none

/-- The base is the line with no lane item: it has no "open" to end. -/
def isBase (started : List Item) : Bool :=
  !started.any (fun it => it.kind == .lane)

/-- An id's chain is live: it is started and not ended, and so is every id it
hangs on, up its chain. `fuel` bounds the walk. -/
def chainLive (started : List Item) (ended : List Id) : Nat → Id → Bool
  | 0, _ => false
  | fuel + 1, i =>
    match find started i with
    | none => false
    | some it =>
      !ended.contains i &&
        (!it.hangs ||
          (match it.src with
           | some j => chainLive started ended fuel j
           | none => false))

/-- What "started and not ended" means for an id an act stands on: a slot
item is live while it is the latest of its slot; any other while its chain
is live. -/
def stands (started : List Item) (ended : List Id) (i : Id) : Bool :=
  match find started i with
  | none => false
  | some it =>
    if it.slot.isSome then isLatest started it
    else chainLive started ended (started.length + 1) i

/-- The ids strictly above `i`: `hangOnly` follows only the ids it hangs on;
otherwise every id it came from. -/
def ancestors (started : List Item) (hangOnly : Bool) : Nat → Id → List Id
  | 0, _ => []
  | fuel + 1, i =>
    match find started i with
    | none => []
    | some it =>
      if hangOnly && !it.hangs then []
      else
        (match it.src with
         | some j => j :: ancestors started hangOnly fuel j
         | none => [])

/-- `i` hangs, through one lend or more, on `x`. -/
def hangsUnder (started : List Item) (i x : Id) : Bool :=
  (ancestors started true (started.length + 1) i).contains x

/-- The length of the chain of lends that ends at `i`. -/
def chainLength (started : List Item) (i : Id) : Nat :=
  (ancestors started true (started.length + 1) i).length

/-- The holder at the top of the chain of lends of `i` (§2 "root person"). -/
def rootHolder (started : List Item) : Nat → Id → Option Party
  | 0, _ => none
  | fuel + 1, i =>
    match find started i with
    | none => none
    | some it =>
      if it.hangs then
        (match it.src with
         | some j => rootHolder started fuel j
         | none => none)
      else some it.holder

/-- The right an item gives on a place. An ownership gives every right on
every part of its lane (law 28). -/
def rightOn (it : Item) (pl : Place) : Option Right :=
  match pl with
  | .fixed => none
  | .part p =>
    if it.kind == .ownership then some ⟨p, true, true, true⟩
    else if it.kind == .given || it.kind == .lent then
      (match it.payload with
       | .body (.right r) => if r.part == p then some r else none
       | _ => none)
    else none

/-- The rights the act stands on and its sender holds. -/
def stood (a : Act) (started : List Item) : List Item :=
  (a.standsOn.filterMap (find started)).filter (fun it => it.holder == a.sender.who)

/-- The root person an act is counted to: a person herself; a borrower, the
top of the chain of the first right she stands on. -/
def actRoot (a : Act) (started : List Item) : Party :=
  match a.sender.who with
  | .person p => .person p
  | w =>
    (match (stood a started).head? with
     | some it => (rootHolder started (started.length + 1) it.id).getD w
     | none => w)

/-- She stands on a live ownership of her own. -/
def ownsNow (a : Act) (started : List Item) : Bool :=
  (stood a started).any (fun it => it.kind == .ownership)

/-- A party may see a place now: she holds a live right with see on it. -/
def maySee (s : State) (who : Party) (pl : Place) : Bool :=
  s.started.any (fun it =>
    it.holder == who && (rightOn it pl).any (·.see) && stands s.started s.ended it.id)

def distinct : List Nat → Bool
  | [] => true
  | x :: xs => !xs.contains x && distinct xs

/-- A state is sound: its ids differ, only started ids are ended, an item that
hangs names a started id, and neither it nor a right sits in a slot.
Decidable, and it mentions no judge. -/
def State.sound (s : State) : Bool :=
  distinct (s.started.map (·.id)) &&
  s.ended.all (s.started.map (·.id)).contains &&
  s.started.all (fun it =>
    (!it.hangs || (it.src.bind (find s.started)).isSome) &&
    (it.slot.isNone || !(it.hangs || it.kind == .given || it.kind == .lent)))

/-! ## Live (§5) — the act; started; ended -/

/-- "If it names the latest item of a slot, that item is still the latest."
For a row the meaning of stale is `m` (**P5**); `Live` fixes it at §7's. -/
def namesOk (m : Stale) (started : List Item) (pl : Place) (st : Start) : Bool :=
  match st.replaces with
  | none => true
  | some x =>
    match find started x with
    | none => false
    | some it =>
      it.kind == st.kind && it.place == pl && it.slot == st.slot && it.slot.isSome &&
        (if st.kind == .row then
          (match m with
           | .latest => isLatest started it
           | .notReplaced =>
             !(slotItems started .row pl st.slot).any (fun r => r.replaces == some x)
           | .allLive => (liveRows (slotItems started .row pl st.slot)).map (·.id) == [x])
         else isLatest started it)

def liveWith (m : Stale) (a : Act) (started : List Item) (ended : List Id) : Bool :=
  let ids := started.map (·.id)
  -- each id it starts is new
  a.starts.all (fun st => !ids.contains st.id) && distinct (a.starts.map (·.id)) &&
  -- each id it ends by name is started and not ended
  a.ends.all (fun e => ids.contains e && !ended.contains e) &&
  -- each id it stands on is started and not ended, up its chain
  a.standsOn.all (stands started ended) &&
  -- if it names the latest item of a slot, that item is still the latest
  a.starts.all (namesOk m started a.place)

/-- **Live.** Inputs: the act; started; ended. -/
def Live (a : Act) (started : List Item) (ended : List Id) : Bool :=
  liveWith .latest a started ended

/-! ## Backed (§5) — the act; started; ended; the judging point; the base's
sign-in ways and keys at it; the table -/

/-- The base's sign-in ways and keys at a point. -/
structure SignIns where
  ways : List Nat := []
  keys : List (Nat × Nat) := []
deriving DecidableEq, Repr, Inhabited

/-- Her key signs: the act carries a key that the base holds for her. -/
def signed (a : Act) (si : SignIns) : Bool :=
  match a.sender.who, a.sender.key with
  | .person p, some k => si.keys.contains (p, k)
  | _, _ => false

def bodyOf (st : Start) : Option (StartOf Body) :=
  match st.payload with
  | .body b => some { id := st.id, kind := st.kind, holder := st.holder, payload := b,
                      slot := st.slot, src := st.src, hangs := st.hangs,
                      replaces := st.replaces }
  | .names _ => none

/-- The content of an act (§8). -/
def contentOf (a : Act) (state : Option Id) : Content :=
  ⟨state, a.place, a.starts.filterMap bodyOf, a.ends⟩

/-- An act sits where the table says (§11): each kind it starts sits at its
place, and what it ends sits there too. The place is not the sender's to
choose. -/
def placed (t : Table) (a : Act) (started : List Item) : Bool :=
  a.starts.all (fun st => (t.entry st.kind).sits.admits a.place) &&
  a.ends.all (fun e => (find started e).any (fun it =>
    (t.entry it.kind).sits == .anywhere || it.place == a.place))

/-- The owner state an act proposes, if it is an owner act. -/
def startsState (a : Act) : Option OwnerState :=
  a.starts.findSome? (fun st =>
    if st.kind == .ownerState then
      (match st.payload with
       | .body (.owners os) => some os
       | _ => none)
    else none)

/-- Every owner state an act starts. -/
def statesOf (a : Act) : List OwnerState :=
  a.starts.filterMap (fun st =>
    if st.kind == .ownerState then
      (match st.payload with
       | .body (.owners os) => some os
       | _ => none)
    else none)

/-- An act starts at most one item into a slot. -/
def oncePerSlot (a : Act) : Bool :=
  decide (a.starts.filterMap (fun st => st.slot.map (fun sl => (st.kind, sl)))).Nodup

/-- An item of hers that answers a challenge (§9, **P4**). It answers by
having been taken: ending it later does not re-open the challenge. -/
def answers (t : Table) (p : Nat) (it : Item) : Bool :=
  it.holder == .person p &&
    (it.kind == .here ||
      (it.kind == .voice &&
        (t.anyVoiceAnswers ||
          (match it.payload with
           | .names c => c.starts.any (fun st => st.kind == .ownerState)
           | _ => false))))

/-- The challenges against `p` with no later answer of hers. -/
def openChallenges (t : Table) (p : Nat) : List Item → List Item
  | [] => []
  | it :: rest =>
    if it.kind == .challenge && it.payload == .body (.person p) && !rest.any (answers t p)
    then it :: openChallenges t p rest
    else openChallenges t p rest

/-- Her time has run out: some open challenge started at least the set time
before now. A second challenge changes nothing (**L7**). -/
def timedOut (t : Table) (started : List Item) (timer : Option Nat) (now : Stamp)
    (p : Nat) : Bool :=
  match timer with
  | none => false
  | some set => (openChallenges t p started).any (fun ch => ch.stamp.time + set ≤ now.time)

/-- A removal by silence (law 21): the act ends only ownerships whose time
has run out, and its new state changes nothing else: T becomes the lower of T
and the weight of those who remain. Its voices then need only win in the
reduced sets (§9). -/
def bySilence (t : Table) (a : Act) (started : List Item) (now : Stamp) (os : OwnerState)
    (voters : List Id) : Bool :=
  match startsState a with
  | none => false
  | some os' =>
    let rest := os.seats.filter (fun s => !a.ends.contains s.id)
    !a.ends.isEmpty && a.starts.length == 1 &&
    a.ends.all (fun o =>
      os.seats.any (fun s => s.id == o && timedOut t started os.timer now s.person)) &&
    os' == { os with seats := rest,
                     T := min os.T ((rest.map (·.weight)).foldl (· + ·) 0) } &&
    (os.family.silence a.ends).wins voters

/-- A T-act (§8): it stands on the current owner state, every voice it cites
is held by an owner of that state and names this act's content, and the
voices' holders are a winning set, or one of the reduced sets for a removal
by silence. Off **P2**, only an owner act has to stand on the state. -/
def tBacked (t : Table) (a : Act) (started : List Item) (now : Stamp) : Bool :=
  match ownerState started with
  | none => false
  | some (sid, os) =>
    let onState := a.standsOn.contains sid
    let c := contentOf a (if onState then some sid else none)
    let vs := (a.standsOn.filterMap (find started)).filter (fun it => it.kind == .voice)
    let voters := vs.filterMap (·.src)
    (onState || !(t.tActsOnState || (startsState a).isSome)) &&
    a.starts.all (fun st => (bodyOf st).isSome) &&
    vs.all (fun v =>
      v.payload == .names c && v.src.any (fun o => os.seats.any (fun s => s.id == o))) &&
    (os.family.wins voters || bySilence t a started now os voters)

/-- An owner act states the whole change (law 17): every seat is a live
ownership it keeps or one it starts, and every live ownership is a seat or is
ended by it. -/
def seatsAccount (a : Act) (started : List Item) (ended : List Id) (os : OwnerState) :
    Bool :=
  let own := started.filter (fun it => it.kind == .ownership && !ended.contains it.id)
  os.seats.all (fun s =>
    (own.any (fun it => it.id == s.id && it.holder == .person s.person) &&
        !a.ends.contains s.id) ||
      a.starts.any (fun st =>
        st.kind == .ownership && st.id == s.id && st.holder == .person s.person)) &&
  own.all (fun it => os.seats.any (fun s => s.id == it.id) || a.ends.contains it.id) &&
  a.starts.all (fun st => st.kind != .ownership || os.seats.any (fun s => s.id == st.id)) &&
  distinct (os.seats.map (·.id))

/-- Whether a voice has to be signed: signatures are on in the base and in a
lane that opted in (law 32). Off **P2**, only for a voice on an owner act or a
close. -/
def voiceSigned (t : Table) (started : List Item) (c : Content) : Bool :=
  (isBase started || ((ownerState started).any (fun x => x.2.signatures))) &&
    (t.tActsOnState ||
      c.starts.any (fun st => st.kind == .ownerState) ||
      c.ends.any (fun e => (find started e).any (fun it => it.kind == .lane)))

/-- What a start has to hold, by kind. -/
def payloadOk (t : Table) (a : Act) (started : List Item) (ended : List Id) (si : SignIns)
    (st : Start) : Bool :=
  match st.kind, st.payload with
  | .row, .body (.row _ _ _) => true
  | .given, .body (.right _) => true
  | .lent, .body (.right _) => true
  | .rule, .body (.rule _) => true
  | .globalRule, .body (.rule _) => true
  | .limit, .body (.num _) => true
  | .cap, .body (.num _) => true
  | .setting, .body (.num _) => true
  | .key, .body (.num _) => true
  | .signInWay, .body (.num _) => true
  | .ownerState, .body (.owners os) => seatsAccount a started ended os
  | .challenge, .body (.person p) =>
    a.sender.who != .person p &&
      (ownerState started).any (fun x => x.2.seats.any (fun s => s.person == p))
  | .voice, .names c =>
    st.holder == a.sender.who &&
      (st.src.bind (find started)).any (fun it =>
        it.kind == .ownership && it.holder == a.sender.who && a.standsOn.contains it.id) &&
      (!voiceSigned t started c || signed a si)
  | .hold, _ => true
  | .ownership, _ => true
  | .lane, _ => true
  | .here, _ => st.holder == a.sender.who
  | .vault, _ => true
  | _, _ => false

/-- "What she stands on covers what she does", for one start. -/
def startBacked (t : Table) (a : Act) (started : List Item) (ended : List Id) (now : Stamp)
    (si : SignIns) (st : Start) : Bool :=
  let e := t.entry st.kind
  let mine := stood a started
  let srcItem := st.src.bind (fun i => mine.find? (fun it => it.id == i))
  let srcRight := srcItem.bind (fun it => rightOn it a.place)
  let writeOk := srcRight.any (·.write)
  let seeOk := mine.any (fun it => (rightOn it a.place).any (·.see))
  (!e.baseOnly || isBase started) &&
  (match e.lasts with
   | .whileSource => st.hangs && st.src.isSome && st.slot.isNone
   | .untilReplaced => !st.hangs && st.slot.isSome
   | _ => !st.hangs && st.slot.isNone) &&
  (match e.naming with
   | .never => st.replaces.isNone
   | .must => st.replaces.isSome
   | .mustUnlessEmpty =>
     st.replaces.isSome || (slotItems started st.kind a.place st.slot).isEmpty
   | .may => st.replaces.isNone || seeOk) &&
  payloadOk t a started ended si st &&
  (match e.startedBy with
   | .write => writeOk
   | .give =>
     (match st.holder, st.payload, srcItem, srcRight with
      | .person _, .body (.right r), some it, some s => !it.hangs && s.give && r.within s
      | _, _, _, _ => false)
   | .lend =>
     (match st.payload, srcItem, srcRight with
      | .body (.right r), some it, some s =>
        r.within s &&
          (match st.holder with
           | .person _ => s.give
           | _ => true) &&
          (match t.maxChain with
           | some n => chainLength started it.id + 1 ≤ n
           | none => true)
      | _, _, _ => false)
   | .upload =>
     st.holder == (if t.holdOfRoot then actRoot a started else a.sender.who) &&
       st.src.any (fun r => a.starts.any (fun x =>
         x.kind == .row && x.id == r &&
           (match x.payload with
            | .body (.row _ (some _) _) => true
            | _ => false)))
   | .oneOwner => ownsNow a started
   | .ownerAct =>
     (startsState a).any (fun os =>
       os.seats.any (fun s => s.id == st.id && st.holder == .person s.person))
   | .winning => tBacked t a started now
   | .winningOrWrite => tBacked t a started now || writeOk
   | .winningOrHanded =>
     tBacked t a started now ||
       mine.any (fun it => (rightOn it a.place).any (·.write) &&
         (it.src.bind (find started)).any (fun g => g.kind == .ownerState))
   | .herself => ownsNow a started
   | .door => a.sender.who == .system
   | .nobody => false)

/-- "An end is sent by one of those the table lets end that id." -/
def endBacked (t : Table) (a : Act) (started : List Item) (ended : List Id) (now : Stamp)
    (e : Id) : Bool :=
  match find started e with
  | none => false
  | some it =>
    (t.entry it.kind).endedBy.any (fun en =>
      match en with
      | .holder => it.holder == a.sender.who
      | .giverById =>
        it.src.any (fun g =>
          (find started g).any (fun x => x.holder == a.sender.who) && stands started ended g)
      | .giverByName =>
        it.src.any (fun g => (find started g).any (fun x => x.holder == a.sender.who)) &&
          started.any (fun r =>
            r.holder == a.sender.who && stands started ended r.id &&
              (match it.payload with
               | .body (.right x) => (rightOn r (.part x.part)).any (fun s => x.within s)
               | _ => false))
      | .lenderAbove =>
        (ancestors started true (started.length + 1) e).any (fun j =>
          (find started j).any (fun x => x.holder == a.sender.who))
      | .oneOwner => ownsNow a started
      | .winning => tBacked t a started now
      | .ownerAct => (startsState a).any (fun os => !os.seats.any (fun s => s.id == e)))

/-- **Backed.** Inputs: the act; started; ended; the judging point; the
base's sign-in ways and keys at it; the table. -/
def Backed (a : Act) (started : List Item) (ended : List Id) (now : Stamp) (si : SignIns)
    (t : Table) : Bool :=
  -- the act sits where the table says
  placed t a started &&
  -- the sender is who the act says
  (a.sender.who == .system || si.ways.contains a.sender.verifier) &&
  -- she holds each right she stands on
  (a.standsOn.filterMap (find started)).all (fun it =>
    !(it.kind == .ownership || it.kind == .given || it.kind == .lent) ||
      it.holder == a.sender.who) &&
  -- what she stands on covers what she does
  a.starts.all (startBacked t a started ended now si) &&
  a.ends.all (endBacked t a started ended now)

/-! ## Allowed (§5, §6) — the act; the sender's view of its place; the lane's
"open"; the policy at the judging point with the base's record of the persons
the act names; the act's level; the code's constants -/

/-- The base's policy at a point (law 9), with its record of who has signed
in. -/
structure Policy extends SignIns where
  signedIn : List Nat := []
  cap : Option Nat := none
  globalRules : List Rule := []
deriving DecidableEq, Repr, Inhabited

/-- The lane's "open". The base has none and never closes (law 20). -/
inductive Open where
  | base | open | closed
deriving DecidableEq, Repr

/-- The sender's view of the act's place: its rows when she may see it, and
what judges her whether she sees or not: the part's rules, its limit, and the
count of her root person there (**P1**, **L5**). -/
structure View where
  rows : Option (List Item) := none
  rules : List Rule := []
  limit : Option Nat := none
  count : Nat := 0
deriving DecidableEq, Repr

/-- A rule run on what the sender may see (**P10**): a rule that reads the
part refuses a sender who cannot see it. -/
def Rule.refuses (r : Rule) (v : RowVal) (rows : Option (List Item)) : Bool :=
  match r with
  | .valueAtMost n =>
    (match v with
     | .value x => n < x
     | _ => false)
  | .rowsAtMost n =>
    (match rows with
     | some rs => n ≤ rs.length
     | none => true)

/-- Laws 17 and 18 on a proposed owner state, counted per person when the
code says so (**L4**). -/
def lawfulState (c : Code) (os : OwnerState) : Bool :=
  1 ≤ os.T && os.seats.all (fun s => 1 ≤ s.weight) &&
  os.T ≤ (os.seats.map (·.weight)).foldl (· + ·) 0 &&
  (os.seats.length < 2 || os.seats.all (fun s => s.weight < os.T)) &&
  (!c.perPerson || distinct (os.seats.map (·.person)))

/-- The lower of the lane's limit and the base's cap (**L13**). -/
def limitInForce (limit cap : Option Nat) : Option Nat :=
  match limit, cap with
  | some x, some y => some (min x y)
  | some x, none => some x
  | none, y => y

/-- The first refuser that reaches the act's level and objects (§6). -/
def refuser (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) :
    Option Why :=
  let os := if c.eachStart then statesOf a else (startsState a).toList
  -- the code, at every level: ceilings (law 49); one item into a slot (§7);
  -- laws 17 and 18 on each proposed owner state; law 16 on each owner it adds
  if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then some .code
  else if c.eachStart && !oncePerSlot a then some .code
  else if !os.all (lawfulState c) then some .code
  else if !a.starts.all (fun st =>
      st.kind != .ownership ||
        (match st.holder with
         | .person p =>
           pol.signedIn.contains p &&
             (!(o == .base || os.any (·.signatures)) || pol.keys.any (fun k => k.1 == p))
         | _ => false)) then some .code
  -- close reaches levels 1 to 3
  else if o == .closed && 1 ≤ level then some .close
  -- limits reach levels 2 and 3
  else if 2 ≤ level &&
      (match limitInForce v.limit pol.cap with
       | some n => n < v.count + a.starts.length
       | none => false) then some .limit
  -- rules reach level 3: the part's rules and the base's global rules
  else if 3 ≤ level && a.starts.any (fun st =>
      st.kind == .row &&
        (match st.payload with
         | .body (.row val _ _) => (v.rules ++ pol.globalRules).any (fun r => r.refuses val v.rows)
         | _ => false)) then some .rule
  else none

/-- **Allowed.** No refuser that reaches the act's level objects. -/
def Allowed (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) : Bool :=
  (refuser a v o pol level c).isNone

/-! ## Levels (§6) -/

def maxOf (ns : List Nat) : Nat := ns.foldl max 0

def endLevel (t : Table) (started : List Item) (e : Id) : Nat :=
  match find started e with
  | some it => (t.entry it.kind).endLevel
  | none => 0

/-- The level of the act a voice names. -/
def contentLevel (t : Table) (started : List Item) (c : Content) : Nat :=
  maxOf (c.starts.map (fun st =>
      match (t.entry st.kind).level with
      | .is n => n
      | .named => 1) ++ c.ends.map (endLevel t started))

/-- The level of an act: the highest level of what it starts and ends. -/
def Act.level (t : Table) (started : List Item) (a : Act) : Nat :=
  maxOf (a.starts.map (fun st =>
      match (t.entry st.kind).level, st.payload with
      | .is n, _ => n
      | .named, .names c => contentLevel t started c
      | .named, _ => 1) ++ a.ends.map (endLevel t started))

/-! ## Step and run (§1) -/

def reachedOf (s : State) (pl : Place) : Stamp :=
  ((s.reached.find? (fun r => r.1 == pl)).map (·.2)).getD {}

/-- The judging point (§2): the later of the act's own stamp and what its
place has reached. -/
def judgingPoint (t : Table) (s : State) (a : Act) : Stamp :=
  if t.blindAtOwnStamp && a.place != .fixed && !maySee s a.sender.who a.place then a.stamp
  else a.stamp.later (reachedOf s a.place)

def numOf (it : Item) : Option Nat :=
  match it.payload with
  | .body (.num n) => some n
  | _ => none

def ruleOf (it : Item) : Option Rule :=
  match it.payload with
  | .body (.rule r) => some r
  | _ => none

/-- The count a limit is held against (**L5**): the rows and rights started
in the part by acts of the same root person. -/
def countFor (t : Table) (s : State) (a : Act) : Nat :=
  let root := actRoot a s.started
  (s.started.filter (fun it =>
    it.place == a.place && (it.kind == .row || it.kind == .given || it.kind == .lent) &&
    it.src.bind (rootHolder s.started (s.started.length + 1)) == some root &&
    (!t.countHeld || stands s.started s.ended it.id))).length

def viewOf (t : Table) (s : State) (a : Act) : View :=
  { rows := if maySee s a.sender.who a.place then
              some (s.started.filter (fun it => it.kind == .row && it.place == a.place))
            else none,
    rules := (s.started.filter (fun it =>
      it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf,
    limit := (s.started.filter (fun it =>
      it.kind == .limit && it.place == a.place)).getLast?.bind numOf,
    count := countFor t s a }

def openOf (s : State) : Open :=
  match s.started.find? (fun it => it.kind == .lane) with
  | none => .base
  | some it => if s.ended.contains it.id then .closed else .open

/-- The base as a line reads it: its policy after each of its points. A door
stamps only a base point that exists (law 5), so a later point reads the
newest. -/
abbrev BaseRecord := List Policy

def BaseRecord.at (b : BaseRecord) (n : Nat) : Policy :=
  b.getD (min n (b.length - 1)) {}

/-- The verdict on an act in a state. An act that is not backed because it
sits in the wrong place is refused in the code's name: `Backed` is asked,
since it reads started and the table, and no data can lift the check. -/
def judge (t : Table) (base : BaseRecord) (s : State) (a : Act) : Verdict :=
  let now := judgingPoint t s a
  let pol := base.at now.base
  let si := (base.at (if t.signInAtJudging then now.base else a.stamp.base)).toSignIns
  if !liveWith t.stale a s.started s.ended then .refused .live
  else if !Backed a s.started s.ended now si t then
    .refused (if placed t a s.started then .backed else .code)
  else
    match refuser a (viewOf t s a) (openOf s) pol (a.level t s.started) t.code with
    | some w => .refused w
    | none => .taken

/-- A taken act starts items, ends ids and moves its place's clock. The clock
never goes back. -/
def State.take (s : State) (a : Act) (now : Stamp) : State :=
  { started := s.started ++ a.starts.map (fun st => { st with place := a.place, stamp := now }),
    ended := s.ended ++ a.ends,
    reached := (a.place, now.later (reachedOf s a.place)) ::
      s.reached.filter (fun r => r.1 != a.place) }

def step (t : Table) (base : BaseRecord) (s : State) (a : Act) : State × Verdict :=
  let v := judge t base s a
  (if v == .taken then s.take a (judgingPoint t s a) else s, v)

/-- One entry of the record: the act, its verdict, the point it was judged
at, and the root person it is counted to. -/
structure Judged where
  act : Act
  verdict : Verdict
  point : Stamp
  root : Party
deriving DecidableEq, Repr

/-- A line: the state the judge reads, and the record (laws 1, 2). The judge
never reads the record. -/
structure Line where
  state : State
  record : List Judged := []
deriving DecidableEq, Repr

def Line.step (t : Table) (base : BaseRecord) (l : Line) (a : Act) : Line :=
  let r := Machine.step t base l.state a
  { state := r.1,
    record := l.record ++ [⟨a, r.2, judgingPoint t l.state a, actRoot a l.state.started⟩] }

def run (t : Table) (base : BaseRecord) (s : State) (h : List Act) : Line :=
  h.foldl (Line.step t base) ⟨s, []⟩

def Line.verdicts (l : Line) : List Verdict := l.record.map (·.verdict)

/-! ## The base as a line -/

/-- The policy a state of the base holds. -/
def policyOf (s : State) : Policy :=
  let liveOf := fun (k : Kind) =>
    s.started.filter (fun it => it.kind == k && !s.ended.contains it.id)
  { ways := (liveOf .signInWay).filterMap numOf,
    keys := (liveOf .key).filterMap (fun it =>
      match it.holder, numOf it with
      | .person p, some k => some (p, k)
      | _, _ => none),
    signedIn := (s.started.filter (fun it => it.kind == .vault)).filterMap (fun it =>
      match it.holder with
      | .person p => some p
      | _ => none),
    cap := (s.started.filter (fun it => it.kind == .cap)).getLast?.bind numOf,
    globalRules := (s.started.filter (fun it =>
      it.kind == .globalRule && isLatest s.started it)).filterMap ruleOf }

/-- One act of the base. It reads its own record. With **L2** its base point
is its own position, so it reads the newest policy. -/
def baseStep (t : Table) (x : Line × BaseRecord) (a : Act) : Line × BaseRecord :=
  let a' := if t.baseAtOwnPosition then { a with stamp := { a.stamp with base := x.2.length } }
            else a
  let l := x.1.step t x.2 a'
  (l, x.2 ++ [policyOf l.state])

def runBase (t : Table) (s : State) (h : List Act) : Line × BaseRecord :=
  h.foldl (baseStep t) (⟨s, []⟩, [policyOf s])

/-! ## What a party may see (§10) -/

/-- What a person may read of a line: the rows of the parts she may see now
(laws 35, 37) and the receipts of the acts counted to her; an owner reads
every receipt (law 40). -/
structure Seen where
  rows : List Item
  receipts : List Judged
deriving DecidableEq, Repr

def Line.seenBy (l : Line) (p : Nat) : Seen :=
  let owner := l.state.started.any (fun it =>
    it.kind == .ownership && it.holder == .person p && !l.state.ended.contains it.id)
  { rows := l.state.started.filter (fun it =>
      it.kind == .row && maySee l.state (.person p) it.place),
    receipts := l.record.filter (fun j => owner || j.root == .person p) }

/-! ## Beside the line: bytes and indexes

No type above this line mentions `Bytes`, and none mentions an index. -/

abbrev Bytes := List (Id × List Nat)

/-- A line with what sits beside it: the bytes of its holds, and an index of
any type folded over the record. -/
structure World (ι : Type) where
  line : Line
  bytes : Bytes := []
  index : ι

/-- One act with the bytes it uploads. A taken act's holds keep the bytes;
an ended hold's bytes are erased (law 47). -/
def World.step {ι : Type} (t : Table) (base : BaseRecord) (fold : ι → Judged → ι)
    (w : World ι) (x : Act × List Nat) : World ι :=
  let l := w.line.step t base x.1
  let last := l.record.getLast?
  let added := if last.map (·.verdict) == some .taken then
      (x.1.starts.filter (fun st => st.kind == .hold)).map (fun st => (st.id, x.2))
    else []
  { line := l,
    bytes := (w.bytes ++ added).filter (fun b => !l.state.ended.contains b.1),
    index := match last with
      | some j => fold w.index j
      | none => w.index }

def World.run {ι : Type} (t : Table) (base : BaseRecord) (fold : ι → Judged → ι)
    (w : World ι) (h : List (Act × List Nat)) : World ι :=
  h.foldl (World.step t base fold) w

/-- Reading bytes needs see on the part of the hold (law 46). -/
def World.read {ι : Type} (w : World ι) (who : Party) (hold : Id) : Option (List Nat) :=
  match find w.line.state.started hold with
  | some it =>
    if maySee w.line.state who it.place then (w.bytes.find? (fun b => b.1 == hold)).map (·.2)
    else none
  | none => none

/-! ## Several lanes -/

/-- Lanes by number. An act goes to one lane. -/
abbrev Store := List (Nat × Line)

def Store.line (st : Store) (n : Nat) : Option Line :=
  (st.find? (fun e => e.1 == n)).map (·.2)

def Store.step (t : Table) (base : BaseRecord) (st : Store) (x : Nat × Act) : Store :=
  st.map (fun e => if e.1 == x.1 then (e.1, e.2.step t base x.2) else e)

def Store.run (t : Table) (base : BaseRecord) (st : Store) (h : List (Nat × Act)) : Store :=
  h.foldl (Store.step t base) st

/-! ## The two table values -/

/-- The table of `MACHINE.md` §11. Keys, sign-in ways and caps have no row:
they are not on the page (**P7**), so no act starts or ends one. Nothing on
the page starts a lane (**P12**). A hand of a part by W has no row either, so
only W changes a global rule until **P7** is answered. -/
def Table.machine : Table :=
  { kinds := [
      (.row, { startedBy := .write, sits := .part, level := .is 3, lasts := .untilReplaced,
               naming := .may }),
      (.given, { startedBy := .give, sits := .part, level := .is 2,
                 endedBy := [.holder, .giverById, .oneOwner] }),
      (.lent, { startedBy := .lend, sits := .part, level := .is 2, lasts := .whileSource,
                endedBy := [.holder, .lenderAbove, .oneOwner] }),
      (.hold, { startedBy := .upload, sits := .part, level := .is 3, endedBy := [.holder,
                .winning] }),
      (.rule, { startedBy := .oneOwner, sits := .part, level := .is 1, lasts := .untilReplaced }),
      (.limit, { startedBy := .oneOwner, sits := .part, level := .is 1, lasts := .untilReplaced }),
      (.setting, { startedBy := .oneOwner, sits := .part, level := .is 1,
                   lasts := .untilReplaced }),
      (.ownership, { startedBy := .ownerAct, sits := .fixed, level := .is 1, endedBy := [.ownerAct],
                     endLevel := 1 }),
      (.ownerState, { startedBy := .winning, sits := .fixed, level := .is 1,
                      lasts := .untilReplaced,
                      naming := .must }),
      (.lane, { startedBy := .nobody, sits := .fixed, level := .is 1, endedBy := [.winning],
                endLevel := 1 }),
      (.voice, { startedBy := .herself, sits := .fixed, level := .named, lasts := .whileSource,
                 endedBy := [.holder] }),
      (.challenge, { startedBy := .oneOwner, sits := .fixed, level := .is 1, lasts := .mark }),
      (.here, { startedBy := .herself, sits := .fixed, level := .is 0, lasts := .mark }),
      (.globalRule, { startedBy := .winningOrHanded, sits := .part, level := .is 1,
                      lasts := .untilReplaced,
                      baseOnly := true }),
      (.vault, { startedBy := .door, sits := .fixed, level := .is 0, endedBy := [.holder, .winning],
                 baseOnly := true })] }

/-- The page as written: `LAWS.md` with none of the changes that `PASS-3.md`
asks for. Where the page is silent the entry takes the reading under which
the traces of `PASS-3.md` run, and the comment names the question.

- **L3**: a give is ended by its giver "while her own still stands", by name.
- **P2, P6**: a voice is an act of the fixed path at level 1, so a closed
  lane takes none; only the owner act names the owner state.
- **P7**: an owner writes on every part of the base (law 28), the parts that
  hold global rules, keys, sign-in ways and caps among them.
- **L1, L2, L4, L6, L17, P4**: off.

Where a kind sits is the same on both tables: laws 7, 17 and 34 say it. The
page does not say where a vault entry sits; it is on the fixed path here, as
in `State.base`, so that no reader of a part sees it. -/
def Table.page : Table :=
  { kinds := [
      (.row, { startedBy := .write, sits := .part, level := .is 3, lasts := .untilReplaced,
               naming := .may }),
      (.given, { startedBy := .give, sits := .part, level := .is 2,
                 endedBy := [.holder, .giverByName, .oneOwner] }),
      (.lent, { startedBy := .lend, sits := .part, level := .is 2, lasts := .whileSource,
                endedBy := [.holder, .lenderAbove, .oneOwner] }),
      (.hold, { startedBy := .upload, sits := .part, level := .is 3, endedBy := [.holder,
                .winning] }),
      (.rule, { startedBy := .oneOwner, sits := .part, level := .is 1, lasts := .untilReplaced }),
      (.limit, { startedBy := .oneOwner, sits := .part, level := .is 1, lasts := .untilReplaced }),
      (.setting, { startedBy := .oneOwner, sits := .part, level := .is 1,
                   lasts := .untilReplaced }),
      (.ownership, { startedBy := .ownerAct, sits := .fixed, level := .is 1, endedBy := [.ownerAct],
                     endLevel := 1 }),
      (.ownerState, { startedBy := .winning, sits := .fixed, level := .is 1,
                      lasts := .untilReplaced,
                      naming := .must }),
      (.lane, { startedBy := .nobody, sits := .fixed, level := .is 1, endedBy := [.winning],
                endLevel := 1 }),
      (.voice, { startedBy := .herself, sits := .fixed, level := .is 1, lasts := .whileSource,
                 endedBy := [.holder] }),
      (.challenge, { startedBy := .oneOwner, sits := .fixed, level := .is 1, lasts := .mark }),
      (.here, { startedBy := .herself, sits := .fixed, level := .is 0, lasts := .mark }),
      (.globalRule, { startedBy := .winningOrWrite, sits := .part, level := .is 1,
                      lasts := .untilReplaced,
                      baseOnly := true }),
      (.key, { startedBy := .write, sits := .part, level := .is 3, endedBy := [.holder, .oneOwner],
               baseOnly := true }),
      (.signInWay, { startedBy := .write, sits := .part, level := .is 3, endedBy := [.oneOwner],
                     baseOnly := true }),
      (.cap, { startedBy := .write, sits := .part, level := .is 3, lasts := .untilReplaced,
               baseOnly := true }),
      (.vault, { startedBy := .door, sits := .fixed, level := .is 0, endedBy := [.holder, .winning],
                 baseOnly := true })],
    code := { perPerson := false },
    tActsOnState := false,
    signInAtJudging := false,
    baseAtOwnPosition := false,
    anyVoiceAnswers := false,
    holdOfRoot := false,
    maxChain := none }

/-! ## A first state

Nothing on the page starts a lane (**P12**), and whoever deploys names the
base's first owner (law 23). So a line begins from a state that is given. -/

def Item.ownership (s : Seat) : Item :=
  { id := s.id, kind := .ownership, holder := .person s.person, payload := .body .none,
    place := .fixed }

/-- A lane's first state: its ownerships, its owner state, and its "open". -/
def State.lane (seats : List Seat) (T : Nat) (stateId laneId : Id)
    (timer : Option Nat := none) (signatures : Bool := false) : State :=
  { started := seats.map Item.ownership ++
      [{ id := stateId, kind := .ownerState, holder := .system,
         payload := .body (.owners ⟨seats, T, timer, signatures⟩), slot := some (0, 0),
         place := .fixed },
       { id := laneId, kind := .lane, holder := .system, payload := .body .none,
         place := .fixed }] }

/-- The base's first state: its ownerships and owner state, and the policy it
is deployed with. `ways` are (id, sign-in way); `keys` are (id, person, key);
`persons` are (id, person) for those who have signed in. The base has no
"open". -/
def State.base (seats : List Seat) (T : Nat) (stateId : Id) (ways : List (Id × Nat))
    (keys : List (Id × Nat × Nat)) (persons : List (Id × Nat)) : State :=
  { started := seats.map Item.ownership ++
      [{ id := stateId, kind := .ownerState, holder := .system,
         payload := .body (.owners ⟨seats, T, none, true⟩), slot := some (0, 0),
         place := .fixed }] ++
      ways.map (fun w => { id := w.1, kind := .signInWay, holder := .system,
                           payload := .body (.num w.2), place := .part 0 }) ++
      keys.map (fun k => { id := k.1, kind := .key, holder := .person k.2.1,
                           payload := .body (.num k.2.2), place := .part 1 }) ++
      persons.map (fun p => { id := p.1, kind := .vault, holder := .person p.2,
                              payload := .body .none, place := .fixed }) }

end Machine
