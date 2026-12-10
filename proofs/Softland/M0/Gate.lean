import Softland.M0.Basic

/-!
# M0: the gate's judgment of one act

Store at `f12eebfb`. `judge` says what the gate says of an act against the rows, in the order of
the walk (`gate/walk.clj:32-46, 143-199`): an act-id with an answer; the
declaration; the standing; the lane's limits; the places; the bound of a
holder; the weight. `after` gives the rows that a taken act writes
(`gate/decision.clj:898-1024`, `writes`), and `step` the state after one act.

M0 reads the whole state where the walk reads only the rows that a check
wants (`standing-wanted`, `places-wanted`). Each check reads only rows that
its walk has read by then, so the two give the same word; the harness
(`proofs/compare/`) holds that against the gate's own functions.

Paths are relative to `src-store/softland/store/`.
-/

namespace Softland.M0

/-! ## Sorted lists, as the record's tables -/

def cmpIdNat (a b : Id × Nat) : Ordering := (compare a.1 b.1).then (compare a.2 b.2)

def cmpIdIdNat (a b : Id × Id × Nat) : Ordering :=
  (compare a.1 b.1).then ((compare a.2.1 b.2.1).then (compare a.2.2 b.2.2))

/-- Put `x` in a sorted list, once. -/
def insertSorted {α : Type} (cmp : α → α → Ordering) (x : α) : List α → List α
  | [] => [x]
  | y :: ys =>
    match cmp x y with
    | .lt => x :: y :: ys
    | .eq => y :: ys
    | .gt => y :: insertSorted cmp x ys

def eraseSorted {α : Type} (cmp : α → α → Ordering) (x : α) : List α → List α
  | [] => []
  | y :: ys =>
    match cmp x y with
    | .eq => ys
    | _ => y :: eraseSorted cmp x ys

/-- Write a row at a place, over what was there (`record/in_memory.clj:53`). -/
def setRow (p : Place) (r : Row) : List (Place × Row) → List (Place × Row)
  | [] => [(p, r)]
  | (q, s) :: rest =>
    match compare p q with
    | .lt => (p, r) :: (q, s) :: rest
    | .eq => (p, r) :: rest
    | .gt => (q, s) :: setRow p r rest

/-- The row at a place, none for no row (`record/in_memory.clj:38`, a read of `:fact`). -/
def State.row (s : State) (p : Place) : Option Row :=
  (s.facts.find? (fun x => x.1 == p)).map (·.2)

/-! ## Reading rows -/

/-- `held-permission` (`record/rows.clj:237-250`): what the permission at a
place says; none for no row, an end, a use, or a value that is no permission. -/
def heldPermission : Option Row → Option Perm
  | some (.holds (.perm p)) => some p
  | _ => none

/-- `chain/place` (`gate/chain.clj:49-51`). -/
def permPlace (lane : Id) (id : Nat) : Place := ⟨lane, .uuid id, .permission⟩

/-- `depot-place` (`gate/decision.clj:102-104`). -/
def depotPlace (lane : Id) : Place := ⟨lane, lane, .depot⟩

/-- `limits-place` (`gate/decision.clj:806-810`). -/
def limitsPlace (lane : Id) : Place := ⟨lane, lane, .limits⟩

/-- `place-of` (`gate/decision.clj:92-94`). -/
def placeOf (a : Act) (f : Fact) : Place := ⟨a.lane, f.e, f.k⟩

/-- A lane is made when its depot place holds a row (`gate/decision.clj:288`). -/
def State.laneMade (s : State) (lane : Id) : Bool := (s.row (depotPlace lane)).isSome

/-- `depot-at-making` (`gate/first_act.clj:30-42`): the base on the microbatch
depot, every other lane on the streaming depot. M0 has one gate for each
lane, the one of the depot that the lane starts with: the door sends an act
to its lane's depot (`door.clj:321-328`). -/
def depotAtMaking (lane : Id) : Depot := if lane == .base then .microbatch else .streaming

/-- `permission-fact?` (`gate/decision.clj:110-112`). -/
def permFact (f : Fact) : Bool := f.k == .permission

/-- `end-fact?` (`gate/decision.clj:114-116`). -/
def endFact (f : Fact) : Bool := permFact f && f.v.isNone

