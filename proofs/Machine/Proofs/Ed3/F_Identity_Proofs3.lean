import Machine.Contract
import Machine.Laws.F_Identity
import Machine.Proofs.Ed3.F_Identity_Proofs2

/-!
# F. Identity: the proofs after neon (run 4, stage 4, tier 3)

Of the frozen core `af839ec6`, through `Machine.Contract` (`judge_taken_backed`,
`Backed_placed`, `startBacked_iff`, `startBacked_shapeOk`, `startBacked_payloadOk`,
`startBacked_starterOk`, `shapeOk_iff`, `idsOf_place`, `idsOf_sender`) and tier 2's
`taken_start`. Proved here: `everyKindSitsWhereTheTableSays` as the mender after
neon left it, of `Table.v5`. Each clause is read off `placed` (its `sits` clause,
its lend clause, B13's narrowing clause and its `.person` clause), the start's
`baseOnly` and shape; a lend or a release of a right is on a part because off a
part `rightOn` gives no right, so the starter `.lend` finds none to lend from.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed3.F_Identity3

open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed3.F_Identity
  Machine.Proofs.Ed3.F_Identity2

/-- Where each kind sits in `Table.v5`. -/
def sitsOf : Kind → Sits
  | .row | .given | .lent | .release | .hold | .rule | .limit | .setting | .narrowing => .part
  | .ownership | .ownerState | .lane | .voice | .challenge | .here => .fixed
  | .globalRule | .signInWay | .cap | .lendMax | .lanesBy | .hand => .policy
  | .key | .maker | .vault | .agentOf | .keyLeave => .person

theorem sits_v5 (k : Kind) : (Table.v5.entry k).sits = sitsOf k := by cases k <;> rfl

/-- Which kinds `Table.v5` starts only in the base. -/
def baseOnlyOf : Kind → Bool
  | .globalRule | .signInWay | .cap | .lendMax | .lanesBy | .hand
  | .key | .maker | .vault | .agentOf | .keyLeave => true
  | _ => false

theorem baseOnly_v5 (k : Kind) : (Table.v5.entry k).baseOnly = baseOnlyOf k := by
  cases k <;> rfl

theorem src_at {started : List Item} {src : Option Id} {pl : Place}
    (h : src.any (fun j => (find started j).any (·.place == pl)) = true) :
    ∃ it ∈ started, src = some it.id ∧ it.place = pl := by
  cases src with
  | none => simp at h
  | some j =>
    simp only [Option.any_some] at h
    cases hf : find started j with
    | none => rw [hf] at h; simp at h
    | some x =>
      rw [hf] at h
      simp only [Option.any_some, beq_iff_eq] at h
      unfold find at hf
      have hm := List.mem_of_find?_eq_some hf
      have hp := List.find?_some hf
      simp only [beq_iff_eq] at hp
      exact ⟨x, hm, by rw [hp], h⟩

/-- A lend or a release of a right is on a part: off a part `rightOn` gives
none, so the starter `.lend` finds no right to lend from. -/
theorem lend_right_on_part {b : BaseRecord} {s : State} {a : Act} {st : Start}
    (hsb : startBacked Table.v5 (Table.v5.idsOf a) s.started s.sent s.ended (nowOf Table.v5 s a)
      (siOf Table.v5 b s a) st (outsideOf Table.v5 b s a) (rootsOf Table.v5 b s a) = true)
    (hk : st.kind = .lent ∨ st.kind = .release) (hr : ∃ r, st.payload = .body (.right r)) :
    ∃ n, a.place = .part n := by
  have hso := startBacked_starterOk hsb
  have hc : codeStarter Table.v5 st.kind (Table.v5.entry st.kind).startedBy = .lend := by
    rcases hk with hk | hk <;> rw [hk] <;> rfl
  obtain ⟨r, hr⟩ := hr
  cases hpl : a.place with
  | part n => exact ⟨n, rfl⟩
  | _ =>
    exfalso
    simp only [starterOk, hc, hr, idsOf_place, hpl, rightNow, rightOn, Option.map_none,
      Option.bind_fun_none] at hso
    split at hso <;> simp_all

theorem part_of_admits {k : Kind} {pl : Place} (hs : sitsOf k = .part)
    (h : (sitsOf k).admits pl = true) : ∃ n, pl = .part n := by
  rw [hs] at h; cases pl <;> simp [Sits.admits] at h ⊢

theorem release_right {t : Table} {a : Act} {started : List Item} {ended : List Id}
    {si : SignIns} {st : Start} (hk : st.kind = .release) (h : payloadOk t a started ended si st = true) :
    ∃ r, st.payload = .body (.right r) := by
  unfold payloadOk at h
  rw [hk] at h
  revert h
  generalize st.payload = py
  cases py with
  | body bd => cases bd <;> simp
  | names c u => simp

theorem ite_true_cases {c : Prop} [Decidable c] {x y : Bool}
    (h : (if c then x else y) = true) : (c ∧ x = true) ∨ (¬ c ∧ y = true) := by
  by_cases hc : c
  · exact Or.inl ⟨hc, by rw [if_pos hc] at h; exact h⟩
  · exact Or.inr ⟨hc, by rw [if_neg hc] at h; exact h⟩

/-- Laws 17, 22, 24, 25, 34, 56, 57, 60, as the mender after neon left it. -/
theorem everyKindSitsWhereTheTableSays : Machine.Laws.everyKindSitsWhereTheTableSays := by
  intro b l a _ hj st hst
  obtain ⟨i, hi, hsb⟩ := taken_start hj hst
  have hpl := Backed_placed (judge_taken_backed hj)
  unfold placed at hpl
  simp only [Bool.and_eq_true, List.all_eq_true] at hpl
  have hp := hpl.1 _ hi
  simp only [Bool.and_eq_true, idsOf_place, idsOf_sender, sits_v5] at hp
  obtain ⟨⟨hA, hN⟩, hC⟩ := hp
  have hbase := (startBacked_iff.mp hsb).1
  rw [baseOnly_v5] at hbase
  have hshape := shapeOk_iff.mp (startBacked_shapeOk hsb)
  have hpay := startBacked_payloadOk hsb
  have hlr := fun hk hr => lend_right_on_part (st := { st with id := i }) hsb hk hr
  try dsimp only at hbase
  try dsimp only at hshape
  try dsimp only at hpay
  try dsimp only at hlr
  -- what a start that is neither a lend nor a release asks: its kind's place
  have hadm : st.kind ≠ .lent → st.kind ≠ .release → (sitsOf st.kind).admits a.place = true := by
    intro h1 h2
    rcases ite_true_cases hA with ⟨hc, -⟩ | ⟨-, hA⟩
    · simp [h1] at hc
    · simpa [h1, h2] using hA
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- on a part
    intro h
    rcases h with ⟨hon, hnl⟩ | hn | ⟨hl, hr⟩
    · by_cases hrel : st.kind = .release
      · exact hlr (Or.inr hrel) (release_right (a := Table.v5.idsOf a) hrel hpay)
      · have hs : sitsOf st.kind = .part := by
          revert hon; cases st.kind <;> simp [Kind.onAPart, sitsOf]
        exact part_of_admits hs (hadm hnl hrel)
    · exact part_of_admits (by rw [hn]; rfl) (hadm (by rw [hn]; decide) (by rw [hn]; decide))
    · exact hlr (Or.inl hl) hr
  · -- a lend that carries no right: where its source sits
    intro hl hnr
    rcases ite_true_cases hA with ⟨-, hA⟩ | ⟨hc, -⟩
    · exact src_at hA
    · exfalso; apply hc
      cases hpy : st.payload with
      | body bd => cases bd <;> first | exact absurd hpy (hnr _) | simp [hl, hpy]
      | names c u => simp [hl, hpy]
  · -- a narrowing: where the permission it narrows sits (B13)
    intro hn
    simp [hn] at hN
    exact src_at hN
  · -- the fixed path
    intro h
    have hadm' := hadm (by intro e; rw [e] at h; simp [Kind.onFixedPath] at h)
      (by intro e; rw [e] at h; simp [Kind.onFixedPath] at h)
    revert h hadm'
    cases st.kind <;> cases a.place <;> simp [Kind.onFixedPath, sitsOf, Sits.admits]
  · -- the policy
    intro h
    have hadm' := hadm (by intro e; rw [e] at h; simp [Kind.inThePolicy] at h)
      (by intro e; rw [e] at h; simp [Kind.inThePolicy] at h)
    revert h hadm'
    cases st.kind <;> cases a.place <;> simp [Kind.inThePolicy, sitsOf, Sits.admits]
  · -- a person's record: her own
    intro h
    have hadm' := hadm (by intro e; rw [e] at h; simp [Kind.inAPersonsRecord] at h)
      (by intro e; rw [e] at h; simp [Kind.inAPersonsRecord] at h)
    have hna : st.kind ≠ .agentOf := by intro e; rw [e] at h; simp [Kind.inAPersonsRecord] at h
    have hsp : sitsOf st.kind = .person := by
      revert h; cases st.kind <;> simp [Kind.inAPersonsRecord, sitsOf]
    rw [hsp] at hadm' hC
    simp [hna] at hC
    cases hq : a.place <;> rw [hq] at hadm' hC <;> simp [Sits.admits, Place.owner?] at hadm' hC
    exact ⟨_, rfl, hC.symm⟩
  · -- whose agent an agent is
    intro h
    have hadm' := hadm (by rw [h]; decide) (by rw [h]; decide)
    rw [h] at hadm'
    cases hq : a.place <;> rw [hq] at hadm' <;> simp [sitsOf, Sits.admits] at hadm'
    exact ⟨_, rfl⟩
  · -- the owners' leave: in the record of the person it is for
    intro h
    have hadm' := hadm (by rw [h]; decide) (by rw [h]; decide)
    rw [h] at hadm' hC
    cases hq : a.place <;> rw [hq] at hadm' hC <;> simp [sitsOf, Sits.admits, Place.owner?] at hadm' hC
    exact ⟨_, rfl, hC.symm⟩
  · -- started only in the base
    intro h
    have hb : baseOnlyOf st.kind = true := by
      revert h; cases st.kind <;> simp [Kind.inThePolicy, Kind.inAPersonsRecord, baseOnlyOf]
    simpa [hb] using hbase
  · -- a row sits in a cell
    intro h
    rw [h] at hshape
    have hr : (Table.v5.entry Kind.row).lasts = .untilReplaced := rfl
    rw [hr] at hshape
    rcases hshape with h1 | h1 | h1
    · exact absurd h1.1 (by decide)
    · exact h1.2.2
    · exact absurd rfl h1.2.1

end Machine.Proofs.Ed3.F_Identity3
