/-
Same-line swap table over the kinds of act of M1 (13 December 2026).

For each world: the states reachable from its start by heard acts up to depth
`depth` (`Check.statesOf`, breadth first, each state once by hash, a shortest
history each). At each state s, every unordered pair of distinct candidates
a, b on the same line is judged alone and after the other, and classified
(first match wins): Rivals, OneWay, RestsOn, Mixed, then, with the verdicts
the same in both orders, Dead (neither heard), Free or Order (the states after
a;b and after b;a differ).

States are compared layer by layer: each line as a multiset of entries
(act, heard); the other list fields (says, holders, below, motions, seers,
grants, answerers) as multisets; number, closed, point directly; `here`
as a multiset. Before the comparison the grant ids of the pair's layer are
renamed in the b;a state, n <-> n+1 (n = the line's length at s), in
grants' ids, in their `hangs` (Parent.grant) and in `answerers`: a grant's id
is the index on the line of the act that made it, so it moves with arrival
order alone. The strict comparison (lists compared as lists, ids as they are)
is run too, and where it differs and the faithful one does not, the field is
counted as an arrival-order artifact.

Run from proofs/: lake env lean --run sketch-2026-12-13/SwapTable.lean
-/
import Softland.M1.Pairs

open Std Softland.M1 Softland.M1.World Softland.M1.Check Softland.M1.Text

namespace SwapTable

def depth : Nat := 2

def nK : Nat := 21

def kIdx : K → Nat
  | .enter => 0 | .write => 1 | .write2 => 2 | .give => 3 | .lend => 4 | .endMay => 5
  | .letIn => 6 | .endHolding => 7 | .setNumber => 8 | .close => 9 | .leave => 10 | .make => 11
  | .rest => 12 | .stay => 13 | .ask => 14 | .askAbout => 15 | .reply => 16 | .replyCode => 17
  | .letAnswer => 18 | .bringUp => 19 | .extra => 20

def allK : List K := [.enter, .write, .write2, .give, .lend, .endMay, .letIn, .endHolding,
  .setNumber, .close, .leave, .make, .rest, .stay, .ask, .askAbout, .reply, .replyCode,
  .letAnswer, .bringUp, .extra]

def kName : Array String := #["enter","write","write2","give","lend","endMay","letIn",
  "endHolding","setNumber","close","leave","make","rest","stay","ask","askAbout","reply",
  "replyCode","letAnswer","bringUp","extra"]

def kAbbr : Array String := #["en","wr","w2","gi","le","em","li","eh","sn","cl","lv","mk",
  "re","st","as","aa","rp","rc","la","bu","ex"]

def kindOf : Act → Option K
  | .begin .. => none
  | .write _ _ ch _ => some (if ch.length ≥ 2 then .write2 else .write)
  | .give .. => some .give
  | .lend .. => some .lend
  | .endMay .. => some .endMay
  | .voice _ _ (.letIn _) _ => some .letIn
  | .voice _ _ (.endHolding _) _ => some .endHolding
  | .voice _ _ (.setNumber _) _ => some .setNumber
  | .close .. => some .close
  | .leave .. => some .leave
  | .enter _ => some .enter
  | .make .. => some .make
  | .restOn .. => some .rest
  | .stopResting .. => some .rest
  | .follow .. => some .rest
  | .stay .. => some .stay
  | .ask .. => some .ask
  | .askAbout .. => some .askAbout
  | .reply .. => some .reply
  | .replyCode .. => some .replyCode
  | .letAnswer .. => some .letAnswer
  | .bringUp .. => some .bringUp
  | .extra .. => some .extra

/-- Severity: 0 no pair, 1 Dead, 2 Free, 3 RestsOn, 4 Order, 5 Mixed, 6 OneWay, 7 Rivals. -/
def letter : Nat → Char
  | 0 => '.' | 1 => '-' | 2 => 'F' | 3 => 'S' | 4 => 'O' | 5 => 'M' | 6 => 'W' | _ => 'R'

def clsName : Nat → String
  | 0 => "none" | 1 => "Dead" | 2 => "Free" | 3 => "RestsOn" | 4 => "Order" | 5 => "Mixed"
  | 6 => "OneWay" | _ => "Rivals"

def msEq {α : Type} [BEq α] (u v : List α) : Bool :=
  u.length == v.length && u.all (fun x => u.count x == v.count x)

def swapId (n i : Nat) : Nat := if i == n then n + 1 else if i == n + 1 then n else i

