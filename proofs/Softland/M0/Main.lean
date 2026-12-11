import Softland.M0.World
import Softland.M0.Read
import Softland.M0.Text
import Softland.Search
import Softland.M0.Forms

/-!
# The program `m0`

    m0 birth                      the state at birth, as lines
    m0 replay FILE                a history, verdict by verdict (`proofs/compare/README.md`)
    m0 sweep WORLD DEPTH OUT [H]  every state within DEPTH of birth, or of the end of
                                  history H, and every act, to OUT
    m0 search WORLD D DI          states at each depth within D by every act and within
                                  DI by acts from inside, and the searches of the page
    m0 forms [CHECK]              every check of `Softland.M0.Forms`, or the one named
    m0 check FILE [NAME]          a history held to the checks of each act and of each
                                  state (those whose name begins NAME)

WORLD is `full` or `small` (`Softland.M0.World`). The Clojure harness under
`proofs/compare/` reads what `replay` and `sweep` write.
-/

namespace Softland.M0.Main

open Softland.M0 Softland.M0.Text Softland.Search

def worldOf : String → Option World
  | "full" => some World.full
  | "small" => some World.small
  | _ => none

def joinLines (l : List String) : String := " ; ".intercalate l

/-! ## Replay -/

/-- A history file: `#` comments, `start birth` or `start empty`,
`yes <k> <body>`, and one act a line, `x<n> <body>`. -/
structure History where
  start : String := "birth"
  yeses : Yeses := []
  acts : List Act := []

def parseHistory (text : String) (yeses : Yeses := []) : Except String History := do
  let mut h : History := { yeses := yeses }
  let mut n := 0
  for raw in text.splitOn "\n" do
    n := n + 1
    let line := raw.trimAscii.toString
    if line.isEmpty || line.startsWith "#" then continue
    if line.startsWith "start " then
      h := { h with start := dropS line 6 }
    else if line.startsWith "yes " then
      match (words line) with
      | _ :: k :: _ =>
        let some k := k.toNat? | throw s!"line {n}: a yes needs a number"
        let body := dropS line (4 + (toString k).length + 1)
        let some a := parseBody h.yeses 0 body | throw s!"line {n}: not an act: {body}"
        h := { h with yeses := h.yeses ++ [(k, hexOf a)] }
      | _ => throw s!"line {n}: a yes needs a number and an act"
    else
      let some a := parseAct h.yeses line | throw s!"line {n}: not an act: {line}"
      h := { h with acts := h.acts ++ [a] }
  return h

def replay (path : String) : IO UInt32 := do
  let text ← IO.FS.readFile path
  match parseHistory text with
  | .error e => IO.eprintln e; return 1
  | .ok h =>
    let start := if h.start == "empty" then ({} : State) else birth
    IO.println s!"start {h.start}"
    IO.println s!"state 0 {joinLines (stateLines h.yeses start)}"
    let mut s := start
    let mut i := 0
    for a in h.acts do
      i := i + 1
      let v := judge s a
      let t := step s a
      IO.println s!"act {i} {actText h.yeses a}"
      IO.println s!"verdict {i} {verdictText v}"
      IO.println s!"diff {i} {joinLines (diffLines (stateLines h.yeses s) (stateLines h.yeses t))}"
      s := t
    IO.println s!"state {i} {joinLines (stateLines h.yeses s)}"
    return 0

/-! ## Sweep -/

def allWords : List Word := [
  .laneBelongsToTheOtherGate, .laneNotMade, .onlyTheSystemWritesLimits, .noPermission,
  .permissionNeverGiven, .permissionEnded, .permissionUsedUp, .whoNotThePermissionsHolder,
  .actNotTheOnePermitted, .permissionAboveEnded, .replacedFactNotCurrent, .settingNotOnTheLane,
  .permissionNotGivenByTheActsWho, .permissionNotUnderTheActsOwn, .permissionNotLentFromTheActsOwn,
  .madeUnderALentPermissionIsLent, .anAgentOrARunOnlyBorrows, .anyoneOnlySees,
  .anyoneSignedInOnlySeesAndWrites, .permissionCoversMoreThanTheActsOwn,
  .permissionGivesMoreThanItsGiverMay, .permissionLentTooDeep, .aChangeKeepsHolderGiverAndLender,
  .changingWhatAPermissionCoversNotBuilt, .changeChangesNothing, .mayNotLowerThePermission,
  .noPermissionToEnd, .permissionAlreadyEnded, .permissionAlreadyUsed, .mayNotEndThePermission,
  .aPermissionIdTakesOnePermission, .storeKeyRetractNotBuilt, .changingADepotNotDecided,
  .storeKeyTakesOneWrite, .onlyAnOwnerWritesASetting, .permissionDoesNotAllowWriting,
  .permissionLentFromOneTheActEnds, .laneWouldHaveNoOwner, .holderWouldHoldTooManyPermissions,
  .tooHeavyToKeep, .unknownVersion, .whoNotAParty, .malformed, .permissionNotAnId, .emptyAct,
  .unknownPart, .noDoorTime, .limitsFactNotLimits, .limitOverTheCeiling, .limitBelowTheFloor,
  .tooManyFacts, .tooManyBasedOn, .storeKeyNotKnown, .depotFactNotADepotWord,
  .permissionFactNotOnAnId, .permissionFactNotAPermission, .whoMayReadActsFactNotMembersOrEveryone,
  .buildsOnFactNotAListOfLanes, .buildsOnTooManyLanes, .markedKeysFactNotASetOfKeys,
  .tooManyMarkedKeys, .markedKeyInTheStoresNamespace, .placeNamedTwice, .replacesOwnFact, .idTooLong,
  .tooManyFactsForTheStore, .tooManyBasedOnForTheStore, .buildsOnTooManyLanesForTheStore,
  .tooManyMarkedKeysForTheStore, .valueTooLargeForTheStore, .actTooLargeForTheStore,
  .valueTooLarge, .actTooLarge, .numberOrKeywordTooLong]

