import Conform.Text

/-!
# Conform: the questions a case asks of the machine

Each question names a definition of `Machine/Core.lean` and is asked on
`Table.v3` or `Table.v5` (`AskTable`), with the case's line (its state and its record) and the base as the
case gives it. A few questions are made of several definitions, as the judge
itself makes them; each says which. Nothing of the machine is changed here.
-/

namespace Conform

open Machine

/-- The table the questions are asked on (run 5, change 7): `Table.v5`, the
table the statements are proved of, for sentences 3 to 7 (`machine ask v5`);
`Table.v3` for the rest and for the `.v3` count kept beside them
(`machine ask`). -/
class AskTable where
  t : Table

variable [AskTable]

def tbl : Table := AskTable.t

def boolText (b : Bool) : String := if b then "true" else "false"

def actOf (c : Case) (n : String) : Option Act := do
  let n ← n.toNat?
  (c.acts.find? (·.1 == n)).map (·.2)

def lineOfCase (c : Case) : Line := ⟨c.state, c.record⟩

/-- `Backed`'s line "she holds each right she stands on". -/
def holdsWhatSheStandsOn (a : Act) (started : List Item) : Bool :=
  (a.standsOn.filterMap (find started)).all (fun it =>
    !(it.kind == .ownership || it.kind == .given || it.kind == .lent) ||
      it.holder == a.sender.who)

/-- The ids in the base an agent's act in its draft stands on (law 55, edition
2), as `judge` reads them. -/
def outsideOf (c : Case) (a : Act) : List Id :=
  let now := judgingPoint tbl c.state a
  if tbl.lanesAreMade then draftStanding (c.base.at now.base) c.state a else []

/-- The base's "agent n is person p" at the act's judging point (law 60). -/
def agentsOf (c : Case) (a : Act) : List (AgentId × Nat) :=
  (c.base.at (judgingPoint tbl c.state a).base).agents

/-- Brief B's "may this sender start this": `Live`, the line of `Backed` that
she holds what she stands on, `placed`, and `startBacked` for each start. The
sign-in, the signature and the cause are other briefs'. -/
def mayStart (c : Case) (a : Act) : Bool :=
  let s := c.state
  let now := judgingPoint tbl s a
  let si := (c.base.at now.base).toSignIns
  let out := outsideOf c a
  liveWith tbl.staleInLive a s.started s.ended out && holdsWhatSheStandsOn a s.started &&
    placed tbl a s.started && a.starts.all (startBacked tbl a s.started s.sent s.ended now si · out)

/-- Brief B's "may this sender end this": `Live`, she holds what she stands
on, `placed`, and `endBacked` for each end. -/
def mayEnd (c : Case) (a : Act) : Bool :=
  let s := c.state
  let now := judgingPoint tbl s a
  liveWith tbl.staleInLive a s.started s.ended (outsideOf c a) &&
    holdsWhatSheStandsOn a s.started &&
    placed tbl a s.started && a.ends.all (endBacked tbl a s.started s.sent s.ended now)

/-- Brief C's "is this act that takes T backed": `tBacked` at the judging
point, with every voice the act cites standing, as `Live` asks of every id it
stands on. -/
def tBackedLive (c : Case) (a : Act) : Bool :=
  let s := c.state
  let now := judgingPoint tbl s a
  let voices := (a.standsOn.filterMap (find s.started)).filter (fun it => it.kind == .voice)
  voices.all (fun v => stands s.started s.ended v.id) && tBacked tbl a s.started s.sent now

def ownerOf (s : State) (p : Nat) : Bool :=
  s.started.any (fun it =>
    it.kind == .ownership && it.holder == .person p && !s.ended.contains it.id)

def openText : Open → String
  | .base => "base"
  | .open => "open"
  | .closed => "closed"
  | .unmade => "unmade"

