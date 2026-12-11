import Softland.M1.Walks

/-!
# M1 runs every walk: `Theory.Runs`, proved

Each walk is the history of `Softland.M1.Walks`. Every fact about one state
is a computation, checked by the kernel (`decide`); no `native_decide`. The
facts that speak of every party or every thing (W3, W5, W7) are proved from
what the state holds.
-/

namespace Softland.M1.Runs

open Softland.Theory Softland.M1 Softland.M1.Walks

theorem inside_of (c : Code) (h : List Act) (hh : allInside c h = true) : (design c).m.Inside h :=
  fun a ha => List.all_eq_true.mp hh a ha

theorem reached_of (c : Code) (h : List Act) (hh : allInside c h = true) :
    (design c).Reached (runH c h) := ⟨h, inside_of c h hh, rfl⟩

theorem reached_step (c : Code) {s : St} (hs : (design c).Reached s) (a : Act)
    (ha : insideB c a = true) : (design c).Reached (step c s a) :=
  (design c).m.reach_trans hs ((design c).m.reach_step s a ha)

theorem reached_run (c : Code) {s : St} (hs : (design c).Reached s) (h : List Act)
    (hh : allInside c h = true) : (design c).Reached ((machine c).run s h) :=
  (design c).m.reach_trans hs ⟨h, inside_of c h hh, rfl⟩

theorem says_is {c : Code} {s : St} {L : Layer} {x : Thing} (v : S) (h : saysB s L x = v) :
    (design c).says s L x = saysOf v := by
  show saysOf (saysB s L x) = saysOf v
  rw [h]

theorem reads_is {c : Code} {s : St} {L : Layer} {x : Thing} (v : S) (h : readsB s L x = v) :
    (design c).reads s L x = saysOf v := by
  show saysOf (readsB s L x) = saysOf v
  rw [h]

theorem S.over_silent (v : S) : v.over .silent = v := by cases v <;> rfl

/-- A fresh own layer, silent, held by her alone and following G, reads at
every thing what G says. -/
theorem reads_fresh_own (s : St) (p : Party) (hs : (s.get (.own p)).says = [])
    (hb : (s.get (.own p)).below = [(.ground, none)]) (hh : (s.get (.own p)).holders = [p])
    (y : Thing) : readsB s (.own p) y = saysB s .ground y := by
  cases y with
  | bound => rfl
  | plain n =>
    have hsee : mayB s p .see .ground (.plain n) = true := by
      simp [mayB, seeRule]
    simp only [readsB, hs, hb, hh, beneath, lookupS, List.all, hsee]
    cases saysB s .ground (.plain n) <;> simp [S.over]

/-! ## The walks -/

theorem w1 : d0.W1 := by
  refine ⟨w1s, p1, p0, w1ask, w1rep, w1rep', .ground, x0, .ground,
    reached_of code0 w1pre (by decide), by decide, by decide, by decide, rfl, by decide, by decide,
    rfl, rfl, by decide, w1s1, rfl, by decide, by decide, rfl, rfl, by decide, rfl, rfl, by decide,
    by decide⟩

theorem w2 : d0.W2 := by
  refine ⟨w2s, p0, p1, w2a, w2b, x0, 5, reached_of code0 w2pre (by decide), by decide, by decide,
    by decide, rfl, by decide, by decide, (by exact says_is .silent (by decide)), (by exact says_is .silent (by decide)), rfl, rfl,
    by decide, w2s1, rfl, (by exact says_is (.value 5) (by decide)), by decide, (by exact reads_is (.value 5) (by decide)), rfl, rfl,
    by decide, (by exact says_is (.value 5) (by decide))⟩

theorem w3_holders : ∀ q, d0.holds w3s q d0.ground → q = p0 := by
  intro q hq
  have e : (w3s.get .ground).holders = [p0] := by decide
  have hq' : (w3s.get .ground).holders.contains q = true := hq
  rw [e] at hq'
  simpa using hq'

theorem w3 : d0.W3 := by
  refine ⟨w3s, p0, p1, p2, w3a2, w3a3, w3h4, w3a5, x0, x1,
    reached_of code0 w3pre (by decide), by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide, w3_holders, by decide, by decide, by decide, by decide, rfl,
    by decide, w3s2, rfl, by decide, rfl, by decide, w3s3, rfl, by decide, by decide, by decide,
    by decide, w3s4, rfl, by decide, rfl, by decide, by decide, by decide⟩

theorem w4 : d0.W4 := by
  refine ⟨w4s, p0, g0, r0, w4a1, w4a2, w4a3, w4a4, w4a5, x0, 7,
    reached_of code0 w4pre (by decide), by decide, by decide, by decide, by decide, by decide,
    rfl, rfl, rfl, by decide, rfl, by decide, w4s1, rfl, by decide, by decide, rfl, rfl,
    by decide, w4s2, rfl, (by exact says_is (.value 7) (by decide)), rfl, by decide, w4s3, rfl, by decide, by decide,
    rfl, by decide, w4s4, rfl, by decide, by decide, rfl, rfl, by decide, by decide⟩

theorem w5 : d0.W5 := by
  refine ⟨w5s, p1, w5a, w5b, x0, 3, reached_of code0 w5pre (by decide), by decide, by decide,
    rfl, by decide, by decide, w5s1, rfl, by decide, by decide, by decide, by decide, ?_, rfl, rfl,
    by decide, (by exact says_is (.value 3) (by decide))⟩
  intro y
  exact congrArg saysOf (reads_fresh_own w5s1 p1 (by decide) (by decide) (by decide) y)

