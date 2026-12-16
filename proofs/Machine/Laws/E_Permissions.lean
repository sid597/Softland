import Machine.LawsDefs
import Machine.Reached
import Machine.NextAct

namespace Machine.Laws

/-! ## E. Permissions (laws 24 to 29, 50)

Run 4 (rule 4, K262): every statement is said of reached states
(`Machine/Reached.lean`), unless its comment names the words of its law that
speak of every state. Every statement is said of `Table.v5`, the table of
the fifth pass (the runner's reading, 21:25: `.v5` is not a restriction of
`.v3`, so nothing of `.v3` carries); a part that holds of every table takes
the table as a parameter. The next act at a reached line is `nextActAt`
(`Machine/NextAct.lean`). -/

/-- Law 24. "Passing a right to another person needs the right to give it,
which a permission carries or not." An act that is taken at a reached line
and gives or lends a right to a person comes from a right that its sender
holds and that carries the right to give. `noStartExceedsItsSource` says that
the new right is no wider; this says that the source may be passed on at all,
as it stands now: narrowed and capped up its chain (`rightNow`, laws 25, 26).
A lend to an agent (law 60) is not said here. Run 5 (D6, the sixth pass's
law 24): "a permission comes only from someone who holds it", and a person
holds what everyone holds (`Item.heldBy`), so the source is held by her or by
everyone; a give to everyone is `onlyAnOwnerGivesToEveryone`. Claimed for
`Table.v5`. -/
def passingARightToAPersonNeedsTheRightToGive : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, (st.kind = .given ∨ st.kind = .lent) → st.holder.isPerson = true →
      ∃ it q, it ∈ l.state.started ∧ st.src = some it.id ∧ it.id ∈ a.standsOn ∧
        it.heldBy a.sender.who = true ∧ stands l.state.started l.state.ended it.id = true ∧
        rightNow l.state.started it a.place = some q ∧ q.give = true

/-- Law 24 (sixth pass, 3rd line 7). "The right to give reaches named parties.
Giving to everyone is apart from it: until a permission can carry that, only an
owner gives to everyone." New in run 5 (D6). A give, a lend or a release to
everyone that is taken at a reached line comes from a live ownership of its
sender's own, which she names, and whose right now on the act's place carries
the right to give: a permission's right to give, however wide, does not reach
everyone. A lend passes a right as a give does (law 24's first statement reads
both), so a lend to everyone from a permission is the right to give reaching
everyone, which the law's words refuse (the breaker's break 1, run 5). Whether
an owner may lend to everyone the law does not say (the map's D6 refuses every
lend to everyone; row 1 for the ledger): this pins only that what is taken
comes from an owner, so it holds of a core that opens an owner's lend later.
Claimed for `Table.v5`. -/
def onlyAnOwnerGivesToEveryone : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, (st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release) →
      st.holder = .everyone →
      ∃ o q, o ∈ l.state.started ∧ st.src = some o.id ∧ o.id ∈ a.standsOn ∧
        o.kind = .ownership ∧ o.holder = a.sender.who ∧
        stands l.state.started l.state.ended o.id = true ∧
        rightNow l.state.started o a.place = some q ∧ q.give = true

/-- Laws 16, 25. "Agents, runs and stored reactions only borrow." An act that
is taken at a reached line gives a right, starts an ownership, hands a piece
of the policy and gives the right to make lanes only to a person; and what it
lends, a release among it, hangs on the id it comes from. So whatever an
agent, a run or a stored reaction holds falls with its source. Run 5 (D6,
law 24): a give may go to everyone, which reaches persons only
(`Item.heldBy`: agents, runs and stored reactions do not hold it), so a give
goes to a person or to everyone. Law 16 at the sixth pass: the base's first
acts are judged (D1), so the base's first ownership is among what this reads.
Run 5, stage 4, after neon (W6, checked in Lean: a judge that lets an agent
give a person, `hangs = false`, from the lend it borrows passed the
statement, and the give outlived the lend): law 25, "What a borrower passes
on is lent from her borrow", so what a give comes from does not hang; a
borrow is passed on only as a lend, and falls with it. Claimed for
`Table.v5`. -/
def agentsRunsAndReactionsOnlyBorrow : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts,
      (st.kind = .given → st.holder.isPerson = true ∨ st.holder = .everyone) ∧
      (st.kind = .given → ∀ g x, st.src = some g → find l.state.started g = some x →
        x.hangs = false) ∧
      ((st.kind = .ownership ∨ st.kind = .hand ∨ st.kind = .maker) →
        st.holder.isPerson = true) ∧
      ((st.kind = .lent ∨ st.kind = .release) → st.hangs = true ∧ st.src.isSome = true)