/-- What the refusers are given for an act, and what only `Backed` knows,
for brief F's inputs: the view, the policy at the judging point, the lane's
"open", the level the refusers are given, the root person, whether an owner
act rests on silence, and for each voice it starts whether what it names has
the shape of a removal by silence. -/
def viewText (c : Case) (a : Act) : String :=
  let s := c.state
  let now := judgingPoint tbl s a
  let pol := c.base.at now.base
  let v := viewOf tbl s a pol.agents
  let silent := a.starts.map (fun st => match st.payload with
    | .names cn _ => bit (silentShape s.started cn)
    | _ => "-")
  -- law 20 (F085): what a voice names has the shape of switching the timer on
  let timerOn := a.starts.map (fun st => match st.payload with
    | .names cn _ => bit (timerOnShape s.started cn)
    | _ => "-")
  s!"count={v.count} limit={optText v.limit} maysee={bit v.rows.isSome} rules={rulesText v.rules} " ++
    s!"open={openText (openFor tbl s)} root={partyText (actRoot a s.started pol.agents)} " ++
    s!"rests={bit (restsOnSilence tbl a s.started s.sent now)} levelat={levelAt tbl s now a} " ++
    s!"cap={optText pol.cap} global={rulesText pol.globalRules} " ++
    s!"lanesbyright={bit pol.lanesByRight} makers=" ++
    (if pol.makers.isEmpty then "-"
     else ",".intercalate (pol.makers.map (fun m => s!"{idText m.1}:{partyText m.2.1}:{m.2.2}"))) ++
    s!" signedin={natsText pol.signedIn} silent=" ++
    (if silent.isEmpty then "-" else ",".intercalate silent) ++
    " timeron=" ++ (if timerOn.isEmpty then "-" else ",".intercalate timerOn) ++
    -- law 20: the act itself only switches the silence timer on (what `levelAt` reads)
    s!" timeronact={bit (timerOnShape s.started (contentOf a))}"

/-- Which of the code's own checks in `refuser` turns an act away: the same
five, in the same order (`Machine/Core.lean`, `refuser`). The harness needs it
because only the first, the ceiling, is brief F's: an empty act and two items
in a slot are brief D's, an owner state that breaks laws 17 and 18 and an
owner who has not signed in or has no key are brief C's. -/
def codeWhy (a : Act) (o : Open) (pol : Policy) (c : Code) : String :=
  let os := if c.eachStart then statesOf a else (startsState a).toList
  if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then "ceiling"
  else if c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty then "empty"
  else if c.eachStart && !oncePerSlot a then "slot"
  else if !os.all (lawfulState c) then "lawful"
  else if !a.starts.all (fun st =>
      st.kind != .ownership ||
        (match st.holder with
         | .person p =>
           pol.signedIn.contains p &&
             (!(o == .base || os.any (·.signatures)) || pol.keys.any (fun k => k.1 == p))
         | _ => false)) then "owner"
  else "?"

/-- `refuser`, asked only of an act that `Live` and `Backed` take, as the judge
asks it. A refusal in the code's name says which of its checks. -/
def allowedText (c : Case) (a : Act) : String :=
  let s := c.state
  let now := judgingPoint tbl s a
  let si := (c.base.at (if tbl.signInAtJudging then now.base else a.stamp.base)).toSignIns
  let out := outsideOf c a
  if !liveWith tbl.staleInLive a s.started s.ended out ||
      (tbl.hiddenIsMissing &&
        !a.ends.all (fun e => (find s.started e).all (seesItem s a.sender.who))) then "skip.live"
  else if !Backed a s.started s.sent s.ended now si tbl out then "skip.backed"
  else
    let pol := c.base.at now.base
    match refuser a (viewOf tbl s a pol.agents) (openFor tbl s) pol (levelAt tbl s now a)
        tbl.code with
    | none => "none"
    | some .code => "code." ++ codeWhy a (openFor tbl s) pol tbl.code
    | some w => whyText w

/-- Seats named by their ownership ids, as the persons of those seats. -/
def seatPersons (os : OwnerState) (xs : List Nat) : List Nat :=
  xs.map (fun n => ((os.seats.find? (·.id == Id.ofNat n)).map (·.person)).getD n)

def stateDigest (s : State) : String :=
  s!"started={idsText (s.started.map (·.id))} ended={idsText s.ended} reached=" ++
    (let rs := sortStrings (s.reached.map (fun r => s!"{placeText r.1}@{stampText r.2}"))
     if rs.isEmpty then "-" else ";".intercalate rs)

