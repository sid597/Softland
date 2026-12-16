import Machine.Proofs.Chains
import Machine.Pairs

/-!
# Item 4: the floor

The six statements of `MACHINE.md` §16 item 4: what nothing may refuse, the
level-0 lemma, and one counterexample for each hypothesis it would not hold
without. The counterexamples are the histories of `Machine/Pairs.lean`.
-/

namespace Machine.Proofs
open Machine

/-! ## Levels -/

theorem le_foldl_max : ∀ (ns : List Nat) (k : Nat),
    k ≤ ns.foldl max k ∧ ∀ n ∈ ns, n ≤ ns.foldl max k
  | [], k => ⟨Nat.le_refl k, fun _ h => by cases h⟩
  | m :: ns, k => by
    obtain ⟨h1, h2⟩ := le_foldl_max ns (max k m)
    rw [List.foldl_cons]
    refine ⟨Nat.le_trans (Nat.le_max_left k m) h1, fun n hn => ?_⟩
    rcases List.mem_cons.1 hn with rfl | hn
    · exact Nat.le_trans (Nat.le_max_right k n) h1
    · exact h2 n hn

theorem le_maxOf {ns : List Nat} {n : Nat} (h : n ∈ ns) : n ≤ maxOf ns :=
  (le_foldl_max ns 0).2 n h

/-- The level of an act is at least that of each thing it starts. -/
theorem start_level {t : Table} {started : List Item} {a : Act} {st : Start} {n : Nat}
    (hst : st ∈ a.starts) (hl : (t.entry st.kind).level = .is n) : n ≤ a.level t started := by
  refine le_maxOf (List.mem_append_left _ (List.mem_map.2 ⟨st, hst, ?_⟩))
  simp [hl]

/-- The level of an act is at least that of each thing it ends. -/
theorem end_level {t : Table} {started : List Item} {a : Act} {e : Id}
    (he : e ∈ a.ends) : endLevel t started e ≤ a.level t started :=
  le_maxOf (List.mem_append_right _ (List.mem_map.2 ⟨e, he, rfl⟩))

theorem entry_owner {t : Table} (ht : t ∈ Two) :
    (t.entry .ownerState).level = .is 1 ∧ (t.entry .ownership).level = .is 1 ∧
      (t.entry .ownership).endLevel = 1 ∧ (t.countHeld = true ∨ t.countHeld = false) ∧
      (t.entry .lane).level = .is 1 ∧ (t.entry .lane).endLevel = 1 := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl <;>
    exact ⟨rfl, rfl, rfl, by cases h : Table.countHeld _ <;> simp, rfl, rfl⟩

/-! ## The refusers, taken apart -/

theorem ite_some_none {α : Type} {c : Prop} [Decidable c] {x : α} {e : Option α} :
    (if c then some x else e) = none ↔ ¬ c ∧ e = none := by
  split <;> simp [*]

/-- Whether a rule of the part or of the base refuses a row of the act. -/
def ruled (a : Act) (v : View) (pol : Policy) (c : Code) : Bool :=
  a.starts.any (fun st =>
    st.kind == .row &&
      (v.rules.any (fun r => r.objects c.rulesBySee st v.rows) ||
        pol.globalRules.any (fun r =>
          r.objects c.rulesBySee st (if c.globalByAct then none else v.rows))))

/-- The owner states that the code checks. -/
def checkedStates (c : Code) (a : Act) : List OwnerState :=
  if c.eachStart then statesOf a else (startsState a).toList

/-- Law 16 on each owner the act adds. -/
def addsOwners (c : Code) (a : Act) (o : Open) (pol : Policy) : Bool :=
  a.starts.all (fun st =>
    st.kind != .ownership ||
      (match st.holder with
       | .person p =>
         (pol.signedIn.contains p || (pol.deployOpen && pol.firstOwner == some (.person p))) &&
           (!(o == .base || (checkedStates c a).any (·.signatures)) ||
             pol.keys.any (fun k => k.1 == p))
       | _ => false))

