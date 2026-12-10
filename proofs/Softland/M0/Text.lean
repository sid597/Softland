import Softland.M0.Gate

/-!
# M0: the exchange format, as text

One act on one line, in words that both sides read with no library: Lean
here, Clojure in `proofs/compare/src/softland/compare/text.clj`. The format is
written out in `proofs/compare/README.md`.

    <act-id> <who> <lane> <permission or -> | <e> <k> <v or -> | ...

A permission for one exact act names its act as `exact:#k`, the k-th of the
file's `yes` lines; each side makes its own digest of that act.
-/

namespace Softland.M0.Text

open Softland.M0

/-! ## Printing -/

def idText : Id → String
  | .system => "system"
  | .base => "base"
  | .anyone => "anyone"
  | .anyoneSignedIn => "anyone-signed-in"
  | .person n => s!"person.{n}"
  | .agent n => s!"agent.{n}"
  | .run n => s!"run.{n}"
  | .name n => s!"n{n}"
  | .uuid n => s!"u{n}"

def keyText : Key → String
  | .depot => "depot"
  | .permission => "permission"
  | .whoMayReadActs => "who-may-read-acts"
  | .buildsOn => "builds-on"
  | .markedKeys => "marked-keys"
  | .limits => "limits"
  | .plain i => idText i

def giveText (g : GiveSet) : String :=
  let parts := (if g.see then ["see"] else []) ++ (if g.write then ["write"] else []) ++
    (if g.give then ["give"] else []) ++ (if g.owner then ["owner"] else []) ++
    (if g.everyone then ["everyone"] else [])
  "/".intercalate parts

def allowsText (a : Allows) : String :=
  let parts := (if a.see then ["see"] else []) ++ (if a.write then ["write"] else []) ++
    (if a.give.isEmpty then [] else ["give:" ++ giveText a.give]) ++
    (if a.owner then ["owner"] else [])
  if parts.isEmpty then "none" else "+".intercalate parts

/-- The yes table: for the k-th act that a permission for one exact act may
name, its digest. -/
abbrev Yeses := List (Nat × UInt64)

def coversText (ys : Yeses) : Covers → String
  | .defaultGroup l => "dg:" ++ idText l
  | .exactAct h =>
    match ys.find? (·.2 == h) with
    | some (k, _) => s!"exact:#{k}"
    | none => s!"exact:h{h}"

def permText (ys : Yeses) (p : Perm) : String :=
  let base := s!"P(h={idText p.holder},a={allowsText p.allows},c={coversText ys p.covers},by={idText p.givenBy}"
  let u := match p.under with
    | some n => s!",under=u{n}"
    | none => ""
  let l := match p.lentFrom with
    | some n => s!",lent=u{n}"
    | none => ""
  base ++ u ++ l ++ ")"

def valText (ys : Yeses) : Val → String
  | .perm p => permText ys p
  | .depot .streaming => "streaming"
  | .depot .microbatch => "microbatch"
  | .readWord .members => "members"
  | .readWord .everyone => "everyone"
  | .limits l => match l.facts with
    | some n => s!"L\{facts={n}}"
    | none => "L{}"
  | .lanes n => s!"lanes:{n}"
  | .keySet n => s!"keys:{n}"
  | .plain n => s!"v{n}"

def factText (ys : Yeses) (f : Fact) : String :=
  let v := match f.v with
    | some v => valText ys v
    | none => "-"
  s!"{idText f.e} {keyText f.k} {v}"

/-- The body of an act: all but its act-id. -/
def bodyText (ys : Yeses) (a : Act) : String :=
  let p := match a.permission with
    | some n => s!"u{n}"
    | none => "-"
  let facts := a.facts.map (fun f => " | " ++ factText ys f)
  s!"{idText a.who} {idText a.lane} {p}" ++ String.join facts

def actText (ys : Yeses) (a : Act) : String := s!"x{a.id} " ++ bodyText ys a

def rowText (ys : Yeses) : Row → String
  | .holds v => valText ys v
  | .cleared => "cleared"
  | .used => "used"