/-- What a fact's value says as a permission; the declaration holds every
value under the permission key to that form (`door/declaration.clj:666-672`). -/
def Fact.perm (f : Fact) : Option Perm :=
  match f.v with
  | some (.perm p) => some p
  | _ => none

/-- The bare name of a UUID; a permission sits on one (`door/declaration.clj:659-664`). -/
def Id.uuidNat : Id → Option Nat
  | .uuid n => some n
  | _ => none

/-! ## The chain (`gate/chain.clj`) -/

/-- `max-lent-depth` (`gate/chain.clj:41-47`). -/
def maxLentDepth : Nat := 32

/-- `climb` (`gate/chain.clj:66-96`): the permissions from `id` up, each with
its id, and whether the chain was read to a permission that stands on its
own. -/
def climb (s : State) (lane : Id) (id : Nat) : List (Nat × Perm) × Bool :=
  go (maxLentDepth + 1) id []
where
  go : Nat → Nat → List (Nat × Perm) → List (Nat × Perm) × Bool
    | 0, _, acc => (acc, false)
    | fuel + 1, id, acc =>
      match heldPermission (s.row (permPlace lane id)) with
      | none => (acc, false)
      | some v =>
        let acc := acc ++ [(id, v)]
        match v.lentFrom with
        | none => (acc, true)
        | some l => if maxLentDepth ≤ acc.length then (acc, false) else go fuel l acc

/-- `stands?` (`gate/chain.clj:98-101`). -/
def stands (s : State) (lane : Id) (id : Nat) : Bool := (climb s lane id).2

/-- `meet` (`gate/chain.clj:103-111`). -/
def meet (mine lenders : Allows) : Allows :=
  { see := mine.see && lenders.see, write := mine.write && lenders.write,
    give := mine.give.inter lenders.give, owner := mine.owner && lenders.owner }

/-- `allows-now` (`gate/chain.clj:113-118`). -/
def allowsNow : List Perm → Allows
  | [] => {}
  | p :: rest => rest.foldl (fun acc q => meet acc q.allows) p.allows

/-- `above?` (`gate/chain.clj:120-137`): whether `upper` is a permission that
`lower` is lent from, as the rows say; false at a place that holds no
permission, and after 32 steps. -/
def above (s : State) (lane : Id) (upper lower : Nat) : Bool :=
  go maxLentDepth lower 1
where
  go : Nat → Nat → Nat → Bool
    | 0, _, _ => false
    | fuel + 1, id, n =>
      match (heldPermission (s.row (permPlace lane id))).bind (·.lentFrom) with
      | none => false
      | some l =>
        if l == upper then true
        else if maxLentDepth ≤ n then false
        else go fuel l (n + 1)

/-- `held-by?` (`gate/chain.clj:53-64`): the party is the holder, or the holder
is anyone at all or anyone signed in and the party is a person. The party is
never "not signed in" here: an act's `:who` is required. -/
def heldBy (holder party : Id) : Bool :=
  holder == party || (holder == .anyone && party.kind == some .person) ||
    (holder == .anyoneSignedIn && party.kind == some .person)

/-- What the checks hold of the act's own permission (`under`,
`gate/decision.clj:123-133`). -/
structure Own where
  id : Nat
  says : Perm
  allows : Allows
  depth : Nat

def under (s : State) (a : Act) : Option Own :=
  match a.permission with
  | none => none
  | some id =>
    let vs := (climb s a.lane id).1.map (·.2)
    match vs with
    | [] => none
    | v :: _ => some ⟨id, v, allowsNow vs, vs.length⟩

/-! ## The digest of an act -/

/-- The digest by which a permission for one exact act names its act
(`door/digest.clj:200-229`, `hex-of-the-act`): of the act without its act-id,
its time and its permission. The code's is a SHA-256 of the act's one text;
M0's is Lean's hash of the same parts, its who, its lane and its facts.
Both rest on there being no collision. -/
def hexOf (a : Act) : UInt64 := hash (a.who, a.lane, a.facts)

/-! ## The making act (`gate/first_act.clj`) -/

