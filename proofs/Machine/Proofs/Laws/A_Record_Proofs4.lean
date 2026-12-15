import Machine.Proofs.Laws.A_Record_Proofs3

/-!
# Section A (the record, laws 1 to 4): proofs, fourth file

`aVerdictReadsOnlyThePersonsItNames` (law 3), said of a state that a lane
reaches from its empty line.

The first try's plan (`R3/sections/A_Record-prove.md`), with the lemmas of
`A_Record_Proofs3.lean`, and one invariant of a reached state: **no ownership
sits at a part** (`NoOwnPart`). A taken ownership is placed, and it does not
hang (it lasts `.once`, so `startBacked` asks `!st.hangs`): it sits where its
kind sits, the fixed path.

With it, an act on a part reads no person: a voice on a part can be placed
only by hanging on an item at that part, and its payload asks that this item
be an ownership, so its `startBacked` is false under every record; a kind
started by its own key sits in a person's record, not on a part; an
ownership or a lane cannot be started there at all, so the refuser reads
neither her standing nor her keys nor the policy on making lanes. Any other
act reads only the persons it names (the old `ADPersons` proof, on the frozen
core). Of the base's agents and of the sender's rights to make lanes it reads
what the statement lets the two records share (`draftStanding`, `viewOf`).
-/

namespace Machine.Proofs.Laws.AR4
open Machine Machine.Proofs.Laws.AR3

/-! ## Facts of `Table.v3` -/

theorem admits_part {s : Sits} {n : Nat} (h : s.admits (.part n) = true) :
    s = .part ∨ s = .anywhere := by
  cases s <;> simp_all [Sits.admits]

theorem ownership_v3 : (Table.v3.entry .ownership).sits = .fixed ∧
    (Table.v3.entry .ownership).lasts ≠ .whileSource := by decide

theorem lane_v3 : (Table.v3.entry .lane).sits ≠ .part ∧ (Table.v3.entry .lane).sits ≠ .anywhere ∧
    (Table.v3.entry .lane).lasts ≠ .whileSource := by decide

theorem voice_v3 : (Table.v3.entry .voice).sits ≠ .part ∧
    (Table.v3.entry .voice).sits ≠ .anywhere := by decide

theorem ownKey_v3 (k : Kind) (h : codeStarter Table.v3 k (Table.v3.entry k).startedBy = .ownKey) :
    (Table.v3.entry k).sits = .person := by
  revert h; cases k <;> decide

/-! ## What `placed`, `startBacked`, `Backed` and `judge` give -/

theorem placed_start {t : Table} {a : Act} {started : List Item} (hp : placed t a started = true)
    {st : Start} (hst : st ∈ a.starts) :
    ((t.entry st.kind).sits.admits a.place ||
        (st.hangs && st.src.any (fun j => (find started j).any (·.place == a.place)))) = true ∧
      ((t.entry st.kind).sits != .person ||
        a.place.owner? == some (if st.holder.isPerson then st.holder else a.sender.who)) = true := by
  unfold placed at hp
  rw [Bool.and_eq_true, List.all_eq_true] at hp
  have := hp.1 st hst
  rw [Bool.and_eq_true] at this
  exact this