def verdictCode : Verdict → Nat
  | .passed => 0
  | .repeat => 1
  | .refused w => 2 + (allWords.findIdx? (· == w)).getD 999

def sweep (w : World) (wname : String) (depth : Nat) (out : String) (pre : List Act := [])
    (ys : Yeses := w.yesTable) : IO UInt32 := do
  let t0 ← IO.monoMsNow
  let m := freshMachine w.roots
  let start := (pre.foldl step birth).forgetAnswers
  let ls := layers m.step w.acts start depth
  let fixed := w.fixedActs
  let h ← IO.FS.Handle.mk out .write
  h.putStrLn s!"world {wname} depth {depth}"
  h.putStrLn s!"words accepted repeat {" ".intercalate (allWords.map wordText)}"
  for (k, a) in w.yeses do
    h.putStrLn s!"yes {k} {bodyText ys a}"
  for a in setupActs do
    h.putStrLn s!"birth {actText ys a}"
  for a in pre do
    h.putStrLn s!"pre {actText ys a}"
  let seeLanes := w.lanes ++ w.newLanes
  let askers : List (Option Id) := none :: w.whos.map some
  h.putStrLn s!"seeing {" ".intercalate (seeLanes.map idText)} | {" ".intercalate (askers.map fun a => (a.map idText).getD "-")}"
  let mut j := 0
  for a in fixed do
    h.putStrLn s!"act {j} {bodyText ys a}"
    j := j + 1
  -- each state with the act that reached it from its parent
  let mut index : Std.HashMap State Nat := {}
  let mut n := 0
  let mut pairs := 0
  let mut passed := 0
  let mut d := 0
  for layer in ls do
    for r in layer do
      index := index.insert r.state n
      let parent := match r.history.reverse with
        | [] => none
        | last :: _ => some last
      let parentId : Int := match r.history.dropLast with
        | [] => if r.history.isEmpty then -1 else 0
        | hs => (index.get? (hs.foldl m.step start)).map (Int.ofNat) |>.getD (-2)
      let how := match parent with
        | some a => bodyText ys a
        | none => "-"
      let before := stateLines ys r.state false
      h.putStrLn s!"state {n} {parentId} {d} {how}"
      h.putStrLn s!"rows {n} {joinLines before}"
      let changes := w.changeActs r.state
      let mut k := 0
      for a in changes do
        h.putStrLn s!"c {n} {k} {bodyText ys a}"
        k := k + 1
      let all := fixed ++ changes
      let mut codes : Array String := #[]
      let mut diffs : Array String := #[]
      let mut i := 0
      for a in all do
        let v := judge r.state a
        codes := codes.push (toString (verdictCode v))
        if v == .passed then
          passed := passed + 1
          let after := stateLines ys (step r.state a) false
          diffs := diffs.push s!"d {n} {i} {joinLines (diffLines before after)}"
        i := i + 1
      pairs := pairs + all.length
      h.putStrLn s!"v {n} {",".intercalate codes.toList}"
      let sees := seeLanes.flatMap fun l => askers.map fun a =>
        match maySee r.state l a with
        | .yes => "0" | .mayNotSee => "1" | .notMade => "2" | .tooManyPermissions => "3"
      h.putStrLn s!"see {n} {",".intercalate sees}"
      for x in diffs do h.putStrLn x
      n := n + 1
    d := d + 1
  h.putStrLn s!"end states {n} pairs {pairs} accepted {passed}"
  let t1 ← IO.monoMsNow
  IO.println s!"world {wname}, depth {depth}: states by depth {ls.toList.map (·.size)}, {n} states, {fixed.length} fixed acts, {pairs} pairs, {passed} accepted, {t1 - t0} ms"
  return 0

/-! ## Search -/

def ownersOf (s : State) (lane : Id) : List Perm :=
  (s.owners.filter (·.1 == lane)).filterMap fun (_, n) => heldPermission (s.row (permPlace lane n))

/-- The lane is made, and every owner permission of it that stands on its own is the system's. -/
def onlyTheSystemOwns (lane : Id) (s : State) : Bool :=
  s.laneMade lane && !(ownersOf s lane).isEmpty && (ownersOf s lane).all (·.holder == .system)

