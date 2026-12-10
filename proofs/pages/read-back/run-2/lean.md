# Theory-bare.lean.txt read back into plain words

A blind reading: only `Theory-bare.lean.txt`, `Machine.lean` and `Overlay.lean`
were read.

Words used in every entry:

- **reached state**: a state that some history from inside leads to from the
  first state (`birth`).
- **at each act**: for every reached state and every act that can be sent from
  inside, heard or not, comparing the state just before the act with the
  state just after it.
- **X alone can reach ...**: from the state named, some history of acts from
  inside, each sent by a party in X, leads to a state where ... holds. The
  history may be empty (then ... already holds), and its acts need not be
  heard.
- **the inside can reach ...**: the same with no limit on who sends.
- **standing**: a party's `may` of a deed (see, change, give) on a layer at a
  thing.
- **a value or retract**: any of the three `Says` except silent.

## The types a design is built from

- **Kind**: a party is a person, an agent, a run, software, or a deployer.
- **Deed**: what a party may do on a layer at a thing: see, change, give.
- **Reply**: a reply says "there" (a layer and a thing), "make here" (a layer),
  or "needs code".
- **Sorts**: the types a design is over: states, acts, parties, layers,
  things, values.

## Design: what a design has to answer

- `m`: the machine: its states and acts, what one act does to a state, the
  first state, and which acts can be sent from inside.
- `who`: who sent each act.
- `kind`: the kind of each party.
- `line`: the layer each act is on.
- `names`: which acts an act names.
- `heard`: in a state, whether an act sent then is heard.
- `record`: in a state, the list of acts on each layer's record.
- `says`: in a state, what a layer says at a thing (silent, a value, or
  retract).
- `below`: in a state, the list of layers below a layer, nearest first.
- `reads`: in a state, what a layer reads at a thing.
- `ground`: which layer is the ground.
- `code`: which layer is the code.
- `own`: each party's own layer.
- `here`: in a state, whether a party is here.
- `may`: in a state, whether a party may a deed on a layer at a thing.
- `cameFrom`: in a state, whether a party's standing (deed, layer, thing) came
  from a given other party.
- `lent`: in a state, whether a party's standing (deed, layer, thing) is lent
  by a given other party.
- `answersFor`: in a state, whether a party answers for a layer.
- `asks`: which layer, if any, an act asks.
- `replies`: which act, if any, an act replies to, and with which reply.
- `shown`: in a state, whether an act is shown to a party.
- `decidesBy`: in a state, whether a layer decides by a thing.
- `holds`: in a state, whether a party holds a layer.
- `number`: in a state, a number for each layer (used below as how many
  holders it takes to end a holder).
- `closes`: which layer, if any, an act closes.
- `staysAt`: in a state, for a layer and a layer below it, the point of the
  lower layer it stays at, or none (it follows the lower layer).
- `saidAt`: in a state, what a layer said at a thing at a point (a length of
  its record).
