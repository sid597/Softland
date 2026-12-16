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
         hangs=<0|1> replaces=<n|-> place=<place> stamp=<b.e.t>
         [giver=<party|->] [gfrom=<n|->] [lfrom=<n|->] [root=<party>]   (one line)
    ended <id>
    sent <party> <ids> <n>          (edition 2: a taken act on the fixed path)
    reached <place> <b.e.t>
    policy ways=<ns> keys=<p:k,…> maxlends=<n|-> signedin=<ns> cap=<n|->
           global=<rule;…|-> lanesbyright=<0|1> makers=<[id:]party:n,…|->
           agents=<agent:person,…|->                                    (one line)
    content <name> place=<place> ends=<ids>
    cstart <name> <the fields of a start, with a body for pay>
    act <n> id=<act id> who=<party> way=<n> at=<n> key=<n|-> place=<place>
        stamp=<b.e.t> stands=<ids> ends=<ids> cause=<depth>@<place|->@<act id>|-
    astart <n> <the fields of a start>
    judged <act n> <verdict> <b.e.t> <party>
    q <tag> <question> <words…>
    end

Parties `p<n>`, `a<n>`, `r<n>`, `sys`. Places `part<n>`, `fixed`, `policy`,
`rec<n>`. An act id is `P.<party>.<n>` (picked, lane 0) or
`P.<party>.<lane>.<n>`, or `C.<party>.<act id>` (caused). Kinds are the
constructors of `Kind` in lower case. A list of ids is comma-separated, `-` when
empty. A body is `none`, `right/<part>[x<hex digest>|@<act n>]/<s|-><w|-><g|->`
(`@<n>`: one exact act, the case's act n, whose digest the reader puts in),
`row/v<n>|hide|inherit/<digest|->/<based-on|->`,
`owners/<T>/<timer|->/<0|1>/<id:person:weight,…|->[/<3 bits>:<stops>]`, `rule/<rule>`, `num/<n>`,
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

/-- An agent's id (law 60, fifth pass): `<value>` is made from no person (the
histories written before the fifth pass), `<person>_<value>` is made from her. -/
def parseAgentId (s : String) : Option AgentId :=
  match s.splitOn "_" with
  | [v] => v.toNat?.map (fun v => ⟨0, v⟩)
  | [p, v] => do pure ⟨← p.toNat?, ← v.toNat?⟩
  | _ => none

def agentIdText (a : AgentId) : String :=
  if a.person == 0 then s!"{a.value}" else s!"{a.person}_{a.value}"

def parseParty (s : String) : Option Party :=
  if s == "sys" then some .system
  else if s == "all" then some .everyone
  else if s.startsWith "p" then (dropS s 1).toNat?.map .person
  else if s.startsWith "a" then (parseAgentId (dropS s 1)).map .agent
  else if s.startsWith "r" then (dropS s 1).toNat?.map .reaction
  else none

def partyText : Party → String
  | .person n => s!"p{n}"
  | .agent n => "a" ++ agentIdText n
  | .system => "sys"
  | .reaction n => s!"r{n}"
  -- **(D6, edition 4)** law 24: everyone, as the holder of a give
  | .everyone => "all"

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
  | ["P", p, n] => do pure (.picked (← parseParty p) 0 (← n.toNat?))
  | ["P", p, l, n] => do pure (.picked (← parseParty p) (← l.toNat?) (← n.toNat?))
  | "C" :: p :: rest => do pure (.caused (← parseParty p) (← parseActIdParts rest))
  | _ => none

def parseActId (s : String) : Option ActId := parseActIdParts (s.splitOn ".")

def actIdText : ActId → String
  | .picked p 0 n => s!"P.{partyText p}.{n}"
  | .picked p l n => s!"P.{partyText p}.{l}.{n}"
  | .caused p c => s!"C.{partyText p}." ++ actIdText c

/-- An id (law 54, fifth pass). A number `n` is `Id.ofNat n`, an id that no act
of the line made (a begun state's, and every id of the histories written before
the fifth pass); an id the gate made is `<act id>#<index>`. -/
def parseId (s : String) : Option Id :=
  match s.splitOn "#" with
  | [n] => n.toNat?.map Id.ofNat
  | [a, i] => do pure ⟨← parseActId a, ← i.toNat?⟩
  | _ => none

