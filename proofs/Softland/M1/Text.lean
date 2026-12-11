import Softland.M1.Basic

/-!
# M1 in words: acts and states as lines a person can read
-/

namespace Softland.M1.Text

open Softland.M1

def partyText (p : Party) : String :=
  match p.kind with
  | .person => s!"p{p.n}"
  | .agent => s!"agent{p.n}"
  | .run => s!"run{p.n}"
  | .software => s!"software{p.n}"
  | .deployer => s!"deployer{p.n}"

def layerText : Layer → String
  | .ground => "G"
  | .code => "K"
  | .own p => s!"own({partyText p})"
  | .made n => s!"made{n}"

def thingText : Thing → String
  | .bound => "bound"
  | .plain n => s!"x{n}"

def sText : S → String
  | .silent => "silent"
  | .value v => toString v
  | .retract => "nothing-here"

def dText : D → String
  | .see => "see"
  | .change => "change"
  | .give => "give"

def overText : Option Thing → String
  | some x => thingText x
  | none => "every thing"

def vcText : Vc → String
  | .endHolding p => s!"end {partyText p}'s holding"
  | .letIn p => s!"let {partyText p} in"
  | .setNumber n => s!"set the number to {n}"

def rkText : RK → String
  | .there l x => s!"there ({layerText l} {thingText x})"
  | .makeHere l => s!"make here ({layerText l})"
  | .needsCode => "needs code"

def chText (ch : List (Thing × S)) : String :=
  ", ".intercalate (ch.map fun (x, v) => match v with
    | .silent => s!"un-say {thingText x}"
    | .retract => s!"retire {thingText x}"
    | .value n => s!"{thingText x}={n}")

/-- An act in words; an id other than 0 is shown as `#n`. -/
partial def actText (a : Act) : String :=
  let base : String := match a with
  | .begin w f b0 => s!"{partyText w} begins G with {partyText f} holding it, bound {b0}"
  | .write w L ch _ => s!"{partyText w} writes {layerText L}: {chText ch}"
  | .give w L q dd o _ => s!"{partyText w} gives {partyText q} {dText dd} {overText o} of {layerText L}"
  | .lend w L q dd o _ => s!"{partyText w} lends {partyText q} {dText dd} {overText o} of {layerText L}"
  | .endMay w L q dd o src _ =>
    s!"{partyText w} ends {partyText q}'s {dText dd} {overText o} of {layerText L} (from {partyText src})"
  | .voice w L v _ => s!"{partyText w} on {layerText L}: {vcText v}"
  | .close w L _ => s!"{partyText w} on {layerText L}: close"
  | .leave w L _ => s!"{partyText w} leaves {layerText L}"
  | .enter w => s!"{partyText w} enters"
  | .make w L _ => s!"{partyText w} makes {layerText L}"
  | .restOn w L B _ => s!"{partyText w} rests {layerText L} on {layerText B}"
  | .stopResting w L B _ => s!"{partyText w} stops {layerText L} resting on {layerText B}"
  | .stay w L B b _ => s!"{partyText w} makes {layerText L} stay on {layerText B} after [{actText b}]"
  | .follow w L B _ => s!"{partyText w} makes {layerText L} follow {layerText B}"
  | .ask w L _ => s!"{partyText w} asks {layerText L}"
  | .askAbout w L b _ => s!"{partyText w} asks {layerText L} about [{actText b}]"
  | .reply w L q k _ => s!"{partyText w} replies on {layerText L} to [{actText q}]: {rkText k}"
  | .replyCode w L q b _ => s!"{partyText w} replies on {layerText L} to [{actText q}]: needs code, naming [{actText b}]"
  | .letAnswer w L g _ => s!"{partyText w} lets {partyText g} answer for {layerText L}"
  | .bringUp w L b _ => s!"{partyText w} brings {layerText L} up to G after [{actText b}]"
  | .extra w L _ => s!"{partyText w} sends the new kind of act on {layerText L}"
  if a.ident == 0 then base else s!"{base} #{a.ident}"

def histText (h : List Act) : String :=
  if h.isEmpty then "(the first start)" else " ; ".intercalate (h.map actText)

/-- A history with each act's verdict. -/
def runText (c : Code) (s0 : St) (h : List Act) : String := Id.run do
  let mut s := s0
  let mut out : List String := []
  for a in h do
    let v := judge c s a
    out := out ++ [s!"{actText a} [{if v then "heard" else "refused"}]"]
    s := step c s a
  return if out.isEmpty then "(the first start)" else " ; ".intercalate out

def grantText (g : Grant) : String :=
  s!"{partyText g.to} {dText g.deed} {overText g.over} {if g.lent then "lent" else "given"} by {partyText g.src}"

def lsText (L : Layer) (ls : LS) : String :=
  let parts : List String :=
    [s!"{layerText L}: line {ls.line.length}"] ++
    (if ls.holders.isEmpty then [] else [s!"holders {ls.holders.map partyText}"]) ++
    (if ls.number == 2 then [] else [s!"number {ls.number}"]) ++
    (if ls.says.isEmpty then [] else [s!"says {ls.says.map fun (x, v) => s!"{thingText x}={sText v}"}"]) ++
    (if ls.below.isEmpty then [] else [s!"rests on {ls.below.map fun (B, o) => match o with
      | none => layerText B
      | some n => s!"{layerText B}@{n}"}"]) ++
    (if ls.closed then ["closed"] else []) ++
    (if ls.point == 1 then [] else [s!"point {ls.point}"]) ++
    (if ls.grants.isEmpty then [] else [s!"mays {ls.grants.map grantText}"]) ++
    (if ls.motions.isEmpty then [] else [s!"open voices {ls.motions.length}"])
  ", ".intercalate parts

def stText (s : St) : String :=
  s!"here {s.here.map partyText} | " ++ " | ".intercalate (s.layers.map fun (L, ls) => lsText L ls)

end Softland.M1.Text