/-- Law 28. "An owner sees, writes and can give on every part of her lane, and
sees every permission in it." In a reached line, while her ownership stands,
it gives her see, write and the right to give on every part; she may see
every part; and she sees every permission of the line. That one owner alone
gives from her ownership is the table's default (law 52):
`Table.v5.ownerGive = .one`. Run 3 said it of well-made states and set aside
a narrowing that names an ownership; a reached line holds none, since no
taken act starts one (`payloadOk`), so the hypothesis is gone. Run 4,
after the break (fable, checked in Lean: `rightOn` of an ownership is every
right on every part in any state, so the clause said nothing of the line):
what it gives is read as the gate reads it, `rightNow` at the line. Claimed
for `Table.v5`. -/
def anOwnerHoldsEveryPartOfHerLane : Prop :=
  Table.v5.ownerGive = .one ∧
  ∀ (b : BaseRecord) (l : Line) (o : Item) (p n : Nat),
    (ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l) →
    o ∈ l.state.started → o.kind = .ownership →
    o.holder = .person p → stands l.state.started l.state.ended o.id = true →
    rightNow l.state.started o (.part n) = some ⟨n, true, true, true⟩ ∧
    maySee l.state (.person p) (.part n) = true ∧
    ∀ it ∈ l.state.started,
      (it.kind = .given ∨ it.kind = .lent ∨ it.kind = .release) →
        it ∈ l.rightsSeenBy (.person p)

/-- Law 28. "A permission can be ended by its holder, by its giver while the
permission she gave it from still stands, by a lender above it and, if it is
an ordinary one, by any one owner." An act that is taken at a reached line and
ends a permission is sent by its holder; or, for a give, by the holder of the
permission it was given from, which she names and which still stands; or by a
holder of something it hangs on, at any depth, which she names and which still
stands (a lender whose lend has ended ends nothing); or by someone who stands
on a live ownership of her own. That each of the four can is
`eachOfTheFourCanEndAPermission`. `nothingLentEndsItsSource` says less: it
lets a giver end a give after her own permission has ended. Run 3's pending
marks are settled: law 52 lists "end an ordinary permission" among one
owner's defaults, and law 59 says an act names what it stands on (P18).
Run 5 (D6): "its giver" is the giver the line keeps (`it.giver`, law 26),
who held what she gave from, alone or as one of everyone (`Item.heldBy`);
holding a give everyone holds does not make her the giver of what another
gave from it. Run 5 (D7): a taken act also ends what it used up, which it
does not name; a use is not law 28's end (laws 26, 29: a cover of one exact
act lets that act through once), so the second half says that a permission
the step ends and the act does not name is a cover of this one act, which the
act stands on or which sits above what it stands on: nothing else ends a
permission unnamed. Claimed for `Table.v5`. -/
def aPermissionIsEndedByOneOfFour : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (e : Id) (it : Item),
    nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken → find l.state.started e = some it →
    it.kind.isRight = true →
    (e ∈ a.ends →
      it.holder = a.sender.who ∨
      (it.kind = .given ∧ it.giver = some a.sender.who ∧ ∃ g x, it.src = some g ∧
        g ∈ a.standsOn ∧ find l.state.started g = some x ∧
        x.heldBy a.sender.who = true ∧ stands l.state.started l.state.ended g = true) ∨
      (∃ j ∈ ancestors l.state.started true (l.state.started.length + 1) e, j ∈ a.standsOn ∧
        stands l.state.started l.state.ended j = true ∧
        ∃ x, find l.state.started j = some x ∧ x.holder = a.sender.who) ∨
      ownsLive l.state a) ∧
    (e ∉ a.ends → e ∉ l.state.ended → e ∈ (step Table.v5 b l.state a).1.ended →
      (e ∈ a.standsOn ∨
        ∃ i ∈ a.standsOn, e ∈ ancestors l.state.started true (l.state.started.length + 1) i) ∧
      ∃ r p d, rightNow l.state.started it a.place = some r ∧ r.covers = .exact p d ∧
        r.reaches (Table.v5.idsOf a) = true)