def idText (i : Id) : String :=
  match i.act, i.index with
  | .picked .system 0 n, 0 => toString n
  | a, k => s!"{actIdText a}#{k}"

def optId (s : String) : Option (Option Id) :=
  if s == "-" then some none else (parseId s).map some

def idList (s : String) : Option (List Id) := (listOf s).mapM parseId

def idsText (l : List Id) : String :=
  if l.isEmpty then "-" else ",".intercalate (l.map idText)

def optIdText (o : Option Id) : String := (o.map idText).getD "-"

/-- A digest's code (C16) as one word: its numbers joined by `.`. -/
def codeText (l : List Nat) : String := ".".intercalate (l.map toString)

def parseCode (s : String) : Option (List Nat) :=
  if s.isEmpty then some [] else (s.splitOn ".").mapM String.toNat?

/-- A cover written `<part>@<n>` is held with this mark until the acts are read:
no content's code starts with it (a place's tag is 0 to 3). -/
def atMark : Nat := 999999

/-! ## Kinds, rights, rows, rules, owner states, bodies -/

def kindNames : List (Kind × String) :=
  [(.row, "row"), (.given, "given"), (.lent, "lent"), (.hold, "hold"), (.rule, "rule"),
   (.limit, "limit"), (.setting, "setting"), (.ownership, "ownership"),
   (.ownerState, "ownerstate"), (.lane, "lane"), (.voice, "voice"), (.challenge, "challenge"),
   (.here, "here"), (.globalRule, "globalrule"), (.key, "key"), (.signInWay, "signinway"),
   (.cap, "cap"), (.vault, "vault"), (.release, "release"), (.hand, "hand"),
   (.lendMax, "lendmax"), (.lanesBy, "lanesby"), (.maker, "maker"), (.agentOf, "agentof"),
   (.keyLeave, "keyleave"), (.narrowing, "narrowing"),
   -- **(D8, edition 4)** laws 55, 58
   (.lanesPace, "lanespace"), (.doorDistances, "doordistances")]

def parseKind (s : String) : Option Kind := (kindNames.find? (·.2 == s)).map (·.1)

def kindText (k : Kind) : String := ((kindNames.find? (·.1 == k)).map (·.2)).getD "?"

/-- A digest as one word: the bytes of its flat text in hex. -/
def hexOf (s : String) : String :=
  let d := "0123456789abcdef".toList
  String.ofList (s.toUTF8.toList.flatMap (fun b =>
    [d.getD (b.toNat / 16) '0', d.getD (b.toNat % 16) '0']))

def hexDigit (c : Char) : Option Nat :=
  if c.isDigit then some (c.toNat - '0'.toNat)
  else if 'a' ≤ c && c ≤ 'f' then some (c.toNat - 'a'.toNat + 10) else none

def unhexBytes : List Char → Option (List UInt8)
  | a :: b :: rest => do
    let x ← hexDigit a
    let y ← hexDigit b
    let r ← unhexBytes rest
    pure ((x * 16 + y).toUInt8 :: r)
  | [] => some []
  | _ => none

def unhex (s : String) : Option String := do
  let bs ← unhexBytes s.toList
  String.fromUTF8? (ByteArray.mk bs.toArray)

/-- A cover: `<part>` for a part, `<part>x<hex of the digest>` for one exact
act (law 29, edition 2). -/
def parseCovers (p : String) : Option Covers :=
  match p.splitOn "@" with
  -- `<part>@<n>`: one exact act, the case's act `n` (a generated case has no
  -- digest of its own); held as `@<n>` until the acts are read (`exactOfActs`)
  | [n, k] => do pure (.exact (← n.toNat?) ⟨[atMark, ← k.toNat?]⟩)
  | _ =>
    match p.splitOn "x" with
    | [n] => n.toNat?.map .part
    | [n, h] => do pure (.exact (← n.toNat?) ⟨← parseCode h⟩)
    | _ => none

