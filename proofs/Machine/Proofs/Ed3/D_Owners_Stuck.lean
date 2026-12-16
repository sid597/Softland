import Machine.Laws.D_Owners
import Machine.Contract

/-! # D's stuck owner statements, run 4 (tier 1)

Of run 3's six stuck statements of D, two are closed here on the frozen core
(af839ec6), each by a full positive verdict through the contract
(`judge_taken_iff`, `Backed_iff`, `levelAt_le`, `judgingPoint_idsOf`):

- `anOwnerMayChallengeAnother_holds`
- `aPersonWhoHasSignedInMakesALane_holds`

Neither needs the line to be reached: each holds of every state that meets its
other hypotheses. The facts of `Table.v5` below are `rfl`. -/

namespace Machine.Proofs.Ed3.DStuck
open Machine Machine.Laws Machine.Contract

/-! ## Facts of `Table.v5` -/

theorem v5_entry_challenge :
    Table.v5.entry .challenge =
      { startedBy := .oneOwner, sits := .fixed, level := .is 0, lasts := .mark } := rfl
theorem v5_entry_lane :
    Table.v5.entry .lane =
      { startedBy := .making, sits := .fixed, level := .is 1, endedBy := [.winning],
        endLevel := 1 } := rfl
theorem v5_entry_ownership :
    Table.v5.entry .ownership =
      { startedBy := .ownerAct, sits := .fixed, level := .is 1, endedBy := [.ownerAct],
        endLevel := 1 } := rfl
theorem v5_entry_ownerState :
    Table.v5.entry .ownerState =
      { startedBy := .winning, sits := .fixed, level := .is 1, lasts := .untilReplaced,
        naming := .must } := rfl
theorem v5_cs_challenge : codeStarter Table.v5 .challenge .oneOwner = .oneOwner := rfl
theorem v5_cs_lane : codeStarter Table.v5 .lane .making = .making := rfl
theorem v5_cs_ownership : codeStarter Table.v5 .ownership .ownerAct = .ownerAct := rfl
theorem v5_cs_ownerState : codeStarter Table.v5 .ownerState .winning = .winning := rfl
theorem v5_maxAct : Table.v5.code.maxAct = 16 := rfl
theorem v5_eachStart : Table.v5.code.eachStart = true := rfl
theorem v5_madeIds : Table.v5.madeIds = true := rfl
theorem v5_lanesAreMade : Table.v5.lanesAreMade = true := rfl
theorem v5_signFixed : Table.v5.signFixed = true := rfl
theorem v5_signInAtJudging : Table.v5.signInAtJudging = true := rfl
theorem v5_stopsBySetting : Table.v5.stopsBySetting = true := rfl

/-! ## Lemmas the contract could take -/

/-- A line with an owner state is made. -/
theorem unmade_of_ownerState {started : List Item} {x : Id} {os : OwnerState}
    (h : ownerState started = some (x, os)) : unmade started = false := by
  unfold ownerState at h
  cases hl : (started.filter (fun it => it.kind == .ownerState)).getLast? with
  | none => simp [hl] at h
  | some it =>
    have hmem := List.mem_of_getLast? hl
    rw [List.mem_filter] at hmem
    have hk : it.kind = .ownerState := by simpa using hmem.2
    have : started.any (fun it => it.kind == .lane || it.kind == .ownerState) = true :=
      List.any_eq_true.mpr ⟨it, hmem.1, by simp [hk]⟩
    simp [unmade, this]

/-- The policy the judge reads under `.v5` is `policyFor`'s: both read the
judging point, which no table flag of `.v5` moves from `.v3`'s. -/
theorem judge_pol (b : BaseRecord) (s : State) (a : Act) :
    b.at (judgingPoint Table.v5 s (Table.v5.idsOf a)).base = policyFor b s a := by
  rw [judgingPoint_idsOf]; rfl

