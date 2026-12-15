import Machine.LawsDefs

namespace Machine.Laws

/-! ## G. Parts and reading (laws 34 to 40) -/

/-- Laws 35, 37. "A part is read whole. Whoever may see it reads all it ever
said"; "the store serves a part only to those who may see it". A person reads
a row exactly when the line has started it and she may see its part now.
Nothing that was ever said in a part she may see is kept from her, and nothing
of a part she may not see is served to her. Claimed for every line. -/
def aPartIsServedWholeToThoseWhoMaySeeIt : Prop :=
  ∀ (l : Line) (p : Nat) (it : Item),
    it ∈ (l.seenBy p).rows ↔
      (it ∈ l.state.started ∧ it.kind = .row ∧ maySee l.state (.person p) it.place = true)

/-- Law 35. "Readers with the same clearance see the same thing." Two persons
who may see the same places read the same rows. Claimed for every line. -/
def readersWithTheSameClearanceSeeTheSame : Prop :=
  ∀ (l : Line) (p q : Nat),
    (∀ pl, maySee l.state (.person p) pl = maySee l.state (.person q) pl) →
    (l.seenBy p).rows = (l.seenBy q).rows

/-- Law 37. "… at any past point. A read of a past point needs see now." A
read of a past point serves a row only to a person who may see its part now;
and after any act, the read of the point before it gives the rows that the
line held then, to exactly those who may see their parts after the act. The
core has no read of a past point; `Line.rowsAt` is one. Claimed for every
line and every table. -/
def aReadOfAPastPointNeedsSeeNow : Prop :=
  ∀ (l : Line) (p k : Nat),
    (∀ it ∈ l.rowsAt p k, maySee l.state (.person p) it.place = true) ∧
    (∀ (t : Table) (base : BaseRecord) (a : Act),
      (l.step t base a).rowsAt p l.state.started.length =
        l.state.started.filter (fun it =>
          it.kind == .row && maySee (l.step t base a).state (.person p) it.place))

/-- Law 37. "The store serves a part only to those who may see it, at every
hop of a read through layers." What a read through layers gives depends only
on the layers that the reader may see: two stacks with the same layers seen
and not seen, and the same rows in the layers she may see, give the same read.
It holds whatever stands in for a layer she may not see: the law does not say
whether the read stops there or skips it. Claimed for every stand-in. -/
def aReadThroughLayersServesOnlyWhatSheMaySee : Prop :=
  ∀ (unseen : RowVal) (xs ys : List (Bool × RowVal)),
    xs.map (·.1) = ys.map (·.1) → xs.filter (·.1) = ys.filter (·.1) →
    readThrough unseen xs = readThrough unseen ys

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
shows itself, `hide` shows nothing, and `inherit` shows the value below. -/
def aRowHasThreeStates : Prop :=
  (∀ v : RowVal, (∃ n, v = .value n) ∨ v = .hide ∨ v = .inherit) ∧
  (∀ n m : Nat,
    (RowVal.over (.value m) (.value n)).shown = some m ∧
    (RowVal.over .hide (.value n)).shown = none ∧
    (RowVal.over .inherit (.value n)).shown = some n)

/-- Law 39. "`:replaces` is optional, names one row of its cell and needs
see." A row that is taken and names a row names a row of its own cell, and its
sender may see the part. So a sender who may not see learns nothing of a cell
by naming a row in it: she is refused whatever it holds. Claimed for
`Table.v3`. -/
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
the latest row of its cell. What a part's own rule does in its place is
`aTakenRowMeetsEveryRule`. Claimed for `Table.v3`. -/
def aStaleWriteIsRefusedByDefault : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act), judge Table.v3 base s a = .taken →
    (∀ it ∈ s.started, ∀ r, it.kind = .rule → it.place = a.place →
      isLatest s.started it = true → it.payload = .body (.rule r) → r.isStale = true →
      r = .stale .latest) →
    ∀ st ∈ a.starts, st.kind = .row → ∀ x, st.replaces = some x →
      ((s.started.filter (fun it =>
        it.kind == .row && it.place == a.place && it.slot == st.slot)).getLast?.map (·.id)) =
        some x

