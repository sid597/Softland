import Machine.LawsDefs

namespace Machine.Laws

/-! ## G. Parts and reading (laws 34 to 40) -/

/-- Laws 35, 37. "A part is read whole. Whoever may see it reads all it ever
said"; "the store serves a part only to those who may see it". A person reads
a row exactly when the line has started it and she may see its part now.
Nothing that was ever said in a part she may see is kept from her, and nothing
of a part she may not see is served to her. And "all it ever said": no act that
comes later takes a row from her while she may still see its part, whatever
the act and its verdict, a row it replaced included. Claimed for every line and
every table. The core reads a line for a person only: an agent's read is not
in it (`Line.seenBy` takes a person). -/
def aPartIsServedWholeToThoseWhoMaySeeIt : Prop :=
  (∀ (l : Line) (p : Nat) (it : Item),
    it ∈ (l.seenBy p).rows ↔
      (it ∈ l.state.started ∧ it.kind = .row ∧ maySee l.state (.person p) it.place = true)) ∧
  (∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act) (p : Nat) (it : Item),
    it ∈ (l.seenBy p).rows →
    maySee (l.step t base a).state (.person p) it.place = true →
    it ∈ ((l.step t base a).seenBy p).rows)

/-- Law 35. "Readers with the same clearance see the same thing." Two persons
who may see the same places read the same rows. Claimed for every line. -/
def readersWithTheSameClearanceSeeTheSame : Prop :=
  ∀ (l : Line) (p q : Nat),
    (∀ pl, maySee l.state (.person p) pl = maySee l.state (.person q) pl) →
    (l.seenBy p).rows = (l.seenBy q).rows

/-- Law 37. "… at any past point. A read of a past point needs see now." A
past point is a point of the record: the line after the first `k` acts of a
history. What the line held then is a beginning of what it holds now (the
lane is the one order, law 34), and the read of that point, `Line.rowsAt` cut
where that point ends, gives the rows the line held then, each to exactly
those who may see its part now. The core has no read of a past point;
`Line.rowsAt` is one. Claimed for every table, history and point. -/
def aReadOfAPastPointNeedsSeeNow : Prop :=
  ∀ (t : Table) (base : BaseRecord) (s : State) (h : List Act) (k p : Nat),
    (run t base s (h.take k)).state.started <+: (run t base s h).state.started ∧
    (run t base s h).rowsAt p (run t base s (h.take k)).state.started.length =
      (run t base s (h.take k)).state.started.filter (fun it =>
        it.kind == .row && maySee (run t base s h).state (.person p) it.place)

/-- Law 37. "The store serves a part only to those who may see it, at every
hop of a read through layers." What a read through layers gives depends only
on the layers that the reader may see: two stacks with the same layers seen
and not seen, and the same rows in the layers she may see, give the same read.
It holds whatever stands in for a layer she may not see: the law does not say
whether the read stops there or skips it. Where it skips (`inherit` stands
in), the read is the read of the layers she may see alone, so not even that a
layer she may not see is there is served. Claimed for every stand-in. -/
def aReadThroughLayersServesOnlyWhatSheMaySee : Prop :=
  (∀ (unseen : RowVal) (xs ys : List (Bool × RowVal)),
    xs.map (·.1) = ys.map (·.1) → xs.filter (·.1) = ys.filter (·.1) →
    readThrough unseen xs = readThrough unseen ys) ∧
  (∀ xs : List (Bool × RowVal),
    readThrough .inherit xs = readLayers ((xs.filter (·.1)).map (·.2)))

/-- Law 37. "A verdict never reads through them." The verdict on an act is the
same in two states that differ only in rows of other parts: no row of another
part, so no layer below or above, bears on it. The rows a verdict is given are
those of the act's own place. Proviso: the added rows have no id the act names
and none that an item of the state comes from; the core's ids are plain numbers,
so a fresh id of the act would otherwise be refused for a row of a part its
sender may not see (`State.namesNothingHidden`; ids per part are the next
edition's). Second proviso: no lend hangs in a cycle (`hangsOnEarlier`, ids
distinct), as in every state a history reaches: the core's chain of lends is
fuelled by `started.length`, so on a cyclic state added rows would change it.
Claimed for `Table.v3`. -/
def aVerdictNeverReadsThroughLayers : Prop :=
  (∀ (base : BaseRecord) (s : State) (a : Act) (extra : List Item),
    hangsOnEarlier s.started [] = true → (s.started.map (·.id)).Nodup →
    (∀ x ∈ extra, x.kind = .row ∧ x.place ≠ a.place ∧ x.id ∉ a.named ∧
      ∀ it ∈ s.started, it.src ≠ some x.id) →
    judge Table.v3 base { s with started := s.started ++ extra } a = judge Table.v3 base s a) ∧
  (∀ (t : Table) (s : State) (a : Act) (agents : List (AgentId × Nat)) (rs : List Item),
    (viewOf t s a agents).rows = some rs →
    rs = s.started.filter (fun it => it.kind == .row && it.place == a.place))