def sortStrings (l : List String) : List String :=
  (l.toArray.qsort (· < ·)).toList

/-- The state as sorted lines, the same on both sides. -/
def stateLines (ys : Yeses) (s : State) (answers : Bool := true) : List String :=
  sortStrings <|
    s.facts.map (fun (p, r) => s!"fact {idText p.lane} {idText p.e} {keyText p.k} {rowText ys r}") ++
    s.owners.map (fun (l, n) => s!"owner {idText l} u{n}") ++
    s.byHolder.map (fun (l, h, n) => s!"holder {idText l} {idText h} u{n}") ++
    (if answers then s.answered.map (fun (l, n) => s!"answer {idText l} x{n}") else [])

/-- What changed from one state to the next: `+line` and `-line`, sorted. -/
def diffLines (before after : List String) : List String :=
  sortStrings <|
    (after.filter (fun l => !before.contains l)).map ("+" ++ ·) ++
    (before.filter (fun l => !after.contains l)).map ("-" ++ ·)

def wordText : Word → String
  | .laneBelongsToTheOtherGate => "lane-belongs-to-the-other-gate"
  | .laneNotMade => "lane-not-made"
  | .onlyTheSystemWritesLimits => "only-the-system-writes-limits"
  | .noPermission => "no-permission"
  | .permissionNeverGiven => "permission-never-given"
  | .permissionEnded => "permission-ended"
  | .permissionUsedUp => "permission-used-up"
  | .whoNotThePermissionsHolder => "who-not-the-permissions-holder"
  | .actNotTheOnePermitted => "act-not-the-one-permitted"
  | .permissionAboveEnded => "permission-above-ended"
  | .replacedFactNotCurrent => "replaced-fact-not-current"
  | .settingNotOnTheLane => "setting-not-on-the-lane"
  | .permissionNotGivenByTheActsWho => "permission-not-given-by-the-acts-who"
  | .permissionNotUnderTheActsOwn => "permission-not-under-the-acts-own"
  | .permissionNotLentFromTheActsOwn => "permission-not-lent-from-the-acts-own"
  | .madeUnderALentPermissionIsLent => "made-under-a-lent-permission-is-lent"
  | .anAgentOrARunOnlyBorrows => "an-agent-or-a-run-only-borrows"
  | .anyoneOnlySees => "anyone-only-sees"
  | .anyoneSignedInOnlySeesAndWrites => "anyone-signed-in-only-sees-and-writes"
  | .permissionCoversMoreThanTheActsOwn => "permission-covers-more-than-the-acts-own"
  | .permissionGivesMoreThanItsGiverMay => "permission-gives-more-than-its-giver-may"
  | .permissionLentTooDeep => "permission-lent-too-deep"
  | .aChangeKeepsHolderGiverAndLender => "a-change-keeps-holder-giver-and-lender"
  | .changingWhatAPermissionCoversNotBuilt => "changing-what-a-permission-covers-not-built"
  | .changeChangesNothing => "change-changes-nothing"
  | .mayNotLowerThePermission => "may-not-lower-the-permission"
  | .noPermissionToEnd => "no-permission-to-end"
  | .permissionAlreadyEnded => "permission-already-ended"
  | .permissionAlreadyUsed => "permission-already-used"
  | .mayNotEndThePermission => "may-not-end-the-permission"
  | .aPermissionIdTakesOnePermission => "a-permission-id-takes-one-permission"
  | .storeKeyRetractNotBuilt => "store-key-retract-not-built"
  | .changingADepotNotDecided => "changing-a-depot-not-decided"
  | .storeKeyTakesOneWrite => "store-key-takes-one-write"
  | .onlyAnOwnerWritesASetting => "only-an-owner-writes-a-setting"
  | .permissionDoesNotAllowWriting => "permission-does-not-allow-writing"
  | .permissionLentFromOneTheActEnds => "permission-lent-from-one-the-act-ends"
  | .laneWouldHaveNoOwner => "lane-would-have-no-owner"
  | .holderWouldHoldTooManyPermissions => "holder-would-hold-too-many-permissions"
  | .tooHeavyToKeep => "too-heavy-to-keep"
  | .unknownVersion => "unknown-version"
  | .whoNotAParty => "who-not-a-party"
  | .malformed => "malformed"
  | .permissionNotAnId => "permission-not-an-id"
  | .emptyAct => "empty-act"
  | .unknownPart => "unknown-part"
  | .noDoorTime => "no-door-time"
  | .limitsFactNotLimits => "limits-fact-not-limits"
  | .limitOverTheCeiling => "limit-over-the-ceiling"
  | .limitBelowTheFloor => "limit-below-the-floor"
  | .tooManyFacts => "too-many-facts"
  | .tooManyBasedOn => "too-many-based-on"
  | .storeKeyNotKnown => "store-key-not-known"
  | .depotFactNotADepotWord => "depot-fact-not-a-depot-word"
  | .permissionFactNotOnAnId => "permission-fact-not-on-an-id"
  | .permissionFactNotAPermission => "permission-fact-not-a-permission"
  | .whoMayReadActsFactNotMembersOrEveryone => "who-may-read-acts-fact-not-members-or-everyone"
  | .buildsOnFactNotAListOfLanes => "builds-on-fact-not-a-list-of-lanes"
  | .buildsOnTooManyLanes => "builds-on-too-many-lanes"
  | .markedKeysFactNotASetOfKeys => "marked-keys-fact-not-a-set-of-keys"
  | .tooManyMarkedKeys => "too-many-marked-keys"
  | .markedKeyInTheStoresNamespace => "marked-key-in-the-stores-namespace"
  | .placeNamedTwice => "place-named-twice"
  | .replacesOwnFact => "replaces-own-fact"
  | .idTooLong => "id-too-long"
  | .tooManyFactsForTheStore => "too-many-facts-for-the-store"
  | .tooManyBasedOnForTheStore => "too-many-based-on-for-the-store"
  | .buildsOnTooManyLanesForTheStore => "builds-on-too-many-lanes-for-the-store"
  | .tooManyMarkedKeysForTheStore => "too-many-marked-keys-for-the-store"
  | .valueTooLargeForTheStore => "value-too-large-for-the-store"
  | .actTooLargeForTheStore => "act-too-large-for-the-store"
  | .valueTooLarge => "value-too-large"
  | .actTooLarge => "act-too-large"
  | .numberOrKeywordTooLong => "number-or-keyword-too-long"

