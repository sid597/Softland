import Conform.Ask
import Conform.Pairs
import Conform.Edition2H
import Conform.FalseH
import Conform.Edition3H
import Conform.Edition4H

/-!
# The program `machine`

    machine ask      cases on standard input, answers on standard output
    machine table    the entries and fields of `Table.v3`, as text
    machine pairs    the histories of `Pairs.lean` stated for `Table.v3`, as cases

`ask` reads nothing but its standard input: the text of the cases. `table` and
`pairs` read no input at all; they write out what the machine holds. The
harness under `proofs/compare/` reads only what these print.
-/

namespace Conform.Main

open Machine Conform

def starterText : Starter → String
  | .write => "write" | .give => "give" | .lend => "lend" | .upload => "upload"
  | .oneOwner => "oneowner" | .ownerAct => "owneract" | .winning => "winning"
  | .winningOrWrite => "winningorwrite" | .winningOrHanded => "winningorhanded"
  | .herself => "herself" | .door => "door" | .nobody => "nobody" | .making => "making"
  | .ownKey => "ownkey" | .ownRecord => "ownrecord" | .mayEnd => "mayend"

def enderText : Ender → String
  | .holder => "holder" | .giverByName => "giverbyname" | .giverById => "giverbyid"
  | .lenderAbove => "lenderabove" | .oneOwner => "oneowner" | .winning => "winning"
  | .ownerAct => "owneract" | .handed => "handed" | .recordOwner => "recordowner"

def lastsText : Lasts → String
  | .once => "once" | .whileSource => "whilesource" | .untilReplaced => "untilreplaced"
  | .mark => "mark"

def namingText : Naming → String
  | .must => "must" | .may => "may" | .never => "never" | .mustUnlessEmpty => "mustunlessempty"

def sitsText : Sits → String
  | .fixed => "fixed" | .part => "part" | .anywhere => "anywhere" | .policy => "policy"
  | .person => "person"

def lvlText : Lvl → String
  | .is n => toString n
  -- (D4, edition 4) `Lvl.named` is gone (law 20)

def powerText : Power → String
  | .one => "one"
  | .T => "T"

def tableLines (t : Table := Table.v3) : List String :=
  kindNames.map (fun (k, n) =>
    let e := t.entry k
    s!"entry {n} startedby={starterText e.startedBy} sits={sitsText e.sits} " ++
      s!"level={lvlText e.level} lasts={lastsText e.lasts} naming={namingText e.naming} " ++
      "endedby=" ++ (if e.endedBy.isEmpty then "-" else ",".intercalate (e.endedBy.map enderText)) ++
      s!" endlevel={e.endLevel} baseonly={bit e.baseOnly} " ++
      s!"row={bit (t.kinds.any (·.1 == k))}") ++
  [s!"code maxact={t.code.maxAct} perperson={bit t.code.perPerson} eachstart={bit t.code.eachStart} " ++
     s!"refuseempty={bit t.code.refuseEmpty} rulesbysee={bit t.code.rulesBySee} " ++
     s!"globalbyact={bit t.code.globalByAct} maxcauses={t.code.maxCauses} " ++
     -- (D2, edition 4) law 54
     s!"baselane={t.code.baseLane}",
   s!"field stale={staleText t.stale} tactsonstate={bit t.tActsOnState} " ++
     s!"signinatjudging={bit t.signInAtJudging} baseatownposition={bit t.baseAtOwnPosition} " ++
     s!"anyvoiceanswers={bit t.anyVoiceAnswers} holdofroot={bit t.holdOfRoot} " ++
     s!"maxchain={optText t.maxChain} countheld={bit t.countHeld} " ++
     s!"blindatownstamp={bit t.blindAtOwnStamp} idsonce={bit t.idsOnce} causes={bit t.causes} " ++
     s!"staleisarule={bit t.staleIsARule} closedtakessilence={bit t.closedTakesSilence} " ++
     s!"lanesaremade={bit t.lanesAreMade} signfixed={bit t.signFixed} " ++
     s!"voicekeepsstate={bit t.voiceKeepsState} voicedieswithstate={bit t.voiceDiesWithState} " ++
     s!"ownergive={powerText t.ownerGive} noselfgive={bit t.noSelfGive} " ++
     s!"firstkeyever={bit t.firstKeyEver} anyfixedactanswers={bit t.anyFixedActAnswers} " ++
     s!"tincode={bit t.tInCode} pointsonchange={bit t.pointsOnChange} " ++
     s!"stopsbysetting={bit t.stopsBySetting} challengesownership={bit t.challengesOwnership} " ++
     s!"hiddenismissing={bit t.hiddenIsMissing} closedtakestimeron={bit t.closedTakesTimerOn}"]

