import Machine.Proofs.Laws.J_Limits_Proofs

/-!
# Section J (limits): `theCodeHoldsNoLifetimeTotal`, second try

Its parts 1 and 2 are `theCodeHoldsNoLifetimeTotal_firstTwo` of
`J_Limits_Proofs.lean`. Part 3 is proved here by induction on `n`, with the
witness: the lane `lane3` (its place 5 reached at the zero stamp), the base
`b0`, part 5, person 1, and rows `rowK c = rowIn (500 + c) (me 1) 5 101 c`.
The state after `k` rows is `SK k`: `lane3`'s items followed by the `k` row
items. Each judge of row `k` on `SK k` is shown `.taken` piece by piece: the
appended rows never meet a filter, find or any that the judge asks of them
(`find_St`, `stands_101`, `fresh`, `narrowed_k`, `rightNow_k`, `maySee_k`,
`view_k`, `openFor_k`), and the refuser objects at no level (`refuser_k`).
-/

namespace Machine.Proofs.Laws.JL2
open Machine Machine.Pairs Machine.LawsPairs

def rowK (c : Nat) : Act := rowIn (500 + c) (me 1) 5 101 c

def itemK (c : Nat) : Item :=
  { id := 500 + c, kind := .row, holder := .person 1, payload := .body (.row (.value 1)),
    slot := some (1, c), src := some 101, place := .part 5, stamp := {}, root := .person 1 }

def s0 : State := { lane3 with reached := [(.part 5, {})] }

def L0 : List Item := lane3.started
def RK (k : Nat) : List Item := (List.range k).map itemK

def SK (k : Nat) : State := { s0 with started := L0 ++ RK k }

theorem SK_started (k : Nat) : (SK k).started = L0 ++ RK k := rfl
theorem SK_ended (k : Nat) : (SK k).ended = [] := rfl
theorem SK_sent (k : Nat) : (SK k).sent = [] := rfl
theorem SK_reached (k : Nat) : (SK k).reached = [(.part 5, {})] := rfl

def own101 : Item := Item.ownership { id := 101, person := 1, weight := 1 }

theorem find_L0_101 : find L0 101 = some own101 := by decide
theorem L0_ids : L0.map (·.id) = [101, 102, 103, 100, 99] := by decide

theorem find_St {k i : Nat} {x : Item} (h : find L0 i = some x) : find (L0 ++ RK k) i = some x := by
  unfold find at h ⊢
  rw [List.find?_append, h]; rfl

theorem stands_101 (k : Nat) : stands (L0 ++ RK k) [] 101 = true := by
  unfold stands
  rw [find_St find_L0_101]
  simp only [own101, Item.ownership, Option.isSome_none, Bool.false_eq_true, ite_false]
  rw [chainLive, find_St find_L0_101]
  simp [own101, Item.ownership]

theorem big (k m : Nat) (h : m < 500) : ¬ (500 + k = m) := by omega

theorem fresh (k : Nat) : ((L0 ++ RK k).map (·.id)).contains (500 + k) = false := by
  rw [List.map_append, L0_ids]
  simp [RK, itemK]
  exact ⟨big k 101 (by decide), big k 102 (by decide), big k 103 (by decide),
    big k 100 (by decide), big k 99 (by decide)⟩

theorem jp (k : Nat) : judgingPoint Table.v3 (SK k) (rowK k) = {} := by
  simp [judgingPoint, reachedOf, SK_reached, rowK, rowIn, Table.v3, Stamp.later]

theorem draft_person (pol : Policy) (s : State) (a : Act) (p : Nat)
    (h : a.sender.who = .person p) : draftStanding pol s a = [] := by
  unfold draftStanding
  split <;> simp_all

theorem live_k (k : Nat) :
    liveWith Table.v3.staleInLive (rowK k) (L0 ++ RK k) [] [] = true := by
  have h1 := fresh k
  have h2 := stands_101 k
  have h3 := find_St (k := k) find_L0_101
  simp only [liveWith, rowK, rowIn, List.all_cons, List.all_nil, h1, h2, h3, namesOk]
  simp [distinct, own101, Item.ownership]

theorem at_b0 (n : Nat) : b0.at n = pol0 := by
  simp [BaseRecord.at, b0, aRecord]
  rfl

theorem entry_row : Table.v3.entry .row =
    { startedBy := .write, sits := .part, level := .is 3, lasts := .untilReplaced, naming := .may } := rfl

theorem narrowed_k (k : Nat) (r : Right) : narrowedTo (L0 ++ RK k) own101 r = r := by
  unfold narrowedTo
  have : (L0 ++ RK k).filter (fun n => n.kind == .narrowing && n.src == some own101.id) = [] := by
    rw [List.filter_append]
    have hL : L0.filter (fun n => n.kind == .narrowing && n.src == some own101.id) = [] := by decide
    rw [hL]
    simp [RK, itemK]
  rw [this]; rfl

