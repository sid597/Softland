import Machine.Proofs.Laws.E_Permissions_Proofs2

/-!
# Section E (Permissions): proofs against the frozen core d7a609cc, third try

`onlyAnOwnerSetsARuleALimitOrASetting`, restated over the states a lane
reaches from its empty line, `(run Table.v3 b₀ {} h).state`. Proved.

The step the every-state form lacked: `liveWith` lets an id of `outside`
(`draftStanding`, non-empty only when the sender is an agent) skip `stands`.
On a reached state every ownership is held by a person (an ownership is
started only by an owner act, whose seat names a person), so an ownership the
sender holds is never in `draftStanding`, and it stands.
-/

open Machine Machine.Proofs.E Machine.Proofs.E2

namespace Machine.Proofs.E3

/-- Every ownership of the state is held by a person. -/
def OwnP (s : State) : Prop := ∀ it ∈ s.started, it.kind = .ownership → ∃ p, it.holder = .person p

theorem start_owner {a : Act} {started sent ended now si st outside}
    (h : startBacked Table.v3 a started sent ended now si st outside = true)
    (hk : st.kind = .ownership) : ∃ p, st.holder = .person p := by
  unfold startBacked at h
  have hc : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy = .ownerAct := by
    rw [hk]; decide
  simp only [hc, Bool.and_eq_true] at h
  have h2 := h.2
  cases hos : startsState a with
  | none => rw [hos] at h2; cases h2
  | some os =>
    rw [hos] at h2
    simp only [Option.any_some, List.any_eq_true, Bool.and_eq_true, beq_iff_eq] at h2
    obtain ⟨seat, -, -, hh⟩ := h2
    exact ⟨_, hh⟩

theorem take_O {base : BaseRecord} {s : State} {a : Act} (hO : OwnP s)
    (hj : judge Table.v3 base s a = .taken) (now : Stamp) (root : Party) :
    OwnP (s.take a now root) := by
  obtain ⟨si, outside, -, hb⟩ := judge_backed hj
  intro it hit hk
  simp only [State.take, List.mem_append, List.mem_map] at hit
  rcases hit with hit | ⟨st, hst, rfl⟩
  · exact hO it hit hk
  · exact start_owner (backed_starts hb st hst) hk

theorem lstep_O {base : BaseRecord} {l : Line} {a : Act} (hO : OwnP l.state) :
    OwnP (Line.step Table.v3 base l a).state := by
  unfold Line.step
  split
  · rename_i v hv
    dsimp only
    split
    · rename_i hvt
      have : v = .taken := by simpa using hvt
      subst this
      exact take_O hO (answer_taken hv) _ _
    · exact hO
  · exact hO

theorem run_O (base : BaseRecord) : ∀ (h : List Act) (l : Line), OwnP l.state →
    OwnP (h.foldl (Line.step Table.v3 base) l).state := by
  intro h; induction h with
  | nil => intro l hl; exact hl
  | cons a as ih => intro l hl; exact ih _ (lstep_O hl)

/-- `draftStanding` is empty unless the sender is an agent. -/
theorem ds_agent {pol : Policy} {s : State} {a : Act} {i : Id}
    (h : i ∈ draftStanding pol s a) : ∃ n, a.sender.who = .agent n := by
  unfold draftStanding at h
  split at h
  · rename_i n _ _ hw
    exact ⟨n, hw⟩
  · simp at h

theorem onlyAnOwnerSetsARuleALimitOrASetting :
    Machine.Laws.onlyAnOwnerSetsARuleALimitOrASetting := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro b₀ base h a
  dsimp only
  intro hj st hst hk
  have hO : OwnP (run Table.v3 b₀ {} h).state := by
    unfold run
    exact run_O b₀ h _ (fun it hit => by cases hit)
  generalize (run Table.v3 b₀ {} h).state = s at hj hO
  obtain ⟨hl, -, si, hb⟩ := judge_v3 hj
  have hsb := backed_starts hb st hst
  have hc : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy = .oneOwner := by
    rcases hk with hk | hk | hk <;> rw [hk] <;> decide
  unfold startBacked at hsb
  simp only [hc, Bool.and_eq_true] at hsb
  have hown := hsb.2
  unfold ownsNow stood at hown
  simp only [List.any_eq_true, List.mem_filter, List.mem_filterMap, beq_iff_eq] at hown
  obtain ⟨o, ⟨⟨i, hi, hf⟩, hoh⟩, hok⟩ := hown
  have ho := mem_of_find hf
  have hid := id_of_find hf
  subst hid
  refine ⟨o, ho, hok, hoh, hi, ?_⟩
  unfold liveWith at hl
  simp only [Bool.and_eq_true, List.all_eq_true] at hl
  have hsi := hl.1.2 o.id hi
  simp only [Bool.or_eq_true, Bool.and_eq_true, List.contains_iff_mem] at hsi
  rcases hsi with hout | ⟨hs, -⟩
  · obtain ⟨n, hn⟩ := ds_agent (by simpa using hout)
    obtain ⟨p, hp⟩ := hO o ho hok
    rw [hoh, hn] at hp
    cases hp
  · exact hs

#print axioms onlyAnOwnerSetsARuleALimitOrASetting

end Machine.Proofs.E3
