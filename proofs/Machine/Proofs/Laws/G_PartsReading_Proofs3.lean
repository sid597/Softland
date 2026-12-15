import Machine.Laws.G_PartsReading
import Machine.Proofs.Laws.G_PartsReading_Proofs
import Machine.Edition2Pairs

/-!
# G. Parts and reading: third try, against the frozen core d7a609cc

Takes the restated statements (`G_PartsReading-mend.md`, "After the prover").
No `sorry`, no new axiom, no `native_decide`.

- `aWriteThatNamesNoRowIsTaken`: proved, now that the limit and the cap are
  held against the count with the base's agents, as the judge holds them.
- `aStaleWriteIsRefusedByDefault`: its second half is false on the frozen
  core, on a history whose acts are all taken. The statement asks that the
  sender may see the part (`maySee`, by any right she holds); `startBacked`
  asks, for a row that names a row, that a right she stands on carries see
  (`seeOk`). Person 3 holds a write-only right and a see-only right on part 5
  and stands on the write-only one: her replacing row is refused `.backed`.
-/

open Machine Machine.Laws Machine.Pairs Machine.LawsPairs

namespace Machine.Proofs.GParts3

theorem withoutReplacesBothWritesAreKept_1 (m : Stale) (st : Start) (rows : Option (List Item))
    (h : st.replaces = none) : (Rule.stale m).objects true st rows = false :=
  Machine.Proofs.GParts.withoutReplacesBothWritesAreKept.1 m st rows h

/-- Laws 29, 39, 60. -/
theorem aWriteThatNamesNoRowIsTaken : Machine.Laws.aWriteThatNamesNoRowIsTaken := by
  intro base s a it q n st v d b hopen hfi hh hst hq hw hreach hsys hre hc hway hpl hss hse hso
    hk hpay hslot hsrc hhang hrep hnew hcap hlim hrules hglob
  have hkit : it.kind ≠ .row := by
    intro h; simp [rightNow, rightOn, h] at hq
  have hstood : stood a s.started = [it] := by
    simp [stood, hso, hfi, hh]
  have hids : ∀ x ∈ s.started, ¬ x.id = st.id := hnew
  have hlive : ∀ o : List Id, liveWith Table.v3.staleInLive a s.started s.ended o = true := by
    intro o
    simp [liveWith, hss, hse, hso, distinct, hst, namesOk, hrep, hfi, hkit]
    exact hids
  have hpol : base.at (judgingPoint Table.v3 s a).base = policyFor base s a := rfl
  have hsb : ∀ now si o, startBacked Table.v3 a s.started s.sent s.ended now si st o = true := by
    intro now si o
    simp [startBacked, hk, hhang, hslot, hrep, payloadOk, hpay, hsrc, hstood, hpl, hq, hw, hreach,
      hsys, codeStarter, isPiece, Table.v3, Table.entry]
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
    simp [Backed, hplaced, hms, hok, hca, hways, hss, hse, hso, hfi, hh, hsb]
    exact Or.inr hway
  have hrows : (viewOf Table.v3 s a (policyFor base s a).agents).rows = s.rowsFor a.sender.who a.place := by
    simp [viewOf, State.rowsFor]
  have hruled : ∀ r ∈ (viewOf Table.v3 s a (policyFor base s a).agents).rules,
      Rule.objects true r st (s.rowsFor a.sender.who a.place) = false := by
    intro r hr
    change r ∈ rulesOf Table.v3 s a.place at hr
    unfold rulesOf at hr
    dsimp only at hr
    have hdef : Rule.objects true (Rule.stale Table.v3.stale) st (s.rowsFor a.sender.who a.place)
        = false := withoutReplacesBothWritesAreKept_1 _ _ _ hrep
    have hown : ∀ r ∈ (s.started.filter (fun it =>
        it.kind == .rule && it.place == a.place && isLatest s.started it)).filterMap ruleOf,
        Rule.objects true r st (s.rowsFor a.sender.who a.place) = false := by
      intro r hr
      obtain ⟨x, hx, hro⟩ := List.mem_filterMap.1 hr
      simp only [List.mem_filter, Bool.and_eq_true, beq_iff_eq] at hx
      have hp : x.payload = .body (.rule r) := by
        unfold ruleOf at hro; split at hro
        · cases hro; assumption
        · cases hro
      exact hrules x hx.1 r hx.2.1.1 hx.2.1.2 hx.2.2 hp
    split at hr
    · rcases List.mem_append.1 hr with hr | hr
      · exact hown r hr
      · simp only [List.mem_singleton] at hr; subst hr; exact hdef
    · exact hown r hr
  have hopenF : openFor Table.v3 s ≠ .closed := by
    unfold openFor; split
    · simp
    · exact hopen
  have hrf : refuser a (viewOf Table.v3 s a (policyFor base s a).agents) (openFor Table.v3 s)
      (policyFor base s a) (levelAt Table.v3 s (judgingPoint Table.v3 s a) a) Table.v3.code
      = none := by
    have hcount : (viewOf Table.v3 s a (policyFor base s a).agents).count =
        countFor Table.v3 s a (policyFor base s a).agents := rfl
    have hlimit : (viewOf Table.v3 s a (policyFor base s a).agents).limit = s.limitOf a.place := rfl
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


