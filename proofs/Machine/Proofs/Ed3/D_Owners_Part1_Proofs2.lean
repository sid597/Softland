import Machine.Contract
import Machine.Laws.D_Owners
import Machine.LawsPairs.T_NonEscalation
import Machine.Proofs.Ed3.Reached_Proofs

/-!
# D. Owners, part 1 (laws 16, 17, 18, 53): the proofs (run 4, stage 3, step 4, tier 2)

Of the frozen core `af839ec6`. Proved: `herVoiceIsTakenBack`, through the
contract (`judge_taken_iff`, `refusedLive_eq_false_iff`, `Backed_iff`,
`refuser_none_iff`, and `everyItemHasItsShape_v5` of `Reached_Proofs`).
Proved false: `anActThatTakesTPassesInOneWay` (`Close.anActThatTakesTPassesInOneWay_false`),
at a reached lane, evaluated in the kernel. Not closed:
`aWellMadeStateStaysWellMade`. No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.D_Owners_Part12

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed3.Reached

theorem find_mem' {l : List Item} {e : Id} {it : Item} (h : find l e = some it) : it ∈ l :=
  List.mem_of_find?_eq_some h

/-- The line the next act arrives at is reached. -/
theorem reached_of_next {t : Table} {b : BaseRecord} {l : Line} {a : Act}
    (h : nextActAt t b l a) : Reached t l.state := by
  rcases h with ⟨h, -⟩ | ⟨h, -⟩
  · exact ⟨b, l, .inl h, rfl⟩
  · exact ⟨b, l, .inr h, rfl⟩

/-- An act that starts nothing is read by the gate as sent. -/
theorem idsOf_of_starts_nil (t : Table) (a : Act) (h : a.starts = []) : t.idsOf a = a := by
  unfold Table.idsOf
  split
  · cases a
    simp only at h
    subst h
    rfl
  · rfl