/-- `first-permission?` (`gate/first_act.clj:97-114`). -/
def firstPermission (a : Act) (v : Perm) : Bool :=
  v.wellFormed &&
    (v.holder.kind == some .person || v.holder.kind == some .system) &&
    (a.lane != .base || v.holder == .system) &&
    (a.who == v.holder || a.who == .system) &&
    v.allows == ownerAllows &&
    v.covers == .defaultGroup a.lane &&
    a.who == v.givenBy &&
    v.under.isNone && v.lentFrom.isNone

/-- `opening-permission?` (`gate/first_act.clj:116-129`). -/
def openingPermission (a : Act) (first : Fact) (v : Perm) : Bool :=
  some a.who == (first.perm.map (·.holder)) &&
    v.holder == .anyone &&
    v.allows == seeOnly &&
    v.covers == .defaultGroup a.lane &&
    a.who == v.givenBy &&
    first.e.uuidNat.isSome && v.under == first.e.uuidNat &&
    v.lentFrom.isNone

/-- `lend-at-making?` (`gate/first_act.clj:131-153`): some of seeing and writing,
to an agent or a run, given by the system under the first permission and
lent from it. -/
def lendAtMaking (a : Act) (first : Fact) (v : Perm) : Bool :=
  v.wellFormed && v.holder.borrower &&
    v.allows.give.isEmpty && !v.allows.owner &&
    v.covers == .defaultGroup a.lane &&
    v.givenBy == .system &&
    first.e.uuidNat.isSome &&
    v.under == first.e.uuidNat && v.lentFrom == first.e.uuidNat

/-- `settings-at-making` (`gate/first_act.clj:155-162`). -/
def settingAtMakingKey (k : Key) : Bool := k == .buildsOn || k == .markedKeys || k == .limits

/-- `setting-at-making?` (`gate/first_act.clj:164-168`). -/
def settingAtMaking (a : Act) (f : Fact) : Bool :=
  settingAtMakingKey f.k && f.e == a.lane && f.v.isSome

/-- `limits-not-the-systems?` (`gate/first_act.clj:170-178`). -/
def limitsNotTheSystems (a : Act) : Bool :=
  a.who != .system && a.facts.any (·.k == .limits)

/-- Remove the first fact equal to `f`: the code removes the first fact by
identity, and no two facts of a declared act are equal (`:place-named-once`). -/
def removeFirst (f : Fact) : List Fact → List Fact
  | [] => []
  | g :: gs => if g == f then gs else g :: removeFirst f gs

/-- `making-form?` (`gate/first_act.clj:226-251`). The test that the gate is
the lane's depot's is true in M0, which sends each act to its lane's gate. -/
def makingForm (a : Act) : Bool :=
  let depotFacts := a.facts.filter (·.k == .depot)
  let gives := a.facts.filter (fun f => f.k == .permission && f.v.isSome)
  let settings := a.facts.filter (fun f => settingAtMakingKey f.k)
  let first := gives.find? (fun f => (f.perm.bind (·.under)).isNone)
  match first with
  | none => false
  | some first =>
    let others := removeFirst first gives
    let forAPerson := a.who == .system &&
      (first.perm.map (·.holder.kind)) == some (some .person)
    a.permission.isNone &&
      a.facts.length == depotFacts.length + gives.length + settings.length &&
      depotFacts.length == 1 &&
      (match depotFacts with
       | [d] => d.e == a.lane && d.v == some (.depot (depotAtMaking a.lane))
       | _ => false) &&
      (match first.perm with
       | some v => firstPermission a v
       | none => false) &&
      others.length ≤ 1 &&
      settings.all (settingAtMaking a) &&
      (if forAPerson then others.all (fun o => (o.perm.map (lendAtMaking a first)) == some true)
       else others.all (fun o => (o.perm.map (openingPermission a first)) == some true))

/-- `making-act?` (`gate/first_act.clj:182-213`). -/
def makingAct (a : Act) : Bool := makingForm a && !limitsNotTheSystems a

/-- `making-act-but-for-its-limits?` (`gate/first_act.clj:215-224`). -/
def makingButForLimits (a : Act) : Bool := limitsNotTheSystems a && makingForm a

/-- `makes-the-lane?` (`gate/decision.clj:215-225`). -/
def makesTheLane (s : State) (a : Act) : Bool :=
  a.permission.isNone && !s.laneMade a.lane && makingAct a

/-! ## The declaration (`door/declaration.clj`) -/

