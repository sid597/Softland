import Machine.Core

/-!
# The judge's contract (run 4, rule 5)

The lemmas a proof needs to unfold the judge, proved once, under names that
stay: the next edition proves the same names again, and every statement that
uses them is carried over by that alone.

For each of the seven functions (`liveWith`, `Backed`, `startBacked`,
`endBacked`, `refuser`, `levelAt`, `judge`) an `iff` that says when it gives
each answer, one level down: in the core's own definitions, or in a few named
parts here (`starterOk`, `enderOk`, the refuser's five `…Objects`, the judge's
`refusedLive`, `backedOk`, `refusal`), each defined as the very text of the
function it is a part of, so that each `…_eq` holds by `rfl`.

Every lemma here holds of every table: the table is a parameter throughout.
`R4/contract-report.md` lists every lemma with its meaning in one line.
-/

namespace Machine.Contract

open Machine

/-! ## The act as the gate reads it (`Table.idsOf`) -/

theorem idsOf_place (t : Table) (a : Act) : (t.idsOf a).place = a.place := by
  unfold Table.idsOf; split <;> rfl

theorem idsOf_stamp (t : Table) (a : Act) : (t.idsOf a).stamp = a.stamp := by
  unfold Table.idsOf; split <;> rfl

theorem idsOf_sender (t : Table) (a : Act) : (t.idsOf a).sender = a.sender := by
  unfold Table.idsOf; split <;> rfl

theorem idsOf_ends (t : Table) (a : Act) : (t.idsOf a).ends = a.ends := by
  unfold Table.idsOf; split <;> rfl

theorem idsOf_standsOn (t : Table) (a : Act) : (t.idsOf a).standsOn = a.standsOn := by
  unfold Table.idsOf; split <;> rfl

theorem idsOf_id (t : Table) (a : Act) : (t.idsOf a).id = a.id := by
  unfold Table.idsOf; split <;> rfl

theorem idsOf_of_not_madeIds {t : Table} (h : t.madeIds = false) (a : Act) : t.idsOf a = a := by
  simp [Table.idsOf, h]

/-- The judging point does not read the ids an act starts. -/
theorem judgingPoint_idsOf (t : Table) (s : State) (a : Act) :
    judgingPoint t s (t.idsOf a) = judgingPoint t s a := by
  unfold Table.idsOf; split <;> rfl

/-- The judging point is at or after the act's own base point. -/
theorem stamp_base_le_judgingPoint (t : Table) (s : State) (a : Act) :
    a.stamp.base ≤ (judgingPoint t s a).base := by
  unfold judgingPoint
  split
  · exact Nat.le_refl _
  · exact Nat.le_max_left _ _

/-! ## `liveWith` -/

theorem liveWith_iff {m : Stale} {a : Act} {started : List Item} {ended : List Id}
    {outside : List Id} :
    liveWith m a started ended outside = true ↔
      (∀ st ∈ a.starts, (started.map (·.id)).contains st.id = false) ∧
      distinct (a.starts.map (·.id)) = true ∧
      (∀ e ∈ a.ends, (started.map (·.id)).contains e = true ∧ ended.contains e = false) ∧
      (∀ i ∈ a.standsOn,
        (outside.contains i && (find started i).isNone) = true ∨
        (stands started ended i && !(find started i).any (·.kind == .row) &&
          (find started i).all (fun it =>
            it.holder == a.sender.who || it.holder == .everyone || it.kind == .ownerState ||
              it.kind == .voice)) = true) ∧
      (∀ st ∈ a.starts, namesOk m started a.place st = true) := by
  simp only [liveWith, Bool.and_eq_true, List.all_eq_true, Bool.not_eq_true', Bool.or_eq_true,
    and_assoc]

theorem liveWith_starts_new {m : Stale} {a : Act} {started : List Item} {ended : List Id}
    {outside : List Id} (h : liveWith m a started ended outside = true) :
    ∀ st ∈ a.starts, (started.map (·.id)).contains st.id = false :=
  (liveWith_iff.mp h).1

theorem liveWith_ends_live {m : Stale} {a : Act} {started : List Item} {ended : List Id}
    {outside : List Id} (h : liveWith m a started ended outside = true) :
    ∀ e ∈ a.ends, (started.map (·.id)).contains e = true ∧ ended.contains e = false :=
  (liveWith_iff.mp h).2.2.1

theorem liveWith_distinct {m : Stale} {a : Act} {started : List Item} {ended : List Id}
    {outside : List Id} (h : liveWith m a started ended outside = true) :
    distinct (a.starts.map (·.id)) = true :=
  (liveWith_iff.mp h).2.1

/-! ## `startBacked` -/

