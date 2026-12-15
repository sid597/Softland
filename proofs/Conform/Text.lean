import Machine.Core

/-!
# Conform: the text of a case

The one thing that the machine and the store's builds share. The harness under
`proofs/compare/` writes a case as text, this program reads it, asks the
machine of `Machine/Core.lean`, and prints its answers as text. Neither side
loads the other's code or data.

One thing to a line, words split by spaces, a field as `key=value`:

    case <name>
    item id=<n> kind=<k> holder=<party> pay=<payload> slot=<a.b|-> src=<n|->
         hangs=<0|1> replaces=<n|-> place=<place> stamp=<b.e.t>     (one line)
    ended <id>
    reached <place> <b.e.t>
    policy ways=<ns> keys=<p:k,…> maxlends=<n|-> signedin=<ns> cap=<n|->
           global=<rule;…|-> lanesbyright=<0|1> makers=<party:n,…|->   (one line)
    content <name> place=<place> ends=<ids>
    cstart <name> <the fields of a start, with a body for pay>
    act <n> id=<act id> who=<party> way=<n> at=<n> key=<n|-> place=<place>
        stamp=<b.e.t> stands=<ids> ends=<ids> cause=<depth>@<place|->@<act id>|-
    astart <n> <the fields of a start>
    judged <act n> <verdict> <b.e.t> <party>
    q <tag> <question> <words…>
    end

Parties `p<n>`, `a<n>`, `r<n>`, `sys`. Places `part<n>`, `fixed`, `policy`,
`rec<n>`. An act id is `P.<party>.<n>` (picked) or `C.<party>.<act id>`
(caused). Kinds are the constructors of `Kind` in lower case. A list of ids is
comma-separated, `-` when empty. A body is `none`, `right/<part>/<s|-><w|-><g|->`,
`row/v<n>|hide|inherit/<digest|->/<based-on|->`,
`owners/<T>/<timer|->/<0|1>/<id:person:weight,…|->`, `rule/<rule>`, `num/<n>`,
`person/<n>`, `piece/<kind>`. A rule is `vmax.<n>`, `rmax.<n>`, `big.<over>.<n>`
or `stale.<latest|notreplaced|alllive|never>`. A voice's payload is
`names/<content name>/<owner state id|->`.

Every word here is read by `proofs/compare/src/softland/compare/conform/text.clj`
too, and nothing else is.
-/

namespace Conform

open Machine

/-! ## Words -/

def dropS (s : String) (n : Nat) : String := String.ofList (s.toList.drop n)

def words (s : String) : List String := (s.splitOn " ").filter (· ≠ "")

def listOf (s : String) : List String := if s == "-" || s.isEmpty then [] else s.splitOn ","

def natList (s : String) : Option (List Nat) := (listOf s).mapM String.toNat?

def optNat (s : String) : Option (Option Nat) :=
  if s == "-" then some none else s.toNat?.map some

def boolOf (s : String) : Option Bool :=
  if s == "1" then some true else if s == "0" then some false else none

/-- `key=value` words, split at the first `=`. -/
def fieldsOf (ws : List String) : List (String × String) :=
  ws.filterMap (fun w => match w.splitOn "=" with
    | k :: v :: rest => some (k, "=".intercalate (v :: rest))
    | _ => none)

def field (fs : List (String × String)) (k : String) : Option String :=
  (fs.find? (·.1 == k)).map (·.2)

def natsText (l : List Nat) : String :=
  if l.isEmpty then "-" else ",".intercalate (l.map toString)

def optText (o : Option Nat) : String := (o.map toString).getD "-"

def bit (b : Bool) : String := if b then "1" else "0"

def sortStrings (l : List String) : List String := (l.toArray.qsort (· < ·)).toList

/-! ## Parties, places, stamps, act ids -/

def parseParty (s : String) : Option Party :=
  if s == "sys" then some .system
  else if s.startsWith "p" then (dropS s 1).toNat?.map .person
  else if s.startsWith "a" then (dropS s 1).toNat?.map .agent
  else if s.startsWith "r" then (dropS s 1).toNat?.map .reaction
  else none