/-- `ceiling` and `floor` of `:facts` (`door/declaration.clj:106, 117`). -/
def factsCeiling : Nat := 1024
def factsFloor : Nat := 1
/-- The default of `:facts` (`door/declaration.clj:68`). -/
def factsDefault : Nat := 256

/-- Whether a value fits the rule of its store key
(`door/declaration.clj:564-572`, `value-fits-its-key?`). Under a plain key any
value goes. -/
def fitsKey (k : Key) (v : Val) : Bool :=
  match k, v with
  | .depot, .depot _ => true
  | .permission, .perm _ => true
  | .whoMayReadActs, .readWord _ => true
  | .buildsOn, .lanes _ => true
  | .markedKeys, .keySet _ => true
  | .limits, .limits _ => true
  | .plain _, _ => true
  | _, _ => false

def wrongValue (a : Act) (k : Key) : Bool :=
  a.facts.any (fun f => f.k == k && match f.v with
    | some v => !fitsKey k v
    | none => false)

def limitsOver (p : Nat → Bool) (a : Act) : Bool :=
  a.facts.any (fun f => f.k == .limits && match f.v with
    | some (.limits l) => match l.facts with
      | some n => p n
      | none => false
    | _ => false)

def placeNamedTwice : List Fact → Bool
  | [] => false
  | f :: fs => fs.any (fun g => g.e == f.e && g.k == f.k) || placeNamedTwice fs

/-- The declaration's check (`door/declaration.clj:813-864`, `check`): the
shape (`act.clj:83-90`), then the rules in their order
(`door/declaration.clj:428-446`). Only the words that an act of M0 can earn are
here; the rest of the rules hold of every act of M0 by its types, or are
about numbers that no act of M0 comes near (`:too-many-based-on`,
`:builds-on-too-many-lanes`, `:too-many-marked-keys`, `:id-too-long`, the
bytes of values). A value of a marked-keys fact is opaque, so
`:marked-key-in-the-stores-namespace` is not modelled. -/
def declaration (a : Act) : Option Word :=
  if !a.who.author then some .whoNotAParty
  else if a.facts.isEmpty then some .emptyAct
  else if wrongValue a .limits then some .limitsFactNotLimits
  else if limitsOver (fun n => factsCeiling < n) a then some .limitOverTheCeiling
  else if limitsOver (fun n => n < factsFloor) a then some .limitBelowTheFloor
  else if factsCeiling < a.facts.length then some .tooManyFactsForTheStore
  else if wrongValue a .depot then some .depotFactNotADepotWord
  else if a.facts.any (fun f => f.k == .permission && !f.e.isUuid) then some .permissionFactNotOnAnId
  else if a.facts.any (fun f => f.k == .permission && f.v.isSome &&
      (match f.perm with
       | some p => !p.wellFormed
       | none => true)) then some .permissionFactNotAPermission
  else if wrongValue a .whoMayReadActs then some .whoMayReadActsFactNotMembersOrEveryone
  else if wrongValue a .buildsOn then some .buildsOnFactNotAListOfLanes
  else if wrongValue a .markedKeys then some .markedKeysFactNotASetOfKeys
  else if placeNamedTwice a.facts then some .placeNamedTwice
  else none

/-! ## Standing (`gate/decision.clj:227-315`) -/

/-- `ends-only-her-own?` (`gate/decision.clj:144-153`). -/
def endsOnlyHerOwn (s : State) (a : Act) : Bool :=
  a.facts.all (fun f => endFact f &&
    (heldPermission (s.row (placeOf a f))).map (·.holder) == some a.who)

/-- `system-writes-only-the-limits?` (`gate/decision.clj:155-169`). -/
def systemWritesOnlyTheLimits (a : Act) : Bool :=
  match a.facts with
  | [f] => a.who == .system && f.k == .limits && f.e == a.lane && f.v.isSome
  | _ => false

