import Machine.Proofs.Ed4.D_Owners_Part1_Proofs
import Machine.Proofs.Ed4.D_Owners_Part2_Proofs2
import Machine.Proofs.Ed4.D_Owners_Part3_Proofs
import Machine.Proofs.Ed4.Stuck_Proofs

/-!
# D_Owners after neon (run 5, stage 3, after neon; edition 4, `Frozen: 28c5f962`)

The statements of D whose words changed after neon's check
(`R5/sections/D_Owners-after-neon.md`). The earlier proofs of five of them
(and of the "I am here") were taken out of `D_Owners_Part1_Proofs.lean`,
`D_Owners_Part2_Proofs.lean`, `D_Owners_Part2_Proofs2.lean` and
`D_Owners_Part3_Proofs.lean`; each is brought back here, mended. See
`R5/sections/D_Owners-prove-after-neon.md`.
-/

namespace Machine.Proofs.Ed4.D_Owners3

section Part1
open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached
open Machine.Proofs.Ed4.D_Owners_Part1

/-! ## Helpers after neon -/

theorem deployOpen_of {s : State} (hline : s.line = .base)
    (hnw : ∀ it ∈ s.started, it.kind ≠ .signInWay) : s.deployOpen = true := by
  simpa [State.deployOpen, hline] using hnw

theorem firstOwner_of {s : State} {k : Item} {w : Party} (hline : s.line = .base)
    (hk : s.started.head? = some k) (hkk : k.kind = .key) (hkh : k.holder = w) :
    s.firstOwner = some w := by
  simp [State.firstOwner, hline, hk, hkk, hkh]

theorem step_mono' (b : BaseRecord) (l : Line) (x : Act) :
    (∃ m, (l.step Table.v5 b x).state.started = l.state.started ++ m) ∧
      (∀ i ∈ l.state.ended, i ∈ (l.step Table.v5 b x).state.ended) := by
  rcases Line.step_state Table.v5 b l x with hsame | ⟨_, htk⟩
  · rw [hsame]; exact ⟨⟨[], by simp⟩, fun i hi => hi⟩
  · rw [htk]
    exact ⟨⟨_, rfl⟩, fun i hi => by simp [State.take, hi]⟩

