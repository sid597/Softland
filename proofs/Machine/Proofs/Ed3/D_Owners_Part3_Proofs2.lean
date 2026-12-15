import Machine.Contract
import Machine.Laws.D_Owners
import Machine.Proofs.Ed3.Reached_Proofs

namespace Machine.Proofs.Ed3.D_Owners_Part32

open Machine Machine.Contract Machine.Laws

/-- Items that neither are a challenge against `p` nor answer one. -/
def Quiet (t : Table) (p : Nat) (stops : List FixedAct) (M : List Item) : Prop :=
  ∀ x ∈ M, (x.kind == .challenge && x.payload == .body (.person p)) = false ∧
    answers t p x stops = false

theorem openChallengesBy_nil_of_quiet {t : Table} {p : Nat} {stops : List FixedAct} :
    ∀ M : List Item, Quiet t p stops M → openChallengesBy t p stops M = []
  | [] , _ => rfl
  | x :: M, h => by
    have hx := (h x (by simp)).1
    have hM : Quiet t p stops M := fun y hy => h y (by simp [hy])
    simp only [openChallengesBy]
    rw [hx]; simp only [Bool.false_and, Bool.false_eq_true, ite_false]
    exact openChallengesBy_nil_of_quiet M hM

theorem openChallengesBy_append_quiet {t : Table} {p : Nat} {stops : List FixedAct}
    (M : List Item) (hM : Quiet t p stops M) :
    ∀ A : List Item, openChallengesBy t p stops (A ++ M) = openChallengesBy t p stops A
  | [] => by rw [List.nil_append, openChallengesBy_nil_of_quiet M hM]; rfl
  | it :: rest => by
    have hany : (rest ++ M).any (fun x => answers t p x stops) =
        rest.any (fun x => answers t p x stops) := by
      rw [List.any_append]
      have : M.any (fun x => answers t p x stops) = false := by
        rw [List.any_eq_false]; intro x hx; simp [(hM x hx).2]
      simp [this]
    simp only [List.cons_append, openChallengesBy, hany, openChallengesBy_append_quiet M hM rest]

theorem findIdx_append_of_mem {α : Type} (f : α → Bool) :
    ∀ (L M : List α), (∃ x ∈ L, f x = true) → (L ++ M).findIdx f = L.findIdx f
  | [], _, ⟨_, hx, _⟩ => by simp at hx
  | y :: L, M, ⟨x, hx, hf⟩ => by
    by_cases hy : f y = true
    · simp [List.findIdx_cons, hy]
    · have : x ∈ L := by
        rcases List.mem_cons.mp hx with rfl | h
        · exact absurd hf hy
        · exact h
      simp only [List.cons_append, List.findIdx_cons, hy]
      rw [findIdx_append_of_mem f L M ⟨x, this, hf⟩]

theorem ownerState_append_of {L M : List Item} (h : ∀ x ∈ M, x.kind ≠ .ownerState) :
    ownerState (L ++ M) = ownerState L := by
  have : M.filter (fun it => it.kind == .ownerState) = [] := by
    rw [List.filter_eq_nil_iff]; intro x hx; simpa using h x hx
  simp only [ownerState, List.filter_append, this, List.append_nil]

theorem dropWhile_append_eq (f : Item → Bool) (L M : List Item) :
    ∃ M', (∀ x ∈ M', x ∈ M) ∧ (L ++ M).dropWhile f = L.dropWhile f ++ M' := by
  induction L with
  | nil => exact ⟨M.dropWhile f, fun x hx => (List.dropWhile_suffix f).subset hx, by simp⟩
  | cons y L ih =>
    by_cases hy : f y = true
    · simp only [List.cons_append, List.dropWhile_cons, hy, ite_true]; exact ih
    · exact ⟨M, fun x hx => hx, by simp [List.dropWhile_cons, hy]⟩

theorem mem_dropWhile_of {f : Item → Bool} {L : List Item} {x : Item} (h : x ∈ L.dropWhile f) :
    x ∈ L := (List.dropWhile_suffix f).subset h