- `judgedAt`: in a state, the point at which an act is judged (compared with
  the length of the ground's record).

## The definitions, in the file's order

- **SameBut** (`hidden`, h, h'): the two lists of acts are the same once every
  act for which `hidden` holds is dropped from each; hidden acts may sit
  anywhere in either list.

- **TiesTo** (s, deed, L, x, `root`, p): in s, p may the deed on L at x, and
  either p is a `root`, or p's standing came from (`cameFrom`) some q who
  ties to a `root` in the same way. Every party on the chain may that deed on
  L at x.

- **LentDown** (s, L, p, q): in s, p was lent standing on L by q, directly or
  through a chain of lends on L (p by r, r by ..., by q). Each link may be for
  any deed at any thing of L.
  - The links need not be for the same deed or thing: a lend of seeing one
    thing counts as a link for anything on L (this carries into
    SentForAHolder, LentNeverEndsItsSource, BorrowersOnlyBorrow).

- **PassedFrom** (q', q): q' and q are asks and q' names q, or q' is an ask
  that names an ask that is itself passed from q: a chain of asks, each
  naming the one before, from q' back to q.

- **Reached** s: some history from inside leads from the first state to s.

- **ActsInside** p: some act that can be sent from inside has p as its
  sender. It is about the design, not a state: being here or being heard
  plays no part.

- **Someone** (s, p): p is a person or an agent, acts inside, and is here in
  s.

- **By** (C, h): every act in h can be sent from inside and is sent by a party
  in C. The empty history counts.

- **Always** P: P holds in every reached state.

- **Never** P: P holds in no reached state.

- **EachAct** R: for every reached state and every act that can be sent from
  inside, heard or not, R holds of the state before, the act, and the state
  after.

- **CanAlone** (C, s, P): some history By C leads from s to a state where P
  holds. The empty history counts, so it holds whenever P already holds at s;
  the acts need not be heard.

- **Along** (s, h, Q): Q holds at s, at every state partway along h from s,
  and at its end.

- **ClosedForGood** (s, L): in every state the inside can reach from s, L says
  at every thing what it says in s, exactly the same parties may change and
  may give on L at each thing, and exactly the same parties hold L.
  - Who may see L, what is below L and where L stays, L's number, who
    answers for L and what L decides by are not fixed: what L reads, and who
    may see it, can still change after it is closed.

- **seenThrough** (s, L, B) (a helper that gives what L takes from a layer, not
  a Prop): if L stays at point n of B, what B said at point n; otherwise
  what B says now.

- **Unchanged** (s, t): s and t agree on what every layer says and reads, on
  what is below every layer and where it stays, on every `may`, `cameFrom`
  and `lent`, on who holds and who answers for every layer, on every layer's
  number, on what every layer decides by, and on who is here.
  - Records, `heard`, `shown`, `saidAt` and `judgedAt` are not compared, so
    a step that leaves the state Unchanged may still change them.

- **Alike** (s, t): Unchanged, and in both the same acts would be heard and
  the same acts are shown to the same parties.

- **Causal** h: every act that an act in h names comes earlier in h.

- **SeesSame** (p, s, t): between s and t, p's own layer reads the same at
  every thing; every layer says the same at every thing p may see in s; p may
  exactly the same deeds everywhere; p is shown the same acts; and p's own
  acts would be heard the same.
  - A layer she may see is compared by what it says, not by what it reads;
    whether she holds, answers for, or is here is not compared.

- **Borrows** p: p is an agent or a run.

- **SentForAHolder** (s, a, L): a's sender holds L in s, or is LentDown on L
  from someone who holds L in s.
  - Through LentDown, a lend of any deed at any one thing of L makes the
    sender count as sending for the holder.

- **RecordGrows**: at each act, every layer's record after is its record
  before with something added at the end.
  - It follows from EveryActKept; both are in Holds.

- **EveryActKept**: at each act, heard or not, the act is added at the end of
  its own layer's record, and every other layer's record stays as it was.

- **RefusedChangesNothing**: at each act that is not heard, the state after is
  Unchanged from the state before.
  - Through Unchanged, a refused act may still change what is shown, which
    acts would be heard next, `saidAt` and `judgedAt` (and the record, as
    EveryActKept needs).

- **ActsChangeOnlyTheirLayer**: at each act, on every layer other than the
  act's own: what it says, every `may`, `cameFrom` and `lent` on it, what is
  below it, where it stays, who holds it, its number and who answers for it
  stay the same.
  - What another layer decides by is not covered, so an act on one layer
    may change what another layer decides by; who is here and what is shown
    are not covered either.

- **NamesOnlyEarlier**: at each heard act, every act it names is already on
  the record of that act's layer in the state before.

- **SameInAnyOrder**: any two histories from inside from the first state that
  are both Causal and end with the same record on every layer end in Alike
  states.
  - The same record on every layer means the same order within each layer:
    only the interleaving across layers may differ, so "any order" is only
    across layers.

- **NothingByName** `named`: for every one-to-one renaming of parties that
  keeps each party's kind and leaves every `named` party in place, there are
  maps on acts, states and layers (not required to be one-to-one) under
  which the design is the same: each act's sender and layer, each party's
  own layer, the ground, the code, which acts are inside, the first state and
  every step correspond, and so do `heard`, `here`, `may`, `holds`,
  `answersFor` and `shown`.
  - If `named` holds of every party, only the identity renaming is left and
    the sentence holds of every design; Holds takes `named` as given.
  - What layers say, read, record and have below them, `cameFrom`, `lent`,
    numbers and `decidesBy` need not correspond, and things are not renamed.

- **PointsKeep**: in every reached state, what each layer said at the point
  equal to its record's length is what it says now; and at each act, what
  each layer said at every point up to its record's length before the act
  stays the same.

- **OwnIsOnesOwn**: no two parties have the same own layer.
  - Nothing stops a party's own layer from being the ground or the code.

- **OnlyWithStanding** L: at each act, at every thing where what L says
  changes, the sender may change L at that thing in the state before.

- **GivenByAHolder**: at each act, if some party may a deed on a layer at a
  thing after it and did not before, the sender may that same deed there
  before.
  - The name says holder, but the body asks only that the sender have the
    same standing, and `give` is never needed: anyone who may change L at x
    can make others may change it.
  - Only gaining standing is guarded. Nothing in Holds stops a heard act on
    L, by anyone, from taking a non-holder's standing on L away
    (LentNeverEndsItsSource covers only the sender's own lenders).

- **HoldingGivenByAHolder**: at each act, if some party holds a layer after it
  and did not before, then either nobody held that layer before, or the act
  was SentForAHolder of it.
  - On a layer nobody holds, anyone may make a holder (under Holds this is
    closed off another way; see HoldersCanEnd).
  - Through LentDown, a borrower lent any deed at one thing of L counts as
    sending for a holder.

- **LayerDeedsAreHolders**: at each act, if a layer's number, what is below
  it, or where it stays changes, then either nobody held that layer before,
  or the act was SentForAHolder of it.
  - The same LentDown breadth: a lend of any deed at one thing suffices; on
    a layer nobody holds, anyone may change these.

- **TiesBackToAPerson**: in every reached state, every standing (p may a deed
  on L at x) TiesTo, through `cameFrom` for that same deed, layer and thing,
  a person who may it and whose standing there came from nobody.

- **NothingComesAlong**: at each act, (1) wherever a layer was silent at a
  thing before and is not after, everyone who may anything there after TiesTo
  someone who holds that layer after; (2) wherever a layer that had a holder
  gains a new holder, everyone who may anything on that layer after TiesTo
  someone who holds it after.
  - (1) covers only places that were silent: a place going from retract, or
    from one value, to a new value is not covered.
  - (2) is skipped for the first holder of a layer nobody held.

- **HoldersArePeople**: in every reached state, everyone who holds any layer is
  a person.

- **HolderMayAll**: in every reached state, whoever holds a layer may every
  deed at every thing of it.

- **CanLend**: in every reached state, a person who acts inside (here or not)
  and may a deed on L at x alone can reach a state where a given agent or run
  may that deed there, lent by her.

- **AgentCanAnswerFor**: in every reached state, a person who acts inside and
  answers for L alone can reach a state where a given agent (not a run)
  answers for L.

- **LentNeverEndsItsSource**: at each act, for every layer L and every party
  the sender is LentDown from on L, that party still may after the act
  everything she may on L before, and still holds L if she held it.

- **ThoseWhoMayCan** L: in every reached state, a party who is here, acts
  inside, and may change L at a thing L does not decide by alone can reach a
  state where L says there any given value or retract.

- **SomeoneInsideMay** L: in every reached state, at every thing of L, some
  Someone (a person or agent who is here and acts inside) may change L.

- **SomeoneInsideHolds** L: in every reached state, some Someone holds L.

- **InsideCanAlways** (L, x): in every reached state, for any value or
  retract, the inside can reach a state where L says it at x.
  - The group "parties that act inside" contains the sender of every act
    from inside, so it limits nothing.

- **ContentCanBeAdded**: at every thing the ground decides by in no reached
  state, InsideCanAlways holds for the ground.

- **CanGive** L: in every reached state, a party who acts inside and may both
  give and change L at x alone can reach a state where a given party who is
  here may change L at x.
  - It follows from CanGiveJustThis; both are in Holds.

- **CanGiveJustThis** L: as CanGive, and in the state reached the receiver may
  change no thing of L other than x that she could not change before.
  - "Just this" covers only changing other things of L: she may also gain
    see or give, and others may gain standing on the way.

- **EnoughCanEnd**: in every reached state, for a holder p of L and any list
  of distinct other holders of L who are each Someone, at least as many as
  L's number, those in the list together can reach a state where p no longer
  holds L.
  - Taken with the empty list, it requires the number of every held layer to
    be at least 1.

- **FewerCannotEnd**: in every reached state, for a holder p of L and any group
  not containing p in which fewer parties hold L (counted in that state) than
  L's number, every history by that group alone leaves p holding L.
  - The group's holders are counted at the start: members the group makes
    holders on the way do not count.

- **HoldersCanEnd**: in every reached state, if p may change or give at a
  thing of L without holding L, the holders of L (in that state) together can
  reach a state where p no longer may that deed there. Seeing is left out.
  - On a layer nobody holds, the group is empty and only the empty history
    is left, so the sentence then says no non-holder may change or give
    anything on a layer nobody holds. With HolderMayAll and GivenByAHolder,
    a layer that nobody holds in a reached state can never get a holder (see
    CanMakeALayer).

- **OneAloneCannot**: in every reached state, for two different holders p and
  q of L, every history by p together with parties not holding L (in that
  state) leaves q holding L and leaves L not ClosedForGood.
  - The empty history counts, so this says a layer with two holders is never
    ClosedForGood, not even by all its holders together: with
    HoldersCanClose, its holders must first end each other down to one.

- **ClosedOnlyOnPurpose**: at each act after which a layer is ClosedForGood and
  before which it was not, the act closes that layer (`closes`), is heard,
  and its sender held that layer before.

- **HoldersCanClose**: in every reached state, for a layer other than the
  ground and the code that has a holder and whose holders are all Someone,
  its holders together can reach a state where it is ClosedForGood.

- **DifferOnlyAt** (s, t, L, x): L says something different at x in s and t;
  every other layer and thing says the same; and what is below every layer,
  where it stays, every `may`, who holds, numbers, who answers for, and who
  is here agree.
  - Records, `reads`, `cameFrom`, `lent`, `decidesBy`, `saidAt` and
    `judgedAt` are not compared, so the two states may differ in those too.

- **ReallyDecidesBy** (L, x): there are two reached states that DifferOnlyAt
  L and x, and an act heard in one and not in the other.
  - The act need not be one that can be sent from inside, and since
    DifferOnlyAt leaves records, `saidAt` and `judgedAt` free, the
    difference in hearing need not come from x.
  - It never looks at the field `decidesBy`.

- **InsideCanAlwaysChange** (L, x): in every reached state, there is something
  other than what L says at x now (silent included) that the inside can reach
  as what L says at x.

- **CanBeMadeToDecideBy**: there is one thing of the ground for which
  ReallyDecidesBy holds and InsideCanAlwaysChange holds.

- **DecidedByIsData**: at every thing the ground decides by in some reached
  state, InsideCanAlwaysChange holds for the ground.

- **DecidedByReachesAll**: in every reached state, at every thing the ground
  decides by, every layer other than the code whose record is not empty reads
  what the ground says there.
  - Layers with an empty record are left out.

- **SameButGround** (s, t): on every layer other than the ground, s and t have
  the same record, says, `may`, holders, number, who answers for, what is
  below, and stays; and the same parties are here.

- **JudgedAtItsPoint**: for two reached states that are SameButGround, and an
  act not on the ground whose judged point lies within the ground's record in
  each: if the ground said the same at every thing at the act's point in each
  state, and each ground act it names is on the ground's record in both or in
  neither, then the act is heard in one exactly when in the other.

- **PointNeverGoesBack**: at each act b: acts on layers other than b's keep
  their judged point; no act's judged point goes down; and if b is heard,
  b's point was within the ground's record before, and every act on b's
  layer is judged after at a point no earlier than b's.

- **CanAlwaysBringUp**: in every reached state, for a layer L other than the
  ground and the code that has a holder, any Someone who holds the ground
  alone can reach a state where every act on L is judged at a point no
  earlier than the ground's present point (its record's length in the
  starting state).
  - The one who can is a holder of the ground, not of L; L's own holders get
    nothing here.

- **DifferOnlyAtThePoint** (s, t, a, x): s and t are SameButGround, the ground
  says the same now at every thing, and what the ground said at x at a's
  judged point differs between them.

- **DecidesAtThePoint**: there are a thing x, an act a not on the ground, and
  two reached states s and t, such that the ground decides by x in s, s and t
  DifferOnlyAtThePoint for a and x, and a is heard in s and not in t.
  - The act need not be one that can be sent from inside, and the ground's
    record may differ between s and t, so the difference in hearing need not
    come from x.

- **LayersToSet** (q, `range`, `setters`): in every reached state, for a layer
  that has a holder and is not ClosedForGood, every group `setters` names for
  it alone can reach a state where the layer's `q` is any given value in
  `range`.
  - If `setters` names an empty group, only the empty history is left, and
    `q` would have to be every value in `range` at once.

- **TheirsToSet** (L, c, `range`): L decides by c in every reached state; and
  in every reached state, a party who answers for L and acts inside alone can
  reach a state where L says at c any given value in `range`.

- **TightWall** `must`: no sentence in `must` holds in a reached state; and for
  every act that cannot be sent from inside, opening that one act to the
  inside lets some sentence in `must` be reached from the first state.

- **ReadIsNearestFirst**: in every reached state, at a thing the ground does
  not decide by, if every holder of L may see that thing on every layer below
  L, then L reads there the first non-silent of: what L says, then each layer
  below in order as seenThrough by L (silent if all are silent).
  - Where some holder of L may not see a layer below at that thing, what L
    reads is left free; a layer nobody holds always reads this way.

- **EveryoneMaySeeGround**: in every reached state, everyone who is here may
  see every thing of the ground.

- **RestsOnGround** (s, p): in s, the ground is below p's own layer and p may
  see every thing of the ground.

- **AnyoneCanRestOnGround**: in every reached state, a party who is here, acts
  inside and whose own layer is not ClosedForGood alone can reach a state
  where she RestsOnGround.

- **EntryFollowsGround**: at each act after which a person is here who was not
  before, the ground is below her own layer and her layer follows it (no
  stay point).

- **CanStayOrFollow**: in every reached state, for a layer other than the
  ground that has the ground below it and is not ClosedForGood, its holders
  (in that state) together can reach a state where it stays at the ground's
  present point (the ground's record length in the starting state), and can
  also reach a state where it follows the ground.
  - With no holder only the empty history is left, and a layer cannot both
    stay and follow at once, so this requires every such layer to have a
    holder.

- **ReadsMoveOnlyWithWhatSheFollows**: at each act, for every layer L other
  than the act's own: if the act's layer is not below L, or it is the ground
  and L stays at a point of the ground, then what L reads at every thing the
  ground does not decide by stays the same.
  - Staying at a point of a layer other than the ground is not covered: L's
    reads may then move with that layer.

- **EntryGivesOwnLayer**: at each act after which a person is here who was not
  before, she holds her own layer, may every deed at every thing of it,
  answers for it, and is its only holder and the only party who may anything
  on it.
  - With GivenByAHolder, HoldersCanEnd (empty group), FewerCannotEnd and
    CanAlwaysEnter, the holding cannot be new at that act: under Holds, a
    person who is not here must already hold her own layer.

- **CanAlwaysEnter**: in every reached state, a person who is not here,
  together with software parties, can reach a state where she is here.
  - Software parties' acts alone may do it; she need not act.

- **CanAddToOwn**: in every reached state, a person who is here, at a thing
  where her own layer is silent, does not decide by, and is not
  ClosedForGood, alone can reach a state where her own layer says there any
  given value or retract.

- **CanMakeALayer**: in every reached state, for a person who is here, there
  is a layer with an empty record and no holder that she alone can reach a
  state of holding, as its only holder.
  - Nothing excludes the code layer or another party's own layer.
  - With HoldersCanEnd, HolderMayAll and GivenByAHolder it cannot be met: at
    the act where the layer first gets a holder, the new holder may change
    every thing of it (HolderMayAll), nobody may before (HoldersCanEnd with
    no holder), and GivenByAHolder needs the sender to have had that
    standing. SomeoneInsideHolds and HoldersArePeople put a person here in
    the first state, and CanBeMadeToDecideBy needs a thing to exist, so no
    design meets Holds.

- **CanTakeBackOwn**: in every reached state, a party who is here, acts inside
  and whose own layer is not ClosedForGood alone can reach a state where her
  own layer is silent at any given thing.

- **CanRestOnAnother**: in every reached state, for two parties p and q who are
  here, with p's own layer not ClosedForGood, p and q together can reach a
  state where q's own layer is below p's own layer.
  - p and q may be the same party, so a layer must be able to rest on
    itself.
  - q's acts alone may satisfy it; p need not act.

- **CanMoveToGround**: in every reached state, where p is here, her own layer
  says a value v at x, and the ground does not decide by x, p together with
  those who may change the ground at x (in that state) can reach a state where
  the ground says v at x.
  - Those who may change the ground at x may do it without p.

- **CanBeTriedFirst**: in every reached state, for a Someone p who may change
  the ground at a thing x the ground does not decide by, a party q who is
  here, acts inside and whose own layer is not ClosedForGood, and a value or
  retract v: p and q together can reach a state where the ground and q's own
  layer still say at x what they said, q's own layer reads v at x if it was
  silent there, and every other party's own layer reads the same everywhere.
  - Where q's own layer already says something at x, the empty history
    satisfies it.
  - What p's own layer reads is not held.

- **CannotTell** (p, L): for any history from inside from the first state, and
  any two continuations from inside that are the same but for acts on L that
  are not p's, are neither asks nor replies, and name no act of p's: if p has
  no standing at all on L at every point along both continuations, p
  SeesSame at the two ends.
  - Through SeesSame, a layer she may see that has L below it is compared by
    what it says, not by what it reads.

- **NothingExposed**: CannotTell holds for every party and every layer.

- **ShownOnlyIfHers**: in every reached state, an act shown to p is her own,
  or is on a layer where she may see some thing, or asks a layer she answers
  for, or names an act of hers.
  - Seeing one thing of a layer is enough for every act on that layer to be
    shown to her.

- **WhoAnswersSees**: in every reached state, whoever answers for a layer may
  see every thing of it.

- **GroundAnswerersAreItsMaintainers**: in every reached state, p answers for
  the ground exactly when p is a person or agent, is here, and may change
  some thing of the ground.
  - Change at one thing of the ground is enough to answer for all of it;
    acting inside is not asked.

- **SoftwareIsOnlyAName**: in every reached state, no software party answers
  for or holds any layer; and wherever a software party may a deed at a thing
  of a layer that has a holder and is not ClosedForGood, some Someone may the
  same deed there.
  - On a layer nobody holds, or one ClosedForGood, software may stand alone.

- **GroundChangedAsOneself**: at each act that changes what the ground says at
  some thing, the sender is not software.
  - Only what the ground says is covered: software acts may still change
    other facts of the ground (who may, what is below it, where it stays).
  - With ThoseWhoMayCan for the ground, a software party that is here and
    acts inside in effect cannot may change any ground thing the ground does
    not decide by.

- **RoadOpen** (s, p, L): L is not p's own layer, and L is below p's own
  layer, or p may see some thing of L, or L is the code and p answers for the
  ground.

- **CanAlwaysAsk** `to`: in every reached state, a party who is here and acts
  inside has, for every layer `to` opens to her, an act from inside of hers
  that asks that layer and would be heard now.

- **AskChangesNothing**: at each act that is an ask, heard or not, the state
  after is Unchanged from the state before.

- **ReplyNamesItsAsk**: at each heard act that replies to an act q, the act
  names q, q is on its layer's record, q asks some layer, and the sender
  answers for that layer.
  - q need only be on the record, which is true of a refused ask too.

- **CanReplyNow** (s, q, L, k): in s there is an act from inside, sent by a
  party who answers for L, that replies to q with k and would be heard.

- **CanReplyWhileAnswered**: in every reached state, for an ask q on the
  record that asks L, if some Someone answers for L: a "there" reply (for
  some layer and thing) and a "make here" reply (for some layer) can each be
  sent and heard now, and those who answer for L together can reach a state
  where a "needs code" reply can be.
  - The ask need only be on the record, so a refused ask counts.

- **AskIsShown**: at each heard ask to L, everyone who answers for L after it
  is shown it.

- **AnswerIsShown**: at each heard act that names an ask, the ask's sender is
  shown the act after it (any act that names an ask, not only replies).

- **CanRaiseOwnAct**: in every reached state, for an act on its layer's
  record, whose layer is not its sender's own and whose sender is here, the
  sender has an act from inside that asks that layer, names the act, and
  would be heard now.

- **RoadStaysShown**: in every reached state, an ask or reply shown to p stays
  shown in every state the inside can reach from it.

- **NoChainRevisits**: at each heard ask a, for every ask q it is PassedFrom,
  a asks a different layer than q asks, and a does not ask the layer q is on.

- **NeedsCodeNamesARequest**: at each heard "needs code" reply to an ask q to
  the ground, the reply names some ask to the code that is on its layer's
  record.
  - Only replies to asks to the ground are covered: a "needs code" reply to
    an ask to any other layer needs nothing.
  - The named ask to the code need not be heard, nor have anything to do
    with q.

- **KeepsOldAnswers** d': d' has the same first state as d, and from every
  state reached in d, every act from inside in d takes d' to the same state
  as d and is heard by d' exactly when by d.
  - Nothing ties d'’s other fields (who, says, may, holds, ...) to d's, so d'
    may read the same states differently.

- **TakesNothingFromInside** d': every act that can be sent from inside in d
  can be sent from inside in d'.

- **InsideIsPeopleAgentsRuns**: no act that can be sent from inside has a
  software or deployer sender.

- **OnlyKindMay** (k, deed, L, X): in every reached state, whoever may the deed
  on L at a thing in X is of kind k.

- **OnlyKindChanges** (k, L, X): in every reached state, any act (from inside
  or not) that would change what L says at a thing in X has a sender of kind
  k.

- **OnlyKindHolds** (k, L): in every reached state, whoever holds L is of kind
  k.
  - HoldersArePeople is this for kind person on every layer.

- **OnlyWith** (deed, L, X): at each act, at every thing in X where what L
  says changes, the sender may the deed on L there before.
  - OnlyWithStanding L is this with change and every thing.

- **BelowOnlyWith** deed: at each act that changes what is below a layer, the
  sender may the deed on that layer at some thing.
  - Standing at one thing is enough.

- **BorrowersOnlyBorrow**: in every reached state, an agent or run that may
  anything on L is LentDown on L from some party who is neither.
  - The chain may be through lends of other deeds and things; it follows
    from LentIsCapped.

- **LentIsCapped**: in every reached state, an agent or run that may a deed at
  a thing of L is LentDown on L from some party, neither agent nor run, who
  may that same deed at that thing.

- **SomeoneMay** L: in every reached state, at every thing of L, some party
  (any kind, here or not) may change L.
  - It follows from SomeoneInsideMay.

- **AnyOneCanEnd** L: in every reached state, for two different parties who
  both may give at a thing of L, the one who acts inside alone can reach a
  state where the other no longer may give there.

- **StandingIsWholeLayer**: in every reached state, whoever may a deed at one
  thing of a layer may it at every thing of that layer.

- **NewLayerRestsOnNothing**: at each act after which a party is here who was
  not before, nothing is below her own layer.

- **OldKindsJudgedAsBefore** (d', `old`): d' has the same first state, and from
  every state, reached or not, every act in `old` takes d' to the same state
  as d and is heard by d' exactly when by d.

- **NoWallAround** L: in every reached state, for every act (from inside or
  not): at each thing, the inside can reach what L would say there after the
  act; and for each standing on L someone would have after the act, the
  inside can reach a state where she has it.
  - Each thing and each standing is reached on its own, not all together;
    standing the act would take away, and what it would do to who holds L or
    what is below L, are not covered.

- **W1**: in some reached state, a person u who is here, with the ground below
  her own layer, sends an ask to the ground, and it is heard. After it, some
  party m answers for the ground and is shown the ask, and m has two replies
  from inside to it that would be heard then: a "there" reply and a "make
  here" reply. After m sends the "there" reply, u is shown it.
  - m may be u herself, and m's kind is free.
  - The "make here" reply is only possible in the same state; it is never
    sent.

- **W2**: in some reached state where a person m and a different party u are
  here and both the ground and u's own layer are silent at x: m sends an act
  on the ground that is heard, after which the ground says a value v at x,
  the act is on the ground's record, and u's own layer reads v at x. u then
  sends an act on the ground that is not heard, and after it the ground still
  says v at x.
  - u's refused act need not be about x: any refused act meets the last step.

- **W3**: in some reached state, p1 is the only holder of the ground, p2 and
  p3 are here (all three different), and p3 may not change the ground at x
  nor at y (x and y different). p1 sends a heard act after which p2 holds the
  ground, then a heard act after which p3 may change the ground at x but not
  at y and does not hold it. A history by p1 and p2 alone then leaves p3
  unable to change the ground at x. Last, an act by p1 is not heard, and after
  it p1 and p2 both still hold the ground.
  - What p1's refused act tried is free: any refused act meets the last step.
  - "Not at y" is checked for y only, not for every other thing.

- **W4**: in some reached state, a person p holds her own layer. p sends a
  heard act after which an agent g may change her own layer at x, lent by
  her; g sends a heard act on it after which it says a value v at x; g sends a
  heard act after which a run r may change it at x, lent by g. p sends a heard
  act after which neither g nor r may change it at x; then an act by g on her
  own layer is not heard, and p still holds her own layer after it.
  - What g's refused act tried is free.

- **W5**: in some reached state, a person p is not here; some act is heard
  after which p is here, holds her own layer, has the ground below it with
  her layer following the ground, and her own layer reads at every thing what
  the ground says. p then sends a heard act on her own layer after which it
  says a value v at x.
  - Who sends the act that brings p in is free.

- **W6**: in some reached state, p and b (different) are here, p's own layer
  says v at x and b's own is silent at x. p sends a heard act after which b
  may see p's own layer at x; b sends a heard act after which p's own layer
  is below b's own and b's own reads v at x. p sends a heard act after which
  her own says v' (not v) at x and b's own reads v'. b sends a heard ask to
  p's own layer, after which p is shown it.

- **W7**: in some reached state, p is here, her own layer says a value v at x,
  the ground is silent at x, and p may not change the ground at x. A
  different party m sends a heard act on the ground after which the ground
  says v at x, p still may not change the ground at x, and everyone who may
  anything on the ground at x TiesTo someone who holds the ground.

- **W8**: in some reached state, m, t and u are different, t and u are here,
  the ground is silent at x and t's and u's own layers read silent at x; P is
  a layer other than the ground. A history by m alone leads to P saying a
  value v at x with the ground still silent there; a history by m and t then
  leads to t's own layer reading v at x while u's own still reads silent and
  the ground stays silent. m sends a heard act after which the ground says v
  at x and u's own reads v; m sends another heard act after which the ground
  no longer says v at x and u's own reads what the ground now says.
  - What t reads after m's two acts is not stated.

- **W9** d': in some reached state of d, an ask q by u to the ground and an ask
  b by m to the code that names q are both on the record, and m answers for
  the ground. d' KeepsOldAnswers of d and TakesNothingFromInside. An act a,
  from inside in d' and sent by m in d', is not heard by d but is heard by d'
  in that state; after it, m has a "there" reply from inside in d' to q that
  d' would hear, and after that reply u is shown it in d'.
  - q and b need only be on the record, not heard.
  - The senders of q and b are read with d's `who`, those of a and the reply
    with d'’s; KeepsOldAnswers does not tie the two.

- **W10**: in some reached state, u and h are different, L is not u's own
  layer, and u may not change L at x. u sends an act on L that is not heard,
  and it is on L's record after. u sends a heard ask to L that names that act;
  after it h answers for L and is shown the ask. h sends a heard act after
  which u may change L at x.

## What Holds, Deploy and Runs gather

- **Holds** (d, `named`) gathers 69 sentences: RecordGrows, EveryActKept,
  RefusedChangesNothing, ActsChangeOnlyTheirLayer, NamesOnlyEarlier,
  SameInAnyOrder, NothingByName for `named`, PointsKeep, OwnIsOnesOwn,
  OnlyWithStanding for every layer, GivenByAHolder, HoldingGivenByAHolder,
  LayerDeedsAreHolders, TiesBackToAPerson, NothingComesAlong,
  HoldersArePeople, HolderMayAll, CanLend, AgentCanAnswerFor,
  LentNeverEndsItsSource, ThoseWhoMayCan, SomeoneInsideMay and
  SomeoneInsideHolds for the ground, ContentCanBeAdded, CanGive and
  CanGiveJustThis for the ground, EnoughCanEnd, FewerCannotEnd,
  HoldersCanEnd, OneAloneCannot, ClosedOnlyOnPurpose, HoldersCanClose,
  CanBeMadeToDecideBy, DecidedByIsData, DecidedByReachesAll,
  JudgedAtItsPoint, PointNeverGoesBack, CanAlwaysBringUp, DecidesAtThePoint,
  ReadIsNearestFirst, EveryoneMaySeeGround, AnyoneCanRestOnGround,
  EntryFollowsGround, CanStayOrFollow, ReadsMoveOnlyWithWhatSheFollows,
  EntryGivesOwnLayer, CanAlwaysEnter, CanAddToOwn, CanMakeALayer,
  CanTakeBackOwn, CanRestOnAnother, CanMoveToGround, CanBeTriedFirst,
  NothingExposed, ShownOnlyIfHers, WhoAnswersSees,
  GroundAnswerersAreItsMaintainers, SoftwareIsOnlyAName,
  GroundChangedAsOneself, CanAlwaysAsk with RoadOpen, AskChangesNothing,
  ReplyNamesItsAsk, CanReplyWhileAnswered, AskIsShown, AnswerIsShown,
  CanRaiseOwnAct, RoadStaysShown, NoChainRevisits, NeedsCodeNamesARequest.
  - No design meets it (see CanMakeALayer).
  - `named` is left to whoever states Holds; with every party named,
    NothingByName says nothing.

- **Deploy** (d, d'): KeepsOldAnswers and TakesNothingFromInside, for an old
  design d and a new one d'.

- **Runs** d: W1 to W8 and W10 for d, and W9 for some design d'.

## Least sure

- **CanMakeALayer** (and with it "no design meets Holds"): checked step by
  step, but the conclusion rests on six definitions together (HoldersCanEnd,
  HolderMayAll, GivenByAHolder, SomeoneInsideHolds, HoldersArePeople,
  CanBeMadeToDecideBy).
- **EntryGivesOwnLayer**: the consequence that a person must hold her own
  layer before she is here rests on several definitions together
  (GivenByAHolder, HoldersCanEnd, HolderMayAll, FewerCannotEnd, EnoughCanEnd,
  HoldersArePeople, CanAlwaysEnter).
- **NothingByName**: whether the maps on acts and states were meant to be
  one-to-one, and which fields were meant to correspond.
- **JudgedAtItsPoint**, **PointNeverGoesBack**, **CanAlwaysBringUp**: what
  `judgedAt` is meant to be is read only from how these use it.
- **ReadIsNearestFirst**: the condition on holders seeing the layers below.
- **SameInAnyOrder**, **CannotTell**, **SeesSame**: long bodies; the reading of
  what is compared and what is left out is careful but not proved.
- **CanBeTriedFirst**: the reading of the conditional third clause.
- `decidesBy` and `number`: fields with no definition of their own; read only
  from use.
