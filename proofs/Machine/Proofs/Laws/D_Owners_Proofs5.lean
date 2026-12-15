import Machine.Laws.D_Owners

/-! # D_Owners: proofs, fifth file (run 3, stage 2)

Against the frozen core `d7a609cc`. Imports no other D proof file. -/

namespace Machine.Proofs.D5
open Machine

/-! ## What a taken verdict of `Table.v3` gives -/

theorem ite2_taken {c1 c2 : Bool} {w : Why} {y : Verdict}
    (h : (if c1 = true then Verdict.refused .live else if c2 = true then Verdict.refused w else y)
      = .taken) : c1 = false ∧ c2 = false := by
  cases c1 <;> cases c2 <;> simp_all

theorem taken_parts {base : BaseRecord} {s : State} {a : Act}
    (h : judge Table.v3 base s a = .taken) :
    (∃ out, liveWith Table.v3.staleInLive a s.started s.ended out = true) ∧
    ∃ now si out, Backed a s.started s.sent s.ended now si Table.v3 out = true := by
  unfold judge at h
  obtain ⟨h1, h2⟩ := ite2_taken h
  simp only [Bool.or_eq_false_iff, Bool.not_eq_false'] at h1 h2
  exact ⟨⟨_, h1.1⟩, _, _, _, h2⟩

theorem backed_starts {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {out : List Id}
    (h : Backed a started sent ended now si Table.v3 out = true) :
    ∀ st ∈ a.starts, startBacked Table.v3 a started sent ended now si st out = true := by
  unfold Backed at h
  simp only [Bool.and_eq_true, List.all_eq_true] at h
  exact h.1.2

theorem startBacked_ownerState {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {out : List Id} {st : Start}
    (h : startBacked Table.v3 a started sent ended now si st out = true)
    (hk : st.kind = .ownerState) :
    tBacked Table.v3 a started sent now = true ∨ makes Table.v3 a started = true := by
  unfold startBacked at h
  simp only [Bool.and_eq_true] at h
  have h2 := h.2
  have hc : codeStarter Table.v3 .ownerState (Table.v3.entry .ownerState).startedBy = .winning := rfl
  simp only [hk, hc, Bool.or_eq_true, Bool.and_eq_true] at h2
  rcases h2 with h2 | h2
  · exact .inl h2
  · exact .inr h2.1.1

theorem startBacked_lane {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {out : List Id} {st : Start}
    (h : startBacked Table.v3 a started sent ended now si st out = true)
    (hk : st.kind = .lane) :
    makes Table.v3 a started = true ∧ (a.starts.filter (fun x => x.kind == .lane)).length = 1 := by
  unfold startBacked at h
  simp only [Bool.and_eq_true] at h
  have h2 := h.2
  have hc : codeStarter Table.v3 .lane (Table.v3.entry .lane).startedBy = .making := rfl
  simp only [hk, hc, Bool.and_eq_true, beq_iff_eq] at h2
  exact ⟨h2.1.1, h2.1.2⟩

theorem anyOwnerState_of {started : List Item} {x : Id} {os : OwnerState}
    (h : ownerState started = some (x, os)) : ∃ it ∈ started, it.kind = .ownerState := by
  unfold ownerState at h
  split at h
  · rename_i it hit
    have := List.mem_of_getLast? hit
    simp only [List.mem_filter, beq_iff_eq] at this
    exact ⟨it, this.1, this.2⟩
  · cases h

theorem not_unmade_of {started : List Item} {x : Id} {os : OwnerState}
    (h : ownerState started = some (x, os)) : unmade started = false := by
  obtain ⟨it, hit, hk⟩ := anyOwnerState_of h
  simp only [unmade, Bool.not_eq_false', List.any_eq_true, Bool.or_eq_true, beq_iff_eq]
  exact ⟨it, hit, .inr hk⟩

theorem kind_of_statesOf {a : Act} {os : OwnerState} (h : os ∈ statesOf a) :
    ∃ st ∈ a.starts, st.kind = .ownerState ∧ st.payload = .body (.owners os) := by
  obtain ⟨st, hst, hp⟩ := List.mem_filterMap.1 h
  refine ⟨st, hst, ?_⟩
  by_cases hk : st.kind = .ownerState
  · simp only [hk, beq_self_eq_true, ite_true] at hp
    refine ⟨hk, ?_⟩
    split at hp
    · rename_i os'' hpl; cases hp; exact hpl
    · cases hp
  · simp [hk] at hp

/-! ## Laws 17, 21 -/

theorem noSetOfOwnersGainsByAShorterTimer : Machine.Laws.noSetOfOwnersGainsByAShorterTimer := by
  intro base s a x os os' hj ho hos' ht
  obtain ⟨-, now, si, out, hb⟩ := taken_parts hj
  obtain ⟨st, hst, hk, hpl⟩ := kind_of_statesOf hos'
  have hsb : tBacked Table.v3 a s.started s.sent now = true := by
    rcases startBacked_ownerState (backed_starts hb st hst) hk with h | h
    · exact h
    · simp [makes, not_unmade_of ho] at h
  unfold tBacked at hsb
  rw [ho] at hsb
  simp only [Bool.and_eq_true, Bool.or_eq_true] at hsb
  rcases hsb.2 with hw | hs
  · exact hw
  · exfalso
    unfold bySilence at hs
    split at hs
    · cases hs
    · rename_i os'' hss
      simp only [Bool.and_eq_true, beq_iff_eq] at hs
      obtain ⟨⟨⟨⟨-, hlen⟩, -⟩, heq⟩, -⟩ := hs
      obtain ⟨y, hy⟩ := List.length_eq_one_iff.1 hlen
      rw [hy, List.mem_singleton] at hst
      subst hst
      have : startsState a = some os' := by
        simp [startsState, hy, hk, hpl]
      rw [this] at hss
      cases hss
      exact ht (by rw [heq])

/-! ## Law 55 -/

theorem aLaneIsMadeOnce : Machine.Laws.aLaneIsMadeOnce := by
  intro base s a hsound hj ⟨st, hst, hk⟩
  obtain ⟨⟨out, hl⟩, now, si, out', hb⟩ := taken_parts hj
  obtain ⟨hmk, hlen⟩ := startBacked_lane (backed_starts hb st hst) hk
  have hu : unmade s.started = true := by
    simp only [makes, Bool.and_eq_true] at hmk; exact hmk.1.2
  refine ⟨hu, hlen, ?_⟩
  have hstep : (step Table.v3 base s a).1 = s.take a (judgingPoint Table.v3 s a)
      (actRoot a s.started (base.at (judgingPoint Table.v3 s a).base).agents) := by
    simp [step, hj]
  rw [hstep]
  unfold openOf
  dsimp only [State.take]
  have hnone : s.started.find? (fun it => it.kind == .lane) = none := by
    rw [List.find?_eq_none]
    intro it hit hk'
    simp only [unmade, Bool.not_eq_true', List.any_eq_false, Bool.or_eq_true, beq_iff_eq,
      not_or] at hu
    exact (hu it hit).1 (by simpa using hk')
  rw [List.find?_append, hnone, Option.none_or]
  simp only [liveWith, Bool.and_eq_true, List.all_eq_true] at hl
  simp only [State.sound, Bool.and_eq_true, List.all_eq_true] at hsound
  split
  · rename_i hf
    exfalso
    rw [List.find?_eq_none] at hf
    exact hf _ (List.mem_map.2 ⟨st, hst, rfl⟩) (by simp [hk])
  · rename_i it hf
    obtain ⟨x, hx, rfl⟩ := List.mem_map.1 (List.mem_of_find?_eq_some hf)
    have hfresh := hl.1.1.1.1 x hx
    simp only [Bool.not_eq_true'] at hfresh
    have h1 : x.id ∉ s.ended := fun h => by
      have := hsound.1.2 _ h
      rw [hfresh] at this; cases this
    have h2 : x.id ∉ a.ends := fun h => by
      have := (hl.1.1.2 _ h).1
      rw [hfresh] at this; cases this
    simp [h1, h2]

/-! ## Laws 19, 21: an "I am here" -/

/-- Laws 19, 21. -/
theorem anIAmHereIsTakenWhileSheOwns : Machine.Laws.anIAmHereIsTakenWhileSheOwns := by
  intro base s p o a i hu hfo hko hho hso hi hsend hplace hcause hstarts hends hstands hway hsig
  have hd : draftStanding (base.at (judgingPoint Table.v3 s a).base) s a = [] := by
    unfold draftStanding; rw [hsend]; split <;> simp_all
  have hstood : stood a s.started = [o] := by
    simp [stood, hstands, hfo, hho, hsend]
  have hne : ¬ ∃ x, x ∈ s.started ∧ x.id = i := fun ⟨x, hx, he⟩ => hi x hx he
  have e1 : (Table.v3.entry .here).sits = .fixed := rfl
  have e2 : (Table.v3.entry .here).lasts = .mark := rfl
  have e3 : (Table.v3.entry .here).baseOnly = false := rfl
  have e4 : codeStarter Table.v3 .here (Table.v3.entry .here).startedBy = .herself := rfl
  have e5 : (Table.v3.entry .here).level = .is 0 := rfl
  have e6 : Table.v3.signInAtJudging = true := rfl
  have e7 : Table.v3.signFixed = true := rfl
  have e8 : (Table.v3.entry .here).naming = .never := rfl
  have e9 : ¬ Table.v3.code.maxAct < 2 := by decide
  have hsg : ¬ ((isBase s.started = true ∨ Option.any (fun x => x.snd.signatures) (ownerState s.started) = true) ∧
      signed a (base.at (judgingPoint Table.v3 s a).base).toSignIns = false) := by
    rintro ⟨h1, h2⟩
    obtain ⟨k, hk, hkm⟩ := hsig (by simpa [signaturesOn, inBase, hu] using h1)
    simp [signed, hsend, hk] at h2
    exact h2 hkm
  unfold judge
  simp only [hd, policyFor] at *
  simp [liveWith, hstarts, hends, hstands, hso, distinct, namesOk, Backed, placed, hplace,
    caused, hcause, hsend, Party.isReaction, hfo, hko, hho, startBacked, payloadOk, ownsNow, hstood,
    onKeys, mustSign, refuser, levelAt, restsOnSilence, bySilence, startsState, timerOnShape,
    contentOf, Act.level, maxOf, statesOf, oncePerSlot, hway, hu, openFor, hne, e1, e2, e3, e4, e5, e6, e7, Sits.admits, e8, e9, hsg]

/-! ## Law 21: the clock -/

namespace HerAnswer
def own1 : Item := { id := 1, kind := .ownership, holder := .person 1, payload := .body .none, place := .fixed }
def os2 : OwnerState := { seats := [⟨1, 1, 1⟩], T := 1 }
def st2 : Item := { id := 2, kind := .ownerState, holder := .system, payload := .body (.owners os2), slot := some (0,0), place := .fixed }
def lane3 : Item := { id := 3, kind := .lane, holder := .system, payload := .body .none, place := .fixed }
def lent4 : Item := { id := 4, kind := .lent, holder := .agent 9, payload := .body .none, place := .fixed, src := some 1, hangs := true }
def ch5 : Item := { id := 5, kind := .challenge, holder := .person 2, payload := .body (.person 1), place := .fixed }
def s : State := { started := [own1, st2, lane3, lent4, ch5] }
def base : BaseRecord := [{ ways := [0], signedIn := [1, 2] }]
def a : Act := { id := .picked (.person 1) 0 0, sender := { who := .person 1 }, place := .fixed, ends := [4], standsOn := [1] }
end HerAnswer

/-- False: owner 1, challenged by 2, ends on the fixed path a lend of hers to
her agent (hanging on her ownership). The act is hers, taken, on the fixed
path, and the owner state keeps `stops = FixedAct.all`; but it starts no item
that answers and ends neither a voice of hers nor the lane, so
`stoppedBySent` does not see it: her time has still run out. The state is
reached: it is its own well-begun first state, with an empty history. -/
theorem herAnswerStopsHerClock_false : ¬ Machine.Laws.herAnswerStopsHerClock := by
  intro h
  have hr : Machine.Laws.reachedLane HerAnswer.base HerAnswer.s :=
    ⟨HerAnswer.s, [], by decide +kernel, by decide +kernel, rfl⟩
  have := h.1 HerAnswer.base HerAnswer.s HerAnswer.a 1 2 HerAnswer.os2 hr
    (by decide +kernel) rfl rfl (by decide +kernel) (by decide +kernel) rfl rfl (some 0) {}
  revert this
  decide +kernel

namespace SecondChallenge
def L : State := State.lane [⟨1, 1, 1⟩, ⟨2, 2, 1⟩] 0 3 4
def sCh : Start := { id := 5, kind := .challenge, holder := .person 2, payload := .body (.person 1) }
def chq : Act := { id := .picked (.person 2) 0 0, sender := { who := .person 2 }, place := .fixed, starts := [sCh], standsOn := [2] }
def osN : OwnerState := { seats := [⟨10, 1, 1⟩, ⟨2, 2, 1⟩], T := 2 }
def sO : Start := { id := 10, kind := .ownership, holder := .person 1, payload := .body .none }
def sS : Start := { id := 11, kind := .ownerState, holder := .person 2, payload := .body (.owners osN), slot := some (0,0), replaces := some 3 }
def oa : Act := { id := .picked (.person 2) 0 1, sender := { who := .person 2 }, place := .fixed, starts := [sO, sS], ends := [1], standsOn := [3] }
def B : BaseRecord := [{ ways := [0], signedIn := [1, 2] }]
end SecondChallenge

/-- False: in a lane whose first owner state has T = 0 (so `wins []`), owner 2
challenges owner 1, then by an owner act re-seats 1 under a new ownership id.
The challenge is still open, but `timedOut` reads only what came after her
seat's ownership (`challengesOwnership`), and her seat now names the new id:
her time no longer runs out. An act of somebody else changed her clock. -/
theorem aSecondChallengeChangesNothing_false : ¬ Machine.Laws.aSecondChallengeChangesNothing := by
  intro h
  have := h SecondChallenge.B [⟨1, 1, 1⟩, ⟨2, 2, 1⟩] 0 3 4 none false [SecondChallenge.chq]
    SecondChallenge.oa 1 (by decide) (by decide +kernel) (by decide +kernel) (some 0) {}
  revert this
  decide +kernel

end Machine.Proofs.D5