theorem openChallengesBy_mem {t : Table} {p : Nat} {stops : List FixedAct} :
    ∀ (L : List Item) {x : Item}, x ∈ openChallengesBy t p stops L →
      x ∈ L ∧ x.kind = .challenge ∧ x.payload = .body (.person p)
  | [], _, h => by simp [openChallengesBy] at h
  | it :: rest, x, h => by
    simp only [openChallengesBy] at h
    split at h
    · rename_i hc
      rcases List.mem_cons.mp h with rfl | h
      · simp only [Bool.and_eq_true, beq_iff_eq] at hc
        exact ⟨by simp, hc.1.1, hc.1.2⟩
      · have := openChallengesBy_mem rest h
        exact ⟨by simp [this.1], this.2⟩
    · have := openChallengesBy_mem rest h
      exact ⟨by simp [this.1], this.2⟩

theorem v5_sits_fixed (k : Kind) (hk : k = .here ∨ k = .voice ∨ k = .challenge ∨ k = .ownerState) :
    (Table.v5.entry k).sits = .fixed := by
  rcases hk with rfl | rfl | rfl | rfl <;> rfl

/-- A taken act on a part starts no item of the fixed path's four kinds. -/
theorem part_starts_kind {b : BaseRecord} {s : State} {a : Act} {n : Nat}
    (h : judge Table.v5 b s a = .taken) (hp : a.place = .part n) :
    ∀ st ∈ (Table.v5.idsOf a).starts,
      st.kind ≠ .here ∧ st.kind ≠ .voice ∧ st.kind ≠ .challenge ∧ st.kind ≠ .ownerState := by
  have hpl := Backed_placed (judge_taken_backed h)
  intro st hst
  unfold placed at hpl
  simp only [Bool.and_eq_true, List.all_eq_true] at hpl
  have h1 := (hpl.1 st hst).1.1
  rw [idsOf_place, hp] at h1
  have key : ∀ k, (k = .here ∨ k = .voice ∨ k = .challenge ∨ k = .ownerState) → st.kind = k → False := by
    intro k hk hsk
    rw [hsk] at h1
    have hs := v5_sits_fixed k hk
    rcases hk with rfl | rfl | rfl | rfl <;> simp [hs, Sits.admits] at h1
  exact ⟨fun e => key _ (Or.inl rfl) e, fun e => key _ (Or.inr (Or.inl rfl)) e,
    fun e => key _ (Or.inr (Or.inr (Or.inl rfl))) e, fun e => key _ (Or.inr (Or.inr (Or.inr rfl))) e⟩

theorem stopped_append {L M : List Item} {sent : List Sent} {stops : List FixedAct} {p : Nat}
    {ch : Item} (h : ch ∈ L) :
    stoppedBySent (L ++ M) sent stops p ch = stoppedBySent L sent stops p ch := by
  unfold stoppedBySent
  rw [findIdx_append_of_mem _ L M ⟨ch, h, by simp⟩]

theorem any_congr_mem {α : Type} (l : List α) (f g : α → Bool) (h : ∀ x ∈ l, f x = g x) :
    l.any f = l.any g := by
  induction l with
  | nil => rfl
  | cons y l ih =>
    simp only [List.any_cons, h y (by simp), ih (fun x hx => h x (by simp [hx]))]