/-- A right written `<part>@<n>` covers the one exact act that is the case's
act `n`: its digest is that of what the act says (laws 29, 54). -/
def exactOfActs (acts : List (Nat × Act)) (p : Payload) : Payload :=
  match p with
  | .body (.right r) =>
    match r.covers with
    | .exact n d =>
      match d.code with
      | [m, k] =>
        if m == atMark then
          match (acts.find? (·.1 == k)).map (·.2) with
          | some a => .body (.right { r with covers := .exact n (contentOf a).digest })
          | none => p
        else p
      | _ => p
    | _ => p
  | _ => p

def coversText : Covers → String
  | .part n => toString n
  | .exact n d =>
    match d.code with
    | [m, k] => if m == atMark then s!"{n}@{k}" else s!"{n}x{codeText d.code}"
    | _ => s!"{n}x{codeText d.code}"

/-- Harness round 5: a right of the first state on one exact act that is the
history's act `k` is written `<part>@<k>`, so that a build, which has no
digest of the machine's, reads it as that act; `exactOfActs` reads it back to
the same digest. A digest no act of the history has stays as its code. -/
def atActs (h : List Act) (p : Payload) : Payload :=
  match p with
  | .body (.right r) =>
    match r.covers with
    | .exact n d =>
      match ((List.range h.length).zip h).find? (fun (_, a) => (contentOf a).digest == d) with
      | some (i, _) => .body (.right { r with covers := .exact n ⟨[atMark, i + 1]⟩ })
      | none => p
    | _ => p
  | _ => p

def parseRight (p f : String) : Option Right :=
  match parseCovers p, f.toList with
  | some c, [s, w, g] => some { covers := c, see := s == 's', write := w == 'w', give := g == 'g' }
  | _, _ => none

def rightText (r : Right) : String :=
  s!"right/{coversText r.covers}/" ++ (if r.see then "s" else "-") ++ (if r.write then "w" else "-") ++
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
  | [i, p, w] => do pure ⟨← parseId i, ← p.toNat?, ← w.toNat?⟩
  | _ => none

def seatText (s : Seat) : String := s!"{idText s.id}:{s.person}:{s.weight}"

def stopNames : List (FixedAct × Char) :=
  [(.here, 'h'), (.voice, 'v'), (.challenge, 'c'), (.ownerAct, 'o'), (.close, 'x'),
   (.takeBack, 't')]

/-- **(C15)** What each taken act on the fixed path was, as `Sent.acts` holds
it (law 21): `<c>:<party>,…`, `c` a letter of `stopNames` or `y` for `other`;
`-` when none (a line written before edition 3 has no such word). -/
def sentActNames : List (FixedAct × Char) := stopNames ++ [(.other, 'y')]

def parseSentActs (s : String) : Option (List (FixedAct × Party)) :=
  (listOf s).mapM (fun w => match w.splitOn ":" with
    | [c, p] => do
      let f ← (sentActNames.find? (fun x => [x.2] == c.toList)).map (·.1)
      pure (f, ← parseParty p)
    | _ => none)

def sentActsText (xs : List (FixedAct × Party)) : String :=
  if xs.isEmpty then "-"
  else ",".intercalate (xs.map (fun (f, p) =>
    s!"{((sentActNames.find? (·.1 == f)).map (·.2)).getD '?'}:{partyText p}"))

/-- The settings of an owner state that edition 2 added (laws 17, 21, 53), as
one optional word: three bits (the voice dies with the state, is taken back, may
be sent on a lend) and the acts that stop her clock, e.g. `100:hvcoxt`. Absent,
each takes the core's default. -/
def parseOwnerSettings (os : OwnerState) (x : String) : Option OwnerState :=
  match x.splitOn ":" with
  | [bits, stops] => match bits.toList with
    | [d, t, l] => do
      -- (C15) `y`: `other`, an act of none of the other kinds
      let stops ← stops.toList.mapM (fun c => (sentActNames.find? (·.2 == c)).map (·.1))
      pure { os with voiceDiesWithState := d == '1', voiceTakenBack := t == '1',
                     voiceLent := l == '1', stops := stops }
    | _ => none
  | _ => none

