import Machine.Proofs.Laws.EZBasic

/-!
# Verdicts that do not read a thing (sections F, G, H and J of
`Machine/Laws.lean`)

Each statement here says that the judge gives the same verdict to two inputs
that differ in one thing only: the base's cap, whether causes are checked.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Laws
open Machine Machine.Proofs

/-- The judge, written out. -/
theorem judge_eq (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    judge t base s a =
      if !liveWith t.staleInLive a s.started s.ended then .refused .live
      else if !Backed a s.started s.ended (judgingPoint t s a) (signInsFor t base s a) t then
        .refused (if placed t a s.started then .backed else .code)
      else
        match refuser a (viewOf t s a) (openFor t s) (base.at (judgingPoint t s a).base)
          (levelAt t s (judgingPoint t s a) a) t.code with
        | some w => .refused w
        | none => .taken := rfl

theorem foldl_max_le : ∀ (ns : List Nat) (k b : Nat), k ≤ b → (∀ n ∈ ns, n ≤ b) →
    ns.foldl max k ≤ b
  | [], _, _, hk, _ => hk
  | m :: ns, k, b, hk, h => by
    rw [List.foldl_cons]
    exact foldl_max_le ns _ b (Nat.max_le.2 ⟨hk, h m (List.mem_cons_self ..)⟩)
      (fun n hn => h n (List.mem_cons_of_mem _ hn))

/-- Below level 2 no refuser reads the cap. -/
theorem refuser_cap {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code}
    (hl : level < 2) (x : Option Nat) :
    refuser a v o pol level c = refuser a v o { pol with cap := x } level c := by
  have h2 : decide (2 ≤ level) = false := by simp; omega
  have h3 : decide (3 ≤ level) = false := by simp; omega
  have hm : mayMake { pol with cap := x } a = mayMake pol a := rfl
  simp only [refuser, h2, h3, Bool.false_and, hm]

/-- Law 50. -/
theorem aSettingAboveTheCapIsKept : Machine.Laws.aSettingAboveTheCapIsKept := by
  intro base base' s a hk he hpol
  have hsi : signInsFor Table.v3 base s a = signInsFor Table.v3 base' s a := by
    show (policyFor base s a).toSignIns = (policyFor base' s a).toSignIns
    have := congrArg (fun p : Policy => p.toSignIns) hpol
    exact this
  have hlev : levelAt Table.v3 s (judgingPoint Table.v3 s a) a < 2 := by
    unfold levelAt
    split
    · omega
    · have : a.level Table.v3 s.started ≤ 1 := by
        unfold Act.level maxOf
        rw [he]
        refine foldl_max_le _ 0 1 (by omega) (fun n hn => ?_)
        simp only [List.map_nil, List.append_nil, List.mem_map] at hn
        obtain ⟨st, hst, rfl⟩ := hn
        rw [hk st hst]
        exact Nat.le_refl _
      omega
  have hr : refuser a (viewOf Table.v3 s a) (openFor Table.v3 s)
      (base.at (judgingPoint Table.v3 s a).base)
      (levelAt Table.v3 s (judgingPoint Table.v3 s a) a) Table.v3.code =
      refuser a (viewOf Table.v3 s a) (openFor Table.v3 s)
      (base'.at (judgingPoint Table.v3 s a).base)
      (levelAt Table.v3 s (judgingPoint Table.v3 s a) a) Table.v3.code := by
    rw [refuser_cap hlev none, refuser_cap (pol := base'.at _) hlev none]
    exact congrArg (fun p => refuser a (viewOf Table.v3 s a) (openFor Table.v3 s) p
      (levelAt Table.v3 s (judgingPoint Table.v3 s a) a) Table.v3.code) hpol
  rw [judge_eq, judge_eq, hsi, hr]

/-- The table of the third pass with causes left unchecked. -/
abbrev v3NoCauses : Table := { Table.v3 with causes := false }

theorem caused_none {t : Table} {a : Act} {started : List Item} (hc : a.cause = none)
    (hr : a.sender.who.isReaction = false) : caused t a started = true := by
  simp [caused, hc, hr]

/-! The functions that walk a list do not unfold by `rfl` across the two
tables, so each is shown alike by its own induction, and the rest follows. -/

theorem answers_N : answers v3NoCauses = answers Table.v3 := rfl

theorem openChallenges_N (p : Nat) :
    ∀ l, openChallenges v3NoCauses p l = openChallenges Table.v3 p l
  | [] => rfl
  | x :: xs => by simp only [openChallenges, answers_N, openChallenges_N p xs]

theorem timedOut_N : timedOut v3NoCauses = timedOut Table.v3 := by
  funext l tm now p; simp only [timedOut, openChallenges_N]

theorem bySilence_N : bySilence v3NoCauses = bySilence Table.v3 := by
  funext a l now os v; simp only [bySilence, timedOut_N]

theorem tBacked_N : tBacked v3NoCauses = tBacked Table.v3 := by
  funext a l now; simp only [tBacked, bySilence_N]

theorem startBacked_N : startBacked v3NoCauses = startBacked Table.v3 := by
  funext a s e n si st; simp only [startBacked, tBacked_N]; rfl

theorem endBacked_N : endBacked v3NoCauses = endBacked Table.v3 := by
  funext a s e n x; simp only [endBacked, tBacked_N]; rfl

theorem levelAt_N : levelAt v3NoCauses = levelAt Table.v3 := by
  funext s n a; simp only [levelAt, restsOnSilence, bySilence_N]; rfl

/-- An act with no cause, of a sender that is no stored reaction, is judged
alike whether causes are checked or not. -/
theorem judge_causes {base : BaseRecord} {s : State} {a : Act} (hc : a.cause = none)
    (hr : a.sender.who.isReaction = false) :
    judge Table.v3 base s a = judge v3NoCauses base s a := by
  have hB : Backed a s.started s.ended (judgingPoint Table.v3 s a) (signInsFor Table.v3 base s a)
      Table.v3 =
      Backed a s.started s.ended (judgingPoint v3NoCauses s a) (signInsFor v3NoCauses base s a)
      v3NoCauses := by
    have h1 : caused Table.v3 a s.started = true := caused_none hc hr
    have e1 : Table.v3.causes = true := rfl
    have e2 : v3NoCauses.causes = false := rfl
    simp only [Backed, h1, e1, e2, hr, Bool.and_false, Bool.or_false, Bool.not_true,
      Bool.not_false, Bool.true_or, Bool.false_or, Bool.and_true, startBacked_N, endBacked_N]
    rfl
  rw [judge_eq, judge_eq, hB, levelAt_N]
  rfl

/-- Laws 42, 45. -/
theorem aPersonIsNeverHeldBack : Machine.Laws.aPersonIsNeverHeldBack := by
  intro base l a hc hr
  have hco : l.causeOk a = true := by simp [Line.causeOk, hc]
  show l.answer Table.v3 base a = l.answer v3NoCauses base a
  unfold Line.answer
  have e1 : Table.v3.idsOnce = true := rfl
  have e2 : v3NoCauses.idsOnce = true := rfl
  have e3 : Table.v3.causes = true := rfl
  have e4 : v3NoCauses.causes = false := rfl
  simp only [e1, e2, e3, e4, hco, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false,
    Bool.true_and]
  rw [judge_causes hc hr]

end Machine.Proofs.Laws