/-- The part of `startBacked` that the starter of the kind asks (its last
conjunct), as the core writes it. -/
def starterOk (t : Table) (a : Act) (started : List Item) (sent : List Sent)
    (ended : List Id) (now : Stamp) (si : SignIns) (st : Start) (outside : List Id := [])
    (roots : List (Id × Nat) := []) (ln : LineOf := .notSaid) : Bool :=
  let e := t.entry st.kind
  let mine := stood a started
  let srcItem := st.src.bind (fun i => mine.find? (fun it => it.id == i))
  let srcRight := srcItem.bind (fun it => rightNow started it a.place)
  let writeOk := srcRight.any (fun r => r.write && r.reaches a) ||
    st.src.any (fun i => (draftNamed a started outside).contains i)
  let birth := (makes t a started ln || firstSeat si a started) && st.kind == .ownerState &&
    st.slot == some (0, 0)
  let ownerGives := fun (it : Item) =>
    it.kind != .ownership || t.ownerGive == .one || tBacked t a started sent now
  let underMax := fun (it : Item) =>
    (match lendMax t.maxChain si.maxLends with
     | some n => chainLength started it.id + 1 ≤ n
     | none => true)
  let toOwnAgent :=
    (match st.holder, a.sender.who with
     | .agent n, .person p => si.agents.contains (n, p)
     | _, _ => false)
  (match codeStarter t st.kind e.startedBy with
   | .write => writeOk && a.sender.who != .system
   | .give =>
     (match st.holder, st.payload, srcItem, srcRight with
      | .person _, .body (.right r), some it, some s =>
        !it.hangs && s.give && r.within s && ownerGives it &&
          !(t.noSelfGive && st.holder == a.sender.who)
      | .everyone, .body (.right r), some it, some s =>
        it.kind == .ownership && it.holder == a.sender.who && s.give && r.within s &&
          ownerGives it
      | _, _, _, _ => false)
   | .lend =>
     (match st.payload, srcItem, srcRight with
      | .body (.right r), some it, some s =>
        it.holder != .everyone && r.within s &&
          (match st.holder with
           | .person _ => s.give && ownerGives it
           | .agent n =>
             s.give || (match a.sender.who with
                        | .person p => si.agents.contains (n, p)
                        | _ => false)
           | .reaction _ => s.give
           | .system => false
           | .everyone => false) &&
          underMax it
      | .body (.piece k), some it, _ => handOf it == some k && toOwnAgent && underMax it
      | .body .none, some it, _ =>
        (it.kind == .maker || (it.kind == .lent && it.payload == .body .none)) &&
          toOwnAgent && underMax it
      | _, _, _ => false)
   | .mayEnd => st.src.any (fun i => endBacked t a started sent ended now i)
   | .upload =>
     (holdRow a st).isSome &&
       st.holder == (if t.holdOfRoot then writerOf a started roots (holdRow a st) si.agents
                     else a.sender.who)
   | .oneOwner => ownsNow a started
   | .ownerAct =>
     (startsState a).any (fun os =>
       os.seats.any (fun s => s.id == st.id && st.holder == .person s.person))
   | .winning => tBacked t a started sent now || birth
   | .winningOrWrite => tBacked t a started sent now || writeOk
   | .winningOrHanded =>
     tBacked t a started sent now || mine.any (fun it => handOf it == some st.kind)
   | .herself => ownsNow a started || (st.kind == .voice && voiceLentBy a started st)
   | .ownRecord => a.place.owner? == some a.sender.who
   | .door => a.sender.who == .system
   | .nobody => false
   | .making =>
     makes t a started ln && (a.starts.filter (fun x => x.kind == .lane)).length == 1 &&
       (match statesOf a with
        | [os] => os.seats.length == 1
        | _ => false)
   | .ownKey =>
     (match st.holder with
      | .person p =>
        a.sender.who == .person p &&
          (signed a si ||
            ((a.starts.filter (fun x => x.kind == .key)).length == 1 &&
              (!started.any (fun it =>
                  it.kind == .key && it.holder == .person p &&
                    (t.firstKeyEver || !ended.contains it.id)) ||
                (!started.any (fun it =>
                    it.kind == .key && it.holder == .person p && !ended.contains it.id) &&
                  leaveFor started ended p))))
      | _ => false))

/-- The shape a start must have, by how its kind lasts (the second conjunct of
`startBacked`). -/
def shapeOk (t : Table) (st : Start) : Bool :=
  match (t.entry st.kind).lasts with
  | .whileSource => st.hangs && st.src.isSome && st.slot.isNone
  | .untilReplaced => !st.hangs && st.slot.isSome
  | _ => !st.hangs && st.slot.isNone

/-- What a start must say of the item it replaces (the third conjunct). -/
def namingOk (t : Table) (a : Act) (started : List Item) (st : Start) (si : SignIns := {})
    (ln : LineOf := .notSaid) : Bool :=
  let e := t.entry st.kind
  let mine := stood a started
  let seeOk := mine.any (fun it => (rightNow started it a.place).any seesPart)
  let birth := (makes t a started ln || firstSeat si a started) && st.kind == .ownerState &&
    st.slot == some (0, 0)
  match e.naming with
  | .never => st.replaces.isNone
  | .must => st.replaces.isSome || birth
  | .mustUnlessEmpty =>
    st.replaces.isSome || (slotItems started st.kind a.place st.slot).isEmpty
  | .may => st.replaces.isNone || seeOk

theorem startBacked_eq {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf} :
    startBacked t a started sent ended now si st outside roots ln =
      ((!(t.entry st.kind).baseOnly || inBase t started ln) && shapeOk t st &&
        namingOk t a started st si ln &&
        (st.holder != .everyone || st.kind == .given || st.kind == .narrowing) &&
        payloadOk t a started ended si st ln &&
        starterOk t a started sent ended now si st outside roots ln) := rfl

/-- **`startBacked`**: its six conjuncts (edition 4: everyone holds a give
and nothing else, law 24). -/
theorem startBacked_iff {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf} :
    startBacked t a started sent ended now si st outside roots ln = true ↔
      (!(t.entry st.kind).baseOnly || inBase t started ln) = true ∧ shapeOk t st = true ∧
        namingOk t a started st si ln = true ∧
        (st.holder != .everyone || st.kind == .given || st.kind == .narrowing) = true ∧
        payloadOk t a started ended si st ln = true ∧
        starterOk t a started sent ended now si st outside roots ln = true := by
  rw [startBacked_eq]; simp only [Bool.and_eq_true, and_assoc]

theorem startBacked_shapeOk {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf}
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    shapeOk t st = true :=
  (startBacked_iff.mp h).2.1

theorem startBacked_payloadOk {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf}
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    payloadOk t a started ended si st ln = true :=
  (startBacked_iff.mp h).2.2.2.2.1

theorem startBacked_starterOk {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf}
    (h : startBacked t a started sent ended now si st outside roots ln = true) :
    starterOk t a started sent ended now si st outside roots ln = true :=
  (startBacked_iff.mp h).2.2.2.2.2

/-- What a start's shape says, by how its kind lasts. -/
theorem shapeOk_iff {t : Table} {st : Start} :
    shapeOk t st = true ↔
      ((t.entry st.kind).lasts = .whileSource ∧ st.hangs = true ∧ st.src.isSome = true ∧
          st.slot = none) ∨
        ((t.entry st.kind).lasts = .untilReplaced ∧ st.hangs = false ∧ st.slot.isSome = true) ∨
        ((t.entry st.kind).lasts ≠ .whileSource ∧ (t.entry st.kind).lasts ≠ .untilReplaced ∧
          st.hangs = false ∧ st.slot = none) := by
  unfold shapeOk
  cases (t.entry st.kind).lasts <;> simp [Option.isNone_iff_eq_none, and_assoc]