/-- Laws 37, 38. "Layers are put together at read." The laws of
`(M, ▷, inherit)`: `inherit` is the unit on both sides; putting one row over
another is associative; a stack of layers is read as its top over its rest;
and the read shows the topmost row that is not `inherit`. -/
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
row 1): a row that is taken carries its state in its row payload, so a row
with no value slot is not taken. Claimed for `Table.v3`. -/
def aRowHasThreeStates : Prop :=
  (∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .row → ∃ v d b, st.payload = .body (.row v d b)) ∧
  (∀ v : RowVal, (∃ n, v = .value n) ∨ v = .hide ∨ v = .inherit) ∧
  (∀ n m : Nat,
    (RowVal.over (.value m) (.value n)).shown = some m ∧
    (RowVal.over .hide (.value n)).shown = none ∧
    (RowVal.over .inherit (.value n)).shown = some n)

/-- Law 39. "`:replaces` is optional, names one row of its cell and needs
see." A row that is taken and names a row names a row of its own cell, and its
sender may see the part. So a sender who may not see learns nothing of a cell
by naming a row in it: she is refused whatever it holds. Claimed for
`Table.v3`. **False on the frozen core** (prover, stage 2): an agent in a draft
lane (law 55) is backed by `seeOk`'s `!outside.isEmpty` and its replacing row
is taken without `maySee`. Kept as the law says; the core is the next
edition's. -/
def replacesNamesARowOfItsCellAndNeedsSee : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    ∀ st ∈ a.starts, st.kind = .row → ∀ x, st.replaces = some x →
      (∃ it, find s.started x = some it ∧ it.kind = .row ∧ it.place = a.place ∧
        it.slot = st.slot) ∧
      maySee s a.sender.who a.place = true

/-- Law 39. "Whether a write with it is refused as stale is a rule of its
part, as data. The default: it is refused unless the row it names is the
latest of its cell." In a part that stores no rule of its own on a stale
write, or stores the default itself, a row that is taken and names a row names
the latest row of its cell. And the part's own rule takes the default's place:
where the part stores a rule on a stale write of its own that is latest, and no
rule of the part objects, a write standing on a right that carries both write
and see (see on another right she holds is not enough: neon), naming a row
of its cell that need not be the latest, is taken (the second half, spelled out
as `aWriteThatNamesNoRowIsTaken` is). So the default is a rule of the part and
not of the code. Claimed for `Table.v3`. -/
def aStaleWriteIsRefusedByDefault : Prop :=
  (∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    (∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = a.place →
      isLatest s.started it = true → it.payload = .body (.rule r) → r.isStale = true →
      r = .stale .latest) →
    ∀ st ∈ a.starts, st.kind = .row → ∀ x, st.replaces = some x →
      ((s.started.filter (fun it =>
        it.kind == .row && it.place == a.place && it.slot == st.slot)).getLast?.map (·.id)) =
        some x) ∧
  (∀ (base : BaseRecord) (s : State) (a : Act) (it : Item) (q : Right) (n : Nat) (st : Start)
    (v : RowVal) (d : Option Nat) (b : Option Id) (x : Id) (m : Stale),
    openOf s ≠ .closed →
    find s.started it.id = some it → it.holder = a.sender.who →
    stands s.started s.ended it.id = true →
    rightNow s.started it (.part n) = some q → q.write = true → q.reaches a = true →
    q.see = true → maySee s a.sender.who (.part n) = true →
    a.sender.who ≠ .system → a.sender.who.isReaction = false → a.cause = none →
    a.sender.verifier ∈ (policyFor base s a).ways →
    a.place = .part n → a.starts = [st] → a.ends = [] → a.standsOn = [it.id] →
    st.kind = .row → st.payload = .body (.row v d b) → st.slot.isSome = true →
    st.src = some it.id → st.hangs = false → st.replaces = some x →
    (∃ y, find s.started x = some y ∧ y.kind = .row ∧ y.place = a.place ∧ y.slot = st.slot) →
    (∀ x ∈ s.started, x.id ≠ st.id) →
    (∃ ru ∈ s.started, ru.kind = .rule ∧ ru.place = a.place ∧ isLatest s.started ru = true ∧
      ru.payload = .body (.rule (.stale m))) →
    (∀ c, (policyFor base s a).cap = some c →
      countFor Table.v3 s a (policyFor base s a).agents + 1 ≤ c) →
    (∀ m, s.limitOf a.place = some m →
      countFor Table.v3 s a (policyFor base s a).agents + 1 ≤ m) →
    (∀ x ∈ s.started, ∀ r, x.kind = .rule → x.place = a.place →
      isLatest s.started x = true → x.payload = .body (.rule r) →
      r.objects true st (s.rowsFor a.sender.who a.place) = false) →
    (∀ r ∈ (policyFor base s a).globalRules, r.objects true st none = false) →
    judge Table.v3 base s a = .taken)