theorem refuser_none_iff {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat}
    {c : Code} : refuser a v o pol level c = none ↔
      a.starts.length + a.ends.length + a.standsOn.length ≤ c.maxAct ∧
      (c.refuseEmpty = true → a.starts ≠ [] ∨ a.ends ≠ []) ∧
      (c.eachStart = true → oncePerSlot a = true) ∧
      (checkedStates c a).all (lawfulState c) = true ∧
      addsOwners c a o pol = true ∧
      (o = .unmade → a.starts.any (fun st => st.kind == .lane) = true → mayMake pol a = true) ∧
      (o = .closed → level = 0) ∧
      (2 ≤ level → (match a.place with | .part _ => true | _ => false) = true →
        ∀ n, limitInForce v.limit pol.cap = some n →
          v.count + (a.starts.filter (fun st => st.kind.counted)).length ≤ n) ∧
      (3 ≤ level → ruled a v pol c = false) := by
  have e : refuser a v o pol level c =
      if c.maxAct < a.starts.length + a.ends.length + a.standsOn.length then some .code
      else if c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty then some .code
      else if c.eachStart && !oncePerSlot a then some .code
      else if !(checkedStates c a).all (lawfulState c) then some .code
      else if !addsOwners c a o pol then some .code
      else if o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a then
        some .policy
      else if o == .closed && 1 ≤ level then some .close
      else if 2 ≤ level &&
          (match a.place with
           | .part _ => true
           | _ => false) &&
          (match limitInForce v.limit pol.cap with
           | some n => n < v.count + (a.starts.filter (fun st => st.kind.counted)).length
           | none => false) then some .limit
      else if 3 ≤ level && ruled a v pol c then some .rule
      else none := rfl
  rw [e]
  simp only [ite_some_none, Nat.not_lt]
  refine and_congr Iff.rfl (and_congr ?_ (and_congr (by simp) (and_congr (by simp)
    (and_congr (by simp) (and_congr ?_ (and_congr ?_ (and_congr ?_ (by simp))))))))
  · cases c.refuseEmpty <;> cases ha : a.starts <;> cases hb : a.ends <;> simp
  · cases o <;> simp
  · by_cases ho : o = .closed <;> by_cases hl : level = 0 <;> simp [ho, hl] <;> omega
  · cases a.place <;> cases limitInForce v.limit pol.cap <;> simp

/-! ## Must take -/

theorem no_owner_start {t : Table} (ht : t ∈ Two)
    {started : List Item} {a : Act} (h : a.level t started = 0) :
    ∀ st ∈ a.starts, st.kind ≠ .ownerState ∧ st.kind ≠ .ownership ∧ st.kind ≠ .lane := by
  obtain ⟨e1, e2, -, -, e5, -⟩ := entry_owner ht
  intro st hst
  refine ⟨fun hk => ?_, fun hk => ?_, fun hk => ?_⟩
  · have := start_level (t := t) (started := started) (n := 1) hst (by rw [hk]; exact e1)
    omega
  · have := start_level (t := t) (started := started) (n := 1) hst (by rw [hk]; exact e2)
    omega
  · have := start_level (t := t) (started := started) (n := 1) hst (by rw [hk]; exact e5)
    omega

/-- Every kind that sits in a slot has a level of at least 1. -/
theorem no_slot_start {t : Table} (ht : t ∈ Two)
    {started : List Item} {sent : List Sent} {ended : List Id} {outside : List Id} {roots : List (Id × Nat)} {now : Stamp}
    {si : SignIns} {a : Act}
    (h : a.level t started = 0) (hb : Backed a started sent ended now si t outside roots = true) :
    ∀ st ∈ a.starts, st.slot = none := by
  intro st hst
  have h2 := (startBacked_parts ((backed_parts hb).2.1 st hst)).1
  cases hs : st.slot with
  | none => rfl
  | some sl =>
    have hl : (t.entry st.kind).lasts = .untilReplaced := by
      cases hc : (t.entry st.kind).lasts <;> simp [hc, hs] at h2 ⊢
    have key : (t.entry st.kind).lasts = .untilReplaced →
        (t.entry st.kind).level = .is 1 ∨ (t.entry st.kind).level = .is 3 := by
      simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
      rcases ht with rfl | rfl <;> cases st.kind <;> decide
    rcases key hl with hk | hk <;>
      have := start_level (started := started) hst hk <;> omega