/-- A start that hangs lasts while its source does. -/
theorem startBacked_hangs {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf}
    (h : startBacked t a started sent ended now si st outside roots ln = true)
    (hh : st.hangs = true) : (t.entry st.kind).lasts = .whileSource := by
  have := shapeOk_iff.mp (startBacked_shapeOk h)
  rcases this with h1 | h1 | h1
  · exact h1.1
  · simp [hh] at h1
  · simp [hh] at h1

/-- The starter, case by case: a write. -/
theorem starterOk_write {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .write) :
    starterOk t a started sent ended now si st outside roots = true ↔
      (((st.src.bind (fun i => (stood a started).find? (fun it => it.id == i))).bind
          (fun it => rightNow started it a.place)).any (fun r => r.write && r.reaches a) ||
        st.src.any (fun i => (draftNamed a started outside).contains i)) = true ∧
        a.sender.who ≠ .system := by
  simp only [starterOk, hc, Bool.and_eq_true, bne_iff_ne, ne_eq]

theorem starterOk_mayEnd {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .mayEnd) :
    starterOk t a started sent ended now si st outside roots = true ↔
      ∃ i, st.src = some i ∧ endBacked t a started sent ended now i = true := by
  simp only [starterOk, hc, Option.any_eq_true]

theorem starterOk_oneOwner {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .oneOwner) :
    starterOk t a started sent ended now si st outside roots = ownsNow a started := by
  simp only [starterOk, hc]

theorem starterOk_ownerAct {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .ownerAct) :
    starterOk t a started sent ended now si st outside roots =
      (startsState a).any (fun os =>
        os.seats.any (fun s => s.id == st.id && st.holder == .person s.person)) := by
  simp only [starterOk, hc]

theorem starterOk_winning {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .winning) :
    starterOk t a started sent ended now si st outside roots ln =
      (tBacked t a started sent now ||
        ((makes t a started ln || firstSeat si a started) && st.kind == .ownerState &&
          st.slot == some (0, 0))) := by
  simp only [starterOk, hc]

theorem starterOk_herself {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .herself) :
    starterOk t a started sent ended now si st outside roots =
      (ownsNow a started || (st.kind == .voice && voiceLentBy a started st)) := by
  simp only [starterOk, hc]

theorem starterOk_ownRecord {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .ownRecord) :
    starterOk t a started sent ended now si st outside roots =
      (a.place.owner? == some a.sender.who) := by
  simp only [starterOk, hc]

theorem starterOk_door {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .door) :
    starterOk t a started sent ended now si st outside roots = true ↔ a.sender.who = .system := by
  simp only [starterOk, hc, beq_iff_eq]

theorem starterOk_nobody {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .nobody) :
    starterOk t a started sent ended now si st outside roots = false := by
  simp only [starterOk, hc]

theorem starterOk_making {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {st : Start} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf}
    (hc : codeStarter t st.kind (t.entry st.kind).startedBy = .making) :
    starterOk t a started sent ended now si st outside roots ln =
      (makes t a started ln && (a.starts.filter (fun x => x.kind == .lane)).length == 1 &&
        (match statesOf a with
         | [os] => os.seats.length == 1
         | _ => false)) := by
  simp only [starterOk, hc]

/-! ## `endBacked` -/

