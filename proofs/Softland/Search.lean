import Std.Data.HashSet
import Softland.Machine

/-!
# A bounded search over any computable machine

Breadth first, from a state, by acts that a function gives for each state
(a fixed list is the function that ignores the state). Each state is
visited once, so the history kept with it is a shortest one. Nothing here
is a proof: a search that finds nothing within its depth says only that.

Three asks, each generic over the machine:

* `layers`: every state reachable within a depth, with a shortest history,
  layer by layer;
* `shortestTo`: for "never P", the shortest history to a state where `P`
  holds, or none within the depth;
* `stuck`: for "can always P", a state reached by acts of one set from
  which no state with `P` is reached within a depth by acts of another set,
  with its history.
-/

namespace Softland.Search

open Std

variable {σ α : Type} [BEq σ] [Hashable σ]

/-- A state and a shortest history that reaches it, oldest act first. -/
structure Reached (σ α : Type) where
  state : σ
  history : List α

/-- Every state reachable from `start` within `depth` acts, layer by layer:
layer `d` holds the states first reached after `d` acts. -/
def layers (step : σ → α → σ) (acts : σ → List α) (start : σ) (depth : Nat) :
    Array (Array (Reached σ α)) := Id.run do
  let mut seen : HashSet σ := HashSet.emptyWithCapacity 1024 |>.insert start
  let mut out : Array (Array (Reached σ α)) := #[#[⟨start, []⟩]]
  let mut frontier : Array (σ × List α) := #[(start, [])]
  for _ in [0:depth] do
    let mut next : Array (σ × List α) := #[]
    for (s, h) in frontier do
      for a in acts s do
        let t := step s a
        if !seen.contains t then
          seen := seen.insert t
          next := next.push (t, a :: h)
    out := out.push (next.map fun (t, h) => ⟨t, h.reverse⟩)
    frontier := next
    if next.isEmpty then break
  return out

/-- The first state, in the order of breadth, where `P` holds, with a
shortest history; none within `depth`. -/
def shortestTo (step : σ → α → σ) (acts : σ → List α) (start : σ) (depth : Nat)
    (P : σ → Bool) : Option (Reached σ α) := Id.run do
  if P start then return some ⟨start, []⟩
  let mut seen : HashSet σ := HashSet.emptyWithCapacity 1024 |>.insert start
  let mut frontier : Array (σ × List α) := #[(start, [])]
  for _ in [0:depth] do
    let mut next : Array (σ × List α) := #[]
    for (s, h) in frontier do
      for a in acts s do
        let t := step s a
        if !seen.contains t then
          if P t then return some ⟨t, (a :: h).reverse⟩
          seen := seen.insert t
          next := next.push (t, a :: h)
    frontier := next
    if next.isEmpty then break
  return none

/-- A state reached from `start` by acts of `actsA` within `depthA`, from which
no state with `P` is reached by acts of `actsB` within `depthB`; none when
every such state can reach `P`. -/
def stuck (step : σ → α → σ) (actsA actsB : σ → List α) (start : σ) (depthA depthB : Nat)
    (P : σ → Bool) : Option (Reached σ α) := Id.run do
  for layer in layers step actsA start depthA do
    for r in layer do
      if (shortestTo step actsB r.state depthB P).isNone then return some r
  return none

/-! ## On a machine -/

variable (m : Machine σ α) [DecidablePred m.inside]

/-- The acts of a list that can be sent from inside. -/
def insideOf (acts : σ → List α) : σ → List α := fun s => (acts s).filter (fun a => decide (m.inside a))

/-- "Never P", searched: a shortest history from inside, from birth, to a
state where `P` holds; none within the depth. -/
def neverP (acts : σ → List α) (depth : Nat) (P : σ → Bool) : Option (Reached σ α) :=
  shortestTo m.step (insideOf m acts) m.birth depth P

/-- "Can always P", searched: a state reached from birth by `actsA` within
`depthA` from which no history from inside within `depthB` reaches `P`. -/
def canAlwaysP (actsA acts : σ → List α) (depthA depthB : Nat) (P : σ → Bool) :
    Option (Reached σ α) :=
  stuck m.step actsA (insideOf m acts) m.birth depthA depthB P

end Softland.Search
