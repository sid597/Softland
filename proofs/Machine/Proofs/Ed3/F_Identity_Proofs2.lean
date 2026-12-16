import Machine.Contract
import Machine.Laws.F_Identity
import Machine.Proofs.Ed3.Reached_Proofs
import Machine.Proofs.Ed3.F_Identity_Proofs

/-!
# F. Identity: the proofs (run 4, stage 3, step 4, tier 2)

Of the frozen core `af839ec6`, through `Machine.Contract` (`judge_taken_backed`,
`Backed_starts`, `Backed_ends`, `Backed_placed`, `startBacked_starterOk`,
`startBacked_payloadOk`, `starterOk_ownRecord`, `judge_taken_live`,
`liveWith_starts_new`, `liveWith_distinct`, `Line.step_state`,
`mem_take_started`, `take_started`) and `Reached_Proofs`' `reached_of_step`.
Every statement proved here is of `Table.v5`. Two invariants of a reached
state are proved on the way: a record of whose agent an agent is sits in the
record of the person its id is made from (`agentsHome`), and the items' ids
differ (`idsDiffer`, the first conjunct of `State.sound`).

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.F_Identity2

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed3.F_Identity Machine.Proofs.Ed3.Reached

theorem idsOf_v5_starts (a : Act) : (Table.v5.idsOf a).starts = madeStarts a.id 0 a.starts := rfl

theorem stood_idsOf (t : Table) (a : Act) (s : List Item) : stood (t.idsOf a) s = stood a s := by
  unfold stood; rw [idsOf_standsOn, idsOf_sender]

/-- A start of a taken act, as the gate made its id, is backed. -/
theorem taken_start {b : BaseRecord} {s : State} {a : Act} (hj : judge Table.v5 b s a = .taken)
    {st : Start} (hst : st ∈ a.starts) :
    ∃ i, ({ st with id := i } : Start) ∈ (Table.v5.idsOf a).starts ∧
      startBacked Table.v5 (Table.v5.idsOf a) s.started s.sent s.ended (nowOf Table.v5 s a)
        (siOf Table.v5 b s a) { st with id := i } (outsideOf Table.v5 b s a)
        (rootsOf Table.v5 b s a) = true := by
  obtain ⟨i, hi⟩ := madeStarts_mem a.id st 0 a.starts hst
  rw [← idsOf_v5_starts] at hi
  exact ⟨i, hi, Backed_starts (judge_taken_backed hj) _ hi⟩

theorem nextActAt_reached {b : BaseRecord} {l : Line} {a : Act} (h : nextActAt Table.v5 b l a) :
    Reached Table.v5 l.state := by
  rcases h with ⟨h, -⟩ | ⟨h, -⟩
  · exact ⟨b, l, Or.inl h, rfl⟩
  · exact ⟨b, l, Or.inr h, rfl⟩

theorem owner_person {pl : Place} {p : Nat} (h : pl.owner? = some (.person p)) : pl = .person p := by
  cases pl <;> simp_all [Place.owner?]

/-! ## Law 56: only a person adds a key for herself -/

theorem madeStarts_filter_length (p : Start → Bool) (hf : ∀ st (i : Id), p { st with id := i } = p st)
    (x : ActId) (n : Nat) (l : List Start) :
    ((madeStarts x n l).filter p).length = (l.filter p).length := by
  induction l generalizing n with
  | nil => rfl
  | cons st rest ih =>
    simp only [madeStarts, List.filter_cons, hf]
    split <;> simp [ih]