/-- One question: its answer lines. -/
def ask (c : Case) (tag : String) (q : List String) : List String :=
  let s := c.state
  let one := fun (x : String) => [s!"a {tag} {x}"]
  let bad := one s!"?{" ".intercalate q}"
  match q with
  -- brief B
  | ["stands", i] => match parseId i with
    | some i => one (boolText (stands s.started s.ended i))
    | none => bad
  | ["chain", i] => match parseId i with
    | some i => one (toString (chainLength s.started i))
    | none => bad
  | ["root", i] => match parseId i with
    | some i => one (((rootHolder s.started (s.started.length + 1) i).map partyText).getD "-")
    | none => bad
  | ["hangs", i, x] => match parseId i, parseId x with
    | some i, some x => one (boolText (hangsUnder s.started i x))
    | _, _ => bad
  | ["start", n] => match actOf c n with
    | some a => one (if mayStart c a then "yes" else "no")
    | none => bad
  | ["end", n] => match actOf c n with
    | some a => one (if mayEnd c a then "yes" else "no")
    | none => bad
  -- brief C
  | ["lawful", os] => match parseOwnersWord os with
    | some os => one (boolText (lawfulState tbl.code os))
    | none => bad
  -- The frozen core's family is by person (`OwnerState.family`, stage 1's
  -- `votersOf`); brief C's questions name seats by their ownership ids, so
  -- each is read as the person of its seat (`seatPersons`).
  | ["wins", os, S] => match parseOwnersWord os, natList S with
    | some os, some S => one (boolText (os.family.wins (seatPersons os S)))
    | _, _ => bad
  | ["silence", os, out, S] => match parseOwnersWord os, natList out, natList S with
    | some os, some out, some S =>
      one (boolText ((os.family.silence (seatPersons os out)).wins (seatPersons os S)))
    | _, _, _ => bad
  | ["page", os, out, S] => match parseOwnersWord os, natList out, natList S with
    | some os, some out, some S =>
      one (boolText ((Family.pageRule (os.seats.map (fun x => (x.person, x.weight))) os.T
        (seatPersons os out)).wins (seatPersons os S)))
    | _, _, _ => bad
  | ["timedout", o, now] => match parseId o, parseStamp now with
    | some o, some now =>
      one (boolText (match ownerState s.started with
        | some (_, os) => match os.seats.find? (·.id == o) with
          | some seat => timedOut tbl s.started s.sent os.timer now seat.person
          | none => false
        | none => false))
    | _, _ => bad
  | ["tbacked", n] => match actOf c n with
    | some a => one (boolText (tBackedLive c a))
    | none => bad
  -- brief D
  | ["live", n] => match actOf c n with
    | some a => one (boolText (Live a s.started s.ended))
    | none => bad
  | ["point", n] => match actOf c n with
    | some a => one (stampText (judgingPoint tbl s a))
    | none => bad
  | ["answer", n] => match actOf c n with
    | some a => one (answerText ((lineOfCase c).answer tbl c.base a))
    | none => bad
  | ["judge", n] => match actOf c n with
    | some a => one (verdictText (judge tbl c.base s a))
    | none => bad
  | ["released", n] => match actOf c n with
    | some a => one (match a.cause with
      | none => "-"
      | some k => match k.place with
        | none => boolText (releasedHere a s.started)
        | some pl => boolText (released a s.started pl))
    | none => bad
  -- what the judge's Live reads beside `liveWith` (D's inputs `:names-hers?`
  -- and `:voice-counts?`, harness round 4): `namesHers` with the draft's
  -- standing (C5, B6a) and, under `hiddenIsMissing`, each id it ends is one
  -- she may see (law 59)
  | ["nameshers", n] => match actOf c n with
    | some a => one (boolText (namesHers s a (outsideOf c a) &&
        (!tbl.hiddenIsMissing || a.ends.all (fun e => (find s.started e).all (seesItem s a.sender.who)))))
    | none => bad
  -- B6c: the item `i`, if a voice of another, names this act's content
  | ["voicecounts", n, i] => match actOf c n, parseId i with
    | some a, some i => one (boolText ((find s.started i).all (fun it =>
        it.kind != .voice || it.holder == a.sender.who ||
          (match it.payload with
           | .names c' _ => c' == contentOf a
           | _ => false))))
    | _, _ => bad
  -- brief E
  | ["liverows", pl, sl] => match parsePlace pl, parseSlot sl with
    | some pl, some sl => one (idsText ((liveRows (slotItems s.started .row pl sl)).map (·.id)))
    | _, _ => bad
  | ["seen", p] => match p.toNat? with
    | some p =>
      let x := (lineOfCase c).seenBy p
      one (s!"rows={idsText (x.rows.map (·.id))} receipts=" ++
        (if x.receipts.isEmpty then "-"
         else ";".intercalate (x.receipts.map (fun j => actIdText j.act.id ++ "~" ++
           verdictText j.verdict))))
    | none => bad
  | ["maysee", w, pl] => match parseParty w, parsePlace pl with
    | some w, some pl => one (boolText (maySee s w pl))
    | _, _ => bad
  | ["owner", p] => match p.toNat? with
    | some p => one (boolText (ownerOf s p))
    | none => bad
  -- brief F
  | ["level", n] => match actOf c n with
    | some a => one (toString (a.level tbl s.started))
    | none => bad
  | ["allowed", n] => match actOf c n with
    | some a => one (allowedText c a)
    | none => bad
  | ["view", n] => match actOf c n with
    | some a => one (viewText c a)
    | none => bad
  -- the whole run (level 2): every act of the case in the order of its number
  | ["run"] =>
    -- **(edition 4, road (b))** a case whose state is the base's line is run
    -- as `runBase` runs it: each act through `baseStep`, the base record made
    -- as it goes from `[policyOf s]`; its `policy` lines are not read
    if c.state.line == .base then
      let go := fun (x : (Line × BaseRecord) × List String × Nat) (a : Act) =>
        let a' := if tbl.baseAtOwnPosition then
                    { a with stamp := { a.stamp with base := x.1.2.length - 1 } } else a
        let ans := x.1.1.answer tbl x.1.2 a'
        let y := baseStep tbl x.1 a
        (y, x.2.1 ++ [s!"a {tag}.{x.2.2 + 1} {answerText ans} | {stateDigest y.1.state}"],
         x.2.2 + 1)
      (c.acts.foldl (fun x (n, a) => let _ := n; go x a)
        ((lineOfCase c, [policyOf c.state]), [], 0)).2.1
    -- acts marked `line=base` go to the base's own line, begun empty; the
    -- record they make is the base every other act of the case reads
    else if !c.baseActs.isEmpty then
      let b0 : State := { line := .base }
      let go := fun (x : (Line × BaseRecord) × Line × List String × Nat) (na : Nat × Act) =>
        let (n, a) := na
        if c.baseActs.contains n then
          let a' := if tbl.baseAtOwnPosition then
                      { a with stamp := { a.stamp with base := x.1.2.length - 1 } } else a
          let ans := x.1.1.answer tbl x.1.2 a'
          let y := baseStep tbl x.1 a
          (y, x.2.1, x.2.2.1 ++ [s!"a {tag}.{x.2.2.2 + 1} {answerText ans} | {stateDigest y.1.state}"],
           x.2.2.2 + 1)
        else
          let ans := x.2.1.answer tbl x.1.2 a
          let l := x.2.1.step tbl x.1.2 a
          (x.1, l, x.2.2.1 ++ [s!"a {tag}.{x.2.2.2 + 1} {answerText ans} | {stateDigest l.state}"],
           x.2.2.2 + 1)
      (c.acts.foldl go ((⟨b0, []⟩, [policyOf b0]), lineOfCase c, [], 0)).2.2.1
    else
    let acts := c.acts.map (·.2)
    let go := fun (x : Line × List String × Nat) (a : Act) =>
      let ans := x.1.answer tbl c.base a
      let l := x.1.step tbl c.base a
      (l, x.2.1 ++ [s!"a {tag}.{x.2.2 + 1} {answerText ans} | {stateDigest l.state}"], x.2.2 + 1)
    (acts.foldl go (lineOfCase c, [], 0)).2.1
  | _ => bad

def answerCase (c : Case) : List String :=
  [s!"case {c.name}"] ++ c.questions.flatMap (fun (tag, q) => ask c tag q) ++ ["end"]

end Conform
