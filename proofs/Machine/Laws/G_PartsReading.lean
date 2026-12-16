import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct

namespace Machine.Laws

/-! ## G. Parts and reading (laws 34 to 40, 57)

Run 4 (rule 4, K262): every statement is said of reached states
(`Machine/Reached.lean`): of a reached line of the base or of a lane, or of
the next act at one (`nextActAt`, `Machine/NextAct.lean`), unless its comment
names the words of its law that speak of every state. Every statement is said
of `Table.v5`, the table of the fifth pass (`.v5` is not a restriction of
`.v3`, so nothing of `.v3` carries); a part that holds of every table takes
the table as a parameter. Where ids are made (law 54), the act the judge reads
is `Table.v5.idsOf a`: its `k`-th start has the id `itemId a.id k`.

Run 5 (edition 4, frozen at `28c5f962`): said again where the core or the
sixth pass moved them, and only there: `replacesNamesARowOfItsCellAndNeedsSee`
(D6: a right she holds may be one everyone holds), `aStaleWriteIsRefusedByDefault`
and `aWriteThatNamesNoRowIsTaken` (D6: everyone never sends; D5: a row's body
holds no `:based-on`), `theCodeDoesNotCheckBasedOn` (D5, law 39 at the sixth
pass), `aReceiptIsReadByItsSenderAndTheOwners` (D12, law 40: every sender),
`anActHasOnePlace` (law 57's words); new, `aReadGivesBasedOnBack` (law 39). -/

/-- Laws 35, 37. "A part is read whole. Whoever may see it reads all it ever
said"; "the store serves a part only to those who may see it". At a reached
line, a person reads a row exactly when the line has started it and she may
see its part now. Nothing that was ever said in a part she may see is kept
from her, and nothing of a part she may not see is served to her. And "all it
ever said": the next act at a reached line takes no row from her while she
may still see its part, whatever the act and its verdict, a row it replaced
included. "Whoever" is any party, an agent among them: the read is
`Line.seenByParty` (C20), and a person's own read, `Line.seenBy`, serves her
the same rows (stage 3 step 3, break B4: said of persons only it held under any
read of an agent's). Claimed for `Table.v5`. -/
def aPartIsServedWholeToThoseWhoMaySeeIt : Prop :=
  (∀ (b : BaseRecord) (l : Line) (w : Party) (it : Item),
    (ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l) →
    (it ∈ (l.seenByParty w).rows ↔
      (it ∈ l.state.started ∧ it.kind = .row ∧ maySee l.state w it.place = true))) ∧
  (∀ (b : BaseRecord) (l : Line) (p : Nat),
    (ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l) →
    (l.seenBy p).rows = (l.seenByParty (.person p)).rows) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act) (w : Party) (it : Item),
    nextActAt Table.v5 b l a →
    it ∈ (l.seenByParty w).rows →
    maySee (l.step Table.v5 b a).state w it.place = true →
    it ∈ ((l.step Table.v5 b a).seenByParty w).rows)