theorem w6 : d0.W6 := by
  refine ⟨w6s, p0, p1, w6a1, w6a2, w6a3, w6a4, x0, 1, 2,
    reached_of code0 w6pre (by decide), by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide, (by exact says_is (.value 1) (by decide)), (by exact says_is .silent (by decide)), rfl, by decide,
    w6s1, rfl, by decide, rfl, by decide, w6s2, rfl, by decide, (by exact reads_is (.value 1) (by decide)), rfl,
    by decide, w6s3, rfl, (by exact says_is (.value 2) (by decide)), (by exact reads_is (.value 2) (by decide)), rfl, rfl, by decide,
    by decide⟩

theorem w7_ties : ∀ q dd, d0.may w7s1 q dd d0.ground x0 →
    TiesTo d0 w7s1 dd d0.ground x0 (fun r => d0.holds w7s1 r d0.ground) q := by
  have hh : (w7s1.get .ground).holders = [p0] := by decide
  have hg : (w7s1.get .ground).grants = [] := by decide
  have hse : (w7s1.get .ground).seers = [] := by decide
  have hcl : (w7s1.get .ground).closed = false := by decide
  have hold0 : d0.holds w7s1 p0 d0.ground := by decide
  intro q dd hmay
  by_cases hq : q = p0
  · subst hq
    exact TiesTo.atRoot _ hold0 hmay
  · cases dd with
    | see =>
      have hmay0 : d0.may w7s1 p0 Deed.see d0.ground x0 := by decide
      have hcf : d0.cameFrom w7s1 q Deed.see d0.ground x0 p0 := by
        show cameFromB w7s1 q .see .ground x0 p0 = true
        simp [cameFromB, holdsB, hh, hg]
        exact hq
      exact TiesTo.through q p0 hmay hcf (TiesTo.atRoot (root := fun r => d0.holds w7s1 r d0.ground) p0 hold0 hmay0)
    | change =>
      exfalso
      have h' : mayB w7s1 q .change .ground x0 = true := hmay
      simp [mayB, startMayLS, seeRule, hh, hg, hse, hcl] at h'
      exact hq h'
    | give =>
      exfalso
      have h' : mayB w7s1 q .give .ground x0 = true := hmay
      simp [mayB, startMayLS, seeRule, hh, hg, hse, hcl] at h'
      exact hq h'

theorem w7 : d0.W7 := by
  refine ⟨w7s, p1, p0, w7a, x0, 4, reached_of code0 w7pre (by decide), by decide, by decide,
    by decide, (by exact says_is (.value 4) (by decide)), (by exact says_is .silent (by decide)), by decide, rfl, rfl, by decide, w7s1, rfl,
    (by exact says_is (.value 4) (by decide)), by decide, w7_ties⟩

theorem w8 : d0.W8 := by
  have hs : d0.Reached w8s := reached_of code0 w8pre (by decide)
  have hne : saysB (step code0 w8s3 w8a5) .ground x0 = .silent := by decide
  refine ⟨w8s, p0, p1, p2, w8P, w8h1, w8h2, w8a3, w8a5, x0, 9, hs, by decide, by decide,
    by decide, by decide, by decide, by decide, (by exact says_is .silent (by decide)), (by exact reads_is .silent (by decide)),
    (by exact reads_is .silent (by decide)), by decide, w8s1, rfl, (by exact says_is (.value 9) (by decide)), (by exact says_is .silent (by decide)),
    by decide, w8s2, rfl, (by exact reads_is (.value 9) (by decide)), (by exact reads_is .silent (by decide)), (by exact says_is .silent (by decide)),
    by decide, rfl, by decide, w8s3, rfl, (by exact says_is (.value 9) (by decide)), (by exact reads_is (.value 9) (by decide)), by decide,
    rfl, by decide, ?_, ?_⟩
  · show saysOf (saysB (step code0 w8s3 w8a5) .ground x0) ≠ Overlay.Says.value 9
    rw [hne]
    intro h
    cases h
  · show saysOf (readsB (step code0 w8s3 w8a5) (.own p2) x0) =
      saysOf (saysB (step code0 w8s3 w8a5) .ground x0)
    rw [hne]
    exact congrArg saysOf (show readsB (step code0 w8s3 w8a5) (.own p2) x0 = .silent by decide)

theorem w9 : ∃ d' : Design sorts, d0.W9 d' := by
  refine ⟨d1, w9s, p1, p0, w9q, w9b, w9a, w9r, .ground, x0,
    reached_of code0 w9pre (by decide), rfl, rfl, by decide, rfl, rfl, by decide, by decide,
    by decide, keepsOldAnswers, takesNothingFromInside, by decide, rfl, by decide, by decide,
    w9s1, rfl, by decide, rfl, rfl, by decide, by decide⟩

theorem w10 : d0.W10 := by
  refine ⟨w10s, p1, p0, w10L, w10a, w10b, w10c, x0, reached_of code0 w10pre (by decide),
    by decide, by decide, by decide, by decide, by decide, by decide, rfl, rfl, by decide, w10s1,
    rfl, by decide, rfl, rfl, by decide, by decide, w10s2, rfl, by decide, by decide, rfl,
    by decide, by decide⟩

/-- **M1 runs every walk** (`Theory.Runs`), before a deploy; W9 across the
deploy to `code1`. -/
theorem runs : Runs d0 := ⟨w1, w2, w3, w4, w5, w6, w7, w8, w9, w10⟩

end Softland.M1.Runs