theorem any_open_append {t : Table} {p : Nat} {stops : List FixedAct} {L M : List Item}
    {sent : List Sent} {set : Nat} {now : Stamp} (hq : Quiet t p stops M)
    (A M' : List Item) (hM' : ∀ x ∈ M', x ∈ M) (hA : ∀ x ∈ A, x ∈ L) :
    (openChallengesBy t p stops (A ++ M')).any
        (fun ch => ch.stamp.time + set ≤ now.time && !stoppedBySent (L ++ M) sent stops p ch) =
      (openChallengesBy t p stops A).any
        (fun ch => ch.stamp.time + set ≤ now.time && !stoppedBySent L sent stops p ch) := by
  rw [openChallengesBy_append_quiet M' (fun x hx => hq x (hM' x hx))]
  apply any_congr_mem
  intro ch hch
  rw [stopped_append (hA ch (openChallengesBy_mem A hch).1)]

/-- Her clock reads nothing of quiet items put after the state's. -/
theorem timedOut_append_quiet {t : Table} (hs : t.stopsBySetting = true) {L M : List Item}
    {sent : List Sent} {timer : Option Nat} {now : Stamp} {p : Nat}
    (hk : ∀ x ∈ M, x.kind ≠ .ownerState) (hq : ∀ stops, Quiet t p stops M) :
    timedOut t (L ++ M) sent timer now p = timedOut t L sent timer now p := by
  cases timer with
  | none => rfl
  | some set =>
    simp only [timedOut, ownerState_append_of hk, hs, ite_true]
    generalize ((ownerState L).map (·.2.stops)).getD FixedAct.all = stops
    split
    · split
      · rename_i o _
        obtain ⟨M', hM', he⟩ := dropWhile_append_eq (fun it => it.id != o) L M
        rw [he]
        exact any_open_append (hq stops) _ M' hM' (fun x hx => mem_dropWhile_of hx)
      · rfl
    · exact any_open_append (hq stops) L M (fun x hx => hx) (fun x hx => hx)

theorem quiet_of_kinds {p : Nat} {stops : List FixedAct} {M : List Item}
    (h : ∀ x ∈ M, x.kind ≠ .here ∧ x.kind ≠ .voice ∧ x.kind ≠ .challenge ∧ x.kind ≠ .ownerState) :
    Quiet Table.v5 p stops M := by
  intro x hx
  obtain ⟨h1, h2, h3, h4⟩ := h x hx
  refine ⟨by simp [h3], ?_⟩
  simp only [answers]
  have : Table.v5.stopsBySetting = true := rfl
  simp [this, h1, h2, h3, h4]

theorem herAnswer_part : ∀ (b : BaseRecord) (l : Line) (a : Act) (p n : Nat),
    nextActAt Table.v5 b l a → a.place = .part n →
    ∀ (timer : Option Nat) (now : Stamp),
      timedOut Table.v5 (step Table.v5 b l.state a).1.started (step Table.v5 b l.state a).1.sent
          timer now p =
        timedOut Table.v5 l.state.started l.state.sent timer now p := by
  intro b l a p n _ hp timer now
  cases hv : judge Table.v5 b l.state a with
  | refused w => rw [step_of_refused hv]
  | taken =>
    rw [step_of_taken hv, take_started]
    have hsent : (l.state.take (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
        (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents)).sent =
        l.state.sent := by
      simp [State.take, idsOf_place, hp]
    rw [hsent]
    have hk := part_starts_kind hv hp
    refine timedOut_append_quiet rfl (fun x hx => ?_) (fun _ => quiet_of_kinds (fun x hx => ?_))
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.mp hx
      exact (hk st hst).2.2.2
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.mp hx
      exact hk st hst

/-- A start of the fixed path's four kinds that passes `payloadOk` is held by
its sender, where no voice is lent. -/
theorem holder_of_payloadOk {a : Act} {L : List Item} {ended : List Id} {si : SignIns} {st : Start}
    (h : payloadOk Table.v5 a L ended si st = true) (hl : voiceLentBy a L st = false)
    (hk : st.kind = .here ∨ st.kind = .voice ∨ st.kind = .challenge ∨ st.kind = .ownerState) :
    st.holder = a.sender.who := by
  unfold payloadOk at h
  have hs : Table.v5.stopsBySetting = true := rfl
  split at h <;> simp_all

theorem not_challenge_of_payloadOk {a : Act} {L : List Item} {ended : List Id} {si : SignIns}
    {st : Start} {p : Nat} (h : payloadOk Table.v5 a L ended si st = true)
    (hw : a.sender.who = .person p) (hk : st.kind = .challenge) :
    st.payload ≠ .body (.person p) := by
  intro hp
  unfold payloadOk at h
  split at h <;> simp_all

theorem fixedActs_holder (a : Act) (L : List Item)
    (hs : ∀ st ∈ a.starts, (st.kind = .here ∨ st.kind = .voice ∨ st.kind = .challenge ∨
      st.kind = .ownerState) → st.holder = a.sender.who)
    (he : ∀ e ∈ a.ends, ∀ it, find L e = some it → it.kind = .voice → it.holder = a.sender.who) :
    ∀ x ∈ fixedActsOf a L, x.2 = a.sender.who := by
  intro x hx
  unfold fixedActsOf at hx
  simp only at hx
  split at hx
  · simp at hx; rw [hx]
  · rcases List.mem_append.mp hx with hx | hx
    · obtain ⟨st, hst, hx⟩ := List.mem_filterMap.mp hx
      have hh := hs st hst
      by_cases k1 : st.kind = .here
      · simp [k1] at hx; subst hx; exact hh (Or.inl k1)
      by_cases k2 : st.kind = .voice
      · simp [k2] at hx; subst hx; exact hh (Or.inr (Or.inl k2))
      by_cases k3 : st.kind = .challenge
      · simp [k3] at hx; subst hx; exact hh (Or.inr (Or.inr (Or.inl k3)))
      by_cases k4 : st.kind = .ownerState
      · simp [k4] at hx; subst hx; exact hh (Or.inr (Or.inr (Or.inr k4)))
      simp [k1, k2, k3, k4] at hx
    · obtain ⟨e, hei, hx⟩ := List.mem_filterMap.mp hx
      cases hf : find L e with
      | none => simp [hf] at hx
      | some it =>
        simp only [hf, Option.bind_some] at hx
        by_cases k1 : it.kind = .voice
        · simp [k1] at hx; subst hx; exact he e hei it hf k1
        by_cases k2 : it.kind = .lane
        · simp [k2] at hx; subst hx; rfl
        simp [k1, k2] at hx

theorem fixedActs_any {a : Act} {L : List Item} {p : Nat} (hw : a.sender.who = .person p)
    (h : ∀ x ∈ fixedActsOf a L, x.2 = a.sender.who) :
    (fixedActsOf a L).any (fun x => FixedAct.all.contains x.1 && x.2 == .person p) = true := by
  have hall : ∀ k : FixedAct, FixedAct.all.contains k = true := by
    intro k; cases k <;> rfl
  have hne : fixedActsOf a L ≠ [] := by
    unfold fixedActsOf; simp only; split
    · simp
    · next hn => intro h0; rw [h0] at hn; exact hn rfl
  obtain ⟨x, hx⟩ := List.exists_mem_of_ne_nil _ hne
  rw [List.any_eq_true]
  exact ⟨x, hx, by simp only [hall, h x hx, hw, beq_self_eq_true, Bool.and_self]⟩

/-- The entry a taken act on the fixed path adds to `sent`. -/
def sentOf (a : Act) (L : List Item) : Sent :=
  { who := a.sender.who, ends := a.ends, before := L.length, acts := fixedActsOf a L }

theorem stops_all {S : List Item}
    (h : (ownerState S).all (fun y => y.2.stops == FixedAct.all) = true) :
    ((ownerState S).map (·.2.stops)).getD FixedAct.all = FixedAct.all := by
  cases hS : ownerState S with
  | none => rfl
  | some y => simp [hS] at h; simp [h]

theorem herAnswer_fixed : ∀ (b : BaseRecord) (l : Line) (a : Act) (p : Nat) (x : Id) (os : OwnerState),
    nextActAt Table.v5 b l a →
    ownerState l.state.started = some (x, os) → os.stops = FixedAct.all → os.voiceLent = false →
    (ownerState (step Table.v5 b l.state a).1.started).all
      (fun y => y.2.stops == FixedAct.all) = true →
    judge Table.v5 b l.state a = .taken → a.sender.who = .person p → a.place = .fixed →
    ∀ (timer : Option Nat) (now : Stamp),
      timedOut Table.v5 (step Table.v5 b l.state a).1.started (step Table.v5 b l.state a).1.sent
        timer now p = false := by
  intro b l a p x os _ hos _ hvl hst hv hw hp timer now
  rw [step_of_taken hv] at hst ⊢
  have hB := judge_taken_backed hv
  have hS := Backed_starts hB
  have hE := Backed_ends hB
  have hw' : (Table.v5.idsOf a).sender.who = .person p := by rw [idsOf_sender, hw]
  -- the pairs of the act are all hers
  have hlent : ∀ st, voiceLentBy (Table.v5.idsOf a) l.state.started st = false := by
    intro st; simp [voiceLentBy, hos, hvl]
  have hpairs := fixedActs_any (L := l.state.started) hw'
    (fixedActs_holder _ _ (fun st hst hk =>
        holder_of_payloadOk (startBacked_payloadOk (hS st hst)) (hlent st) hk)
      (fun e hei it hf hk => by
        obtain ⟨it', hf', en, hen, hok⟩ := endBacked_iff.mp (hE e hei)
        rw [hf] at hf'; cases hf'
        have hce : codeEnders Table.v5 it (Table.v5.idsOf a).sender.who = [.holder] := by
          simp [codeEnders, hk, isPiece]; rfl
        rw [hce] at hen
        simp at hen; subst hen
        simp [enderOk] at hok
        exact hok.1))
  have hsent : (l.state.take (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
      (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents)).sent =
      l.state.sent ++ [sentOf (Table.v5.idsOf a) l.state.started] := by
    simp [State.take, idsOf_place, hp, sentOf]
  have hsplit := take_started l.state (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
      (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents)
  have hmem : ∀ it ∈ (l.state.take (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
      (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents)).started,
      it ∈ l.state.started ∨ ∃ st ∈ (Table.v5.idsOf a).starts, it.toStartOf = st :=
    fun it h => (mem_take_started h).imp id (fun ⟨st, h1, h2, _⟩ => ⟨st, h1, h2⟩)
  rw [hsent]
  generalize l.state.take (Table.v5.idsOf a) (judgingPoint Table.v5 l.state a)
      (actRoot a l.state.started (b.at (judgingPoint Table.v5 l.state a).base).agents) = T
    at hst hsplit hmem ⊢
  obtain ⟨M, hM⟩ : ∃ M, T.started = l.state.started ++ M := ⟨_, hsplit⟩
  -- no start of hers is a challenge against her
  have hL : ∀ ch ∈ T.started, ch.kind = .challenge → ch.payload = .body (.person p) →
      ch ∈ l.state.started := by
    intro ch hch hk hpl
    rcases hmem ch hch with h | ⟨st, hst', hto⟩
    · exact h
    · have hk' : st.kind = .challenge := by rw [← hto]; exact hk
      have hp' : st.payload = .body (.person p) := by rw [← hto]; exact hpl
      exact absurd hp' (not_challenge_of_payloadOk (startBacked_payloadOk (hS st hst')) hw' hk')
  have hstop : ∀ ch ∈ l.state.started, stoppedBySent T.started
      (l.state.sent ++ [sentOf (Table.v5.idsOf a) l.state.started]) FixedAct.all p ch = true := by
    intro ch hch
    unfold stoppedBySent
    rw [hM, findIdx_append_of_mem _ _ _ ⟨ch, hch, by simp⟩, List.any_append]
    have hlt : l.state.started.findIdx (fun x => x.id == ch.id) < l.state.started.length :=
      List.findIdx_lt_length_of_exists ⟨ch, hch, by simp⟩
    simp only [List.any_cons, List.any_nil, Bool.or_false]
    have : (decide (l.state.started.findIdx (fun x => x.id == ch.id) <
          (sentOf (Table.v5.idsOf a) l.state.started).before) &&
        (sentOf (Table.v5.idsOf a) l.state.started).acts.any
          (fun x => FixedAct.all.contains x.1 && x.2 == .person p)) = true := by
      simp only [sentOf, hpairs, Bool.and_true]; exact decide_eq_true hlt
    rw [this, Bool.or_true]
  have key : ∀ (X : List Item) (set : Nat), (∀ y ∈ X, y ∈ T.started) →
      (openChallengesBy Table.v5 p FixedAct.all X).any
        (fun ch => ch.stamp.time + set ≤ now.time &&
          !stoppedBySent T.started (l.state.sent ++ [sentOf (Table.v5.idsOf a) l.state.started])
            FixedAct.all p ch) = false := by
    intro X set hX
    rw [List.any_eq_false]
    intro ch hch
    obtain ⟨h1, h2, h3⟩ := openChallengesBy_mem X hch
    simp [hstop ch (hL ch (hX ch h1) h2 h3)]
  cases timer with
  | none => rfl
  | some set =>
    simp only [timedOut]
    have hsb : Table.v5.stopsBySetting = true := rfl
    simp only [hsb, ite_true, stops_all hst]
    split
    · split
      · exact key _ set (fun y hy => mem_dropWhile_of hy)
      · rfl
    · exact key _ set (fun y hy => hy)

/-- Law 21 (Q4), C15: her taken act on the fixed path stops her clock, and an
act on a part leaves it as it was. Through the contract: `judge_taken_backed`,
`Backed_placed`, `Backed_starts`, `Backed_ends`, `startBacked_payloadOk`,
`endBacked_iff`, `step_of_taken`, `step_of_refused`, `take_started`,
`mem_take_started`, `idsOf_place`, `idsOf_sender`. -/
theorem herAnswerStopsHerClock : Machine.Laws.herAnswerStopsHerClock :=
  ⟨herAnswer_fixed, herAnswer_part⟩

end Machine.Proofs.Ed3.D_Owners_Part32