def partyText : Party → String
  | .person n => s!"p{n}"
  | .agent n => s!"a{n}"
  | .system => "sys"
  | .reaction n => s!"r{n}"

def parsePlace (s : String) : Option Place :=
  if s == "fixed" then some .fixed
  else if s == "policy" then some .policy
  else if s.startsWith "part" then (dropS s 4).toNat?.map .part
  else if s.startsWith "rec" then (dropS s 3).toNat?.map .person
  else none

def placeText : Place → String
  | .part n => s!"part{n}"
  | .fixed => "fixed"
  | .policy => "policy"
  | .person p => s!"rec{p}"

def parseStamp (s : String) : Option Stamp :=
  match s.splitOn "." with
  | [b, e, t] => do pure ⟨← b.toNat?, ← e.toNat?, ← t.toNat?⟩
  | _ => none

def stampText (st : Stamp) : String := s!"{st.base}.{st.edition}.{st.time}"

def parseActIdParts : List String → Option ActId
  | ["P", p, n] => do pure (.picked (← parseParty p) (← n.toNat?))
  | "C" :: p :: rest => do pure (.caused (← parseParty p) (← parseActIdParts rest))
  | _ => none

def parseActId (s : String) : Option ActId := parseActIdParts (s.splitOn ".")

def actIdText : ActId → String
  | .picked p n => s!"P.{partyText p}.{n}"
  | .caused p c => s!"C.{partyText p}." ++ actIdText c

/-! ## Kinds, rights, rows, rules, owner states, bodies -/

def kindNames : List (Kind × String) :=
  [(.row, "row"), (.given, "given"), (.lent, "lent"), (.hold, "hold"), (.rule, "rule"),
   (.limit, "limit"), (.setting, "setting"), (.ownership, "ownership"),
   (.ownerState, "ownerstate"), (.lane, "lane"), (.voice, "voice"), (.challenge, "challenge"),
   (.here, "here"), (.globalRule, "globalrule"), (.key, "key"), (.signInWay, "signinway"),
   (.cap, "cap"), (.vault, "vault"), (.release, "release"), (.hand, "hand"),
   (.lendMax, "lendmax"), (.lanesBy, "lanesby"), (.maker, "maker")]

def parseKind (s : String) : Option Kind := (kindNames.find? (·.2 == s)).map (·.1)

def kindText (k : Kind) : String := ((kindNames.find? (·.1 == k)).map (·.2)).getD "?"

def parseRight (p f : String) : Option Right :=
  match p.toNat?, f.toList with
  | some n, [s, w, g] => some { part := n, see := s == 's', write := w == 'w', give := g == 'g' }
  | _, _ => none

def rightText (r : Right) : String :=
  s!"right/{r.part}/" ++ (if r.see then "s" else "-") ++ (if r.write then "w" else "-") ++
    (if r.give then "g" else "-")

def parseRowVal (s : String) : Option RowVal :=
  if s == "hide" then some .hide
  else if s == "inherit" then some .inherit
  else if s.startsWith "v" then (dropS s 1).toNat?.map .value
  else none

def rowValText : RowVal → String
  | .value n => s!"v{n}"
  | .hide => "hide"
  | .inherit => "inherit"

def staleNames : List (Stale × String) :=
  [(.latest, "latest"), (.notReplaced, "notreplaced"), (.allLive, "alllive"), (.never, "never")]

def staleText (m : Stale) : String := ((staleNames.find? (·.1 == m)).map (·.2)).getD "?"

def parseRule (s : String) : Option Rule :=
  match s.splitOn "." with
  | ["vmax", n] => n.toNat?.map .valueAtMost
  | ["rmax", n] => n.toNat?.map .rowsAtMost
  | ["big", o, n] => do pure (.bigRowsAtMost (← o.toNat?) (← n.toNat?))
  | ["stale", m] => (staleNames.find? (·.2 == m)).map (fun x => .stale x.1)
  | _ => none