def parseOwners (t timer sig seats : String) (x : Option String := none) : Option OwnerState := do
  let T ← t.toNat?
  let timer ← optNat timer
  let signatures ← boolOf sig
  let seats ← (listOf seats).mapM parseSeat
  let os : OwnerState := { seats := seats, T := T, timer := timer, signatures := signatures }
  match x with
  | none => pure os
  | some x => parseOwnerSettings os x

def ownersText (os : OwnerState) : String :=
  let d : OwnerState := { seats := os.seats, T := os.T, timer := os.timer,
                          signatures := os.signatures }
  s!"owners/{os.T}/{optText os.timer}/{bit os.signatures}/" ++
    (if os.seats.isEmpty then "-" else ",".intercalate (os.seats.map seatText)) ++
    (if os == d then ""
     else s!"/{bit os.voiceDiesWithState}{bit os.voiceTakenBack}{bit os.voiceLent}:" ++
       String.ofList (os.stops.filterMap (fun f => (sentActNames.find? (·.1 == f)).map (·.2))))

/-- An owner state as one word, as the questions of brief C give it. -/
def parseOwnersWord (s : String) : Option OwnerState :=
  match s.splitOn "/" with
  | ["owners", t, timer, sig, seats] => parseOwners t timer sig seats
  | ["owners", t, timer, sig, seats, x] => parseOwners t timer sig seats (some x)
  | _ => none

def parseBody (s : String) : Option Body :=
  match s.splitOn "/" with
  | ["none"] => some .none
  | ["right", p, f] => (parseRight p f).map .right
  -- **(D5, edition 4)** law 39: a row's body no longer holds `:based-on`
  -- (the act does, `based=`); a fourth word written before edition 4 is read
  -- and dropped
  | ["row", v, d] => do pure (.row (← parseRowVal v) (← optNat d))
  | ["row", v, d, _] => do pure (.row (← parseRowVal v) (← optNat d))
  | ["dist", b, a, l] => do pure (.distances (← b.toNat?) (← a.toNat?) (← l.toNat?))
  | ["voicefor", d, u] => do pure (.voiceFor ⟨← parseCode d⟩ (← optId u))
  | ["owners", t, timer, sig, seats] => (parseOwners t timer sig seats).map .owners
  | ["owners", t, timer, sig, seats, x] => (parseOwners t timer sig seats (some x)).map .owners
  | ["rule", r] => (parseRule r).map .rule
  | ["num", n] => n.toNat?.map .num
  | ["person", n] => n.toNat?.map .person
  | ["piece", k] => (parseKind k).map .piece
  | _ => none

def bodyText : Body → String
  | .none => "none"
  | .right r => rightText r
  | .row v d => s!"row/{rowValText v}/{optText d}"
  | .distances b a l => s!"dist/{b}/{a}/{l}"
  | .voiceFor d u => s!"voicefor/{codeText d.code}/{optIdText u}"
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
    pure (.names c (← optId u))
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
  let id ← (field fs "id").bind parseId
  let kind ← (field fs "kind").bind parseKind
  let holder ← (field fs "holder").bind parseParty
  let payload ← (field fs "pay").bind pay
  let slot ← parseSlot ((field fs "slot").getD "-")
  let src ← optId ((field fs "src").getD "-")
  let hangs ← boolOf ((field fs "hangs").getD "0")
  let replaces ← optId ((field fs "replaces").getD "-")
  pure { id := id, kind := kind, holder := holder, payload := payload, slot := slot, src := src,
         hangs := hangs, replaces := replaces }