/-! ## The stale law's second half: D (person 4) makes the lane, writes row
500 in part 5, gives C (person 3) a right to write on part 5 without see
(given 30) and a right to see it without write (given 32), and sets the
part's rule on a stale write to `never`. C names row 500 in a row of the
same cell, standing on 30: she may see the part, but not by what she stands
on. -/

def w5 : Right := ⟨5, false, true, false⟩
def see5 : Right := ⟨5, true, false, false⟩

def xBase : BaseRecord := [pol0]

def hX : List Act := [make 10 (me 4) 4, row 500 (me 4) 5 11 1,
  give 30 (me 4) 11 (.person 3) w5, give 32 (me 4) 11 (.person 3) see5,
  control 21 (me 4) 11 5 .rule (.rule (.stale .never))]

def sX : State := (run .v3 xBase {} hX).state

example : verdicts .v3 xBase {} hX = [.taken, .taken, .taken, .taken, .taken] := by
  decide +kernel

def i30 : Item := (sX.started.filter (fun it => it.id == 30)).headD (Item.ownership ⟨101, 1, 1⟩)
def x500 : Item := (sX.started.filter (fun it => it.id == 500)).headD (Item.ownership ⟨101, 1, 1⟩)
def x21 : Item := (sX.started.filter (fun it => it.id == 21)).headD (Item.ownership ⟨101, 1, 1⟩)

def aX : Act := row 601 (me 3) 5 30 1 (some 500)
def stX : Start :=
  { id := 601, kind := .row, holder := .person 3, payload := .body (.row (.value 1)),
    slot := some (1, 1), src := some 30, replaces := some 500 }

/-- The judge refuses it: what she stands on gives no see. -/
example : judge Table.v3 xBase sX aX = .refused .backed := by decide +kernel

theorem rules_of_sX : ∀ x ∈ sX.started, x.kind = .rule → x.place = .part 5 →
    x.payload = .body (.rule (.stale .never)) := by decide +kernel

theorem aStaleWriteIsRefusedByDefault_false : ¬ Machine.Laws.aStaleWriteIsRefusedByDefault := by
  intro h
  have hj := h.2 xBase sX aX i30 w5 5 stX (.value 1) none none 500 .never
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel)
    ⟨x500, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
    (by decide +kernel)
    ⟨x21, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel,
      by decide +kernel⟩
    (by
      intro c hc
      have : (policyFor xBase sX aX).cap = none := by decide +kernel
      rw [this] at hc; cases hc)
    (by
      intro m hm
      have : sX.limitOf aX.place = none := by decide +kernel
      rw [this] at hm; cases hm)
    (by
      intro x hx r hk hpl _ hpay
      rw [rules_of_sX x hx hk hpl] at hpay
      cases hpay
      decide +kernel)
    (by decide +kernel)
  exact absurd hj (by decide +kernel)

end Machine.Proofs.GParts3