def ruleText : Rule → String
  | .valueAtMost n => s!"vmax.{n}"
  | .rowsAtMost n => s!"rmax.{n}"
  | .bigRowsAtMost o n => s!"big.{o}.{n}"
  | .stale m => "stale." ++ staleText m

def rulesText (rs : List Rule) : String :=
  if rs.isEmpty then "-" else ";".intercalate (rs.map ruleText)

def parseRules (s : String) : Option (List Rule) :=
  if s == "-" then some [] else (s.splitOn ";").mapM parseRule

def parseSeat (s : String) : Option Seat :=
  match s.splitOn ":" with
  | [i, p, w] => do pure ⟨← i.toNat?, ← p.toNat?, ← w.toNat?⟩
  | _ => none

def seatText (s : Seat) : String := s!"{s.id}:{s.person}:{s.weight}"

def parseOwners (t timer sig seats : String) : Option OwnerState := do
  let T ← t.toNat?
  let timer ← optNat timer
  let signatures ← boolOf sig
  let seats ← (listOf seats).mapM parseSeat
  pure { seats := seats, T := T, timer := timer, signatures := signatures }

def ownersText (os : OwnerState) : String :=
  s!"owners/{os.T}/{optText os.timer}/{bit os.signatures}/" ++
    (if os.seats.isEmpty then "-" else ",".intercalate (os.seats.map seatText))

/-- An owner state as one word, as the questions of brief C give it. -/
def parseOwnersWord (s : String) : Option OwnerState :=
  match s.splitOn "/" with
  | ["owners", t, timer, sig, seats] => parseOwners t timer sig seats
  | _ => none

def parseBody (s : String) : Option Body :=
  match s.splitOn "/" with
  | ["none"] => some .none
  | ["right", p, f] => (parseRight p f).map .right
  | ["row", v, d, b] => do pure (.row (← parseRowVal v) (← optNat d) (← optNat b))
  | ["owners", t, timer, sig, seats] => (parseOwners t timer sig seats).map .owners
  | ["rule", r] => (parseRule r).map .rule
  | ["num", n] => n.toNat?.map .num
  | ["person", n] => n.toNat?.map .person
  | ["piece", k] => (parseKind k).map .piece
  | _ => none

def bodyText : Body → String
  | .none => "none"
  | .right r => rightText r
  | .row v d b => s!"row/{rowValText v}/{optText d}/{optText b}"
  | .owners os => ownersText os
  | .rule r => "rule/" ++ ruleText r
  | .num n => s!"num/{n}"
  | .person p => s!"person/{p}"
  | .piece k => "piece/" ++ kindText k

abbrev Contents := List (String × Content)

def parsePayload (cs : Contents) (s : String) : Option Payload :=
  match s.splitOn "/" with
  | ["names", c, u] => do
    let c ← (cs.find? (·.1 == c)).map (·.2)
    pure (.names c (← optNat u))
  | _ => (parseBody s).map .body

def parseSlot (s : String) : Option (Option (Nat × Nat)) :=
  if s == "-" then some none
  else match s.splitOn "." with
    | [a, b] => do pure (some (← a.toNat?, ← b.toNat?))
    | _ => none

def slotText : Option (Nat × Nat) → String
  | none => "-"
  | some (a, b) => s!"{a}.{b}"

def parseStartWith {β : Type} (pay : String → Option β) (fs : List (String × String)) :
    Option (StartOf β) := do
  let id ← (field fs "id").bind String.toNat?
  let kind ← (field fs "kind").bind parseKind
  let holder ← (field fs "holder").bind parseParty
  let payload ← (field fs "pay").bind pay
  let slot ← parseSlot ((field fs "slot").getD "-")
  let src ← optNat ((field fs "src").getD "-")
  let hangs ← boolOf ((field fs "hangs").getD "0")
  let replaces ← optNat ((field fs "replaces").getD "-")
  pure { id := id, kind := kind, holder := holder, payload := payload, slot := slot, src := src,
         hangs := hangs, replaces := replaces }