/-- `standing` (`gate/decision.clj:227-315`). The word
`:lane-belongs-to-the-other-gate` does not arise: M0 sends each act to the
gate of its lane's depot. -/
def standing (s : State) (a : Act) : Option Word :=
  let made := s.laneMade a.lane
  match a.permission with
  | some id =>
    let row := s.row (permPlace a.lane id)
    match row with
    | none => if made then some .permissionNeverGiven else some .laneNotMade
    | some .cleared => some .permissionEnded
    | some .used => some .permissionUsedUp
    | some (.holds (.perm says)) =>
      if !heldBy says.holder a.who then some .whoNotThePermissionsHolder
      else if (match says.covers with
               | .exactAct h => h != hexOf a
               | _ => false) then some .actNotTheOnePermitted
      else if !stands s a.lane id then some .permissionAboveEnded
      else none
    | some (.holds _) => some .permissionNeverGiven
  | none =>
    if !made && makingAct a then none
    else if !made && makingButForLimits a then some .onlyTheSystemWritesLimits
    else if !made then some .laneNotMade
    else if endsOnlyHerOwn s a then none
    else if systemWritesOnlyTheLimits a then none
    else some .noPermission

/-! ## What a permission lets do (`gate/decision.clj:317-436`) -/

/-- `within-scope?` (`gate/decision.clj:319-328`). -/
def withinScope (inner outer : Covers) : Bool :=
  inner == outer || (outer.isDefault && !inner.isDefault)

/-- `allows-within?` (`gate/decision.clj:330-337`). -/
def allowsWithin (inner outer : Allows) : Bool :=
  (!inner.see || outer.see) && (!inner.write || outer.write) &&
    inner.give.sub outer.give && (!inner.owner || outer.owner)

/-- `allows-added` (`gate/decision.clj:339-348`). -/
def allowsAdded (now before : Allows) : Allows :=
  { see := now.see && !before.see, write := now.write && !before.write,
    give := now.give.diff before.give, owner := now.owner && !before.owner }

/-- `may-pass?` (`gate/decision.clj:350-373`). -/
def mayPass (held rights : Allows) (to : Id) : Bool :=
  let mg := held.give
  !rights.isEmpty &&
    (!to.everyone || mg.everyone) &&
    (!rights.see || (held.see && (to.borrower || mg.see))) &&
    (!rights.write || (held.write && (to.borrower || mg.write))) &&
    (rights.give.isEmpty || (mg.give && rights.give.sub mg)) &&
    (!rights.owner || (held.owner && mg.owner))

/-- `owner-over?` (`gate/decision.clj:375-381`). -/
def ownerOver (own : Option Own) (target : Covers) : Bool :=
  match own with
  | some o => o.allows.owner && withinScope target o.says.covers
  | none => false

/-- `ends-with-no-chain?` (`gate/decision.clj:383-397`): the holder; the giver
under the permission she gave it under, while she may pass what it holds;
an owner over what it covers. -/
def endsWithNoChain (a : Act) (own : Option Own) (t : Perm) : Bool :=
  a.who == t.holder ||
    (match own with
     | some o => a.who == t.givenBy && some o.id == t.under && mayPass o.allows t.allows t.holder
     | none => false) ||
    ownerOver own t.covers

/-- `lender-above` (`gate/decision.clj:399-410`). -/
def lenderAbove (s : State) (a : Act) (own : Option Own) (targetId : Id) : Bool :=
  match own, targetId.uuidNat with
  | some o, some t => a.who == o.says.holder && above s a.lane o.id t
  | _, _ => false

/-- `may-end?` (`gate/decision.clj:412-415`). -/
def mayEnd (s : State) (a : Act) (own : Option Own) (targetId : Id) (t : Perm) : Bool :=
  endsWithNoChain a own t || lenderAbove s a own targetId

/-- `takes-away?` (`gate/decision.clj:417-421`). -/
def takesAway (target new : Perm) : Bool := !allowsWithin target.allows new.allows

/-- `owner-of-the-lane?` (`gate/decision.clj:423-430`). -/
def ownerOfTheLane (lane : Id) : Option Perm → Bool
  | some p => p.allows.owner && !p.holder.everyone && p.lentFrom.isNone &&
      p.covers == .defaultGroup lane
  | none => false

/-- `kept-by-holder?` (`gate/decision.clj:432-436`). -/
def keptByHolder (p : Perm) : Bool := p.covers.isDefault

/-- The test of `:anyone-signed-in` (`gate/decision.clj:549, 594-595`): its keys
are some of `:see` and `:write`. -/
def onlySeesAndWrites (a : Allows) : Bool := a.give.isEmpty && !a.owner

/-! ## Places (`gate/decision.clj:507-802`) -/