/-- Law 35. "Readers with the same clearance see the same thing." At a
reached line, two parties who may see the same places read the same rows:
readers are any parties, agents among them (`Line.seenByParty`, C20; break
B4), and two persons read the same rows by their own read `Line.seenBy` too.
Claimed for `Table.v5`. -/
def readersWithTheSameClearanceSeeTheSame : Prop :=
  ∀ (b : BaseRecord) (l : Line) (w w' : Party),
    (ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l) →
    (∀ pl, maySee l.state w pl = maySee l.state w' pl) →
    (l.seenByParty w).rows = (l.seenByParty w').rows ∧
    (∀ p q, w = .person p → w' = .person q → (l.seenBy p).rows = (l.seenBy q).rows)

/-- Law 37. "… at any past point. A read of a past point needs see now." A
past point is a point of the record: the line after the first `k` acts of its
history. A reached lane is the run, under the base's record that the next act
reads, of a history from the empty line (`aLaneRunsUnderItsBaseRecord`), so
the statement is said of such a run that is reached. What the line held then
is a beginning of what it holds now (the lane is the one order, law 34), and
the read of that point, `Line.rowsAt` cut where that point ends, gives the
rows the line held then, each to exactly those who may see its part now. The
core has no read of a past point; `Line.rowsAt` is one. Parts sit in lanes
(law 57), so the base's line is not asked. Claimed for `Table.v5`. -/
def aReadOfAPastPointNeedsSeeNow : Prop :=
  ∀ (b : BaseRecord) (h : List Act) (k p : Nat),
    ReachedLane Table.v5 b (run Table.v5 b {} h) →
    (run Table.v5 b {} (h.take k)).state.started <+: (run Table.v5 b {} h).state.started ∧
    (run Table.v5 b {} h).rowsAt p (run Table.v5 b {} (h.take k)).state.started.length =
      (run Table.v5 b {} (h.take k)).state.started.filter (fun it =>
        it.kind == .row && maySee (run Table.v5 b {} h).state (.person p) it.place)

/-- Law 37. "The store serves a part only to those who may see it, at every
hop of a read through layers." What a read through layers gives depends only
on the layers that the reader may see: two stacks with the same layers seen
and not seen, and the same rows in the layers she may see, give the same read.
It holds whatever stands in for a layer she may not see: the law does not say
whether the read stops there or skips it. Where it skips (`inherit` stands
in), the read is the read of the layers she may see alone, so not even that a
layer she may not see is there is served. Said of every stack (rule 4): "at
every hop of a read" speaks of the read of layers, which reads no state, and
the core's read of layers (`readThrough`) takes no state or table. Claimed
for every stand-in. -/
def aReadThroughLayersServesOnlyWhatSheMaySee : Prop :=
  (∀ (unseen : RowVal) (xs ys : List (Bool × RowVal)),
    xs.map (·.1) = ys.map (·.1) → xs.filter (·.1) = ys.filter (·.1) →
    readThrough unseen xs = readThrough unseen ys) ∧
  (∀ xs : List (Bool × RowVal),
    readThrough .inherit xs = readLayers ((xs.filter (·.1)).map (·.2)))

/-- Law 37. "A verdict never reads through them." The verdict on the next
act at a reached line is the same in a state that holds more rows of other
parts: no row of another part, so no layer below or above, bears on it.
Proviso: the added rows have no id that the act, as the judge reads it with
its made ids (law 54), names, and none that an item of the state comes from;
otherwise the act would name, or a lend would hang on, an added row. Run 3's
provisos (no lend hangs in a cycle, ids distinct) were stand-ins for a reached
state and give way to it (K262). Claimed for `Table.v5`. And the rows a
verdict is given are those of the act's own place; said of every state, act
and table (rule 4): "a verdict never reads through them" speaks of every
verdict, and `viewOf` is what any verdict is given. -/
def aVerdictNeverReadsThroughLayers : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act) (extra : List Item),
    nextActAt Table.v5 b l a →
    (∀ x ∈ extra, x.kind = .row ∧ x.place ≠ a.place ∧ x.id ∉ (Table.v5.idsOf a).named ∧
      ∀ it ∈ l.state.started, it.src ≠ some x.id) →
    judge Table.v5 b { l.state with started := l.state.started ++ extra } a =
      judge Table.v5 b l.state a) ∧
  (∀ (t : Table) (s : State) (a : Act) (agents : List (AgentId × Nat)) (rs : List Item),
    (viewOf t s a agents).rows = some rs →
    rs = s.started.filter (fun it => it.kind == .row && it.place == a.place))

/-- Laws 37, 38. "Layers are put together at read." The laws of
`(M, ▷, inherit)`: `inherit` is the unit on both sides; putting one row over
another is associative; a stack of layers is read as its top over its rest;
and the read shows the topmost row that is not `inherit`. Said of every row
value (rule 4): "put together at read" speaks of the read alone, and these
are laws of the row values, which no state holds a say in. -/
def theLayersOfARead : Prop :=
  (∀ x : RowVal, RowVal.inherit.over x = x ∧ x.over .inherit = x) ∧
  (∀ x y z : RowVal, (x.over y).over z = x.over (y.over z)) ∧
  (∀ xs ys : List RowVal, readLayers (xs ++ ys) = (readLayers xs).over (readLayers ys)) ∧
  (∀ xs : List RowVal,
    readLayers xs = (xs.find? (fun x => x != .inherit)).getD .inherit)

/-- Law 38. "A fact row has three states: value, hide, inherit." A row is one
of the three, and a read tells them apart: over a value below it, a value
shows itself, `hide` shows nothing, and `inherit` shows the value below. "Hide
and inherit are said by a slot of their own, never by a missing value" (Q11
row 1): when the next act at a reached line is taken, each row it starts
carries its state in its row payload, so a row with no value slot is not
taken. The first part is claimed for `Table.v5`; the other two are said of
every row value (they read no state). -/
def aRowHasThreeStates : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, st.kind = .row → ∃ v d, st.payload = .body (.row v d)) ∧
  (∀ v : RowVal, (∃ n, v = .value n) ∨ v = .hide ∨ v = .inherit) ∧
  (∀ n m : Nat,
    (RowVal.over (.value m) (.value n)).shown = some m ∧
    (RowVal.over .hide (.value n)).shown = none ∧
    (RowVal.over .inherit (.value n)).shown = some n)