def startFieldsText {β : Type} (pay : β → String) (st : StartOf β) : String :=
  s!"id={st.id} kind={kindText st.kind} holder={partyText st.holder} pay={pay st.payload} " ++
    s!"slot={slotText st.slot} src={optText st.src} hangs={bit st.hangs} " ++
    s!"replaces={optText st.replaces}"

/-! ## A case -/

/-- What a case holds: a line (its state and record), the base as a line reads
it, the acts it names, and its questions. -/
structure Case where
  name : String := ""
  state : State := {}
  base : BaseRecord := []
  acts : List (Nat × Act) := []
  record : List Judged := []
  questions : List (String × List String) := []

def parsePolicy (fs : List (String × String)) : Option Policy := do
  let ways ← natList ((field fs "ways").getD "-")
  let keys ← (listOf ((field fs "keys").getD "-")).mapM (fun k =>
    match k.splitOn ":" with
    | [p, n] => do pure ((← p.toNat?), (← n.toNat?))
    | _ => none)
  let maxLends ← optNat ((field fs "maxlends").getD "-")
  let signedIn ← natList ((field fs "signedin").getD "-")
  let cap ← optNat ((field fs "cap").getD "-")
  let globalRules ← parseRules ((field fs "global").getD "-")
  let lanesByRight ← boolOf ((field fs "lanesbyright").getD "0")
  let makers ← (listOf ((field fs "makers").getD "-")).mapM (fun k =>
    match k.splitOn ":" with
    | [p, n] => do pure ((← parseParty p), (← n.toNat?))
    | _ => none)
  pure { ways := ways, keys := keys, maxLends := maxLends, signedIn := signedIn, cap := cap,
         globalRules := globalRules, lanesByRight := lanesByRight, makers := makers }

def policyText (p : Policy) : String :=
  s!"policy ways={natsText p.ways} keys=" ++
    (if p.keys.isEmpty then "-" else ",".intercalate (p.keys.map (fun k => s!"{k.1}:{k.2}"))) ++
    s!" maxlends={optText p.maxLends} signedin={natsText p.signedIn} cap={optText p.cap}" ++
    s!" global={rulesText p.globalRules} lanesbyright={bit p.lanesByRight} makers=" ++
    (if p.makers.isEmpty then "-"
     else ",".intercalate (p.makers.map (fun m => s!"{partyText m.1}:{m.2}")))

def parseCause (s : String) : Option (Option Cause) :=
  if s == "-" then some none
  else match s.splitOn "@" with
    | [d, pl, a] => do
      let depth ← d.toNat?
      let place ← if pl == "-" then pure none else (parsePlace pl).map some
      pure (some { act := ← parseActId a, place := place, depth := depth })
    | _ => none

def causeText : Option Cause → String
  | none => "-"
  | some c => s!"{c.depth}@{(c.place.map placeText).getD "-"}@{actIdText c.act}"

def whyNames : List (Why × String) :=
  [(.live, "live"), (.backed, "backed"), (.code, "code"), (.close, "close"), (.limit, "limit"),
   (.rule, "rule"), (.policy, "policy")]

def whyText (w : Why) : String := ((whyNames.find? (·.1 == w)).map (·.2)).getD "?"

def verdictText : Verdict → String
  | .taken => "taken"
  | .refused w => "refused." ++ whyText w

def parseVerdict (s : String) : Option Verdict :=
  if s == "taken" then some .taken
  else match s.splitOn "." with
    | ["refused", w] => (whyNames.find? (·.2 == w)).map (fun x => .refused x.1)
    | _ => none

def answerText : Answer → String
  | .judged v => "judged." ++ verdictText v
  | .again v => "again." ++ verdictText v
  | .used => "used"

/-- An act's header line without its starts. -/
structure ActHead where
  n : Nat
  act : Act

