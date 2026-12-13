/-! SoftlandCore.lean: ONE model for the surviving mathematics of 13 December 2026.
    Scratch, core Lean only. A sketch about a small model, not about the store and not about M1.

    Before this file each piece was proved on a model of its own: Core.lean (one line, four
    kinds of act), Ground.lean (standing), Check.lean and Math.lean (views over abstract marks,
    a game over unnamed moves). Here ONE type of act and ONE record carry all of them, and ONE
    gate judges every act. The other sketch files are not changed and not imported.

    The model (section 0). One line of acts, and the base given as a function of its points.
      Act    id, who, under, basedOn, becauseOf, kind
               id         its name; in section 3 a digest of everything else in the act
               under      the grant cite: `none` = in my own right, as a holder of this layer;
                          `some u` = under the standing `u`
               basedOn    the writer's cut: the base point its writer claims; no verdict reads it
               becauseOf  the lineage cites: the earlier heard acts it was drawn from
      Kind   root | lend | stop | voice | say | bringUp
      Entry  the act, the base point the LINE had seen, the edition of the rules that judged
             it, the verdict. Every arrival gets one, heard or refused.
    No party is named in the code (no `:system`) and no layer is special by its name (no
    singleton `:base`): a holder's own standing is a `root`, and whatever anyone else may do is
    lent down from one (binding is lending).

    What is proved on it. Every theorem is for every history of this model, except the ones
    marked as examples, which are single histories checked by `decide`.
      1. The gate is a reading computed early. Nothing later changes an entry. An old act keeps
         its answer when the code changes, because each entry carries its edition.
      2. Ratchet: the gate-seen point only rises, so a claimed `basedOn` cannot backdate.
      3. Naming: ids that are digests of content cannot contend; chosen ids can.
      4. Down-only Stands: narrow, fall, rooted, nothing floats, nothing lent ends what it is
         lent from.
      5. Deciding together, as a game (`Wins`): any n and k; the tally is read off who holds now.
      6. Sight: the guarded square on the record's own rows, and the two-term live diff.
      7. Where the pieces meet: one history through the gate, standing, the game and sight.
      8. The 59 must-hold statements of pages/3-statements.md, each held to this model, and
         the count, printed when the file is compiled.

    What it is not. One line only. No let-in, no leave, no close, no change of the number, no
    ask, no reply, no second layer to rest on. Scopes and levels are numbers. The base is
    given whole. That M1's 21 kinds of act, or the store's gate, are an instance of this model
    is proved nowhere.

    Run: cd proofs && lake env lean sketch-2026-12-13/SoftlandCore.lean -/

namespace SoftlandCore

/-! ## 0. One model

One line of acts, and the base given as a function of its points. ONE type of act and ONE
record carry everything below. -/

inductive Kind where
  | root (scope : Nat)              -- a holder's own standing: chains start here
  | lend (to : Nat) (scope : Nat)   -- a standing for `to`, resting on the standing named in `under`
  | stop (target : Nat)             -- ends a standing: the one acted under, or one that rests on it
  | voice (t : Nat)                 -- a holder's voice to end the holding of `t`; passes at the number `k`
  | say (level : Nat)               -- a statement, shown to those cleared for `level`
  | bringUp (m : Nat)               -- the line is moved up to point `m` of the base
  deriving DecidableEq

structure Act where
  id : Nat                 -- its name: a digest of everything else in it (section 3)
  who : Nat                -- the sender, as the door says
  under : Option Nat       -- the grant cite: `none` = in my own right as a holder; `some u` = under standing `u`
  basedOn : Nat            -- the writer's cut: the point of the base its writer claims to have seen
  becauseOf : List Nat     -- the lineage cites: the earlier acts it was drawn from
  kind : Kind
  deriving DecidableEq

/-- one edition of the rules: the parties `0 .. n-1` are counted, the number `k` of the layer,
    what the base says at each of its points (`barred m p`: as of point `m`, the base bars `p`),
    and how secret a thing each party may be shown -/
structure Cfg where
  n : Nat
  k : Nat
  barred : Nat → Nat → Bool
  clear : Nat → Nat

structure St where
  holder : Nat → Bool            -- who holds the layer in her own right
  voted : Nat → Nat → Bool       -- the voices as stored: `voted p t`
  acts : List Act                -- the heard acts, newest first: every cite is looked up here
  stopped : Nat → Bool           -- the standings ended by a `stop`
  taken : Nat → Bool             -- the ids on the line, heard or refused
  pt : Nat                       -- the point of the base this line has seen

/-- what the gate keeps of an arrival: the act, the base point the LINE had seen,
    the edition of the rules that judged it, and the verdict -/
structure Entry where
  act : Act
  seen : Nat
  edition : Nat
  ok : Bool

def holderOf (a : Act) : Nat :=
  match a.kind with
  | .lend to _ => to
  | _ => a.who

def scopeOf (a : Act) : Nat :=
  match a.kind with
  | .root s => s
  | .lend _ s => s
  | _ => 0

/-- how secret an act is: higher is seen by fewer -/
def levelOf (a : Act) : Nat :=
  match a.kind with
  | .say l => l
  | _ => 0

/-- what a standing rests on. `some none`: a root, which rests on its maker's holding of the layer.
    `some (some u)`: a lend, which rests on the standing `u` it was made under.
    `none`: the act is not a standing. -/
def rests (a : Act) : Option (Option Nat) :=
  match a.kind, a.under with
  | .root _, _ => some none
  | .lend _ _, some u => some (some u)
  | _, _ => none

def find (i : Nat) : List Act → Option Act
  | [] => none
  | a :: rest => if a.id = i then some a else find i rest

/-- the chain a standing rests on: itself, what it was lent from, and so on down to a root.
    It is read off the OLDER acts only. -/
def chain : List Act → Nat → List Nat
  | [], _ => []
  | a :: rest, i =>
    if a.id = i then
      match rests a with
      | some none => [i]
      | some (some u) => i :: chain rest u
      | none => []
    else chain rest i

/-- DOWN-ONLY STANDS. A root stands while its maker holds and it was not ended.
    A lend stands while it was not ended and what it rests on stands.
    Nothing is stored: it is read off who holds now, what was ended, and the older acts. -/
def standsIn (h st : Nat → Bool) : List Act → Nat → Bool
  | [], _ => false
  | a :: rest, i =>
    if a.id = i then
      match rests a with
      | some none => h a.who && !st i
      | some (some u) => !st i && standsIn h st rest u
      | none => false
    else standsIn h st rest i

def stands (s : St) (i : Nat) : Bool := standsIn s.holder s.stopped s.acts i

/-- the voices for ending `t` that count: those of parties who hold NOW. A reading. -/
def tally (c : Cfg) (s : St) (t : Nat) : Nat :=
  (List.range c.n).countP (fun p => s.holder p && s.voted p t)

def addVoice (s : St) (p t : Nat) : St :=
  { s with voted := fun a b => (a == p && b == t) || s.voted a b }

def dropHolder (s : St) (t : Nat) : St :=
  { s with holder := fun a => !(a == t) && s.holder a }

def castVoice (c : Cfg) (s : St) (p t : Nat) : St :=
  if c.k ≤ tally c (addVoice s p t) t then dropHolder (addVoice s p t) t else addVoice s p t

/-- binding is lending: every act says how it is done. `under = none`: in my own right, as a
    holder of this layer. `under = some u`: under the standing `u`, which must be on the line,
    be the actor's own, and stand NOW. No party is named in the code. -/
def authOk (s : St) (a : Act) : Bool :=
  match a.under with
  | none => s.holder a.who
  | some u =>
    match find u s.acts with
    | some pa => (holderOf pa == a.who) && stands s u
    | none => false

/-- the lineage cites: each is an earlier heard act that the actor may be shown,
    and this act is shown no wider than it -/
def lineageOk (c : Cfg) (s : St) (a : Act) : Bool :=
  a.becauseOf.all (fun x =>
    match find x s.acts with
    | some b => decide (levelOf b ≤ c.clear a.who) && decide (levelOf b ≤ levelOf a)
    | none => false)

def okK (person : Nat → Bool) (s : St) (a : Act) : Kind → Bool
  | .root _ => a.under.isNone && person a.who
  | .lend _ sc =>
    match a.under with
    | some u =>
      match find u s.acts with
      | some pa => decide (sc ≤ scopeOf pa)
      | none => false
    | none => false
  | .stop t =>
    match a.under with
    | some u => (chain s.acts t).contains u
    | none => false
  | .voice t => a.under.isNone && !(a.who == t) && s.holder t
  | .say _ => true
  | .bringUp _ => true

/-- the verdict. It reads the line's own state and the base AS OF THE POINT THE LINE HAS SEEN.
    It does not read `basedOn`. `person` is what an id says by itself (a person, or not). -/
def judge (person : Nat → Bool) (c : Cfg) (s : St) (a : Act) : Bool :=
  !s.taken a.id && !c.barred s.pt a.who && authOk s a && lineageOk c s a && okK person s a a.kind

def effect (c : Cfg) (s : St) (who : Nat) : Kind → St
  | .root _ => s
  | .lend _ _ => s
  | .stop t => { s with stopped := fun x => (x == t) || s.stopped x }
  | .voice t => castVoice c s who t
  | .say _ => s
  | .bringUp m => { s with pt := max s.pt m }

def push (s : St) (a : Act) : St := { s with acts := a :: s.acts }

def apply (c : Cfg) (s : St) (a : Act) : St := push (effect c s a.who a.kind) a

/-- every arrival is kept on the line, heard or refused: its id is taken -/
def note (s : St) (a : Act) : St := { s with taken := fun x => (x == a.id) || s.taken x }

/-- one arrival: a refused act changes nothing but the line -/
def adv (person : Nat → Bool) (c : Cfg) (s : St) (a : Act) : St :=
  note (cond (judge person c s a) (apply c s a) s) a

/-- the gate: arrivals come oldest first, each with the edition of the rules in force;
    it gives the state and the record -/
def gate (person : Nat → Bool) (R : Nat → Cfg) : St → List (Nat × Act) → St × List Entry
  | s, [] => (s, [])
  | s, (e, a) :: as =>
    ((gate person R (adv person (R e) s a) as).1,
     ⟨a, s.pt, e, judge person (R e) s a⟩ :: (gate person R (adv person (R e) s a) as).2)

/-- a reading of the bare sequence of arrivals: no stored verdict, no stored state -/
def stateAt (person : Nat → Bool) (R : Nat → Cfg) (s : St) (as : List (Nat × Act)) : St :=
  as.foldl (fun s x => adv person (R x.1) s x.2) s

def oks (person : Nat → Bool) (R : Nat → Cfg) (s : St) (as : List (Nat × Act)) : List Bool :=
  (gate person R s as).2.map (·.ok)

/-- a line nobody has written on yet, with its holders -/
def fresh (holder : Nat → Bool) : St :=
  ⟨holder, fun _ _ => false, [], fun _ => false, fun _ => false, 0⟩

/-- what the gate checked of an act, against the acts heard before it, that no later act changes -/
def OkAt (person : Nat → Bool) (rest : List Act) (a : Act) : Prop :=
  (∀ b, b ∈ rest → b.id ≠ a.id) ∧
  (∀ x, x ∈ a.becauseOf → ∃ b, find x rest = some b ∧ levelOf b ≤ levelOf a) ∧
  (∀ sc, a.kind = .root sc → a.under = none ∧ person a.who = true) ∧
  (∀ to sc, a.kind = .lend to sc →
    ∃ u pa, a.under = some u ∧ find u rest = some pa ∧ holderOf pa = a.who ∧ sc ≤ scopeOf pa) ∧
  (∀ t, a.kind = .stop t →
    ∃ u pa, a.under = some u ∧ find u rest = some pa ∧ holderOf pa = a.who ∧ u ∈ chain rest t) ∧
  (∀ t, a.kind = .voice t → a.under = none ∧ a.who ≠ t)

/-- heard acts, newest first, each checked against those before it -/
inductive WG (person : Nat → Bool) : List Act → Prop where
  | nil : WG person []
  | cons {R : List Act} {a : Act} : WG person R → OkAt person R a → WG person (a :: R)

/-- what holds of every state the gate reaches from a fresh line -/
structure Good (person : Nat → Bool) (s : St) : Prop where
  wg : WG person s.acts
  kept : ∀ b, b ∈ s.acts → s.taken b.id = true
  ended : ∀ x, s.stopped x = true → s.taken x = true

@[simp] theorem effect_acts (c : Cfg) (s : St) (who : Nat) (k : Kind) :
    (effect c s who k).acts = s.acts := by
  cases k with
  | voice t => show (castVoice c s who t).acts = s.acts; unfold castVoice; split <;> rfl
  | _ => rfl

@[simp] theorem effect_taken (c : Cfg) (s : St) (who : Nat) (k : Kind) :
    (effect c s who k).taken = s.taken := by
  cases k with
  | voice t => show (castVoice c s who t).taken = s.taken; unfold castVoice; split <;> rfl
  | _ => rfl

@[simp] theorem apply_acts (c : Cfg) (s : St) (a : Act) : (apply c s a).acts = a :: s.acts := by
  show a :: (effect c s a.who a.kind).acts = a :: s.acts
  rw [effect_acts]

@[simp] theorem apply_taken (c : Cfg) (s : St) (a : Act) : (apply c s a).taken = s.taken := by
  show (effect c s a.who a.kind).taken = s.taken
  rw [effect_taken]

theorem adv_taken (person : Nat → Bool) (c : Cfg) (s : St) (a : Act) (x : Nat) :
    (adv person c s a).taken x = ((x == a.id) || s.taken x) := by
  unfold adv
  cases judge person c s a
  · rfl
  · show ((x == a.id) || (apply c s a).taken x) = ((x == a.id) || s.taken x)
    rw [apply_taken]

/-- a refused act changes nothing but the line: its id is taken, and that is all -/
theorem refused_changes_nothing (person : Nat → Bool) (c : Cfg) (s : St) (a : Act)
    (h : judge person c s a = false) : adv person c s a = note s a := by
  unfold adv; rw [h]; rfl

theorem heard_step (person : Nat → Bool) (c : Cfg) (s : St) (a : Act)
    (h : judge person c s a = true) : adv person c s a = note (apply c s a) a := by
  unfold adv; rw [h]; rfl

theorem gate_state (person : Nat → Bool) (R : Nat → Cfg) :
    ∀ (as : List (Nat × Act)) (s : St), (gate person R s as).1 = stateAt person R s as
  | [], _ => rfl
  | (e, a) :: as, s => by
    show (gate person R (adv person (R e) s a) as).1 = stateAt person R (adv person (R e) s a) as
    exact gate_state person R as _

/-! ## 1. The gate is a reading computed early, and an old act keeps its answer -/

def entryAt (person : Nat → Bool) (R : Nat → Cfg) (s : St) (as : List (Nat × Act)) (i : Nat) :
    Option Entry :=
  (as[i]?).map (fun x => ⟨x.2, (stateAt person R s (as.take i)).pt, x.1,
    judge person (R x.1) (stateAt person R s (as.take i)) x.2⟩)

/-- What the gate wrote at arrival `i` is what a reader computes later from the sequence of
    arrivals alone, by folding the first `i` of them. -/
theorem gate_is_reading (person : Nat → Bool) (R : Nat → Cfg) :
    ∀ (as : List (Nat × Act)) (s : St) (i : Nat),
      (gate person R s as).2[i]? = entryAt person R s as i
  | [], _, _ => by simp [gate, entryAt]
  | (e, a) :: as, s, 0 => by simp [gate, entryAt, stateAt]
  | (e, a) :: as, s, i + 1 => by
    have ih := gate_is_reading person R as (adv person (R e) s a) i
    simp only [entryAt, stateAt] at ih
    simp [gate, entryAt, stateAt, ih]

/-- and nothing that arrives later changes it (S23, S51: what is on the record stays as it was) -/
theorem sealed (person : Nat → Bool) (R : Nat → Cfg) (s : St) (as later : List (Nat × Act))
    (i : Nat) (h : i < as.length) :
    entryAt person R s (as ++ later) i = entryAt person R s as i := by
  unfold entryAt
  rw [List.getElem?_append_left h, List.take_append_of_le_length (Nat.le_of_lt h)]

