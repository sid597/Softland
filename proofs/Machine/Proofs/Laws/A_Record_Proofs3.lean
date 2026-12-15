import Machine.Laws.A_Record

/-!
# Section A (the record, laws 1 to 4): proofs, third file

Not closed: `aVerdictReadsOnlyThePersonsItNames`. This file holds only the
congruence lemmas that build toward it (`judgeWith`, `payloadOk_congr`,
`startBacked_congr`, `backed_congr`, filter lemmas); the theorem is left for
the next session (see `R3/sections/A_Record-prove.md`).
-/

namespace Machine.Proofs.Laws.AR3
open Machine

def judgeWith (s : State) (a : Act) (pol : Policy) : Verdict :=
  let now := judgingPoint Table.v3 s a
  let outside := if Table.v3.lanesAreMade then draftStanding pol s a else []
  if !liveWith Table.v3.staleInLive a s.started s.ended outside ||
      (Table.v3.hiddenIsMissing &&
        !a.ends.all (fun e => (find s.started e).all (seesItem s a.sender.who))) then
    .refused .live
  else if !Backed a s.started s.sent s.ended now pol.toSignIns Table.v3 outside then
    .refused (if placed Table.v3 a s.started then .backed else .code)
  else
    match refuser a (viewOf Table.v3 s a pol.agents) (openFor Table.v3 s) pol
      (levelAt Table.v3 s now a) Table.v3.code with
    | some w => .refused w
    | none => .taken

theorem judge_v3 (base : BaseRecord) (s : State) (a : Act) :
    judge Table.v3 base s a = judgeWith s a (policyFor base s a) := rfl

theorem payloadOk_congr {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si si' : SignIns} {st : Start} (h : st.kind = .voice → signed a si = signed a si') :
    payloadOk t a started ended si st = payloadOk t a started ended si' st := by
  by_cases hk : st.kind = .voice
  · unfold payloadOk
    rw [h hk]
  · unfold payloadOk
    cases hk' : st.kind <;> cases hpl : st.payload with
    | body b => cases b <;> first | rfl | exact absurd hk' hk
    | names c u => first | rfl | exact absurd hk' hk

theorem startBacked_congr {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si si' : SignIns} {st : Start} {outside : List Id}
    (hml : si.maxLends = si'.maxLends) (hag : si.agents = si'.agents)
    (h : st.kind = .voice ∨ codeStarter t st.kind (t.entry st.kind).startedBy = .ownKey →
      signed a si = signed a si') :
    startBacked t a started sent ended now si st outside =
      startBacked t a started sent ended now si' st outside := by
  have hp := payloadOk_congr (t := t) (started := started) (ended := ended) (st := st)
    (fun hk => h (.inl hk))
  dsimp only [startBacked]
  rw [hp]
  cases hsb : codeStarter t st.kind (t.entry st.kind).startedBy
  all_goals first | rfl | (simp only [hml, hag]; done) | (simp only [hml, hag, h (.inr hsb)]; done)

theorem backed_congr {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si si' : SignIns} {t : Table} {outside : List Id}
    (hw : si.ways = si'.ways) (hml : si.maxLends = si'.maxLends) (hag : si.agents = si'.agents)
    (hs : placed t a started = true →
      (mustSign t a started = true → signed a si = signed a si') ∧
      ((t.signFixed && onKeys a started && holdsKey a.sender.who started ended) = true →
        signed a si = signed a si') ∧
      ∀ st ∈ a.starts, st.kind = .voice ∨ codeStarter t st.kind (t.entry st.kind).startedBy = .ownKey →
        signed a si = signed a si') :
    Backed a started sent ended now si t outside = Backed a started sent ended now si' t outside := by
  unfold Backed
  cases hp : placed t a started
  · simp
  · obtain ⟨h1, h2, h3⟩ := hs hp
    rw [hw]
    have e3 : (!mustSign t a started || signed a si) = (!mustSign t a started || signed a si') := by
      cases hm : mustSign t a started
      · rfl
      · simp [h1 hm]
    have e3' : (!(t.signFixed && onKeys a started && holdsKey a.sender.who started ended) || signed a si) =
        (!(t.signFixed && onKeys a started && holdsKey a.sender.who started ended) || signed a si') := by
      cases hm : (t.signFixed && onKeys a started && holdsKey a.sender.who started ended)
      · rfl
      · simp [h2 hm]
    have e4 : a.starts.all (fun st => startBacked t a started sent ended now si st outside) =
        a.starts.all (fun st => startBacked t a started sent ended now si' st outside) := by
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      exact forall₂_congr fun st hst => by rw [startBacked_congr hml hag (h3 st hst)]
    rw [e3, e3', e4]

theorem contains_of_filter {l l' : List (Nat × Nat)} {p : Nat}
    (h : l.filter (fun k => k.1 == p) = l'.filter (fun k => k.1 == p)) (k : Nat) :
    l.contains (p, k) = l'.contains (p, k) := by
  have e : ∀ m : List (Nat × Nat), m.contains (p, k) = (m.filter (fun k => k.1 == p)).contains (p, k) := by
    intro m
    rw [Bool.eq_iff_iff]
    simp
  rw [e l, e l', h]

theorem any_of_filter {l l' : List (Nat × Nat)} {p : Nat}
    (h : l.filter (fun k => k.1 == p) = l'.filter (fun k => k.1 == p)) :
    l.any (fun k => k.1 == p) = l'.any (fun k => k.1 == p) := by
  have e : ∀ m : List (Nat × Nat), m.any (fun k => k.1 == p) = !(m.filter (fun k => k.1 == p)).isEmpty := by
    intro m
    rw [Bool.eq_iff_iff]
    simp [List.isEmpty_iff, List.filter_eq_nil_iff]
  rw [e l, e l', h]

theorem makers_of_filter {l l' : List (Id × Party × Nat)} {p : Nat}
    (h : l.filter (fun m => m.2.2 == p) = l'.filter (fun m => m.2.2 == p)) (w : Party) :
    (l.map (·.2)).contains (w, p) = (l'.map (·.2)).contains (w, p) := by
  have e : ∀ m : List (Id × Party × Nat), (m.map (·.2)).contains (w, p) =
      ((m.filter (fun m => m.2.2 == p)).map (·.2)).contains (w, p) := by
    intro m
    rw [Bool.eq_iff_iff]
    simp only [List.contains_iff_mem, List.mem_map, List.mem_filter, beq_iff_eq]
    constructor
    · rintro ⟨x, hx, hxe⟩; exact ⟨x, ⟨hx, by rw [hxe]⟩, hxe⟩
    · rintro ⟨x, ⟨hx, _⟩, hxe⟩; exact ⟨x, hx, hxe⟩
  rw [e l, e l', h]

end Machine.Proofs.Laws.AR3
