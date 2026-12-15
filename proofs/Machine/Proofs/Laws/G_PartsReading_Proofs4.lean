import Machine.Laws.G_PartsReading
import Machine.Proofs.Laws.G_PartsReading_Proofs
import Machine.Proofs.Floor

/-!
# G. Parts and reading: fourth try, against the frozen core d7a609cc

`aStaleWriteIsRefusedByDefault` as mended after neon (its second half asks see
on the right she stands on, `q.see = true`). No `sorry`, no new axiom, no
`native_decide`.

- First half: a taken row that names a row, in a part whose latest stale
  rule (if any) is `latest`, names the last row of its cell. The default
  `.stale .latest` is among the part's rules; the refuser passed level 3, so
  it does not object. If she may see the part it said "not stale"; if not, it
  refused her (`rulesBySee`, it reads the part), so that case cannot be.
- Second half: straight through `judge`, as `aWriteThatNamesNoRowIsTaken`
  (third try), with `namesOk` (the named row is of the cell) and `seeOk` (see
  on the right she stands on), and the part's own stale rule standing in for
  the default.
-/

open Machine Machine.Proofs Machine.Laws

namespace Machine.Proofs.GParts4

theorem maxOf_ge {l : List Nat} {n : Nat} (h : n ∈ l) : n ≤ maxOf l :=
  le_maxOf h

theorem row_level : (Table.v3.entry .row).level = .is 3 := rfl

/-- An act that starts a row is at level at least 3 under `levelAt`, at any
point (as `C_StoredCode_Proofs2.level_ge3`). -/
theorem level_ge3 (s : State) (now : Stamp) (a : Act) (st : Start) (hst : st ∈ a.starts)
    (hk : st.kind = .row) (v : RowVal) (d : Option Nat) (b : Option Id)
    (hp : st.payload = .body (.row v d b)) :
    3 ≤ levelAt Table.v3 s now a := by
  have hrs : restsOnSilence Table.v3 a s.started s.sent now = false := by
    unfold restsOnSilence
    cases ho : ownerState s.started with
    | none => rfl
    | some p =>
      obtain ⟨i, os⟩ := p
      simp only
      unfold bySilence
      cases hss : startsState a with
      | none => rfl
      | some os' =>
        simp only
        have hl1 : (a.starts.length == 1) = false := by
          cases hl : a.starts with
          | nil => rw [hl] at hst; simp at hst
          | cons x xs =>
            cases xs with
            | nil =>
              rw [hl] at hst
              have hx : st = x := by simpa using hst
              subst hx
              simp [startsState, hl, hk] at hss
            | cons y ys => simp
        simp [hl1]
  have htm : timerOnShape s.started (contentOf a) = false := by
    have hy : (⟨st.id, st.kind, st.holder, .row v d b, st.slot, st.src, st.hangs, st.replaces⟩ :
        StartOf Body) ∈ (contentOf a).starts := by
      simp only [contentOf]
      exact List.mem_filterMap.2 ⟨st, hst, by simp [bodyOf, hp]⟩
    obtain ⟨y, hy, hyk⟩ : ∃ y ∈ (contentOf a).starts, y.kind = .row := ⟨_, hy, hk⟩
    unfold timerOnShape
    cases ho : ownerState s.started with
    | none => rfl
    | some p =>
      obtain ⟨i, os⟩ := p
      cases hc : (contentOf a).starts with
      | nil => rfl
      | cons x xs =>
        cases xs with
        | nil =>
          rw [hc] at hy
          have hx : y = x := by simpa using hy
          subst hx
          simp [hyk]
        | cons _ _ => rfl
  have hlev : 3 ≤ a.level Table.v3 s.started := by
    unfold Act.level
    apply maxOf_ge
    apply List.mem_append_left
    refine List.mem_map.2 ⟨st, hst, ?_⟩
    simp only [hk, row_level]
  unfold levelAt
  simp only [hrs, htm, Bool.and_false, Bool.or_false, Bool.false_eq_true, ↓reduceIte]
  exact hlev

