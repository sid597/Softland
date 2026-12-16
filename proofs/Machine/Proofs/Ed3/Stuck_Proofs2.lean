import Machine.Contract
import Machine.Laws
import Machine.Proofs.Ed3.Reached_Proofs
import Machine.Proofs.Ed3.Invariants
import Machine.Proofs.Ed3.D_Owners_Part3_Proofs
import Machine.Proofs.Ed3.D_Owners_Part3_Proofs2

/-!
# Stuck statements closed on the invariants of a reached state (run 4, last tier)

`aSecondChallengeChangesNothing` (law 21), through the contract and
`Invariants.fixedStamped_reached`, with one more invariant proved here: every
challenge of a reached `.v5` state sits on the fixed path or is a deploy's
(stamped at zero). No `sorry`, no `native_decide`, no new `axiom`.
-/

namespace Machine.Proofs.Ed3.Stuck2

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed3.Reached
open Machine.Proofs.Ed3.Invariants

/-! ## Every challenge of a reached `.v5` state sits on the fixed path -/

/-- A challenge sits on the fixed path, or was written by the deploy. -/
def ChalFixed (s : State) : Prop :=
  ∀ it ∈ s.started, it.kind = .challenge → it.place = .fixed ∨ it.stamp = {}

theorem place_of_challenge {A : Act} {L : List Item} {st : Start}
    (h : placed Table.v5 A L = true) (hst : st ∈ A.starts) (hk : st.kind = .challenge) :
    A.place = .fixed := by
  unfold placed at h
  simp only [Bool.and_eq_true, List.all_eq_true] at h
  have h1 := (h.1 st hst).1.1
  rw [hk] at h1
  have hs := D_Owners_Part32.v5_sits_fixed .challenge (Or.inr (Or.inr (Or.inl rfl)))
  cases hp : A.place <;> first | rfl | simp [hs, hp, Sits.admits] at h1