/-- S33, first half: every arrival is kept, heard or refused: the record is as long as the arrivals -/
theorem every_arrival_is_kept (person : Nat → Bool) (R : Nat → Cfg) :
    ∀ (as : List (Nat × Act)) (s : St),
      (gate person R s as).2.map (fun e => (e.edition, e.act)) = as
  | [], _ => rfl
  | (e, a) :: as, s => by
    show (e, a) :: (gate person R (adv person (R e) s a) as).2.map (fun e => (e.edition, e.act))
        = (e, a) :: as
    rw [every_arrival_is_kept person R as _]

/-- S49. Every entry says which rules judged it and at which point of the base: its verdict is
    `judge` under the entry's OWN edition, on the state the arrivals before it give, and its
    `seen` is the base point the line had seen then. -/
theorem entry_names_its_judge (person : Nat → Bool) (R : Nat → Cfg) (s : St)
    (as : List (Nat × Act)) (i : Nat) (e : Entry) (h : (gate person R s as).2[i]? = some e) :
    e.ok = judge person (R e.edition) (stateAt person R s (as.take i)) e.act ∧
    e.seen = (stateAt person R s (as.take i)).pt := by
  rw [gate_is_reading] at h
  unfold entryAt at h
  cases hx : as[i]? with
  | none => rw [hx] at h; cases h
  | some x =>
    rw [hx] at h
    have h' : (⟨x.2, (stateAt person R s (as.take i)).pt, x.1,
        judge person (R x.1) (stateAt person R s (as.take i)) x.2⟩ : Entry) = e := Option.some.inj h
    subst h'
    exact ⟨rfl, rfl⟩

/-- The other end of the dial: a rebuild that reads the kept verdicts and the kept editions
    and never judges. -/
def replay (R : Nat → Cfg) : St → List Entry → St
  | s, [] => s
  | s, e :: es => replay R (note (cond e.ok (apply (R e.edition) s e.act) s) e.act) es

theorem replay_gate (person : Nat → Bool) (R : Nat → Cfg) :
    ∀ (as : List (Nat × Act)) (s : St),
      replay R s (gate person R s as).2 = (gate person R s as).1
  | [], _ => rfl
  | (e, a) :: as, s => by
    show replay R (adv person (R e) s a) (gate person R (adv person (R e) s a) as).2
        = (gate person R (adv person (R e) s a) as).1
    exact replay_gate person R as _

/-- S66. AN OLD ACT KEEPS ITS ANSWER WHEN THE CODE CHANGES. Let `R'` be the rules after any
    number of deploys: new editions added, editions that judged nothing so far changed at will.
    Judging the whole old record again under `R'` gives the same record and the same state,
    because each arrival is judged under the edition it carries. -/