def verdictText : Verdict → String
  | .passed => "accepted"
  | .repeat => "repeat"
  | .refused w => wordText w

/-! ## Reading -/

/-- The text after its first `n` characters. -/
def dropS (s : String) (n : Nat) : String := String.ofList (s.toList.drop n)

/-- The text without its last `n` characters. -/
def dropEndS (s : String) (n : Nat) : String := String.ofList (s.toList.take (s.length - n))

def parseNatAfter (pre s : String) : Option Nat :=
  if s.startsWith pre then (dropS s pre.length).toNat? else none

def parseId (s : String) : Option Id :=
  match s with
  | "system" => some .system
  | "base" => some .base
  | "anyone" => some .anyone
  | "anyone-signed-in" => some .anyoneSignedIn
  | _ =>
    (parseNatAfter "person." s).map .person <|>
    (parseNatAfter "agent." s).map .agent <|>
    (parseNatAfter "run." s).map .run <|>
    (parseNatAfter "n" s).map .name <|>
    (parseNatAfter "u" s).map .uuid

def parseKey (s : String) : Option Key :=
  match s with
  | "depot" => some .depot
  | "permission" => some .permission
  | "who-may-read-acts" => some .whoMayReadActs
  | "builds-on" => some .buildsOn
  | "marked-keys" => some .markedKeys
  | "limits" => some .limits
  | _ => (parseId s).map .plain