/-- Laws 29, 39 (**pending P18**: the act names the right it stands on).
"Without `:replaces`, both writes are kept and the conflict
is raised." A row that names none is taken whatever its cell holds. Spelled
out: a party that is no stored reaction, and that came through a live sign-in
way, stands on a right of her own that still stands and carries write on a
part as it stands now (narrowed and capped, law 26) and reaches the act (law 29),
in a line that is not closed. Her act starts one row there, under a new
id, into any cell, naming no row. The limit that was set last in the part and
the base's cap leave room for one more, and no rule that the part stores and
no global rule of the base objects to the row (a rule that a later one of its
slot replaced is not asked). Then the act is taken. Nothing
is asked of the rows that the cell holds. It is also the plain case of law 29:
a write on the right to write is taken. Claimed for `Table.v3`. -/
def aWriteThatNamesNoRowIsTaken : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (it : Item) (q : Right) (n : Nat) (st : Start)
    (v : RowVal) (d : Option Nat) (b : Option Id),
    openOf s ≠ .closed →
    find s.started it.id = some it → it.holder = a.sender.who →
    stands s.started s.ended it.id = true →
    rightNow s.started it (.part n) = some q → q.write = true → q.reaches a = true →
    a.sender.who ≠ .system → a.sender.who.isReaction = false → a.cause = none →
    a.sender.verifier ∈ (policyFor base s a).ways →
    a.place = .part n → a.starts = [st] → a.ends = [] → a.standsOn = [it.id] →
    st.kind = .row → st.payload = .body (.row v d b) → st.slot.isSome = true →
    st.src = some it.id → st.hangs = false → st.replaces = none →
    (∀ x ∈ s.started, x.id ≠ st.id) →
    (∀ c, (policyFor base s a).cap = some c →
      countFor Table.v3 s a (policyFor base s a).agents + 1 ≤ c) →
    (∀ m, s.limitOf a.place = some m →
      countFor Table.v3 s a (policyFor base s a).agents + 1 ≤ m) →
    (∀ x ∈ s.started, ∀ r, x.kind = .rule → x.place = a.place →
      isLatest s.started x = true → x.payload = .body (.rule r) →
      r.objects true st (s.rowsFor a.sender.who a.place) = false) →
    (∀ r ∈ (policyFor base s a).globalRules, r.objects true st none = false) →
    judge Table.v3 base s a = .taken