/-- Law 39. "`:replaces` is optional, names one row of its cell and needs
see." When the next act at a reached line is taken and a row it starts names
a row, that row is a row of its own cell, and the sender may see the part. So
a sender who may not see learns nothing of a cell by naming a row in it: she
is refused whatever it holds. And the see is read from a right the act stands
on (law 59: "a verdict reads her standing from those ids and nowhere else";
K261): one of `a.standsOn` is hers and its right on the part now sees the
part (`seesPart`, C9); see on a right she holds and does not name is not
enough (neon, run 4, break 10: a row standing only on a write-only give, her
see on another give). Run 3 found it false where a draft lane's standing was
let through whole (cause C3 of `R4/cause-map.md`, row 31); the core was
mended, and the words are kept. Run 5 (D6, law 24): a right she holds is
hers or, for a person, one everyone holds (`Item.heldBy`); an owner's give to
everyone of see and write lets any person name a row. Claimed for `Table.v5`.
**(Run 5, after neon, W9)** Neon (checked in Lean, `WeakABEFG.lean`,
`W9_G_EndedSeeReplaces`): the right named for the see was not asked to
stand, so a judge taking a replacing row that names only an ended see, while
she holds another live see she does not name, passed. "Needs see" is a see
she has now: the named right stands. -/
def replacesNamesARowOfItsCellAndNeedsSee : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, st.kind = .row → ∀ x, st.replaces = some x →
      (∃ it, find l.state.started x = some it ∧ it.kind = .row ∧ it.place = a.place ∧
        it.slot = st.slot) ∧
      maySee l.state a.sender.who a.place = true ∧
      (∃ i ∈ a.standsOn, ∃ it q, find l.state.started i = some it ∧
        stands l.state.started l.state.ended i = true ∧
        it.heldBy a.sender.who = true ∧
        rightNow l.state.started it a.place = some q ∧ seesPart q = true)