theorem not_unmade_of_ownerState {started : List Item} {x : Id} {os : OwnerState}
    (h : ownerState started = some (x, os)) : unmade started = false := by
  unfold ownerState at h
  cases hl : (started.filter (fun it => it.kind == .ownerState)).getLast? with
  | none => simp [hl] at h
  | some it =>
    have hm := List.mem_of_getLast? hl
    simp only [List.mem_filter, beq_iff_eq] at hm
    simp only [unmade, Bool.not_eq_false', List.any_eq_true, Bool.or_eq_true, beq_iff_eq]
    exact ⟨it, hm.1, .inr hm.2⟩

/-- `policyFor` reads the judging point of `Table.v3`; the two tables agree on it. -/
theorem judgingPoint_v5_v3 (s : State) (a : Act) :
    judgingPoint Table.v5 s a = judgingPoint Table.v3 s a := by
  have e1 : Table.v5.blindAtOwnStamp = false := rfl
  have e2 : Table.v3.blindAtOwnStamp = false := rfl
  simp only [judgingPoint, e1, e2, Bool.false_and, Bool.false_eq_true, ↓reduceIte]

/-! ## Law 53: her voice is taken back (contract: yes) -/

theorem herVoiceIsTakenBack : Machine.Laws.herVoiceIsTakenBack := by
  intro b l p v a x os hn hos htb hfv hvk hvpl hvh hst hsw hapl hac has hae haso hway hsig
  have hid : Table.v5.idsOf a = a := idsOf_of_starts_nil _ _ has
  have hvmem := find_mem' hfv
  have hsh := everyItemHasItsShape_v5 l.state (reached_of_next hn) v hvmem
  have hslot : v.slot = none := by
    have e : (Table.v3.entry Kind.voice).lasts = .whileSource := by decide
    simp [Item.shaped, hvk, e] at hsh
    exact hsh.2
  have hne : v.id ∉ l.state.ended := by
    have hcl := hst
    simp [stands, hfv, hslot, chainLive] at hcl
    exact hcl.1
  have hun := not_unmade_of_ownerState hos
  have hsi : siOf Table.v5 b l.state a = (policyFor b l.state a).toSignIns := by
    have e : Table.v5.signInAtJudging = true := rfl
    simp only [siOf, nowOf, hid, e, ↓reduceIte, policyFor, judgingPoint_v5_v3]
  -- the end of a voice only takes away: level 0, so a closed lane takes it
  have hlev : ∀ now, levelAt Table.v5 l.state now a = 0 := by
    intro now
    have e : (Table.v5.entry Kind.voice).endLevel = 0 := by decide
    have ef : Kind.voice.endsFreely = true := rfl
    unfold levelAt
    split
    · rfl
    · simp [Act.level, has, hae, endLevel, hfv, hvk, e, ef, maxOf]
  apply judge_taken_iff.2
  refine ⟨?_, ?_, ?_⟩
  · apply refusedLive_eq_false_iff.2
    rw [hid]
    refine ⟨?_, ?_, ?_, ?_⟩
    · simp [liveWith, has, hae, haso, hne, distinct]
      exact ⟨v, hvmem, rfl⟩
    · simp [namesHers, has]
    · simp [haso]
    · intro _ e he
      rw [hae] at he
      simp only [List.mem_singleton] at he
      subst he
      simp [hfv, seesItem, hvh, hsw]
  · unfold backedOk
    rw [hid, hsi]
    apply Backed_iff.2
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp [placed, has, hae, hfv, hvpl, hapl]
    · simp [hsw]
    · have hw : a.sender.verifier ∈ (policyFor b l.state a).toSignIns.ways := hway
      simp [hw]
    · cases hm : mustSign Table.v5 a l.state.started
      · rfl
      · have hon : signaturesOn Table.v5 l.state = true := by
          simp only [mustSign, hun, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true,
            Bool.or_eq_true] at hm
          simp only [signaturesOn, inBase, hun, Bool.or_eq_true, Bool.and_eq_true]
          rcases hm.2 with h | h
          · exact .inl ⟨h, by simp⟩
          · exact .inr h
        obtain ⟨k, hk, hpk⟩ := hsig hon
        simp [signed, hsw, hk, hpk]
    · simp [onKeys, hapl]
    · simp [caused, hac, hsw, Party.isReaction]
    · simp [has]
    · simp [has]
    · intro e he
      rw [hae] at he
      simp only [List.mem_singleton] at he
      subst he
      have e1 : (Table.v5.entry Kind.voice).endedBy = [.holder] := by decide
      have e2 : isPiece Table.v5 Kind.voice = false := by decide
      have e3 : Table.v5.tInCode = true := rfl
      simp [endBacked, hfv, codeEnders, e1, e2, e3, hvk, hvh, hsw, hos, htb]
  · unfold refusal
    rw [hid, hlev]
    apply refuser_none_iff.2
    have e1 : Table.v5.code.maxAct = 16 := rfl
    have e2 : Table.v5.code.refuseEmpty = true := rfl
    have e3 : Table.v5.code.eachStart = true := rfl
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · simp [codeObjects, has, hae, haso, statesOf, oncePerSlot, e1, e2, e3]
    · simp [policyObjects, has]
    · simp [closeObjects]
    · simp [limitObjects]
    · simp [ruleObjects]

/-! ## Laws 17, 53: an act that takes T, proved false (contract: no)

The statement says "starts no voice of its own" as "every start has a body"
(`(bodyOf st).isSome`), while the core says it by kind (`tBacked`: no start of
kind `.voice`, C16) and lets a `.names` payload sit on a kind whose
`payloadOk` takes any payload (`.here`, `.hold`, `.ownership`, `.lane`,
`.keyLeave`, `.vault`, `.maker`). The history: lane 5 of `LawsPairs.T4` from
the deploy `tD` (person 1 makes the lane and owns it alone, T = 1); person 1's
voice for the close; the close, which also starts an "I am here" of hers whose
payload is `.names`. It is taken, it takes T (it ends the lane), and its one
start has no body. One person, no agent. -/

namespace Close

open Machine.LawsPairs.T4

/-- The close of lane 5 on person 1's voice, starting an "I am here" with a
voice's payload. -/
def shutH : Act :=
  { id := aid (pers 1) 70, sender := pers 1, place := .fixed, ends := [L],
    standsOn := [OS, V, S],
    starts := [{ id := mid (pers 1) 70 0, kind := .here, holder := .person 1,
                 payload := .names ⟨.fixed, [], []⟩ none }] }

def hist : List Act := h0 ++ [vote shutH]
def w : Whole := wOf hist
def b : BaseRecord := w.base.2
def l : Line := lineOf hist

theorem reached : ReachedLane Table.v5 b l :=
  ⟨w, 5, ⟨tD, [5], hist.map (.lane 5), by decide +kernel, by decide +kernel, rfl⟩, rfl,
    by decide +kernel⟩

theorem next : nextActAt Table.v5 b l shutH :=
  Or.inr ⟨reached, by decide +kernel⟩

theorem taken : judge Table.v5 b l.state shutH = .taken := by decide +kernel

theorem takesT_shutH : takesT l.state shutH = true := by decide +kernel

/-- The close is taken at the line: the lane's record ends with it, taken. -/
theorem takenInTheHistory : (lineOf (hist ++ [shutH])).verdicts =
    [.taken, .taken, .taken] := by decide +kernel

theorem noBody : (shutH.starts.all (fun st => (bodyOf st).isSome)) = false := by decide

theorem anActThatTakesTPassesInOneWay_false : ¬ anActThatTakesTPassesInOneWay := by
  intro h
  obtain ⟨_, _, _, hb, _⟩ := h b l shutH next taken (.inl takesT_shutH)
  have : (shutH.starts.all (fun st => (bodyOf st).isSome)) = true :=
    List.all_eq_true.2 hb
  rw [noBody] at this
  cases this

end Close

end Machine.Proofs.Ed3.D_Owners_Part12