def parseGive (s : String) : Option GiveSet :=
  (s.splitOn "/").foldlM (fun (g : GiveSet) w =>
    match w with
    | "see" => some { g with see := true }
    | "write" => some { g with write := true }
    | "give" => some { g with give := true }
    | "owner" => some { g with owner := true }
    | "everyone" => some { g with everyone := true }
    | _ => none) {}

def parseAllows (s : String) : Option Allows :=
  if s == "all" then some ownerAllows
  else if s == "none" then some {}
  else (s.splitOn "+").foldlM (fun (a : Allows) w =>
    match w with
    | "see" => some { a with see := true }
    | "write" => some { a with write := true }
    | "owner" => some { a with owner := true }
    | _ => if w.startsWith "give:" then (parseGive (dropS w 5)).map (fun g => { a with give := g })
           else none) {}

def parseCovers (ys : Yeses) (s : String) : Option Covers :=
  if s.startsWith "dg:" then (parseId (dropS s 3)).map .defaultGroup
  else if s.startsWith "exact:#" then
    match (dropS s 7).toNat? with
    | some k => (ys.find? (·.1 == k)).map (fun (_, h) => .exactAct h)
    | none => none
  else if s.startsWith "exact:h" then (dropS s 7).toNat?.map (fun n => .exactAct n.toUInt64)
  else none

def parsePerm (ys : Yeses) (s : String) : Option Perm := do
  guard (s.startsWith "P(" && s.endsWith ")")
  let inner := dropEndS (dropS s 2) 1
  let parts := inner.splitOn ","
  let field (k : String) : Option String :=
    (parts.find? (·.startsWith (k ++ "="))).map (dropS · (k.length + 1))
  let holder ← (field "h").bind parseId
  let allows ← (field "a").bind parseAllows
  let covers ← (field "c").bind (parseCovers ys)
  let by_ ← (field "by").bind parseId
  let under := (field "under").bind (parseNatAfter "u")
  let lent := (field "lent").bind (parseNatAfter "u")
  pure { holder := holder, allows := allows, covers := covers, givenBy := by_,
         under := under, lentFrom := lent }

def parseVal (ys : Yeses) (s : String) : Option Val :=
  match s with
  | "streaming" => some (.depot .streaming)
  | "microbatch" => some (.depot .microbatch)
  | "members" => some (.readWord .members)
  | "everyone" => some (.readWord .everyone)
  | "L{}" => some (.limits {})
  | _ =>
    if s.startsWith "P(" then (parsePerm ys s).map .perm
    else if s.startsWith "L{facts=" then
      (dropEndS (dropS s 8) 1).toNat?.map (fun n => .limits { facts := some n })
    else (parseNatAfter "lanes:" s).map .lanes <|>
      (parseNatAfter "keys:" s).map .keySet <|>
      (parseNatAfter "v" s).map .plain

def words (s : String) : List String := (s.splitOn " ").filter (· ≠ "")

def parseFact (ys : Yeses) (s : String) : Option Fact :=
  match words s with
  | [e, k, v] => do
    let e ← parseId e
    let k ← parseKey k
    let v ← if v == "-" then pure none else (parseVal ys v).map some
    pure { e := e, k := k, v := v }
  | _ => none

/-- An act's body: `<who> <lane> <permission or -> | facts`, given its act-id. -/
def parseBody (ys : Yeses) (id : Nat) (s : String) : Option Act := do
  match s.splitOn " | " with
  | [] => none
  | head :: facts =>
    match words head with
    | [who, lane, p] =>
      let who ← parseId who
      let lane ← parseId lane
      let p ← if p == "-" then pure none else (parseNatAfter "u" p).map some
      let facts ← facts.mapM (parseFact ys)
      pure { id := id, who := who, lane := lane, permission := p, facts := facts }
    | _ => none

/-- An act with its act-id: `x<n> <body>`. -/
def parseAct (ys : Yeses) (s : String) : Option Act :=
  match s.splitOn " " with
  | x :: _ => do
    let id ← parseNatAfter "x" x
    parseBody ys id (dropS s (x.length + 1))
  | [] => none

end Softland.M0.Text