/-- The sign-ins `Backed` reads under `.v5` are `policyFor`'s. -/
theorem siOf_v5 (b : BaseRecord) (s : State) (a : Act) :
    siOf Table.v5 b s a = (policyFor b s a).toSignIns := by
  simp only [siOf, nowOf, v5_signInAtJudging, ite_true]; rw [judge_pol]

/-- The policy the refusers read under `.v5` is `policyFor`'s. -/
theorem polOf_v5 (b : BaseRecord) (s : State) (a : Act) :
    polOf Table.v5 b s a = policyFor b s a := by
  simp only [polOf, nowOf]; exact judge_pol b s a

/-! ## Law 21: any one owner may challenge another -/

theorem anOwnerMayChallengeAnother_holds : anOwnerMayChallengeAnother := by
  intro b l p q o a i x os _hnext hos hfind hkind hholder hstands hseat hpq hnew hwho hplace
    hcause hstarts hends hsOn hways hsig
  obtain ⟨seat, hseatmem, hseatq⟩ := hseat
  have hunm := unmade_of_ownerState hos
  have hnotin : ∀ it ∈ l.state.started, it.id ≠ ⟨a.id, 0⟩ := hnew
  have hids : Table.v5.idsOf a =
      { a with starts := [{ id := ⟨a.id, 0⟩, kind := .challenge, holder := .person p,
                             payload := .body (.person q) }] } := by
    simp [Table.idsOf, v5_madeIds, hstarts, madeStarts]
  -- a challenge is at level 0: close, limits and rules do not reach it
  have hlev : levelAt Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a) = 0 := by
    have h1 := levelAt_le Table.v5 l.state (nowOf Table.v5 l.state a) (Table.v5.idsOf a)
    have h2 : (Table.v5.idsOf a).level Table.v5 l.state.started = 0 := by
      rw [hids]; simp [Act.level, hends, v5_entry_challenge, maxOf]
    omega
  rw [judge_taken_iff]
  refine ⟨?_, ?_, ?_⟩
  · unfold refusedLive
    rw [hids]
    simpa [liveWith, namesHers, hsOn, hends, hfind, hstands, hkind, hholder, hwho, distinct,
      namesOk] using hnotin
  · unfold backedOk
    rw [siOf_v5, hids, Backed_iff]
    have hsb : signaturesOn Table.v5 l.state = (isBase l.state.started || os.signatures) := by
      simp [signaturesOn, inBase, hunm, hos, v5_lanesAreMade]
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp [placed, hplace, v5_entry_challenge, Sits.admits, hends]
    · simp [hwho]
    · simp [hwho, hways]
    · cases hc : (isBase l.state.started || os.signatures) with
      | false => simp [mustSign, hunm, hos, hplace, hc]
      | true =>
        obtain ⟨k, hk, hkm⟩ := hsig (by rw [hsb, hc])
        simp [signed, hwho, hk, hkm]
    · simp [onKeys, hplace]
    · simp [caused, hcause, hwho, Party.isReaction]
    · simp
    · simp [startBacked, v5_entry_challenge, payloadOk, v5_cs_challenge, ownsNow, stood, hsOn,
        hfind, hholder, hwho, hkind, hpq, hos, v5_stopsBySetting]
      exact ⟨seat, hseatmem, hseatq⟩
    · simp [hends]
  · unfold refusal
    rw [hlev, hids]
    simp [refuser, v5_maxAct, hends, hsOn, oncePerSlot, statesOf, startsState]

/-! ## Law 55: a person who has signed in makes a lane -/