theorem an_old_act_keeps_its_answer (person : Nat → Bool) (R R' : Nat → Cfg) :
    ∀ (as : List (Nat × Act)) (s : St), (∀ x, x ∈ as → R' x.1 = R x.1) →
      gate person R' s as = gate person R s as
  | [], _, _ => rfl
  | (e, a) :: as, s, h => by
    have he : R' e = R e := h (e, a) List.mem_cons_self
    have ih := an_old_act_keeps_its_answer person R R' as (adv person (R e) s a)
      (fun x hx => h x (List.mem_cons_of_mem _ hx))
    show ((gate person R' (adv person (R' e) s a) as).1,
          (⟨a, s.pt, e, judge person (R' e) s a⟩ : Entry) :: (gate person R' (adv person (R' e) s a) as).2)
        = ((gate person R (adv person (R e) s a) as).1,
          (⟨a, s.pt, e, judge person (R e) s a⟩ : Entry) :: (gate person R (adv person (R e) s a) as).2)
    rw [he, ih]

/-- and what arrives after the deploy does not reach back either -/
theorem an_old_entry_stays (person : Nat → Bool) (R R' : Nat → Cfg) (s : St)
    (as later : List (Nat × Act)) (hold : ∀ x, x ∈ as → R' x.1 = R x.1) (i : Nat)
    (h : i < as.length) :
    (gate person R' s (as ++ later)).2[i]? = (gate person R s as).2[i]? := by
  rw [gate_is_reading, sealed person R' s as later i h, ← gate_is_reading,
    an_old_act_keeps_its_answer person R R' as s hold]

def everyone : Nat → Bool := fun _ => true
/-- three holders, the number is two, the base bars nobody -/
def cOpen : Cfg := ⟨3, 2, fun _ _ => false, fun _ => 0⟩
/-- the same, but the base bars party 2 at every point -/
def cBar2 : Cfg := ⟨3, 2, fun _ p => p == 2, fun _ => 0⟩
def three : St := fresh (fun p => decide (p < 3))

/-- Why the edition has to be on the record: judging the old record again under changed code,
    as if it were the same edition, changes an old answer. -/
theorem judging_again_under_new_code_differs :
    oks everyone (fun _ => cOpen) three [(0, ⟨0, 2, none, 0, [], .root 1⟩)] = [true] ∧
    oks everyone (fun _ => cBar2) three [(0, ⟨0, 2, none, 0, [], .root 1⟩)] = [false] := by
  decide

/-- With the edition on the record it does not: the old arrival carries edition 0, the deploy
    adds edition 1 with the changed code, and the old answer stands. -/
theorem with_the_edition_it_does_not :
    oks everyone (fun e => if e = 0 then cOpen else cBar2) three
      [(0, ⟨0, 2, none, 0, [], .root 1⟩), (1, ⟨1, 2, none, 0, [], .root 1⟩)] = [true, false] := by
  decide

/-- A rule moved from the gate to a later reading must be folded again, not filtered.
    Rule: "party 2 is barred". At the gate: 2's voice is refused and holder 0 stays.
    Without it, and with 2's voice then hidden from the view: holder 0 is gone all the same. -/
theorem a_filter_is_not_a_refold :
    (stateAt everyone (fun _ => cBar2) three
      [(0, ⟨0, 2, none, 0, [], .voice 0⟩), (0, ⟨1, 1, none, 0, [], .voice 0⟩)]).holder 0 = true ∧
    (stateAt everyone (fun _ => cOpen) three
      [(0, ⟨0, 2, none, 0, [], .voice 0⟩), (0, ⟨1, 1, none, 0, [], .voice 0⟩)]).holder 0 = false := by
  decide

/-! ## 2. The ratchet -/

theorem castVoice_pt (c : Cfg) (s : St) (p t : Nat) : (castVoice c s p t).pt = s.pt := by
  unfold castVoice; split <;> rfl

theorem effect_pt (c : Cfg) (s : St) (who : Nat) (k : Kind) : s.pt ≤ (effect c s who k).pt := by
  cases k with
  | voice t => show s.pt ≤ (castVoice c s who t).pt; rw [castVoice_pt]; exact Nat.le_refl _
  | bringUp m => exact Nat.le_max_left _ _
  | _ => exact Nat.le_refl _

/-- the point a line has seen never goes back -/
theorem pt_mono (person : Nat → Bool) (c : Cfg) (s : St) (a : Act) :
    s.pt ≤ (adv person c s a).pt := by
  unfold adv
  cases judge person c s a
  · exact Nat.le_refl _
  · show s.pt ≤ (effect c s a.who a.kind).pt
    exact effect_pt c s a.who a.kind

/-- S75, the staying half: the line stays at its point of the base until a `bringUp` is heard -/
theorem stays_at_its_point (person : Nat → Bool) (c : Cfg) (s : St) (a : Act)
    (h : ∀ m, a.kind ≠ .bringUp m) : (adv person c s a).pt = s.pt := by
  unfold adv
  cases judge person c s a
  · rfl
  · show (effect c s a.who a.kind).pt = s.pt
    cases hk : a.kind with
    | voice t => show (castVoice c s a.who t).pt = s.pt; exact castVoice_pt c s a.who t
    | bringUp m => exact absurd hk (h m)
    | _ => rfl

theorem seen_ge (person : Nat → Bool) (R : Nat → Cfg) :
    ∀ (as : List (Nat × Act)) (s : St) (e : Entry), e ∈ (gate person R s as).2 → s.pt ≤ e.seen
  | [], s, e, h => by simp [gate] at h
  | (ed, a) :: as, s, e, h => by
    simp only [gate, List.mem_cons] at h
    rcases h with rfl | h
    · exact Nat.le_refl _
    · exact Nat.le_trans (pt_mono person (R ed) s a) (seen_ge person R as _ e h)

/-- along the record, the gate-seen points only rise -/
theorem seen_mono (person : Nat → Bool) (R : Nat → Cfg) :
    ∀ (as : List (Nat × Act)) (s : St),
      List.Pairwise (fun e f => e.seen ≤ f.seen) (gate person R s as).2
  | [], s => by simp [gate]
  | (ed, a) :: as, s => by
    simp only [gate, List.pairwise_cons]
    exact ⟨fun e he => Nat.le_trans (pt_mono person (R ed) s a) (seen_ge person R as _ e he),
      seen_mono person R as _⟩

/-- THE RATCHET. If the base bars `p` from point `m0` on, in every edition of the rules, and the
    line has seen `m0`, then every later act of `p` on this line is refused: whatever it claims
    in `basedOn`, whatever its id, whatever it cites, whichever edition is in force. -/
theorem ratchet (person : Nat → Bool) (R : Nat → Cfg) (p m0 : Nat)
    (hbar : ∀ ed m, m0 ≤ m → (R ed).barred m p = true) :
    ∀ (as : List (Nat × Act)) (s : St), m0 ≤ s.pt →
      ∀ e, e ∈ (gate person R s as).2 → e.act.who = p → e.ok = false
  | [], s, _, e, h, _ => by simp [gate] at h
  | (ed, a) :: as, s, hs, e, h, hw => by
    simp only [gate, List.mem_cons] at h
    rcases h with rfl | h
    · have hw' : a.who = p := hw
      have hb : (R ed).barred s.pt a.who = true := by rw [hw']; exact hbar ed _ hs
      show judge person (R ed) s a = false
      simp [judge, hb]
    · exact ratchet person R p m0 hbar as _ (Nat.le_trans hs (pt_mono person (R ed) s a)) e h hw

/-- the verdict does not read the writer's cut at all -/
theorem basedOn_is_inert (person : Nat → Bool) (c : Cfg) (s : St) (a : Act) (b : Nat) :
    judge person c s { a with basedOn := b } = judge person c s a := rfl

/-- S70, the narrow reading: the verdict reads the base at the point the line has seen and
    nowhere else. Change what the base says at any other point, or of any other party: the
    verdict is the same. -/
theorem judge_reads_the_base_at_the_seen_point (person : Nat → Bool) (c : Cfg) (s : St) (a : Act)
    (b' : Nat → Nat → Bool) (h : b' s.pt a.who = c.barred s.pt a.who) :
    judge person { c with barred := b' } s a = judge person c s a := by
  show (!s.taken a.id && !b' s.pt a.who && authOk s a && lineageOk c s a && okK person s a a.kind)
      = judge person c s a
  rw [h]; rfl

/-- The gate that is NOT split: it judges by the point the writer claims. -/
def judgeClaimed (person : Nat → Bool) (c : Cfg) (s : St) (a : Act) : Bool :=
  !s.taken a.id && !c.barred a.basedOn a.who && authOk s a && lineageOk c s a
    && okK person s a a.kind

/-- On it, backdating works: party 1 is barred from point 5 on, the line has seen point 9,
    and an act of party 1 that claims point 2 is heard. The split gate refuses it. -/
theorem backdating_works_when_the_claim_judges :
    ∃ (c : Cfg) (s : St) (a : Act), (∀ m, 5 ≤ m → c.barred m 1 = true) ∧ 5 ≤ s.pt ∧ a.who = 1 ∧
      judgeClaimed everyone c s a = true ∧ judge everyone c s a = false :=
  ⟨⟨3, 2, fun m p => decide (5 ≤ m) && p == 1, fun _ => 0⟩, { three with pt := 9 },
    ⟨0, 1, none, 2, [], .root 1⟩, by intro m h; simp [h], by decide, rfl, by decide, by decide⟩

/-- the base, with the software deciding by it: party 1 holds and is heard; the line is brought
    up to a point where the base bars her; her next act is refused -/
theorem brought_up_then_barred :
    oks everyone (fun _ => ⟨3, 2, fun m p => decide (5 ≤ m) && p == 1, fun _ => 0⟩) three
      [(0, ⟨0, 1, none, 0, [], .root 1⟩), (0, ⟨1, 0, none, 0, [], .bringUp 7⟩),
       (0, ⟨2, 1, none, 0, [], .root 1⟩)] = [true, true, false] := by
  decide

/-! ## 3. Naming: the id is a digest of the content -/

/-- the act's id is a digest of everything else in it -/
def Named (dg : Nat → Option Nat → Nat → List Nat → Kind → Nat) (a : Act) : Prop :=
  a.id = dg a.who a.under a.basedOn a.becauseOf a.kind

theorem named_inj (dg : Nat → Option Nat → Nat → List Nat → Kind → Nat)
    (hinj : ∀ w u b l k w' u' b' l' k', dg w u b l k = dg w' u' b' l' k' →
      w = w' ∧ u = u' ∧ b = b' ∧ l = l' ∧ k = k')
    {a b : Act} (ha : Named dg a) (hb : Named dg b) (h : a.id = b.id) : a = b := by
  have h0 : dg a.who a.under a.basedOn a.becauseOf a.kind
      = dg b.who b.under b.basedOn b.becauseOf b.kind := by
    unfold Named at ha hb; rw [← ha, ← hb, h]
  obtain ⟨h1, h2, h3, h4, h5⟩ := hinj _ _ _ _ _ _ _ _ _ _ h0
  cases a; cases b
  simp only [Act.mk.injEq]
  exact ⟨h, h1, h2, h3, h4, h5⟩

/-- an id is taken exactly when an act with that id has arrived -/
theorem taken_iff (person : Nat → Bool) (R : Nat → Cfg) :
    ∀ (as : List (Nat × Act)) (s : St) (x : Nat),
      (stateAt person R s as).taken x = true ↔ (s.taken x = true ∨ ∃ y, y ∈ as ∧ y.2.id = x)
  | [], s, x => by simp [stateAt]
  | (e, a) :: as, s, x => by
    have ih := taken_iff person R as (adv person (R e) s a) x
    show (stateAt person R (adv person (R e) s a) as).taken x = true ↔ _
    rw [ih, adv_taken]
    constructor
    · rintro (h | ⟨b, hb, hx⟩)
      · cases h1 : s.taken x with
        | true => exact Or.inl rfl
        | false =>
          rw [h1] at h
          have h2 : x = a.id := by simpa using h
          exact Or.inr ⟨(e, a), List.mem_cons_self, h2.symm⟩
      · exact Or.inr ⟨b, List.mem_cons_of_mem _ hb, hx⟩
    · rintro (h | ⟨b, hb, hx⟩)
      · exact Or.inl (by simp [h])
      · rcases List.mem_cons.mp hb with hba | hb'
        · exact Or.inl (by rw [← hx, hba]; simp)
        · exact Or.inr ⟨b, hb', hx⟩

/-- NAMING, 1. With digest ids on a fresh line, an act finds its id taken exactly when that
    very act has already arrived. No other act can ever stand in its way. -/
theorem content_ids_block_only_retries (person : Nat → Bool) (R : Nat → Cfg)
    (dg : Nat → Option Nat → Nat → List Nat → Kind → Nat)
    (hinj : ∀ w u b l k w' u' b' l' k', dg w u b l k = dg w' u' b' l' k' →
      w = w' ∧ u = u' ∧ b = b' ∧ l = l' ∧ k = k')
    (as : List (Nat × Act)) (s : St) (a : Act) (h0 : ∀ x, s.taken x = false)
    (has : ∀ y, y ∈ as → Named dg y.2) (ha : Named dg a) :
    (stateAt person R s as).taken a.id = true ↔ ∃ e, (e, a) ∈ as := by
  rw [taken_iff]
  constructor
  · rintro (h | ⟨⟨e, b⟩, hy, hx⟩)
    · rw [h0] at h; cases h
    · have hb : b = a := named_inj dg hinj (has (e, b) hy) ha hx
      exact ⟨e, by rw [← hb]; exact hy⟩
  · rintro ⟨e, h⟩; exact Or.inr ⟨(e, a), h, rfl⟩

/-- NAMING, 2. So the arrival of a different act never changes whether an act's id is free:
    through ids, no two acts are rivals. -/
theorem content_ids_never_rival (person : Nat → Bool) (c : Cfg)
    (dg : Nat → Option Nat → Nat → List Nat → Kind → Nat)
    (hinj : ∀ w u b l k w' u' b' l' k', dg w u b l k = dg w' u' b' l' k' →
      w = w' ∧ u = u' ∧ b = b' ∧ l = l' ∧ k = k')
    (s : St) (a b : Act) (ha : Named dg a) (hb : Named dg b) (hne : a ≠ b) :
    (adv person c s b).taken a.id = s.taken a.id := by
  rw [adv_taken]
  have h : a.id ≠ b.id := fun h => hne (named_inj dg hinj ha hb h)
  simp [h]

/-- NAMING, 3. With chosen ids they are: two parties claim the id 7. Whichever arrives first is
    heard and the other is refused, so the order of arrival has to be on the record. -/
theorem chosen_ids_rival :
    oks everyone (fun _ => cOpen) three
      [(0, ⟨7, 0, none, 0, [], .root 1⟩), (0, ⟨7, 2, none, 0, [], .root 2⟩)] = [true, false] ∧
    oks everyone (fun _ => cOpen) three
      [(0, ⟨7, 2, none, 0, [], .root 2⟩), (0, ⟨7, 0, none, 0, [], .root 1⟩)] = [true, false] := by
  decide

#print axioms gate_is_reading
#print axioms sealed
#print axioms every_arrival_is_kept
#print axioms entry_names_its_judge
#print axioms replay_gate
#print axioms an_old_act_keeps_its_answer
#print axioms an_old_entry_stays
#print axioms seen_mono
#print axioms ratchet
#print axioms basedOn_is_inert
#print axioms judge_reads_the_base_at_the_seen_point
#print axioms content_ids_block_only_retries
#print axioms content_ids_never_rival


/-! ## 4. Down-only Stands: binding is lending -/

/-! ### How the lookups unfold -/

theorem st_find_ne {a : Act} {rest : List Act} {i : Nat} (hid : a.id ≠ i) :
    find i (a :: rest) = find i rest := by
  simp [find, hid]

theorem st_find_eq {a : Act} {rest : List Act} {i : Nat} (hid : a.id = i) :
    find i (a :: rest) = some a := by
  simp [find, hid]

theorem st_find_mem : ∀ (R : List Act) (i : Nat) (b : Act), find i R = some b → b ∈ R ∧ b.id = i
  | [], _, _, h => by simp [find] at h
  | a :: rest, i, b, h => by
    by_cases hid : a.id = i
    · rw [st_find_eq hid] at h
      cases h
      exact ⟨List.mem_cons_self, hid⟩
    · rw [st_find_ne hid] at h
      obtain ⟨hm, hi⟩ := st_find_mem rest i b h
      exact ⟨List.mem_cons_of_mem _ hm, hi⟩

theorem st_chain_ne {a : Act} {rest : List Act} {i : Nat} (hid : a.id ≠ i) :
    chain (a :: rest) i = chain rest i := by
  simp [chain, hid]

theorem st_chain_root {a : Act} {rest : List Act} {i : Nat} (hid : a.id = i)
    (hr : rests a = some none) : chain (a :: rest) i = [i] := by
  simp [chain, hid, hr]

theorem st_chain_lend {a : Act} {rest : List Act} {i u : Nat} (hid : a.id = i)
    (hr : rests a = some (some u)) : chain (a :: rest) i = i :: chain rest u := by
  simp [chain, hid, hr]

theorem st_chain_not {a : Act} {rest : List Act} {i : Nat} (hid : a.id = i)
    (hr : rests a = none) : chain (a :: rest) i = [] := by
  simp [chain, hid, hr]

theorem st_stands_ne {h st : Nat → Bool} {a : Act} {rest : List Act} {i : Nat} (hid : a.id ≠ i) :
    standsIn h st (a :: rest) i = standsIn h st rest i := by
  simp [standsIn, hid]

theorem st_stands_root {h st : Nat → Bool} {a : Act} {rest : List Act} {i : Nat} (hid : a.id = i)
    (hr : rests a = some none) : standsIn h st (a :: rest) i = (h a.who && !st i) := by
  simp [standsIn, hid, hr]

theorem st_stands_lend {h st : Nat → Bool} {a : Act} {rest : List Act} {i u : Nat} (hid : a.id = i)
    (hr : rests a = some (some u)) :
    standsIn h st (a :: rest) i = (!st i && standsIn h st rest u) := by
  simp [standsIn, hid, hr]

theorem st_stands_not {h st : Nat → Bool} {a : Act} {rest : List Act} {i : Nat} (hid : a.id = i)
    (hr : rests a = none) : standsIn h st (a :: rest) i = false := by
  simp [standsIn, hid, hr]

theorem st_rests_root {a : Act} (h : rests a = some none) : ∃ sc, a.kind = .root sc := by
  cases hk : a.kind <;> cases hu : a.under <;> simp [rests, hk, hu] at h
  all_goals exact ⟨_, rfl⟩

theorem st_rests_lend {a : Act} {u : Nat} (h : rests a = some (some u)) :
    (∃ to sc, a.kind = .lend to sc) ∧ a.under = some u := by
  cases hk : a.kind <;> cases hu : a.under <;> simp [rests, hk, hu] at h
  subst h
  exact ⟨⟨_, _, rfl⟩, rfl⟩

theorem st_rests_of_root {a : Act} {sc : Nat} (hk : a.kind = .root sc) : rests a = some none := by
  simp [rests, hk]

theorem st_rests_of_lend {a : Act} {to sc u : Nat} (hk : a.kind = .lend to sc)
    (hu : a.under = some u) : rests a = some (some u) := by
  simp [rests, hk, hu]

/-- every link of a chain is an act on the line -/
theorem chain_ids : ∀ (R : List Act) (y x : Nat), x ∈ chain R y → ∃ b, b ∈ R ∧ b.id = x
  | [], _, _, h => by simp [chain] at h
  | a :: rest, y, x, h => by
    by_cases hid : a.id = y
    · cases hr : rests a with
      | none => rw [st_chain_not hid hr] at h; cases h
      | some o =>
        cases o with
        | none =>
          rw [st_chain_root hid hr] at h
          have hx : x = y := by simpa using h
          exact ⟨a, List.mem_cons_self, by rw [hx]; exact hid⟩
        | some u =>
          rw [st_chain_lend hid hr] at h
          rcases List.mem_cons.mp h with hx | hx
          · exact ⟨a, List.mem_cons_self, by rw [hx]; exact hid⟩
          · obtain ⟨b, hb, hbi⟩ := chain_ids rest u x hx
            exact ⟨b, List.mem_cons_of_mem _ hb, hbi⟩
    · rw [st_chain_ne hid] at h
      obtain ⟨b, hb, hbi⟩ := chain_ids rest y x h
      exact ⟨b, List.mem_cons_of_mem _ hb, hbi⟩

/-- only an act on the line has a chain at all -/
theorem chain_self : ∀ (R : List Act) (y x : Nat), x ∈ chain R y → ∃ b, b ∈ R ∧ b.id = y
  | [], _, _, h => by simp [chain] at h
  | a :: rest, y, x, h => by
    by_cases hid : a.id = y
    · exact ⟨a, List.mem_cons_self, hid⟩
    · rw [st_chain_ne hid] at h
      obtain ⟨b, hb, hbi⟩ := chain_self rest y x h
      exact ⟨b, List.mem_cons_of_mem _ hb, hbi⟩

/-- a link found among the older acts is not the new head: ids on the line are never reused -/
theorem st_link_not_head {person : Nat → Bool} {R : List Act} {a : Act} (hok : OkAt person R a)
    {y x : Nat} (hx : x ∈ chain R y) : a.id ≠ x := by
  obtain ⟨b, hb, hbi⟩ := chain_ids R y x hx
  intro e
  exact hok.1 b hb (by rw [hbi, e])

/-! ### The gate keeps the record well grounded -/

/-- a line nobody has written on is well grounded -/
theorem good_fresh (person : Nat → Bool) (h : Nat → Bool) : Good person (fresh h) :=
  ⟨WG.nil, fun b hb => by simp [fresh] at hb, fun x hx => by simp [fresh] at hx⟩

/-- what the gate checked of a heard act is what `OkAt` says: the cites it names were on the
    line before it, and its id was free -/
theorem judge_okAt (person : Nat → Bool) (c : Cfg) (s : St) (a : Act) (hg : Good person s)
    (h : judge person c s a = true) : OkAt person s.acts a := by
  unfold judge at h
  simp only [Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨ht, _⟩, hauth⟩, hlin⟩, hk⟩ := h
  have htk : s.taken a.id = false := by
    cases htk : s.taken a.id with
    | false => rfl
    | true => rw [htk] at ht; simp at ht
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro b hb hid
    have h1 := hg.kept b hb
    rw [hid, htk] at h1
    cases h1
  · intro x hx
    simp only [lineageOk, List.all_eq_true] at hlin
    have h1 := hlin x hx
    cases hf : find x s.acts with
    | none => rw [hf] at h1; simp at h1
    | some b =>
      rw [hf] at h1
      simp at h1
      exact ⟨b, rfl, h1.2⟩
  · intro sc hkind
    rw [hkind] at hk
    cases hu : a.under with
    | none =>
      simp [okK, hu] at hk
      exact ⟨rfl, hk⟩
    | some u => simp [okK, hu] at hk
  · intro to sc hkind
    rw [hkind] at hk
    cases hu : a.under with
    | none => simp [okK, hu] at hk
    | some u =>
      cases hf : find u s.acts with
      | none => simp [okK, hu, hf] at hk
      | some pa =>
        simp [okK, hu, hf] at hk
        simp [authOk, hu, hf] at hauth
        exact ⟨u, pa, rfl, hf, hauth.1, hk⟩
  · intro t hkind
    rw [hkind] at hk
    cases hu : a.under with
    | none => simp [okK, hu] at hk
    | some u =>
      cases hf : find u s.acts with
      | none => simp [authOk, hu, hf] at hauth
      | some pa =>
        simp [okK, hu] at hk
        simp [authOk, hu, hf] at hauth
        exact ⟨u, pa, rfl, hf, hauth.1, hk⟩
  · intro t hkind
    rw [hkind] at hk
    cases hu : a.under with
    | none =>
      simp [okK, hu] at hk
      exact ⟨rfl, hk.1⟩
    | some u => simp [okK, hu] at hk

theorem st_castVoice_stopped (c : Cfg) (s : St) (p t : Nat) :
    (castVoice c s p t).stopped = s.stopped := by
  unfold castVoice; split <;> rfl

/-- every arrival, heard or refused, leaves the record well grounded -/
theorem good_adv (person : Nat → Bool) (c : Cfg) (s : St) (a : Act) (hg : Good person s) :
    Good person (adv person c s a) := by
  cases hj : judge person c s a with
  | false =>
    rw [refused_changes_nothing person c s a hj]
    refine ⟨hg.wg, ?_, ?_⟩
    · intro b hb
      show ((b.id == a.id) || s.taken b.id) = true
      rw [hg.kept b hb]; simp
    · intro x hx
      show ((x == a.id) || s.taken x) = true
      rw [hg.ended x hx]; simp
  | true =>
    rw [heard_step person c s a hj]
    have hok := judge_okAt person c s a hg hj
    refine ⟨?_, ?_, ?_⟩
    · show WG person (apply c s a).acts
      rw [apply_acts]; exact WG.cons hg.wg hok
    · intro b hb
      have hb' : b ∈ (apply c s a).acts := hb
      rw [apply_acts] at hb'
      show ((b.id == a.id) || (apply c s a).taken b.id) = true
      rw [apply_taken]
      rcases List.mem_cons.mp hb' with hba | hb''
      · rw [hba]; simp
      · rw [hg.kept b hb'']; simp
    · intro x hx
      have hx' : (effect c s a.who a.kind).stopped x = true := hx
      show ((x == a.id) || (apply c s a).taken x) = true
      rw [apply_taken]
      have key : s.taken x = true := by
        cases hk : a.kind with
        | root sc => rw [hk] at hx'; exact hg.ended x hx'
        | lend to sc => rw [hk] at hx'; exact hg.ended x hx'
        | say l => rw [hk] at hx'; exact hg.ended x hx'
        | bringUp m => rw [hk] at hx'; exact hg.ended x hx'
        | voice t =>
          rw [hk] at hx'
          have hx2 : (castVoice c s a.who t).stopped x = true := hx'
          rw [st_castVoice_stopped] at hx2
          exact hg.ended x hx2
        | stop t =>
          rw [hk] at hx'
          have hx2 : ((x == t) || s.stopped x) = true := hx'
          cases hs : s.stopped x with
          | true => exact hg.ended x hs
          | false =>
            rw [hs] at hx2
            have hxt : x = t := by simpa using hx2
            obtain ⟨u, pa, _, _, _, hch⟩ := hok.2.2.2.2.1 t hk
            obtain ⟨b, hb, hbi⟩ := chain_self s.acts t u hch
            rw [hxt, ← hbi]; exact hg.kept b hb
      rw [key]; simp

/-- so does every history: whatever arrives, in whatever order, under whatever editions -/
theorem good_stateAt (person : Nat → Bool) (R : Nat → Cfg) :
    ∀ (as : List (Nat × Act)) (s : St), Good person s → Good person (stateAt person R s as)
  | [], _, h => h
  | x :: as, s, h => by
    show Good person (stateAt person R (adv person (R x.1) s x.2) as)
    exact good_stateAt person R as _ (good_adv person (R x.1) s x.2 h)

/-! ### What follows from looking only down the chain -/

/-- B7, S59: when a standing is ended, everything that rests on it no longer stands.
    Nothing is cleaned up for this: `standsIn` is read off the chain each time. -/
theorem fall (h st : Nat → Bool) : ∀ (R : List Act) (y x : Nat),
    st x = true → x ∈ chain R y → standsIn h st R y = false
  | [], _, _, _, hx => by simp [chain] at hx
  | a :: rest, y, x, hst, hx => by
    by_cases hid : a.id = y
    · cases hr : rests a with
      | none => exact st_stands_not hid hr
      | some o =>
        cases o with
        | none =>
          rw [st_chain_root hid hr] at hx
          have hxy : x = y := by simpa using hx
          rw [st_stands_root hid hr, ← hxy, hst]; simp
        | some u =>
          rw [st_chain_lend hid hr] at hx
          rw [st_stands_lend hid hr]
          rcases List.mem_cons.mp hx with hxy | hxu
          · rw [← hxy, hst]; simp
          · rw [fall h st rest u x hst hxu]; simp
    · rw [st_chain_ne hid] at hx
      rw [st_stands_ne hid]
      exact fall h st rest y x hst hx

/-- S30: a standing that stands rests, link by link, on a root made by a person who holds the
    layer now. However long the chain of lends, it ties back to one person. -/
theorem rooted (person : Nat → Bool) (h st : Nat → Bool) : ∀ (R : List Act), WG person R →
    ∀ i, standsIn h st R i = true →
      ∃ r, r ∈ R ∧ (∃ sc, r.kind = .root sc) ∧ r.id ∈ chain R i ∧ person r.who = true ∧ h r.who = true := by
  intro R hw
  induction hw with
  | nil => intro i hs; simp [standsIn] at hs
  | cons hR hok ih =>
    rename_i R a
    intro i hs
    by_cases hid : a.id = i
    · cases hr : rests a with
      | none => rw [st_stands_not hid hr] at hs; cases hs
      | some o =>
        cases o with
        | none =>
          rw [st_stands_root hid hr] at hs
          obtain ⟨sc, hk⟩ := st_rests_root hr
          have hh : h a.who = true := by revert hs; cases h a.who <;> simp
          exact ⟨a, List.mem_cons_self, ⟨sc, hk⟩,
            by rw [st_chain_root hid hr, hid]; exact List.mem_cons_self, (hok.2.2.1 sc hk).2, hh⟩
        | some u =>
          rw [st_stands_lend hid hr] at hs
          have hsu : standsIn h st R u = true := by revert hs; cases st i <;> simp
          obtain ⟨r, hr', hroot, hch, hp, hh⟩ := ih u hsu
          exact ⟨r, List.mem_cons_of_mem _ hr', hroot,
            by rw [st_chain_lend hid hr]; exact List.mem_cons_of_mem _ hch, hp, hh⟩
    · rw [st_stands_ne hid] at hs
      obtain ⟨r, hr', hroot, hch, hp, hh⟩ := ih i hs
      exact ⟨r, List.mem_cons_of_mem _ hr', hroot, by rw [st_chain_ne hid]; exact hch, hp, hh⟩

/-- S59, with the governance of section 5: when a holder is ended, everything that rests on a
    root of hers no longer stands. No voice and no stop has to say so. -/
theorem holder_ended_falls (person : Nat → Bool) (h st : Nat → Bool) : ∀ (R : List Act), WG person R →
    ∀ i r, r ∈ R → rests r = some none → r.id ∈ chain R i → h r.who = false →
      standsIn h st R i = false := by
  intro R hw
  induction hw with
  | nil => intro i r hr; cases hr
  | cons hR hok ih =>
    rename_i R a
    intro i r hrm hrr hch hh
    -- if `r` is among the older acts, it is not the head
    have older : ∀ y, r.id ∈ chain R y → r ∈ R := by
      intro y hy
      rcases List.mem_cons.mp hrm with hra | hrR
      · exact absurd (by rw [hra]) (st_link_not_head hok hy)
      · exact hrR
    by_cases hid : a.id = i
    · cases hr : rests a with
      | none => exact st_stands_not hid hr
      | some o =>
        cases o with
        | none =>
          rw [st_chain_root hid hr] at hch
          have hri : r.id = i := by simpa using hch
          have hra : r = a := by
            rcases List.mem_cons.mp hrm with hra | hrR
            · exact hra
            · exact absurd (by rw [hri, hid]) (hok.1 r hrR)
          rw [st_stands_root hid hr, ← hra, hh]; simp
        | some u =>
          rw [st_chain_lend hid hr] at hch
          rw [st_stands_lend hid hr]
          rcases List.mem_cons.mp hch with hri | hru
          · have hra : r = a := by
              rcases List.mem_cons.mp hrm with hra | hrR
              · exact hra
              · exact absurd (by rw [hri, hid]) (hok.1 r hrR)
            rw [hra, hr] at hrr; cases hrr
          · rw [ih u r (older u hru) hrr hru hh]; simp
    · rw [st_chain_ne hid] at hch
      rw [st_stands_ne hid]
      exact ih i r (older i hch) hrr hch hh

/-- S29, S32, S48: down a chain a standing only narrows. Nobody raises her own standing, an
    agent passes on at most what it was given, and a tool does no more than what it runs under. -/
theorem narrow (person : Nat → Bool) : ∀ (R : List Act), WG person R →
    ∀ y x ax ay, x ∈ chain R y → find x R = some ax → find y R = some ay →
      scopeOf ay ≤ scopeOf ax := by
  intro R hw
  induction hw with
  | nil => intro y x ax ay hx; simp [chain] at hx
  | cons hR hok ih =>
    rename_i R a
    intro y x ax ay hx hfx hfy
    by_cases hid : a.id = y
    · rw [st_find_eq hid] at hfy
      cases hfy
      cases hr : rests a with
      | none => rw [st_chain_not hid hr] at hx; cases hx
      | some o =>
        cases o with
        | none =>
          rw [st_chain_root hid hr] at hx
          have hxy : x = y := by simpa using hx
          rw [st_find_eq (hid.trans hxy.symm)] at hfx
          cases hfx
          exact Nat.le_refl _
        | some u =>
          rw [st_chain_lend hid hr] at hx
          rcases List.mem_cons.mp hx with hxy | hxu
          · rw [st_find_eq (hid.trans hxy.symm)] at hfx
            cases hfx
            exact Nat.le_refl _
          · rw [st_find_ne (st_link_not_head hok hxu)] at hfx
            obtain ⟨⟨to, sc, hk⟩, hu⟩ := st_rests_lend hr
            obtain ⟨u', pa, hu', hfu, _, hle⟩ := hok.2.2.2.1 to sc hk
            have e : u' = u := by rw [hu] at hu'; exact (Option.some.inj hu').symm
            rw [e] at hfu
            have h1 := ih u x ax pa hxu hfx hfu
            have h2 : scopeOf a = sc := by simp [scopeOf, hk]
            rw [h2]; exact Nat.le_trans hle h1
    · rw [st_chain_ne hid] at hx
      rw [st_find_ne hid] at hfy
      rw [st_find_ne (st_link_not_head hok hx)] at hfx
      exact ih y x ax ay hx hfx hfy

/-- "rests on" never loops: two standings that each rest on the other are one standing -/
theorem st_chain_antisymm (person : Nat → Bool) : ∀ (R : List Act), WG person R →
    ∀ x y, x ∈ chain R y → y ∈ chain R x → x = y := by
  intro R hw
  induction hw with
  | nil => intro x y hx; simp [chain] at hx
  | cons hR hok ih =>
    rename_i R a
    intro x y hx hy
    by_cases hid : a.id = y
    · cases hr : rests a with
      | none => rw [st_chain_not hid hr] at hx; cases hx
      | some o =>
        cases o with
        | none =>
          rw [st_chain_root hid hr] at hx
          simpa using hx
        | some u =>
          rw [st_chain_lend hid hr] at hx
          rcases List.mem_cons.mp hx with hxy | hxu
          · exact hxy
          · rw [st_chain_ne (st_link_not_head hok hxu)] at hy
            exact absurd hid (st_link_not_head hok hy)
    · rw [st_chain_ne hid] at hx
      rw [st_chain_ne (st_link_not_head hok hx)] at hy
      exact ih x y hx hy

/-- S74, A5: nothing that is lent can be used to end what it is lent from. A `stop` that is
    heard under the standing `u` never ends a standing that `u` rests on. -/
theorem no_cut_above (person : Nat → Bool) {R : List Act} {a : Act} {t u : Nat}
    (h : WG person (a :: R)) (hk : a.kind = .stop t) (hu : a.under = some u) :
    t ∈ chain R u → t = u := by
  intro ht
  cases h with
  | cons hR hok =>
    obtain ⟨u', pa, hu', _, _, hch⟩ := hok.2.2.2.2.1 t hk
    have e : u' = u := by rw [hu] at hu'; exact (Option.some.inj hu').symm
    rw [e] at hch
    exact st_chain_antisymm person R hR t u ht hch

/-- S8: what a party can do is said by standings, and standings are acts on the line. Every
    heard act is done by a holder in her own right, or under a standing of the actor's own
    that stands at that moment. -/
theorem only_with_standing (person : Nat → Bool) (c : Cfg) (s : St) (a : Act)
    (h : judge person c s a = true) :
    (a.under = none ∧ s.holder a.who = true) ∨
    (∃ u pa, a.under = some u ∧ find u s.acts = some pa ∧ holderOf pa = a.who ∧ stands s u = true) := by
  unfold judge at h
  simp only [Bool.and_eq_true] at h
  obtain ⟨⟨⟨_, hauth⟩, _⟩, _⟩ := h
  cases hu : a.under with
  | none =>
    simp [authOk, hu] at hauth
    exact Or.inl ⟨rfl, hauth⟩
  | some u =>
    cases hf : find u s.acts with
    | none => simp [authOk, hu, hf] at hauth
    | some pa =>
      simp [authOk, hu, hf] at hauth
      exact Or.inr ⟨u, pa, rfl, hf, hauth.1, hauth.2⟩

/-- S24: only those who hold the layer, and those they lend to, change it. An act by anyone
    else is kept on the line and changes nothing. -/
theorem no_standing_changes_nothing (person : Nat → Bool) (c : Cfg) (s : St) (a : Act)
    (h : authOk s a = false) : adv person c s a = note s a := by
  apply refused_changes_nothing
  simp [judge, h]

/-- S31: nothing is on the line by itself. An act done under a standing was done under one
    that stood at that moment and that rests on a root of a person who holds the layer. -/
theorem nothing_floats (person : Nat → Bool) (c : Cfg) (s : St) (a : Act) (u : Nat)
    (hg : Good person s) (h : judge person c s a = true) (hu : a.under = some u) :
    ∃ r, r ∈ s.acts ∧ (∃ sc, r.kind = .root sc) ∧ r.id ∈ chain s.acts u ∧
      person r.who = true ∧ s.holder r.who = true := by
  rcases only_with_standing person c s a h with ⟨hn, _⟩ | ⟨u', pa, hu', _, _, hst⟩
  · rw [hn] at hu; cases hu
  · have e : u' = u := by rw [hu] at hu'; exact (Option.some.inj hu').symm
    rw [e] at hst
    exact rooted person s.holder s.stopped s.acts hg.wg u hst

/-- S32: a standing held in one's own right is a person's. So what one who is not a person
    holds (an agent, a run, a tool) is never a root: it is lent, on behalf of someone. -/
theorem agent_only_borrows (person : Nat → Bool) : ∀ (R : List Act), WG person R →
    ∀ b, b ∈ R → rests b = some none → person (holderOf b) = true := by
  intro R hw
  induction hw with
  | nil => intro b hb; cases hb
  | cons hR hok ih =>
    rename_i R a
    intro b hb hr
    rcases List.mem_cons.mp hb with hba | hbR
    · obtain ⟨sc, hk⟩ := st_rests_root hr
      rw [hba] at hk
      have e : holderOf b = a.who := by rw [hba]; simp [holderOf, hk]
      rw [e]; exact (hok.2.2.1 sc hk).2
    · exact ih b hbR hr

/-- S34, the dependency half: an act is shown no wider than anything it was drawn from. Each
    lineage cite is an older act on the line, and no more secret than the act that cites it. -/
theorem lineage_no_wider (person : Nat → Bool) : ∀ (R : List Act), WG person R →
    ∀ a, a ∈ R → ∀ x, x ∈ a.becauseOf → ∃ b, b ∈ R ∧ b.id = x ∧ levelOf b ≤ levelOf a := by
  intro R hw
  induction hw with
  | nil => intro a ha; cases ha
  | cons hR hok ih =>
    rename_i R a0
    intro a ha x hx
    rcases List.mem_cons.mp ha with hae | haR
    · rw [hae] at hx ⊢
      obtain ⟨b, hf, hl⟩ := hok.2.1 x hx
      obtain ⟨hb, hbi⟩ := st_find_mem R x b hf
      exact ⟨b, List.mem_cons_of_mem _ hb, hbi, hl⟩
    · obtain ⟨b, hb, hbi, hl⟩ := ih a haR x hx
      exact ⟨b, List.mem_cons_of_mem _ hb, hbi, hl⟩

/-- S50, the "can" half: a holder who is a person, whom the base does not bar, can always
    start a chain. Her root is heard under any free id, whatever else is on the line. -/
theorem holder_root_is_heard (person : Nat → Bool) (c : Cfg) (s : St) (p N sc b : Nat)
    (hh : s.holder p = true) (hp : person p = true) (hb : c.barred s.pt p = false)
    (hN : s.taken N = false) : judge person c s ⟨N, p, none, b, [], .root sc⟩ = true := by
  simp [judge, authOk, lineageOk, okK, hh, hp, hb, hN]

theorem st_free_not_stopped {person : Nat → Bool} {s : St} (hg : Good person s) {N : Nat}
    (hN : s.taken N = false) : s.stopped N = false := by
  cases h : s.stopped N with
  | false => rfl
  | true => rw [hg.ended N h] at hN; cases hN

/-- S28 (the lending half): from any state the gate reaches, a holder who is a person, whom the
    base does not bar, can give standing to any party. Her root and then her lend are heard
    under two free ids, and the lent standing stands afterwards. -/
theorem holder_can_lend (person : Nat → Bool) (c : Cfg) (s : St) (p N to sc b : Nat)
    (hg : Good person s) (hh : s.holder p = true) (hp : person p = true)
    (hb : c.barred s.pt p = false) (hN : s.taken N = false) (hN1 : s.taken (N + 1) = false) :
    judge person c s ⟨N, p, none, b, [], .root sc⟩ = true ∧
    judge person c (adv person c s ⟨N, p, none, b, [], .root sc⟩)
      ⟨N + 1, p, some N, b, [], .lend to sc⟩ = true ∧
    stands (adv person c (adv person c s ⟨N, p, none, b, [], .root sc⟩)
      ⟨N + 1, p, some N, b, [], .lend to sc⟩) (N + 1) = true := by
  have hsN := st_free_not_stopped hg hN
  have hsN1 := st_free_not_stopped hg hN1
  have h1 := holder_root_is_heard person c s p N sc b hh hp hb hN
  have h2 : judge person c (adv person c s ⟨N, p, none, b, [], .root sc⟩)
      ⟨N + 1, p, some N, b, [], .lend to sc⟩ = true := by
    rw [heard_step person c s _ h1]
    simp [judge, authOk, lineageOk, okK, note, apply, push, effect, find, stands, standsIn, rests,
      holderOf, scopeOf, hh, hb, hN1, hsN]
  refine ⟨h1, h2, ?_⟩
  rw [heard_step person c _ _ h2, heard_step person c s _ h1]
  simp [note, apply, push, effect, stands, standsIn, rests, hh, hsN, hsN1]

/-- S68 (the "can"): a holder whom the base does not bar can always add to the line from
    inside, under the edition in force: her statement is heard under any free id, and it is
    on the line afterwards. -/
theorem holder_can_add (person : Nat → Bool) (c : Cfg) (s : St) (p N lvl b : Nat)
    (hh : s.holder p = true) (hb : c.barred s.pt p = false) (hN : s.taken N = false) :
    judge person c s ⟨N, p, none, b, [], .say lvl⟩ = true ∧
    (⟨N, p, none, b, [], .say lvl⟩ : Act) ∈ (adv person c s ⟨N, p, none, b, [], .say lvl⟩).acts := by
  have h1 : judge person c s ⟨N, p, none, b, [], .say lvl⟩ = true := by
    simp [judge, authOk, lineageOk, okK, hh, hb, hN]
  refine ⟨h1, ?_⟩
  rw [heard_step person c s _ h1]
  show _ ∈ (apply c s _).acts
  rw [apply_acts]
  exact List.mem_cons_self

/-! ### A small history, so that none of the above is empty talk

Person 1 holds the layer. She makes a root, lends to agent 2, and agent 2 lends on, narrower,
to agent 3. Agent 2 is refused three times. Then she ends what she lent to agent 2. -/

def wPerson : Nat → Bool := fun p => p == 1
def wRules : Nat → Cfg := fun _ => ⟨3, 2, fun _ _ => false, fun _ => 5⟩
def wStart : St := fresh (fun p => p == 1)
def w1 : Act := ⟨1, 1, none, 0, [], .root 10⟩
def w2 : Act := ⟨2, 1, some 1, 0, [], .lend 2 5⟩
def w3 : Act := ⟨3, 2, some 2, 0, [], .lend 3 3⟩
/-- refused: agent 2 lends wider than it holds -/
def w4 : Act := ⟨4, 2, some 2, 0, [], .lend 3 7⟩
/-- refused: agent 2 tries to end the root its own standing was lent from -/
def w5 : Act := ⟨5, 2, some 2, 0, [], .stop 1⟩
/-- refused: agent 2 is not a person and does not hold the layer: it cannot start a chain -/
def w6 : Act := ⟨6, 2, none, 0, [], .root 9⟩
def w7 : Act := ⟨7, 1, some 1, 0, [], .stop 2⟩

/-- The history on the gate. The three attempts of agent 2 are refused and kept. What agent 3
    held stood before the owner's stop and fell with what it stood on. Her own root stands. -/
theorem a_worked_history :
    oks wPerson wRules wStart [(0, w1), (0, w2), (0, w3), (0, w4), (0, w5), (0, w6), (0, w7)]
      = [true, true, true, false, false, false, true] ∧
    stands (stateAt wPerson wRules wStart
      [(0, w1), (0, w2), (0, w3), (0, w4), (0, w5), (0, w6)]) 3 = true ∧
    stands (stateAt wPerson wRules wStart
      [(0, w1), (0, w2), (0, w3), (0, w4), (0, w5), (0, w6), (0, w7)]) 3 = false ∧
    stands (stateAt wPerson wRules wStart
      [(0, w1), (0, w2), (0, w3), (0, w4), (0, w5), (0, w6), (0, w7)]) 1 = true := by
  decide

#print axioms good_adv
#print axioms good_stateAt
#print axioms fall
#print axioms rooted
#print axioms holder_ended_falls
#print axioms narrow
#print axioms no_cut_above
#print axioms only_with_standing
#print axioms no_standing_changes_nothing
#print axioms nothing_floats
#print axioms agent_only_borrows
#print axioms lineage_no_wider
#print axioms holder_root_is_heard
#print axioms holder_can_lend
#print axioms holder_can_add
#print axioms a_worked_history

/-! ## 5. Deciding together, as a game on this gate -/

/-- any number of adversary moves, one after another (copied from Check.lean) -/
inductive Star {S : Type} (R : S → S → Prop) : S → S → Prop where
  | refl (s : S) : Star R s s
  | tail {s t u : S} : Star R s t → R t u → Star R s u

/-- The honest side reaches the goal within `n` moves of its own, whatever the adversary
    does in between and however often. (copied from Check.lean) -/
def Wins {S : Type} (Adv P : S → S → Prop) (G : S → Prop) : Nat → S → Prop
  | 0, s => G s
  | n + 1, s => G s ∨ ∀ s1, Star Adv s s1 → (G s1 ∨ ∃ s2, P s1 s2 ∧ Wins Adv P G n s2)

/-- A count that honest moves can always lower and adversary moves can never raise
    is enough to win, against every adversary. (copied from Check.lean) -/
theorem rank_wins {S : Type} (Adv P : S → S → Prop) (W G : S → Prop) (ρ : S → Nat)
    (hAdv : ∀ s s', W s → Adv s s' → W s' ∧ ρ s' ≤ ρ s)
    (hP : ∀ s, W s → ρ s ≠ 0 → ∃ s', P s s' ∧ W s' ∧ ρ s' < ρ s)
    (hG : ∀ s, W s → ρ s = 0 → G s) :
    ∀ n s, W s → ρ s ≤ n → Wins Adv P G n s := by
  have keeps : ∀ s s1, Star Adv s s1 → W s → W s1 ∧ ρ s1 ≤ ρ s := by
    intro s s1 h
    induction h with
    | refl => intro hw; exact ⟨hw, Nat.le_refl _⟩
    | tail _ hr ih =>
      intro hw
      obtain ⟨hwt, hle⟩ := ih hw
      obtain ⟨hwu, hle'⟩ := hAdv _ _ hwt hr
      exact ⟨hwu, Nat.le_trans hle' hle⟩
  intro n
  induction n with
  | zero => intro s hw hle; exact hG s hw (by omega)
  | succ n ih =>
    intro s hw hle
    refine Or.inr ?_
    intro s1 hstar
    obtain ⟨hw1, hle1⟩ := keeps s s1 hstar hw
    by_cases h0 : ρ s1 = 0
    · exact Or.inl (hG s1 hw1 h0)
    · obtain ⟨s2, hp, hw2, hlt⟩ := hP s1 hw1 h0
      exact Or.inr ⟨s2, hp, ih s2 hw2 (by omega)⟩

theorem countP_lt_of {l : List Nat} {f g : Nat → Bool} (hfg : ∀ q, f q = true → g q = true)
    {p : Nat} (hp : p ∈ l) (hf : f p = false) (hg : g p = true) : l.countP f < l.countP g := by
  induction l with
  | nil => cases hp
  | cons a l ih =>
    rw [List.countP_cons, List.countP_cons]
    have hle : l.countP f ≤ l.countP g := List.countP_mono_left (fun q _ h => hfg q h)
    rcases List.mem_cons.mp hp with hpa | hp'
    · have e1 : (if f a = true then 1 else 0) = 0 := by rw [← hpa, hf]; rfl
      have e2 : (if g a = true then 1 else 0) = 1 := by rw [← hpa, hg]; rfl
      omega
    · have := ih hp'
      have h1 : (if f a = true then 1 else 0) ≤ (if g a = true then 1 else 0) := by
        cases hfa : f a with
        | false => simp
        | true => simp [hfg a hfa]
      omega

theorem exists_of_countP_lt {l : List Nat} {f g : Nat → Bool} (h : l.countP f < l.countP g) :
    ∃ p, p ∈ l ∧ g p = true ∧ f p = false := by
  induction l with
  | nil => simp at h
  | cons a l ih =>
    rw [List.countP_cons, List.countP_cons] at h
    by_cases hc : g a = true ∧ f a = false
    · exact ⟨a, List.mem_cons_self, hc.1, hc.2⟩
    · have h1 : (if g a = true then 1 else 0) ≤ (if f a = true then 1 else 0) := by
        cases hg : g a with
        | false => simp
        | true =>
          cases hf : f a with
          | true => simp
          | false => exact absurd ⟨hg, hf⟩ hc
      obtain ⟨p, hp, h2⟩ := ih (by omega)
      exact ⟨p, List.mem_cons_of_mem _ hp, h2⟩

theorem countP_drop_one (n : Nat) (f g : Nat → Bool) (q : Nat) (hq : q < n) (hf : f q = true)
    (hg : g q = false) (hsame : ∀ p, p ≠ q → g p = f p) :
    (List.range n).countP g + 1 = (List.range n).countP f := by
  induction n with
  | zero => omega
  | succ n ih =>
    rw [List.range_succ, List.countP_append, List.countP_append, List.countP_singleton,
      List.countP_singleton]
    by_cases hqn : q = n
    · have e : (List.range n).countP g = (List.range n).countP f := by
        apply List.countP_congr
        intro p hp
        have hpq : p ≠ q := by have := List.mem_range.mp hp; omega
        rw [hsame p hpq]
      have hf' : f n = true := hqn ▸ hf
      have hg' : g n = false := hqn ▸ hg
      rw [e, hf', hg']; simp
    · have h1 := ih (by omega)
      have e : g n = f n := hsame n (fun e => hqn e.symm)
      rw [e]; omega

/-- what a heard voice was checked for: it is sent in the voter's own right, by a holder,
    against another holder -/
theorem gm_voice_heard {person : Nat → Bool} {c : Cfg} {s : St} {a : Act} {t : Nat}
    (hj : judge person c s a = true) (hk : a.kind = .voice t) :
    a.under = none ∧ a.who ≠ t ∧ s.holder a.who = true ∧ s.holder t = true := by
  unfold judge at hj
  rw [hk] at hj
  have hauth : authOk s a = true := by
    revert hj
    cases authOk s a <;> simp
  have hok : okK person s a (.voice t) = true := by
    revert hj
    cases okK person s a (.voice t) <;> simp
  have hok' : (a.under.isNone && !(a.who == t) && s.holder t) = true := hok
  have hnone : a.under = none := by
    cases hu : a.under with
    | none => rfl
    | some u => rw [hu] at hok'; simp at hok'
  have hne : a.who ≠ t := by
    intro e
    rw [e] at hok'
    simp at hok'
  have ht : s.holder t = true := by
    revert hok'
    cases s.holder t <;> simp
  have hw : s.holder a.who = true := by
    unfold authOk at hauth
    rw [hnone] at hauth
    exact hauth
  exact ⟨hnone, hne, hw, ht⟩

theorem gm_castVoice_holder (c : Cfg) (s : St) (p t q : Nat) :
    (castVoice c s p t).holder q = true → s.holder q = true := by
  unfold castVoice; split
  · intro h
    have h' : (!(q == t) && s.holder q) = true := h
    revert h'; cases (q == t) <;> simp
  · exact id

theorem gm_effect_holder (c : Cfg) (s : St) (who : Nat) (k : Kind) (q : Nat) :
    (effect c s who k).holder q = true → s.holder q = true := by
  cases k with
  | voice t => exact gm_castVoice_holder c s who t q
  | root sc => exact id
  | lend to sc => exact id
  | stop t => exact id
  | say l => exact id
  | bringUp m => exact id

section game
variable (person : Nat → Bool) (c : Cfg) (honest : Nat → Bool) (x : Nat)

/-- an adversary move: ANY act of the model by a party outside the group, of any kind, with
    any id, any cites, any claimed point, heard or refused -/
def AdvMove (s s' : St) : Prop := ∃ a : Act, honest a.who = false ∧ s' = adv person c s a

/-- a move of the group: one of its members sends a voice to end the holding of `x` -/
def HonMove (s s' : St) : Prop :=
  ∃ a : Act, honest a.who = true ∧ a.kind = .voice x ∧ s' = adv person c s a

def Gone (s : St) : Prop := s.holder x = false

/-- how many voices are still missing -/
def rho (s : St) : Nat := if s.holder x then c.k - tally c s x else 0

/-- the region the group must be in -/
structure Inv (s : St) : Prop where
  hold : ∀ p, honest p = true → s.holder p = true          -- its members hold
  aim : ∀ p t, honest p = true → s.voted p t = true → t = x -- they have voiced nothing else
  few : (List.range c.n).countP (fun p => s.holder p && !honest p) < c.k   -- the others are fewer than the number
  pending : s.holder x = true → tally c s x < c.k
  room : ∃ N, ∀ y, N ≤ y → s.taken y = false               -- finitely many ids are taken

theorem gm_tally_frame {s s' : St} (hh : s'.holder = s.holder) (hv : s'.voted = s.voted) (t : Nat) :
    tally c s' t = tally c s t := by
  simp [tally, hh, hv]

theorem gm_inv_frame {s s' : St} (hh : s'.holder = s.holder) (hv : s'.voted = s.voted)
    (hr : ∃ N, ∀ y, N ≤ y → s'.taken y = false) (h : Inv c honest x s) : Inv c honest x s' :=
  ⟨by rw [hh]; exact h.hold, by rw [hv]; exact h.aim, by rw [hh]; exact h.few,
   by rw [hh, gm_tally_frame c hh hv]; exact h.pending, hr⟩

theorem gm_rho_frame {s s' : St} (hh : s'.holder = s.holder) (hv : s'.voted = s.voted) :
    rho c x s' = rho c x s := by
  simp [rho, hh, gm_tally_frame c hh hv]

theorem gm_inv_note {s : St} (a : Act) (h : Inv c honest x s) : Inv c honest x (note s a) := by
  obtain ⟨N, hN⟩ := h.room
  refine ⟨h.hold, h.aim, h.few, h.pending, ⟨max N (a.id + 1), ?_⟩⟩
  intro y hy
  have m1 := Nat.le_max_left N (a.id + 1)
  have m2 := Nat.le_max_right N (a.id + 1)
  show ((y == a.id) || s.taken y) = false
  have h1 : y ≠ a.id := by omega
  have h2 : s.taken y = false := hN y (by omega)
  simp [h1, h2]

theorem gm_inv_push {s : St} (a : Act) (h : Inv c honest x s) : Inv c honest x (push s a) :=
  gm_inv_frame c honest x (s := s) rfl rfl h.room h

theorem gm_aim_addVoice {s : St} (h : ∀ q t', honest q = true → s.voted q t' = true → t' = x)
    (p t : Nat) (hpt : honest p = false ∨ t = x) :
    ∀ q t', honest q = true → (addVoice s p t).voted q t' = true → t' = x := by
  intro q t' hq hv
  have hv' : ((q == p && t' == t) || s.voted q t') = true := hv
  cases h1 : s.voted q t' with
  | true => exact h q t' hq h1
  | false =>
    rw [h1] at hv'
    have h2 : q = p ∧ t' = t := by simpa using hv'
    rcases hpt with hp | ht
    · rw [h2.1, hp] at hq; cases hq
    · rw [h2.2, ht]

theorem gm_tally_addVoice_le (s : St) (p t u : Nat) : tally c s u ≤ tally c (addVoice s p t) u := by
  apply List.countP_mono_left
  intro q _ hq
  have hq' : (s.holder q && s.voted q u) = true := hq
  show (s.holder q && ((q == p && u == t) || s.voted q u)) = true
  revert hq'; cases s.holder q <;> cases s.voted q u <;> simp

/-- a voice for ending `x`, by anyone: the region is kept and nothing more is missing -/
theorem gm_voice_on_x (hx : honest x = false) {s : St} (h : Inv c honest x s) (p : Nat) :
    Inv c honest x (castVoice c s p x) ∧ rho c x (castVoice c s p x) ≤ rho c x s := by
  have haim := gm_aim_addVoice honest x h.aim p x (Or.inr rfl)
  have hmono := gm_tally_addVoice_le c s p x x
  unfold castVoice
  by_cases hpass : c.k ≤ tally c (addVoice s p x) x
  · rw [ite_eq_left hpass]
    refine ⟨⟨?_, haim, ?_, ?_, h.room⟩, ?_⟩
    · intro q hq
      show (!(q == x) && s.holder q) = true
      have hne : q ≠ x := by intro e; rw [e, hx] at hq; cases hq
      simp [hne, h.hold q hq]
    · refine Nat.lt_of_le_of_lt (List.countP_mono_left ?_) h.few
      intro q _ hq
      have hq' : ((!(q == x) && s.holder q) && !honest q) = true := hq
      show (s.holder q && !honest q) = true
      revert hq'; cases (q == x) <;> cases s.holder q <;> cases honest q <;> simp
    · intro hh
      have hh' : (!(x == x) && s.holder x) = true := hh
      simp at hh'
    · have e : rho c x (dropHolder (addVoice s p x) x) = 0 := by simp [rho, dropHolder]
      omega
  · rw [ite_eq_right hpass]
    refine ⟨⟨h.hold, haim, h.few, fun _ => Nat.lt_of_not_le hpass, h.room⟩, ?_⟩
    show (if s.holder x = true then c.k - tally c (addVoice s p x) x else 0)
        ≤ (if s.holder x = true then c.k - tally c s x else 0)
    split <;> omega

/-- a voice for ending anyone else, by a party outside the group: it cannot pass -/
theorem gm_voice_off_x {s : St} (h : Inv c honest x s) (p t : Nat) (hp : honest p = false)
    (ht : t ≠ x) :
    castVoice c s p t = addVoice s p t ∧ Inv c honest x (addVoice s p t) ∧
      rho c x (addVoice s p t) = rho c x s := by
  have hlt : tally c (addVoice s p t) t < c.k := by
    refine Nat.lt_of_le_of_lt (List.countP_mono_left ?_) h.few
    intro q _ hq
    have hq' : (s.holder q && ((q == p && t == t) || s.voted q t)) = true := hq
    show (s.holder q && !honest q) = true
    cases hh : honest q with
    | true =>
      have hqp : (q == p) = false := by
        cases hqp : (q == p) with
        | false => rfl
        | true =>
          have e : q = p := by simpa using hqp
          rw [e, hp] at hh; cases hh
      have hv : s.voted q t = false := by
        cases hv : s.voted q t with
        | false => rfl
        | true => exact absurd (h.aim q t hh hv) ht
      rw [hqp, hv] at hq'; simp at hq'
    | false =>
      have hq1 : s.holder q = true := by
        cases hq1 : s.holder q with
        | true => rfl
        | false => rw [hq1] at hq'; simp at hq'
      simp [hq1]
  have heq : tally c (addVoice s p t) x = tally c s x := by
    apply List.countP_congr
    intro q _
    show (s.holder q && ((q == p && x == t) || s.voted q x)) = true ↔ (s.holder q && s.voted q x) = true
    have hne : (x == t) = false := by
      have : x ≠ t := fun e => ht e.symm
      simp [this]
    rw [hne]; simp
  refine ⟨?_, ⟨h.hold, gm_aim_addVoice honest x h.aim p t (Or.inl hp), h.few, ?_, h.room⟩, ?_⟩
  · unfold castVoice; rw [ite_eq_right (Nat.not_le.mpr hlt)]
  · intro hh; rw [heq]; exact h.pending hh
  · unfold rho; rw [heq]; rfl

/-- what a heard act of a party outside the group does to the state, whatever its kind:
    the region is kept and nothing more is missing -/
theorem gm_effect_keeps (hx : honest x = false) {s : St} (h : Inv c honest x s) (who : Nat)
    (hd : honest who = false) (k : Kind) :
    Inv c honest x (effect c s who k) ∧ rho c x (effect c s who k) ≤ rho c x s := by
  cases k with
  | voice t =>
    show Inv c honest x (castVoice c s who t) ∧ rho c x (castVoice c s who t) ≤ rho c x s
    by_cases htx : t = x
    · rw [htx]; exact gm_voice_on_x c honest x hx h who
    · obtain ⟨e, hi, hr⟩ := gm_voice_off_x c honest x h who t hd htx
      rw [e]; exact ⟨hi, Nat.le_of_eq hr⟩
  | root sc => exact ⟨h, Nat.le_refl _⟩
  | lend to sc => exact ⟨h, Nat.le_refl _⟩
  | stop t =>
    exact ⟨gm_inv_frame c honest x (s := s) rfl rfl h.room h,
      Nat.le_of_eq (gm_rho_frame c x (s := s) rfl rfl)⟩
  | say l => exact ⟨h, Nat.le_refl _⟩
  | bringUp m =>
    exact ⟨gm_inv_frame c honest x (s := s) rfl rfl h.room h,
      Nat.le_of_eq (gm_rho_frame c x (s := s) rfl rfl)⟩

/-- whatever a party outside the group sends, the region is kept and nothing more is missing -/
theorem gm_adv_keeps (hx : honest x = false) {s s' : St} (h : Inv c honest x s)
    (hm : AdvMove person c honest s s') : Inv c honest x s' ∧ rho c x s' ≤ rho c x s := by
  obtain ⟨a, hd, rfl⟩ := hm
  have key : Inv c honest x (cond (judge person c s a) (apply c s a) s) ∧
      rho c x (cond (judge person c s a) (apply c s a) s) ≤ rho c x s := by
    cases judge person c s a with
    | false => exact ⟨h, Nat.le_refl _⟩
    | true =>
      show Inv c honest x (push (effect c s a.who a.kind) a) ∧
        rho c x (push (effect c s a.who a.kind) a) ≤ rho c x s
      obtain ⟨hi, hr⟩ := gm_effect_keeps c honest x hx h a.who hd a.kind
      exact ⟨gm_inv_push c honest x a hi, hr⟩
  exact ⟨gm_inv_note c honest x a key.1, key.2⟩

theorem gm_star_keeps (hx : honest x = false) {s s' : St}
    (hs : Star (AdvMove person c honest) s s') :
    Inv c honest x s → Inv c honest x s' ∧ rho c x s' ≤ rho c x s := by
  induction hs with
  | refl => intro h; exact ⟨h, Nat.le_refl _⟩
  | tail _ hr ih =>
    intro h
    obtain ⟨h1, h2⟩ := ih h
    obtain ⟨h3, h4⟩ := gm_adv_keeps person c honest x hx h1 hr
    exact ⟨h3, Nat.le_trans h4 h2⟩

/-- while a voice is still missing, some member of the group can give one, and it is heard:
    she sends it in her own right (`under = none`), with a free id and no cites -/
theorem hon_step (hx : honest x = false) (hk : c.k ≤ (List.range c.n).countP honest)
    (hfree : ∀ m p, honest p = true → c.barred m p = false)
    {s : St} (h : Inv c honest x s) (hr : rho c x s ≠ 0) :
    ∃ s', HonMove person c honest x s s' ∧ Inv c honest x s' ∧ rho c x s' < rho c x s := by
  have hxh : s.holder x = true := by
    cases hh : s.holder x with
    | true => rfl
    | false => exact absurd (by simp [rho, hh]) hr
  have hlt : tally c s x < c.k := h.pending hxh
  obtain ⟨p, hpm, hph, hpf⟩ := exists_of_countP_lt (l := List.range c.n)
    (f := fun p => s.holder p && s.voted p x) (g := honest) (Nat.lt_of_lt_of_le hlt hk)
  have hp : s.holder p = true := h.hold p hph
  have hpf' : (s.holder p && s.voted p x) = false := hpf
  have hnv : s.voted p x = false := by rw [hp] at hpf'; simpa using hpf'
  have hpx : p ≠ x := by intro e; rw [e, hx] at hph; cases hph
  obtain ⟨N, hN⟩ := h.room
  have hj : judge person c s ⟨N, p, none, 0, [], .voice x⟩ = true := by
    simp [judge, authOk, lineageOk, okK, hN N (Nat.le_refl _), hfree s.pt p hph, hp, hxh, hpx]
  have e : adv person c s ⟨N, p, none, 0, [], .voice x⟩
      = note (push (castVoice c s p x) ⟨N, p, none, 0, [], .voice x⟩)
          ⟨N, p, none, 0, [], .voice x⟩ := by
    unfold adv; rw [hj]; rfl
  have hstep := gm_voice_on_x c honest x hx h p
  have hstrict : rho c x (castVoice c s p x) < rho c x s := by
    have hgt : tally c s x < tally c (addVoice s p x) x := by
      apply countP_lt_of (p := p)
      · intro q hq
        have hq' : (s.holder q && s.voted q x) = true := hq
        show (s.holder q && ((q == p && x == x) || s.voted q x)) = true
        revert hq'; cases s.holder q <;> cases s.voted q x <;> simp
      · exact hpm
      · exact hpf'
      · show (s.holder p && ((p == p && x == x) || s.voted p x)) = true
        simp [hp]
    have hrs : rho c x s = c.k - tally c s x := by simp [rho, hxh]
    unfold castVoice
    by_cases hpass : c.k ≤ tally c (addVoice s p x) x
    · rw [ite_eq_left hpass]
      have e0 : rho c x (dropHolder (addVoice s p x) x) = 0 := by simp [rho, dropHolder]
      omega
    · rw [ite_eq_right hpass]
      have e1 : rho c x (addVoice s p x) = c.k - tally c (addVoice s p x) x := by
        show (if s.holder x = true then c.k - tally c (addVoice s p x) x else 0) = _
        rw [ite_eq_left hxh]
      omega
  exact ⟨adv person c s ⟨N, p, none, 0, [], .voice x⟩,
    ⟨⟨N, p, none, 0, [], .voice x⟩, hph, rfl, rfl⟩,
    by rw [e]; exact gm_inv_note c honest x _ (gm_inv_push c honest x _ hstep.1),
    by rw [e]; exact hstrict⟩

/-- ENOUGH CAN END (S44, B1's "from three on"), as a game, for any number of holders `n` and
    any number `k`: a group that reaches the number, facing others who are fewer than the
    number, ends the holding of `x` within `k` voices of its own, WHATEVER the others send in
    between (voices, roots, lends, stops, statements, bring-ups, refused acts, taken ids), in
    any order and any amount. -/
theorem enough_can_end (hx : honest x = false) (hk : c.k ≤ (List.range c.n).countP honest)
    (hfree : ∀ m p, honest p = true → c.barred m p = false) (s : St) (h : Inv c honest x s) :
    Wins (AdvMove person c honest) (HonMove person c honest x) (Gone x) c.k s :=
  rank_wins (AdvMove person c honest) (HonMove person c honest x) (Inv c honest x) (Gone x)
    (rho c x)
    (fun _ _ hw ha => gm_adv_keeps person c honest x hx hw ha)
    (fun _ hw h0 => hon_step person c honest x hx hk hfree hw h0)
    (fun s hw h0 => by
      show s.holder x = false
      cases hh : s.holder x with
      | false => rfl
      | true =>
        have h1 := hw.pending hh
        have h2 : rho c x s = c.k - tally c s x := by simp [rho, hh]
        omega)
    c.k s h (by unfold rho; split <;> omega)

/-- FEWER CANNOT (S73, and B1's "with two, neither"): however many acts the others send,
    of whatever kind, no member of the group stops holding. -/
theorem fewer_cannot_end (hx : honest x = false) {s s' : St} (h : Inv c honest x s)
    (hs : Star (AdvMove person c honest) s s') : ∀ p, honest p = true → s'.holder p = true :=
  (gm_star_keeps person c honest x hx hs h).1.hold

end game

/-- in this model nobody is let in again: one who stopped holding stays out -/
theorem adv_holder (person : Nat → Bool) (c : Cfg) (s : St) (a : Act) (q : Nat) :
    (adv person c s a).holder q = true → s.holder q = true := by
  unfold adv
  cases judge person c s a with
  | false => exact id
  | true =>
    show (effect c s a.who a.kind).holder q = true → s.holder q = true
    exact gm_effect_holder c s a.who a.kind q

/-- S50, S69: no act leaves the layer with nobody: a voice is heard only from a holder other than
    the one it would end, and she still holds afterwards -/
theorem never_left_with_nobody (person : Nat → Bool) (c : Cfg) (s : St) (a : Act) :
    (∃ p, s.holder p = true) → ∃ p, (adv person c s a).holder p = true := by
  rintro ⟨p, hp⟩
  cases hj : judge person c s a with
  | false => exact ⟨p, by rw [refused_changes_nothing person c s a hj]; exact hp⟩
  | true =>
    rw [heard_step person c s a hj]
    show ∃ p, (effect c s a.who a.kind).holder p = true
    cases hk : a.kind with
    | voice t =>
      obtain ⟨_, hne, hw, _⟩ := gm_voice_heard hj hk
      refine ⟨a.who, ?_⟩
      show (castVoice c s a.who t).holder a.who = true
      unfold castVoice; split
      · show (!(a.who == t) && s.holder a.who) = true
        simp [hne, hw]
      · exact hw
    | root sc => exact ⟨p, hp⟩
    | lend to sc => exact ⟨p, hp⟩
    | stop t => exact ⟨p, hp⟩
    | say l => exact ⟨p, hp⟩
    | bringUp m => exact ⟨p, hp⟩

/-- the same over every history, under any sequence of editions of the rules -/
theorem never_left_with_nobody_ever (person : Nat → Bool) (R : Nat → Cfg) :
    ∀ (as : List (Nat × Act)) (s : St),
      (∃ p, s.holder p = true) → ∃ p, (stateAt person R s as).holder p = true
  | [], _, h => h
  | x :: as, s, h => by
    show ∃ p, (stateAt person R (adv person (R x.1) s x.2) as).holder p = true
    exact never_left_with_nobody_ever person R as _
      (never_left_with_nobody person (R x.1) s x.2 h)

/-! ### No stale tally -/

/-- SNAP-BACK. When a holder `q` stops holding, every count she had voiced in drops by one:
    what was still missing there is missing again. Nothing has to be updated for this:
    the count is read off who holds now. -/
theorem snap_back (c : Cfg) (s : St) (q t : Nat) (hq : q < c.n) (hh : s.holder q = true)
    (hv : s.voted q t = true) : tally c (dropHolder s q) t + 1 = tally c s t := by
  show (List.range c.n).countP (fun p => (!(p == q) && s.holder p) && s.voted p t) + 1
      = (List.range c.n).countP (fun p => s.holder p && s.voted p t)
  have h3 : ∀ p, p ≠ q →
      ((!(p == q) && s.holder p) && s.voted p t) = (s.holder p && s.voted p t) := by
    intro p hp
    have e : (p == q) = false := by simp [hp]
    simp [e]
  exact countP_drop_one c.n (fun p => s.holder p && s.voted p t)
    (fun p => (!(p == q) && s.holder p) && s.voted p t) q hq (by simp [hh, hv]) (by simp) h3

/-- the same, said of the gate's own step: the voice that ends `q` reopens what `q` had voiced -/
theorem ending_a_holder_reopens_what_she_voiced (c : Cfg) (s : St) (p q t : Nat) (hq : q < c.n)
    (hpass : c.k ≤ tally c (addVoice s p q) q) (hh : s.holder q = true) (hv : s.voted q t = true) :
    tally c (castVoice c s p q) t + 1 = tally c (addVoice s p q) t := by
  unfold castVoice; rw [ite_eq_left hpass]
  exact snap_back c (addVoice s p q) q t hq hh
    (by show ((q == p && t == q) || s.voted q t) = true; simp [hv])

/-- the count a stored table of voices would give -/
def storedTally (c : Cfg) (s : St) (t : Nat) : Nat := (List.range c.n).countP (fun p => s.voted p t)

/-! ### Small histories on the gate -/

/-- every id is a person's -/
def pAll : Nat → Bool := fun _ => true

/-- three holders, the number is two, the base bars nobody -/
def c3 : Cfg := ⟨3, 2, fun _ _ => false, fun _ => 0⟩
def s3 : St := fresh (fun p => decide (p < 3))

theorem s3_inv : Inv c3 (fun p => p == 0 || p == 1) 2 s3 := by
  refine ⟨?_, ?_, ?_, ?_, ⟨0, fun _ _ => rfl⟩⟩
  · intro p hp
    have hp' : p = 0 ∨ p = 1 := by simpa using hp
    show decide (p < 3) = true
    simp; omega
  · intro p t _ h
    have h' : false = true := h
    cases h'
  · decide
  · intro _; decide

/-- Three holders, the number two: holders 0 and 1 end holder 2, whatever 2 does. -/
theorem three_holders_two_end_the_third :
    Wins (AdvMove pAll c3 (fun p => p == 0 || p == 1))
      (HonMove pAll c3 (fun p => p == 0 || p == 1) 2) (Gone 2) 2 s3 :=
  enough_can_end pAll c3 (fun p => p == 0 || p == 1) 2 (by decide) (by decide)
    (fun _ _ _ => rfl) s3 s3_inv

def c5 : Cfg := ⟨5, 2, fun _ _ => false, fun _ => 0⟩
def s5 : St := fresh (fun p => decide (p < 5))

/-- the six voices of holders 3 and 4 -/
def takeover : List (Nat × Act) :=
  [(0, ⟨0, 3, none, 0, [], .voice 0⟩), (0, ⟨1, 4, none, 0, [], .voice 0⟩),
   (0, ⟨2, 3, none, 0, [], .voice 1⟩), (0, ⟨3, 4, none, 0, [], .voice 1⟩),
   (0, ⟨4, 3, none, 0, [], .voice 2⟩), (0, ⟨5, 4, none, 0, [], .voice 2⟩)]

/-- The condition "the others are fewer than the number" is needed. Five holders, the number
    two: holders 3 and 4 end 0, then 1, then 2. -/
theorem two_of_five_take_the_layer :
    (stateAt pAll (fun _ => c5) s5 takeover).holder 0 = false ∧
    (stateAt pAll (fun _ => c5) s5 takeover).holder 1 = false ∧
    (stateAt pAll (fun _ => c5) s5 takeover).holder 2 = false := by
  decide

/-- holder 2 voices to end 0; then 0 and 1 end 2; then 1 alone voices to end 0 -/
def deadVoice : List (Nat × Act) :=
  [(0, ⟨0, 2, none, 0, [], .voice 0⟩), (0, ⟨1, 0, none, 0, [], .voice 2⟩),
   (0, ⟨2, 1, none, 0, [], .voice 2⟩), (0, ⟨3, 1, none, 0, [], .voice 0⟩)]

/-- A dead voice is not counted. Holder 2 voices to end 0, then 0 and 1 end 2, then 1 alone
    voices to end 0. The stored voices against 0 number two, which is the number. The reading
    counts one, and holder 0 stays. A gate that counted the stored table would have let one
    holder alone end another. -/
theorem a_dead_voice_is_not_counted :
    (stateAt pAll (fun _ => c3) s3 deadVoice).holder 2 = false ∧
    (stateAt pAll (fun _ => c3) s3 deadVoice).holder 0 = true ∧
    tally c3 (stateAt pAll (fun _ => c3) s3 deadVoice) 0 = 1 ∧
    storedTally c3 (stateAt pAll (fun _ => c3) s3 deadVoice) 0 = 2 := by
  decide

#print axioms rank_wins
#print axioms enough_can_end
#print axioms fewer_cannot_end
#print axioms adv_holder
#print axioms never_left_with_nobody
#print axioms never_left_with_nobody_ever
#print axioms snap_back
#print axioms ending_a_holder_reopens_what_she_voiced
#print axioms three_holders_two_end_the_third
#print axioms two_of_five_take_the_layer
#print axioms a_dead_voice_is_not_counted

/-! ## 6. Sight: the guarded square on the record's own rows, and the live diff -/

/-! ### The square for the whole view language: join and guarded "not" together
    (copied from Check.lean, part C) -/
section square
variable {T K : Type}

inductive Q (T : Type) where
  | rel (n : Nat)
  | union (a b : Q T)
  | select (p : T → Bool) (a : Q T)
  | map (f : T → T) (a : Q T)
  | join (f : T → T → Option T) (a b : Q T)
  | minus (same : T → T → Bool) (a b : Q T)     -- rows of `a` with no partner in `b`

def joinRow [Mul K] (f : T → T → Option T) (t1 : T) (k1 : K) : List (T × K) → List (T × K)
  | [] => []
  | (t2, k2) :: bs =>
    match f t1 t2 with
    | some t => (t, k1 * k2) :: joinRow f t1 k1 bs
    | none => joinRow f t1 k1 bs

def joinWith [Mul K] (f : T → T → Option T) : List (T × K) → List (T × K) → List (T × K)
  | [], _ => []
  | (t1, k1) :: as, bs => joinRow f t1 k1 bs ++ joinWith f as bs

/-- rows of `A` that have no partner in `B`; each keeps its own mark -/
def without (same : T → T → Bool) (A B : List (T × K)) : List (T × K) :=
  A.filter (fun ra => !(B.any (fun rb => same ra.1 rb.1)))

def eval [Mul K] (db : Nat → List (T × K)) : Q T → List (T × K)
  | .rel n => db n
  | .union a b => eval db a ++ eval db b
  | .select p a => (eval db a).filter (fun r => p r.1)
  | .map f a => (eval db a).map (fun r => (f r.1, r.2))
  | .join f a b => joinWith f (eval db a) (eval db b)
  | .minus same a b => without same (eval db a) (eval db b)

def keep (vis : K → Bool) (l : List (T × K)) : List (T × K) := l.filter (fun r => vis r.2)

/-- The guard. Wherever a view says "not": whoever may see a row that is kept
    may see everything on the side it was checked against. -/
def Guarded [Mul K] (vis : K → Bool) (db : Nat → List (T × K)) : Q T → Prop
  | .rel _ => True
  | .union a b => Guarded vis db a ∧ Guarded vis db b
  | .select _ a => Guarded vis db a
  | .map _ a => Guarded vis db a
  | .join _ a b => Guarded vis db a ∧ Guarded vis db b
  | .minus _ a b => Guarded vis db a ∧ Guarded vis db b ∧
      (∀ ra, ra ∈ eval db a → ∀ rb, rb ∈ eval db b → vis ra.2 = true → vis rb.2 = true)

@[simp] theorem keep_nil (vis : K → Bool) : keep vis ([] : List (T × K)) = [] := rfl

@[simp] theorem keep_cons (vis : K → Bool) (t : T) (k : K) (l : List (T × K)) :
    keep vis ((t, k) :: l) = if vis k then (t, k) :: keep vis l else keep vis l := by
  simp [keep, List.filter_cons]

theorem keep_append (vis : K → Bool) (a b : List (T × K)) :
    keep vis (a ++ b) = keep vis a ++ keep vis b := by
  simp [keep, List.filter_append]

theorem keep_select (vis : K → Bool) (p : T → Bool) : ∀ l : List (T × K),
    keep vis (l.filter (fun r => p r.1)) = (keep vis l).filter (fun r => p r.1)
  | [] => rfl
  | (t, k) :: l => by
    have ih := keep_select vis p l
    cases hp : p t <;> cases h : vis k <;> simp [hp, h, ih]

theorem keep_map (vis : K → Bool) (g : T → T) : ∀ l : List (T × K),
    keep vis (l.map (fun r => (g r.1, r.2))) = (keep vis l).map (fun r => (g r.1, r.2))
  | [] => rfl
  | (t, k) :: l => by
    have ih := keep_map vis g l
    cases h : vis k <;> simp [h, ih]

theorem keep_joinRow_true [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (f : T → T → Option T) (t1 : T) (k1 : K) (h1 : vis k1 = true) :
    ∀ bs : List (T × K), keep vis (joinRow f t1 k1 bs) = joinRow f t1 k1 (keep vis bs)
  | [] => by simp [joinRow]
  | (t2, k2) :: bs => by
    have ih := keep_joinRow_true vis hv f t1 k1 h1 bs
    cases hf : f t1 t2 <;> cases h2 : vis k2 <;> simp [joinRow, hf, h2, h1, hv, ih]

theorem keep_joinRow_false [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (f : T → T → Option T) (t1 : T) (k1 : K) (h1 : vis k1 = false) :
    ∀ bs : List (T × K), keep vis (joinRow f t1 k1 bs) = []
  | [] => by simp [joinRow]
  | (t2, k2) :: bs => by
    have ih := keep_joinRow_false vis hv f t1 k1 h1 bs
    cases hf : f t1 t2 <;> simp [joinRow, hf, h1, hv, ih]

theorem keep_joinWith [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (f : T → T → Option T) :
    ∀ (as bs : List (T × K)),
      keep vis (joinWith f as bs) = joinWith f (keep vis as) (keep vis bs)
  | [], bs => by simp [joinWith]
  | (t1, k1) :: as, bs => by
    have ih := keep_joinWith vis hv f as bs
    cases h1 : vis k1
    · simp [joinWith, keep_append, keep_joinRow_false vis hv f t1 k1 h1, h1, ih]
    · simp [joinWith, keep_append, keep_joinRow_true vis hv f t1 k1 h1, h1, ih]

theorem keep_all (vis : K → Bool) : ∀ B : List (T × K),
    (∀ rb, rb ∈ B → vis rb.2 = true) → keep vis B = B
  | [], _ => rfl
  | (t, k) :: B, h => by
    have hk : vis k = true := h (t, k) List.mem_cons_self
    have ih := keep_all vis B (fun rb hrb => h rb (List.mem_cons_of_mem _ hrb))
    simp [hk, ih]

theorem without_cons (same : T → T → Bool) (t : T) (k : K) (A B : List (T × K)) :
    without same ((t, k) :: A) B =
      if B.any (fun rb => same t rb.1) then without same A B else (t, k) :: without same A B := by
  cases h : B.any (fun rb => same t rb.1) <;> simp [without, h]

theorem keep_without (vis : K → Bool) (same : T → T → Bool) (B : List (T × K)) :
    ∀ A : List (T × K),
      (∀ ra, ra ∈ A → ∀ rb, rb ∈ B → vis ra.2 = true → vis rb.2 = true) →
      keep vis (without same A B) = without same (keep vis A) (keep vis B)
  | [], _ => rfl
  | (t, k) :: A, hg => by
    have ih := keep_without vis same B A (fun ra hra => hg ra (List.mem_cons_of_mem _ hra))
    cases hk : vis k
    · -- the row is not seen: it is dropped on both sides
      cases hm : B.any (fun rb => same t rb.1) <;> simp [without_cons, hk, hm, ih]
    · -- the row is seen: then all of `B` is seen, so the check comes out the same
      have hB : keep vis B = B :=
        keep_all vis B (fun rb hrb => hg (t, k) List.mem_cons_self rb hrb hk)
      rw [hB] at ih ⊢
      cases hm : B.any (fun rb => same t rb.1) <;> simp [without_cons, hk, hm, ih]

/-- THE SQUARE, whole language. Union, select, map, join, and "not" under the guard:
    what a reading lets through of the answer = the answer on what it lets through. -/
theorem square [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (db : Nat → List (T × K)) :
    ∀ q : Q T, Guarded vis db q →
      keep vis (eval db q) = eval (fun n => keep vis (db n)) q
  | .rel _, _ => rfl
  | .union a b, ⟨ha, hb⟩ => by
    simp [eval, keep_append, square vis hv db a ha, square vis hv db b hb]
  | .select p a, ha => by
    simp only [eval]; rw [← square vis hv db a ha]; exact keep_select vis p _
  | .map f a, ha => by
    simp only [eval]; rw [← square vis hv db a ha]; exact keep_map vis f _
  | .join f a b, ⟨ha, hb⟩ => by
    simp only [eval]; rw [← square vis hv db a ha, ← square vis hv db b hb]
    exact keep_joinWith vis hv f _ _
  | .minus same a b, ⟨ha, hb, hg⟩ => by
    simp only [eval]; rw [← square vis hv db a ha, ← square vis hv db b hb]
    exact keep_without vis same _ _ hg

/-- So two records that agree on what a reading lets through, and both keep the guard,
    give that reading the same answer. -/
theorem no_interference [Mul K] (vis : K → Bool) (hv : ∀ a b, vis (a * b) = (vis a && vis b))
    (db db' : Nat → List (T × K)) (h : ∀ n, keep vis (db n) = keep vis (db' n)) (q : Q T)
    (g : Guarded vis db q) (g' : Guarded vis db' q) :
    keep vis (eval db q) = keep vis (eval db' q) := by
  rw [square vis hv db q g, square vis hv db' q g']
  have e : (fun n => keep vis (db n)) = (fun n => keep vis (db' n)) := funext h
  rw [e]
end square

/-- The boundary. With "not" and no guard, the square fails: a hidden row changes what the
    reader is shown. Row 1 is seen; its partner on the other side is hidden. Asked of the whole
    record, row 1 has a partner and is dropped. Asked of what the reader sees, it is kept. -/
theorem not_needs_the_guard :
    keep id (without (fun a b : Nat => a == b) [(1, true)] [(1, false)])
      ≠ without (fun a b : Nat => a == b) (keep id [(1, true)]) (keep id [(1, false)]) := by
  decide

/-! ### The record's own rows, and a reader's sight -/

/-- the three marks of a row, each a field of the record: who may be shown it, the base point
    the line had seen when it was judged, and the standing it was done under -/
structure Mark where
  level : Nat
  seen : Nat
  rests : List Nat

/-- a joined row is as secret as its more secret part, as late as its later part,
    and rests on the standings of both -/
instance : Mul Mark := ⟨fun a b => ⟨max a.level b.level, max a.seen b.seen, a.rests ++ b.rests⟩⟩

/-- one row for each heard act of a record -/
def rows (rec : List Entry) : List (Act × Mark) :=
  (rec.filter (·.ok)).map (fun e => (e.act, ⟨levelOf e.act, e.seen, e.act.under.toList⟩))

/-- reader `p`, as of point `n`, with the standings `v` that stand -/
def sightV (c : Cfg) (v : Nat → Bool) (p n : Nat) (k : Mark) : Bool :=
  decide (k.level ≤ c.clear p) && (decide (k.seen ≤ n) && k.rests.all v)

/-- the same, with the standings that stand in the state `s` -/
def sight (c : Cfg) (s : St) (p n : Nat) : Mark → Bool := sightV c (stands s) p n

/-- a reader sees a joined row exactly when she sees both parts: who, when, and what still stands -/
theorem sightV_mul (c : Cfg) (v : Nat → Bool) (p n : Nat) (a b : Mark) :
    sightV c v p n (a * b) = (sightV c v p n a && sightV c v p n b) := by
  show (decide (max a.level b.level ≤ c.clear p) &&
        (decide (max a.seen b.seen ≤ n) && (a.rests ++ b.rests).all v))
      = ((decide (a.level ≤ c.clear p) && (decide (a.seen ≤ n) && a.rests.all v)) &&
         (decide (b.level ≤ c.clear p) && (decide (b.seen ≤ n) && b.rests.all v)))
  have h1 : decide (max a.level b.level ≤ c.clear p)
      = (decide (a.level ≤ c.clear p) && decide (b.level ≤ c.clear p)) := by
    simp [Nat.max_le]
  have h2 : decide (max a.seen b.seen ≤ n) = (decide (a.seen ≤ n) && decide (b.seen ≤ n)) := by
    simp [Nat.max_le]
  have h3 : (a.rests ++ b.rests).all v = (a.rests.all v && b.rests.all v) := by
    simp [List.all_append]
  rw [h1, h2, h3]
  cases decide (a.level ≤ c.clear p) <;> cases decide (b.level ≤ c.clear p) <;>
    cases decide (a.seen ≤ n) <;> cases decide (b.seen ≤ n) <;>
    cases a.rests.all v <;> cases b.rests.all v <;> rfl

/-- THE SQUARE on the record. For reader `p`, as of point `n`, with the standings `v` that stand,
    and every guarded view: what she is shown of the answer is the answer on her part of the rows. -/
theorem guarded_sight (c : Cfg) (v : Nat → Bool) (p n : Nat) (db : Nat → List (Act × Mark))
    (q : Q Act) (g : Guarded (sightV c v p n) db q) :
    keep (sightV c v p n) (eval db q) = eval (fun m => keep (sightV c v p n) (db m)) q :=
  square (sightV c v p n) (sightV_mul c v p n) db q g

/-- S34: two records that agree on what `p` may see give `p` the same answer, for every guarded
    view. Nothing outside her part of the record (hidden from her, judged after her point, or
    resting on a standing that fell) can change what she is shown. -/
theorem cannot_tell (c : Cfg) (v : Nat → Bool) (p n : Nat) (rec rec' : List Entry)
    (h : keep (sightV c v p n) (rows rec) = keep (sightV c v p n) (rows rec')) (q : Q Act)
    (g : Guarded (sightV c v p n) (fun _ => rows rec) q)
    (g' : Guarded (sightV c v p n) (fun _ => rows rec') q) :
    keep (sightV c v p n) (eval (fun _ => rows rec) q)
      = keep (sightV c v p n) (eval (fun _ => rows rec') q) :=
  no_interference (sightV c v p n) (sightV_mul c v p n) (fun _ => rows rec) (fun _ => rows rec')
    (fun _ => h) q g g'

/-- a row whose standing fell is not shown -/
theorem fallen_is_not_shown (c : Cfg) (s : St) (p n l m u : Nat) (h : stands s u = false) :
    sight c s p n ⟨l, m, [u]⟩ = false := by
  simp [sight, sightV, h]

/-- a row judged after the point asked for is not shown -/
theorem later_is_not_shown (c : Cfg) (v : Nat → Bool) (p n : Nat) (k : Mark) (h : n < k.seen) :
    sightV c v p n k = false := by
  have h1 : decide (k.seen ≤ n) = false := decide_eq_false (Nat.not_le.mpr h)
  simp [sightV, h1]

/-! ### The live diff: the change of a view behind a permission -/

/-- the change of a view `v` behind a permission `c`, from (c, v) to (c', v'): two terms,
    with the NEW permission in front of the change of the view -/
theorem gated_change (c c' v v' : Int) :
    c' * v' - c * v = c' * (v' - v) + (c' - c) * v := by
  rw [Int.mul_sub, Int.sub_mul]; omega

/-- with the new permission in front AND a third term, a grant counts its own tick twice -/
theorem new_in_front_with_third_term_is_wrong :
    ¬ (∀ c c' v v' : Int,
        c' * v' - c * v = c' * (v' - v) + (c' - c) * v + (c' - c) * (v' - v)) := by
  intro h
  exact absurd (h 0 1 0 1) (by decide)

/-- the permission in front of a view: 1 while the standing stands, 0 otherwise -/
def perm (s : St) (u : Nat) : Int := if stands s u then 1 else 0

/-- THE LIVE DIFF on the model. What a live read behind the standing `u` pushes, from the
    state `s` to `s'`: the new permission times the change of the view, plus the change of the
    permission times the OLD view. No third term, and nothing kept in between. -/
theorem live_diff (s s' : St) (u : Nat) (v v' : Int) :
    perm s' u * v' - perm s u * v = perm s' u * (v' - v) + (perm s' u - perm s u) * v :=
  gated_change (perm s u) (perm s' u) v v'

/-- when the standing falls, the push takes back the whole old view -/
theorem live_diff_on_fall (s s' : St) (u : Nat) (v v' : Int)
    (h : stands s u = true) (h' : stands s' u = false) :
    perm s' u * v' - perm s u * v = -v := by
  unfold perm; rw [h, h']; simp

/-- when the standing comes to stand, the push is the whole new view -/
theorem live_diff_on_grant (s s' : St) (u : Nat) (v v' : Int)
    (h : stands s u = false) (h' : stands s' u = true) :
    perm s' u * v' - perm s u * v = v' := by
  unfold perm; rw [h, h']; simp

/-- while it stands, the push is the change of the view -/
theorem live_diff_while_standing (s s' : St) (u : Nat) (v v' : Int)
    (h : stands s u = true) (h' : stands s' u = true) :
    perm s' u * v' - perm s u * v = v' - v := by
  unfold perm; rw [h, h']; simp

/-- while it does not stand, nothing is pushed, whatever the view does -/
theorem live_diff_while_not (s s' : St) (u : Nat) (v v' : Int)
    (h : stands s u = false) (h' : stands s' u = false) :
    perm s' u * v' - perm s u * v = 0 := by
  unfold perm; rw [h, h']; simp

#print axioms square
#print axioms guarded_sight
#print axioms cannot_tell
#print axioms gated_change
#print axioms live_diff_on_fall


/-! ## 7. Where the pieces meet: one history through the gate, standing, the game and sight -/

/-- when a holder is ended, every standing that rests on a root of hers has fallen, in every
    reachable state: no `stop` was sent and nothing was stored (S59 for lends, packet B's B7) -/
theorem an_ended_holder_takes_her_chains_down (person : Nat → Bool) (s : St) (hg : Good person s)
    (x i : Nat) (r : Act) (hr : r ∈ s.acts) (hroot : rests r = some none) (hx : r.who = x)
    (hc : r.id ∈ chain s.acts i) (hgone : s.holder x = false) : stands s i = false :=
  holder_ended_falls person s.holder s.stopped s.acts hg.wg i r hr hroot hc (by rw [hx]; exact hgone)

/-- Three holders, the number two. Holder 2 starts a chain (10) and lends from it to agent 7
    (11). Agent 7 says something under the lend (12). Holders 0 and 1 voice to end holder 2
    (13, 14). Agent 7 tries again (15). -/
def meet : List (Nat × Act) :=
  [(0, ⟨10, 2, none, 0, [], .root 5⟩),
   (0, ⟨11, 2, some 10, 0, [], .lend 7 3⟩),
   (0, ⟨12, 7, some 11, 0, [], .say 0⟩),
   (0, ⟨13, 0, none, 0, [], .voice 2⟩),
   (0, ⟨14, 1, none, 0, [], .voice 2⟩),
   (0, ⟨15, 7, some 11, 0, [], .say 0⟩)]

/-- Example. The second voice ends holder 2, and with her, at once and with nothing stored:
    the lend to agent 7 no longer stands; agent 7's next act is refused; of the five rows of the
    record a reader is now shown three; and the live read behind the lend takes its row back. -/
theorem where_the_pieces_meet :
    oks pAll (fun _ => c3) s3 meet = [true, true, true, true, true, false] ∧
    (stateAt pAll (fun _ => c3) s3 meet).holder 2 = false ∧
    stands (stateAt pAll (fun _ => c3) s3 (meet.take 4)) 11 = true ∧
    stands (stateAt pAll (fun _ => c3) s3 meet) 11 = false ∧
    (rows (gate pAll (fun _ => c3) s3 meet).2).map (fun r => r.2.rests) = [[], [10], [11], [], []] ∧
    (keep (sight c3 (stateAt pAll (fun _ => c3) s3 (meet.take 4)) 0 0)
      (rows (gate pAll (fun _ => c3) s3 meet).2)).length = 5 ∧
    (keep (sight c3 (stateAt pAll (fun _ => c3) s3 meet) 0 0)
      (rows (gate pAll (fun _ => c3) s3 meet).2)).length = 3 ∧
    perm (stateAt pAll (fun _ => c3) s3 meet) 11 * 1
      - perm (stateAt pAll (fun _ => c3) s3 (meet.take 4)) 11 * 1 = -1 := by
  decide

/-- Example. A lend gives no voice, and nobody voices against herself: agent 7's voice under
    the lend is refused, so is her voice in her own right (she does not hold the layer), and so
    is holder 0's voice to end holder 0. -/
theorem a_lend_gives_no_voice :
    oks pAll (fun _ => c3) s3
      [(0, ⟨10, 2, none, 0, [], .root 5⟩), (0, ⟨11, 2, some 10, 0, [], .lend 7 3⟩),
       (0, ⟨12, 7, some 11, 0, [], .voice 0⟩), (0, ⟨13, 7, none, 0, [], .voice 0⟩),
       (0, ⟨14, 0, none, 0, [], .voice 0⟩)] = [true, true, false, false, false] := by
  decide

/-- Example. A cite must name an earlier heard act that is shown no wider than the citing act:
    holder 0 says a thing at level 3 (20); a level-0 statement drawn from it is refused (21);
    a level-3 statement drawn from it is refused for agent 7, who is cleared for 0 only (23),
    and heard for holder 1, who is cleared for 3 (24). -/
theorem a_cite_is_shown_no_wider :
    oks pAll (fun _ => ⟨3, 2, fun _ _ => false, fun p => if p = 7 then 0 else 3⟩) s3
      [(0, ⟨20, 0, none, 0, [], .say 3⟩), (0, ⟨21, 0, none, 0, [20], .say 0⟩),
       (0, ⟨10, 0, none, 0, [], .root 5⟩), (0, ⟨11, 0, some 10, 0, [], .lend 7 3⟩),
       (0, ⟨23, 7, some 11, 0, [20], .say 3⟩), (0, ⟨24, 1, none, 0, [20], .say 3⟩)]
      = [true, false, true, true, false, true] := by
  decide

/-! ## 8. The 59 must-hold statements of `pages/3-statements.md`, held to this ONE model

The rule of the count is that of MATH-ARC.md, section 4.2, now against this file alone:
  full   a theorem of this file states the sentence, for every history of this model
  part   a theorem states part of it; the note names the part that is missing
  built  true by construction: the model has no way to say the contrary
  given  follows from a theorem here with one named assumption that the file does not prove
  none   nothing in this model bears on it
Each row names its theorems with a checked name: the file does not compile if one is missing.
What the row cannot check is that the theorem says the sentence: that is read, not computed. -/

/-- holders only leave: whoever holds after a history held before it -/
theorem holders_only_leave (person : Nat → Bool) (R : Nat → Cfg) :
    ∀ (as : List (Nat × Act)) (s : St) (q : Nat),
      (stateAt person R s as).holder q = true → s.holder q = true
  | [], _, _, h => h
  | (e, a) :: as, s, q, h => by
    have h1 : (stateAt person R (adv person (R e) s a) as).holder q = true := h
    exact adv_holder person (R e) s a q (holders_only_leave person R as _ q h1)

/-- S50. THE LAYER ALWAYS HAS SOMEONE INSIDE WHO CAN MAINTAIN IT. Take a line whose holders are
    persons and which nothing above bars. After every history, under every sequence of editions,
    someone still holds it, she is a person, and with any free id her own standing is heard:
    she can start a chain and lend from it (`holder_can_lend`). No act of this model leaves the
    layer with nobody, and no holder is a name that nobody can act as. -/
theorem someone_inside_can_always_maintain (person : Nat → Bool) (R : Nat → Cfg)
    (as : List (Nat × Act)) (s : St)
    (hsome : ∃ p, s.holder p = true) (hpers : ∀ p, s.holder p = true → person p = true)
    (hfree : ∀ e m p, (R e).barred m p = false) :
    ∃ p, (stateAt person R s as).holder p = true ∧ person p = true ∧
      ∀ e N sc b, (stateAt person R s as).taken N = false →
        judge person (R e) (stateAt person R s as) ⟨N, p, none, b, [], .root sc⟩ = true := by
  obtain ⟨p, hp⟩ := never_left_with_nobody_ever person R as s hsome
  have hp0 : s.holder p = true := holders_only_leave person R as s p hp
  exact ⟨p, hp, hpers p hp0, fun e N sc b hN =>
    holder_root_is_heard person (R e) _ p N sc b hp (hpers p hp0) (hfree e _ p) hN⟩

inductive Held where
  | full | part | built | given | none

def Held.same : Held → Held → Bool
  | .full, .full => true
  | .part, .part => true
  | .built, .built => true
  | .given, .given => true
  | .none, .none => true
  | _, _ => false

structure Row where
  s : String
  held : Held
  thms : List Lean.Name
  note : String

def ledger : List Row := [
  -- A. The paragraph he adopted
  ⟨"S1", .none, [], "one line: no shared ground that everyone has; a root that lends to everyone is a history, not a theorem"⟩,
  ⟨"S2", .none, [], "a fact about what is stored"⟩,
  ⟨"S3", .part, [``only_with_standing, ``no_standing_changes_nothing],
    "only holders, and those they lend down to, are heard; 'a few' is who holds, not a theorem"⟩,
  ⟨"S4", .none, [], "no second layer that rests on this one"⟩,
  -- B. His list of 10 December
  ⟨"S6", .none, [], "a product fact"⟩,
  ⟨"S7", .none, [], "a product fact"⟩,
  ⟨"S8", .full, [``only_with_standing, ``nothing_floats],
    "every heard act is done in a holder's own right or under a standing that stands, and each standing is an act on the line"⟩,
  ⟨"S9", .full, [``no_standing_changes_nothing, ``someone_inside_can_always_maintain, ``an_old_act_keeps_its_answer],
    "= S24 and S50 and S66, each in full"⟩,
  -- C. The wall
  ⟨"S11", .part, [``holder_can_add, ``never_left_with_nobody_ever, ``judge_reads_the_base_at_the_seen_point],
    "= S68 and S69 and S70; S69 and S70 are in part"⟩,
  ⟨"S12", .none, [], "one line: no lanes or tools of her own"⟩,
  ⟨"S13", .none, [], "no sign-in and no layer of one's own"⟩,
  -- D. The road between layers
  ⟨"S14", .none, [], "the road: no ask, reply or passing down in this model"⟩,
  ⟨"S15", .none, [], "the road"⟩,
  ⟨"S16", .none, [], "the road"⟩,
  ⟨"S17", .none, [], "the road"⟩,
  ⟨"S18", .none, [], "the road"⟩,
  ⟨"S19", .none, [], "the road"⟩,
  ⟨"S20", .none, [], "the road"⟩,
  ⟨"S21", .none, [], "the road"⟩,
  ⟨"S22", .none, [], "the road"⟩,
  ⟨"S23", .part, [``every_arrival_is_kept, ``gate_is_reading, ``sealed],
    "'audited', for the acts of this model: every arrival is on the record with its sender, point, edition and verdict, and never changes; asks and replies are not acts here"⟩,
  -- E. His lines of earlier months
  ⟨"S24", .full, [``no_standing_changes_nothing, ``only_with_standing, ``fewer_cannot_end],
    "an act by one who neither holds nor acts under a standing of her own that stands changes nothing"⟩,
  ⟨"S25", .none, [``ratchet], "one line: the ratchet is the per-line half; how a setting reaches every layer is packet B's B3"⟩,
  ⟨"S26", .none, [], "no thing of her own beside the base's"⟩,
  ⟨"S27", .none, [], "no taking over"⟩,
  ⟨"S28", .part, [``holder_can_lend],
    "a holder can always give anyone a standing that stands; letting in a co-holder is not an act of this model"⟩,
  ⟨"S29", .full, [``narrow], ""⟩,
  ⟨"S30", .full, [``rooted], ""⟩,
  ⟨"S31", .full, [``nothing_floats, ``only_with_standing], ""⟩,
  ⟨"S32", .full, [``narrow, ``agent_only_borrows], ""⟩,
  ⟨"S33", .part, [``every_arrival_is_kept, ``refused_changes_nothing],
    "kept: yes, with its verdict; raising it to the place it was for: no act for it"⟩,
  ⟨"S34", .given, [``guarded_sight, ``cannot_tell, ``lineage_no_wider],
    "assumes that everything a party is shown is a guarded view of the record's rows: no verdict bit, stamp, count or timing beside it"⟩,
  ⟨"S35", .none, [], "nothing here says what must be code"⟩,
  ⟨"S36", .none, [], "one line"⟩,
  ⟨"S37", .none, [], "no taking over"⟩,
  ⟨"S39", .none, [], "the model has no `:system` to write under"⟩,
  ⟨"S40", .none, [], "the range of what a layer may choose is not on this model"⟩,
  -- F. A session's text
  ⟨"S43", .given, [``only_with_standing, ``every_arrival_is_kept],
    "assumes that the door says truly who sends; then each entry names her, and a standing is used only by its holder"⟩,
  ⟨"S44", .full, [``enough_can_end], "any n and any k; the default number is not in the model"⟩,
  ⟨"S45", .part, [``narrow], "a standing over less; a 'part' is a number here"⟩,
  ⟨"S46", .none, [], "nothing is tried first"⟩,
  ⟨"S48", .full, [``narrow, ``only_with_standing, ``no_cut_above], ""⟩,
  ⟨"S49", .full, [``entry_names_its_judge], "the entry carries the base point and the edition"⟩,
  ⟨"S50", .full, [``someone_inside_can_always_maintain, ``never_left_with_nobody_ever],
    "the model has no leave, no close and no let-in"⟩,
  ⟨"S51", .part, [``sealed, ``lineage_no_wider],
    "nothing on the record is lost or changed, and a cite names an earlier heard act; ask and reply are not acts here"⟩,
  ⟨"S52", .none, [], "the road"⟩,
  ⟨"S53", .none, [], "the road"⟩,
  ⟨"S54", .part, [``no_standing_changes_nothing],
    "an act without standing changes nothing of the line but its list of ids; the ask itself is not an act here"⟩,
  ⟨"S55", .given, [``guarded_sight],
    "assumes that what a reply points to is a guarded view; then it is read on the reader's own part of the record"⟩,
  ⟨"S56", .none, [], "the road"⟩,
  -- H. His answers to packet A
  ⟨"S68", .full, [``holder_can_add], "in every state a holder the base does not bar gets a statement heard, under the edition in force"⟩,
  ⟨"S69", .part, [``never_left_with_nobody_ever],
    "holding never falls to nobody; that someone inside holds at the start is the setup's, not a theorem"⟩,
  ⟨"S70", .part, [``judge_reads_the_base_at_the_seen_point, ``ratchet, ``brought_up_then_barred],
    "the narrow reading: the verdict reads what the base says at the seen point; the base is given, not added to by acts here"⟩,
  ⟨"S71", .built, [], "no party is named in the code: the verdict never compares a sender to a constant"⟩,
  ⟨"S72", .none, [], "no close"⟩,
  ⟨"S73", .part, [``fewer_cannot_end], "ending only; closing and handing away are not acts of this model"⟩,
  ⟨"S74", .full, [``no_cut_above], "and a voice is heard only in the voter's own right, never under a lend"⟩,
  ⟨"S75", .part, [``stays_at_its_point, ``pt_mono], "the staying half; following by default is a setting"⟩,
  ⟨"S66", .full, [``an_old_act_keeps_its_answer, ``an_old_entry_stays, ``replay_gate], ""⟩
]

def count (h : Held) : Nat := (ledger.filter (fun r => Held.same r.held h)).length

/-- every must-hold statement has one row -/
theorem ledger_has_the_59 : ledger.length = 59 := by decide

/-- THE COUNT, checked: 14 in full, 12 in part, 1 by construction, 3 on one assumption, 29 not at all -/
theorem the_count :
    count .full = 14 ∧ count .part = 12 ∧ count .built = 1 ∧ count .given = 3 ∧ count .none = 29 := by
  decide

def tell (label : String) (h : Held) : String :=
  let l := ledger.filter (fun r => Held.same r.held h)
  s!"  {label} {l.length}  {" ".intercalate (l.map (·.s))}"

#eval IO.println (String.intercalate "\n" [
  "SoftlandCore: ONE model, the 59 must-hold statements of pages/3-statements.md",
  tell "full  (a theorem states it, every history):" .full,
  tell "part  (a theorem states part of it)       :" .part,
  tell "built (true by construction)              :" .built,
  tell "given (one named assumption)              :" .given,
  tell "none  (nothing in this model bears on it) :" .none])

end SoftlandCore
