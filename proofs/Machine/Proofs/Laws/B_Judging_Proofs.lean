import Machine.Laws.B_Judging
import Machine.LawsPairs.B_Judging
import Machine.Proofs.Mend
import Machine.Proofs.Floor
import Machine.Proofs.Chains
import Machine.Proofs.Basic

/-!
# Section B (judging, laws 5 to 9, 54, 59): proofs against the frozen core

Proved: `theBaseJudgesAnActByItsNewestPolicy`, `aTakenRowMeetsEveryRule`,
`aGlobalRuleLooksOnlyAtTheAct`, `anIdComesFromItsSenderAndItsCause`.
False on the frozen core (negation proved): `anActComesThroughALiveSignInWay`,
`anActStandsOnlyOnRightsSheHolds`, `aVerdictReadsHerStandingOnlyFromTheIdsItNames`,
`aBasePointCountsTheActsThatChangeThePolicy`.
Not closed: `aTakenWriteIsWithinTheLimitInForce`.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.BJudging
open Machine Machine.Proofs Machine.Pairs Machine.LawsPairs

/-! ## Helpers -/

theorem judge_congr {t : Table} {base base' : BaseRecord} {s : State} {a : Act}
    (hs : t.signInAtJudging = true)
    (h : base.at (judgingPoint t s a).base = base'.at (judgingPoint t s a).base) :
    judge t base s a = judge t base' s a := by
  unfold judge
  simp only [hs, ite_true, h]

theorem lineStep_congr {t : Table} {base base' : BaseRecord} {l : Line} {a : Act}
    (hs : t.signInAtJudging = true)
    (h : base.at (judgingPoint t l.state a).base = base'.at (judgingPoint t l.state a).base) :
    l.step t base a = l.step t base' a := by
  have hj := judge_congr (s := l.state) (a := a) hs h
  simp only [Line.step, Line.answer, hj, h]

theorem levelAt_of_row {t : Table} {s : State} {now : Stamp} {a : Act} {st : Start}
    (hst : st ∈ a.starts) (hk : st.kind = .row) (hb : ∃ b, st.payload = .body b) :
    levelAt t s now a = a.level t s.started := by
  unfold levelAt
  split
  · rename_i hc
    exfalso
    simp only [Bool.or_eq_true, Bool.and_eq_true] at hc
    rcases hc with hc | hc
    · have hr := hc.2
      unfold restsOnSilence at hr
      split at hr
      · rename_i x os _
        unfold bySilence at hr
        split at hr
        · cases hr
        · rename_i os' hss
          simp only [Bool.and_eq_true, beq_iff_eq] at hr
          have hlen : a.starts.length = 1 := hr.1.1.1.2
          obtain ⟨st', hst', hk'⟩ := startsState_some (by rw [hss]; rfl)
          obtain ⟨x, hx⟩ := List.length_eq_one_iff.1 hlen
          rw [hx, List.mem_singleton] at hst hst'
          subst hst hst'
          rw [hk] at hk'; cases hk'
      · cases hr
    · have hr := hc.2
      obtain ⟨b, hb⟩ := hb
      have hx : (bodyOf st).isSome = true := by simp [bodyOf, hb]
      obtain ⟨x, hx⟩ := Option.isSome_iff_exists.1 hx
      have hxk : x.kind = st.kind := by
        unfold bodyOf at hx; rw [hb] at hx; cases hx; rfl
      have hmem : x ∈ a.starts.filterMap bodyOf := List.mem_filterMap.2 ⟨st, hst, hx⟩
      unfold timerOnShape contentOf at hr
      simp only at hr
      split at hr
      · rename_i y os _ st' hmatch
        rw [hmatch] at hmem
        simp only [List.mem_singleton] at hmem
        subst hmem
        simp [hxk, hk] at hr
      · cases hr
  · rfl

/-! ## What a taken act is -/

theorem answer_taken_idOk {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (ht : t.idsOnce = true) (h : l.answer t base a = .judged .taken) : a.idOk = true := by
  unfold Line.answer at h
  simp only [ht, Bool.not_true, Bool.false_eq_true, ite_false] at h
  cases hi : a.idOk with
  | true => rfl
  | false => simp [hi] at h

/-! ## Laws 9, 13, 39 -/

theorem aTakenRowMeetsEveryRule : Machine.Laws.aTakenRowMeetsEveryRule := by
  intro base s a hj st hst hk
  have hr := refuser_none_iff.1 (judge_taken hj).2.2
  have hbody : ∃ b, st.payload = .body b := by
    have hp := (startBacked_parts ((backed_all (judge_taken hj).2.1).2.2.2.2.1 st hst)).2
    unfold payloadOk at hp
    rw [hk] at hp
    cases hq : st.payload with
    | body b => exact ⟨b, rfl⟩
    | names c u => rw [hq] at hp; simp at hp
  have h3 : 3 ≤ levelAt Table.v3 s (judgingPoint Table.v3 s a) a := by
    rw [levelAt_of_row hst hk hbody]
    exact start_level hst (by rw [hk]; rfl)
  have hru := hr.2.2.2.2.2.2.2.2 h3
  simp only [ruled, List.any_eq_false, Bool.and_eq_true, beq_iff_eq, Bool.or_eq_true,
    List.any_eq_true, not_and, not_or, not_exists] at hru
  obtain ⟨hpart, hglob⟩ := hru st hst hk
  have hbs : Table.v3.code.rulesBySee = true := rfl
  have hga : Table.v3.code.globalByAct = true := rfl
  have hrows : ∀ ag, (viewOf Table.v3 s a ag).rows = s.rowsFor a.sender.who a.place := fun _ => rfl
  simp only [hbs, hrows] at hpart
  rw [hbs, hga] at hglob
  have hrs : ∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = a.place →
      isLatest s.started it = true → it.payload = .body (.rule r) →
      r ∈ (s.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf := by
    intro it hit r h1 h2 h3 h4
    refine List.mem_filterMap.2 ⟨it, List.mem_filter.2 ⟨hit, by simp [h1, h2, h3]⟩, ?_⟩
    simp [ruleOf, h4]
  have hv : ∀ ag, (viewOf Table.v3 s a ag).rules = rulesOf Table.v3 s a.place := fun _ => rfl
  refine ⟨fun it hit r h1 h2 h3 h4 => ?_, fun hns => ?_, fun r hr' => ?_⟩
  · have := hpart r
    simp only [hv] at this
    have hm : r ∈ rulesOf Table.v3 s a.place := by
      dsimp only [rulesOf]
      split
      · exact List.mem_append_left _ (hrs it hit r h1 h2 h3 h4)
      · exact hrs it hit r h1 h2 h3 h4
    simpa using this hm
  · have := hpart (.stale .latest)
    simp only [hv] at this
    have hm : Rule.stale .latest ∈ rulesOf Table.v3 s a.place := by
      dsimp only [rulesOf]
      have hany : ((s.started.filter (fun it =>
          it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf).any
            Rule.isStale = false := by
        rw [List.any_eq_false]
        intro r hr
        obtain ⟨it, hit, hro⟩ := List.mem_filterMap.1 hr
        obtain ⟨hit, hc⟩ := List.mem_filter.1 hit
        simp only [Bool.and_eq_true, beq_iff_eq] at hc
        have hp : it.payload = .body (.rule r) := by
          unfold ruleOf at hro
          split at hro
          · rename_i r' hp; cases hro; exact hp
          · cases hro
        simp [hns it hit r hc.1.1 hc.1.2 hc.2 hp]
      simp only [show Table.v3.staleIsARule = true from rfl, hany, Bool.not_false, Bool.and_self,
        ite_true]
      exact List.mem_append_right _ (List.mem_singleton.2 rfl)
    simpa using this hm
  · simpa using hglob r hr'

/-! ## Law 9: a global rule -/

theorem refuser_rule {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (h : refuser a v o pol level c = some .rule) : ∃ st ∈ a.starts, st.kind = .row := by
  refine Classical.byContradiction fun hno => ?_
  have hno : ∀ st ∈ a.starts, st.kind ≠ .row := fun st hst hk => hno ⟨st, hst, hk⟩
  have hr : ruled a v pol c = false := by
    unfold ruled
    rw [List.any_eq_false]
    intro st hst
    simp [hno st hst]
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
           | some n => n < v.count + a.starts.length
           | none => false) then some .limit
      else if 3 ≤ level && ruled a v pol c then some .rule
      else none := rfl
  rw [e, hr] at h
  repeat' split at h
  all_goals simp_all

theorem aGlobalRuleLooksOnlyAtTheAct : Machine.Laws.aGlobalRuleLooksOnlyAtTheAct := by
  intro base s a
  refine ⟨fun hj st hst hk => ?_, fun hj => ?_⟩
  · obtain ⟨-, hb, -⟩ := judge_taken hj
    obtain ⟨hpl, -, -, -, hst', -⟩ := backed_all hb
    have hp := (startBacked_parts (hst' st hst)).2
    have hsh := (startBacked_parts (hst' st hst)).1
    have hga : Table.v3.code.globalByAct = true := rfl
    refine ⟨?_, ?_⟩
    · simp only [placed, Bool.and_eq_true, List.all_eq_true] at hpl
      have h1 := (hpl.1 st hst).1
      have hl : (Table.v3.entry st.kind).lasts = .untilReplaced := by rw [hk]; rfl
      have hs : (Table.v3.entry st.kind).sits = .policy := by rw [hk]; rfl
      rw [hl] at hsh
      simp only [Bool.and_eq_true, Bool.not_eq_true'] at hsh
      rw [hs] at h1
      simp only [hsh.1, Bool.false_and, Bool.or_false] at h1
      revert h1
      cases a.place <;> simp [Sits.admits]
    · unfold payloadOk at hp
      rw [hk] at hp
      cases hq : st.payload with
      | names c u => rw [hq] at hp; simp at hp
      | body b =>
        rw [hq] at hp
        cases b with
        | rule r =>
          simp only [hga, Bool.not_true, Bool.false_or] at hp
          exact ⟨r, rfl, hp⟩
        | _ => simp at hp
  · have e : judge Table.v3 base s a =
        if !(liveWith Table.v3.staleInLive a s.started s.ended (outsideOf Table.v3 base s a)) ||
            hiddenBad Table.v3 s a then .refused .live
        else if !Backed a s.started s.sent s.ended (judgingPoint Table.v3 s a)
            (signInsFor Table.v3 base s a) Table.v3 (outsideOf Table.v3 base s a) then
          .refused (if placed Table.v3 a s.started then .backed else .code)
        else
          match refuser a (viewOf Table.v3 s a (base.at (judgingPoint Table.v3 s a).base).agents)
            (openFor Table.v3 s) (base.at (judgingPoint Table.v3 s a).base)
            (levelAt Table.v3 s (judgingPoint Table.v3 s a) a) Table.v3.code with
          | some w => .refused w
          | none => .taken := by
      unfold judge outsideOf hiddenBad signInsFor
      rfl
    rw [e] at hj
    split at hj
    · simp at hj
    · split at hj
      · split at hj <;> simp at hj
      · split at hj
        · rename_i w hw
          have : w = .rule := by simpa using hj
          subst this
          exact refuser_rule hw
        · simp at hj

/-! ## Laws 42, 54 -/

theorem anIdComesFromItsSenderAndItsCause : Machine.Laws.anIdComesFromItsSenderAndItsCause := by
  intro base l a h
  have hok := answer_taken_idOk (rfl : Table.v3.idsOnce = true) h
  have hc4 : caused Table.v3 a l.state.started = true :=
    (backed_all (judge_taken (answer_taken h)).2.1).2.2.2.1 rfl
  unfold Act.idOk at hok
  simp only [Bool.and_eq_true, beq_iff_eq] at hok
  obtain ⟨hs, hm⟩ := hok
  refine ⟨hs, fun hc => ?_, fun hc => ?_⟩
  · have hnone : a.cause = none := by
      cases hq : a.cause with
      | none => rfl
      | some c =>
        unfold caused at hc4
        rw [hq] at hc4
        simp [hc] at hc4
    refine ⟨hnone, ?_⟩
    rw [hnone] at hm
    cases hid : a.id with
    | picked w ln n =>
      rw [hid] at hs
      simp only [ActId.sender] at hs
      exact ⟨ln, n, by rw [hs]⟩
    | caused w x => rw [hid] at hm; simp at hm
  · cases hq : a.cause with
    | none =>
      unfold caused at hc4
      rw [hq] at hc4
      simp [hc] at hc4
    | some c =>
      refine ⟨c, rfl, ?_⟩
      rw [hq] at hm
      cases hid : a.id with
      | picked w ln n => rw [hid] at hm; simp at hm
      | caused w x =>
        rw [hid] at hs hm
        simp only [ActId.sender] at hs
        simp only [beq_iff_eq] at hm
        rw [hs, hm]

/-! ## False on the frozen core -/

def sysVault (way : Nat) : Act :=
  { id := .picked .system 0 900, sender := ⟨.system, way, 0, none⟩, place := .person 5,
    starts := [{ id := 900, kind := .vault, holder := .person 5, payload := .body (.num 1) }] }

/-- Law 9, 23: the door's `:system` act is taken through a way that is not held. -/
theorem anActComesThroughALiveSignInWay_false :
    ¬ Machine.Laws.anActComesThroughALiveSignInWay := by
  intro h
  have := (h (runBase .v3 aBase3 (passBase endWay)).2 (runBase .v3 aBase3 (passBase endWay)).1.state
    (sysVault 99) (by decide +kernel)).1
  revert this
  decide +kernel

def wOnly := give 305 (me 1) 101 (.person 4) ⟨5, false, true, false⟩
def ruleRows := control 344 (me 1) 101 5 .rule (.rule (.rowsAtMost 9))
def sW2 := stateOf [ruleRows, wOnly]
def itSee : Item :=
  { id := 777, kind := .given, holder := .person 4,
    payload := .body (.right ⟨5, true, false, false⟩), place := .part 5, root := .person 1 }
def a572 := rowIn 572 (me 4) 5 305 1 3

/-- Law 59: an unnamed see right of D's moves her verdict from refused (rule) to taken. -/
theorem aVerdictReadsHerStandingOnlyFromTheIdsItNames_false :
    ¬ Machine.Laws.aVerdictReadsHerStandingOnlyFromTheIdsItNames := by
  intro h
  have := h b0 sW2 a572 itSee (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  revert this
  decide +kernel

def relB : Item :=
  { id := 777, kind := .release, holder := .person 2,
    payload := .body (.right ⟨5, true, false, false⟩), place := .part 5, root := .person 2 }
def sRel : State := { stateOf [g1] with started := (stateOf [g1]).started ++ [relB] }
def actRel := { rowIn 530 (me 1) 5 101 2 with standsOn := [101, 777] }

/-- Law 59: a release held by B, named by A, does not stop A's row. -/
theorem anActStandsOnlyOnRightsSheHolds_false :
    ¬ Machine.Laws.anActStandsOnlyOnRightsSheHolds := by
  intro h
  have := (h b0 sRel actRel (by decide +kernel)) 777 (by simp [actRel, rowIn]) |>.2 relB
    (by decide +kernel)
  revert this
  decide +kernel

def w9 : Item :=
  { id := 777, kind := .signInWay, holder := .system, payload := .body (.num 9), place := .part 5 }
def w7 : Item :=
  { id := 778, kind := .signInWay, holder := .system, payload := .body (.num 7), place := .policy }
def hd : Item :=
  { id := 779, kind := .hand, holder := .person 1, payload := .body (.piece .signInWay),
    place := .policy }
def s8 : State := { stateOf [] with started := (stateOf []).started ++ [w9, w7, hd] }
def e8 := endOf 545 (me 1) (.part 5) [777] [779]
def a2 := rowIn 502 (me 1 9) 5 101 2

/-- Laws 3, 7, 30: said of every state, it is false of a state in which a way sits in a
part (not a state any history reaches). -/
theorem theBaseJudgesAnActByItsNewestPolicy_false :
    ¬ Machine.Laws.theBaseJudgesAnActByItsNewestPolicy := by
  intro h
  have := congrArg Line.verdicts (h s8 [e8] a2)
  revert this
  decide +kernel

def mk : Item :=
  { id := 777, kind := .maker, holder := .person 1, payload := .body (.num 9), place := .part 5 }
def wy : Item :=
  { id := 778, kind := .signInWay, holder := .system, payload := .body (.num 7), place := .policy }
def s7 : State := { stateOf [] with started := (stateOf []).started ++ [mk, wy] }
def e7 := endOf 545 (me 1) (.part 5) [777] [101]

/-- Laws 5, 7: said of every state, it is false of a state in which a right to make lanes
sits in a part: a taken act there ends it, adds no point, and moves the policy. -/
theorem aBasePointCountsTheActsThatChangeThePolicy_false :
    ¬ Machine.Laws.aBasePointCountsTheActsThatChangeThePolicy := by
  intro h
  have := ((h s7 [] e7).2 (by rintro ⟨-, -, h | ⟨p, h⟩⟩ <;> simp [e7, endOf] at h)).2
  revert this
  decide +kernel

end Machine.Proofs.BJudging