/-- The default rule on a stale write is among the rules of a part whose
latest stale rule, if any, is `latest`. -/
theorem stale_latest_mem {s : State} {pl : Place}
    (h : ∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = pl →
      isLatest s.started it = true → it.payload = .body (.rule r) → r.isStale = true →
      r = .stale .latest) :
    Rule.stale .latest ∈ rulesOf Table.v3 s pl := by
  unfold rulesOf
  have hsr : Table.v3.staleIsARule = true := rfl
  by_cases hany : ((s.started.filter (fun it =>
      it.kind == .rule && it.place == pl && isLatest s.started it)).filterMap ruleOf).any
        Rule.isStale = true
  · simp only [hsr, hany, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false]
    obtain ⟨r, hr, hst⟩ := List.any_eq_true.1 hany
    obtain ⟨it, hit, hro⟩ := List.mem_filterMap.1 hr
    simp only [List.mem_filter, Bool.and_eq_true, beq_iff_eq] at hit
    have hp : it.payload = .body (.rule r) := by
      unfold ruleOf at hro; split at hro
      · cases hro; assumption
      · cases hro
    rw [← h it hit.1 r hit.2.1.1 hit.2.1.2 hit.2.2 hp hst]
    exact hr
  · simp only [Bool.not_eq_true] at hany
    simp [hsr, hany, show Table.v3.stale = .latest from rfl]