/-- `give-fault` (`gate/decision.clj:521-553`). -/
def giveFault (a : Act) (o : Own) (says : Perm) : Option Word :=
  let lent := says.lentFrom
  if a.who != says.givenBy then some .permissionNotGivenByTheActsWho
  else if some o.id != says.under then some .permissionNotUnderTheActsOwn
  else if lent.isSome && lent != some o.id then some .permissionNotLentFromTheActsOwn
  else if o.says.lentFrom.isSome && lent.isNone then some .madeUnderALentPermissionIsLent
  else if says.holder.borrower && lent.isNone then some .anAgentOrARunOnlyBorrows
  else if says.holder == .anyone && says.allows != seeOnly then some .anyoneOnlySees
  else if says.holder == .anyoneSignedIn && !onlySeesAndWrites says.allows then
    some .anyoneSignedInOnlySeesAndWrites
  else if !withinScope says.covers o.says.covers then some .permissionCoversMoreThanTheActsOwn
  else if !mayPass o.allows says.allows says.holder then some .permissionGivesMoreThanItsGiverMay
  else if lent.isSome && maxLentDepth ≤ o.depth then some .permissionLentTooDeep
  else none

/-- `change-fault` (`gate/decision.clj:555-609`). -/
def changeFault (s : State) (a : Act) (o : Own) (targetId : Id) (t says : Perm) : Option Word :=
  if (t.holder, t.givenBy, t.under, t.lentFrom) != (says.holder, says.givenBy, says.under, says.lentFrom) then
    some .aChangeKeepsHolderGiverAndLender
  else if t.covers != says.covers then some .changingWhatAPermissionCoversNotBuilt
  else if t.allows == says.allows then some .changeChangesNothing
  else if says.holder == .anyone && says.allows != seeOnly then some .anyoneOnlySees
  else if says.holder == .anyoneSignedIn && !onlySeesAndWrites says.allows then
    some .anyoneSignedInOnlySeesAndWrites
  else if takesAway t says && !mayEnd s a (some o) targetId t then some .mayNotLowerThePermission
  else
    let added := allowsAdded says.allows t.allows
    if added.isEmpty then none
    else if t.lentFrom.isSome && t.lentFrom != some o.id then some .permissionNotLentFromTheActsOwn
    else if t.lentFrom.isNone && o.says.lentFrom.isSome then some .madeUnderALentPermissionIsLent
    else if !withinScope t.covers o.says.covers then some .permissionCoversMoreThanTheActsOwn
    else if !mayPass o.allows added says.holder then some .permissionGivesMoreThanItsGiverMay
    else none

/-- `end-fault` (`gate/decision.clj:611-642`). -/
def endFault (s : State) (a : Act) (own : Option Own) (row : Option Row) (f : Fact) : Option Word :=
  match row with
  | none => some .noPermissionToEnd
  | some .cleared => some .permissionAlreadyEnded
  | some .used => some .permissionAlreadyUsed
  | some (.holds (.perm t)) => if mayEnd s a own f.e t then none else some .mayNotEndThePermission
  | some (.holds _) => some .noPermissionToEnd

/-- `fact-fault` (`gate/decision.clj:644-684`). Of a fact under a plain key the
code reads no value (`door/declaration.clj:755-773`), so the branch of a store
key's retract asks only of store keys. -/
def factFault (s : State) (a : Act) (own : Option Own) (f : Fact) : Option Word :=
  let row := s.row (placeOf a f)
  let retract := f.v.isNone
  if permFact f && retract then endFault s a own row f
  else if permFact f then
    match own with
    | none => some .noPermission
    | some o =>
      match row, f.perm with
      | none, some says => giveFault a o says
      | none, none => some .permissionFactNotAPermission
      | some r, some says =>
        match heldPermission (some r) with
        | some t => changeFault s a o f.e t says
        | none => some .aPermissionIdTakesOnePermission
      | some _, none => some .permissionFactNotAPermission
  else if f.k.store && retract then some .storeKeyRetractNotBuilt
  else if f.k == .depot && f.v != some (.depot (depotAtMaking a.lane)) then some .changingADepotNotDecided
  else if f.k == .depot then some .storeKeyTakesOneWrite
  else if f.k == .limits then (if a.who == .system then none else some .onlyTheSystemWritesLimits)
  else if f.k.secondWrite then
    (if ownerOver own (.defaultGroup a.lane) then none else some .onlyAnOwnerWritesASetting)
  else if !((own.map (·.allows.write)).getD false) then some .permissionDoesNotAllowWriting
  else none