/-- The level the refusers are given is 0 where the act's own level is. -/
theorem levelAt_zero {t : Table} {s : State} {now : Stamp} {a : Act}
    (h : a.level t s.started = 0) : levelAt t s now a = 0 := by
  unfold levelAt
  split <;> simp [h]

/-! `Machine.mustTake` (laws 19, 20, 21) is not proved on the frozen core: it is
listed as stuck in `Check.lean`. `judge` now also asks `hiddenBad t s a = false`
(law 36, `hiddenIsMissing` on in `Table.v3`): each id the act ends must be one
its sender sees. The statement's hypotheses (live, backed, level 0) do not
obviously give it: an end backed by `.giverByName` reads only that the giver's
source item was hers, where `seesItem` asks that it still stand. The proof of
run 2, kept below for the next try, gave the other three parts.

    refine judge_taken_iff.2 ⟨⟨h1, h2, refuser_none_iff.2 ?_⟩, ?hidden⟩
    -- with `outsideOf` read as `[]`, or the hypotheses widened by monotonicity
    -- in `outside` (liveWith and startBacked only gain from more of it)
    ...as in run 2 (commit d7a609cc, this file)
-/

/-! ## The level-0 lemma

Where fewer ids are ended, every check that passed still passes. The one that
could turn is the account of seats in an owner act, and it reads only
ownerships, which no act of level 0 ends. On `Table.v3` a second could: a
person's further key, where "first" means "while she holds none" (**P15**).
The table reads "first" as "first ever", and that reads no ended id. -/

theorem live_of_more_ended {m : Stale} {a : Act} {started : List Item} {ended es : List Id}
    {outside : List Id}
    (h : liveWith m a started (ended ++ es) outside = true) :
    liveWith m a started ended outside = true := by
  simp only [liveWith, Bool.and_eq_true, List.all_eq_true] at h ⊢
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
  refine ⟨⟨⟨⟨h1, h2⟩, fun e he => ⟨(h3 e he).1, ?_⟩⟩, fun i hi => ?_⟩, h5⟩
  · have := (h3 e he).2
    simp only [Bool.not_eq_true', List.contains_eq_mem, List.mem_append, decide_eq_false_iff_not,
      not_or] at this ⊢
    exact this.1
  · have := h4 i hi
    simp only [Bool.or_eq_true, Bool.and_eq_true] at this ⊢
    rcases this with h | ⟨⟨h, h'⟩, h''⟩
    · exact .inl h
    · exact .inr ⟨⟨stands_of_more_ended h, h'⟩, h''⟩

/-! `Machine.theLevelZeroLemma` is not proved on the frozen core: it is listed as
stuck in `Check.lean`. Three things it did not have to carry in run 2 now
change between the state before the end `e` and the state after it:
- `sent` (law 21, fourth pass): an `e` on the fixed path adds an entry, which
  can stop a clock (`stoppedBySent`); `timedOut`, `bySilence`, `tBacked` and
  `restsOnSilence` (so `levelAt`) read it. More entries only stop clocks, so
  each should be monotone the right way, but `startBacked` and `endBacked` read
  `tBacked` inside matches, and the equality `startBacked_eq` below becomes an
  implication to be proved through them.
- `holdsKey` (law 32, fourth pass, `signFixed`) reads `ended`: after `e` ends
  her key the sender holds none and an act on her keys needs no signature. On
  `aBase3` with `dropKeyS` and `addKey 800 2 14` both states refuse (the table
  reads "first key" as first ever), so no counterexample was found that way.
- `hiddenBad` (law 36) reads `ended` through `seesItem`; more ended ids only
  make it fail, the right way.