theorem rightNow_k (k : Nat) :
    rightNow (L0 ++ RK k) own101 (.part 5) = some ⟨.part 5, true, true, true⟩ := by
  unfold rightNow
  rw [ancestors, show own101.id = 101 from rfl, find_St find_L0_101]
  simp [own101, Item.ownership, rightOn]
  exact narrowed_k k _

theorem own101_id : own101.id = 101 := rfl
theorem own101_holder : own101.holder = .person 1 := rfl
theorem own101_kind : own101.kind = .ownership := rfl
theorem own101_hangs : own101.hangs = false := rfl

theorem placed_k (k : Nat) (S : List Item) : placed Table.v3 (rowK k) S = true := by
  simp [placed, rowK, rowIn, entry_row, Sits.admits]

theorem cs : codeStarter Table.v3 .row .write = .write := rfl

theorem mustSign_k (k : Nat) (S : List Item) : mustSign Table.v3 (rowK k) S = false := by
  simp [mustSign, rowK, rowIn]

theorem caused_k (k : Nat) (S : List Item) : caused Table.v3 (rowK k) S = true := by
  simp [caused, rowK, rowIn, me, Party.isReaction]

theorem onKeys_k (k : Nat) (S : List Item) : onKeys (rowK k) S = false := by
  simp [onKeys, rowK, rowIn]

theorem stood_k (k : Nat) : stood (rowK k) (L0 ++ RK k) = [own101] := by
  simp [stood, rowK, rowIn, find_St (k := k) find_L0_101, own101_holder, me]

def rowStart (k : Nat) : Start :=
  { id := 500 + k, kind := .row, holder := .person 1, payload := .body (.row (.value 1)),
    slot := some (1, k), src := some 101 }

theorem sb_k (k : Nat) :
    startBacked Table.v3 (rowK k) (L0 ++ RK k) [] [] {} pol0.toSignIns (rowStart k) [] = true := by
  unfold startBacked
  simp only [stood_k]
  have hp : (rowK k).place = .part 5 := rfl
  have hw : (rowK k).sender.who = .person 1 := rfl
  simp [entry_row, cs, payloadOk, own101_id, rightNow_k, Right.reaches, rowStart, hp, hw]

theorem backed_k (k : Nat) :
    Backed (rowK k) (L0 ++ RK k) [] [] {} pol0.toSignIns Table.v3 [] = true := by
  have h3 := find_St (k := k) find_L0_101
  unfold Backed
  rw [placed_k, mustSign_k, caused_k, onKeys_k]
  simp only [Bool.true_and, Bool.not_false, Bool.and_false, Bool.and_true, Bool.true_or,
    Bool.or_true]
  simp [rowK, rowIn, h3, own101_holder, own101_kind, me, pol0]
  exact sb_k k

def lane99 : Item :=
  { id := 99, kind := Kind.lane, holder := Party.system, payload := Payload.body Body.none,
    place := Place.fixed }

theorem openFor_k (k : Nat) : openFor Table.v3 (SK k) = .open := by
  have hL : L0.find? (fun it => it.kind == .lane) = some lane99 := by decide
  have hu : L0.any (fun it => it.kind == .lane || it.kind == .ownerState) = true := by decide
  simp [openFor, SK_started, SK_ended, unmade, openOf, List.find?_append, hL, List.any_append, hu]

theorem own101_mem : own101 ∈ L0 := by decide

theorem maySee_k (k : Nat) : maySee (SK k) (.person 1) (.part 5) = true := by
  unfold maySee
  rw [List.any_eq_true]
  refine ⟨own101, List.mem_append_left _ own101_mem, ?_⟩
  rw [SK_started, SK_ended, rightNow_k, own101_id, stands_101]
  rfl

theorem L0_norule : ∀ x ∈ L0, x.kind ≠ .rule := by decide
theorem L0_nolimit : L0.filter (fun it => it.kind == .limit && it.place == .part 5) = [] := by decide

theorem view_k (k : Nat) (ag : List (Nat × Nat)) :
    (viewOf Table.v3 (SK k) (rowK k) ag).limit = none ∧
    (viewOf Table.v3 (SK k) (rowK k) ag).rules = [.stale .latest] ∧
    (viewOf Table.v3 (SK k) (rowK k) ag).rows.isSome = true := by
  have hp : (rowK k).place = .part 5 := rfl
  have hw : (rowK k).sender.who = .person 1 := rfl
  refine ⟨?_, ?_, ?_⟩
  · have hR : (RK k).filter (fun it => it.kind == .limit && it.place == .part 5) = [] := by
      rw [List.filter_eq_nil_iff]
      intro x hx
      simp only [RK, List.mem_map] at hx
      obtain ⟨c, _, rfl⟩ := hx
      simp [itemK]
    simp only [viewOf, hp, SK_started, List.filter_append, L0_nolimit, hR]
    rfl
  · have hr : (SK k).started.filter (fun it =>
        it.kind == .rule && it.place == .part 5 && isLatest (SK k).started it) = [] := by
      rw [List.filter_eq_nil_iff]
      intro x hx
      rw [SK_started] at hx
      rcases List.mem_append.1 hx with hx | hx
      · simp [L0_norule x hx]
      · simp [RK, itemK] at hx
        obtain ⟨c, _, rfl⟩ := hx
        simp
    simp only [viewOf, rulesOf, hp, hr]
    rfl
  · simp only [viewOf, hp, hw, maySee_k]
    rfl

