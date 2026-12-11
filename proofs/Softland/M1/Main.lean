import Softland.M1.Check
import Softland.M1.Pairs

/-!
# The program `m1`

    m1 walks              the ten walks, step by step
    m1 check NAME         the check of one sentence, in every world
    m1 world WORLD        every check in one world
    m1 pairs WORLD        the sentences over pairs of histories, in one world
    m1 all                every check in every world, and the pairs and witnesses

A break is printed with its whole history from the first start (the world's
`pre`, then the acts the search found), each act with its verdict.
-/

namespace Softland.M1.Main

open Softland.M1 Softland.M1.World Softland.M1.Check Softland.M1.Text

def showResult (w : World) (r : Result) : String :=
  match r.broken with
  | some (h, m) =>
    s!"{r.name} [{r.world}]: BROKEN after {w.pre.length} + {h.length} acts: {runText w.code birth (w.pre ++ h)} || {m}"
  | none =>
    if r.met == 0 then s!"{r.name} [{r.world}]: EMPTY to depth {r.depth}: premise never met ({r.checked} checked)"
    else s!"{r.name} [{r.world}]: stands to depth {r.depth}: {r.checked} checked, premise met {r.met}"

def runWorlds (ws : List World) (only : String → Bool) : IO Unit := do
  for w in ws do
    let t0 ← IO.monoMsNow
    let n := (statesOf w).foldl (fun n l => n + l.size) 0
    IO.println s!"## world {w.name}: {n} states within depth {w.depth}"
    let rs ← runWorld w only
    for r in rs do
      IO.println (showResult w r)
    let t1 ← IO.monoMsNow
    IO.println s!"   ({t1 - t0} ms)"

def walks : IO Unit := do
  for (n, steps) in Walks.walkChecks do
    let ok := steps.all (·.2)
    IO.println s!"{n}: {if ok then "runs" else "FAILS"}"
    for (d, b) in steps do
      IO.println s!"  [{if b then "ok" else "FAILS"}] {d}"

def main (args : List String) : IO UInt32 := do
  match args with
  | ["walks"] => walks; return 0
  | ["check", name] =>
    runWorlds World.all (· == name)
    Pairs.runPairs (· == name)
    return 0
  | ["world", wn] =>
    match (World.all ++ World.more).find? (·.name == wn) with
    | some w => runWorlds [w] (fun _ => true); return 0
    | none => IO.eprintln s!"no world {wn}"; return 1
  | ["pairs", wn] =>
    match (World.all ++ World.more).find? (·.name == wn) with
    | some w => Pairs.runPairs (fun _ => true) [w]; return 0
    | none => IO.eprintln s!"no world {wn}"; return 1
  | ["all"] =>
    walks
    runWorlds World.all (fun _ => true)
    Pairs.runPairs (fun _ => true)
    return 0
  | _ =>
    IO.eprintln "usage: m1 walks | m1 check NAME | m1 world WORLD | m1 pairs WORLD | m1 all"
    return 1

end Softland.M1.Main

def main (args : List String) : IO UInt32 := Softland.M1.Main.main args