theorem baseFold_mono : ∀ (h : List Act) (x : Line × BaseRecord),
    (∃ ext, (h.foldl (baseStep Table.v5) x).1.state.started = x.1.state.started ++ ext) ∧
      (∀ i ∈ x.1.state.ended, i ∈ (h.foldl (baseStep Table.v5) x).1.state.ended)
  | [], x => ⟨⟨[], by simp⟩, fun i hi => hi⟩
  | y :: rest, x => by
    rw [List.foldl_cons]
    obtain ⟨⟨e1, he1⟩, hm⟩ := baseFold_mono rest (baseStep Table.v5 x y)
    have hb : (baseStep Table.v5 x y).1 = x.1.step Table.v5 x.2
        (if Table.v5.baseAtOwnPosition then
          { y with stamp := { y.stamp with base := x.2.length - 1 } } else y) := rfl
    obtain ⟨⟨m, hm'⟩, hm2⟩ := step_mono' x.2 x.1 (if Table.v5.baseAtOwnPosition then
          { y with stamp := { y.stamp with base := x.2.length - 1 } } else y)
    rw [hb] at he1 hm
    exact ⟨⟨m ++ e1, by rw [he1, hm']; simp⟩, fun i hi => hm _ (hm2 i hi)⟩

/-- What the line after `a :: h` holds, read at its own record, extends what
the step of `a` at `b` holds: at the base, `a` is stamped at the newest point
already (`nextActAt`), so the base's own step of `a` is `l.step b a`. -/
theorem afterAt_mono {b : BaseRecord} {l : Line} {a : Act} (hna : nextActAt Table.v5 b l a)
    (h : List Act) :
    (∃ ext, (Line.afterAt b l (a :: h)).1.state.started =
        (l.step Table.v5 b a).state.started ++ ext) ∧
      (∀ i ∈ (l.step Table.v5 b a).state.ended, i ∈ (Line.afterAt b l (a :: h)).1.state.ended) := by
  rcases hna with ⟨hr, hst⟩ | ⟨hr, -⟩
  · have hline : l.state.line = .base := aReachedBaseSaysItIsTheBase hr
    have hs := hst rfl
    have ha' : (if Table.v5.baseAtOwnPosition then
        { a with stamp := { a.stamp with base := b.length - 1 } } else a) = a := by
      show { a with stamp := { a.stamp with base := b.length - 1 } } = a
      rw [← hs]
    have hb1 : (baseStep Table.v5 (l, b) a).1 = l.step Table.v5 b a := by
      show l.step Table.v5 b (if Table.v5.baseAtOwnPosition then
        { a with stamp := { a.stamp with base := b.length - 1 } } else a) = _
      rw [ha']
    have he : Line.afterAt b l (a :: h) = h.foldl (baseStep Table.v5) (baseStep Table.v5 (l, b) a) := by
      unfold Line.afterAt; rw [hline]; rfl
    rw [he]
    have := baseFold_mono h (baseStep Table.v5 (l, b) a)
    rw [hb1] at this
    exact this
  · obtain ⟨n, hn⟩ := aReachedLaneIsALane hr
    have he : Line.afterAt b l (a :: h) = (Line.after b (l.step Table.v5 b a) h, b) := by
      unfold Line.afterAt; rw [hn]; rfl
    rw [he]
    exact after_mono b h (l.step Table.v5 b a)

/-- Law 53, the other half, after neon's W17. Through the contract: yes. -/
theorem herVoiceIsTakenBack : Machine.Laws.herVoiceIsTakenBack := by
  intro b l p v a x os hn hos htb hfv hvk hvpl hvh hst hsw hapl hac has hae haso hcs hsig
  have hid : Table.v5.idsOf a = a := idsOf_of_starts_nil _ _ has
  have hvmem := find_mem' hfv
  have hsh := everyItemHasItsShape_v5 l.state (reached_of_next hn) v hvmem
  have hslot : v.slot = none := by
    have e : (Table.v3.entry Kind.voice).lasts = .whileSource := by decide
    simp [Item.shaped, hvk, e] at hsh
    exact hsh.2
  have hne : v.id ∉ l.state.ended := by
    have hcl := hst
    simp [stands, hfv, hslot, chainLive] at hcl
    exact hcl.1
  have hun := not_unmade_of_ownerState hos
  have hsi : siOf Table.v5 b l.state a =
      (policyFor b l.state a).toSignIns.atDeploy l.state := by
    have e : Table.v5.signInAtJudging = true := rfl
    simp only [siOf, nowOf, hid, e, ↓reduceIte, policyFor, judgingPoint_v5_v3]
  -- the end of a voice only takes away: level 0, so a closed lane takes it
  have hlev : ∀ now, levelAt Table.v5 l.state now a = 0 := by
    intro now
    have e : (Table.v5.entry Kind.voice).endLevel = 0 := by decide
    have ef : Kind.voice.endsFreely = true := rfl
    unfold levelAt
    split
    · rfl
    · simp [Act.level, has, hae, endLevel, hfv, hvk, e, ef, maxOf]
  apply judge_taken_iff.2
  refine ⟨?_, ?_, ?_⟩
  · apply refusedLive_eq_false_iff.2
    rw [hid]
    refine ⟨?_, ?_, ?_, ?_⟩
    · simp [liveWith, has, hae, haso, hne, distinct]
      exact ⟨v, hvmem, rfl⟩
    · simp [namesHers, has]
    · simp [haso]
    · intro _ _ e he
      rw [hae] at he
      simp only [List.mem_singleton] at he
      subst he
      simp [hfv, namesSee, hvh, hsw]
  · unfold backedOk
    rw [hid, hsi]
    apply Backed_iff.2
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp [placed, has, hae, hfv, hvpl, hapl]
    · simp [hsw]
    · simp [hsw]
    · rcases hcs with ⟨hdep, hway⟩ | ⟨hdep, hline, hnw, k, hk, hkk, hkh⟩
      · have hw : a.sender.verifier ∈ (policyFor b l.state a).toSignIns.ways := hway
        simp [hdep, hw, SignIns.atDeploy]
      · have hdo := deployOpen_of hline hnw
        have hfo := firstOwner_of hline hk hkk hkh
        simp [hdep, SignIns.atDeploy, hdo, hfo]
    · cases hm : mustSign Table.v5 a l.state.started l.state.line
      · rfl
      · have hon : signaturesOn Table.v5 l.state = true := by
          simp only [mustSign, hun, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true,
            Bool.or_eq_true] at hm
          exact signaturesOn_of hn hos hm.2
        obtain ⟨k, hk, hpk⟩ := hsig hon
        simp [signed, hsw, hk, hpk, SignIns.atDeploy]
    · simp [onKeys, hapl]
    · simp [caused, hac, hsw, Party.isReaction]
    · simp [has]
    · simp [has]
    · intro e he
      rw [hae] at he
      simp only [List.mem_singleton] at he
      subst he
      have e1 : (Table.v5.entry Kind.voice).endedBy = [.holder] := by decide
      have e2 : isPiece Table.v5 Kind.voice = false := by decide
      have e3 : Table.v5.tInCode = true := rfl
      simp [endBacked, hfv, codeEnders, e1, e2, e3, hvk, hvh, hsw, hos, htb]
  · unfold refusal
    rw [hid, hlev]
    apply refuser_none_iff.2
    have e1 : Table.v5.code.maxAct = 16 := rfl
    have e2 : Table.v5.code.refuseEmpty = true := rfl
    have e3 : Table.v5.code.eachStart = true := rfl
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · simp [codeObjects, has, hae, haso, statesOf, oncePerSlot, e1, e2, e3]
    · simp [policyObjects, has]
    · simp [closeObjects]
    · simp [limitObjects]
    · simp [ruleObjects]


/-- Law 53 (K339), after neon's W12: the later act read at the record the line
then has (`Line.afterAt`). Through the contract: yes (`Line.step_state`,
`Line.answer_taken`, `judge_taken_live`). -/
theorem aVoiceIsUsedUpByTheActItLetsThrough : Machine.Laws.aVoiceIsUsedUpByTheActItLetsThrough := by
  intro b l a c h hna hans v hv ⟨u, hu⟩ hvc hnc hct
  simp only [citedVoices, List.mem_filter, List.mem_filterMap] at hv
  obtain ⟨⟨i, hi, hfi⟩, hkind⟩ := hv
  have hid : v.id = i := by
    have := List.find?_some hfi
    simpa [find] using this
  have hfv : find l.state.started v.id = some v := by rw [hid]; exact hfi
  have hk : v.kind = .voice := by simpa using hkind
  have hmem : v ∈ l.state.started := (List.mem_of_find?_eq_some hfi)
  have hslv : v.slot = none := voicesSlotless b l a hna v hmem hk
  have hst := step_taken' hans
  have hend : v.id ∈ (l.step Table.v5 b a).state.ended := by
    rw [hst]
    show v.id ∈ l.state.ended ++ (Table.v5.idsOf a).ends ++ usedBy l.state (Table.v5.idsOf a)
    rcases voice_used (a := Table.v5.idsOf a) hfv hk hu
        (by rw [idsOf_standsOn, hid]; exact hi) with h1 | h1 | h1
    · simp [h1]
    · simp [h1]
    · simp [h1]
  obtain ⟨⟨e1, he1⟩, hm⟩ := afterAt_mono hna h
  have hend2 := hm _ hend
  have hfind2 : find (Line.afterAt b l (a :: h)).1.state.started v.id = some v := by
    rw [he1]
    have h0 : find (l.step Table.v5 b a).state.started v.id = some v := by
      rw [hst]
      show find (l.state.started ++ _) v.id = some v
      exact find_prefix hfv
    exact find_prefix h0
  have hj := Line.answer_taken hct
  have hlw := judge_taken_live hj
  simp only [liveWith, Bool.and_eq_true, List.all_eq_true, Bool.or_eq_true] at hlw
  have hc := hlw.1.2 v.id (by rw [idsOf_standsOn]; exact hvc)
  rcases hc with hc | hc
  · simp [hfind2] at hc
  · simp only [stands, hfind2, hslv] at hc
    have := hc.1.1
    simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte, chainLive, hfind2] at this
    simp [hend2] at this

