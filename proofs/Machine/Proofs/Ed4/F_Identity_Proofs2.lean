import Machine.Contract
import Machine.Proofs.Ed4.F_Identity_Proofs

/-!
# F_Identity, run 5, stage 3, tier 2 (opus)

Given: `anOwnerCountsOnce`, `noRightReachesThePolicyOrAPersonsRecord`.
Neither statement is closed here (see `R5/sections/F_Identity-prove2.md`).
What this file holds are the first steps of the congruence both second
halves need: the judge read with a filtered `standsOn`. Each lemma says how
one reader of `standsOn` moves when the act stands on fewer ids.

No `sorry`, no `native_decide`, no axiom of ours.
-/

namespace Machine.Proofs.Ed4.F_Identity2

open Machine Machine.Contract

/-- The act with fewer ids to stand on. -/
abbrev dropIds (a : Act) (p : Id → Bool) : Act := { a with standsOn := a.standsOn.filter p }

theorem find_id {started : List Item} {i : Id} {it : Item} (h : find started i = some it) :
    it.id = i := by
  unfold find at h
  have := List.find?_some h
  simpa using this

/-- `stood` of an act standing on fewer ids is `stood` filtered by the same
test, read on each item's id. -/
theorem filterMap_find_filter (started : List Item) (q : Item → Bool) (p : Id → Bool) :
    ∀ l : List Id, ((l.filter p).filterMap (find started)).filter q =
      ((l.filterMap (find started)).filter q).filter (fun it => p it.id)
  | [] => rfl
  | i :: l => by
    have ih := filterMap_find_filter started q p l
    cases hf : find started i with
    | none =>
      cases hp : p i <;> simp [List.filter_cons, List.filterMap_cons, hp, hf, ih]
    | some it =>
      have hid := find_id hf
      subst hid
      cases hp : p it.id <;> cases hq : q it <;>
        simp [List.filter_cons, List.filterMap_cons, hp, hf, hq, ih]

theorem stood_dropIds (a : Act) (p : Id → Bool) (started : List Item) :
    stood (dropIds a p) started = (stood a started).filter (fun it => p it.id) :=
  filterMap_find_filter started (fun it => it.heldBy a.sender.who) p a.standsOn

/-- Off a part, no item holds a right now (the first half of
`noRightReachesThePolicyOrAPersonsRecord`, through `rightNow`). -/
theorem rightNow_off_part {started : List Item} {it : Item} {pl : Place}
    (hpl : ∀ n, pl ≠ .part n) : rightNow started it pl = none := by
  unfold rightNow
  cases h : rightOn it pl with
  | none => rfl
  | some r =>
    obtain ⟨n, hn⟩ :=
      Machine.Proofs.Ed4.F_Identity.noRightReachesThePolicyOrAPersonsRecord_firstHalf it pl
        (by simp [h])
    exact absurd hn (hpl n)

/-- `liveWith` asks each id the act stands on the same thing alone: fewer
ids, still live. -/
theorem liveWith_dropIds {m : Stale} {a : Act} {started : List Item} {ended : List Id}
    {outside : List Id} (p : Id → Bool) (h : liveWith m a started ended outside = true) :
    liveWith m (dropIds a p) started ended outside = true := by
  rw [liveWith_iff] at h ⊢
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  refine ⟨h1, h2, h3, fun i hi => h4 i (List.mem_filter.mp hi).1, h5⟩

/-- The code's first refuser reads only how many ids the act stands on:
fewer ids, no new refusal. -/
theorem codeObjects_dropIds {a : Act} {o : Open} {pol : Policy} {c : Code} (p : Id → Bool)
    (h : codeObjects a o pol c = false) : codeObjects (dropIds a p) o pol c = false := by
  have hl : (a.standsOn.filter p).length ≤ a.standsOn.length := List.length_filter_le _ _
  unfold codeObjects at h ⊢
  simp only [dropIds, Bool.or_eq_false_iff, decide_eq_false_iff_not, Nat.not_lt] at h ⊢
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := h
  exact ⟨⟨⟨⟨by omega, h2⟩, h3⟩, h4⟩, h5⟩

/-- The judge's test that a voice of another it names agrees to the act
asks each id alone. -/
theorem voicesAgree_dropIds {a : Act} {started : List Item} {c : Content} (p : Id → Bool)
    (h : ∀ i ∈ a.standsOn, (find started i).all (fun it =>
        it.kind != .voice || it.holder == a.sender.who ||
          (match it.payload with
           | .names c' _ => c' == c
           | _ => false)) = true) :
    ∀ i ∈ (dropIds a p).standsOn, (find started i).all (fun it =>
        it.kind != .voice || it.holder == (dropIds a p).sender.who ||
          (match it.payload with
           | .names c' _ => c' == c
           | _ => false)) = true :=
  fun i hi => h i (List.mem_filter.mp hi).1

end Machine.Proofs.Ed4.F_Identity2