The run-2 helpers and proof, for the next try. -/

/-
theorem seatsAccount_eq {a : Act} {started : List Item} {ended es : List Id} {os : OwnerState}
    (h : ∀ it ∈ started, it.kind = .ownership → it.id ∉ es) :
    seatsAccount a started (ended ++ es) os = seatsAccount a started ended os := by
  have : started.filter (fun it => it.kind == .ownership && !(ended ++ es).contains it.id) =
      started.filter (fun it => it.kind == .ownership && !ended.contains it.id) := by
    refine List.filter_congr fun it hit => ?_
    by_cases hk : it.kind = .ownership
    · have := h it hit hk
      simp [hk, this]
    · simp [beq_eq_false_iff_ne.2 hk]
  simp only [seatsAccount, this]

theorem startBacked_eq {t : Table} {a : Act} {started : List Item} {ended es : List Id}
    {now : Stamp} {si : SignIns} {st : Start}
    (h : ∀ it ∈ started, it.kind = .ownership → it.id ∉ es)
    (hfk : t.firstKeyEver = true ∨ (t.entry st.kind).startedBy ≠ .ownKey) :
    startBacked t a started (ended ++ es) now si st = startBacked t a started ended now si st := by
  have hp : payloadOk t a started (ended ++ es) si st = payloadOk t a started ended si st := by
    unfold payloadOk
    split <;> first | rfl | exact seatsAccount_eq h
  unfold startBacked
  simp only [hp]
  cases hsb : (t.entry st.kind).startedBy <;> try rfl
  rcases hfk with hfk | hfk
  · simp [hfk]
  · exact absurd hsb hfk

theorem endBacked_of_more_ended {t : Table} {a : Act} {started : List Item}
    {ended es : List Id} {now : Stamp} {e : Id}
    (h : endBacked t a started (ended ++ es) now e = true) :
    endBacked t a started ended now e = true := by
  unfold endBacked at h ⊢
  cases hf : find started e with
  | none => simp [hf] at h
  | some it =>
    simp only [hf] at h ⊢
    obtain ⟨en, hen, h'⟩ := List.any_eq_true.1 h
    refine List.any_eq_true.2 ⟨en, hen, ?_⟩
    cases en with
    | giverById =>
      simp only [Option.any_eq_true, Bool.and_eq_true] at h' ⊢
      obtain ⟨g, hg, h1, h2⟩ := h'
      exact ⟨g, hg, h1, stands_of_more_ended h2⟩
    | giverByName =>
      simp only [Bool.and_eq_true, List.any_eq_true] at h' ⊢
      obtain ⟨h1, r, hr, ⟨h2, h3⟩, h4⟩ := h'
      exact ⟨h1, r, hr, ⟨h2, stands_of_more_ended h3⟩, h4⟩
    | _ => exact h'

theorem backed_of_more_ended {t : Table} {a : Act} {started : List Item} {ended es : List Id}
    {now : Stamp} {si : SignIns}
    (hown : ∀ it ∈ started, it.kind = .ownership → it.id ∉ es)
    (hfk : t.firstKeyEver = true ∨ ∀ k, (t.entry k).startedBy ≠ .ownKey)
    (h : Backed a started (ended ++ es) now si t = true) :
    Backed a started ended now si t = true := by
  simp only [Backed, Bool.and_eq_true, List.all_eq_true (l := a.starts),
    List.all_eq_true (l := a.ends)] at h ⊢
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  refine ⟨⟨h1, fun st hst => ?_⟩, fun e he => endBacked_of_more_ended (h3 e he)⟩
  rw [← startBacked_eq (es := es) hown (hfk.imp id (fun h => h st.kind))]
  exact h2 st hst