theorem aPersonWhoHasSignedInMakesALane_holds : aPersonWhoHasSignedInMakesALane := by
  intro b l a p w i j k os _hnext hs hseats hT1 hTw hwho hplace hcause hstarts hends hsOn hways
    hsi hsig hmakers
  rw [hs] at hways hsi hsig hmakers
  have hids : Table.v5.idsOf a =
      { a with starts :=
        [{ id := ⟨a.id, 0⟩, kind := .lane, holder := .person p, payload := .body .none },
         { id := ⟨a.id, 1⟩, kind := .ownership, holder := .person p, payload := .body .none },
         { id := ⟨a.id, 2⟩, kind := .ownerState, holder := .person p,
           payload := .body (.owners os), slot := some (0, 0) }] } := by
    simp [Table.idsOf, v5_madeIds, hstarts, madeStarts]
  have hseat1 : os.seats = [⟨⟨a.id, 1⟩, p, w⟩] := hseats
  have hw : 1 ≤ w := by omega
  have hso : statesOf (Table.v5.idsOf a) = [os] := by rw [hids]; simp [statesOf]
  have hss : startsState (Table.v5.idsOf a) = some os := by rw [hids]; simp [startsState]
  rw [judge_taken_iff]
  refine ⟨?_, ?_, ?_⟩
  · unfold refusedLive
    rw [hids, hs]
    simp [liveWith, namesHers, hsOn, hends, distinct, namesOk]
  · unfold backedOk
    rw [siOf_v5, hids, Backed_iff, hs]
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · simp [placed, hplace, v5_entry_lane, v5_entry_ownership, v5_entry_ownerState, Sits.admits,
        hends]
    · simp [hwho]
    · simp [hwho, hways]
    · cases hc : os.signatures with
      | false => simp [mustSign, unmade, statesOf, hc, hplace]
      | true =>
        obtain ⟨key, hk, hkm⟩ := hsig hc
        simp [signed, hwho, hk, hkm]
    · simp [onKeys, hplace]
    · simp [caused, hcause, hwho, Party.isReaction]
    · simp
    · simp [startBacked, v5_entry_lane, v5_entry_ownership, v5_entry_ownerState, payloadOk,
        v5_cs_lane, v5_cs_ownership, v5_cs_ownerState, makes, v5_lanesAreMade, unmade, statesOf,
        startsState, seatsAccount, hseat1, hwho, distinct, v5_stopsBySetting]
    · simp [hends]
  · unfold refusal
    rw [polOf_v5, hs]
    have hlaw : lawfulState Table.v5.code os = true := by
      simp [lawfulState, hseat1, hT1, hTw, hw, distinct]
    have hmay : mayMake (policyFor b {} a) (Table.v5.idsOf a) = true := by
      cases hl : (policyFor b {} a).lanesByRight
      · simp [mayMake, hso, hseat1, idsOf_sender, hwho, hsi, hl]
      · have hm := hmakers hl
        simp [mayMake, hso, hseat1, idsOf_sender, hwho, hsi, hl]
        all_goals simpa using hm
    have hst : (Table.v5.idsOf a).starts =
        [{ id := ⟨a.id, 0⟩, kind := .lane, holder := .person p, payload := .body .none },
         { id := ⟨a.id, 1⟩, kind := .ownership, holder := .person p, payload := .body .none },
         { id := ⟨a.id, 2⟩, kind := .ownerState, holder := .person p,
           payload := .body (.owners os), slot := some (0, 0) }] := by rw [hids]
    have hen : (Table.v5.idsOf a).ends = [] := by rw [idsOf_ends, hends]
    have hso' : (Table.v5.idsOf a).standsOn = [] := by rw [idsOf_standsOn, hsOn]
    have hpl : (Table.v5.idsOf a).place = .fixed := by rw [idsOf_place, hplace]
    have hopen : openFor Table.v5 ({} : State) = .unmade := by
      simp [openFor, v5_lanesAreMade, unmade]
    cases hc : os.signatures
    · simp [refuser, v5_maxAct, v5_eachStart, hst, hen, hso', hpl, oncePerSlot, hso, hlaw, hmay,
        hopen, hsi, hc]
    · obtain ⟨key, _, hkm⟩ := hsig hc
      have hkany : (policyFor b {} a).keys.any (fun k => k.1 == p) = true :=
        List.any_eq_true.mpr ⟨(p, key), hkm, by simp⟩
      simp [refuser, v5_maxAct, v5_eachStart, hst, hen, hso', hpl, oncePerSlot, hso, hlaw, hmay,
        hopen, hsi, hc, hkany]

end Machine.Proofs.Ed3.DStuck