/-- The rules of a place do not object to a row of an act that is taken. -/
theorem rules_pass {base : BaseRecord} {s : State} {a : Act}
    (hj : judge Table.v3 base s a = .taken) {st : Start} (hst : st ∈ a.starts)
    (hk : st.kind = .row) :
    ∀ r ∈ rulesOf Table.v3 s a.place, r.objects true st
      (viewOf Table.v3 s a (base.at (judgingPoint Table.v3 s a).base).agents).rows = false := by
  obtain ⟨-, hb, hr⟩ := judge_taken hj
  obtain ⟨v, d, b, hp⟩ :=
    GParts.row_payload hk (startBacked_parts ((backed_parts hb).2.1 st hst)).2
  have h := (refuser_none_iff.1 hr).2.2.2.2.2.2.2.2 (level_ge3 s _ a st hst hk v d b hp)
  intro r hr'
  cases ho : r.objects true st
      (viewOf Table.v3 s a (base.at (judgingPoint Table.v3 s a).base).agents).rows with
  | false => rfl
  | true =>
    exfalso
    have : ruled a (viewOf Table.v3 s a (base.at (judgingPoint Table.v3 s a).base).agents)
        (base.at (judgingPoint Table.v3 s a).base) Table.v3.code = true := by
      unfold ruled
      refine List.any_eq_true.2 ⟨st, hst, ?_⟩
      simp only [hk, beq_self_eq_true, Bool.true_and, Bool.or_eq_true]
      exact .inl (List.any_eq_true.2 ⟨r, hr', ho⟩)
    rw [h] at this; cases this

/-- Law 39, first half. -/
theorem aStaleWriteIsRefusedByDefault_1 : ∀ (base : BaseRecord) (s : State) (a : Act),
    judge Table.v3 base s a = .taken →
    (∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = a.place →
      isLatest s.started it = true → it.payload = .body (.rule r) → r.isStale = true →
      r = .stale .latest) →
    ∀ st ∈ a.starts, st.kind = .row → ∀ x, st.replaces = some x →
      ((s.started.filter (fun it =>
        it.kind == .row && it.place == a.place && it.slot == st.slot)).getLast?.map (·.id)) =
        some x := by
  intro base s a hj hrule st hst hk x hx
  have h := rules_pass hj hst hk _ (stale_latest_mem hrule)
  obtain ⟨-, hb, -⟩ := judge_taken hj
  obtain ⟨v, d, b, hp⟩ :=
    GParts.row_payload hk (startBacked_parts ((backed_parts hb).2.1 st hst)).2
  unfold Rule.objects at h
  rw [hp] at h
  simp only at h
  by_cases hm : maySee s a.sender.who a.place = true
  · have hv : (viewOf Table.v3 s a (base.at (judgingPoint Table.v3 s a).base).agents).rows =
        some (s.started.filter (fun it => it.kind == .row && it.place == a.place)) := by
      simp [viewOf, hm]
    rw [hv] at h
    simp only [Rule.says, hx, staleUnder, bne_eq_false_iff_eq] at h
    simp only [List.filter_filter, Bool.and_comm, Bool.and_left_comm, Bool.and_assoc] at h ⊢
    exact h
  · have hv : (viewOf Table.v3 s a (base.at (judgingPoint Table.v3 s a).base).agents).rows =
        none := by simp [viewOf, hm]
    rw [hv] at h
    simp [Rule.actOnly, Rule.reads, hx] at h

/-- Law 39, second half. -/
theorem aStaleWriteIsRefusedByDefault_2 : ∀ (base : BaseRecord) (s : State) (a : Act) (it : Item)
    (q : Right) (n : Nat) (st : Start)
    (v : RowVal) (d : Option Nat) (b : Option Id) (x : Id) (m : Stale),
    openOf s ≠ .closed →
    find s.started it.id = some it → it.holder = a.sender.who →
    stands s.started s.ended it.id = true →
    rightNow s.started it (.part n) = some q → q.write = true → q.reaches a = true →
    q.see = true → maySee s a.sender.who (.part n) = true →
    a.sender.who ≠ .system → a.sender.who.isReaction = false → a.cause = none →
    a.sender.verifier ∈ (policyFor base s a).ways →
    a.place = .part n → a.starts = [st] → a.ends = [] → a.standsOn = [it.id] →
    st.kind = .row → st.payload = .body (.row v d b) → st.slot.isSome = true →
    st.src = some it.id → st.hangs = false → st.replaces = some x →
    (∃ y, find s.started x = some y ∧ y.kind = .row ∧ y.place = a.place ∧ y.slot = st.slot) →
    (∀ x ∈ s.started, x.id ≠ st.id) →
    (∃ ru ∈ s.started, ru.kind = .rule ∧ ru.place = a.place ∧ isLatest s.started ru = true ∧
      ru.payload = .body (.rule (.stale m))) →
    (∀ c, (policyFor base s a).cap = some c →
      countFor Table.v3 s a (policyFor base s a).agents + 1 ≤ c) →
    (∀ m, s.limitOf a.place = some m →
      countFor Table.v3 s a (policyFor base s a).agents + 1 ≤ m) →
    (∀ x ∈ s.started, ∀ r, x.kind = .rule → x.place = a.place →
      isLatest s.started x = true → x.payload = .body (.rule r) →
      r.objects true st (s.rowsFor a.sender.who a.place) = false) →
    (∀ r ∈ (policyFor base s a).globalRules, r.objects true st none = false) →
    judge Table.v3 base s a = .taken := by
  intro base s a it q n st v d b x m hopen hfi hh hst hq hw hreach hsee _hmay hsys hre hc hway
    hpl hss hse hso hk hpay hslot hsrc hhang hrep hy hnew hru hcap hlim hrules hglob
  obtain ⟨y, hfy, hyk, hyp, hys⟩ := hy
  have hkit : it.kind ≠ .row := by
    intro h; simp [rightNow, rightOn, h] at hq
  have hstood : stood a s.started = [it] := by
    simp [stood, hso, hfi, hh]
  have hids : ∀ x ∈ s.started, ¬ x.id = st.id := hnew
  have hnames : namesOk Table.v3.staleInLive s.started a.place st = true := by
    have e : Table.v3.staleInLive = .never := rfl
    rw [e]
    simp [namesOk, hrep, hfy, hyk, hk, hyp, hys, hslot]
  have hlive : ∀ o : List Id, liveWith Table.v3.staleInLive a s.started s.ended o = true := by
    intro o
    have hn' : a.starts.all (namesOk Table.v3.staleInLive s.started a.place) = true := by
      simp [hss, hnames]
    unfold liveWith
    simp only [hn', Bool.and_true]
    simp [hss, hse, hso, distinct, hst, hfi, hkit]
    exact hids
  have hpol : base.at (judgingPoint Table.v3 s a).base = policyFor base s a := rfl
  have hsb : ∀ now si o, startBacked Table.v3 a s.started s.sent s.ended now si st o = true := by
    intro now si o
    simp [startBacked, hk, hhang, hslot, hrep, payloadOk, hpay, hsrc, hstood, hpl, hq, hw, hreach,
      hsee, hsys, codeStarter, isPiece, Table.v3, Table.entry]
  have hbk : ∀ now o, Backed a s.started s.sent s.ended now
      (policyFor base s a).toSignIns Table.v3 o = true := by
    intro now o
    have hplaced : placed Table.v3 a s.started = true := by
      simp [placed, hss, hse, hk, hpl, Table.v3, Table.entry, Sits.admits]
    have hms : mustSign Table.v3 a s.started = false := by simp [mustSign, hpl]
    have hok : onKeys a s.started = false := by simp [onKeys, hpl]
    have hca : caused Table.v3 a s.started = true := by simp [caused, hc, hre]
    have hways : (policyFor base s a).toSignIns.ways.contains
        a.sender.verifier = true := by
      simpa [hpol] using hway
    simp [Backed, hplaced, hms, hok, hca, hss, hse, hso, hfi, hh, hsb]
    exact Or.inr hway
  have hrows : (viewOf Table.v3 s a (policyFor base s a).agents).rows =
      s.rowsFor a.sender.who a.place := by
    simp [viewOf, State.rowsFor]
  have hruled : ∀ r ∈ (viewOf Table.v3 s a (policyFor base s a).agents).rules,
      Rule.objects true r st (s.rowsFor a.sender.who a.place) = false := by
    intro r hr
    change r ∈ rulesOf Table.v3 s a.place at hr
    obtain ⟨ru, hru1, hruk, hrupl, hrul, hrup⟩ := hru
    have hmem : Rule.stale m ∈ (s.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf :=
      List.mem_filterMap.2 ⟨ru, by simp [hru1, hruk, hrupl, hrul], by simp [ruleOf, hrup]⟩
    have hany : ((s.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf).any
          Rule.isStale = true := List.any_eq_true.2 ⟨_, hmem, rfl⟩
    unfold rulesOf at hr
    simp only [hany, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false] at hr
    obtain ⟨x, hx, hro⟩ := List.mem_filterMap.1 hr
    simp only [List.mem_filter, Bool.and_eq_true, beq_iff_eq] at hx
    have hp : x.payload = .body (.rule r) := by
      unfold ruleOf at hro; split at hro
      · cases hro; assumption
      · cases hro
    exact hrules x hx.1 r hx.2.1.1 hx.2.1.2 hx.2.2 hp
  have hopenF : openFor Table.v3 s ≠ .closed := by
    unfold openFor; split
    · simp
    · exact hopen
  have hrf : refuser a (viewOf Table.v3 s a (policyFor base s a).agents) (openFor Table.v3 s)
      (policyFor base s a) (levelAt Table.v3 s (judgingPoint Table.v3 s a) a) Table.v3.code
      = none := by
    have hcount : (viewOf Table.v3 s a (policyFor base s a).agents).count =
        countFor Table.v3 s a (policyFor base s a).agents := rfl
    have hlimit : (viewOf Table.v3 s a (policyFor base s a).agents).limit = s.limitOf a.place :=
      rfl
    obtain ⟨sl, hsl⟩ := Option.isSome_iff_exists.1 hslot
    have hlim' : ¬ (match limitInForce (viewOf Table.v3 s a (policyFor base s a).agents).limit
        (policyFor base s a).cap with
        | some m => m < (viewOf Table.v3 s a (policyFor base s a).agents).count + a.starts.length
        | none => False) := by
      rw [hcount, hlimit, hss]
      cases hL : s.limitOf a.place <;> cases hC : (policyFor base s a).cap <;>
        simp [limitInForce] <;>
        first
        | (have := hcap _ hC; have := hlim _ hL; omega)
        | (have := hcap _ hC; omega)
        | (have := hlim _ hL; omega)
    rw [← hrows] at hruled
    have c1 : Table.v3.code.maxAct = 16 := rfl
    have c2 : Table.v3.code.refuseEmpty = true := rfl
    have c3 : Table.v3.code.eachStart = true := rfl
    have c4 : Table.v3.code.rulesBySee = true := rfl
    have c5 : Table.v3.code.globalByAct = true := rfl
    generalize viewOf Table.v3 s a (policyFor base s a).agents = vw at hlim' hruled ⊢
    generalize openFor Table.v3 s = O at hopenF ⊢
    generalize levelAt Table.v3 s (judgingPoint Table.v3 s a) a = L
    have hL2 : (match limitInForce vw.limit (policyFor base s a).cap with
        | some n => decide (n < vw.count + 1)
        | none => false) = false := by
      rw [hss] at hlim'; revert hlim'
      cases limitInForce vw.limit (policyFor base s a).cap <;> simp
    have hR : ¬ ((∃ x, x ∈ vw.rules ∧ Rule.objects true x st vw.rows = true) ∨
        ∃ x, x ∈ (policyFor base s a).globalRules ∧ Rule.objects true x st none = true) := by
      rintro (⟨x, hx, ho⟩ | ⟨x, hx, ho⟩)
      · rw [hruled x hx] at ho; cases ho
      · rw [hglob x hx] at ho; cases ho
    unfold refuser
    simp [hss, hse, hso, hk, statesOf, oncePerSlot, hsl, c1, c2, c3, c4, c5, hpl, hopenF, hR]
    intro _
    revert hL2
    cases limitInForce vw.limit (policyFor base s a).cap <;> simp
  have c6 : Table.v3.signInAtJudging = true := rfl
  unfold judge
  simp only [c6, ite_true, hpol, hlive, hbk, hse, hrf]
  simp

/-- Law 39. -/
theorem aStaleWriteIsRefusedByDefault : Machine.Laws.aStaleWriteIsRefusedByDefault :=
  ⟨aStaleWriteIsRefusedByDefault_1, aStaleWriteIsRefusedByDefault_2⟩

end Machine.Proofs.GParts4

#print axioms Machine.Proofs.GParts4.aStaleWriteIsRefusedByDefault
