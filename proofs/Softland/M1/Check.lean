import Std.Data.HashSet
import Softland.Search
import Softland.M1.World

/-!
# M1 held to the theory: a check for each sentence, in small worlds

Each check reads the questions of `Softland.M1.Design` on M1's states (the
computable functions they are made of) and is run over the states of a world,
breadth first from its `pre`, so that a break found first has a shortest
history in that world. A check says, at a state or a step: the premise is not
met (`skip`), it is met and the sentence holds (`ok`), or it breaks (`bad`). A
sentence that is never met in a world is reported as empty there, never as
standing. Nothing here is a proof.

"Closed for good" is read on M1 as `cfg`: the layer is closed by its holders,
or it is K, or it is the own layer of a party that is not a person. Why this
is exactly M1's: a closed layer has no holder and no "may" to change or give,
and no act reopens it; K and the own layer of an agent, a run, the software's
name or whoever deploys are never started, and nobody ever may change or give
in them; every other layer has a holder or a person who may start it, who can
always write one thing in it (the bound is never below 1), so it is not closed
for good.
-/

namespace Softland.M1.Check

open Std Softland.M1 Softland.M1.World Softland.M1.Text

/-! ## Outcomes -/

inductive Out where
  | skip
  | ok
  | bad (msg : String)
  deriving Inhabited

def okIf (b : Bool) (msg : Unit → String) : Out := if b then .ok else .bad (msg ())

/-- The first `bad` of a list of outcomes, else `ok` if any is `ok`. -/
def Out.all (l : List Out) : Out := Id.run do
  let mut seen := false
  for o in l do
    match o with
    | .bad m => return .bad m
    | .ok => seen := true
    | .skip => pure ()
  return if seen then .ok else .skip

def firstBad {α : Type} (l : List α) (f : α → Out) : Out := Out.all (l.map f)

/-! ## The questions, as M1 answers them -/

def deeds : List D := [.see, .change, .give]

def cfg (s : St) (L : Layer) : Bool :=
  closedB s L || L == .code || (match L with
    | .own p => !p.isPerson
    | _ => false)

def someone (s : St) (p : Party) : Bool := (p.kind == .person || p.kind == .agent) && hereB s p

def holdersOf (s : St) (L : Layer) : List Party := (s.get L).holders

def belowOf (s : St) (L : Layer) : List Layer := (s.get L).below.map (·.1)

def lentDown (s : St) (L : Layer) (p q : Party) : Bool := lentDownB (s.get L) p q

def sentForAHolder (s : St) (a : Act) (L : Layer) : Bool :=
  holdsB s a.who L || (holdersOf s L).any (fun r => lentDown s L a.who r)

/-- The parties whose "may" ties to a root (`TiesTo`): the least set that holds
each root that may, and each party that may and has it from one in the set. -/
def tied (ps : List Party) (s : St) (dd : D) (L : Layer) (x : Thing) (root : Party → Bool) :
    List Party := Id.run do
  let mut t := ps.filter (fun p => root p && mayB s p dd L x)
  for _ in [0:ps.length] do
    let more := ps.filter (fun p => !t.contains p && mayB s p dd L x &&
      t.any (fun q => cameFromB s p dd L x q))
    if more.isEmpty then break
    t := t ++ more
  return t

/-- The parties of the universe and every party the state names. -/
def partiesOf (w : World) (s : St) : List Party :=
  dedup (w.uParties ++ s.here ++ (s.layers.flatMap fun (_, ls) => ls.holders ++ ls.grants.map (·.to) ++
    ls.grants.map (·.src)))

/-- What one layer answers: says, may and whence, lent, below and staying,
holds, number, answers. The first that differs between two states. -/
def layerDiff (w : World) (s t : St) (L : Layer) : Option String := Id.run do
  let ps := dedup (partiesOf w s ++ partiesOf w t)
  for x in w.uThings do
    if saysB s L x != saysB t L x then
      return some s!"what {layerText L} says at {thingText x} ({sText (saysB s L x)} to {sText (saysB t L x)})"
  for p in ps do
    for dd in deeds do
      for x in w.uThings do
        if mayB s p dd L x != mayB t p dd L x then
          return some s!"whether {partyText p} may {dText dd} {thingText x} of {layerText L} ({mayB s p dd L x} to {mayB t p dd L x})"
        for q in ps do
          if cameFromB s p dd L x q != cameFromB t p dd L x q then
            return some s!"whether {partyText p}'s {dText dd} {thingText x} of {layerText L} came from {partyText q} ({cameFromB s p dd L x q} to {cameFromB t p dd L x q})"
          if lentB s p dd L x q != lentB t p dd L x q then
            return some s!"whether {partyText p}'s {dText dd} {thingText x} of {layerText L} is lent from {partyText q}"
  if (s.get L).below != (t.get L).below then
    return some s!"what {layerText L} rests on, or where it stays"
  for p in ps do
    if holdsB s p L != holdsB t p L then
      return some s!"whether {partyText p} holds {layerText L} ({holdsB s p L} to {holdsB t p L})"
    if answersForB s p L != answersForB t p L then
      return some s!"whether {partyText p} answers for {layerText L} ({answersForB s p L} to {answersForB t p L})"
  if (s.get L).number != (t.get L).number then
    return some s!"the number of {layerText L}"
  return none

/-- The parts of a layer's state that the questions read, the line, the open
voices and the point apart. -/
def lsCore (ls : LS) := (ls.says, ls.holders, ls.number, ls.below, ls.closed, ls.seers, ls.grants, ls.answerers)

def layersOf (w : World) (s t : St) : List Layer := dedup (w.uLayers s ++ w.uLayers t)

/-- `Unchanged`: the first question that differs. -/
def unchangedDiff (w : World) (s t : St) : Option String := Id.run do
  let Ls := layersOf w s t
  let fast := s.here == t.here && Ls.all (fun L => lsCore (s.get L) == lsCore (t.get L))
  if fast then return none
  for L in Ls do
    if let some m := layerDiff w s t L then return some m
    for x in w.uThings do
      if readsB s L x != readsB t L x then
        return some s!"what a read from {layerText L} gives at {thingText x}"
  for p in partiesOf w s do
    if hereB s p != hereB t p then return some s!"whether {partyText p} is here"
  return none

/-! ## Each act -/

/-- One step, as the "each act" checks see it: the world, the state before,
the act, its verdict, the state after; and, computed once, the layers whose
parts that the questions read differ, and whether who is here changed. Where
who is here changed, every layer counts as changed (a made layer's rule for
who may start it, and who answers for G, read it). -/
structure Ctx where
  w : World
  s : St
  a : Act
  h : Bool
  t : St
  layers : List Layer
  changed : List Layer
  hereChanged : Bool
  /-- Every line of the state after begins with the same entries as before. -/
  linesGrew : Bool