/-- Laws 29, 39 (**pending P18**: the act names the right it stands on).
"Without `:replaces`, both writes are kept and the conflict
is raised." A row that names none is taken whatever its cell holds. Spelled
out: a party that is no stored reaction, and that came through a live sign-in
way, stands on a right of her own that still stands and carries write on a
part, in a line that is not closed. Her act starts one row there, under a new
id, into any cell, naming no row. The limit that was set last in the part and
the base's cap leave room for one more, and no rule that the part stores and
no global rule of the base objects to the row. Then the act is taken. Nothing
is asked of the rows that the cell holds. It is also the plain case of law 29:
a write on the right to write is taken. Claimed for `Table.v3`. -/
def aWriteThatNamesNoRowIsTaken : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (it : Item) (q : Right) (n : Nat) (st : Start)
    (v : RowVal) (d : Option Nat) (b : Option Id),
    openOf s ≠ .closed →
    find s.started it.id = some it → it.holder = a.sender.who →
    stands s.started s.ended it.id = true →
    rightOn it (.part n) = some q → q.write = true →
    a.sender.who ≠ .system → a.sender.who.isReaction = false → a.cause = none →
    a.sender.verifier ∈ (policyFor base s a).ways →
    a.place = .part n → a.starts = [st] → a.ends = [] → a.standsOn = [it.id] →
    st.kind = .row → st.payload = .body (.row v d b) → st.slot.isSome = true →
    st.src = some it.id → st.hangs = false → st.replaces = none →
    (∀ x ∈ s.started, x.id ≠ st.id) →
    (∀ c, (policyFor base s a).cap = some c → countFor Table.v3 s a + 1 ≤ c) →
    (∀ m, s.limitOf a.place = some m → countFor Table.v3 s a + 1 ≤ m) →
    (∀ x ∈ s.started, ∀ r, x.kind = .rule → x.place = a.place →
      x.payload = .body (.rule r) →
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
and a row that names one is then the only one. -/
def withoutReplacesBothWritesAreKept : Prop :=
  (∀ (m : Stale) (st : Start) (rows : Option (List Item)),
    st.replaces = none → (Rule.stale m).objects true st rows = false) ∧
  (∀ (rows : List Item) (r x : Item),
    r.replaces = none → (x ∈ liveRows (rows ++ [r]) ↔ x ∈ liveRows rows ∨ x = r)) ∧
  (∀ (rows : List Item) (r : Item),
    r.replaces.isSome = true → liveRows (rows ++ [r]) = [r])

/-- Law 39. "`:based-on` is kept on every act … The code does not check it."
The verdict on an act that stands on no voice is the same whatever
`:based-on` its rows carry, a row that does not exist among them. A voice
agrees to an act's whole content, the `:based-on` of its rows with it, so an
act that takes T is left out. Claimed for `Table.v3`. -/
def theCodeDoesNotCheckBasedOn : Prop :=
  ∀ (base : BaseRecord) (s : State) (a : Act) (f : Id → Option Id),
    (∀ i ∈ a.standsOn, (find s.started i).all (fun it => it.kind != .voice) = true) →
    judge Table.v3 base s (a.withBasedOn f) = judge Table.v3 base s a

/-- Law 40. "A refused act is read by its sender and the lane's owners and by
nobody else." A person reads the receipt of an act that is counted to another
person exactly when she holds an ownership of the line that is not ended. For
a person's own act the root person is the sender. For an act of an agent, a
run or a stored reaction the machine gives the receipt to the person at the
root of its lend, which is wider than the law's word and is the first
session's choice. Claimed for every line. -/
def aReceiptIsReadByItsSenderAndTheOwners : Prop :=
  ∀ (l : Line) (p q : Nat) (j : Judged), j ∈ l.record → j.root = .person q →
    (j ∈ (l.seenBy p).receipts ↔
      (p = q ∨ ∃ o ∈ l.state.started,
        o.kind = .ownership ∧ o.holder = .person p ∧ o.id ∉ l.state.ended))

/-- Laws 36, 40. "What judges a writer is hers to learn, whether she sees the
part or not: … the point she was judged at." When the line judges an act of a
person, taken or refused, she reads its receipt, and the receipt carries the
point the act was judged at. Claimed for every table. -/
def herReceiptCarriesThePointSheWasJudgedAt : Prop :=
  ∀ (t : Table) (base : BaseRecord) (l : Line) (a : Act) (p : Nat) (v : Verdict),
    a.sender.who = .person p → l.answer t base a = .judged v →
    ⟨a, v, judgingPoint t l.state a, .person p⟩ ∈ ((l.step t base a).seenBy p).receipts

/-- Law 36. "What judges a writer is hers to learn, whether she sees the part
or not: its limits, its rules that look only at the act." What the read
`Line.hersToLearn` gives of a part is what the refusers are given of it for an
act there: its limit, and those of its rules that look only at the act. It
gives her no rule that reads the part, no row and no count. Claimed for
`Table.v3`. -/
def whatJudgesAWriterIsHersToLearn : Prop :=
  ∀ (l : Line) (a : Act),
    l.hersToLearn Table.v3 a.place =
      ((viewOf Table.v3 l.state a).limit,
       (viewOf Table.v3 l.state a).rules.filter Rule.actOnly)

end Machine.Laws