/-- Law 28. "A permission can be ended by its holder, by its giver while the
permission she gave it from still stands, by a lender above it and, if it is an
ordinary one, by any one owner." The other half of
`aPermissionIsEndedByOneOfFour`: in a reached state, an end of a give or a
lend sent by any of the four, standing on what makes her one of them, is
backed, and she sees it as the judge reads it ("the same four can see it"):
`judge` answers an end of an item its sender does not see (`seesItem`) as an
id that is not there (`hiddenIsMissing`, law 59), so a giver who could not see
what she gave could not end it. What else the judge asks of the act (the rest
of live, the refusers) is not this law's. Run 4, after neon (break 16, checked
in Lean): it ended at `endBacked`, and a judge whose `seesItem` dropped the
giver's line refused every giver's end while the statement stood. Run 5
(D13): the judge now reads what an act may name from the ids it names
(`namesSee`), not `seesItem`, so the see half is said of `namesSee`. Run 5
(D6): the giver is the one the line keeps (`it.giver`), who held what she gave
from, alone or as one of everyone (`Item.heldBy`). Run 5, stage 4, after
neon (W7, checked in Lean: an `endBacked` that refused every end of a release
passed the statement): a release is a permission and is lent (law 45), so it
is read with the give and the lend, as `aPermissionIsEndedByOneOfFour` reads
it. Claimed for `Table.v5`. -/
def eachOfTheFourCanEndAPermission : Prop :=
  ∀ (s : State) (a : Act) (sent : List Sent) (now : Stamp) (e : Id) (it : Item),
    Reached Table.v5 s → find s.started e = some it →
    (it.kind = .given ∨ it.kind = .lent ∨ it.kind = .release) →
    (it.holder = a.sender.who ∨
      (it.kind = .given ∧ it.giver = some a.sender.who ∧ ∃ g x, it.src = some g ∧
        g ∈ a.standsOn ∧ find s.started g = some x ∧ x.heldBy a.sender.who = true ∧
        stands s.started s.ended g = true) ∨
      (∃ j ∈ ancestors s.started true (s.started.length + 1) e, j ∈ a.standsOn ∧
        stands s.started s.ended j = true ∧
        ∃ x, find s.started j = some x ∧ x.holder = a.sender.who) ∨
      ownsLive s a) →
    endBacked Table.v5 a s.started sent s.ended now e = true ∧
      namesSee s a it = true

/-- Law 28. "The same four can see it." Whoever ends a permission could see
it: at a reached line, the permission that a taken act ends is among those its
sender may see. It ties the judge to the read `Line.rightsSeenBy`. Claimed for
`Table.v5`. -/
def whoMayEndAPermissionMaySeeIt : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (e : Id) (it : Item),
    nextActAt Table.v5 b l a → judge Table.v5 b l.state a = .taken → e ∈ a.ends →
    find l.state.started e = some it → it.kind.isRight = true →
    it ∈ l.rightsSeenBy a.sender.who

/-- Law 28. "The same four can see it." In a reached line, a party sees a
permission exactly when she is one of the four who may end it: she holds it;
or it does not hang (a give) and she holds the permission it was given from,
which still stands; or she holds something it hangs on, at any depth, which
still stands; or she holds an ownership of the line that is not ended. Nobody
else sees it. It says what the read `Line.rightsSeenBy` gives. Run 3 said it
of every line; the law speaks of a lane's permissions, so it is said of
reached lines (K262). Run 5 (D6): a person holds what everyone holds
(`Item.heldBy`), and sees it; the giver is the one the line keeps
(`it.giver`), so holding a give everyone holds shows her none of what others
gave from it. Claimed for `Table.v5`. -/
def aPermissionIsSeenByTheSameFour : Prop :=
  ∀ (b : BaseRecord) (l : Line) (who : Party) (it : Item),
    (ReachedBase Table.v5 b l ∨ ReachedLane Table.v5 b l) →
    (it ∈ l.rightsSeenBy who ↔
      (it ∈ l.state.started ∧ (it.kind = .given ∨ it.kind = .lent ∨ it.kind = .release) ∧
        (it.heldBy who = true ∨
          (it.hangs = false ∧ it.giver = some who ∧ ∃ g x, it.src = some g ∧
            find l.state.started g = some x ∧ x.heldBy who = true ∧
            stands l.state.started l.state.ended g = true) ∨
          (∃ j ∈ ancestors l.state.started true (l.state.started.length + 1) it.id,
            stands l.state.started l.state.ended j = true ∧
            ∃ x, find l.state.started j = some x ∧ x.holder = who) ∨
          (∃ o ∈ l.state.started, o.kind = .ownership ∧ o.holder = who ∧
            o.id ∉ l.state.ended))))