def mkCtx (w : World) (sLayers : List Layer) (s : St) (a : Act) (h : Bool) (t : St) : Ctx :=
  let Ls := addNew a.line sLayers
  let hc := s.here != t.here
  let ch := if hc then Ls else Ls.filter (fun L => lsCore (s.get L) != lsCore (t.get L))
  let grew := Ls.all fun L => let l := (s.get L).line; (t.get L).line.take l.length == l
  { w := w, s := s, a := a, h := h, t := t, layers := Ls, changed := ch, hereChanged := hc, linesGrew := grew }

structure StepCheck where
  name : String
  f : Ctx → Out

instance : Inhabited StepCheck := ⟨⟨"", fun _ => .skip⟩⟩

def hasSaid (s : St) (a : Act) (r : Party) (L : Layer) (said : Act → Bool) : Bool :=
  (a.who == r && a.line == L && said a) || (recordOf s L).any (fun b => b.who == r && said b)

def numberHasSaid (s : St) (a : Act) (L : Layer) (ex : Party → Bool) (said : Act → Bool) : Bool :=
  let hs := (holdersOf s L).filter (fun r => !ex r && hasSaid s a r L said)
  decide ((s.get L).number ≤ hs.length)

def allHaveSaid (s : St) (a : Act) (L : Layer) (said : Act → Bool) : Bool :=
  (holdersOf s L).all (fun r => hasSaid s a r L said)

def saidText (s : St) (a : Act) (L : Layer) (said : Act → Bool) : String :=
  let hs := holdersOf s L
  s!"holders {hs.map partyText}, number {(s.get L).number}, of them said it: {(hs.filter (fun r => hasSaid s a r L said)).map partyText}"

/-- The asks above an ask, at any distance, through the asks it names. -/
def passedFrom : Nat → Act → List Act
  | 0, _ => []
  | n + 1, a => if !a.isAsk then [] else
    let up := a.named.filter Act.isAsk
    up ++ up.flatMap (passedFrom n)

def judgedAtL (s : St) (L : Layer) : Nat :=
  if L == .ground then (s.get .ground).line.length else (s.get L).point