theorem chal_step (b : BaseRecord) (l : Line) (a : Act) (h : ChalFixed l.state) :
    ChalFixed (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hv, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk
    rcases mem_take_started hit with hit | ⟨st, hst, hto, hpl, -, -⟩
    · exact h it hit hk
    · left
      rw [hpl]
      exact place_of_challenge (Backed_placed (judge_taken_backed hv)) hst (by rw [← hto]; exact hk)

theorem chal_reached : ∀ s, Reached Table.v5 s → ChalFixed s :=
  reached_of_step (P := ChalFixed)
    (fun _ _ it hit _ => Or.inr (deploy_stamps it hit))
    (fun _ hit => nomatch hit) chal_step

/-! ## The clock over one more challenge that answers nothing -/

theorem open_append_noAnswer {t : Table} {p : Nat} {stops : List FixedAct} (M : List Item)
    (hM : ∀ x ∈ M, answers t p x stops = false) :
    ∀ A : List Item, openChallengesBy t p stops (A ++ M) =
      openChallengesBy t p stops A ++ openChallengesBy t p stops M
  | [] => rfl
  | it :: rest => by
    have hany : (rest ++ M).any (fun x => answers t p x stops) =
        rest.any (fun x => answers t p x stops) := by
      rw [List.any_append]
      have : M.any (fun x => answers t p x stops) = false := by
        rw [List.any_eq_false]; intro x hx; simp [hM x hx]
      simp [this]
    simp only [List.cons_append, openChallengesBy, hany, open_append_noAnswer M hM rest]
    split <;> rfl

theorem core {p : Nat} {stops : List FixedAct} {L : List Item} {sent sent' : List Sent}
    {c : Item} {set : Nat} {now : Stamp} (A M' : List Item)
    (hM' : ∀ x ∈ M', x = c) (hA : ∀ x ∈ A, x ∈ L)
    (hc : answers Table.v5 p c stops = false)
    (hst : ∀ ch ∈ L, stoppedBySent (L ++ [c]) sent' stops p ch = stoppedBySent L sent stops p ch)
    (hT : ∀ ch ∈ L, ch.kind = .challenge → ch.stamp.time ≤ c.stamp.time)
    (h0 : ∃ ch0 ∈ openChallengesBy Table.v5 p stops A, stoppedBySent L sent stops p ch0 = false) :
    (openChallengesBy Table.v5 p stops (A ++ M')).any
        (fun ch => ch.stamp.time + set ≤ now.time && !stoppedBySent (L ++ [c]) sent' stops p ch) =
      (openChallengesBy Table.v5 p stops A).any
        (fun ch => ch.stamp.time + set ≤ now.time && !stoppedBySent L sent stops p ch) := by
  rw [open_append_noAnswer M' (fun x hx => by rw [hM' x hx]; exact hc), List.any_append]
  have hold : (openChallengesBy Table.v5 p stops A).any
        (fun ch => ch.stamp.time + set ≤ now.time && !stoppedBySent (L ++ [c]) sent' stops p ch) =
      (openChallengesBy Table.v5 p stops A).any
        (fun ch => ch.stamp.time + set ≤ now.time && !stoppedBySent L sent stops p ch) := by
    apply D_Owners_Part32.any_congr_mem
    intro ch hch
    rw [hst ch (hA ch (D_Owners_Part32.openChallengesBy_mem A hch).1)]
  rw [hold]
  cases hn : (openChallengesBy Table.v5 p stops M').any
      (fun ch => ch.stamp.time + set ≤ now.time && !stoppedBySent (L ++ [c]) sent' stops p ch) with
  | false => simp
  | true =>
    obtain ⟨ch, hch, hf⟩ := List.any_eq_true.mp hn
    have hcc := hM' ch (D_Owners_Part32.openChallengesBy_mem M' hch).1
    subst hcc
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hf
    obtain ⟨ch0, h0m, h0s⟩ := h0
    obtain ⟨h0L, h0k, -⟩ := D_Owners_Part32.openChallengesBy_mem A h0m
    have h0t := hT ch0 (hA ch0 h0L) h0k
    have : (openChallengesBy Table.v5 p stops A).any
        (fun ch => ch.stamp.time + set ≤ now.time && !stoppedBySent L sent stops p ch) = true :=
      List.any_eq_true.mpr ⟨ch0, h0m, by simp [h0s]; omega⟩
    rw [this, Bool.true_or]

/-- The clock over a state with one more challenge against her, held by
another, whose `sent` entry names no act of hers, where she was already
challenged and every challenge before it is stamped no later. -/
theorem second_aux {L : List Item} {sent : List Sent} {e : Sent} {c : Item} {p : Nat}
    {timer : Option Nat} {now now0 : Stamp}
    (hto : timedOut Table.v5 L sent (some 0) now0 p = true)
    (hck : c.kind = .challenge) (hcp : (c.holder == .person p) = false)
    (he : ∀ x ∈ e.acts, (x.2 == .person p) = false)
    (hT : ∀ ch ∈ L, ch.kind = .challenge → ch.stamp.time ≤ c.stamp.time) :
    timedOut Table.v5 (L ++ [c]) (sent ++ [e]) timer now p =
      timedOut Table.v5 L sent timer now p := by
  have hans : ∀ stops, answers Table.v5 p c stops = false := by
    intro stops; simp [answers, hcp]
  have hst : ∀ stops, ∀ ch ∈ L,
      stoppedBySent (L ++ [c]) (sent ++ [e]) stops p ch = stoppedBySent L sent stops p ch := by
    intro stops ch hch'
    rw [D_Owners_Part32.stopped_append hch']
    unfold stoppedBySent
    rw [List.any_append]
    have : e.acts.any (fun x => stops.contains x.1 && x.2 == .person p) = false := by
      rw [List.any_eq_false]
      intro x hx
      simp [he x hx]
    simp only [List.any_cons, List.any_nil, Bool.or_false]
    rw [this, Bool.and_false, Bool.or_false]
  have hko : c.kind ≠ .ownerState := by rw [hck]; decide
  cases timer with
  | none => rfl
  | some set =>
    revert hto
    simp only [timedOut, D_Owners_Part32.ownerState_append_of
      (L := L) (M := [c]) (fun x hx => by
        rw [List.mem_singleton] at hx; rw [hx]; exact hko)]
    have hsb : Table.v5.stopsBySetting = true := rfl
    have hco : Table.v5.challengesOwnership = true := rfl
    simp only [hsb, hco, ite_true]
    generalize ((ownerState L).map (·.2.stops)).getD FixedAct.all = stops
    split
    · rename_i o _
      intro hto
      obtain ⟨M', hM', hdw⟩ := D_Owners_Part32.dropWhile_append_eq (fun it => it.id != o) L [c]
      rw [hdw]
      obtain ⟨ch0, h0m, h0f⟩ := List.any_eq_true.mp hto
      refine core _ M' (fun x hx => List.mem_singleton.mp (hM' x hx))
        (fun x hx => D_Owners_Part32.mem_dropWhile_of hx) (hans stops) (hst stops) hT
        ⟨ch0, h0m, ?_⟩
      simp only [Bool.and_eq_true, Bool.not_eq_true'] at h0f
      exact h0f.2
    · intro _; rfl

/-- Law 21: "A challenge against an owner already challenged changes nothing."
Through the contract: `judge_taken_backed`, `Backed_placed`, `Backed_starts`,
`startBacked_payloadOk`, `step_of_taken`, `step_of_refused`, `take_started`,
`mem_take_started`, `Line.step_state`, `idsOf_place`, `idsOf_sender`,
`idsOf_ends`; and the invariants `fixedStamped_reached`, `chal_reached`. -/
theorem aSecondChallengeChangesNothing_holds : Machine.Laws.aSecondChallengeChangesNothing := by
  intro b l a p st hn ⟨now0, hto⟩ hw ha hk hpay hend timer now
  have hR := D_Owners_Part3.reached_of_nextActAt hn
  cases hv : judge Table.v5 b l.state a with
  | refused w => rw [step_of_refused hv]
  | taken =>
    rw [step_of_taken hv]
    have hmi : Table.v5.madeIds = true := rfl
    obtain ⟨st', hA, hk', hp'⟩ : ∃ st', (Table.v5.idsOf a).starts = [st'] ∧
        st'.kind = .challenge ∧ st'.payload = .body (.person p) :=
      ⟨{ st with id := ⟨a.id, 0⟩ }, by simp [Table.idsOf, hmi, madeStarts, ha], hk, hpay⟩
    have hB := judge_taken_backed hv
    have hfix : a.place = .fixed := by
      rw [← idsOf_place Table.v5 a]
      exact place_of_challenge (Backed_placed hB) (by simp [hA]) hk'
    have hpo := startBacked_payloadOk (Backed_starts hB st' (by simp [hA]))
    have hhold : st'.holder = a.sender.who := by
      unfold payloadOk at hpo
      rw [hk', hp'] at hpo
      have hs : Table.v5.stopsBySetting = true := rfl
      simp [hs, idsOf_sender] at hpo
      exact hpo.2
    -- the pairs the act adds to `sent` are the sender's, not hers
    have hpairs : ∀ x ∈ fixedActsOf (Table.v5.idsOf a) l.state.started, x.2 = a.sender.who := by
      intro x hx
      have := D_Owners_Part32.fixedActs_holder (Table.v5.idsOf a) l.state.started
        (fun s hs _ => by
          rw [hA, List.mem_singleton] at hs; subst hs; rw [hhold, idsOf_sender])
        (fun e he => by rw [idsOf_ends, hend] at he; cases he) x hx
      rw [this, idsOf_sender]
    have hsent : (l.state.take (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
        (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents)).sent =
        l.state.sent ++ [D_Owners_Part32.sentOf (Table.v5.idsOf a) l.state.started] := by
      simp [State.take, idsOf_place, hfix, D_Owners_Part32.sentOf]
    rw [hsent, take_started, hA, List.map_singleton]
    refine second_aux hto hk' ?_ ?_ ?_
    · show (st'.holder == .person p) = false
      rw [hhold]; simpa using hw
    · intro x hx
      rw [hpairs x hx]; simpa using hw
    · intro ch hchL hchk
      show ch.stamp.time ≤ (judgingPoint Table.v5 l.state a).time
      have hjp : judgingPoint Table.v5 l.state a =
          a.stamp.later (reachedOf l.state .fixed) := by
        have hb : Table.v5.blindAtOwnStamp = false := rfl
        simp [judgingPoint, hb, hfix]
      rw [hjp]
      rcases chal_reached _ hR ch hchL hchk with hpl | hz
      · exact (le_later_right a.stamp (fixedStamped_reached hR ch hchL hpl)).2.2
      · rw [hz]; exact Nat.zero_le _

end Machine.Proofs.Ed3.Stuck2