/-- Law 39. "Whether a write with it is refused as stale is a rule of its
part, as data. The default: it is refused unless the row it names is the
latest of its cell." At a reached line whose part stores no rule of its own on
a stale write, or stores the default itself, a row that the next act starts,
that is taken and that names a row, names the latest row of its cell. And the
part's own rule takes the default's place: where the part stores a rule on a
stale write of its own that is latest, and no rule of the part objects, a
write standing on a right that carries both write and see (law 59: see is read
from the right the act stands on; see on another right she holds is not
enough: K261, neon; and it is see of the part, `seesPart`, C9: see on one
exact act is none, break B3), naming a row of its cell that need not be the latest, is
taken (the second half, spelled out as `aWriteThatNamesNoRowIsTaken` is, with
the id the row is given where ids are made, `itemId a.id 0`, new to the line;
law 54). So the default is a rule of the part and not of the code. Run 5:
the sender is not everyone, which never sends (D6, law 24; a give to everyone
of write and see would otherwise meet every hypothesis of the second half);
a row's body holds no `:based-on` (D5). After the break (breaks 2 and 4,
checked in Lean), as `aWriteThatNamesNoRowIsTaken`: the row is held by its
sender, and her sign-in outcome names a way, not the deploy. Claimed for
`Table.v5`. -/
def aStaleWriteIsRefusedByDefault : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    (∀ it ∈ l.state.started, ∀ r, it.kind = .rule → it.place = a.place →
      isLatest l.state.started it = true → it.payload = .body (.rule r) → r.isStale = true →
      r = .stale .latest) →
    ∀ st ∈ a.starts, st.kind = .row → ∀ x, st.replaces = some x →
      ((l.state.started.filter (fun it =>
        it.kind == .row && it.place == a.place && it.slot == st.slot)).getLast?.map (·.id)) =
        some x) ∧
  (∀ (b : BaseRecord) (l : Line) (s : State) (a : Act) (it : Item) (q : Right) (n : Nat)
    (st : Start) (v : RowVal) (d : Option Nat) (x : Id) (m : Stale),
    nextActAt Table.v5 b l a → l.state = s →
    openOf s ≠ .closed →
    find s.started it.id = some it → it.holder = a.sender.who →
    stands s.started s.ended it.id = true →
    rightNow s.started it (.part n) = some q → q.write = true →
    q.reaches (Table.v5.idsOf a) = true →
    seesPart q = true →
    a.sender.who ≠ .system → a.sender.who ≠ .everyone →
    a.sender.who.isReaction = false → a.cause = none →
    a.sender.verifier ∈ (policyFor b s a).ways → a.sender.deploy = false →
    a.place = .part n → a.starts = [st] → a.ends = [] → a.standsOn = [it.id] →
    st.kind = .row → st.payload = .body (.row v d) → st.slot.isSome = true →
    st.holder = a.sender.who →
    st.src = some it.id → st.hangs = false → st.replaces = some x →
    (∃ y, find s.started x = some y ∧ y.kind = .row ∧ y.place = a.place ∧ y.slot = st.slot) →
    (∀ y ∈ s.started, y.id ≠ itemId a.id 0) →
    (∃ ru ∈ s.started, ru.kind = .rule ∧ ru.place = a.place ∧ isLatest s.started ru = true ∧
      ru.payload = .body (.rule (.stale m))) →
    (∀ c, (policyFor b s a).cap = some c →
      countFor Table.v5 s a (policyFor b s a).agents + 1 ≤ c) →
    (∀ c, s.limitOf a.place = some c →
      countFor Table.v5 s a (policyFor b s a).agents + 1 ≤ c) →
    (∀ y ∈ s.started, ∀ r, y.kind = .rule → y.place = a.place →
      isLatest s.started y = true → y.payload = .body (.rule r) →
      r.objects true { st with id := itemId a.id 0 }
        (some (s.started.filter (fun z => z.kind == .row && z.place == a.place))) = false) →
    (∀ r ∈ (policyFor b s a).globalRules,
      r.objects true { st with id := itemId a.id 0 } none = false) →
    judge Table.v5 b s a = .taken)