theorem onlyAPersonAddsAKeyForHerself : Machine.Laws.onlyAPersonAddsAKeyForHerself := by
  intro b l a _ hj st hst hk
  obtain ⟨i, hi, hsb⟩ := taken_start hj hst
  have hso := startBacked_starterOk hsb
  have hpl := Backed_placed (judge_taken_backed hj)
  have hc : codeStarter Table.v5 ({ st with id := i } : Start).kind
      (Table.v5.entry ({ st with id := i } : Start).kind).startedBy = .ownKey := by
    show codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .ownKey
    rw [hk]; rfl
  simp only [starterOk, hc] at hso
  simp only [placed, Bool.and_eq_true, List.all_eq_true] at hpl
  have hp1 := (hpl.1 _ hi).2
  have hs : (Table.v5.entry Kind.key).sits = .person := rfl
  have hfk : Table.v5.firstKeyEver = true := rfl
  simp only [hk, hs, idsOf_place, idsOf_sender] at hp1
  cases hh : st.holder with
  | person p =>
    simp only [hh] at hso hp1
    simp only [Bool.and_eq_true, beq_iff_eq, idsOf_sender] at hso
    obtain ⟨hw, hso⟩ := hso
    have hpp : a.place = .person p := by
      apply owner_person; simpa using hp1
    refine ⟨p, rfl, hw, hpp, ?_⟩
    rw [signed_idsOf, siOf_v5, hfk] at hso
    rcases Bool.or_eq_true_iff.mp hso with hsg | hsg
    · obtain ⟨p', k, hw', hk', hm⟩ := keys_of_signed hsg
      rw [hw] at hw'; cases hw'
      exact Or.inl ⟨k, hk', hm⟩
    · right
      simp only [Bool.and_eq_true, Bool.true_or, Bool.or_eq_true, Bool.not_eq_true',
        List.any_eq_false, beq_iff_eq, not_and] at hsg
      -- after neon: the one-key count of `.ownKey`'s unsigned roads
      refine ⟨?_, ?_⟩
      · have h0 := hsg.1
        rw [idsOf_v5_starts, madeStarts_filter_length _ (fun _ _ => rfl)] at h0
        exact h0
      rcases hsg.2 with h1 | ⟨h1, h2⟩
      · left
        rintro ⟨it, hit, hk1, hh1⟩
        exact absurd hh1 (by simpa [hk1] using h1 it hit)
      · right
        refine ⟨?_, h2⟩
        rintro ⟨it, hit, hk1, hh1, he⟩
        have := h1 it hit ⟨hk1, hh1⟩
        simp_all
  | _ => simp [hh] at hso

/-! ## Law 60: an agent is one person's -/

/-- What a backed start of whose agent an agent is holds, under `Table.v5`:
its holder is an agent whose id is made from the sender, in her own record. -/
theorem agentOf_start {b : BaseRecord} {s : State} {a : Act} {st : Start}
    (hsb : startBacked Table.v5 (Table.v5.idsOf a) s.started s.sent s.ended (nowOf Table.v5 s a)
      (siOf Table.v5 b s a) st (outsideOf Table.v5 b s a) (rootsOf Table.v5 b s a) = true)
    (hk : st.kind = .agentOf) :
    ∃ n, st.holder = .agent n ∧ a.sender.who = .person n.person ∧ a.place = .person n.person := by
  have hso := startBacked_starterOk hsb
  have hpo := startBacked_payloadOk hsb
  have hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .ownRecord := by
    rw [hk]; rfl
  rw [starterOk_ownRecord hc, idsOf_place, idsOf_sender] at hso
  have hmi : Table.v5.madeIds = true := rfl
  unfold payloadOk at hpo
  rw [hk] at hpo
  split at hpo <;> try simp_all
  cases hh : st.holder with
  | agent n =>
    rw [hh] at hpo
    simp only [idsOf_sender, beq_iff_eq] at hpo
    rw [hpo] at hso
    exact ⟨n, rfl, hpo, owner_person hso⟩
  | _ => rw [hh] at hpo; simp at hpo

/-- In a reached state, a record of whose agent an agent is sits in the record
of the person its id is made from. -/
def AgentsHome (s : State) : Prop :=
  ∀ it ∈ s.started, it.kind = .agentOf → ∀ n, it.holder = .agent n → it.place = .person n.person