end Part1

section Part2
open Machine Machine.Contract Machine.Laws Machine.Proofs.Ed4.Reached
open Machine.Proofs.Ed4.DOwnersPart2 Machine.Proofs.Ed4.D_Owners_Part22

/-- Laws 19, 20, 21. Through the contract: no (it unfolds `Act.level` only). -/
theorem levelZero_first : ∀ (s : State) (now : Stamp) (a : Act),
    (∀ st ∈ a.starts, st.kind = .here ∨ st.kind = .challenge ∨ st.kind = .voice ∨
      st.kind = .narrowing) →
    (∀ e ∈ a.ends, ∃ it, find s.started e = some it ∧ it.kind.endsFreely = true) →
    a.level Table.v5 s.started = 0 ∧ levelAt Table.v5 s now a = 0 := by
  intro s now a hs he
  have hl : a.level Table.v5 s.started = 0 := by
    refine Nat.le_zero.1 (maxOf_le fun n hn => ?_)
    rcases List.mem_append.1 hn with hn | hn
    · obtain ⟨st, hst, rfl⟩ := List.mem_map.1 hn
      rw [level_zero_kind (hs st hst)]; exact Nat.le_refl 0
    · obtain ⟨e, he', rfl⟩ := List.mem_map.1 hn
      rw [endLevel_free (he e he')]; exact Nat.le_refl 0
  refine ⟨hl, ?_⟩
  have := levelAt_le Table.v5 s now a
  omega

/-- Laws 19, 20, 21, after neon's W14: the level, and the verdict at a closed
lane is not the close's. Through the contract: yes (`judge_refused_close_iff`,
`refuser_ne_close_of_level_zero`, `idsOf_ends`). -/
theorem whatOnlyTakesAwayIsAtLevelZero : Machine.Laws.whatOnlyTakesAwayIsAtLevelZero := by
  refine ⟨levelZero_first, ?_⟩
  intro b l a _ _ hs he hj
  obtain ⟨-, -, hr⟩ := judge_refused_close_iff.1 hj
  unfold refusal at hr
  have hl := (levelZero_first l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a)
    (fun st hst => by
      obtain ⟨st0, hst0, hk⟩ := mem_idsOf_starts hst
      rw [hk]; exact hs st0 hst0)
    (fun e he' => he e (by rw [idsOf_ends] at he'; exact he'))).2
  rw [hl] at hr
  exact refuser_ne_close_of_level_zero hr


theorem refuser_congr_pol' (a : Act) (v : View) (o : Open) (P : Policy) (c : Option Nat)
    (g : List Rule) (lb : Bool) (lp : Option Nat) (level : Nat) (code : Code) (hfix : a.place = .fixed)
    (hlane : (o == .unmade && a.starts.any (fun st => st.kind == .lane)) = false)
    (hrow : ∀ st ∈ a.starts, st.kind ≠ .row) :
    refuser a v o { P with cap := c, globalRules := g, lanesByRight := lb, lanesPace := lp } level code =
      refuser a v o P level code := by
  rw [refuser_eq, refuser_eq]
  have h1 : codeObjects a o { P with cap := c, globalRules := g, lanesByRight := lb, lanesPace := lp } code =
      codeObjects a o P code := rfl
  have h2 : policyObjects a o { P with cap := c, globalRules := g, lanesByRight := lb, lanesPace := lp } = false := by
    unfold policyObjects
    cases hh : (o == .unmade && a.starts.any (fun st => st.kind == .lane)) <;>
      simp_all
  have h2' : policyObjects a o P = false := by
    unfold policyObjects
    cases hh : (o == .unmade && a.starts.any (fun st => st.kind == .lane)) <;>
      simp_all
  have h4 : limitObjects a v { P with cap := c, globalRules := g, lanesByRight := lb, lanesPace := lp } level =
      limitObjects a v P level := by
    unfold limitObjects; rw [hfix]; simp
  have h5 : ruleObjects a v { P with cap := c, globalRules := g, lanesByRight := lb, lanesPace := lp } level code =
      ruleObjects a v P level code := by
    unfold ruleObjects
    have : a.starts.any (fun st => st.kind == .row &&
        (v.rules.any (fun r => r.objects code.rulesBySee st v.rows) ||
          ({ P with cap := c, globalRules := g, lanesByRight := lb, lanesPace := lp } : Policy).globalRules.any
            (fun r => r.objects code.rulesBySee st (if code.globalByAct then none else v.rows)))) =
        false := by
      simp only [List.any_eq_false, Bool.and_eq_true]
      intro st hst h
      exact hrow st hst (by simpa using h.1)
    have h' : a.starts.any (fun st => st.kind == .row &&
        (v.rules.any (fun r => r.objects code.rulesBySee st v.rows) ||
          P.globalRules.any
            (fun r => r.objects code.rulesBySee st (if code.globalByAct then none else v.rows)))) =
        false := by
      simp only [List.any_eq_false, Bool.and_eq_true]
      intro st hst h
      exact hrow st hst (by simpa using h.1)
    rw [this, h']
  rw [h1, h2, h2', h4, h5]

/-- The first part of `onlyTheMakingOfALaneIsJudgedByThePolicy` (laws 19, 55):
a refusal in the policy's name is of the making of a lane. Through the contract:
yes (`judge_refused_policy_iff`, `refuser_policy_iff`). -/
theorem onlyTheMakingOfALaneIsJudgedByThePolicy_first :
    ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
      judge Table.v5 b l.state a = .refused .policy →
      unmade l.state.started l.state.line = true ∧ ∃ st ∈ a.starts, st.kind = .lane := by
  intro b l a _ hj
  rw [judge_refused_policy_iff] at hj
  obtain ⟨-, hB, hr⟩ := hj
  unfold refusal at hr
  obtain ⟨-, hp⟩ := refuser_policy_iff.1 hr
  unfold policyObjects at hp
  simp only [Bool.and_eq_true, beq_iff_eq, List.any_eq_true] at hp
  obtain ⟨⟨-, st, hst, hk⟩, -⟩ := hp
  obtain ⟨st0, hst0, hk0⟩ := mem_idsOf_starts hst
  exact ⟨(lane_start_backed hB hst (by simpa using hk)).1, st0, hst0, hk0 ▸ hk⟩

/-- The third part (the arbiter's ruling 3, law 58): no verdict on a fixed-path
act reads the door's distances. Through the contract: yes (`judge_eq`); the
core's `Policy.distances` has no reader, and `SignIns` holds no distances. -/
theorem onlyTheMakingOfALaneIsJudgedByThePolicy_third :
    ∀ (base base' : BaseRecord) (s : State) (a : Act),
      a.place = .fixed → ¬ (unmade s.started s.line = true ∧ ∃ st ∈ a.starts, st.kind = .lane) →
      ¬ isRemovalBySilence s (judgingPoint Table.v5 s a) a →
      (∀ n, ∃ d, base'.at n = { base.at n with distances := d }) →
      judge Table.v5 base' s a = judge Table.v5 base s a := by
  intro base base' s a _ _ _ hb
  have e_pol : ∃ d, polOf Table.v5 base' s a = { polOf Table.v5 base s a with distances := d } := by
    obtain ⟨d, h⟩ := hb (nowOf Table.v5 s a).base
    exact ⟨d, by unfold polOf; rw [h] <;> rfl⟩
  have e_si : siOf Table.v5 base' s a = siOf Table.v5 base s a := by
    unfold siOf
    obtain ⟨d, h⟩ := hb (if Table.v5.signInAtJudging then (nowOf Table.v5 s a).base
      else (Table.v5.idsOf a).stamp.base)
    rw [h]
  have e_roots : rootsOf Table.v5 base' s a = rootsOf Table.v5 base s a := by
    unfold rootsOf
    obtain ⟨d, h⟩ := e_pol
    rw [h]; rfl
  have e_out : outsideOf Table.v5 base' s a = outsideOf Table.v5 base s a := by
    unfold outsideOf; rw [e_roots]
  have e_live : refusedLive Table.v5 base' s a = refusedLive Table.v5 base s a := by
    unfold refusedLive; rw [e_out]
  have e_back : backedOk Table.v5 base' s a = backedOk Table.v5 base s a := by
    unfold backedOk; rw [e_si, e_out, e_roots]
  have e_ref : refusal Table.v5 base' s a = refusal Table.v5 base s a := by
    obtain ⟨d, h⟩ := e_pol
    unfold refusal
    rw [h]; rfl
  rw [judge_eq, judge_eq, e_live, e_back, e_ref]

/-- What a removal by silence ends is an ownership: its ends are seats of the
owner state (`removesBySilence`), and in a reached state each seat is a live
ownership of that id (`ownersAsSaid`, `inv_reached`), and ids differ. -/
theorem silence_ends_ownership {s : State} {now : Stamp} {a : Act} {e : Id} {it : Item}
    (hR : Reached Table.v5 s) (hrem : isRemovalBySilence s now a) (he : e ∈ a.ends)
    (hfi : find s.started e = some it) : it.kind = .ownership := by
  obtain ⟨x, os, hos, -, -, hall, -⟩ := hrem
  obtain ⟨-, hd, -, -, hown⟩ := Stuck.inv_reached s hR
  obtain ⟨seat, hseat, hsid, -⟩ := hall e he
  obtain ⟨-, h2⟩ := (Stuck.ownersAsSaid_some hos).1 hown
  obtain ⟨it', hit', ⟨hk', -⟩, hid', -⟩ := h2 seat hseat
  have hf' := Stuck.find_of_mem hd hit'
  rw [hid', hsid, hfi] at hf'
  cases hf'
  exact hk'

/-- Laws 19, 20 (K341, said again). After neon's W15: what it ends is `endsFreely`, or an ownership in a removal
by silence. Through the contract: yes. -/
theorem whatAClosedLaneTakes : Machine.Laws.whatAClosedLaneTakes := by
  intro b l a hn hc hj
  have hR : Reached Table.v5 l.state := by
    rcases hn with ⟨hr, -⟩ | ⟨hr, -⟩
    · exact ⟨b, l, Or.inl hr, rfl⟩
    · exact ⟨b, l, Or.inr hr, rfl⟩
  obtain ⟨hne, it₀, hf, hend⟩ := (openOf_closed_iff _).1 hc
  have hit₀ := List.mem_of_find?_eq_some hf
  have hk₀ : it₀.kind = .lane := by simpa using List.find?_some hf
  have hunm : unmade l.state.started l.state.line = false := by
    cases hc' : unmade l.state.started l.state.line
    · rfl
    · exfalso
      rw [unmade_iff] at hc'
      have := List.any_eq_false.1 hc'.2 it₀ hit₀
      simp [hk₀] at this
  have hopen : openFor Table.v5 l.state = .closed := by
    unfold openFor; rw [hunm]; simpa using hc
  have hnow : nowOf Table.v5 l.state a = judgingPoint Table.v5 l.state a :=
    judgingPoint_idsOf _ _ _
  have hlev : levelAt Table.v5 l.state (judgingPoint Table.v5 l.state a) (Table.v5.idsOf a) = 0 := by
    have hr := judge_taken_refusal hj
    unfold refusal at hr
    have h3 := (refuser_none_iff.1 hr).2.2.1
    rw [hopen, hnow] at h3
    refine Nat.le_zero.1 (Nat.not_lt.1 fun hlt => ?_)
    rw [closeObjects_iff.2 ⟨rfl, hlt⟩] at h3
    cases h3
  by_cases hs : restsOnSilence Table.v5 (Table.v5.idsOf a) l.state.started l.state.sent
      (judgingPoint Table.v5 l.state a) = true
  · -- a removal by silence
    obtain ⟨hrem, hlen, os', hss⟩ := rests_removal hs
    obtain ⟨x, hx⟩ : ∃ x, a.starts = [x] := List.length_eq_one_iff.1 hlen
    refine ⟨fun st hst => ?_, fun e he it hfi => Or.inr ⟨silence_ends_ownership hR hrem he hfi, hrem⟩⟩
    rw [hx, List.mem_singleton] at hst
    rw [hst]
    refine Or.inr (Or.inr (Or.inr (Or.inr ⟨?_, Or.inl hrem⟩)))
    unfold startsState at hss
    rw [hx] at hss
    simp only [List.findSome?_cons, List.findSome?_nil] at hss
    cases hk : (x.kind == Kind.ownerState)
    · simp [hk] at hss
    · exact beq_iff_eq.1 hk
  by_cases ht : timerOnShape l.state.started (contentOf (Table.v5.idsOf a)) = true
  · -- the timer switched on
    have ht' : timerOnShape l.state.started (contentOf a) = true := by
      rw [← timerOnShape_congr l.state.started (by rw [contentOf, contentOf, idsOf_ends])
        (content_kp a)]
      exact ht
    obtain ⟨hends, st, hst, hk⟩ := timerOnShape_parts ht'
    have hends' : a.ends = [] := hends
    refine ⟨fun st0 hst0 => ?_, fun e he => by rw [hends'] at he; cases he⟩
    have hmap : a.starts.map (fun st => bodyAll (Start.inAct a.id (Start.forContent a st))) = [st] :=
      hst
    have hmem : bodyAll (Start.inAct a.id (Start.forContent a st0)) ∈ [st] := by
      rw [← hmap]; exact List.mem_map_of_mem hst0
    rw [List.mem_singleton] at hmem
    have hk0 : st0.kind = .ownerState := by rw [← content_kind a st0, hmem, hk]
    exact Or.inr (Or.inr (Or.inr (Or.inr ⟨hk0, Or.inr ht'⟩)))
  · -- the act's own level is 0
    have hl : (Table.v5.idsOf a).level Table.v5 l.state.started = 0 := by
      unfold levelAt at hlev
      have hs' : restsOnSilence Table.v5 (Table.v5.idsOf a) l.state.started l.state.sent
          (judgingPoint Table.v5 l.state a) = false := by simpa using hs
      have ht'' : timerOnShape l.state.started (contentOf (Table.v5.idsOf a)) = false := by
        simpa using ht
      rw [hs', ht''] at hlev
      simpa using hlev
    unfold Act.level at hl
    have hback := Backed_starts (judge_taken_backed hj)
    refine ⟨fun st0 hst0 => ?_, fun e he it hfi => Or.inl ?_⟩
    · obtain ⟨st, hst, hk⟩ := mem_starts_idsOf (t := Table.v5) hst0
      have hle := mem_le_maxOf (List.mem_append_left
        ((Table.v5.idsOf a).ends.map (endLevel Table.v5 l.state.started)) (List.mem_map_of_mem
        (f := fun st : Start => match (Table.v5.entry st.kind).level with | .is n => n) hst))
      rw [hl] at hle
      rcases kind_of_level_zero st.kind hle with h | h | h | h | h
      · exact Or.inr (Or.inl (hk ▸ h))
      · exact Or.inl (hk ▸ h)
      · exact Or.inr (Or.inr (Or.inl (hk ▸ h)))
      · exact Or.inr (Or.inr (Or.inr (Or.inl (hk ▸ h))))
      · exfalso
        have hb := (startBacked_iff.1 (hback st hst)).1
        rw [h, vault_baseOnly] at hb
        have hib : isBase l.state.started l.state.line = false := by
          cases hline : l.state.line with
          | base => exact absurd hline hne
          | lane n => rfl
          | notSaid =>
            have hany : l.state.started.any (fun it => it.kind == .lane) = true :=
              List.any_eq_true.2 ⟨it₀, hit₀, by simp [hk₀]⟩
            simp [isBase, hany]
        simp [inBase, hib] at hb
    · cases hef : it.kind.endsFreely
      · exfalso
        have he' : e ∈ (Table.v5.idsOf a).ends := by rw [idsOf_ends]; exact he
        have hle := mem_le_maxOf (List.mem_append_right
          ((Table.v5.idsOf a).starts.map
            (fun st : Start => match (Table.v5.entry st.kind).level with | .is n => n))
          (List.mem_map_of_mem
          (f := endLevel Table.v5 l.state.started) he'))
        rw [hl] at hle
        have : 1 ≤ endLevel Table.v5 l.state.started e := by
          unfold endLevel; rw [hfi]
          simp only [hef, Bool.false_eq_true, ite_false]
          exact Nat.le_max_left _ _
        omega
      · rfl

end Part2

end Machine.Proofs.Ed4.D_Owners3

namespace Machine.Proofs.Ed4.DStuck3
open Machine Machine.Laws Machine.Contract Machine.Proofs.Ed4.DStuck
open Machine.Proofs.Ed4

/-- Laws 21, 23, 31, after neon's W17: through a sign-in as `comesThroughASignIn`
says it. Through the contract: yes (`judge_taken_iff`, `Backed_iff`). -/
theorem anIAmHereIsTakenWhileSheOwns_holds3 : anIAmHereIsTakenWhileSheOwns := by
  intro b l p o a i hnext hunm hfind hkind hholder hstands hnew hwho hplace hcause hstarts hends
    hsOn hcs hsig
  have hnl := noLaneInBase_reached _ (reached_of_next hnext)
  have hunm' := unmade_ln l.state.line hunm
  have hnotin : ∀ it ∈ l.state.started, it.id ≠ ⟨a.id, 0⟩ := hnew
  have hids : Table.v5.idsOf a =
      { a with starts := [{ id := ⟨a.id, 0⟩, kind := .here, holder := .person p,
                             payload := .body .none }] } := by
    simp [Table.idsOf, v5_madeIds, hstarts, madeStarts]
  have hlev : levelAt Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a) = 0 := by
    have h1 := levelAt_le Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a)
    have h2 : (Table.v5.idsOf a).level Table.v5 l.state.started = 0 := by
      rw [hids]; simp [Act.level, hends, v5_entry_here, maxOf]
    omega
  rw [judge_taken_iff]
  refine ⟨?_, ?_, ?_⟩
  · unfold refusedLive
    rw [hids]
    simpa [liveWith, namesHers, hsOn, hends, hfind, hstands, hkind, hholder, hwho, distinct,
      namesOk] using hnotin
  · unfold backedOk
    rw [siOf_v5, hids, Backed_iff]
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp [placed, hplace, v5_entry_here, Sits.admits, hends]
    · simp [hwho]
    · simp [hwho]
    · rcases hcs with ⟨hdep, hways⟩ | ⟨hdep, hline, hnw, k, hk, hkk, hkh⟩
      · simp [hwho, hways, hdep, SignIns.atDeploy]
      · have hdo := D_Owners3.deployOpen_of hline hnw
        have hfo := D_Owners3.firstOwner_of hline hk hkk hkh
        simp [hdep, SignIns.atDeploy, hdo, hfo]
    · cases hc : (isBase l.state.started l.state.line ||
          (ownerState l.state.started).any (fun x => x.2.signatures)) with
      | false => simp [mustSign, hunm', hplace, hc]
      | true =>
        obtain ⟨k, hk, hkm⟩ := hsig (signaturesOn_of' hnl hunm hc)
        simp [signed, hwho, hk, hkm, SignIns.atDeploy, Policy.atDeploy]
    · simp [onKeys, hplace]
    · simp [caused, hcause, hwho, Party.isReaction]
    · simp
    · simp [startBacked, v5_entry_here, payloadOk, v5_cs_here, ownsNow, stood, hsOn,
        hfind, hholder, hwho, hkind, v5_stopsBySetting]
      simp [Item.heldBy, hholder]
    · simp [hends]
  · unfold refusal
    rw [hlev, hids]
    simp [refuser, v5_maxAct, hends, hsOn, oncePerSlot, statesOf, startsState]

end Machine.Proofs.Ed4.DStuck3