def startFieldsText {β : Type} (pay : β → String) (st : StartOf β) : String :=
  s!"id={idText st.id} kind={kindText st.kind} holder={partyText st.holder} pay={pay st.payload} " ++
    s!"slot={slotText st.slot} src={optIdText st.src} hangs={bit st.hangs} " ++
    s!"replaces={optIdText st.replaces}"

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
  /-- **(edition 4, road (b))** The numbers of the acts sent at the base
  (`line=base` on the act line): `run` judges them on the base's own line,
  from the empty base, and the base record they make is the one the lane's
  acts read; the case's `policy` lines are then not read. -/
  baseActs : List Nat := []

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
    | [p, n] => do pure (Id.ofNat 0, (← parseParty p), (← n.toNat?))
    | [i, p, n] => do pure ((← parseId i), (← parseParty p), (← n.toNat?))
    | _ => none)
  let agents ← (listOf ((field fs "agents").getD "-")).mapM (fun k =>
    match k.splitOn ":" with
    | [a, p] => do pure ((← parseAgentId a), (← p.toNat?))
    | _ => none)
  -- **(D8, edition 4)** laws 55, 58: the door's pace and distances
  let lanesPace ← optNat ((field fs "lanespace").getD "-")
  let distances ← (match (field fs "dist").getD "-" with
    | "-" => some none
    | w => match w.splitOn "/" with
      | [b, a, l] => do pure (some ((← b.toNat?), (← a.toNat?), (← l.toNat?)))
      | _ => none)
  pure { ways := ways, keys := keys, maxLends := maxLends, agents := agents,
         signedIn := signedIn, cap := cap, globalRules := globalRules,
         lanesByRight := lanesByRight, makers := makers, lanesPace := lanesPace,
         distances := distances }

def policyText (p : Policy) : String :=
  s!"policy ways={natsText p.ways} keys=" ++
    (if p.keys.isEmpty then "-" else ",".intercalate (p.keys.map (fun k => s!"{k.1}:{k.2}"))) ++
    s!" maxlends={optText p.maxLends} signedin={natsText p.signedIn} cap={optText p.cap}" ++
    s!" global={rulesText p.globalRules} lanesbyright={bit p.lanesByRight} makers=" ++
    (if p.makers.isEmpty then "-"
     else ",".intercalate (p.makers.map (fun m => s!"{idText m.1}:{partyText m.2.1}:{m.2.2}"))) ++
    " agents=" ++
    (if p.agents.isEmpty then "-"
     else ",".intercalate (p.agents.map (fun k => s!"{agentIdText k.1}:{k.2}"))) ++
    (match p.lanesPace with | some n => s!" lanespace={n}" | none => "") ++
    (match p.distances with | some (b, a, l) => s!" dist={b}/{a}/{l}" | none => "")

/-- **(D2, edition 4)** Which line a state is (law 54): `base`, `lane<n>`;
not said is written as no `line` word. -/
def parseLineOf (s : String) : Option LineOf :=
  if s == "base" then some .base
  else if s.startsWith "lane" then (dropS s 4).toNat?.map .lane
  else none

def lineOfText : LineOf → Option String
  | .notSaid => none
  | .base => some "base"
  | .lane n => some s!"lane{n}"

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
  let stands ← idList ((field fs "stands").getD "-")
  let ends ← idList ((field fs "ends").getD "-")
  let cause ← parseCause ((field fs "cause").getD "-")
  -- **(D1, edition 4)** `deploy=1`: the sign-in outcome names the deploy
  let deploy ← boolOf ((field fs "deploy").getD "0")
  -- **(D5, edition 4)** `based=<id:n,…|->`: law 39's `:based-on`, once per act
  let basedOn ← (listOf ((field fs "based").getD "-")).mapM (fun w =>
    match w.splitOn ":" with
    | [i, k] => do pure ((← parseId i), (← k.toNat?))
    | _ => none)
  let _ := n
  pure { id := id, sender := { who := who, verifier := way, signedAt := at_, key := key,
                               deploy := deploy },
         place := place, stamp := stamp, starts := [], ends := ends, standsOn := stands,
         cause := cause, basedOn := basedOn }

/-- Edition 2 has the gate write four fields of an item when it takes the act
that starts it (`State.take`, laws 26 and 43): who gave it, the id it was given
or lent from, and the root it was counted to. A case written before edition 2
gives none of them for the items it starts from. Each field a line leaves out
is drawn from the item as the gate would have written it in a lawful state: the
giver is the holder of the id a permission comes from, `givenFrom`/`lentFrom`
is that id by `hangs`, and the root is the root holder of `src`, which is what
run 2's core counted by. A field the line gives is kept as given. -/
def drawWritten (st0 : List Item) (marks : List (Bool × Bool × Bool × Bool)) : List Item :=
  (st0.zip marks).map (fun (it, m) =>
    let perm := isPermission it.kind
    { it with
      root := if m.1 then (it.src.bind (rootHolder st0 (st0.length + 1))).getD .system
              else it.root,
      giver := if m.2.1 then (if perm then (it.src.bind (find st0)).map (·.holder) else none)
               else it.giver,
      givenFrom := if m.2.2.1 then (if perm && !it.hangs then it.src else none) else it.givenFrom,
      lentFrom := if m.2.2.2 then (if perm && it.hangs then it.src else none) else it.lentFrom })