def parseActHead (n : Nat) (fs : List (String × String)) : Option Act := do
  let id ← (field fs "id").bind parseActId
  let who ← (field fs "who").bind parseParty
  let way ← ((field fs "way").getD "0").toNat?
  let at_ ← ((field fs "at").getD "0").toNat?
  let key ← optNat ((field fs "key").getD "-")
  let place ← (field fs "place").bind parsePlace
  let stamp ← parseStamp ((field fs "stamp").getD "0.0.0")
  let stands ← natList ((field fs "stands").getD "-")
  let ends ← natList ((field fs "ends").getD "-")
  let cause ← parseCause ((field fs "cause").getD "-")
  let _ := n
  pure { id := id, sender := { who := who, verifier := way, signedAt := at_, key := key },
         place := place, stamp := stamp, starts := [], ends := ends, standsOn := stands,
         cause := cause }

/-- A case from its lines. The contents come first, since a voice names one. -/
def parseCase (name : String) (lines : List String) : Except String Case := do
  -- contents
  let mut cs : List (String × Place × List Nat × List (StartOf Body)) := []
  for l in lines do
    match words l with
    | "content" :: c :: rest =>
      let fs := fieldsOf rest
      let some pl := (field fs "place").bind parsePlace | throw s!"{name}: content {c}: no place"
      let some ends := natList ((field fs "ends").getD "-") | throw s!"{name}: content {c}: ends"
      cs := cs ++ [(c, pl, ends, [])]
    | "cstart" :: c :: rest =>
      let some st := parseStartWith parseBody (fieldsOf rest)
        | throw s!"{name}: not a start of content {c}: {l}"
      cs := cs.map (fun x => if x.1 == c then (x.1, x.2.1, x.2.2.1, x.2.2.2 ++ [st]) else x)
    | _ => pure ()
  let contents : Contents := cs.map (fun x => (x.1, ⟨x.2.1, x.2.2.2, x.2.2.1⟩))
  let mut c : Case := { name := name }
  let mut acts : List (Nat × Act) := []
  let mut judgedLines : List (Nat × Verdict × Stamp × Party) := []
  for l in lines do
    match words l with
    | "item" :: rest =>
      let fs := fieldsOf rest
      let some st := parseStartWith (parsePayload contents) fs | throw s!"{name}: not an item: {l}"
      let some pl := (field fs "place").bind parsePlace | throw s!"{name}: an item with no place: {l}"
      let some sp := parseStamp ((field fs "stamp").getD "0.0.0") | throw s!"{name}: stamp: {l}"
      let it : Item := { toStartOf := st, place := pl, stamp := sp }
      c := { c with state := { c.state with started := c.state.started ++ [it] } }
    | ["ended", i] =>
      let some i := i.toNat? | throw s!"{name}: ended {i}"
      c := { c with state := { c.state with ended := c.state.ended ++ [i] } }
    | ["reached", pl, sp] =>
      let some pl := parsePlace pl | throw s!"{name}: reached {pl}"
      let some sp := parseStamp sp | throw s!"{name}: reached stamp {sp}"
      c := { c with state := { c.state with reached := c.state.reached ++ [(pl, sp)] } }
    | "policy" :: rest =>
      let some p := parsePolicy (fieldsOf rest) | throw s!"{name}: not a policy: {l}"
      c := { c with base := c.base ++ [p] }
    | "act" :: n :: rest =>
      let some n := n.toNat? | throw s!"{name}: act {n}"
      let some a := parseActHead n (fieldsOf rest) | throw s!"{name}: not an act: {l}"
      acts := acts ++ [(n, a)]
    | "astart" :: n :: rest =>
      let some n := n.toNat? | throw s!"{name}: astart {n}"
      let some st := parseStartWith (parsePayload contents) (fieldsOf rest)
        | throw s!"{name}: not a start: {l}"
      acts := acts.map (fun x => if x.1 == n then (x.1, { x.2 with starts := x.2.starts ++ [st] })
                                 else x)
    | ["judged", n, v, p, r] =>
      let some n := n.toNat? | throw s!"{name}: judged {n}"
      let some v := parseVerdict v | throw s!"{name}: judged verdict {v}"
      let some p := parseStamp p | throw s!"{name}: judged point {p}"
      let some r := parseParty r | throw s!"{name}: judged root {r}"
      judgedLines := judgedLines ++ [(n, v, p, r)]
    | "q" :: tag :: rest =>
      c := { c with questions := c.questions ++ [(tag, rest)] }
    | _ => pure ()
  let mut record : List Judged := []
  for (n, v, p, r) in judgedLines do
    let some a := (acts.find? (·.1 == n)).map (·.2) | throw s!"{name}: judged names no act {n}"
    record := record ++ [⟨a, v, p, r⟩]
  return { c with acts := acts, record := record }

