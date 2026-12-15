import Machine.Laws.A_Record

/-!
# Section A (the record, laws 1 to 4): proofs, fourth file

`aVerdictReadsOnlyThePersonsItNames` (law 3) is false on the frozen core
`d7a609cc`.

The witness: an act on a part, `.part 0`, sent by person 1 with key 7, that
starts one voice. A voice sits on the fixed path, but `placed` lets any start
that hangs pass where its source sits at the act's place; here the voice hangs
on an ownership of person 1 that sits at `.part 0` in the state. The voice's
payload asks for her key (`voiceSigned`: the state is the base and the content
starts an owner state), so `Backed` reads `signed`, which reads the base's keys
of person 1. For an act on a part the statement lets the two records differ in
every person's keys. With her key in one record the act is taken; without it,
refused as not backed.

The state is `State.sound`, but it is not reached by a run: a taken ownership
sits on the fixed path. A voice can hang only on an ownership
(`payloadOk`), so the hang path of `placed` lets a voice onto a part only from
an ownership that sits there.
-/

namespace Machine.Proofs.Laws.AR4
open Machine

/-- The owner state the voice is given under (law 53). -/
def os0 : OwnerState := { seats := [⟨1, 1, 1⟩], T := 1 }

/-- An ownership of person 1, sitting at `.part 0`, and an owner state. -/
def s0 : State :=
  { started := [
      { id := 1, kind := .ownership, holder := .person 1, payload := .body .none,
        place := .part 0 },
      { id := 2, kind := .ownerState, holder := .system, payload := .body (.owners os0),
        place := .fixed }] }

/-- What the voice agrees to: an act that starts an owner state. -/
def c0 : Content :=
  ⟨.fixed, [{ id := 9, kind := .ownerState, holder := .system, payload := .owners os0 }], []⟩

/-- Person 1, with key 7, on `.part 0`: one voice that hangs on her ownership. -/
def a0 : Act :=
  { id := .picked (.person 1) 0 0,
    sender := { who := .person 1, key := some 7 },
    place := .part 0,
    starts := [{ id := 5, kind := .voice, holder := .person 1, payload := .names c0 (some 2),
                 src := some 1, hangs := true }],
    standsOn := [1] }

def polWith : Policy := { ways := [0], keys := [(1, 7)] }
def polWithout : Policy := { ways := [0] }

theorem judge_with : judge Table.v3 [polWith] s0 a0 = .taken := by decide

theorem judge_without : judge Table.v3 [polWithout] s0 a0 = .refused .backed := by decide

theorem aVerdictReadsOnlyThePersonsItNames_false : ¬ Machine.Laws.aVerdictReadsOnlyThePersonsItNames := by
  intro h
  have hp : ∀ b : BaseRecord, b.length = 1 → policyFor b s0 a0 = b.getD 0 {} := by
    intro b hb
    unfold policyFor BaseRecord.at
    rw [hb]
    simp
  have e1 : policyFor [polWith] s0 a0 = polWith := hp _ rfl
  have e2 : policyFor [polWithout] s0 a0 = polWithout := hp _ rfl
  have hj := h [polWith] [polWithout] s0 a0
    (by
      rw [e1, e2]
      have : (if a0.place.isPart then [] else a0.persons) = [] := rfl
      rw [this]
      exact ⟨rfl, rfl, rfl, rfl, rfl, fun p hp => absurd hp (List.not_mem_nil)⟩)
    (by rw [e1, e2]; rfl)
    (by rw [e1, e2]; rfl)
  rw [judge_with, judge_without] at hj
  cases hj

end Machine.Proofs.Laws.AR4