/-- The first person holds an owner's permission in the lane that stands. -/
def firstPersonOwns (lane : Id) (s : State) : Bool :=
  s.facts.any fun (p, r) => p.lane == lane && p.k == .permission &&
    match heldPermission (some r), p.e.uuidNat with
    | some v, some id => v.holder == firstPerson && v.allows.owner && stands s lane id
    | _, _ => false

def showHistory (ys : Yeses) (h : List Act) : String :=
  "\n".intercalate (h.map fun a => "    " ++ bodyText ys a)

def search (w : World) (wname : String) (depthAll depthInside : Nat) : IO UInt32 := do
  let m := freshMachine w.roots
  let ys := w.yesTable
  let t0 ← IO.monoMsNow
  let all := layers m.step w.acts m.birth depthAll
  let t1 ← IO.monoMsNow
  IO.println s!"world {wname}, {w.fixedActs.length} acts and the changes of each state; from birth by every act: states first reached at each depth {all.toList.map (·.size)}, {t1 - t0} ms"
  let ins := layers m.step (insideOf m w.acts) m.birth depthInside
  let t2 ← IO.monoMsNow
  IO.println s!"from birth by acts from inside, both kinds: states first reached at each depth {ins.toList.map (·.size)}, {t2 - t1} ms"
  let selfOnly : State → List Act := fun s => (w.acts s).filter (fun a => insideSelf a)
  let ins2 := layers m.step selfOnly m.birth depthInside
  let t3 ← IO.monoMsNow
  IO.println s!"from birth by acts that a caller sends as herself: states first reached at each depth {ins2.toList.map (·.size)}, {t3 - t2} ms"
  -- Never: a person's lane whose only owner is the system.
  match neverP m w.acts depthInside (onlyTheSystemOwns laneA) with
  | some r => IO.println s!"never \"only the system owns the first person's lane\": broken within {r.history.length} acts from inside:\n{showHistory ys r.history}"
  | none => IO.println s!"never \"only the system owns the first person's lane\": holds within depth {depthInside}"
  let t4 ← IO.monoMsNow
  -- Can always: after her first sign-in, the first person can always own her lane again.
  let start := (step birth firstSignIn).forgetAnswers
  let insideActs := insideOf m w.acts
  match stuck m.step insideActs insideActs start (depthInside - 1) depthInside (firstPersonOwns laneA) with
  | some r => IO.println s!"can always \"the first person owns her lane\", after her first sign-in: broken; after this history from inside, no history from inside of {depthInside} acts or fewer gives it back:\n{showHistory ys r.history}"
  | none => IO.println s!"can always \"the first person owns her lane\", after her first sign-in: holds within depths {depthInside - 1} and {depthInside}"
  let t5 ← IO.monoMsNow
  IO.println s!"the two searches: {t4 - t3} ms and {t5 - t4} ms"
  return 0

/-- A history file held to the checks of `Softland.M0.Forms` said of each act
and of every state. -/
def check (path : String) (only : Option String) : IO UInt32 := do
  match parseHistory (← IO.FS.readFile path) World.full.yesTable with
  | .error e => IO.eprintln e; return 1
  | .ok h =>
    if h.start != "birth" then IO.eprintln "check: a history from birth"; return 1
    Softland.M0.Forms.onHistory h.acts only
    return 0

def usage : String :=
  "m0 birth | m0 forms [CHECK] | m0 check FILE [NAME] | m0 replay FILE | m0 sweep full|small DEPTH OUT [START-HISTORY] | m0 search full|small DEPTH DEPTH-FROM-INSIDE"

def main (args : List String) : IO UInt32 := do
  match args with
  | ["birth"] =>
    for a in setupActs do IO.println s!"birth-act {actText [] a}"
    for l in stateLines [] birth do IO.println s!"state {l}"
    return 0
  | ["replay", path] => replay path
  | ["sweep", wn, d, out] =>
    match worldOf wn, d.toNat? with
    | some w, some d => sweep w wn d out
    | _, _ => IO.eprintln usage; return 2
  | ["sweep", wn, d, out, hist] =>
    match worldOf wn, d.toNat? with
    | some w, some d =>
      match parseHistory (← IO.FS.readFile hist) w.yesTable with
      | .ok h => sweep w wn d out h.acts h.yeses
      | .error e => IO.eprintln e; return 1
    | _, _ => IO.eprintln usage; return 2
  | ["check", path] => check path none
  | ["check", path, n] => check path (some n)
  | ["forms"] => Softland.M0.Forms.all none; return 0
  | ["forms", n] => Softland.M0.Forms.all (some n); return 0
  | ["search", wn, d, di] =>
    match worldOf wn, d.toNat?, di.toNat? with
    | some w, some d, some di => search w wn d di
    | _, _, _ => IO.eprintln usage; return 2
  | _ => IO.eprintln usage; return 2

end Softland.M0.Main

def main (args : List String) : IO UInt32 := Softland.M0.Main.main args