/-! ## The fifth pass's table beside the third's

The harness compares the builds under `Table.v3`: the builds and the cases write
an item's id as the act chose it, and the id that `Table.v5` makes from the
act's id and index is the door's (brief A, the store track's), not B to F's.
`.v5` is not a restriction of `.v3` (`Table.v5`'s comment), so the cases where
the two tables give the machine different verdicts are counted here, on their
own, and never as differences of a build. -/

/-- An id the case wrote as a number, carried to the id the gate makes for it
under `.v5`; the first act that started it wins, as `.v3` keeps the first. -/
def carry (m : List (Id × Id)) (i : Id) : Id := ((m.find? (·.1 == i)).map (·.2)).getD i

def carryPayload (m : List (Id × Id)) : Payload → Payload
  | .names c u =>
    .names { c with ends := c.ends.map (carry m),
                    starts := c.starts.map (fun st =>
                      { st with id := carry m st.id, src := st.src.map (carry m),
                                replaces := st.replaces.map (carry m) }) } (u.map (carry m))
  | p => p

/-- A history's acts as `.v5` reads them: each later id that names an item an
earlier act started names it by the id `.v5` made for it (the act's own ids
first, for its own items). -/
def toV5 (h : List Act) : List Act :=
  (h.foldl (fun (acc : List (Id × Id) × List Act) a =>
    let own := ((List.range a.starts.length).zip a.starts).map (fun (i, st) => (st.id, (⟨a.id, i⟩ : Id)))
    let m := acc.1
    let a' := { a with ends := a.ends.map (carry m), standsOn := a.standsOn.map (carry m),
                       starts := a.starts.map (fun st =>
                         { st with src := st.src.map (carry (own ++ m)),
                                   replaces := st.replaces.map (carry (own ++ m)),
                                   payload := carryPayload (own ++ m) st.payload }) }
    (m ++ own, acc.2 ++ [a'])) ([], [])).2

/-- Where `.v5` and `.v3` give the machine different verdicts on a case: a
history (`q run run`) is run whole under each; any other case's acts are judged
one by one on its state, as the builds' sentences ask them. -/
def v5Differs (c : Case) : Option String :=
  let h := c.acts.map (·.2)
  let (v3, v5) :=
    if c.questions.any (fun q => q.2 == ["run"]) then
      ((Machine.run .v3 c.base c.state h).verdicts,
       (Machine.run .v5 c.base c.state (toV5 h)).verdicts)
    else (h.map (judge .v3 c.base c.state), h.map (judge .v5 c.base c.state))
  if v3 == v5 then none
  else some (",".intercalate (v3.map verdictText) ++ " " ++ ",".intercalate (v5.map verdictText))

/-- Every case on standard input, answered as soon as its `end` is read. With
`MACHINE_V5=<file>`, one line for each case where `.v5` and `.v3` differ is
appended there. -/
def askAll (t : Table := Table.v3) : IO UInt32 := do
  let _ : AskTable := ⟨t⟩
  let stdin ← IO.getStdin
  let stdout ← IO.getStdout
  let v5log ← match (← IO.getEnv "MACHINE_V5") with
    | some p => pure (some (← IO.FS.Handle.mk p .append))
    | none => pure none
  let mut cur : Option (String × Array String) := none
  let mut n := 0
  repeat
    let raw ← stdin.getLine
    if raw.isEmpty then break
    let l := raw.trimAscii.toString
    match words l, cur with
    | ["case", name], _ => cur := some (name, #[])
    | ["end"], some (name, ls) =>
      let out := match parseCase name ls.toList with
        | .ok c => answerCase c
        | .error e => [s!"case {name}", s!"error {e}", "end"]
      if let some hd := v5log then
        if let .ok c := parseCase name ls.toList then
          if let some d := v5Differs c then
            hd.putStrLn s!"v5 {name} {d}"
            hd.flush
      stdout.putStr ("\n".intercalate out ++ "\n")
      n := n + 1
      cur := none
    | _, some (name, ls) =>
      if !(l.isEmpty || l.startsWith "#") then cur := some (name, ls.push l)
    | _, none => pure ()
  stdout.flush
  return 0

/-- The histories, each written as a case and read back: a history whose text
does not read back as itself is an error, and nothing is printed. -/
def pairs : IO UInt32 := do
  let mut out : Array String := #[]
  -- run 3's histories, then edition 2's guards (`g-`) and run 3's `_false`
  -- theorems (`f-`), each without a history already listed
  let guards := Edition2H.histories.foldl (fun acc x =>
    if (PairsV3.distinct ++ acc).any (fun y => y.2 == x.2) then acc else acc ++ [x]) []
  let falses := FalseH.histories.foldl (fun acc x =>
    if (PairsV3.distinct ++ guards ++ acc).any (fun y => y.2 == x.2) then acc else acc ++ [x]) []
  -- edition 3's guards (`e3-`, Edition3Pairs.lean; `e3v5-` for those stated
  -- under `Table.v5`), each without a history already listed
  let e3 := (Edition3H.histories ++ Edition3H.v5Histories).foldl (fun acc x =>
    if (PairsV3.distinct ++ guards ++ falses ++ acc).any (fun y => y.2 == x.2) then acc
    else acc ++ [x]) []
  -- run 5: edition 4's guards (`e4-`, `e4v5-`; `e4b-` on the base's own
  -- line, which `q run` runs as `runBase` does), each without a history
  -- already listed
  let e4 := (Edition4H.histories ++ Edition4H.v5Histories ++ Edition4H.baseHistories).foldl
    (fun acc x =>
      if (PairsV3.distinct ++ guards ++ falses ++ e3 ++ acc).any (fun y => y.2 == x.2) then acc
      else acc ++ [x]) []
  IO.eprintln (s!"edition 4: {e4.length} ({Edition4H.histories.length} on .v3, " ++
    s!"{Edition4H.v5Histories.length} on .v5, {Edition4H.baseHistories.length} on the base's line)")
  -- where `.v5` and `.v3` differ on a history, counted on its own
  let all := PairsV3.distinct ++ guards ++ falses ++ e3 ++ e4
  let v5 := all.filter (fun (_, base, s, h) =>
    (Machine.run .v3 base s h).verdicts != (Machine.run .v5 base s (toV5 h)).verdicts)
  for (name, _, _, _) in v5 do IO.eprintln s!"v5 differs: {name}"
  for (name, base, s, h) in all do
    let ls := historyText s!"pairs/{name}" base s h
    let body := (ls.drop 1).dropLast
    match parseCase name body with
    | .ok c =>
      if !(c.state == s && c.base == base && c.acts.map (·.2) == h) then
        IO.eprintln s!"pairs/{name}: the text does not read back as the history"
        return 1
    | .error e =>
      IO.eprintln s!"pairs/{name}: {e}"
      return 1
    out := out ++ ls.toArray
  IO.println ("\n".intercalate out.toList)
  IO.eprintln (s!"{PairsV3.distinct.length} histories of Pairs.lean on Table.v3 " ++
    s!"({PairsV3.histories.length} named, the repeats left out); guards: {guards.length} " ++
    s!"of Edition2Pairs.lean ({Edition2H.histories.length} named); _false: {falses.length} " ++
    s!"({FalseH.histories.length} named); edition 3: {e3.length} " ++
    s!"({Edition3H.histories.length} named on .v3, {Edition3H.v5Histories.length} on .v5); " ++
    s!"each read back as itself; .v5 and .v3 differ on {v5.length} of {all.length}")
  return 0

def usage : String := "machine ask [v5] | machine table [v5] | machine pairs"

end Conform.Main

def main (args : List String) : IO UInt32 := do
  match args with
  | ["ask"] => Conform.Main.askAll
  -- run 5, change 7: sentences 3 to 7 ask the machine under `Table.v5`
  | ["ask", "v5"] => Conform.Main.askAll Machine.Table.v5
  | ["table"] =>
    for l in Conform.Main.tableLines do IO.println l
    return 0
  | ["table", "v5"] =>
    for l in Conform.Main.tableLines Machine.Table.v5 do IO.println l
    return 0
  | ["pairs"] => Conform.Main.pairs
  | _ => IO.eprintln Conform.Main.usage; return 2