def remapLS (n : Nat) (ls : LS) : LS :=
  { ls with
    grants := ls.grants.map (fun g => { g with
      id := swapId n g.id
      hangs := g.hangs.map (fun p => match p with
        | .grant k => .grant (swapId n k)
        | q => q) })
    answerers := ls.answerers.map (fun (p, k) => (p, swapId n k)) }

def diffLS (x y : LS) (strict : Bool) : List String :=
  let cmp := fun {α : Type} [BEq α] (name : String) (u v : List α) =>
    if (if strict then u == v else msEq u v) then ([] : List String) else [name]
  (if msEq x.line y.line then [] else ["line"]) ++
  cmp "says" x.says y.says ++ cmp "holders" x.holders y.holders ++
  cmp "below" x.below y.below ++ cmp "motions" x.motions y.motions ++
  cmp "seers" x.seers y.seers ++ cmp "grants" x.grants y.grants ++
  cmp "answerers" x.answerers y.answerers ++
  (if x.number == y.number then [] else ["number"]) ++
  (if x.closed == y.closed then [] else ["closed"]) ++
  (if x.point == y.point then [] else ["point"])

/-- The fields where x and y differ; `L`, `n`: the pair's layer and its line's
length before the pair (y's grant ids there are renamed unless strict). -/
def diffSt (x y : St) (L : Layer) (n : Nat) (strict : Bool) : List String :=
  let keys := dedup (x.layers.map (·.1) ++ y.layers.map (·.1))
  let fs := keys.flatMap (fun M =>
    let lx := x.get M
    let ly := if !strict && M == L then remapLS n (y.get M) else y.get M
    (diffLS lx ly strict).map (fun f => s!"{layerText M}.{f}"))
  let hereSame := if strict then x.here == y.here else msEq x.here y.here
  (if hereSame then [] else ["here"]) ++ fs

structure Res where
  sev : Nat
  va : Bool
  vb : Bool
  va' : Bool
  vb' : Bool
  fields : List String := []
  strictFields : List String := []

def classify (c : Code) (s : St) (a b : Act) (va vb : Bool) (sa sb : St) : Res :=
  let vb' := judge c sa b
  let va' := judge c sb a
  let r : Res := { sev := 0, va, vb, va', vb' }
  if va && vb && !va' && !vb' then { r with sev := 7 }
  else if va && vb && va' != vb' then { r with sev := 6 }
  else if (!vb && vb') || (!va && va') then { r with sev := 3 }
  else if va != va' || vb != vb' then { r with sev := 5 }
  else if !va && !vb then { r with sev := 1 }
  else
    let sab := step c sa b
    let sba := step c sb a
    let L := a.line
    let n := (s.get L).line.length
    let fs := diffSt sab sba L n false
    let sfs := diffSt sab sba L n true
    { r with sev := if fs.isEmpty then 2 else 4, fields := fs, strictFields := sfs }

structure Tab where
  cell : Array Nat := Array.replicate (21 * 21) 0
  wit : Array String := Array.replicate (21 * 21) ""
  counts : Array Nat := Array.replicate 8 0
  seen : Array Bool := Array.replicate 21 false
  states : Nat := 0
  pairs : Nat := 0
  artifacts : Nat := 0
  artFields : List (String × Nat) := []
  artWit : String := ""

def bump (l : List (String × Nat)) (k : String) : List (String × Nat) :=
  if l.any (·.1 == k) then l.map (fun (x, m) => if x == k then (x, m + 1) else (x, m)) else l ++ [(k, 1)]

def witText (w : World) (h : List Act) (a b : Act) (r : Res) : String :=
  let base := s!"{w.name} | after [{histText h}] | a = {actText a} ; b = {actText b} | alone: a {r.va}, b {r.vb} | b after a: {r.vb'} ; a after b: {r.va'}"
  if r.sev == 4 then base ++ s!" | differs: {r.fields}" else base

def runWorld (t0 : Tab) (w : World) : Tab := Id.run do
  let mut t := t0
  let c := w.code
  let levels := statesOf { w with depth := depth }
  for lvl in levels do
    for (s, h) in lvl do
      t := { t with states := t.states + 1 }
      let cs := (candidates w s).toArray
      let pre := cs.map (fun a => (judge c s a, step c s a))
      for a in cs do
        if let some k := kindOf a then t := { t with seen := t.seen.set! (kIdx k) true }
      for i in [0:cs.size] do
        for j in [i+1:cs.size] do
          let a0 := cs[i]!
          let b0 := cs[j]!
          if a0 != b0 && a0.line == b0.line then
            match kindOf a0, kindOf b0 with
            | some ka, some kb =>
              let (a, b, ia, ib, ra, rb) := if kIdx ka ≤ kIdx kb then (a0, b0, kIdx ka, kIdx kb, pre[i]!, pre[j]!)
                else (b0, a0, kIdx kb, kIdx ka, pre[j]!, pre[i]!)
              let r := classify c s a b ra.1 rb.1 ra.2 rb.2
              let idx := ia * 21 + ib
              t := { t with pairs := t.pairs + 1, counts := t.counts.modify r.sev (· + 1) }
              if r.sev > t.cell[idx]! then
                t := { t with cell := t.cell.set! idx r.sev, wit := t.wit.set! idx (witText w h a b r) }
              if r.sev == 2 && !r.strictFields.isEmpty then
                let mut af := t.artFields
                for f in r.strictFields do af := bump af f
                let aw := if t.artWit.isEmpty then s!"{witText w h a b r} | strict differs: {r.strictFields}" else t.artWit
                t := { t with artifacts := t.artifacts + 1, artFields := af, artWit := aw }
            | _, _ => pure ()
  return t

def get2 (t : Tab) (i j : Nat) : Nat := if i ≤ j then t.cell[i * 21 + j]! else t.cell[j * 21 + i]!

def pad (s : String) (n : Nat) : String := s.pushn ' ' (n - s.length)

def render (title : String) (t : Tab) (ms : Nat) : String := Id.run do
  let mut out := s!"=== {title} ===\n"
  out := out ++ s!"depth {depth}; states {t.states}; same-line pairs {t.pairs}; runtime {ms} ms\n"
  out := out ++ "(a) matrix (worst class; R Rivals, W OneWay, M Mixed, O Order, S RestsOn, F Free, - only Dead pairs, . no pair)\n"
  out := out ++ "    " ++ " ".intercalate kAbbr.toList ++ "\n"
  for i in [0:nK] do
    let cells := (List.range nK).map (fun j => (letter (get2 t i j)).toString)
    out := out ++ pad kAbbr[i]! 4 ++ "  ".intercalate cells ++ s!"     {kName[i]!}\n"
  out := out ++ "(b) totals of pairs:"
  for k in [1:8] do
    out := out ++ s!" {clsName k} {t.counts[k]!};"
  out := out ++ "\n"
  let noCand := (List.range nK).filter (fun i => !t.seen[i]!)
  out := out ++ s!"kinds with no candidate at any state: {noCand.map (kName[·]!)}\n"
  for (sev, nm) in [(7, "Rivals"), (6, "OneWay"), (4, "Order")] do
    out := out ++ s!"(c) {nm} cells:\n"
    for i in [0:nK] do
      for j in [i:nK] do
        if t.cell[i * 21 + j]! == sev then
          out := out ++ s!"  {kName[i]!} x {kName[j]!}: {t.wit[i * 21 + j]!}\n"
  out := out ++ s!"arrival-order artifacts (Free when compared faithfully, different when compared strictly): {t.artifacts} pairs; fields {t.artFields}\n"
  if !t.artWit.isEmpty then out := out ++ s!"  one: {t.artWit}\n"
  let holder := [6, 7, 8, 9, 10]
  let mut nonH : List String := []
  for i in [0:nK] do
    for j in [i:nK] do
      if t.cell[i * 21 + j]! == 7 && !(holder.contains i && holder.contains j) then
        nonH := nonH ++ [s!"{kName[i]!} x {kName[j]!}"]
  out := out ++ s!"Rivals only among holder acts (letIn endHolding setNumber close leave)? {nonH.isEmpty}; Rivals cells with a non-holder kind: {nonH}\n\n"
  return out

end SwapTable

open SwapTable in
def main : IO Unit := do
  let t0 ← IO.monoMsNow
  let g : World := { Softland.M1.World.ground with kinds := allK }
  let tg := runWorld {} g
  let t1 ← IO.monoMsNow
  IO.print (render "Table G: world ground with all 21 kinds" tg (t1 - t0))
  let mut ta : Tab := {}
  for w in Softland.M1.World.all ++ Softland.M1.World.more do
    let s0 ← IO.monoMsNow
    ta := runWorld ta w
    let s1 ← IO.monoMsNow
    IO.eprintln s!"{w.name}: {s1 - s0} ms, states so far {ta.states}, pairs so far {ta.pairs}"
  let t2 ← IO.monoMsNow
  IO.print (render "Table ALL: every world of World.all ++ World.more, own kinds" ta (t2 - t1))