/-- Law 39 (**pending L29**, for which rows a replacing write supersedes: it
is worked out at read, and `liveRows` is the core's reading of it). "Without
`:replaces`, both writes are kept and the conflict is
raised"; "once taken it supersedes every earlier row of that cell". No meaning
of "stale" objects to a row that names none, for any sender;
`aWriteThatNamesNoRowIsTaken` says that the judge then takes it. And of the
rows of a cell that a read shows as live: a row that names none joins them,
and a row that names one is then the only one. "The conflict is raised, to the
part's readers only": the live rows of a cell that a person reads are all of
them where she may see the part, and none where she may not. -/
def withoutReplacesBothWritesAreKept : Prop :=
  (∀ (m : Stale) (st : Start) (rows : Option (List Item)),
    st.replaces = none → (Rule.stale m).objects true st rows = false) ∧
  (∀ (rows : List Item) (r x : Item),
    r.replaces = none → (x ∈ liveRows (rows ++ [r]) ↔ x ∈ liveRows rows ∨ x = r)) ∧
  (∀ (rows : List Item) (r : Item),
    r.replaces.isSome = true → liveRows (rows ++ [r]) = [r]) ∧
  (∀ (l : Line) (p : Nat) (pl : Place) (sl : Option (Nat × Nat)),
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

/-- Law 39. "`:based-on` is kept on every act … The code does not check it."
The verdict on an act that stands on no voice and on no right that covers one
exact act is the same whatever `:based-on` its rows carry, a row that does not
exist among them. A voice agrees to an act's whole content, and an exact-act
right covers it by its digest, the `:based-on` of its rows with it in both, so
those acts are left out (whether the digest should hold `:based-on` is the next
edition's). Claimed for `Table.v3`. -/
def theCodeDoesNotCheckBasedOn : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (f : Id → Option Id),
    (∀ i ∈ a.standsOn, (find s.started i).all (fun it =>
      it.kind != .voice && !givesExactRight it) = true) →
    judge Table.v3 base s (a.withBasedOn f) = judge Table.v3 base s a

/-- Law 40. "A refused act is read by its sender, the lane's owners and, for an
agent's act, the person whose agent it is (law 60), and by nobody else." When
the line judges an act sent by a person, or by an agent that the base, at the
point the act is judged at, says is a person's (law 60), that person reads its
receipt, every owner of the line reads it, and nobody else does. Taken or
refused alike. Not said here: an act of an agent the base gives to nobody and
an act of a stored reaction, which the core gives to the person at the root of
its lend, wider than the law's word (named for the core in the report); and
"her receipt shows no hidden count" and "she can raise it", for which the core
has no shape beyond `Judged`. Claimed for every table. -/
def aReceiptIsReadByItsSenderAndTheOwners : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act) (v : Verdict) (p q : Nat),
    l.answer t base a = .judged v →
    (a.sender.who = .person q ∨ ∃ n, a.sender.who = .agent n ∧
      (base.at (judgingPoint t l.state a).base).agents.find? (·.1 == n) = some (n, q)) →
    ((⟨a, v, judgingPoint t l.state a, .person q⟩ : Judged) ∈
        ((l.step t base a).seenBy p).receipts ↔
      (p = q ∨ ∃ o ∈ (l.step t base a).state.started,
        o.kind = .ownership ∧ o.holder = .person p ∧ o.id ∉ (l.step t base a).state.ended))

/-- Laws 36, 40. "What judges a writer is hers to learn, whether she sees the
part or not: … the point she was judged at." When the line judges an act of a
person, or of an agent that the base says is hers (law 60), taken or refused,
she reads its receipt, and the receipt carries the point the act was judged
at. Claimed for every table. -/
def herReceiptCarriesThePointSheWasJudgedAt : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act) (p : Nat) (v : Verdict),
    (a.sender.who = .person p ∨ ∃ n, a.sender.who = .agent n ∧
      (base.at (judgingPoint t l.state a).base).agents.find? (·.1 == n) = some (n, p)) →
    l.answer t base a = .judged v →
    ⟨a, v, judgingPoint t l.state a, .person p⟩ ∈ ((l.step t base a).seenBy p).receipts

/-- Law 36. "What judges a writer is hers to learn, whether she sees the part
or not: its limits, its rules that look only at the act." What the read
`Line.hersToLearn` gives of a part is what the refusers are given of it for an
act there: its limit, and those of its rules that look only at the act. It
gives her no rule that reads the part, no row and no count: two lines that hold
the same things but rows give her the same. Not said here: the base's cap and
global rules, which judge her too and are not in `Line.hersToLearn`. Claimed
for `Table.v3`. -/
def whatJudgesAWriterIsHersToLearn : Prop :=
  (∀ (l : Line) (a : Act),
    l.hersToLearn Table.v3 a.place =
      ((viewOf Table.v3 l.state a).limit,
       (viewOf Table.v3 l.state a).rules.filter Rule.actOnly)) ∧
  (∀ (l l' : Line) (pl : Place),
    l.state.started.filter (fun it => it.kind != .row) =
      l'.state.started.filter (fun it => it.kind != .row) →
    l.hersToLearn Table.v3 pl = l'.hersToLearn Table.v3 pl)

/-- Law 57 (Q2). "An act has one place: one part of its lane or the lane's
fixed path, and in the base also the base's policy or one person's keys. Each
is judged at its own place." A place is one of the four kinds; and a taken act
moves the clock of its own place only, so the point an act is judged at reads
no other place's clock. Claimed for every state. -/
def anActHasOnePlace : Prop :=
  (∀ pl : Place, (∃ n, pl = .part n) ∨ pl = .fixed ∨ pl = .policy ∨ ∃ p, pl = .person p) ∧
  (∀ (s : State) (a : Act) (now : Stamp) (root : Party) (pl : Place),
    pl ≠ a.place → reachedOf (s.take a now root) pl = reachedOf s pl)

end Machine.Laws