/-- The cases of a text: from each `case <name>` to its `end`. -/
def splitCases (text : String) : List (String × List String) := Id.run do
  let mut out : List (String × List String) := []
  let mut cur : Option (String × List String) := none
  for raw in text.splitOn "\n" do
    let l := raw.trimAscii.toString
    match words l, cur with
    | ["case", n], _ => cur := some (n, [])
    | ["end"], some (n, ls) => out := out ++ [(n, ls)]; cur := none
    | _, some (n, ls) => if l.isEmpty || l.startsWith "#" then pure () else cur := some (n, ls ++ [l])
    | _, none => pure ()
  return out

/-! ## Writing a case (for the histories of `Pairs.lean`) -/

/-- The contents that the voices of these payloads name, each with a name. -/
def contentsOf (ps : List Payload) : Contents := Id.run do
  let mut cs : Contents := []
  for p in ps do
    match p with
    | .names c _ =>
      if !(cs.any (·.2 == c)) then cs := cs ++ [(s!"c{cs.length + 1}", c)]
    | _ => pure ()
  return cs

def payloadText (cs : Contents) : Payload → String
  | .body b => bodyText b
  | .names c u => s!"names/{((cs.find? (·.2 == c)).map (·.1)).getD "?"}/{optText u}"

def contentLines (cs : Contents) : List String :=
  cs.flatMap (fun (n, c) =>
    s!"content {n} place={placeText c.place} ends={natsText c.ends}" ::
      c.starts.map (fun st => s!"cstart {n} " ++ startFieldsText bodyText st))

def itemLine (cs : Contents) (it : Item) : String :=
  "item " ++ startFieldsText (payloadText cs) it.toStartOf ++
    s!" place={placeText it.place} stamp={stampText it.stamp}"

def actLines (cs : Contents) (n : Nat) (a : Act) : List String :=
  (s!"act {n} id={actIdText a.id} who={partyText a.sender.who} way={a.sender.verifier} " ++
      s!"at={a.sender.signedAt} key={optText a.sender.key} place={placeText a.place} " ++
      s!"stamp={stampText a.stamp} stands={natsText a.standsOn} ends={natsText a.ends} " ++
      s!"cause={causeText a.cause}") ::
    a.starts.map (fun st => s!"astart {n} " ++ startFieldsText (payloadText cs) st)

/-- A history as a case: the first state, the base, the acts, and the one
question `run`. -/
def historyText (name : String) (base : BaseRecord) (s : State) (h : List Act) : List String :=
  let cs := contentsOf (s.started.map (·.payload) ++ h.flatMap (fun a => a.starts.map (·.payload)))
  [s!"case {name}"] ++ contentLines cs ++ s.started.map (itemLine cs) ++
    s.ended.map (fun i => s!"ended {i}") ++
    s.reached.map (fun r => s!"reached {placeText r.1} {stampText r.2}") ++
    base.map policyText ++
    ((List.range h.length).zip h).flatMap (fun (i, a) => actLines cs (i + 1) a) ++
    ["q run run", "end"]

end Conform