/-- Laws 29, 39. "Without `:replaces`, both writes are kept and the conflict
is raised." A row that names none is taken whatever its cell holds. Spelled
out, of the next act at a reached line: a party that is no stored reaction,
and that came through a live sign-in way, stands on a right of her own that
still stands and carries write on a part as it stands now (narrowed and
capped, law 26) and reaches the act as the judge reads it, with its made ids
(laws 29, 54; K266), in a line that is not closed. Her act starts one row
there, into any cell, naming no row; the id the row is given, `itemId a.id 0`
(law 54), is new to the line. The limit that was set last in the part and the
base's cap leave room for one more, and no rule that the part stores and no
global rule of the base objects to the row (a rule of the part reads the
part's rows only where the right she stands on sees the part, law 59, and
otherwise none; break B2: her see on another right gives the rule nothing) (a rule that a later one of its
slot replaced is not asked). Then the act is taken. Nothing is asked of the
rows that the cell holds. It is also the plain case of law 29: a write on the
right to write is taken. Run 3's pending mark P18 (the act names the right it
stands on) is dropped: law 59 settles it. Run 5: "a party" is not everyone,
which never sends (D6, law 24): an owner's give to everyone of write held by
everyone would otherwise meet every hypothesis, and the act is refused
(`.backed`); a row's body holds no `:based-on` (D5). Run 5, after the break
(breaks 1 and 3, checked in Lean): "her act starts one row" is a row she holds
(`st.holder = a.sender.who`; law 23: everyone and `:system` hold no row, D9),
and "came through a live sign-in way" is a sign-in outcome that names a way,
not the deploy (`a.sender.deploy = false`; laws 23, 31: the deploy's outcome
is the base's first owner's while the lock is open, and a lane's lock never
is). Claimed for `Table.v5`. -/
def aWriteThatNamesNoRowIsTaken : Prop :=
  ∀ (b : BaseRecord) (l : Line) (s : State) (a : Act) (it : Item) (q : Right) (n : Nat)
    (st : Start) (v : RowVal) (d : Option Nat),
    nextActAt Table.v5 b l a → l.state = s →
    openOf s ≠ .closed →
    find s.started it.id = some it → it.holder = a.sender.who →
    stands s.started s.ended it.id = true →
    rightNow s.started it (.part n) = some q → q.write = true →
    q.reaches (Table.v5.idsOf a) = true →
    a.sender.who ≠ .system → a.sender.who ≠ .everyone →
    a.sender.who.isReaction = false → a.cause = none →
    a.sender.verifier ∈ (policyFor b s a).ways → a.sender.deploy = false →
    a.place = .part n → a.starts = [st] → a.ends = [] → a.standsOn = [it.id] →
    st.kind = .row → st.payload = .body (.row v d) → st.slot.isSome = true →
    st.holder = a.sender.who →
    st.src = some it.id → st.hangs = false → st.replaces = none →
    (∀ y ∈ s.started, y.id ≠ itemId a.id 0) →
    (∀ c, (policyFor b s a).cap = some c →
      countFor Table.v5 s a (policyFor b s a).agents + 1 ≤ c) →
    (∀ c, s.limitOf a.place = some c →
      countFor Table.v5 s a (policyFor b s a).agents + 1 ≤ c) →
    (∀ y ∈ s.started, ∀ r, y.kind = .rule → y.place = a.place →
      isLatest s.started y = true → y.payload = .body (.rule r) →
      r.objects true { st with id := itemId a.id 0 }
        (if seesPart q then some (s.started.filter (fun z => z.kind == .row && z.place == a.place))
         else none) = false) →
    (∀ r ∈ (policyFor b s a).globalRules,
      r.objects true { st with id := itemId a.id 0 } none = false) →
    judge Table.v5 b s a = .taken