theorem agentsHome_step (b : BaseRecord) (l : Line) (a : Act) (h : AgentsHome l.state) :
    AgentsHome (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    intro it hit hk n hn
    rcases mem_take_started hit with hit | ⟨st, hst, hts, hpl, -, -⟩
    · exact h it hit hk n hn
    · rw [hpl, idsOf_place]
      have hsb := Backed_starts (judge_taken_backed hj) st hst
      subst hts
      obtain ⟨m, hm, -, hp⟩ := agentOf_start hsb hk
      have hmn : Party.agent m = Party.agent n := hm.symm.trans hn
      injection hmn with hmn
      subst hmn
      exact hp

theorem deploy_agentsHome (d : Deploy) : AgentsHome d.state := by
  intro it hit hk
  simp only [Deploy.state, State.base3, List.mem_append, List.mem_map, List.mem_singleton,
    or_assoc] at hit
  rcases hit with ⟨_, -, rfl⟩ | rfl | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ | ⟨_, -, rfl⟩ <;>
    simp_all [Item.ownership]

theorem agentsHome : ∀ s, Reached Table.v5 s → AgentsHome s :=
  reached_of_step (fun d _ => deploy_agentsHome d) (fun it hit => by cases hit) agentsHome_step

/-- Laws 40, 43, 55, 60. -/
theorem anAgentIsOnePersonsAgent : Machine.Laws.anAgentIsOnePersonsAgent := by
  intro s n p q hr hp hq
  have hh := agentsHome s hr
  obtain ⟨it, hit, hk, hn, hpl, -⟩ := (policyOf_agents s n p).mp hp
  obtain ⟨it', hit', hk', hn', hpl', -⟩ := (policyOf_agents s n q).mp hq
  have e1 := hh it hit hk n hn
  have e2 := hh it' hit' hk' n hn'
  rw [hpl] at e1
  rw [hpl'] at e2
  injection e1 with e1
  injection e2 with e2
  exact ⟨e1.trans e2.symm, e1⟩

/-! ## Ids differ in a reached state (law 54) -/

theorem distinct_iff_nodup {l : List Id} : distinct l = true ↔ l.Nodup := by
  induction l with
  | nil => simp [distinct]
  | cons x xs ih => simp [distinct, ih, List.nodup_cons]

def IdsDiffer (s : State) : Prop := (s.started.map (·.id)).Nodup

theorem idsDiffer_step (b : BaseRecord) (l : Line) (a : Act) (h : IdsDiffer l.state) :
    IdsDiffer (l.step Table.v5 b a).state := by
  rcases Line.step_state Table.v5 b l a with he | ⟨hj, he⟩
  · rw [he]; exact h
  · rw [he]
    have hl := judge_taken_live hj
    have hnew := liveWith_starts_new hl
    have hd := distinct_iff_nodup.mp (liveWith_distinct hl)
    unfold IdsDiffer
    rw [take_started]
    simp only [List.map_append, List.map_map, Function.comp_def]
    rw [List.nodup_append]
    refine ⟨h, hd, ?_⟩
    intro x hx y hy hxy
    subst hxy
    obtain ⟨st, hst, rfl⟩ := List.mem_map.mp hy
    have := hnew st hst
    exact absurd hx (by simpa using this)

theorem deploy_idsDiffer (d : Deploy) (hd : d.ok = true) : IdsDiffer d.state := by
  have h := Deploy.ok_wellMade hd
  unfold State.wellMade State.sound at h
  simp only [Bool.and_eq_true] at h
  exact distinct_iff_nodup.mp h.1.1.1.1.1.1.1.1

theorem idsDiffer : ∀ s, Reached Table.v5 s → IdsDiffer s :=
  reached_of_step (fun d hd => deploy_idsDiffer d hd) List.nodup_nil idsDiffer_step

theorem find_of_nodup :
    ∀ (l : List Item) (it : Item), (l.map (·.id)).Nodup → it ∈ l → find l it.id = some it
  | [], _, _, h => by cases h
  | x :: xs, it, hn, hm => by
    rw [List.map_cons, List.nodup_cons] at hn
    unfold find
    rw [List.find?_cons]
    rcases List.mem_cons.mp hm with rfl | hm
    · simp
    · have hne : (x.id == it.id) = false := by
        simp only [beq_eq_false_iff_ne, ne_eq]
        intro h; exact hn.1 (List.mem_map.mpr ⟨it, hm, h.symm⟩)
      rw [hne]
      exact find_of_nodup xs it hn.2 hm

/-- Law 60. -/
theorem onlyAPersonSaysWhoseAgentIsHers : Machine.Laws.onlyAPersonSaysWhoseAgentIsHers := by
  intro b l a hn hj
  refine ⟨?_, ?_⟩
  · intro st hst hk
    obtain ⟨i, -, hsb⟩ := taken_start hj hst
    obtain ⟨n, hh, hw, hp⟩ := agentOf_start hsb hk
    exact ⟨n.person, n.value, hw, hp, hh⟩
  · intro it hit he hk
    have hnd := idsDiffer l.state (nextActAt_reached hn)
    have hf := find_of_nodup _ _ hnd hit
    have heb := Backed_ends (judge_taken_backed hj) it.id (by rw [idsOf_ends]; exact he)
    unfold endBacked at heb
    rw [hf] at heb
    dsimp only at heb
    have hce : codeEnders Table.v5 it (Table.v5.idsOf a).sender.who = [.recordOwner] := by
      unfold codeEnders; rw [hk]; rfl
    rw [hce] at heb
    simp only [List.any_cons, List.any_nil, Bool.or_false, Bool.and_eq_true, beq_iff_eq,
      idsOf_place, idsOf_sender] at heb
    obtain ⟨h1, h2⟩ := heb
    cases hpl : a.place with
    | person p =>
      rw [hpl] at h1 h2
      simp only [Place.owner?, Option.some.injEq] at h1
      exact ⟨p, h2, h1.symm⟩
    | _ => rw [hpl] at h1; simp [Place.owner?] at h1

/-! ## Laws 24, 60: a lend to an agent not hers -/

theorem aLendToAnAgentNotHersNeedsTheRightToGive :
    Machine.Laws.aLendToAnAgentNotHersNeedsTheRightToGive := by
  intro b l a st n _ hj hst hk hh hnot
  obtain ⟨i, -, hsb⟩ := taken_start hj hst
  have hso := startBacked_starterOk hsb
  have hc : codeStarter Table.v5 ({ st with id := i } : Start).kind
      (Table.v5.entry ({ st with id := i } : Start).kind).startedBy = .lend := by
    show codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend
    rw [hk]; rfl
  simp only [starterOk, hc, hh, stood_idsOf, idsOf_place, idsOf_sender, siOf_v5] at hso
  split at hso
  case h_1 r it s hpay hsrc hright =>
    simp only [Bool.and_eq_true, Bool.or_eq_true] at hso
    obtain ⟨⟨-, hg⟩, -⟩ := hso
    have hgive : s.give = true := by
      rcases hg with hg | hg
      · exact hg
      · cases hw : a.sender.who with
        | person p => rw [hw] at hg; exact absurd (by simpa using hg) (hnot p hw)
        | _ => rw [hw] at hg; simp at hg
    rw [hsrc] at hright
    have hright' : rightNow l.state.started it a.place = some s := by simpa using hright
    obtain ⟨j, hj1, hj2⟩ := Option.bind_eq_some_iff.mp hsrc
    have hidj : it.id = j := by simpa using List.find?_some hj2
    have hmem := List.mem_of_find?_eq_some hj2
    unfold stood at hmem
    rw [List.mem_filter, List.mem_filterMap] at hmem
    obtain ⟨⟨j', hj', hfj⟩, hho⟩ := hmem
    unfold find at hfj
    have hin : it ∈ l.state.started := List.mem_of_find?_eq_some hfj
    have hidj' : it.id = j' := by simpa using List.find?_some hfj
    exact ⟨r, hpay, it, hin, by rw [hj1, hidj], by rw [hidj']; exact hj', by simpa using hho,
      s, hright', hgive⟩
  -- a lend of anything but a right: none matches
  case h_4 => simp at hso
  -- a lend of a hand, or of a right to make lanes: only to her own agent
  all_goals
    exfalso
    cases hw : a.sender.who with
    | person p =>
      simp only [hw, Bool.and_eq_true] at hso
      exact hnot p hw (by simpa using hso.1.2)
    | _ => simp [hw] at hso

end Machine.Proofs.Ed3.F_Identity2