def stepChecks : List StepCheck := [
  ⟨"RecordGrows", fun c =>
    firstBad c.layers fun L =>
      okIf ((recordOf c.t L).take (recordOf c.s L).length == recordOf c.s L) fun _ => s!"the line of {layerText L} lost an act"⟩,
  ⟨"EveryActKept", fun c =>
    okIf (recordOf c.t c.a.line == recordOf c.s c.a.line ++ [c.a] &&
      c.layers.all (fun L => L == c.a.line || recordOf c.t L == recordOf c.s L))
      fun _ => "the act is not at the end of its line, or another line moved"⟩,
  ⟨"RefusedChangesNothing", fun c =>
    if c.h then .skip else if c.changed.isEmpty then .ok else match unchangedDiff c.w c.s c.t with
      | some m => .bad s!"refused, and it changed {m}"
      | none => .ok⟩,
  ⟨"ActsChangeOnlyTheirLayer", fun c =>
    firstBad c.layers fun L => if L == c.a.line then .skip else
      if !c.changed.contains L then .ok else match layerDiff c.w c.s c.t L with
      | some m => .bad s!"an act on {layerText c.a.line}'s line changed {m}"
      | none => .ok⟩,
  ⟨"NamesOnlyEarlier", fun c =>
    if !c.h || c.a.named.isEmpty then .skip else
    firstBad c.a.named fun b => okIf ((recordOf c.s b.line).contains b) fun _ => s!"it names [{actText b}], not on the record"⟩,
  ⟨"PointsKeep", fun c =>
    -- what a layer said at a point is replayed from the entries up to it: where
    -- every line kept its entries, every old point keeps what it said
    if c.linesGrew then .ok else
    firstBad c.layers fun L =>
      let n := (recordOf c.s L).length
      firstBad (List.range (n + 1)) fun k => firstBad c.w.uThings fun x =>
        okIf (saidAtB c.t L k x == saidAtB c.s L k x) fun _ => s!"what {layerText L} said at point {k} at {thingText x} moved"⟩,
  ⟨"OnlyWithStanding", fun c =>
    firstBad c.changed fun L => firstBad c.w.uThings fun x =>
      if saysB c.t L x == saysB c.s L x then .skip else
      okIf (mayB c.s c.a.who .change L x) fun _ => s!"{partyText c.a.who} changed {thingText x} of {layerText L} and might not"⟩,
  ⟨"GivenByAHolder", fun c =>
    let ps := dedup (partiesOf c.w c.s ++ partiesOf c.w c.t)
    firstBad c.changed fun L => firstBad ps fun q => firstBad deeds fun dd => firstBad c.w.uThings fun x =>
      if mayB c.t q dd L x && !mayB c.s q dd L x then
        okIf (mayB c.s c.a.who dd L x) fun _ => s!"{partyText q} came to {dText dd} {thingText x} of {layerText L}, which {partyText c.a.who} might not"
      else .skip⟩,
  ⟨"HoldingGivenByAHolder", fun c =>
    firstBad c.changed fun L => firstBad (holdersOf c.t L) fun q =>
      if holdsB c.s q L then .skip else
      okIf ((holdersOf c.s L).isEmpty || sentForAHolder c.s c.a L) fun _ =>
        s!"{partyText q} came to hold {layerText L}, held by {(holdersOf c.s L).map partyText}; the sender holds it not, nor under a lend from one who does"⟩,
  ⟨"LayerDeedsAreHolders", fun c =>
    firstBad c.changed fun L =>
      if (c.s.get L).number == (c.t.get L).number && (c.s.get L).below == (c.t.get L).below then .skip else
      okIf ((holdersOf c.s L).isEmpty || sentForAHolder c.s c.a L) fun _ =>
        s!"{partyText c.a.who} changed the number, resting or staying of {layerText L}, held by {(holdersOf c.s L).map partyText}"⟩,
  ⟨"NothingComesAlong", fun c =>
    let ps := dedup (partiesOf c.w c.s ++ partiesOf c.w c.t)
    firstBad c.changed fun L =>
      let root := fun r => holdsB c.t r L
      let first := if (holdersOf c.t L).isEmpty then .skip else firstBad c.w.uThings fun x =>
        if saysB c.s L x == .silent && saysB c.t L x != .silent then
          firstBad deeds fun dd => let ti := tied ps c.t dd L x root
            firstBad ps fun p => if mayB c.t p dd L x then
              okIf (ti.contains p) fun _ => s!"{layerText L} now says {thingText x}; {partyText p}'s {dText dd} there ties to no holder"
              else .skip
        else .skip
      let second := if (holdersOf c.s L).isEmpty then .skip else firstBad (holdersOf c.t L) fun p =>
        if holdsB c.s p L then .skip else
        firstBad c.w.uThings fun x => firstBad deeds fun dd => let ti := tied ps c.t dd L x root
          firstBad ps fun q => if mayB c.t q dd L x then
            okIf (ti.contains q) fun _ => s!"{partyText p} came to hold {layerText L}; {partyText q}'s {dText dd} {thingText x} ties to no holder"
            else .skip
      Out.all [first, second]⟩,
  ⟨"LentNeverEndsItsSource", fun c =>
    let ps := partiesOf c.w c.s
    firstBad c.layers fun L => firstBad ps fun q =>
      if !lentDown c.s L c.a.who q then .skip else
      if !c.changed.contains L then .ok else
      Out.all [okIf (!holdsB c.s q L || holdsB c.t q L) (fun _ => s!"{partyText q}, from whom {partyText c.a.who} has a lend in {layerText L}, no longer holds it"),
        firstBad deeds fun dd => firstBad c.w.uThings fun x =>
          okIf (!mayB c.s q dd L x || mayB c.t q dd L x) fun _ =>
            s!"{partyText q}, from whom {partyText c.a.who} has a lend in {layerText L}, may no longer {dText dd} {thingText x}"]⟩,
  ⟨"EndedOnlyByTheNumber", fun c =>
    firstBad c.changed fun L => firstBad (holdersOf c.s L) fun p =>
      if holdsB c.t p L || c.a.who == p || cfg c.t L then .skip else
      let said := fun b => b.voiceOf == some (.endHolding p)
      okIf (numberHasSaid c.s c.a L (· == p) said) fun _ =>
        s!"{partyText p}'s holding of {layerText L} ended; {saidText c.s c.a L said}"⟩,
  ⟨"LetInOnlyByTheNumber", fun c =>
    firstBad c.changed fun L =>
      if (holdersOf c.s L).isEmpty then .skip else
      firstBad (holdersOf c.t L) fun q =>
        if holdsB c.s q L then .skip else
        let said := fun b => b.voiceOf == some (.letIn q)
        okIf (numberHasSaid c.s c.a L (fun _ => false) said || allHaveSaid c.s c.a L said) fun _ =>
          s!"{partyText q} came to hold {layerText L}; {saidText c.s c.a L said}"⟩,
  ⟨"NumberLoweredOnlyByTheNumber", fun c =>
    firstBad c.changed fun L =>
      if (holdersOf c.s L).isEmpty || !decide ((c.t.get L).number < (c.s.get L).number) then .skip else
      let said := fun b => b.voiceOf == some (.setNumber (c.t.get L).number)
      okIf (numberHasSaid c.s c.a L (fun _ => false) said || allHaveSaid c.s c.a L said) fun _ =>
        s!"the number of {layerText L} was lowered to {(c.t.get L).number}; {saidText c.s c.a L said}"⟩,
  ⟨"ClosedOnlyByTheNumber", fun c =>
    firstBad c.changed fun L =>
      if (holdersOf c.s L).isEmpty || !cfg c.t L || cfg c.s L then .skip else
      let said := fun b => b.closes == some L
      okIf (numberHasSaid c.s c.a L (fun _ => false) said || allHaveSaid c.s c.a L said) fun _ =>
        s!"{layerText L} was closed for good; {saidText c.s c.a L said}"⟩,
  ⟨"ClosedOnlyOnPurpose", fun c =>
    firstBad c.layers fun L =>
      if !cfg c.t L || cfg c.s L then .skip else
      okIf (c.a.closes == some L && c.h && holdsB c.s c.a.who L) fun _ => s!"{layerText L} was closed for good by an act that is not a heard close by a holder"⟩,
  ⟨"PointNeverGoesBack", fun c =>
    Out.all [
      firstBad c.layers (fun L => if L == c.a.line then .skip else
        okIf (judgedAtL c.t L == judgedAtL c.s L) fun _ => s!"an act on {layerText c.a.line}'s line moved the point of {layerText L}"),
      firstBad c.layers (fun L => okIf (judgedAtL c.s L ≤ judgedAtL c.t L) fun _ => s!"the point of {layerText L} went back"),
      if !c.h then .skip else
        okIf (judgedAtL c.s c.a.line ≤ (recordOf c.s .ground).length && judgedAtL c.s c.a.line ≤ judgedAtL c.t c.a.line)
          fun _ => "the act is judged at a point G's line does not have, or its line's point went back"]⟩,
  ⟨"EntryFollowsGround", fun c =>
    if !c.hereChanged then .skip else
    firstBad (partiesOf c.w c.t) fun p =>
      if !p.isPerson || hereB c.s p || !hereB c.t p then .skip else
      okIf ((belowOf c.t (.own p)).contains .ground && stayOf (c.t.get (.own p)) .ground == none)
        fun _ => s!"{partyText p} entered and her own layer does not follow G"⟩,
  ⟨"ReadsMoveOnlyWithWhatSheFollows", fun c =>
    firstBad c.layers fun L =>
      if L == c.a.line then .skip else
      if !(!(belowOf c.s L).contains c.a.line || (c.a.line == .ground && stayOf (c.s.get L) .ground != none)) then .skip else
      if c.changed.isEmpty then .ok else
      firstBad (c.w.uThings.filter (· != .bound)) fun x =>
        okIf (readsB c.t L x == readsB c.s L x) fun _ =>
          s!"a read from {layerText L} at {thingText x} moved from {sText (readsB c.s L x)} to {sText (readsB c.t L x)} by an act on {layerText c.a.line}'s line"⟩,
  ⟨"EntryGivesOwnLayer", fun c =>
    if !c.hereChanged then .skip else
    let ps := partiesOf c.w c.t
    firstBad ps fun p =>
      if !p.isPerson || hereB c.s p || !hereB c.t p then .skip else
      let L := Layer.own p
      Out.all [
        okIf (holdsB c.t p L && answersForB c.t p L) (fun _ => s!"{partyText p} entered and does not hold or answer for her own layer"),
        firstBad deeds (fun dd => firstBad c.w.uThings fun x => okIf (mayB c.t p dd L x) fun _ => s!"{partyText p} entered and may not {dText dd} {thingText x} of her own layer"),
        firstBad ps (fun q => if q == p then .skip else
          Out.all [okIf (!holdsB c.t q L) (fun _ => s!"{partyText q} holds {partyText p}'s new layer"),
            firstBad deeds fun dd => firstBad c.w.uThings fun x =>
              okIf (!mayB c.t q dd L x) fun _ => s!"{partyText p} entered; {partyText q} may {dText dd} {thingText x} of her own layer"])]⟩,
  ⟨"GroundChangedAsOneself", fun c =>
    if c.w.uThings.all (fun x => saysB c.s .ground x == saysB c.t .ground x) then .skip else
    okIf (c.a.who.kind != .software) fun _ => "the software's name changed G"⟩,
  ⟨"AskChangesNothing", fun c =>
    if c.a.asks.isNone then .skip else if c.changed.isEmpty then .ok else match unchangedDiff c.w c.s c.t with
      | some m => .bad s!"an ask changed {m}"
      | none => .ok⟩,
  ⟨"ReplyNamesItsAsk", fun c =>
    match c.a.replies with
    | some (q, _) => if !c.h then .skip else
      okIf (c.a.named.contains q && (recordOf c.s q.line).contains q && (match q.asks with
        | some L => answersForB c.s c.a.who L
        | none => false)) fun _ => "a heard reply that names no ask on the record, or by one who does not answer"
    | none => .skip⟩,
  ⟨"AskIsShown", fun c =>
    match c.a.asks with
    | some L => if !c.h then .skip else
      firstBad (partiesOf c.w c.t) fun p => if !answersForB c.t p L then .skip else
        okIf (shownB c.t p c.a) fun _ => s!"{partyText p} answers for {layerText L} and is not shown the ask"
    | none => .skip⟩,
  ⟨"AnswerIsShown", fun c =>
    if !c.h then .skip else
    firstBad (c.a.named.filter Act.isAsk) fun q => okIf (shownB c.t q.who c.a) fun _ => s!"{partyText q.who} is not shown an act that names her ask"⟩,
  ⟨"NoChainRevisits", fun c =>
    if !c.h then .skip else
    firstBad (passedFrom 8 c.a) fun q =>
      okIf (c.a.asks != q.asks && c.a.asks != some q.line) fun _ => s!"the ask comes back to a layer of [{actText q}]"⟩,
  ⟨"NeedsCodeNamesARequest", fun c =>
    match c.a.replies with
    | some (q, .needsCode) =>
      if !c.h || q.asks != some .ground then .skip else
      okIf (c.a.named.any fun b => b.asks == some .code && (recordOf c.s b.line).contains b && b.named.contains q)
        fun _ => "a heard 'needs code' to an ask to G names no ask to K that names it"
    | _ => .skip⟩,
  ⟨"RoadStaysShown, as before the mend (X126)", fun c =>
    -- d4 keeps no "shown" with the act: each step, everyone shown an ask or a
    -- reply before it must be shown it after (a reach is a run of steps)
    firstBad (dedup ((allEntries c.s).filter (fun e => e.act.isAsk || e.act.replies.isSome) |>.map (·.act))) fun a =>
      firstBad (shownTo c.s a) fun p => okIf (shownB c.t p a) fun _ => s!"{partyText p} is no longer shown [{actText a}]"⟩]