/-- Law 28. "An ownership is ended only by an owner act." An act that is taken
at a reached line and ends an ownership says an owner state in which that
ownership holds no seat. That such an act takes T, or rests on silence, is
`anActThatTakesTPassesInOneWay`. Claimed for `Table.v5`. -/
def anOwnershipIsEndedOnlyByAnOwnerAct : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (e : Id) (it : Item),
    nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken → e ∈ a.ends → find l.state.started e = some it →
    it.kind = .ownership →
    ∃ os, startsState a = some os ∧ ∀ seat ∈ os.seats, seat.id ≠ e

/-- Law 29. "See and write are separate rights, per part. What a permission
covers is one value: a part by default, and one exact act is one value of
it." Three parts. (1) In a reached state a give or a lend sits on the part its
right is on (run 3 said it of every state reached from one where it held;
`Reached` replaces that start). (2) A permission gives, on the one part it
names, the rights it says and no other, and on no other place anything: see
without write, and write without see, as it says; nothing but an ownership
and a permission gives a right, a release none. This reads one item alone
(`rightOn`), so it is said of every item: the law's "a permission covers"
names no state. What an ownership gives is `anOwnerHoldsEveryPartOfHerLane`.
(3) K266 (laws 29, 54): a cover of one exact act covers that act, as the gate
reads it under whatever ids the table makes (`Table.idsOf`), and no other:
it reaches an act exactly when that act, as the gate reads it, says the same
(its content). Run 4, after the break (fable, checked in Lean: the first
half alone holds of a digest that is one value for every content). This
holds of every table, so the table is a parameter. (1) is claimed for
`Table.v5`. -/
def aPermissionIsOnOnePartAndGivesWhatItSays : Prop :=
  (∀ (s : State), Reached Table.v5 s →
    ∀ it ∈ s.started, (it.kind = .given ∨ it.kind = .lent) →
      ∀ q, it.payload = .body (.right q) → it.place = .part q.part) ∧
  (∀ (it : Item) (pl : Place) (q : Right), it.kind ≠ .ownership →
    (rightOn it pl = some q ↔
      ((it.kind = .given ∨ it.kind = .lent) ∧ it.payload = .body (.right q) ∧
        pl = .part q.part))) ∧
  ∀ (t : Table) (r : Right) (x y : Act),
    r.covers = Covers.act (contentOf (t.idsOf x)) →
    (r.reaches (t.idsOf y) = true ↔ contentOf (t.idsOf y) = contentOf (t.idsOf x))