/-- Law 39 (**pending L29**, for which rows a replacing write supersedes: it
is worked out at read, and `liveRows` is the core's reading of it). "Without
`:replaces`, both writes are kept and the conflict is raised"; "once taken it
supersedes every earlier row of that cell". No meaning of "stale" objects to a
row that names none, for any sender; `aWriteThatNamesNoRowIsTaken` says that
the judge then takes it. And of the rows of a cell that a read shows as live:
a row that names none joins them, and a row that names one is then the only
one. These three are said of every row and rule (rule 4): they read no state,
and "both writes are kept" speaks of any two writes. "The conflict is raised,
to the part's readers only": at a reached line, the live rows of a cell that a
person reads are all of them where she may see the part, and none where she
may not (claimed for `Table.v5`). -/
def withoutReplacesBothWritesAreKept : Prop :=
  (∀ (m : Stale) (st : Start) (rows : Option (List Item)),
    st.replaces = none → (Rule.stale m).objects true st rows = false) ∧
  (∀ (rows : List Item) (r x : Item),
    r.replaces = none → (x ∈ liveRows (rows ++ [r]) ↔ x ∈ liveRows rows ∨ x = r)) ∧
  (∀ (rows : List Item) (r : Item),
    r.replaces.isSome = true → liveRows (rows ++ [r]) = [r]) ∧
  (∀ (b : BaseRecord) (l : Line) (p : Nat) (pl : Place) (sl : Option (Nat × Nat)),
    (ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l) →
    liveRows ((l.seenBy p).rows.filter (fun it => it.place == pl && it.slot == sl)) =
      if maySee l.state (.person p) pl then
        liveRows (l.state.started.filter (fun it =>
          it.kind == .row && it.place == pl && it.slot == sl))
      else [])

/-- An item gives a right that covers one exact act (law 29). -/
def givesExactRight (it : Item) : Bool :=
  match it.payload with
  | .body (.right ⟨.exact _ _, _, _, _⟩) => true
  | _ => false

/-- The right an item gives on a place as it stands now, narrowed and capped
by every permission above it (law 26), covers one exact act (law 29). -/
def coversExactNow (started : List Item) (it : Item) (pl : Place) : Bool :=
  (rightNow started it pl).any (fun r => match r.covers with
    | .exact _ _ => true
    | .part _ => false)

/-- Law 39 (sixth pass). "`:based-on` is kept on every act … It is a map from
an id to a whole number and holds nothing else … The code checks that form and
holds it against nothing." The form is the act's field, `List (Id × Nat)`
(D5): a pair of an id and a whole number, and nothing else, so no check is
left to the judge. Holding it against nothing: the verdict on the next act at
a reached line is the same whatever `:based-on` the act carries, for every
act: one that stands on a voice or on a right that covers one exact act among
them. Run 4's statement left those two out, since the row then carried
`:based-on` inside what the act says; it is now outside the content
(`contentOf`), so a voice's "which act, with what content" (law 53) and an
exact-act right's digest (laws 29, 54) fit the act under any `:based-on`
(D5's "must not open", which is the law). Not said here: that another
`:based-on` under the same id is another act (K288, law 54): `Line.answer`
answers it `.used` before any verdict, which is the id's, not a check of the
field; and "a part's rule may read it", for which the core has no rule that
reads it (`R5/next-edition.md`, K274). Run 5, after the break (break 7,
checked in Lean): "the code" is the line and not the judge alone, since the
line reads the act before the judge does (`Line.answer`); said of the judge
only, the statement held of a line that refused an act whose `:based-on` names
an id it has not started. So: under an id the line does not hold, the line's
answer and the state it leaves are the same whatever `:based-on` the act
carries. Claimed for `Table.v5`. -/
def theCodeDoesNotCheckBasedOn : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (f : List (Id × Nat)),
    nextActAt Table.v5 b l a →
    judge Table.v5 b l.state (a.withBasedOn f) = judge Table.v5 b l.state a ∧
    (l.held a.id = none →
      l.answer Table.v5 b (a.withBasedOn f) = l.answer Table.v5 b a ∧
      (l.step Table.v5 b (a.withBasedOn f)).state = (l.step Table.v5 b a).state)

/-- Law 39 (sixth pass). "`:based-on` is kept on every act, and a read can
give it back." When the line judges the next act at a reached line, taken or
refused, its record keeps the act with its `:based-on`, and its sender's read
(`Line.seenByParty`, law 40) gives it back on her receipt. Run 5, after the
break (break 6, checked in Lean): "kept on every act" is of every act the line
holds, not of the newest alone (a step that wiped `:based-on` from older
receipts left the first half true): every receipt the line held before the
step is, after it, read by its sender as it was kept, `:based-on` and all.
Claimed for `Table.v5`. -/
def aReadGivesBasedOnBack : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (v : Verdict),
    nextActAt Table.v5 b l a →
    l.answer Table.v5 b a = .judged v →
    (∃ j ∈ ((l.step Table.v5 b a).seenByParty a.sender.who).receipts,
      j.act.id = a.id ∧ j.verdict = v ∧ j.act.basedOn = a.basedOn) ∧
    (∀ j ∈ l.record, j ∈ ((l.step Table.v5 b a).seenByParty j.act.sender.who).receipts)

/-- Law 40. "A refused act is read by its sender, the lane's owners and, for an
agent's act, the person whose agent it is (law 60), and by nobody else." When
the next act at a reached line is judged, taken or refused alike, the line
keeps one receipt for it, which keeps the act as the line kept it (with its
made ids, law 54) and the point it was judged at. Whoever sent it, a person,
an agent, a run or a stored reaction, the receipt is read by its sender, by
the person whose agent it is where the base, at the point the act is judged
at, says the sending agent is hers (law 60), by every owner of the line, and
by nobody else. Run 5 (D12) says it of every sender: run 4's statement left
out a stored reaction's act, which edition 3 gave to the person at the root of
its lend (L22); now that person, not an owner, does not read it. An agent the
base keeps for nobody has no person whose agent it is: its receipt is read by
the agent and the owners (neon, run 4, break 11). "Nobody else" speaks of
every party, agents and everyone among them (`Line.seenByParty`, C20; break
B4); by a person's own read (`Line.seenBy`) the same, of persons. Run 5,
after the break (break 5, checked in Lean): "by nobody else" holds for as long
as the receipt is kept, so it is said of every receipt of the line after the
step, not of the newest alone (a read that served every older receipt to every
party left the statement true). An older receipt of an agent's act is read by
the party it is counted to (`Judged.root`, law 43), which carries law 60's
person: the record only grows by the receipt appended (the first conjunct),
and for that receipt the readers are pinned through the base. Owners are the
owners now. Not said: "her receipt shows no hidden count" and "she can raise
it", for which the core has no shape beyond `Judged`. Claimed for
`Table.v5`. -/
def aReceiptIsReadByItsSenderAndTheOwners : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (v : Verdict),
    nextActAt Table.v5 b l a →
    l.answer Table.v5 b a = .judged v →
    ∃ r : Party,
      (l.step Table.v5 b a).record =
        l.record ++ [⟨Table.v5.idsOf a, v, judgingPoint Table.v5 l.state a, r⟩] ∧
      (∀ w : Party,
        (⟨Table.v5.idsOf a, v, judgingPoint Table.v5 l.state a, r⟩ : Judged) ∈
            ((l.step Table.v5 b a).seenByParty w).receipts ↔
          (w = a.sender.who ∨
           (∃ n p, a.sender.who = .agent n ∧
             (b.at (judgingPoint Table.v5 l.state a).base).agents.find? (·.1 == n) = some (n, p) ∧
             w = .person p) ∨
           ∃ o ∈ (l.step Table.v5 b a).state.started,
             o.kind = .ownership ∧ o.holder = w ∧ o.id ∉ (l.step Table.v5 b a).state.ended)) ∧
      (∀ p : Nat,
        (⟨Table.v5.idsOf a, v, judgingPoint Table.v5 l.state a, r⟩ : Judged) ∈
            ((l.step Table.v5 b a).seenBy p).receipts ↔
          (a.sender.who = .person p ∨
           (∃ n, a.sender.who = .agent n ∧
             (b.at (judgingPoint Table.v5 l.state a).base).agents.find? (·.1 == n) = some (n, p)) ∨
           ∃ o ∈ (l.step Table.v5 b a).state.started,
             o.kind = .ownership ∧ o.holder = .person p ∧ o.id ∉ (l.step Table.v5 b a).state.ended)) ∧
      (∀ j ∈ (l.step Table.v5 b a).record, ∀ w : Party,
        j ∈ ((l.step Table.v5 b a).seenByParty w).receipts ↔
          (w = j.act.sender.who ∨
           ((∃ n, j.act.sender.who = .agent n) ∧ j.root = w) ∨
           ∃ o ∈ (l.step Table.v5 b a).state.started,
             o.kind = .ownership ∧ o.holder = w ∧ o.id ∉ (l.step Table.v5 b a).state.ended)) ∧
      (∀ j ∈ (l.step Table.v5 b a).record, ∀ p : Nat,
        j ∈ ((l.step Table.v5 b a).seenBy p).receipts ↔
          (j.act.sender.who = .person p ∨
           ((∃ n, j.act.sender.who = .agent n) ∧ j.root = .person p) ∨
           ∃ o ∈ (l.step Table.v5 b a).state.started,
             o.kind = .ownership ∧ o.holder = .person p ∧ o.id ∉ (l.step Table.v5 b a).state.ended))

/-- Laws 36, 40. "What judges a writer is hers to learn, whether she sees the
part or not: … the point she was judged at." When the line judges the next
act at a reached line, an act of a person, or of an agent that the base says
is hers (law 60), taken or refused, she reads its receipt, and the receipt
carries the point the act was judged at (and the act with its made ids, law
54). Claimed for `Table.v5`. -/
def herReceiptCarriesThePointSheWasJudgedAt : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (p : Nat) (v : Verdict),
    nextActAt Table.v5 b l a →
    (a.sender.who = .person p ∨ ∃ n, a.sender.who = .agent n ∧
      (b.at (judgingPoint Table.v5 l.state a).base).agents.find? (·.1 == n) = some (n, p)) →
    l.answer Table.v5 b a = .judged v →
    ⟨Table.v5.idsOf a, v, judgingPoint Table.v5 l.state a, .person p⟩ ∈
      ((l.step Table.v5 b a).seenBy p).receipts

/-- Law 36. "What judges a writer is hers to learn, whether she sees the part
or not: its limits, its rules that look only at the act." At a reached line,
what the read `Line.hersToLearn` gives of a part is what the refusers are
given of it for an act there: its limit, and those of its rules that look only
at the act. It gives her no rule that reads the part, no row and no count: two
reached lines that hold the same things but rows give her the same. And "the
base's cap, the global rules": the read `Line.hersToLearnAt` (C20) gives the
part's limit and act-only rules as above, and the base's cap and global rules
at its newest point; for the next act at a reached line judged at the base's
newest point, those are the cap and global rules of the policy the judge reads
(`b.at` of the judging point's base), so the read gives her everything that
judges her there (neon, run 4, break 18: a read that gave no cap and no global
rules passed the statement untouched). Rows change none of it. An act judged
at an older base point is judged by that point's policy, which this read, of
the newest point, does not give. Claimed for `Table.v5`. -/
def whatJudgesAWriterIsHersToLearn : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act),
    (ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l) →
    l.hersToLearn Table.v5 a.place =
      ((viewOf Table.v5 l.state a).limit,
       (viewOf Table.v5 l.state a).rules.filter Rule.actOnly)) ∧
  (∀ (b b' : BaseRecord) (l l' : Line) (pl : Place),
    (ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l) →
    (ReachedBase Table.v5 b' l' ∨ ReachedLane Table.v5 b' l') →
    l.state.started.filter (fun it => it.kind != .row) =
      l'.state.started.filter (fun it => it.kind != .row) →
    l.hersToLearn Table.v5 pl = l'.hersToLearn Table.v5 pl) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act),
    nextActAt Table.v5 b l a →
    b.length ≤ (judgingPoint Table.v5 l.state a).base + 1 →
    l.hersToLearnAt Table.v5 b a.place =
      { limit := (viewOf Table.v5 l.state a).limit,
        rules := (viewOf Table.v5 l.state a).rules.filter Rule.actOnly,
        cap := (b.at (judgingPoint Table.v5 l.state a).base).cap,
        globalRules := (b.at (judgingPoint Table.v5 l.state a).base).globalRules }) ∧
  (∀ (b : BaseRecord) (l l' : Line) (pl : Place),
    (ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l) →
    (ReachedBase Table.v5 b l' ∨ ReachedLane Table.v5 b l') →
    l.state.started.filter (fun it => it.kind != .row) =
      l'.state.started.filter (fun it => it.kind != .row) →
    l.hersToLearnAt Table.v5 b pl = l'.hersToLearnAt Table.v5 b pl)

/-- Law 57 (Q2; sixth pass). "An act has one place: one part of its lane or
the lane's fixed path, and in the base also the base's policy or one person's
record, which holds her keys (law 56), whose agents are hers (law 60) and her
right to make lanes (law 55). Each is judged at its own place." The record is
`.person p`; which kinds sit there is F's (`everyKindSitsWhereTheTableSays`).
The next act at a reached line moves the clock
of its own place only, taken or not, so the point an act is judged at reads no
other place's clock. Claimed for `Table.v5`. **(Run 5, after neon, W10)**
Neon (checked in Lean, `WeakABEFG.lean`, `W10_G_OnePlace`): the first half
was true of every place, whatever a line takes, and the second asked only
that other clocks stand still, so a line taking a sign-in way at the policy
in a lane, kept at the fixed path's clock, passed. Now: at a line that is not
the base, an act the line takes is on a part or the fixed path ("in the base
also the base's policy or one person's record"); and the point the line
keeps for a judged act is read from its own place's clock, the later of its
stamp and that clock, or its own stamp (a writer who may not see, law 7;
"each is judged at its own place"). -/
def anActHasOnePlace : Prop :=
  (∀ (b : BaseRecord) (l : Line) (a : Act) (j : Judged),
    nextActAt Table.v5 b l a → (l.step Table.v5 b a).record = l.record ++ [j] →
    j.verdict = .taken → l.state.line ≠ .base →
    (∃ n, a.place = .part n) ∨ a.place = .fixed) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act) (pl : Place),
    nextActAt Table.v5 b l a → pl ≠ a.place →
    reachedOf (l.step Table.v5 b a).state pl = reachedOf l.state pl) ∧
  (∀ (b : BaseRecord) (l : Line) (a : Act) (j : Judged),
    nextActAt Table.v5 b l a → (l.step Table.v5 b a).record = l.record ++ [j] →
    j.point = a.stamp.later (reachedOf l.state a.place) ∨ j.point = a.stamp)

end Machine.Laws