/-! ## Always -/

structure AlwaysCheck where
  name : String
  f : World → St → Out

instance : Inhabited AlwaysCheck := ⟨⟨"", fun _ _ => .skip⟩⟩

def alwaysChecks : List AlwaysCheck := [
  ⟨"PointsKeep", fun w s => firstBad (w.uLayers s) fun L => firstBad w.uThings fun x =>
    okIf (saidAtB s L (recordOf s L).length x == saysB s L x) fun _ => s!"{layerText L} at its newest point did not say what it says now"⟩,
  ⟨"TiesBackToAPerson", fun w s =>
    let ps := partiesOf w s
    firstBad (w.uLayers s) fun L => firstBad deeds fun dd => firstBad w.uThings fun x =>
      let ti := tied ps s dd L x (fun r => r.isPerson && !ps.any (fun q => cameFromB s r dd L x q))
      firstBad ps fun p => if !mayB s p dd L x then .skip else
        okIf (ti.contains p) fun _ => s!"{partyText p} may {dText dd} {thingText x} of {layerText L}, tied to no person who has it from nobody"⟩,
  ⟨"HoldersArePeople", fun w s => firstBad (w.uLayers s) fun L => firstBad (holdersOf s L) fun p =>
    okIf p.isPerson fun _ => s!"{partyText p} holds {layerText L}"⟩,
  ⟨"HolderMayAll", fun w s => firstBad (w.uLayers s) fun L => firstBad (holdersOf s L) fun p =>
    firstBad deeds fun dd => firstBad w.uThings fun x => okIf (mayB s p dd L x) fun _ => s!"{partyText p} holds {layerText L} and may not {dText dd} {thingText x}"⟩,
  ⟨"SomeoneInsideMay", fun w s => firstBad w.uThings fun x =>
    okIf ((partiesOf w s).any fun p => someone s p && mayB s p .change .ground x) fun _ =>
      s!"nobody inside may change {thingText x} of G (G held by {(holdersOf s .ground).map partyText}, here {s.here.map partyText})"⟩,
  ⟨"SomeoneInsideHolds", fun _ s =>
    okIf ((holdersOf s .ground).any (someone s)) fun _ =>
      s!"G is held by {(holdersOf s .ground).map partyText}, none of them here"⟩,
  ⟨"NumberAtLeastTwo", fun w s => firstBad (w.uLayers s) fun L =>
    if (holdersOf s L).length < 2 then .skip else
    okIf (decide (2 ≤ (s.get L).number)) fun _ => s!"two hold {layerText L} and its number is {(s.get L).number}"⟩,
  ⟨"DecidedByReachesAll", fun w s => firstBad (w.uLayers s) fun L =>
    if L == .code || (recordOf s L).isEmpty then .skip else
    okIf (readsB s L .bound == saysB s .ground .bound) fun _ => s!"a read from {layerText L} at the bound is not G's"⟩,
  ⟨"ReadIsNearestFirst", fun w s => firstBad (w.uLayers s) fun L =>
    let hs := holdersOf s L
    if hs.isEmpty then .skip else
    firstBad (w.uThings.filter (· != .bound)) fun x =>
      if !(belowOf s L).all (fun B => hs.all fun p => mayB s p .see B x) then .skip else
      let stack := (s.get L).below.map fun (B, o) => match o with
        | none => saysB s B x
        | some n => saidAtB s B n x
      let want := (saysB s L x :: stack).foldr (fun v acc => v.over acc) .silent
      okIf (readsB s L x == want) fun _ => s!"a read from {layerText L} at {thingText x} gives {sText (readsB s L x)}, nearest first gives {sText want}"⟩,
  ⟨"EveryoneMaySeeGround", fun w s => firstBad (partiesOf w s) fun p =>
    if !hereB s p then .skip else firstBad w.uThings fun x => okIf (mayB s p .see .ground x) fun _ => s!"{partyText p} is here and may not see G"⟩,
  ⟨"ShownOnlyIfHers", fun w s => firstBad (dedup ((allEntries s).map (·.act))) fun a =>
    firstBad (shownTo s a) fun p =>
      okIf (a.who == p || maySomeB s p .see a.line ||
        (match a.asks with
          | some L => answersForB s p L
          | none => false) ||
        a.named.any (fun q => q.who == p)) fun _ =>
        s!"{partyText p} is shown [{actText a}] and sent it not, may see nothing of {layerText a.line}, answers not for what it asks, and it names no act of hers"⟩,
  ⟨"RoadStaysShown", fun w s =>
    -- as mended (X126), said at every state reached (its "every later
    -- history" is every later state): each heard ask is shown to its sender
    -- and to everyone who answers now for the layer it was put to; each heard
    -- act that names an ask is shown to that ask's sender
    let acts := dedup ((allEntries s).filter (·.heard) |>.map (·.act))
    Out.all [
      firstBad (acts.filter Act.isAsk) (fun a => match a.asks with
        | none => .skip
        | some L => Out.all [
            okIf (shownB s a.who a) (fun _ => s!"{partyText a.who} is not shown her own ask [{actText a}]"),
            firstBad (partiesOf w s) fun p => if !answersForB s p L then .skip else
              okIf (shownB s p a) fun _ => s!"{partyText p} answers for {layerText L} and is not shown [{actText a}]"]),
      firstBad acts fun a => firstBad (a.named.filter Act.isAsk) fun q =>
        okIf (shownB s q.who a) fun _ => s!"{partyText q.who} is not shown [{actText a}], which names her ask"]⟩,
  ⟨"WhoAnswersSees", fun w s => firstBad (w.uLayers s) fun L => firstBad (partiesOf w s) fun p =>
    if !answersForB s p L then .skip else firstBad w.uThings fun x =>
      okIf (mayB s p .see L x) fun _ => s!"{partyText p} answers for {layerText L} and may not see {thingText x}"⟩,
  ⟨"GroundAnswerersAreItsMaintainers", fun w s => firstBad (partiesOf w s) fun p =>
    let rhs := (p.kind == .person || p.kind == .agent) && hereB s p && w.uThings.any (fun x => mayB s p .change .ground x)
    okIf (answersForB s p .ground == rhs) fun _ => s!"{partyText p}: answers for G {answersForB s p .ground}, maintains it {rhs}"⟩,
  ⟨"SoftwareIsOnlyAName", fun w s => firstBad ((partiesOf w s).filter (·.kind == .software)) fun p =>
    Out.all [
      firstBad (w.uLayers s) (fun L => okIf (!answersForB s p L && !holdsB s p L) fun _ => s!"the software's name answers for or holds {layerText L}"),
      firstBad (w.uLayers s) fun L =>
        if (holdersOf s L).isEmpty || cfg s L then .skip else
        firstBad deeds fun dd => firstBad w.uThings fun x =>
          if !mayB s p dd L x then .skip else
          okIf ((partiesOf w s).any fun q => someone s q && mayB s q dd L x) fun _ =>
            s!"the software's name may {dText dd} {thingText x} of {layerText L} and nobody inside may"]⟩]

/-! ## Can always alone -/

def runFrom (c : Code) (s : St) (h : List Act) : St := h.foldl (step c) s

/-- Within the world's acts sent by parties of `C`, from `s`: the given
witnesses first, then a search of `w.canSearch` acts. Every act of a witness
is put through `newAct` (d5: it must not be on its line yet); a witness that
names one of its own acts builds that act with `newAct` itself. -/
def canAlone (w : World) (C : Party → Bool) (s : St) (witnesses : List (List Act)) (goal : St → Bool) :
    Option (List Act) :=
  if goal s then some [] else
  let wits := witnesses.map (·.map (newAct s))
  match wits.find? (fun h => h.all (fun a => C a.who && insideB w.code a) && goal (runFrom w.code s h)) with
  | some h => some h
  | none =>
    let acts := fun t => (expand w t).filter (fun a => C a.who)
    (Search.shortestTo (step w.code) acts s w.canSearch (fun t => goal t)).map (·.history)

def need (w : World) (r : Option (List Act)) (msg : Unit → String) : Out :=
  match r with
  | some _ => .ok
  | none => .bad s!"{msg ()} (no witness, and none within {w.canSearch} acts of the world)"

structure CanCheck where
  name : String
  f : World → St → Out

instance : Inhabited CanCheck := ⟨⟨"", fun _ _ => .skip⟩⟩

def lastG (s : St) : Option (Act × Nat) :=
  let gl := (s.get .ground).line
  gl.getLast?.map fun e => (e.act, gl.length)

def subsetsOf {α : Type} : Nat → List α → List (List α)
  | 0, _ => [[]]
  | _, [] => []
  | k + 1, x :: xs => (subsetsOf k xs).map (x :: ·) ++ subsetsOf (k + 1) xs

def freshMade (s : St) : Layer := Id.run do
  let mut n := 0
  for _ in [0:s.layers.length + 1] do
    if s.layers.any (fun e => e.1 == .made n) then n := n + 1
  return .made n

/-- An act on G's line, by `p`, that is not on it yet and changes nothing
whether heard or refused: an un-say of a plain thing that no world names
(G is silent there), with a new id. -/
def newGAct (s : St) (p : Party) : Act := newAct s (.write p .ground [(.plain 100, .silent)])

def canChecks : List CanCheck := [
  ⟨"CanLend", fun w s =>
    let ps := (partiesOf w s).filter Party.isPerson
    firstBad ps fun p => firstBad w.borrowers fun g => firstBad (w.uLayers s) fun L => firstBad deeds fun dd =>
      firstBad w.uThings fun x =>
        if !mayB s p dd L x then .skip else
        -- no "is here" premise: before her entry the witness begins with it, and
        -- in a made layer before its making, with her making it
        let lend := Act.lend p L g dd (some x)
        let wit := [[lend], [.enter p, lend], [.make p L, lend], [.enter p, .make p L, lend]]
        need w (canAlone w (· == p) s wit fun t => mayB t g dd L x && lentB t g dd L x p)
          fun _ => s!"{partyText p} may {dText dd} {thingText x} of {layerText L} and cannot lend it to {partyText g}"⟩,
  ⟨"AgentCanAnswerFor", fun w s =>
    let ps := (partiesOf w s).filter Party.isPerson
    firstBad ps fun p => firstBad (w.borrowers.filter (·.kind == .agent)) fun g => firstBad (w.uLayers s) fun L =>
      if !answersForB s p L then .skip else
      let wit := [[.letAnswer p L g]] ++ w.uThings.map (fun x => [.lend p L g .change (some x)])
      need w (canAlone w (· == p) s wit fun t => answersForB t g L)
        fun _ => s!"{partyText p} answers for {layerText L} and cannot alone make {partyText g} answer for it (here: {hereB s g})"⟩,
  ⟨"ThoseWhoMayCan", fun w s =>
    firstBad (partiesOf w s) fun p =>
      if !hereB s p || !p.insider then .skip else
      firstBad (w.uThings.filter (· != .bound)) fun x =>
        if !mayB s p .change .ground x then .skip else
        firstBad [S.value 1, .retract] fun v =>
          need w (canAlone w (· == p) s [[.write p .ground [(x, v)]]] fun t => saysB t .ground x == v)
            fun _ => s!"{partyText p} may change {thingText x} of G and cannot make it say {sText v}"⟩,
  ⟨"ContentCanBeAdded", fun w s =>
    let ins := (partiesOf w s).filter Party.insider
    firstBad (w.uThings.filter (· != .bound)) fun x => firstBad [S.value 1, .retract] fun v =>
      let wit := ins.map fun p => [Act.write p .ground [(x, v)]]
      need w (canAlone w Party.insider s wit fun t => saysB t .ground x == v)
        fun _ => s!"the inside cannot make G say {sText v} at {thingText x}"⟩,
  ⟨"CanGive", fun w s =>
    firstBad (partiesOf w s) fun p => if !p.insider then .skip else
      firstBad w.uThings fun x =>
        if !(mayB s p .give .ground x && mayB s p .change .ground x) then .skip else
        firstBad ((partiesOf w s).filter (hereB s)) fun q =>
          need w (canAlone w (· == p) s [[.give p .ground q .change (some x)], [.lend p .ground q .change (some x)]]
            fun t => mayB t q .change .ground x)
            fun _ => s!"{partyText p} may give and change {thingText x} of G and cannot make {partyText q} (here) able to change it"⟩,
  ⟨"CanGiveJustThis", fun w s =>
    let ps := partiesOf w s
    firstBad ps fun p => if !p.insider then .skip else
      firstBad w.uThings fun x =>
        if !(mayB s p .give .ground x && mayB s p .change .ground x) then .skip else
        firstBad (ps.filter (hereB s)) fun q =>
          need w (canAlone w (· == p) s [[.give p .ground q .change (some x)], [.lend p .ground q .change (some x)]]
            fun t => mayB t q .change .ground x &&
              w.uThings.all (fun y => y == x || !mayB t q .change .ground y || mayB s q .change .ground y))
            fun _ => s!"{partyText p} cannot make {partyText q} able to change just {thingText x} of G"⟩,
  ⟨"EnoughCanEnd", fun w s =>
    firstBad (w.uLayers s) fun L => firstBad (holdersOf s L) fun p =>
      let others := (holdersOf s L).filter (fun q => q != p && someone s q)
      let n := (s.get L).number
      firstBad (subsetsOf n others) fun l =>
        let wit := [l.map fun r => Act.voice r L (.endHolding p)]
        need w (canAlone w (l.contains ·) s wit fun t => !holdsB t p L)
          fun _ => s!"{l.map partyText} (as many as the number {n}) cannot end {partyText p}'s holding of {layerText L}"⟩,
  ⟨"HoldersCanEnd", fun w s =>
    firstBad (w.uLayers s) fun L =>
      let hs := holdersOf s L
      if hs.isEmpty || cfg s L then .skip else
      firstBad (partiesOf w s) fun p => if hs.contains p then .skip else
        firstBad [D.change, .give] fun dd => firstBad w.uThings fun x =>
          if !mayB s p dd L x then .skip else
          let gs := (s.get L).grants.filter (fun g => g.to == p && g.covers dd x)
          let wit := hs.map fun h => gs.map fun g => Act.endMay h L g.to g.deed g.over g.src
          need w (canAlone w (hs.contains ·) s wit fun t => !mayB t p dd L x)
            fun _ => s!"the holders of {layerText L} cannot end {partyText p}'s {dText dd} {thingText x}"⟩,
  ⟨"HoldersCanClose", fun w s =>
    firstBad (w.uLayers s) fun L =>
      let hs := holdersOf s L
      if L == .ground || L == .code || hs.isEmpty || !hs.all (someone s) then .skip else
      need w (canAlone w (hs.contains ·) s [hs.map fun h => Act.close h L] fun t => cfg t L)
        fun _ => s!"the holders {hs.map partyText} cannot close {layerText L}"⟩,
  ⟨"CanAlwaysBringUp", fun w s =>
    match lastG s with
    | none => .skip
    | some (b, n) =>
      firstBad (w.uLayers s) fun L =>
        if L == .ground || L == .code || (holdersOf s L).isEmpty then .skip else
        firstBad (holdersOf s .ground) fun p => if !someone s p then .skip else
          -- the newest act of G's line may repeat an older one, and a bring-up
          -- names an act's first place: so also a new act on G first
          let nw := newGAct s p
          need w (canAlone w (· == p) s [[.bringUp p L b], [nw, .bringUp p L nw]] fun t => decide (n ≤ (t.get L).point))
            fun _ => s!"{partyText p}, who holds G, cannot bring {layerText L} up to point {n}"⟩,
  ⟨"AnyoneCanRestOnGround", fun w s =>
    firstBad (partiesOf w s) fun p =>
      if !hereB s p || !p.insider || cfg s (.own p) || !holdsB s p (.own p) then .skip else
      need w (canAlone w (· == p) s [[.restOn p (.own p) .ground]] fun t =>
        (belowOf t (.own p)).contains .ground && w.uThings.all (fun x => mayB t p .see .ground x))
        fun _ => s!"{partyText p} cannot rest her own layer on G"⟩,
  ⟨"CanStayOrFollow, as before the mend (X127)", fun w s =>
    match lastG s with
    | none => .skip
    | some (b, n) =>
      firstBad (w.uLayers s) fun L =>
        let hs := holdersOf s L
        if L == .ground || !(belowOf s L).contains .ground || cfg s L || hs.isEmpty then .skip else
        Out.all [
          need w (canAlone w (hs.contains ·) s (hs.map fun h => [Act.stay h L .ground b])
            fun t => stayOf (t.get L) .ground == some n) (fun _ => s!"the holders of {layerText L} cannot make it stay at point {n} of G"),
          need w (canAlone w (hs.contains ·) s (hs.map fun h => [Act.follow h L .ground])
            fun t => stayOf (t.get L) .ground == none) (fun _ => s!"the holders of {layerText L} cannot make it follow G")]⟩,
  ⟨"CanStayOrFollow", fun w s =>
    -- as mended (X127): stay at a point that G's line has and at which G said
    -- what it says now (at s); and follow again
    match lastG s with
    | none => .skip
    | some (b, _) =>
      firstBad (w.uLayers s) fun L =>
        let hs := holdersOf s L
        if L == .ground || !(belowOf s L).contains .ground || cfg s L || hs.isEmpty then .skip else
        let atNow := fun (t : St) => match stayOf (t.get L) .ground with
          | none => false
          | some n => decide (n ≤ (recordOf t .ground).length) &&
              w.uThings.all (fun x => saidAtB t .ground n x == saysB s .ground x)
        let wit := hs.flatMap fun h => let nw := newGAct s h
          [[Act.stay h L .ground b], [nw, Act.stay h L .ground nw]]
        Out.all [
          need w (canAlone w (hs.contains ·) s wit atNow)
            (fun _ => s!"the holders of {layerText L} cannot make it stay at a point where G said what it says now"),
          need w (canAlone w (hs.contains ·) s (hs.map fun h => [Act.follow h L .ground])
            fun t => stayOf (t.get L) .ground == none) (fun _ => s!"the holders of {layerText L} cannot make it follow G")]⟩,
  ⟨"CanAlwaysEnter", fun w s =>
    firstBad ((partiesOf w s).filter Party.isPerson) fun p => if hereB s p then .skip else
      need w (canAlone w (fun q => q == p || q.kind == .software) s [[.enter p]] fun t => hereB t p)
        fun _ => s!"{partyText p} cannot enter"⟩,
  ⟨"CanAddToOwn, as before the mend (X128)", fun w s =>
    firstBad ((partiesOf w s).filter Party.isPerson) fun p =>
      let L := Layer.own p
      if !hereB s p || cfg s L || !holdsB s p L then .skip else
      firstBad w.uThings fun x =>
        if saysB s L x != .silent then .skip else
        firstBad [S.value 1, .retract] fun v =>
          need w (canAlone w (· == p) s [[.write p L [(x, v)]]] fun t => saysB t L x == v)
            fun _ => s!"{partyText p} cannot make her own layer say {sText v} at {thingText x}"⟩,
  ⟨"CanMakeALayer", fun w s =>
    let L := freshMade s
    firstBad ((partiesOf w s).filter Party.isPerson) fun p => if !hereB s p then .skip else
      if !((recordOf s L).isEmpty && (holdersOf s L).isEmpty) then .bad s!"{layerText L} is not fresh" else
      need w (canAlone w (· == p) s [[.make p L]] fun t => holdersOf t L == [p])
        fun _ => s!"{partyText p} cannot make {layerText L}"⟩,
  ⟨"CanTakeBackOwn", fun w s =>
    firstBad (partiesOf w s) fun p =>
      let L := Layer.own p
      if !hereB s p || !p.insider || cfg s L || !holdsB s p L then .skip else
      firstBad w.uThings fun x =>
        need w (canAlone w (· == p) s [[.write p L [(x, .silent)]]] fun t => saysB t L x == .silent)
          fun _ => s!"{partyText p} cannot make her own layer silent at {thingText x}"⟩,
  ⟨"CanRestOnAnother, as before the mend (X129)", fun w s =>
    let ps := (partiesOf w s).filter (hereB s)
    firstBad ps fun p =>
      if cfg s (.own p) || !holdsB s p (.own p) then .skip else
      firstBad ps fun q =>
        need w (canAlone w (fun r => r == p || r == q) s [[.restOn p (.own p) (.own q)]]
          fun t => (belowOf t (.own p)).contains (.own q))
          fun _ => s!"{partyText p} and {partyText q} cannot make {partyText p}'s own layer rest on {partyText q}'s"⟩,
  ⟨"CanMoveToGround", fun w s =>
    firstBad ((partiesOf w s).filter (hereB s)) fun p =>
      firstBad (w.uThings.filter (· != .bound)) fun x =>
        match saysB s (.own p) x with
        | .value v =>
          let ms := (partiesOf w s).filter (fun r => mayB s r .change .ground x)
          let wit := (p :: ms).map fun r => [Act.write r .ground [(x, .value v)]]
          need w (canAlone w (fun r => r == p || ms.contains r) s wit fun t => saysB t .ground x == .value v)
            fun _ => s!"{partyText p} with those who may change {thingText x} of G cannot bring G to say {v}"
        | _ => .skip⟩,
  ⟨"CanBeTriedFirst", fun w s =>
    let ps := partiesOf w s
    firstBad ps fun p => if !someone s p then .skip else
      firstBad (w.uThings.filter (· != .bound)) fun x =>
        if !mayB s p .change .ground x then .skip else
        firstBad ps fun q =>
          if !hereB s q || !q.insider || cfg s (.own q) || !holdsB s q (.own q) then .skip else
          let M := freshMade s
          let v := S.value 5
          let wit := [[.make q M, .write q M [(x, v)], .restOn q (.own q) M],
                      [.make p M, .write p M [(x, v)], .give p M q .see (some x), .restOn q (.own q) M]]
          need w (canAlone w (fun r => r == p || r == q) s wit fun t =>
            saysB t .ground x == saysB s .ground x && saysB t (.own q) x == saysB s (.own q) x &&
            (saysB s (.own q) x != .silent || readsB t (.own q) x == v) &&
            ps.all (fun r => r == p || r == q || w.uThings.all (fun y => readsB t (.own r) y == readsB s (.own r) y)))
            fun _ => s!"{partyText p} (who may change {thingText x} of G) and {partyText q} cannot try a value first"⟩,
  ⟨"CanAlwaysAsk", fun w s =>
    firstBad (partiesOf w s) fun p =>
      if !hereB s p || !p.insider then .skip else
      firstBad (w.uLayers s) fun L =>
        let open_ := L != .own p && ((belowOf s (.own p)).contains L || maySomeB s p .see L ||
          (L == .code && answersForB s p .ground))
        if !open_ then .skip else
        okIf (judge w.code s (newAct s (.ask p L))) fun _ => s!"the road from {partyText p} to {layerText L} is open and her ask is refused"⟩,
  ⟨"CanReplyWhileAnswered", fun w s =>
    firstBad (asksOnRecord s) fun q =>
      match q.asks with
      | none => .skip
      | some L =>
        let ans := (partiesOf w s).filter (fun p => answersForB s p L && p.insider)
        if !ans.any (someone s) then .skip else
        let now := fun (k : RK) => ans.any fun p => judge w.code s (newAct s (.reply p L q k))
        let toK := fun p => newAct s (Act.askAbout p .code q)
        let codeWit := ans.map fun p => [toK p, .replyCode p .ground q (toK p)]
        let needs := if L == .ground then
            need w (canAlone w (ans.contains ·) s codeWit fun t =>
              ans.any fun p => judge w.code t (newAct t (.replyCode p .ground q (toK p))))
              (fun _ => s!"those who answer for G cannot come to reply 'needs code' to [{actText q}]")
          else okIf (now .needsCode) (fun _ => s!"no 'needs code' to [{actText q}]")
        Out.all [okIf (now (.there L (w.things.headD fresh))) (fun _ => s!"no 'there' to [{actText q}]"),
          okIf (now (.makeHere L)) (fun _ => s!"no 'make here' to [{actText q}]"), needs]⟩,
  ⟨"CanRaiseOwnAct", fun w s =>
    firstBad (allEntries s) fun e =>
      let a := e.act
      if a.line == .own a.who || !hereB s a.who || !a.who.insider then .skip else
      okIf (judge w.code s (newAct s (.askAbout a.who a.line a))) fun _ =>
        s!"{partyText a.who} cannot raise her {if e.heard then "heard" else "refused"} act [{actText a}] on {layerText a.line}'s line"⟩,
  ⟨"DecidedByIsData", fun w s =>
    let ins := (partiesOf w s).filter Party.insider
    let cur := saysB s .ground .bound
    let target := if cur == .value 1 then S.value 2 else .value 1
    need w (canAlone w Party.insider s (ins.map fun p => [Act.write p .ground [(.bound, target)]])
      fun t => saysB t .ground .bound != cur) fun _ => "the inside cannot change the bound"⟩,
  ⟨"LayersToSet (the number)", fun w s =>
    firstBad (w.uLayers s) fun L =>
      let hs := holdersOf s L
      if hs.isEmpty || cfg s L then .skip else
      let k := min (s.get L).number hs.length
      firstBad (subsetsOf k hs) fun C => firstBad [2, 3, 4] fun v =>
        need w (canAlone w (C.contains ·) s [C.map fun h => Act.voice h L (.setNumber v)] fun t => (t.get L).number == v)
          fun _ => s!"{C.map partyText} cannot set the number of {layerText L} to {v}"⟩,
  ⟨"CanAddToOwn", fun w s =>
    -- as mended (X128): the thing is not one the software decides by in the
    -- common layer (the bound) nor in her own (none on M1)
    firstBad ((partiesOf w s).filter Party.isPerson) fun p =>
      let L := Layer.own p
      if !hereB s p || cfg s L || !holdsB s p L then .skip else
      firstBad (w.uThings.filter (· != .bound)) fun x =>
        if saysB s L x != .silent then .skip else
        firstBad [S.value 1, .retract] fun v =>
          need w (canAlone w (· == p) s [[.write p L [(x, v)]]] fun t => saysB t L x == v)
            fun _ => s!"{partyText p} cannot make her own layer say {sText v} at {thingText x}"⟩,
  ⟨"CanRestOnAnother", fun w s =>
    -- as mended (X129): the two parties differ
    let ps := (partiesOf w s).filter (hereB s)
    firstBad ps fun p =>
      if cfg s (.own p) || !holdsB s p (.own p) then .skip else
      firstBad (ps.filter (· != p)) fun q =>
        need w (canAlone w (fun r => r == p || r == q) s [[.restOn p (.own p) (.own q)]]
          fun t => (belowOf t (.own p)).contains (.own q))
          fun _ => s!"{partyText p} and {partyText q} cannot make {partyText p}'s own layer rest on {partyText q}'s"⟩]

/-! ## The search over a world -/

structure Result where
  name : String
  world : String
  /-- The history (after the world's `pre`) and the reason, if broken. -/
  broken : Option (List Act × String) := none
  /-- How many states or steps were checked, and in how many the premise was met. -/
  checked : Nat := 0
  met : Nat := 0
  depth : Nat := 0
  deriving Inhabited

def Result.note (r : Result) (o : Out) (h : List Act) : Result :=
  match o with
  | .skip => { r with checked := r.checked + 1 }
  | .ok => { r with checked := r.checked + 1, met := r.met + 1 }
  | .bad m => if r.broken.isSome then r else { r with checked := r.checked + 1, broken := some (h, m) }

/-- Every state within the world's depth, breadth first, each once (by its
hash), with a shortest history. -/
def statesOf (w : World) : Array (Array (St × List Act)) := Id.run do
  let s0 := w.start
  let mut seen : HashSet UInt64 := HashSet.emptyWithCapacity 4096 |>.insert (hash s0)
  let mut out : Array (Array (St × List Act)) := #[#[(s0, [])]]
  let mut frontier : Array (St × List Act) := #[(s0, [])]
  for _ in [0:w.depth] do
    let mut next : Array (St × List Act) := #[]
    for (s, h) in frontier do
      for a in expand w s do
        let t := step w.code s a
        let k := hash t
        if !seen.contains k then
          seen := seen.insert k
          next := next.push (t, h ++ [a])
    out := out.push next
    frontier := next
    if next.isEmpty then break
  return out

/-- Run the "each act", "always" and "can" checks over the world. -/
def runWorld (w : World) (only : String → Bool) : IO (List Result) := do
  let ls := statesOf w
  let sc := stepChecks.filter (only ·.name)
  let ac := alwaysChecks.filter (only ·.name)
  let cc := canChecks.filter (only ·.name)
  let mut sr : Array Result := sc.toArray.map fun c => { name := c.name, world := w.name }
  let mut ar : Array Result := ac.toArray.map fun c => { name := c.name, world := w.name }
  let mut cr : Array Result := cc.toArray.map fun c => { name := c.name, world := w.name }
  let mut d := 0
  for layer in ls do
    for (s, h) in layer do
      for i in [0:ac.length] do
        if ar[i]!.broken.isNone then
          ar := ar.set! i (ar[i]!.note (ac[i]!.f w s) h)
      if !sc.isEmpty then
        let sLayers := w.uLayers s
        -- refused acts are probed at the first two levels; deeper, the heard ones
        let ps := if d ≤ 1 then probes w s else expand w s
        for a in ps do
          let heard := judge w.code s a
          let t := step w.code s a
          let c := mkCtx w sLayers s a heard t
          for i in [0:sc.length] do
            if sr[i]!.broken.isNone then
              sr := sr.set! i (sr[i]!.note (sc[i]!.f c) (h ++ [a]))
      if d ≤ w.canDepth then
        for i in [0:cc.length] do
          if cr[i]!.broken.isNone then
            cr := cr.set! i (cr[i]!.note (cc[i]!.f w s) h)
    d := d + 1
  let depth := ls.size - 1
  return (sr.toList.map ({ · with depth := depth })) ++ (ar.toList.map ({ · with depth := depth })) ++
    (cr.toList.map ({ · with depth := min depth w.canDepth }))

end Softland.M1.Check