/-- A case from its lines. The contents come first, since a voice names one. -/
def parseCase (name : String) (lines : List String) : Except String Case := do
  -- contents
  let mut cs : List (String × Place × List Id × List (StartOf Body)) := []
  for l in lines do
    match words l with
    | "content" :: c :: rest =>
      let fs := fieldsOf rest
      let some pl := (field fs "place").bind parsePlace | throw s!"{name}: content {c}: no place"
      let some ends := idList ((field fs "ends").getD "-") | throw s!"{name}: content {c}: ends"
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
  let mut marks : List (Bool × Bool × Bool × Bool) := []
  for l in lines do
    match words l with
    | "item" :: rest =>
      let fs := fieldsOf rest
      let some st := parseStartWith (parsePayload contents) fs | throw s!"{name}: not an item: {l}"
      let some pl := (field fs "place").bind parsePlace | throw s!"{name}: an item with no place: {l}"
      let some sp := parseStamp ((field fs "stamp").getD "0.0.0") | throw s!"{name}: stamp: {l}"
      let optParty : String → Option (Option Party) := fun w =>
        if w == "-" then some none else (parseParty w).map some
      let some giver := (field fs "giver").mapM optParty | throw s!"{name}: giver: {l}"
      let some gfrom := (field fs "gfrom").mapM optId | throw s!"{name}: gfrom: {l}"
      let some lfrom := (field fs "lfrom").mapM optId | throw s!"{name}: lfrom: {l}"
      let some root := (field fs "root").mapM parseParty | throw s!"{name}: root: {l}"
      let it : Item := { toStartOf := st, place := pl, stamp := sp, giver := giver.join,
                         givenFrom := gfrom.join, lentFrom := lfrom.join,
                         root := root.getD .system }
      marks := marks ++ [(root.isNone, giver.isNone, gfrom.isNone, lfrom.isNone)]
      c := { c with state := { c.state with started := c.state.started ++ [it] } }
    | "sent" :: w :: e :: b :: x =>
      let some w := parseParty w | throw s!"{name}: sent {w}"
      let some e := idList e | throw s!"{name}: sent ends {e}"
      let some b := b.toNat? | throw s!"{name}: sent before {b}"
      let some xs := parseSentActs (x.headD "-") | throw s!"{name}: sent acts {x}"
      c := { c with state := { c.state with sent := c.state.sent ++ [⟨w, e, b, xs⟩] } }
    | ["ended", i] =>
      let some i := parseId i | throw s!"{name}: ended {i}"
      c := { c with state := { c.state with ended := c.state.ended ++ [i] } }
    | ["reached", pl, sp] =>
      let some pl := parsePlace pl | throw s!"{name}: reached {pl}"
      let some sp := parseStamp sp | throw s!"{name}: reached stamp {sp}"
      c := { c with state := { c.state with reached := c.state.reached ++ [(pl, sp)] } }
    | ["line", w] =>
      let some ln := parseLineOf w | throw s!"{name}: line {w}"
      c := { c with state := { c.state with line := ln } }
    | "policy" :: rest =>
      let some p := parsePolicy (fieldsOf rest) | throw s!"{name}: not a policy: {l}"
      c := { c with base := c.base ++ [p] }
    | "act" :: n :: rest =>
      let some n := n.toNat? | throw s!"{name}: act {n}"
      let some a := parseActHead n (fieldsOf rest) | throw s!"{name}: not an act: {l}"
      acts := acts ++ [(n, a)]
      if field (fieldsOf rest) "line" == some "base" then
        c := { c with baseActs := c.baseActs ++ [n] }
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
  c := { c with state := { c.state with started := drawWritten c.state.started marks } }
  -- harness round 5: an act's start on one exact act `@<k>` is read as act
  -- k's digest too (the acts as written), as the first state's items are
  let acts0 := acts
  acts := acts0.map (fun (n, a) =>
    (n, { a with starts := a.starts.map (fun st => { st with payload := exactOfActs acts0 st.payload }) }))
  let mut record : List Judged := []
  for (n, v, p, r) in judgedLines do
    let some a := (acts.find? (·.1 == n)).map (·.2) | throw s!"{name}: judged names no act {n}"
    record := record ++ [⟨a, v, p, r⟩]
  let started := c.state.started.map (fun it => { it with payload := exactOfActs acts0 it.payload })
  return { c with acts := acts, record := record, state := { c.state with started := started } }