/-- `owners-moved` (`gate/decision.clj:440-457`): the ids of the lane's owner
permissions that the act takes away, and of those that it makes. -/
def ownersMoved (s : State) (a : Act) : List Id × List Id :=
  a.facts.foldl (fun (acc : List Id × List Id) f =>
    if !permFact f then acc
    else
      let was := ownerOfTheLane a.lane (heldPermission (s.row (placeOf a f)))
      let is := ownerOfTheLane a.lane f.perm
      if was && !is then (acc.1 ++ [f.e], acc.2)
      else if is && !was then (acc.1, acc.2 ++ [f.e])
      else acc) ([], [])

/-- How many owner permissions of the lane stand on their own, as the gate
keeps them (`gate/decision.clj:69-76`; `record/in_memory.clj:39`). -/
def State.ownersCount (s : State) (lane : Id) : Nat := (s.owners.filter (·.1 == lane)).length

/-- `whole-fault` (`gate/decision.clj:686-714`). -/
def wholeFault (s : State) (a : Act) : Option Word :=
  let endedHere := (a.facts.filter endFact).map (·.e)
  let (out, inn) := ownersMoved s a
  if a.facts.any (fun f => permFact f && f.v.isSome && (s.row (placeOf a f)).isNone &&
      (match f.perm.bind (·.lentFrom) with
       | some l => endedHere.contains (.uuid l)
       | none => false)) then some .permissionLentFromOneTheActEnds
  else if !out.isEmpty && inn.isEmpty && s.ownersCount a.lane ≤ out.length then
    some .laneWouldHaveNoOwner
  else none

/-- `fault-before-the-bound` (`gate/decision.clj:716-726`). No fact of M0 names
a fact to replace, so `:replaced-fact-not-current` does not arise. -/
def faultBeforeTheBound (s : State) (a : Act) : Option Word :=
  match a.facts.findSome? (fun f => if f.k.setting && f.e != a.lane then some Word.settingNotOnTheLane else none) with
  | some w => some w
  | none =>
    if makesTheLane s a then none
    else
      let own := under s a
      match a.facts.findSome? (factFault s a own) with
      | some w => some w
      | none => wholeFault s a

/-- `max-holder-permissions` (`record/rows.clj:504-522`). -/
def maxHolderPermissions : Nat := 32

/-- `by-holder-moves` (`gate/decision.clj:728-747`): for each holder that the act
gives a permission over the default group, how many keys go in and out. -/
def byHolderMoves (s : State) (a : Act) : List (Id × Nat × Nat) :=
  let moved : List (Id × Bool) := a.facts.filterMap (fun f =>
    if !permFact f then none
    else
      let was := heldPermission (s.row (placeOf a f))
      match f.perm, was with
      | some is, none => if keptByHolder is then some (is.holder, true) else none
      | none, some w => if keptByHolder w then some (w.holder, false) else none
      | _, _ => none)
  let holders := (moved.filter (·.2)).map (·.1) |>.eraseDups
  holders.map (fun h => (h, (moved.filter (· == (h, true))).length, (moved.filter (· == (h, false))).length))

/-- How many keys a holder's run in the order by holder holds in a lane
(`record/in_memory.clj:41`). The code counts to one key past the bound and
one for each key that the act takes out (`gate/decision.clj:749-755`); the
whole count gives the same word. -/
def State.holderCount (s : State) (lane holder : Id) : Nat :=
  (s.byHolder.filter (fun x => x.1 == lane && x.2.1 == holder)).length

/-- `holders-fault` (`gate/decision.clj:764-788`). -/
def holdersFault (s : State) (a : Act) : Option Word :=
  let making := makesTheLane s a
  if (byHolderMoves s a).any (fun (h, inn, out) =>
      let before : Int := if making then 0 else s.holderCount a.lane h
      (maxHolderPermissions : Int) < before - out + inn) then
    some .holderWouldHoldTooManyPermissions
  else none

/-- `places` (`gate/decision.clj:790-802`). -/
def places (s : State) (a : Act) : Option Word :=
  match faultBeforeTheBound s a with
  | some w => some w
  | none => holdersFault s a

