import Machine.Laws.F_Identity
import Machine.LawsPairs.F_Identity
import Machine.Proofs.Laws.F_Identity_Proofs2

/-!
# F. Identity (`Machine/Laws/F_Identity.lean`; laws 30 to 33, 56, 58, 60)

Proofs against the frozen core d7a609cc. Four statements are false on the
core and are proved false here (the histories are the breaker's and the
mender's, run by `decide +kernel`):

* `everyActOnTheFixedPathIsSigned_false`: `:system` closes a lane unsigned.
* `anActOnHerKeysIsSigned_false`: `Backed` lets off a keyless owner.
* `everyKindSitsWhereTheTableSays_false`: a hand lent to one's own agent.
* `noRightReachesThePolicyOrAPersonsRecord_false`: the same lend, as a ground.
* `theBasesRecordIsItsLinesPolicy_false` and `anActOnAPartOrThePolicyIsUnsigned_false`: a state with an item out of its place (the statements take any `State`).

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.FIdentity
open Machine Machine.Pairs Machine.LawsPairs

/-! ### Law 32: `:system` closes a lane unsigned -/

def hS : List Act :=
  [voice 811 1 101 (cl []) (some 100) (some 11), voice 812 2 102 (cl []) (some 100) (some 12)]
def aS : Act := { cl [811, 812] with sender := {who := .system}, id := own {who := .system} 350 }
def LS := run .v3 b0 lane3s hS

theorem everyActOnTheFixedPathIsSigned_false :
    ¬ Machine.Laws.everyActOnTheFixedPathIsSigned := fun h => by
  obtain ⟨p, k, hp, -⟩ := h b0 LS.state aS (by decide +kernel) (by decide +kernel)
    (Or.inl (by decide +kernel))
  have hw : aS.sender.who = .system := rfl
  rw [hw] at hp
  cases hp

/-! ### Law 32: her keys -/

def dropA : Act := { endOf 701 (me 1 7 (some 11)) (.person 1) [91] with id := own (me 1) 701 }
def h2 : List Act :=
  [dropA, voice 684 2 102 (revokeB []) (some 100) (some 12),
   voice 683 3 103 (revokeB []) (some 100) (some 13)]
def L2 := runBase .v3 aBase3 h2
def a2 : Act := (revokeB [684, 683]).atBasePoint L2.2.length

theorem anActOnHerKeysIsSigned_false : ¬ Machine.Laws.anActOnHerKeysIsSigned := fun h => by
  obtain ⟨p, k, _, hk, _⟩ := h L2.2 L2.1.state a2 (by decide +kernel) (by decide +kernel)
    (Or.inr (by decide +kernel))
  have hn : a2.sender.key = none := by decide +kernel
  rw [hn] at hk
  cases hk

/-! ### Laws 22, 24, 34, 56, 28: a hand lent to one's own agent -/

def lendHand : Act :=
  { id := own (me 4) 671, sender := me 4, place := .policy,
    starts := [{ id := 671, kind := .lent, holder := .agent 9, payload := .body (.piece .globalRule),
                 src := some 660, hangs := true }],
    standsOn := [660] }
def h3 : List Act := passBase (handTo 660 (.person 4) .globalRule) ++ [agentIsHers 670 4 9]
def L3 := runBase .v3 aBase3 h3
def a3 : Act := lendHand.atBasePoint L3.2.length

theorem everyKindSitsWhereTheTableSays_false :
    ¬ Machine.Laws.everyKindSitsWhereTheTableSays := fun h => by
  have hj : judge .v3 L3.2 L3.1.state a3 = .taken := by decide +kernel
  obtain ⟨n, hn⟩ := (h L3.2 L3.1.state a3 hj (a3.starts.head (by decide +kernel))
      (List.head_mem _)).1 (Or.inl (by decide +kernel))
  have hp : a3.place = .policy := by decide +kernel
  rw [hp] at hn
  cases hn

def L4 := runBase .v3 aBase3 (h3 ++ [lendHand])
def a4 : Act := (setRule 672 (Pairs.agent 9) [671]).atBasePoint L4.2.length

theorem noRightReachesThePolicyOrAPersonsRecord_false :
    ¬ Machine.Laws.noRightReachesThePolicyOrAPersonsRecord := fun h =>
  absurd (h.2 L4.2 L4.1.state a4 (Or.inl (by decide +kernel)) (by decide +kernel))
    (by decide +kernel)

/-! ### Law 7 against the first part of `theBasesRecordIsItsLinesPolicy`

A state need not hold its items where their kinds sit (the statement takes any
`State`). Where a key sits in a part, its holder ends it by an act in that
part, which is taken, adds no point to the record (law 7: only an act in the
policy or a person's record does), and the policy of the state is no longer
the newest point. -/

def sW : State :=
  { aBase3 with started := aBase3.started.map (fun it =>
      if it.id == 91 then { it with place := .part 0 } else it) }
def endW : Act := { endOf 701 (me 1 7 (some 11)) (.part 0) [91] with id := own (me 1) 701 }

theorem theBasesRecordIsItsLinesPolicy_false :
    ¬ Machine.Laws.theBasesRecordIsItsLinesPolicy := fun h =>
  absurd (h.1 sW [endW]) (by decide +kernel)

/-! ### Law 32 against `anActOnAPartOrThePolicyIsUnsigned`

The same: an ownership that sits in a part lets a voice be started in that part,
where `Backed` asks the voice's signature (`voiceSigned`) though the place is
not the fixed path. Unsigned it is refused, signed it is taken. -/

def sV : State :=
  { aBase3 with started := aBase3.started.map (fun it =>
      if it.id == 101 then { it with place := .part 0 } else it) }
def vV : Act :=
  { voice 681 1 101 (raiseT 110 []) (some 100) none with place := .part 0 }

theorem anActOnAPartOrThePolicyIsUnsigned_false :
    ¬ Machine.Laws.anActOnAPartOrThePolicyIsUnsigned := fun h => by
  have hp : ¬ (vV.place = .fixed ∧ (signaturesOn Table.v3 sV = true ∨
      (unmade sV.started = true ∧ ∃ os ∈ statesOf vV, os.signatures = true))) := by
    intro hh
    have : vV.place ≠ .fixed := by decide +kernel
    exact this hh.1
  have := h [policyOf sV] sV vV (some 11) hp (by decide +kernel)
  revert this
  decide +kernel

end Machine.Proofs.FIdentity