/-- Laws 26, 54 (fifth pass, R2). "Every permission ... has its own id (made
as law 54 says), and keeps the name of who gave it and the id of the
permission it was given from and, when it is lent, the id of the permission
it is lent from." At a reached line, where an act is answered as taken, the
`k`-th thing it starts, a permission (a give, a lend, a release to a stored
reaction, a hand), is kept under the id made from the act's id and `k`
(`itemId`), whatever id the act wrote; no item of the line held that id
before; and it is kept with its sender as giver, a give or a hand with the id
it was given from and no lent from, a lend or a release (each lent: it hangs)
with the id it is lent from (what a lend keeps as given from is not said: Q11
row 4). The act is the line's answer, not the judge's alone, since the line
reads its record first (law 54). Run 4, after neon (break 17, checked in
Lean): it said a give and a lend only, and a step that kept a release or a
hand with no giver and nothing it came from stood. An ownership (law 26: "an
ownership among them") is not said here: the core keeps none as given by
anyone, and who gives an ownership (the maker, or T of the owners) is a
reading left to the arbiter. Claimed for `Table.v5`. -/
def aPermissionKeepsWhoGaveItAndWhatFrom : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    l.answer Table.v5 b a = .judged .taken →
    ∀ (k : Nat) (st : Start), a.starts[k]? = some st →
      (st.kind = .given ∨ st.kind = .lent ∨ st.kind = .release ∨ st.kind = .hand) →
      (∀ x ∈ l.state.started, x.id ≠ itemId a.id k) ∧
      ∃ it ∈ (l.step Table.v5 b a).state.started, it.id = itemId a.id k ∧
        it.kind = st.kind ∧ it.giver = some a.sender.who ∧
        ((st.kind = .given ∨ st.kind = .hand) → it.givenFrom = st.src ∧ it.lentFrom = none) ∧
        ((st.kind = .lent ∨ st.kind = .release) → it.lentFrom = st.src)

/-- Laws 25, 26 (Q11 row 5). "Narrowing is not ending: a narrowed permission
keeps its id, and what was lent from it stays, capped to what is left." A taken
act at a reached line that narrows a give or a lend `i` once, which was not
ended and which it does not end, leaves `i` not ended, and every lend below
`i` that was not ended and that it does not end stays not ended; `i`, and
every lend that hangs on it at any depth, gives now no right the narrowing
does not leave, in its flags and in what it covers (law 29: a part narrowed
to one exact act covers that act alone); and no item gives, on any place, a
flag or a cover it did not give before the act (a narrowing never widens).
Run 3's faults here (a later narrowing widening back, `Right.meet` keeping
the first cover) are the core's, mended in edition 3 (C9). "Keeps its id" is
law 26's, so it is said of `Table.v5`, where ids are made (law 54). Run 4,
after the break (fable, checked in Lean): a narrowing whose right does not
meet what it narrows is taken and leaves no flag, and `Right.meet` keeps the
old cover; a right that gives nothing covers nothing, so the cover halves are
said of a right with a flag left. -/
def aNarrowingKeepsTheIdAndCapsWhatWasLent : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act) (st : Start) (i : Id) (y : Item) (q : Right),
    nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken → st ∈ a.starts → st.kind = .narrowing →
    st.src = some i → st.payload = .body (.right q) → i ∉ l.state.ended → i ∉ a.ends →
    find l.state.started i = some y → (y.kind = .given ∨ y.kind = .lent) →
    (a.starts.filter (fun x => x.kind == .narrowing && x.src == some i)).length = 1 →
    i ∉ (step Table.v5 b l.state a).1.ended ∧
    (∀ x ∈ l.state.started, hangsUnder l.state.started x.id i = true → x.id ∉ l.state.ended →
      x.id ∉ a.ends → x.id ∉ (step Table.v5 b l.state a).1.ended) ∧
    (∀ x ∈ l.state.started, ∀ pl r r', rightNow l.state.started x pl = some r →
      rightNow (step Table.v5 b l.state a).1.started x pl = some r' →
        (r'.see = true → r.see = true) ∧ (r'.write = true → r.write = true) ∧
        (r'.give = true → r.give = true) ∧
        ((r'.see || r'.write || r'.give) = true → r'.covers.within r.covers = true)) ∧
    ∀ x ∈ (step Table.v5 b l.state a).1.started,
      (x.id = i ∨ hangsUnder (step Table.v5 b l.state a).1.started x.id i = true) →
      ∀ pl r, rightNow (step Table.v5 b l.state a).1.started x pl = some r →
        (r.see = true → q.see = true) ∧ (r.write = true → q.write = true) ∧
        (r.give = true → q.give = true) ∧
        ((r.see || r.write || r.give) = true → r.covers.within q.covers = true)

/-- Laws 25, 29, 35. Who may see: in a reached state, a party may see a place
exactly when she holds a right that carries see on it and that still stands:
an ownership or a permission of her own, started and not ended, up its chain;
that no narrowing of it took see away ("capped to what is left", law 26: every
narrowing, not the latest); and capped by what each permission above it, as
narrowed, still gives there (law 25); and whose see covers the whole part, not
one exact act in it (law 29), nor was narrowed to one. It is what "may see"
means in every statement here, so it is said once. Run 3's faults here (the
latest narrowing alone; see on one exact act reading the whole part) are the
core's, mended in edition 3 (C9). K266: see on one exact act shows that act,
its id among it (law 54), and not its part; the core has no read of one
exact act, so that half is a line of R4/next-edition.md, not a clause here.
Run 3 said it of every state; a hand-made state can hold a narrowing on
another part, which no taken act starts, so it is said of reached states
(K262). Run 4, after the break (fable, checked in Lean): a taken narrowing
sits on the permission's part and may name a right of another part, which
leaves nothing; so each narrowing's right covers the whole of the part it
narrows (`.part q.part`), and so does each right above it. Run 5 (D6, laws
24, 25): a right she holds is hers or everyone's, and what everyone holds
reaches persons only (`Item.heldBy`): an agent, a run or a stored reaction
only borrows. Claimed for `Table.v5`. -/
def whoMaySee : Prop :=
  ∀ (s : State) (who : Party) (pl : Place), Reached Table.v5 s →
    (maySee s who pl = true ↔
      ∃ it ∈ s.started, it.heldBy who = true ∧ stands s.started s.ended it.id = true ∧
        ∃ q, rightOn it pl = some q ∧ q.see = true ∧ q.covers = .part q.part ∧
          (∀ n ∈ s.started, n.kind = .narrowing → n.src = some it.id →
            ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = .part q.part) ∧
          ∀ j ∈ ancestors s.started true (s.started.length + 1) it.id, ∀ y,
            find s.started j = some y → ∀ yr, rightOn y pl = some yr →
              yr.see = true ∧ yr.covers = .part yr.part ∧
              ∀ n ∈ s.started, n.kind = .narrowing → n.src = some j →
                ∀ x, n.payload = .body (.right x) → x.see = true ∧ x.covers = .part yr.part)

/-- Law 29, with 59. "See and write are separate rights, per part. What a
permission covers is one value: a part by default, and one exact act is one
value of it." A row that is taken at a reached line comes from a live right
that its sender holds and names (law 59: "an act names the ids of what it
stands on"), and that carries write now (narrowed and capped) on the act's own
part and covers this act: the whole part, or this exact act. In a draft lane
it may instead come from the standing the base lends it there (laws 3, 55),
which it names (law 59). Run 3's fault (a draft write naming no id taken) is
the core's, mended in edition 3 (C3); the pending mark P18 is settled by
law 59. See does not back a write, and a right on another part backs nothing
here. That a writer with no see reads nothing of the part is
`aPartIsServedWholeToThoseWhoMaySeeIt`. Run 4, after the break (fable,
checked in Lean): "covers this act" is the act as the gate reads it
(`Table.v5.idsOf a`, law 54), not as sent with ids of its own. Run 4, after
neon (break 7, checked in Lean): the draft's standing is an id of the base
"which the lane has not started" (C3); without it a core that let an ended
lane item through under a base id that shares its number passed. Claimed for
`Table.v5`. -/
def aWriteNeedsTheRightToWrite : Prop :=
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, st.kind = .row →
      (∃ it q, it ∈ l.state.started ∧ st.src = some it.id ∧ it.id ∈ a.standsOn ∧
        it.holder = a.sender.who ∧ stands l.state.started l.state.ended it.id = true ∧
        rightNow l.state.started it a.place = some q ∧ q.write = true ∧
        q.reaches (Table.v5.idsOf a) = true) ∨
      (∃ i, st.src = some i ∧ i ∈ a.standsOn ∧ find l.state.started i = none ∧
        i ∈ draftStanding (b.at (judgingPoint Table.v5 l.state a).base) l.state a)

/-- Laws 50, 52. "Any one owner sets the lane's limits"; "by default one owner
alone can write the lane's settings and limits, set and lift stored rules".
An act that is taken at a reached line and sets a rule, a limit or a setting
is sent by someone who stands on a live ownership of her own (law 59: she
names it). Nobody who only holds a permission sets one. And one owner is
enough: the table's default for each of the three is one owner, not T. Run
3's pending marks are settled: law 52 now holds the list of one owner's
defaults, and law 59 says an act names what it stands on (P18). Run 3 said it
of a lane's run from its empty line; `Reached` holds that and the base.
Claimed for `Table.v5`. -/
def onlyAnOwnerSetsARuleALimitOrASetting : Prop :=
  ((Table.v5.entry .rule).startedBy = .oneOwner ∧ (Table.v5.entry .limit).startedBy = .oneOwner ∧
    (Table.v5.entry .setting).startedBy = .oneOwner) ∧
  ∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
    judge Table.v5 b l.state a = .taken →
    ∀ st ∈ a.starts, (st.kind = .rule ∨ st.kind = .limit ∨ st.kind = .setting) →
      ownsLive l.state a

end Machine.Laws