/-- What one ender of the table asks of the act that ends `e`, the item `it`
(the body of `endBacked`'s `any`, as the core writes it). -/
def enderOk (t : Table) (a : Act) (started : List Item) (sent : List Sent) (ended : List Id)
    (now : Stamp) (e : Id) (it : Item) : Ender → Bool
  | .holder =>
    it.holder == a.sender.who &&
      (it.kind != .voice || (ownerState started).all (·.2.voiceTakenBack))
  | .giverById =>
    it.src.any (fun g =>
      a.standsOn.contains g &&
        (find started g).any (fun x => x.heldBy a.sender.who) && stands started ended g)
  | .giverByName =>
    it.src.any (fun g => (find started g).any (fun x => x.holder == a.sender.who)) &&
      started.any (fun r =>
        r.holder == a.sender.who && stands started ended r.id &&
          (match it.payload with
           | .body (.right x) => (rightOn r (.part x.part)).any (fun s => x.within s)
           | _ => false))
  | .lenderAbove =>
    (ancestors started true (started.length + 1) e).any (fun j =>
      a.standsOn.contains j && (find started j).any (fun x => x.holder == a.sender.who))
  | .recordOwner => a.place.owner? == some a.sender.who && it.place == a.place
  | .oneOwner => ownsNow a started
  | .winning => tBacked t a started sent now
  | .ownerAct => (startsState a).any (fun os => !os.seats.any (fun s => s.id == e))
  | .handed => (stood a started).any (fun h => handOf h == some it.kind)

/-- **`endBacked`**: the id is started, and one of the enders the table gives
its item lets this act end it. -/
theorem endBacked_iff {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {e : Id} :
    endBacked t a started sent ended now e = true ↔
      ∃ it, find started e = some it ∧
        ∃ en ∈ codeEnders t it a.sender.who, enderOk t a started sent ended now e it en = true := by
  unfold endBacked
  cases h : find started e with
  | none => simp
  | some it =>
    simp only [List.any_eq_true, Option.some.injEq]
    constructor
    · rintro ⟨en, h1, h2⟩
      refine ⟨it, rfl, en, h1, ?_⟩
      cases en <;> exact h2
    · rintro ⟨_, rfl, en, h1, h2⟩
      refine ⟨en, h1, ?_⟩
      cases en <;> exact h2

theorem endBacked_none {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {e : Id} (h : find started e = none) :
    endBacked t a started sent ended now e = false := by
  simp [endBacked, h]

theorem endBacked_started {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {e : Id} (h : endBacked t a started sent ended now e = true) :
    ∃ it, find started e = some it := by
  obtain ⟨it, h1, -⟩ := endBacked_iff.mp h
  exact ⟨it, h1⟩

/-! ## `Backed` -/

/-- **`Backed`**: its ten conjuncts, as the core writes them (edition 4:
everyone never sends, law 24; the deploy's outcome in place of a sign-in way
while the lock is open, laws 23, 31; the line read by `mustSign` and
`startBacked`, law 54). -/
theorem Backed_iff {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {t : Table} {outside : List Id} {roots : List (Id × Nat)}
    {ln : LineOf} :
    Backed a started sent ended now si t outside roots ln = true ↔
      placed t a started = true ∧
      (a.sender.who != .everyone) = true ∧
      (a.sender.who != .system ||
        (a.ends.isEmpty && a.standsOn.isEmpty &&
          a.starts.all (fun st => (t.entry st.kind).startedBy == .door))) = true ∧
      ((t.causes && a.sender.who.isReaction) ||
        (if a.sender.deploy then
           si.deployOpen &&
             ((si.firstOwner.isNone && firstKey a started ended) ||
               si.firstOwner == some a.sender.who)
         else si.ways.contains a.sender.verifier)) = true ∧
      (!mustSign t a started ln || signed a si) = true ∧
      (!(t.signFixed && onKeys a started) || signed a si || firstKey a started ended) = true ∧
      (!t.causes || caused t a started) = true ∧
      (!a.starts.any (·.kind == .voice) || (a.starts.length == 1 && a.ends.isEmpty)) = true ∧
      (∀ st ∈ a.starts, startBacked t a started sent ended now si st outside roots ln = true) ∧
      (∀ e ∈ a.ends, endBacked t a started sent ended now e = true) := by
  unfold Backed
  simp only [Bool.and_eq_true, List.all_eq_true, and_assoc]

theorem Backed_placed {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {t : Table} {outside : List Id} {roots : List (Id × Nat)}
    {ln : LineOf} (h : Backed a started sent ended now si t outside roots ln = true) : placed t a started = true :=
  (Backed_iff.mp h).1

theorem Backed_starts {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {t : Table} {outside : List Id} {roots : List (Id × Nat)}
    {ln : LineOf} (h : Backed a started sent ended now si t outside roots ln = true) :
    ∀ st ∈ a.starts, startBacked t a started sent ended now si st outside roots ln = true :=
  (Backed_iff.mp h).2.2.2.2.2.2.2.2.1

theorem Backed_ends {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {t : Table} {outside : List Id} {roots : List (Id × Nat)}
    {ln : LineOf} (h : Backed a started sent ended now si t outside roots ln = true) :
    ∀ e ∈ a.ends, endBacked t a started sent ended now e = true :=
  (Backed_iff.mp h).2.2.2.2.2.2.2.2.2

theorem Backed_signed_in {a : Act} {started : List Item} {sent : List Sent} {ended : List Id}
    {now : Stamp} {si : SignIns} {t : Table} {outside : List Id} {roots : List (Id × Nat)}
    {ln : LineOf} (h : Backed a started sent ended now si t outside roots ln = true) :
    ((t.causes && a.sender.who.isReaction) ||
      (if a.sender.deploy then
         si.deployOpen &&
           ((si.firstOwner.isNone && firstKey a started ended) ||
             si.firstOwner == some a.sender.who)
       else si.ways.contains a.sender.verifier)) = true :=
  (Backed_iff.mp h).2.2.2.1

/-- **Restated (run 5, change 2).** A backed act that is not sent with the
deploy's outcome is a reaction or came through a sign-in way of the policy.
Run 4's statement, without `hd`, is false of edition 4: an act sent with the
deploy's outcome while the lock is open needs no sign-in way (laws 23, 31;
`Backed_deploy`). -/
theorem Backed_signed_in_of_notDeploy {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {t : Table} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf}
    (h : Backed a started sent ended now si t outside roots ln = true)
    (hd : a.sender.deploy = false) :
    ((t.causes && a.sender.who.isReaction) || si.ways.contains a.sender.verifier) = true := by
  have := Backed_signed_in h; simpa [hd] using this

/-- **New (run 5).** A backed act sent with the deploy's outcome that is not a
reaction finds the lock open, and is the first key while no first owner
stands, or is the first owner's (laws 23, 31). -/
theorem Backed_deploy {a : Act} {started : List Item} {sent : List Sent}
    {ended : List Id} {now : Stamp} {si : SignIns} {t : Table} {outside : List Id}
    {roots : List (Id × Nat)} {ln : LineOf}
    (h : Backed a started sent ended now si t outside roots ln = true)
    (hd : a.sender.deploy = true) (hr : (t.causes && a.sender.who.isReaction) = false) :
    si.deployOpen = true ∧
      ((si.firstOwner.isNone && firstKey a started ended) || si.firstOwner == some a.sender.who)
        = true := by
  have := Backed_signed_in h; simp only [hd, hr, if_true, Bool.false_or] at this
  simpa [Bool.and_eq_true] using this

/-! ## `tBacked` -/

/-- **New (run 5, change 2).** What takes T, in its parts (laws 17, 52, 53):
an owner state stands; the act stands on it, or need not; it starts no voice;
every voice it stands on names its content (and the state, as the table says)
and hangs on a seat of that state; and the seats' persons win, or the silence
removes. -/
theorem tBacked_iff {t : Table} {a : Act} {started : List Item} {sent : List Sent} {now : Stamp} :
    tBacked t a started sent now = true ↔
      ∃ sid os, ownerState started = some (sid, os) ∧
        (a.standsOn.contains sid || !(t.tActsOnState || (startsState a).isSome)) = true ∧
        (a.starts.all (fun st => st.kind != .voice)) = true ∧
        (((a.standsOn.filterMap (find started)).filter (fun it => it.kind == .voice)).all
          (fun v =>
            (match v.payload with
             | .names c' under =>
               c' == contentOf a &&
                 (if t.voiceKeepsState then
                    !(t.voiceDiesWithState && os.voiceDiesWithState) || under == some sid
                  else under == (if a.standsOn.contains sid then some sid else none))
             | _ => false) &&
            v.src.any (fun o => os.seats.any (fun s => s.id == o)))) = true ∧
        (os.family.wins (os.personsOf
            (((a.standsOn.filterMap (find started)).filter (fun it => it.kind == .voice)).filterMap
              (·.src))) ||
          bySilence t a started sent now os (os.personsOf
            (((a.standsOn.filterMap (find started)).filter (fun it => it.kind == .voice)).filterMap
              (·.src)))) = true := by
  unfold tBacked
  cases h : ownerState started with
  | none => simp
  | some p =>
    obtain ⟨sid, os⟩ := p
    simp only [Bool.and_eq_true, Option.some.injEq, Prod.mk.injEq]
    constructor
    · rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩; exact ⟨sid, os, ⟨rfl, rfl⟩, h1, h2, h3, h4⟩
    · rintro ⟨_, _, ⟨rfl, rfl⟩, h1, h2, h3, h4⟩; exact ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩

/-- **New (run 5).** What takes T needs an owner state. -/
theorem tBacked_ownerState {t : Table} {a : Act} {started : List Item} {sent : List Sent}
    {now : Stamp} (h : tBacked t a started sent now = true) : (ownerState started).isSome = true := by
  obtain ⟨sid, os, hs, -⟩ := tBacked_iff.mp h
  rw [hs]; rfl

/-! ## `refuser` -/

/-- The code's refusals, at every level (the first five tests of `refuser`). -/
def codeObjects (a : Act) (o : Open) (pol : Policy) (c : Code) : Bool :=
  let os := if c.eachStart then statesOf a else (startsState a).toList
  decide (c.maxAct < a.starts.length + a.ends.length + a.standsOn.length) ||
  (c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty) ||
  (c.eachStart && !oncePerSlot a) ||
  !os.all (lawfulState c) ||
  !a.starts.all (fun st =>
      st.kind != .ownership ||
        (match st.holder with
         | .person p =>
           (pol.signedIn.contains p || (pol.deployOpen && pol.firstOwner == some (.person p))) &&
             (!(o == .base || os.any (·.signatures)) || pol.keys.any (fun k => k.1 == p))
         | _ => false))

/-- The base's policy on the making of a lane (law 55). -/
def policyObjects (a : Act) (o : Open) (pol : Policy) : Bool :=
  o == .unmade && a.starts.any (fun st => st.kind == .lane) && !mayMake pol a

/-- Close, which reaches levels 1 to 3. -/
def closeObjects (o : Open) (level : Nat) : Bool :=
  o == .closed && decide (1 ≤ level)

/-- A limit, which reaches levels 2 and 3 and only acts in a part. -/
def limitObjects (a : Act) (v : View) (pol : Policy) (level : Nat) : Bool :=
  decide (2 ≤ level) &&
    (match a.place with
     | .part _ => true
     | _ => false) &&
    (match limitInForce v.limit pol.cap with
     | some n => decide (n < v.count + (a.starts.filter (·.kind.counted)).length)
     | none => false)

/-- The rules, which reach level 3. -/
def ruleObjects (a : Act) (v : View) (pol : Policy) (level : Nat) (c : Code) : Bool :=
  decide (3 ≤ level) && a.starts.any (fun st =>
      st.kind == .row &&
        (v.rules.any (fun r => r.objects c.rulesBySee st v.rows) ||
          pol.globalRules.any (fun r =>
            r.objects c.rulesBySee st (if c.globalByAct then none else v.rows))))

/-- **`refuser`**, in its five refusers, in their order. -/
theorem refuser_eq (a : Act) (v : View) (o : Open) (pol : Policy) (level : Nat) (c : Code) :
    refuser a v o pol level c =
      if codeObjects a o pol c then some .code
      else if policyObjects a o pol then some .policy
      else if closeObjects o level then some .close
      else if limitObjects a v pol level then some .limit
      else if ruleObjects a v pol level c then some .rule
      else none := by
  simp only [refuser, codeObjects, policyObjects, closeObjects, limitObjects, ruleObjects]
  by_cases hP : c.maxAct < a.starts.length + a.ends.length + a.standsOn.length
  · simp [hP]
  · by_cases h2 : (c.refuseEmpty && a.starts.isEmpty && a.ends.isEmpty) = true <;>
    by_cases h3 : (c.eachStart && !oncePerSlot a) = true <;>
    by_cases h4 : (!(if c.eachStart = true then statesOf a else (startsState a).toList).all
      (lawfulState c)) = true <;>
    (try simp only [Bool.not_eq_true] at h2 h3 h4) <;>
    simp only [hP, h2, h3, h4, if_true, if_false, decide_false, Bool.false_or, Bool.or_true,
      Bool.true_or, Bool.false_eq_true] <;> rfl

theorem refuser_none_iff {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code} :
    refuser a v o pol level c = none ↔
      codeObjects a o pol c = false ∧ policyObjects a o pol = false ∧
        closeObjects o level = false ∧ limitObjects a v pol level = false ∧
        ruleObjects a v pol level c = false := by
  rw [refuser_eq]
  cases codeObjects a o pol c <;> cases policyObjects a o pol <;> cases closeObjects o level <;>
    cases limitObjects a v pol level <;> cases ruleObjects a v pol level c <;> simp

theorem refuser_code_iff {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code} :
    refuser a v o pol level c = some .code ↔ codeObjects a o pol c = true := by
  rw [refuser_eq]
  cases codeObjects a o pol c <;> cases policyObjects a o pol <;> cases closeObjects o level <;>
    cases limitObjects a v pol level <;> cases ruleObjects a v pol level c <;> simp

theorem refuser_policy_iff {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat}
    {c : Code} :
    refuser a v o pol level c = some .policy ↔
      codeObjects a o pol c = false ∧ policyObjects a o pol = true := by
  rw [refuser_eq]
  cases codeObjects a o pol c <;> cases policyObjects a o pol <;> cases closeObjects o level <;>
    cases limitObjects a v pol level <;> cases ruleObjects a v pol level c <;> simp

theorem refuser_close_iff {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat}
    {c : Code} :
    refuser a v o pol level c = some .close ↔
      codeObjects a o pol c = false ∧ policyObjects a o pol = false ∧
        closeObjects o level = true := by
  rw [refuser_eq]
  cases codeObjects a o pol c <;> cases policyObjects a o pol <;> cases closeObjects o level <;>
    cases limitObjects a v pol level <;> cases ruleObjects a v pol level c <;> simp

theorem refuser_limit_iff {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat}
    {c : Code} :
    refuser a v o pol level c = some .limit ↔
      codeObjects a o pol c = false ∧ policyObjects a o pol = false ∧
        closeObjects o level = false ∧ limitObjects a v pol level = true := by
  rw [refuser_eq]
  cases codeObjects a o pol c <;> cases policyObjects a o pol <;> cases closeObjects o level <;>
    cases limitObjects a v pol level <;> cases ruleObjects a v pol level c <;> simp

theorem refuser_rule_iff {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat}
    {c : Code} :
    refuser a v o pol level c = some .rule ↔
      codeObjects a o pol c = false ∧ policyObjects a o pol = false ∧
        closeObjects o level = false ∧ limitObjects a v pol level = false ∧
        ruleObjects a v pol level c = true := by
  rw [refuser_eq]
  cases codeObjects a o pol c <;> cases policyObjects a o pol <;> cases closeObjects o level <;>
    cases limitObjects a v pol level <;> cases ruleObjects a v pol level c <;> simp

/-- The refusers never answer `.live` or `.backed`. -/
theorem refuser_ne_live {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat} {c : Code} :
    refuser a v o pol level c ≠ some .live := by
  rw [refuser_eq]; repeat' split
  all_goals simp

theorem refuser_ne_backed {a : Act} {v : View} {o : Open} {pol : Policy} {level : Nat}
    {c : Code} : refuser a v o pol level c ≠ some .backed := by
  rw [refuser_eq]; repeat' split
  all_goals simp

theorem closeObjects_iff {o : Open} {level : Nat} :
    closeObjects o level = true ↔ o = .closed ∧ 1 ≤ level := by
  simp [closeObjects]

/-- Close does not reach an act at level 0. -/
theorem refuser_ne_close_of_level_zero {a : Act} {v : View} {o : Open} {pol : Policy}
    {c : Code} : refuser a v o pol 0 c ≠ some .close := by
  intro h
  have := (refuser_close_iff.mp h).2.2
  simp [closeObjects] at this

/-! ## `levelAt` -/

/-- Where the refusers are given level 0: an owner act that rests on silence
where a closed lane takes a removal by silence, or the shape of a timer's
start where it takes that (law 20). -/
def levelZero (t : Table) (s : State) (now : Stamp) (a : Act) : Bool :=
  (t.closedTakesSilence && restsOnSilence t a s.started s.sent now) ||
    (t.closedTakesTimerOn && timerOnShape s.started (contentOf a))

theorem levelAt_eq (t : Table) (s : State) (now : Stamp) (a : Act) :
    levelAt t s now a = if levelZero t s now a then 0 else a.level t s.started := rfl

theorem levelAt_of_levelZero {t : Table} {s : State} {now : Stamp} {a : Act}
    (h : levelZero t s now a = true) : levelAt t s now a = 0 := by
  rw [levelAt_eq, if_pos h]

theorem levelAt_of_not_levelZero {t : Table} {s : State} {now : Stamp} {a : Act}
    (h : levelZero t s now a = false) : levelAt t s now a = a.level t s.started := by
  rw [levelAt_eq]; simp [h]

theorem levelAt_zero_iff {t : Table} {s : State} {now : Stamp} {a : Act} :
    levelAt t s now a = 0 ↔ levelZero t s now a = true ∨ a.level t s.started = 0 := by
  rw [levelAt_eq]; cases levelZero t s now a <;> simp

theorem levelAt_le (t : Table) (s : State) (now : Stamp) (a : Act) :
    levelAt t s now a ≤ a.level t s.started := by
  rw [levelAt_eq]; split <;> omega

theorem levelAt_pos_iff {t : Table} {s : State} {now : Stamp} {a : Act} :
    0 < levelAt t s now a ↔ levelZero t s now a = false ∧ 0 < a.level t s.started := by
  rw [levelAt_eq]; cases levelZero t s now a <;> simp

/-- Where neither reading of law 20 is on, the level is the act's own. -/
theorem levelAt_of_off {t : Table} {s : State} {now : Stamp} {a : Act}
    (h1 : t.closedTakesSilence = false) (h2 : t.closedTakesTimerOn = false) :
    levelAt t s now a = a.level t s.started := by
  apply levelAt_of_not_levelZero; simp [levelZero, h1, h2]

/-! ## `judge` -/

/-- The judging point of the act, as the judge reads it. -/
def nowOf (t : Table) (s : State) (a₀ : Act) : Stamp := judgingPoint t s (t.idsOf a₀)

/-- The base's policy at the judging point. -/
def polOf (t : Table) (base : BaseRecord) (s : State) (a₀ : Act) : Policy :=
  (base.at (nowOf t s a₀).base).atDeploy s

/-- The sign-ins the judge reads (edition 4: with the deploy's lock and first
owner, from the state it is given, laws 23, 56). -/
def siOf (t : Table) (base : BaseRecord) (s : State) (a₀ : Act) : SignIns :=
  (base.at (if t.signInAtJudging then (nowOf t s a₀).base
            else (t.idsOf a₀).stamp.base)).toSignIns.atDeploy s

/-- A draft's standing in the base, with the person at its root. -/
def rootsOf (t : Table) (base : BaseRecord) (s : State) (a₀ : Act) : List (Id × Nat) :=
  if t.lanesAreMade then draftPairs (polOf t base s a₀) s (t.idsOf a₀) else []

def outsideOf (t : Table) (base : BaseRecord) (s : State) (a₀ : Act) : List Id :=
  (rootsOf t base s a₀).map (·.1)

/-- The judge's first test: what it answers `.live`. -/
def refusedLive (t : Table) (base : BaseRecord) (s : State) (a₀ : Act) : Bool :=
  let a := t.idsOf a₀
  let outside := outsideOf t base s a₀
  -- (after the read: fable R3, neon B11) an act the owners' voices pass
  let voiced := tBacked t a s.started s.sent (nowOf t s a₀)
  !liveWith t.staleInLive a s.started s.ended outside || (!voiced && !namesHers s a outside) ||
    !a.standsOn.all (fun i => (find s.started i).all (fun it =>
      it.kind != .voice || it.holder == a.sender.who ||
        (match it.payload with
         | .names c _ => c == contentOf a
         | _ => false))) ||
    (t.hiddenIsMissing && !voiced &&
      !a.ends.all (fun e => (find s.started e).all (namesSee s a)))

/-- The judge's second test. -/
def backedOk (t : Table) (base : BaseRecord) (s : State) (a₀ : Act) : Bool :=
  Backed (t.idsOf a₀) s.started s.sent s.ended (nowOf t s a₀) (siOf t base s a₀) t
    (outsideOf t base s a₀) (rootsOf t base s a₀) s.line

/-- The judge's third test: the first refuser that objects. -/
def refusal (t : Table) (base : BaseRecord) (s : State) (a₀ : Act) : Option Why :=
  refuser (t.idsOf a₀) (viewOf t s (t.idsOf a₀) (polOf t base s a₀).agents) (openFor t s)
    (polOf t base s a₀) (levelAt t s (nowOf t s a₀) (t.idsOf a₀)) t.code

/-- **`judge`**, in its three tests. -/
theorem judge_eq (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    judge t base s a =
      if refusedLive t base s a then .refused .live
      else if !backedOk t base s a then
        .refused (if placed t (t.idsOf a) s.started then .backed else .code)
      else
        match refusal t base s a with
        | some w => .refused w
        | none => .taken := rfl

/-- The case split behind the judge's `iff`s: each of its tests, true or
false. -/
local macro "judge_cases" : tactic => `(tactic| (
  rw [judge_eq]
  cases h1 : refusedLive _ _ _ _ <;> cases h2 : backedOk _ _ _ _ <;>
    cases h3 : placed _ _ _ <;> cases h4 : refusal _ _ _ _ <;> (try simp)
  all_goals ((try intro); subst_vars
             first
             | exact absurd h4 (by unfold refusal; exact refuser_ne_live)
             | exact absurd h4 (by unfold refusal; exact refuser_ne_backed)
             | simp_all)))

theorem judge_taken_iff {t : Table} {base : BaseRecord} {s : State} {a : Act} :
    judge t base s a = .taken ↔
      refusedLive t base s a = false ∧ backedOk t base s a = true ∧ refusal t base s a = none := by
  rw [judge_eq]
  cases refusedLive t base s a <;> cases backedOk t base s a <;>
    cases refusal t base s a <;> simp <;> split <;> simp

theorem judge_refused_live_iff {t : Table} {base : BaseRecord} {s : State} {a : Act} :
    judge t base s a = .refused .live ↔ refusedLive t base s a = true := by
  judge_cases

theorem judge_refused_backed_iff {t : Table} {base : BaseRecord} {s : State} {a : Act} :
    judge t base s a = .refused .backed ↔
      refusedLive t base s a = false ∧ backedOk t base s a = false ∧
        placed t (t.idsOf a) s.started = true := by
  judge_cases

theorem judge_refused_code_iff {t : Table} {base : BaseRecord} {s : State} {a : Act} :
    judge t base s a = .refused .code ↔
      refusedLive t base s a = false ∧
        ((backedOk t base s a = false ∧ placed t (t.idsOf a) s.started = false) ∨
          (backedOk t base s a = true ∧ refusal t base s a = some .code)) := by
  judge_cases

/-- A refusal by one of the refusers (`policy`, `close`, `limit`, `rule`). -/
theorem judge_refused_by_refuser_iff {t : Table} {base : BaseRecord} {s : State} {a : Act}
    {w : Why} (hl : w ≠ .live) (hb : w ≠ .backed) (hc : w ≠ .code) :
    judge t base s a = .refused w ↔
      refusedLive t base s a = false ∧ backedOk t base s a = true ∧
        refusal t base s a = some w := by
  judge_cases

theorem judge_refused_policy_iff {t : Table} {base : BaseRecord} {s : State} {a : Act} :
    judge t base s a = .refused .policy ↔
      refusedLive t base s a = false ∧ backedOk t base s a = true ∧
        refusal t base s a = some .policy :=
  judge_refused_by_refuser_iff (by decide) (by decide) (by decide)

theorem judge_refused_close_iff {t : Table} {base : BaseRecord} {s : State} {a : Act} :
    judge t base s a = .refused .close ↔
      refusedLive t base s a = false ∧ backedOk t base s a = true ∧
        refusal t base s a = some .close :=
  judge_refused_by_refuser_iff (by decide) (by decide) (by decide)

theorem judge_refused_limit_iff {t : Table} {base : BaseRecord} {s : State} {a : Act} :
    judge t base s a = .refused .limit ↔
      refusedLive t base s a = false ∧ backedOk t base s a = true ∧
        refusal t base s a = some .limit :=
  judge_refused_by_refuser_iff (by decide) (by decide) (by decide)

theorem judge_refused_rule_iff {t : Table} {base : BaseRecord} {s : State} {a : Act} :
    judge t base s a = .refused .rule ↔
      refusedLive t base s a = false ∧ backedOk t base s a = true ∧
        refusal t base s a = some .rule :=
  judge_refused_by_refuser_iff (by decide) (by decide) (by decide)

/-- The first test, one level down. -/
theorem refusedLive_eq_false_iff {t : Table} {base : BaseRecord} {s : State} {a : Act} :
    refusedLive t base s a = false ↔
      liveWith t.staleInLive (t.idsOf a) s.started s.ended (outsideOf t base s a) = true ∧
      (tBacked t (t.idsOf a) s.started s.sent (nowOf t s a) = true ∨
        namesHers s (t.idsOf a) (outsideOf t base s a) = true) ∧
      (∀ i ∈ a.standsOn, (find s.started i).all (fun it =>
        it.kind != .voice || it.holder == a.sender.who ||
          (match it.payload with
           | .names c _ => c == contentOf (t.idsOf a)
           | _ => false)) = true) ∧
      (t.hiddenIsMissing = true → tBacked t (t.idsOf a) s.started s.sent (nowOf t s a) = false →
        ∀ e ∈ a.ends, (find s.started e).all (namesSee s (t.idsOf a)) = true) := by
  simp only [refusedLive, idsOf_standsOn, idsOf_ends, idsOf_sender]
  cases t.hiddenIsMissing <;> cases tBacked t (t.idsOf a) s.started s.sent (nowOf t s a) <;>
    simp [List.all_eq_true, and_assoc]

/-- What a taken act has passed: every test of `liveWith`, and `Backed` on the
act with the ids the gate makes. -/
theorem judge_taken_live {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) :
    liveWith t.staleInLive (t.idsOf a) s.started s.ended (outsideOf t base s a) = true :=
  (refusedLive_eq_false_iff.mp (judge_taken_iff.mp h).1).1

theorem judge_taken_backed {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) :
    Backed (t.idsOf a) s.started s.sent s.ended (nowOf t s a) (siOf t base s a) t
      (outsideOf t base s a) (rootsOf t base s a) s.line = true :=
  (judge_taken_iff.mp h).2.1

theorem judge_taken_refusal {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) : refusal t base s a = none :=
  (judge_taken_iff.mp h).2.2

/-- A refused act that passed the first two tests was refused by a refuser. -/
theorem judge_refused_of_refusal {t : Table} {base : BaseRecord} {s : State} {a : Act} {w : Why}
    (h1 : refusedLive t base s a = false) (h2 : backedOk t base s a = true)
    (h3 : refusal t base s a = some w) : judge t base s a = .refused w := by
  rw [judge_eq]; simp [h1, h2, h3]

/-- The judge reads the base's record only at points at or before the judging
point. Two records that agree there give the same verdict. -/
theorem judge_congr_base {t : Table} {b₁ b₂ : BaseRecord} {s : State} {a : Act}
    (h : ∀ n ≤ (judgingPoint t s a).base, b₁.at n = b₂.at n) :
    judge t b₁ s a = judge t b₂ s a := by
  have hp : polOf t b₁ s a = polOf t b₂ s a := by
    unfold polOf nowOf; rw [judgingPoint_idsOf, h _ (Nat.le_refl _)]
  have hs : siOf t b₁ s a = siOf t b₂ s a := by
    unfold siOf nowOf; rw [judgingPoint_idsOf, idsOf_stamp]
    split
    · rw [h _ (Nat.le_refl _)]
    · rw [h _ (stamp_base_le_judgingPoint t s a)]
  have hr : rootsOf t b₁ s a = rootsOf t b₂ s a := by unfold rootsOf; rw [hp]
  rw [judge_eq, judge_eq]
  unfold refusedLive backedOk refusal outsideOf
  rw [hp, hs, hr]

/-! ## What a step does -/

theorem step_of_taken {t : Table} {base : BaseRecord} {s : State} {a : Act}
    (h : judge t base s a = .taken) :
    step t base s a =
      (s.take (t.idsOf a) (judgingPoint t s a)
        (actRoot a s.started (base.at (judgingPoint t s a).base).agents), .taken) := by
  simp [step, h]

theorem step_of_refused {t : Table} {base : BaseRecord} {s : State} {a : Act} {w : Why}
    (h : judge t base s a = .refused w) : step t base s a = (s, .refused w) := by
  simp [step, h]

/-- What a taken act adds: the items it starts, with its place, the judging
point and its root person; the ids it ends. -/
theorem take_started (s : State) (a : Act) (now : Stamp) (root : Party) :
    (s.take a now root).started = s.started ++ a.starts.map (fun st =>
      { st with place := a.place, stamp := now, root := root,
                giver := if isPermission st.kind then some a.sender.who else none,
                givenFrom := if isPermission st.kind && !st.hangs then st.src else none,
                lentFrom := if isPermission st.kind && st.hangs then st.src else none }) := rfl

/-- Edition 4 (D7): with what the act used (laws 53, 29). -/
theorem take_ended (s : State) (a : Act) (now : Stamp) (root : Party) :
    (s.take a now root).ended = s.ended ++ a.ends ++ usedBy s a := rfl

/-- An item of the state after a taken act is an item of the state before, or
a start of the act, placed at the act's place. -/
theorem mem_take_started {s : State} {a : Act} {now : Stamp} {root : Party} {it : Item}
    (h : it ∈ (s.take a now root).started) :
    it ∈ s.started ∨
      ∃ st ∈ a.starts, it.toStartOf = st ∧ it.place = a.place ∧ it.stamp = now ∧
        it.root = root := by
  rw [take_started, List.mem_append, List.mem_map] at h
  rcases h with h | ⟨st, hst, rfl⟩
  · exact Or.inl h
  · exact Or.inr ⟨st, hst, rfl, rfl, rfl, rfl⟩

/-! ## What a line does to an act -/

/-- A line answers `.judged .taken` only where the judge takes the act. -/
theorem Line.answer_taken {t : Table} {base : BaseRecord} {l : Line} {a : Act}
    (h : l.answer t base a = .judged .taken) : judge t base l.state a = .taken := by
  unfold Line.answer at h
  repeat' split at h
  all_goals first
    | exact Answer.judged.inj h
    | exact absurd h (by simp)
    | simp_all

/-- **The step of a line**: its state stays, or the judge took the act and the
state is the state that takes it. -/
theorem Line.step_state (t : Table) (base : BaseRecord) (l : Line) (a : Act) :
    (l.step t base a).state = l.state ∨
      (judge t base l.state a = .taken ∧
        (l.step t base a).state = l.state.take (t.idsOf a) (judgingPoint t l.state a)
          (actRoot a l.state.started (base.at (judgingPoint t l.state a).base).agents)) := by
  unfold Line.step
  split
  · rename_i v hv
    by_cases hvt : v = .taken
    · subst hvt
      exact Or.inr ⟨Line.answer_taken hv, by simp⟩
    · left; simp [hvt]
  · exact Or.inl rfl

/-- A line reads the base's record only at points at or before the act's
judging point. -/
theorem Line.step_congr_base {t : Table} {b₁ b₂ : BaseRecord} {l : Line} {a : Act}
    (h : ∀ n ≤ (judgingPoint t l.state a).base, b₁.at n = b₂.at n) :
    l.step t b₁ a = l.step t b₂ a := by
  have hj : judge t b₁ l.state a = judge t b₂ l.state a := judge_congr_base h
  have hr : b₁.at (judgingPoint t l.state a).base = b₂.at (judgingPoint t l.state a).base :=
    h _ (Nat.le_refl _)
  unfold Line.step Line.answer
  simp only [hj, hr]

end Machine.Contract