theorem refuser_k (k : Nat) (v : View) (lvl : Nat) (hl : v.limit = none)
    (hr : v.rules = [.stale .latest]) (hs : v.rows.isSome = true) :
    refuser (rowK k) v .open pol0 lvl Table.v3.code = none := by
  obtain ⟨rows, rules, limit, cnt⟩ := v
  simp only at hl hr hs
  subst hl hr
  obtain ⟨rs, rfl⟩ := Option.isSome_iff_exists.1 hs
  simp [refuser, rowK, rowIn, Table.v3, oncePerSlot, statesOf, limitInForce, pol0,
    Rule.objects, Rule.says]

theorem judge_rowK (k : Nat) : judge Table.v3 b0 (SK k) (rowK k) = .taken := by
  have hw : (rowK k).sender.who = .person 1 := rfl
  have he : (rowK k).ends = [] := rfl
  obtain ⟨v1, v2, v3⟩ := view_k k pol0.agents
  unfold judge
  simp only [jp, at_b0, draft_person _ _ _ 1 hw, ite_self, SK_started, SK_ended, SK_sent, he,
    List.all_nil, Bool.not_true, live_k, Bool.not_true, Bool.false_or,
    Bool.and_false, Bool.false_eq_true, ite_false, backed_k]
  rw [openFor_k, refuser_k k _ _ v1 v2 v3]

def recK (k : Nat) : List Judged :=
  (List.range k).map (fun c => ⟨rowK c, .taken, {}, .person 1⟩)

theorem take_k (k : Nat) : (SK k).take (rowK k) {} (.person 1) = SK (k + 1) := by
  have hR : RK (k + 1) = RK k ++ [itemK k] := by simp [RK, List.range_succ]
  simp only [State.take, SK, hR]
  simp [s0, rowK, rowIn, itemK, reachedOf, Stamp.later, isPermission, me, lane3, aLane, State.lane]
  done

theorem held_k (k : Nat) : Line.held ⟨SK k, recK k⟩ (rowK k).id = none := by
  unfold Line.held
  rw [List.find?_eq_none]
  intro j hj
  simp only [recK, List.mem_map, List.mem_range] at hj
  obtain ⟨c, hc, rfl⟩ := hj
  simp [rowK, rowIn, own, me]
  omega

theorem step_k (k : Nat) :
    Line.step Table.v3 b0 ⟨SK k, recK k⟩ (rowK k) = ⟨SK (k + 1), recK (k + 1)⟩ := by
  have hans : Line.answer Table.v3 b0 ⟨SK k, recK k⟩ (rowK k) = .judged .taken := by
    have hi : Table.v3.idsOnce = true := rfl
    have hc : Table.v3.causes = true := rfl
    have hok : (rowK k).idOk = true := by simp [Act.idOk, rowK, rowIn, own, me, ActId.sender]
    have hre : (rowK k).sender.who.isReaction = false := rfl
    unfold Line.answer
    rw [held_k]
    simp only [hi, hok, hc, hre, judge_rowK, Bool.not_true, Bool.false_eq_true, ite_false,
      Bool.and_false, Bool.false_and]
  unfold Line.step
  rw [hans]
  simp only [jp, at_b0]
  have hroot : actRoot (rowK k) (SK k).started pol0.agents = .person 1 := rfl
  rw [hroot]
  simp only [beq_self_eq_true, ite_true, take_k]
  simp [recK, List.range_succ]

theorem run_k : ∀ n : Nat,
    run Table.v3 b0 s0 ((List.range n).map rowK) = ⟨SK n, recK n⟩
  | 0 => by simp [run, SK, s0, RK, recK, L0]
  | n + 1 => by
    rw [List.range_succ, List.map_append, run, List.foldl_append, ← run, run_k n]
    simp [step_k]

theorem theCodeHoldsNoLifetimeTotal : Machine.Laws.theCodeHoldsNoLifetimeTotal := by
  refine ⟨JL.theCodeHoldsNoLifetimeTotal_firstTwo.1, JL.theCodeHoldsNoLifetimeTotal_firstTwo.2, ?_⟩
  intro n
  refine ⟨b0, s0, 5, me 1, (List.range n).map rowK, by simp, by decide, ?_, ?_, ?_⟩
  · intro k; rw [at_b0]; rfl
  · intro a ha
    simp only [List.mem_map, List.mem_range] at ha
    obtain ⟨c, _, rfl⟩ := ha
    simp [rowK, rowIn]
  · rw [run_k]
    simp [Line.verdicts, recK, Function.comp_def, List.map_const', List.length_range]

end Machine.Proofs.Laws.JL2