/-! ## The lane's limits (`gate/walk.clj:159-168`) -/

/-- `limits-at-making` (`gate/first_act.clj:253-263`). -/
def limitsAtMaking (a : Act) : Limits :=
  match a.facts.findSome? (fun f => if f.k == .limits && f.e == a.lane then
      (match f.v with
       | some (.limits l) => some l
       | _ => none) else none) with
  | some l => l
  | none => {}

/-- `limits-of` (`gate/decision.clj:812-817`): what the row names, or every default. -/
def limitsOf : Option Row → Limits
  | some (.holds (.limits l)) => l
  | _ => {}

/-- `held-to` (`door/declaration.clj:866-883`), for the one number of M0. -/
def heldTo (a : Act) (l : Limits) : Option Word :=
  if (l.facts.getD factsDefault) < a.facts.length then some .tooManyFacts else none

/-! ## The judgment, and the rows after -/

/-- What the gate says of an act (`gate/walk.clj:143-199, 226-245`). The weight
of an act of M0 is within `max-kept-weight` (`gate/decision.clj:1028-1069`),
so `:too-heavy-to-keep` does not arise. -/
def judge (s : State) (a : Act) : Verdict :=
  if s.answered.contains (a.lane, a.id) then .repeat
  else match declaration a with
  | some w => .refused w
  | none =>
    match standing s a with
    | some w => .refused w
    | none =>
      let lim := if makesTheLane s a then limitsAtMaking a else limitsOf (s.row (limitsPlace a.lane))
      match heldTo a lim with
      | some w => .refused w
      | none =>
        match places s a with
        | some w => .refused w
        | none => .passed

/-- The rows that a taken act writes (`gate/decision.clj:923-983`,
`permission-writes`, `accept-writes`, `use-of-its-permission`), in their
order: each fact's row; beside each give, change and end, its key in the
order by holder and its place among the lane's owners; then the use of a
permission for one exact act. -/
def accept (s : State) (a : Act) : State :=
  let facts := a.facts.foldl (fun fs f =>
    setRow (placeOf a f) (match f.v with
      | some v => .holds v
      | none => .cleared) fs) s.facts
  let (owners, byHolder) := a.facts.foldl (fun (acc : List (Id × Nat) × List (Id × Id × Nat)) f =>
    if !permFact f then acc
    else match f.e.uuidNat with
      | none => acc
      | some e =>
        let was := heldPermission (s.row (placeOf a f))
        let is := f.perm
        let bh := match is, was with
          | some i, _ => if keptByHolder i then insertSorted cmpIdIdNat (a.lane, i.holder, e) acc.2 else acc.2
          | none, some w => if keptByHolder w then eraseSorted cmpIdIdNat (a.lane, w.holder, e) acc.2 else acc.2
          | none, none => acc.2
        let wasO := ownerOfTheLane a.lane was
        let isO := ownerOfTheLane a.lane is
        let ow := if isO && !wasO then insertSorted cmpIdNat (a.lane, e) acc.1
          else if wasO && !isO then eraseSorted cmpIdNat (a.lane, e) acc.1
          else acc.1
        (ow, bh)) (s.owners, s.byHolder)
  let facts := match a.permission with
    | some p =>
      let k := permPlace a.lane p
      match heldPermission (s.row k) with
      | some h =>
        if !h.covers.isDefault && !a.facts.any (fun f => endFact f && placeOf a f == k) then
          setRow k .used facts
        else facts
      | none => facts
    | none => facts
  { s with facts := facts, owners := owners, byHolder := byHolder }

/-- The answer under the act-id is written for a taken act and a refused one
alike (`gate/decision.clj:1020-1024`): a later act under the same act-id is
not decided (`gate/walk.clj:232-235`). This is the one thing of a refused act
that the gate keeps and a later judgment reads. -/
def answer (s : State) (a : Act) : State :=
  { s with answered := insertSorted cmpIdNat (a.lane, a.id) s.answered }

/-- One step: the rows after a taken act, with its answer; a refused act's
answer alone; nothing for an act-id that had an answer. -/
def step (s : State) (a : Act) : State :=
  match judge s a with
  | .passed => answer (accept s a) a
  | .refused _ => answer s a
  | .repeat => s

end Softland.M0