theorem maySee_of_more_ended {started : List Item} {ended es : List Id}
    {r r' : List (Place × Stamp)} {who : Party} {pl : Place}
    (h : maySee ⟨started, ended ++ es, r'⟩ who pl = true) :
    maySee ⟨started, ended, r⟩ who pl = true := by
  simp only [maySee, List.any_eq_true, Bool.and_eq_true] at h ⊢
  obtain ⟨it, hit, h1, h2⟩ := h
  exact ⟨it, hit, h1, stands_of_more_ended h2⟩

/-- A rule that does not object to a row of a sender who cannot see the part
does not object to it when she can (law 13). -/
theorem objects_of_blind {b : Bool} {r : Rule} {st : Start} {rows : Option (List Item)}
    (h : r.objects b st none = false) : r.objects b st rows = false := by
  cases rows with
  | none => exact h
  | some rs =>
    unfold Rule.objects at h ⊢
    cases hp : st.payload with
    | names _ _ => rfl
    | body bd =>
      cases bd with
      | row val dg bo =>
        simp only [hp] at h ⊢
        cases r with
        | valueAtMost n => simpa [Rule.actOnly, Rule.says] using h
        | rowsAtMost n => simp [Rule.actOnly, Rule.reads] at h
        | bigRowsAtMost over n =>
          simp only [Rule.actOnly, Rule.reads, hp, Bool.false_eq_true, ite_false, Bool.or_eq_false_iff,
            Bool.not_eq_false'] at h
          cases val with
          | value x => simp [Rule.says, h.2]
          | hide => rfl
          | inherit => rfl
        | stale m =>
          simp only [Rule.actOnly, Rule.reads, Bool.false_eq_true, ite_false, Bool.or_eq_false_iff,
            Bool.not_eq_false', Bool.and_eq_false_iff] at h
          simp only [Rule.says]
          cases hr : st.replaces with
          | none => rfl
          | some x =>
            rcases h.2 with h' | h'
            · simp [hr] at h'
            · have : m = .never := by simpa using h'
              subst this
              rfl
      | _ => rfl

theorem ruled_of_blind {a : Act} {v v' : View} {pol : Policy} {c : Code} (hr : v.rules = v'.rules)
    (hrows : v'.rows = v.rows ∨ v'.rows = none) (h : ruled a v' pol c = false) :
    ruled a v pol c = false := by
  rcases hrows with hrows | hrows
  · rw [← h]
    simp only [ruled, hr, hrows]
  · simp only [ruled, List.any_eq_false] at h ⊢
    intro st hst
    have := h st hst
    simp only [Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true, List.any_eq_true, not_and,
      not_or, not_exists] at this ⊢
    intro hk
    obtain ⟨h1, h2⟩ := this hk
    refine ⟨fun r hrm hro => ?_, fun r hrm hro => ?_⟩
    · rw [hr] at hrm
      have := h1 r hrm
      rw [hrows] at this
      rw [objects_of_blind (by simpa using this)] at hro
      cases hro
    · have := h2 r hrm
      cases hg : c.globalByAct
      · simp only [hg] at this hro
        rw [hrows] at this
        rw [objects_of_blind (by simpa using this)] at hro
        cases hro
      · simp only [hg] at this hro
        exact this hro

/-- Laws 19, 20. -/
theorem theLevelZeroLemma : Machine.theLevelZeroLemma := by
  intro t ht base s e a hsound hes hlev hje hjp hna hja
  apply hna
  obtain ⟨-, -, e3, e4, -, e6⟩ := entry_owner ht
  have hfk : t.firstKeyEver = true ∨ ∀ k, (t.entry k).startedBy ≠ .ownKey := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with rfl | rfl
    · exact .inl rfl
    · exact .inr fun k => by cases k <;> decide
  obtain ⟨hd, -, -, -⟩ := sound_parts hsound
  -- the state after the end
  obtain ⟨r, hs'⟩ : ∃ r, (step t base s e).1 = ⟨s.started, s.ended ++ e.ends, r⟩ := by
    rw [step_taken hje]
    exact ⟨_, by simp only [State.take, hes, List.map_nil, List.append_nil]; rfl⟩
  have hkind : ∀ it ∈ s.started, it.id ∈ e.ends → it.kind ≠ .ownership ∧ it.kind ≠ .lane := by
    intro it hit he
    have h := end_level (t := t) (started := s.started) he
    rw [hlev, endLevel, find_of_mem hd hit] at h
    constructor <;> intro hk <;> simp only [hk, e3, e6] at h <;> omega
  have hown : ∀ it ∈ s.started, it.kind = .ownership → it.id ∉ e.ends :=
    fun it hit hk he => (hkind it hit he).1 hk
  obtain ⟨hl, hb, hr⟩ := judge_taken hja
  have hsi : signInsFor t base (step t base s e).1 a = signInsFor t base s a := by
    simp only [signInsFor, hjp]
  rw [hsi, hjp] at hb
  rw [hjp] at hr
  rw [hs'] at hl hb hr
  refine judge_taken_iff.2 ⟨live_of_more_ended hl, backed_of_more_ended hown hfk hb, ?_⟩
  have hlevel : levelAt t ⟨s.started, s.ended ++ e.ends, r⟩ (judgingPoint t s a) a =
      levelAt t s (judgingPoint t s a) a := rfl
  rw [hlevel] at hr
  rw [refuser_none_iff] at hr ⊢
  obtain ⟨r1, r0, r9, r2, r3, r7, r4, r5, r6⟩ := hr
  -- the lane's "open" is as it was: no act of level 0 ends it
  have hopen : openFor t ⟨s.started, s.ended ++ e.ends, r⟩ = openFor t s := by
    unfold openFor
    show (if t.lanesAreMade && unmade s.started then Open.unmade
        else openOf ⟨s.started, s.ended ++ e.ends, r⟩) = _
    split
    · rfl
    · unfold openOf
      cases hf : s.started.find? (fun it => it.kind == .lane) with
      | none => rfl
      | some it =>
        have hit := List.mem_of_find?_eq_some hf
        have hk : it.kind = .lane := by simpa using List.find?_some hf
        have hne : it.id ∉ e.ends := fun he => (hkind it hit he).2 hk
        simp [hne]
  rw [hopen] at r3 r4 r7
  refine ⟨r1, r0, r9, r2, r3, r7, r4, ?_, ?_⟩
  · intro h2 n hn
    have := r5 h2 n hn
    simpa [viewOf, countFor, e4] using this
  · intro h3
    refine ruled_of_blind ?_ ?_ (r6 h3)
    · rfl
    · cases hm : maySee ⟨s.started, s.ended ++ e.ends, r⟩ a.sender.who a.place with
      | false => right; simp [viewOf, hm]
      | true =>
        left
        have : maySee s a.sender.who a.place = true := maySee_of_more_ended hm
        simp [viewOf, hm, this]

-/

/-! ## What the lemma does not hold without -/

open Machine.Pairs

/-- In the base B revokes her own key, at level 0, signed with that key (law 32,
fourth pass: `dropKey` unsigned is now refused). In a lane with signatures
on, B's "I am here" signed with that key is then refused, and A's removal of B
is taken. -/
theorem levelZeroNeedsOneLine : Machine.levelZeroNeedsOneLine := by
  refine ⟨dropKeyS, lane2, hDrop, removeB [363] 10, ?_⟩
  decide +kernel

/-- A ends an old voice of her own with a later time stamp. -/
theorem levelZeroNeedsAFixedJudgingPoint : Machine.levelZeroNeedsAFixedJudgingPoint := by
  refine ⟨some 10, hClock, eClock, removeBC [363] 5, ?_⟩
  decide +kernel

/-- D ends the right she holds, and A may give another. -/
theorem levelZeroNeedsLimitsThatCountActs : Machine.levelZeroNeedsLimitsThatCountActs := by
  refine ⟨hHeld, eHeld, g4, ?_⟩
  decide +kernel

/-- D ends her own see, and is judged at her own older stamp. -/
theorem levelZeroNeedsAJudgingPointApartFromSee :
    Machine.levelZeroNeedsAJudgingPointApartFromSee := by
  refine ⟨b2, hBlind, eBlind, blindRow, ?_⟩
  decide +kernel

end Machine.Proofs