/-- The cases of a text: from each `case <name>` to its `end`. -/
def splitCases (text : String) : List (String × List String) := _root_.Id.run do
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
def contentsOf (ps : List Payload) : Contents := _root_.Id.run do
  let mut cs : Contents := []
  for p in ps do
    match p with
    | .names c _ =>
      if !(cs.any (·.2 == c)) then cs := cs ++ [(s!"c{cs.length + 1}", c)]
    | _ => pure ()
  return cs

def payloadText (cs : Contents) : Payload → String
  | .body b => bodyText b
  | .names c u => s!"names/{((cs.find? (·.2 == c)).map (·.1)).getD "?"}/{optIdText u}"

def contentLines (cs : Contents) : List String :=
  cs.flatMap (fun (n, c) =>
    s!"content {n} place={placeText c.place} ends={idsText c.ends}" ::
      c.starts.map (fun st => s!"cstart {n} " ++ startFieldsText bodyText st))

def itemLine (cs : Contents) (it : Item) : String :=
  "item " ++ startFieldsText (payloadText cs) it.toStartOf ++
    s!" place={placeText it.place} stamp={stampText it.stamp}" ++
    s!" giver={(it.giver.map partyText).getD "-"} gfrom={optIdText it.givenFrom}" ++
    s!" lfrom={optIdText it.lentFrom} root={partyText it.root}"

def actLines (cs : Contents) (n : Nat) (a : Act) : List String :=
  (s!"act {n} id={actIdText a.id} who={partyText a.sender.who} way={a.sender.verifier} " ++
      s!"at={a.sender.signedAt} key={optText a.sender.key} place={placeText a.place} " ++
      s!"stamp={stampText a.stamp} stands={idsText a.standsOn} ends={idsText a.ends} " ++
      s!"cause={causeText a.cause}" ++
      (if a.sender.deploy then " deploy=1" else "") ++
      (if a.basedOn.isEmpty then ""
       else " based=" ++ ",".intercalate (a.basedOn.map (fun (i, k) => s!"{idText i}:{k}")))) ::
    a.starts.map (fun st => s!"astart {n} " ++ startFieldsText (payloadText cs) st)

/-- A history as a case: the first state, the base, the acts, and the one
question `run`. -/
def historyText (name : String) (base : BaseRecord) (s0 : State) (h0 : List Act) : List String :=
  let s : State := { s0 with started := s0.started.map (fun (it : Item) => ({ it with payload := atActs h0 it.payload } : Item)) }
  let h : List Act := h0.map (fun (a : Act) =>
    ({ a with starts := a.starts.map (fun (st : Start) => ({ st with payload := atActs h0 st.payload } : Start)) } : Act))
  let cs := contentsOf (s.started.map (·.payload) ++ h.flatMap (fun a => a.starts.map (·.payload)))
  [s!"case {name}"] ++ contentLines cs ++ s.started.map (itemLine cs) ++
    s.ended.map (fun i => s!"ended {idText i}") ++
    s.sent.map (fun x =>
      s!"sent {partyText x.who} {idsText x.ends} {x.before} {sentActsText x.acts}") ++
    s.reached.map (fun r => s!"reached {placeText r.1} {stampText r.2}") ++
    ((lineOfText s.line).map (fun w => [s!"line {w}"])).getD [] ++
    base.map policyText ++
    ((List.range h.length).zip h).flatMap (fun (i, a) => actLines cs (i + 1) a) ++
    ["q run run", "end"]

end Conform