theorem startBacked_hangs {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    (h : startBacked t a started sent ended now si st outside = true) (hh : st.hangs = true) :
    (t.entry st.kind).lasts = .whileSource := by
  revert h
  simp only [startBacked]
  cases (t.entry st.kind).lasts <;> simp [hh]

theorem backed_parts {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {t : Table} {outside : List Id}
    (h : Backed a started sent ended now si t outside = true) :
    placed t a started = true ∧
      ∀ st ∈ a.starts, startBacked t a started sent ended now si st outside = true := by
  unfold Backed at h
  simp only [Bool.and_eq_true, List.all_eq_true] at h
  exact ⟨h.1.1.1.1.1.1.1, h.1.2⟩

/-- A start of a backed act that hangs lasts while its source does. -/
theorem backed_hangs {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {t : Table} {outside : List Id}
    (h : Backed a started sent ended now si t outside = true) {st : Start} (hst : st ∈ a.starts)
    (hh : st.hangs = true) : (t.entry st.kind).lasts = .whileSource :=
  startBacked_hangs ((backed_parts h).2 st hst) hh

theorem judge_taken {base : BaseRecord} {s : State} {a : Act}
    (h : judge Table.v3 base s a = .taken) :
    ∃ si outside, Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) si Table.v3
      outside = true := by
  rw [judge_v3] at h
  simp only [judgeWith] at h
  generalize hB : Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a)
    (policyFor base s a).toSignIns Table.v3
    (if Table.v3.lanesAreMade then draftStanding (policyFor base s a) s a else []) = b at h
  cases b
  · have hl : Table.v3.lanesAreMade = true := by decide
    simp [hl] at h
    split at h <;> cases h
  · exact ⟨_, _, hB⟩

theorem answer_taken {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (h : l.answer t base a = .judged .taken) : judge t base l.state a = .taken := by
  unfold Line.answer at h
  repeat' (split at h)
  all_goals simp_all

/-! ## The invariant: no ownership sits at a part -/

def NoOwnPart (s : State) : Prop :=
  ∀ it ∈ s.started, it.kind = .ownership → it.place = .fixed

theorem take_inv {s : State} {a : Act} {now : Stamp} {root : Party} (hi : NoOwnPart s)
    (hb : ∃ si outside, Backed a s.started s.sent s.ended now si Table.v3 outside = true) :
    NoOwnPart (s.take a now root) := by
  obtain ⟨si, outside, hb⟩ := hb
  intro it hit hk
  simp only [State.take, List.mem_append, List.mem_map] at hit
  rcases hit with hit | ⟨st, hst, rfl⟩
  · exact hi it hit hk
  · simp only at hk ⊢
    have hp := (placed_start (backed_parts hb).1 hst).1
    cases hh : st.hangs
    · rw [hh, hk, ownership_v3.1] at hp
      cases hq : a.place <;> simp_all [Sits.admits]
    · exact absurd (hk ▸ backed_hangs hb hst hh) ownership_v3.2

theorem lineStep_inv {base : BaseRecord} {l : Line} {a : Act} (hi : NoOwnPart l.state) :
    NoOwnPart (Line.step Table.v3 base l a).state := by
  unfold Line.step
  split
  · rename_i v hv
    simp only
    split
    · rename_i hvt
      have : v = .taken := by simpa using hvt
      subst this
      obtain ⟨si, outside, hb⟩ := judge_taken (answer_taken hv)
      exact take_inv hi ⟨si, outside, hb⟩
    · exact hi
  · exact hi

theorem run_inv (base : BaseRecord) (h : List Act) :
    NoOwnPart (run Table.v3 base {} h).state := by
  unfold run
  suffices ∀ l : Line, NoOwnPart l.state → NoOwnPart (h.foldl (Line.step Table.v3 base) l).state by
    exact this _ (fun it hit => by simp at hit)
  induction h with
  | nil => exact fun l hl => hl
  | cons a h ih => exact fun l hl => ih _ (lineStep_inv hl)

/-! ## An act on a part, in a reached state -/

/-- A voice that is placed on a part, in a state where no ownership sits at a
part, is not backed, whatever the base says of its sender. -/
theorem voice_part_false {a : Act} {s : State} {n : Nat} (hi : NoOwnPart s)
    (hn : a.place = .part n) (hp : placed Table.v3 a s.started = true) {st : Start}
    (hst : st ∈ a.starts) (hk : st.kind = .voice) (si : SignIns) :
    payloadOk Table.v3 a s.started s.ended si st = false := by
  have h1 := (placed_start hp hst).1
  rw [hk, hn] at h1
  have hnot : (Table.v3.entry .voice).sits.admits (.part n) = false := by
    cases hs : (Table.v3.entry .voice).sits with
    | part => exact absurd hs voice_v3.1
    | anywhere => exact absurd hs voice_v3.2
    | _ => rfl
  rw [hnot, Bool.false_or, Bool.and_eq_true] at h1
  obtain ⟨-, hsrc⟩ := h1
  obtain ⟨j, hj, hj2⟩ := (Option.any_eq_true _ _).1 hsrc
  obtain ⟨it, hit, hpl⟩ := (Option.any_eq_true _ _).1 hj2
  have hfind := hit
  unfold find at hit
  have hmem : it ∈ s.started := List.mem_of_find?_eq_some hit
  have hpl' : it.place = .part n := by simpa using hpl
  have hko : it.kind ≠ .ownership := fun hko => by
    have := hi it hmem hko
    rw [hpl'] at this
    cases this
  unfold payloadOk
  rw [hk]
  cases hpay : st.payload with
  | body b => rfl
  | names c u =>
    have hko' : (it.kind == Kind.ownership) = false := by simpa using hko
    simp only [hj, Option.bind_some, hfind, Option.any_some, hko', Bool.false_and, Bool.and_false]

theorem startBacked_voice_part {a : Act} {s : State} {n : Nat} (hi : NoOwnPart s)
    (hn : a.place = .part n) (hp : placed Table.v3 a s.started = true) {st : Start}
    (hst : st ∈ a.starts) (hk : st.kind = .voice) (si : SignIns) (now : Stamp)
    (outside : List Id) :
    startBacked Table.v3 a s.started s.sent s.ended now si st outside = false := by
  have := voice_part_false hi hn hp hst hk si
  simp only [startBacked, this, Bool.and_false, Bool.false_and]

/-- On a part, a backed act starts no ownership and no lane. -/
theorem part_backed_starts {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {outside : List Id} {n : Nat} (hn : a.place = .part n)
    (h : Backed a started sent ended now si Table.v3 outside = true) :
    ∀ st ∈ a.starts, st.kind ≠ .ownership ∧ st.kind ≠ .lane := by
  intro st hst
  have hp := (placed_start (backed_parts h).1 hst).1
  rw [hn] at hp
  constructor
  · intro hk
    cases hh : st.hangs
    · rw [hh, hk, ownership_v3.1] at hp
      simp [Sits.admits] at hp
    · exact ownership_v3.2 (hk ▸ backed_hangs h hst hh)
  · intro hk
    cases hh : st.hangs
    · rw [hh, Bool.false_and, Bool.or_false, hk] at hp
      rcases admits_part hp with e | e
      · exact lane_v3.1 e
      · exact lane_v3.2.1 e
    · exact lane_v3.2.2 (hk ▸ backed_hangs h hst hh)

/-! ## Congruences on the frozen core -/

theorem backed_congr2 {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si si' : SignIns} {t : Table} {outside : List Id}
    (hw : si.ways = si'.ways)
    (hs : placed t a started = true →
      (mustSign t a started = true → signed a si = signed a si') ∧
      ((t.signFixed && onKeys a started && holdsKey a.sender.who started ended) = true →
        signed a si = signed a si') ∧
      ∀ st ∈ a.starts, startBacked t a started sent ended now si st outside =
        startBacked t a started sent ended now si' st outside) :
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
      exact forall₂_congr fun st hst => by rw [h3 st hst]
    rw [e3, e3', e4]

/-- The refuser's ownership test, one start. -/
def ownOk (pol : Policy) (o : Open) (os : List OwnerState) (st : Start) : Bool :=
  st.kind != .ownership ||
    (match st.holder with
     | .person p =>
       pol.signedIn.contains p &&
         (!(o == .base || os.any (·.signatures)) || pol.keys.any (fun k => k.1 == p))
     | _ => false)

/-- The refuser, with what it reads of the persons and of the policy on making
lanes given as two values. -/
def refuserW (a : Act) (v : View) (o : Open) (level : Nat) (c : Code) (cap : Option Nat)
    (gr : List Rule) (own mk : Bool) : Option Why :=
  let os := if c.eachStart then statesOf a else (startsState a).toList
  if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then some .code
  else if c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty then some .code
  else if c.eachStart && !oncePerSlot a then some .code
  else if !os.all (lawfulState c) then some .code
  else if !own then some .code
  else if mk then some .policy
  else if o == .closed && 1 ≤ level then some .close
  else if 2 ≤ level &&
      (match a.place with
       | .part _ => true
       | _ => false) &&
      (match limitInForce v.limit cap with
       | some n => n < v.count + a.starts.length
       | none => false) then some .limit
  else if 3 ≤ level && a.starts.any (fun st =>
      st.kind == .row &&
        (v.rules.any (fun r => r.objects c.rulesBySee st v.rows) ||
          gr.any (fun r =>
            r.objects c.rulesBySee st (if c.globalByAct then none else v.rows)))) then
    some .rule
  else none

theorem refuser_eq (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) :
    refuser a v o pol level c =
      refuserW a v o level c pol.cap pol.globalRules
        (a.starts.all (ownOk pol o (if c.eachStart then statesOf a else (startsState a).toList)))
        (o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a) := rfl

theorem draft_congr {pol pol' : Policy} {s : State} {a : Act}
    (h : pol.makers.filter (fun m => m.2.1 == a.sender.who) =
      pol'.makers.filter (fun m => m.2.1 == a.sender.who)) :
    draftStanding pol s a = draftStanding pol' s a := by
  unfold draftStanding
  split
  · rename_i first _ os n _ _ hw
    rw [hw] at h
    split
    · have e : ∀ l : List (Id × Party × Nat),
          l.filter (fun m => m.2.1 == .agent n && os.seats.any (fun seat => seat.person == m.2.2)) =
            (l.filter (fun m => m.2.1 == .agent n)).filter
              (fun m => os.seats.any (fun seat => seat.person == m.2.2)) := by
        intro l
        rw [List.filter_filter]
        congr 1
        funext m
        exact Bool.and_comm _ _
      rw [e, e, h]
    · rfl
  · rfl

end Machine.Proofs.Laws.AR4

namespace Machine.Proofs.Laws
open Machine Machine.Proofs.Laws.AR3 Machine.Proofs.Laws.AR4

theorem mem_persons_sender {a : Act} {p : Nat} (h : a.sender.who = .person p) : p ∈ a.persons := by
  simp [Act.persons, h]

theorem mem_persons_owner {a : Act} {st : Start} (hst : st ∈ a.starts) (hk : st.kind = .ownership)
    {p : Nat} (h : st.holder = .person p) : p ∈ a.persons := by
  unfold Act.persons
  refine List.mem_append_left _ (List.mem_append_right _ (List.mem_filterMap.2 ⟨st, hst, ?_⟩))
  simp [hk, h]

theorem mem_persons_seat {a : Act} {os : OwnerState} (hos : os ∈ statesOf a) {x : Seat}
    (hx : x ∈ os.seats) : x.person ∈ a.persons := by
  unfold Act.persons
  exact List.mem_append_right _ (List.mem_flatMap.2 ⟨os, hos, List.mem_map.2 ⟨x, hx, rfl⟩⟩)

/-- Law 3. -/
theorem aVerdictReadsOnlyThePersonsItNames :
    Machine.Laws.aVerdictReadsOnlyThePersonsItNames := by
  intro b₀ base base' h a s hsame hag hmk
  have hi : NoOwnPart s := run_inv b₀ h
  clear_value s
  rw [judge_v3, judge_v3]
  generalize policyFor base s a = pol at *
  generalize policyFor base' s a = pol' at *
  obtain ⟨hw, hml, hcap, hg, hlb, hps⟩ := hsame
  have hout := draft_congr (s := s) hmk
  unfold judgeWith
  simp only [refuser_eq]
  rw [hout, hag, hcap, hg]
  by_cases hpart : a.place.isPart = true
  · -- an act on a part reads no person
    obtain ⟨n, hn⟩ : ∃ n, a.place = .part n := by
      cases hq : a.place with
      | part n => exact ⟨n, rfl⟩
      | _ => rw [hq] at hpart; cases hpart
    have hB : Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) pol.toSignIns Table.v3
          (if Table.v3.lanesAreMade then draftStanding pol' s a else []) =
        Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) pol'.toSignIns Table.v3
          (if Table.v3.lanesAreMade then draftStanding pol' s a else []) := by
      refine backed_congr2 hw fun hp => ⟨fun hm => ?_, fun hm => ?_, fun st hst => ?_⟩
      · simp [mustSign, hn] at hm
      · simp [onKeys, hn] at hm
      · by_cases hv : st.kind = .voice
        · rw [startBacked_voice_part hi hn hp hst hv, startBacked_voice_part hi hn hp hst hv]
        · by_cases hok : codeStarter Table.v3 st.kind (Table.v3.entry st.kind).startedBy = .ownKey
          · have h2 := (placed_start hp hst).2
            rw [ownKey_v3 _ hok, hn] at h2
            simp [Place.owner?] at h2
          · exact startBacked_congr hml hag fun hk => (hk.elim hv hok).elim
    rw [hB]
    by_cases hbv : Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) pol'.toSignIns
        Table.v3 (draftStanding pol' s a) = true
    · have hns := part_backed_starts hn hbv
      have hown : ∀ q : Policy, ∀ o os,
          a.starts.all (ownOk q o os) = true := by
        intro q o os
        rw [List.all_eq_true]
        intro st hst
        simp [ownOk, (hns st hst).1]
      have hlane : a.starts.any (fun st => st.kind == .lane) = false := by
        rw [Bool.eq_false_iff]
        intro hl
        obtain ⟨st, hst, hk⟩ := List.any_eq_true.1 hl
        exact (hns st hst).2 (by simpa using hk)
      rw [hown pol, hown pol', hlane]
      simp only [Bool.and_false, Bool.false_and]
    · have hl : Table.v3.lanesAreMade = true := by decide
      have hbv' : Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) pol'.toSignIns
          Table.v3 (draftStanding pol' s a) = false := by simpa using hbv
      simp [hl, hbv']
  · -- any other act reads the persons it names
    have hin : ∀ p, p ∈ a.persons → p ∈ (if a.place.isPart then [] else a.persons) := by
      intro p hp; simp [hpart, hp]
    have hsig : signed a pol.toSignIns = signed a pol'.toSignIns := by
      unfold signed
      cases hwho : a.sender.who with
      | person p =>
        cases hkey : a.sender.key with
        | none => rfl
        | some k => exact contains_of_filter (hps p (hin p (mem_persons_sender hwho))).2.1 k
      | _ => rfl
    have hB : ∀ outside, Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a)
          pol.toSignIns Table.v3 outside =
        Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a) pol'.toSignIns Table.v3
          outside := fun outside =>
      backed_congr2 hw fun _ => ⟨fun _ => hsig, fun _ => hsig,
        fun st _ => startBacked_congr hml hag fun _ => hsig⟩
    have hA : ∀ o os, a.starts.all (ownOk pol o os) = a.starts.all (ownOk pol' o os) := by
      intro o os
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun st hst => ?_
      by_cases hk : st.kind = .ownership
      · cases hh : st.holder with
        | person p =>
          obtain ⟨h1, h2, -⟩ := hps p (hin p (mem_persons_owner hst hk hh))
          simp only [ownOk, hk, hh, h1, any_of_filter h2]
        | _ => simp [ownOk, hk, hh]
      · simp [ownOk, hk]
    have hM : mayMake pol a = mayMake pol' a := by
      unfold mayMake
      rw [Bool.eq_iff_iff, List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun os hos => ?_
      rw [List.all_eq_true, List.all_eq_true]
      refine forall₂_congr fun x hx => ?_
      obtain ⟨h1, -, h3⟩ := hps x.person (hin _ (mem_persons_seat hos hx))
      have hs1 : (pol.makers.map (·.2)).contains (a.sender.who, x.person) =
          (pol'.makers.map (·.2)).contains (a.sender.who, x.person) := makers_of_filter h3 _
      have hs2 : (pol.makers.map (·.2)).contains (.person x.person, x.person) =
          (pol'.makers.map (·.2)).contains (.person x.person, x.person) := makers_of_filter h3 _
      rw [hs1, hs2, h1, hlb]
    rw [hB, hA, hM]

end Machine.Proofs.Laws
