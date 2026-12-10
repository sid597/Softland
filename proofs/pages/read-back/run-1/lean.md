# Theory-bare.lean read back

What I read: `proofs/pages/read-back/Theory-bare.lean.txt`, `proofs/Softland/Machine.lean`,
`proofs/Softland/Overlay.lean`. Nothing else.

Words used below, all from Machine.lean and the helpers at the top of the file:

- **from inside**: an act the machine's `inside` lets be sent without a deploy. A history from
  inside is a list of such acts.
- **reached**: a state that some history from inside leads to from the machine's first state
  (`birth`).
- **at each act**: for every reached state and every act from inside, comparing the state
  before with the state after. Acts that are not from inside are not covered.
- **X alone can**: some history from inside, every act of it sent by a party in X, leads from the
  state to one where the thing holds. The empty history counts, so it holds at once if the thing
  already holds. Acts are not required to be heard; only the state they lead to counts.
- **standing**: that a party `may` do a deed (see, change, give) on a thing of a layer.

## The fields of `Design`

- **m** the machine: its states, its acts, what an act does to a state, the first state, and which acts can be sent from inside.
- **who** which party sends each act.
- **kind** what kind each party is: person, agent, run, software or deployer.
- **line** the layer each act is sent on.
- **names** which acts an act names (points back to).
- **heard** in a state, whether an act sent there is heard (taken) or refused.
- **record** in a state, the list of acts kept on each layer.
- **says** in a state, what a layer says at a thing: silent, a value, or retract ("nothing here").
- **below** in a state, the list of layers a layer rests on, nearest first.
- **reads** in a state, what a layer reads at a thing.
- **ground** one layer called the ground.
- **code** one layer called code.
- **own** each party's own layer.
- **here** in a state, whether a party is here.
- **may** in a state, whether a party may do a deed (see, change, give) on a thing of a layer.
- **cameFrom** in a state, a party from whom another party's standing (that deed, layer, thing) came.
- **lent** in a state, a party who lent another party that standing.
- **answersFor** in a state, whether a party answers for a layer.
- **asks** whether an act is an ask, and to which layer.
- **replies** whether an act is a reply, to which act, and what it replies: "it is there" (layer and thing), "make it here" (layer), or "needs code".
- **shown** in a state, whether an act is shown to a party.
- **decidesBy** in a state, whether what a layer says at a thing decides something.

Under the structure:
- `code` and the reply "needs code" are used by no definition below.
- Nothing says `own` gives different parties different layers; several definitions below read as if it does.

## The definitions, in the file's order

The first ten are building blocks the sentences use; the sentences proper start at **RecordGrows**.

- **SameBut** Two lists are the same once the elements of a given kind (the hidden ones) are taken out: the other elements are the same and in the same order, and the hidden ones may sit anywhere on either side.

- **TiesTo** A party's standing (one deed, layer, thing, in one state) ties to a given set of parties when the party holds that standing and either is in the set, or its standing came from a party whose standing ties to the set. Each party on the chain holds the same standing; the chain is finite.

- **PassedFrom** Act a passed from act q when a names q directly, both being asks, or a is an ask that names an ask that passed from q. Every act on the chain is an ask.

- **Reached** The state can be reached from the first state by a history from inside.

- **ActsInside** The party sends at least one act that can be sent from inside. It does not depend on the state, and does not say the party is here.

- **By** Every act of the history is from inside and sent by a party of the given kind.

- **Always** The thing holds in every reached state.

- **Never** The thing holds in no reached state.

- **EachAct** The relation holds between the state before and the state after, at each act from inside, from every reached state.

- **CanAlone** From the given state, some history from inside sent only by parties of the given kind leads to a state where the thing holds (the empty history counts).

- **Along** The thing holds at every point of running the history from the given state: at the start, after each prefix, and at the end.

- **Alike** Two states agree on what every layer says and reads, on below, on all standing, on which acts are heard, on what is shown to whom, on who answers for what, on what decides, and on who is here.
  - It leaves out record (fine where used), and also cameFrom and lent: two Alike states can differ in where a standing came from or who lent it.

- **Causal** In the history, every act names only acts that come before it in that same history.

- **SeesSame** For one party, two states give the same reads of the party's own layer at every thing, show her the same acts, and hear or refuse her own acts alike.
  - It does not compare her standing (`may`), nor what she reads of a layer other than her own that she may see: she could tell two states apart by those and still "see the same".

- **Borrows** The party is an agent or a run.

- **RecordGrows** At each act, every layer's record after is its record before with something (possibly nothing) added at the end.

- **EveryActKept** At each act, the act is added at the end of the record of its own layer, and every other layer's record stays the same. This holds for refused acts as well as heard ones.
  - It implies RecordGrows.

- **RefusedChangesNothing** At each act that is not heard (judged in the state before), what every layer says and reads, below, all standing, and what decides stay the same.
  - It leaves out who answers for a layer, who is here, cameFrom and lent: a refused act may change those, which the name seems not to allow. (Record and shown are left out too, which other sentences need to change.)

- **ActsChangeOnlyTheirLayer** At each act, on every layer other than the act's own, what the layer says, every party's standing on it, and what it rests on stay the same.
  - It leaves out who answers for another layer and what decides on another layer: an act may change those elsewhere.

- **NamesOnlyEarlier** At each act that is heard, every act it names is already in the record of that named act's layer, in the state before. A refused act may name anything.

- **SameInAnyOrder** Any two histories from inside, starting at the first state, each Causal, that end with the same record on every layer, end in Alike states.
  - Equal records on every layer (with EveryActKept) mean the same acts in the same order on each layer, so "any order" covers only interleavings across layers, not reorderings within one.

- **NothingByName** (with a set of named parties) For every one-to-one relabelling of parties that keeps each party's kind and leaves the named parties in place, there is a map on acts that relabels each act's sender accordingly and keeps whether it is from inside, and a map on states that keeps the first state, follows every act, keeps which acts are heard, and keeps who is here (relabelled).
  - Only heard and here have to be carried across: standing, says, answersFor and shown may still depend on a party's name. The two maps need not be one-to-one.

- **OnlyWithStanding** (layer L) At each act, if what L says at a thing changes, the act's sender may change L at that thing in the state before.

- **OnlyWith** (deed, layer L, set of things) At each act, if what L says at a thing of the set changes, the act's sender may do the given deed on L at that thing in the state before.
  - OnlyWithStanding L is exactly OnlyWith (change) L (all things): the two say the same thing there.

- **BelowOnlyWith** (deed) At each act, if what a layer rests on changes, the act's sender holds the given deed on that layer at some thing, in the state before.
  - Standing on any single thing of the layer is enough to restack the whole layer.

- **GivenByAHolder** At each act, any party who gains a standing (a deed on a thing of a layer) that she did not hold before gains it only from a sender who held that same standing before.
  - The sender must hold the same deed, not the give deed: a holder of change without give can hand out change as far as this says.

- **TiesBackToAPerson** In every reached state, every standing ties back, through the parties it came from, to a person who holds it and from whom nobody is recorded as having passed it to her (it came from no one).
  - That person need not be here, nor able to send anything from inside.

- **TiesBackToWhoAnswers** In every reached state, every standing on a layer ties back, through the parties it came from, to a party who holds it and answers for that layer.

- **BorrowersOnlyBorrow** In every reached state, every agent or run that holds a standing has some party who lent it that standing and from whom it came.
  - That party may be the borrower itself: an agent "lent by itself" satisfies it.

- **LentIsCapped** In every reached state, every agent or run that holds a standing has some party who lent it that standing and who holds it too.
  - Again the lender may be the borrower itself, which makes it hold of any agent's standing that names itself as lender.

- **CanLend** From every reached state, a person who sends something from inside and holds a standing can alone reach a state where any given agent or run holds that standing, lent by her.
  - She need not be here.

- **AgentCanAnswerFor** From every reached state, a person who sends something from inside and answers for a layer can alone reach a state where any given agent answers for that layer. (Agents only, not runs.)

- **ThoseWhoMayCan** (layer L) From every reached state, a party who is here, sends something from inside and may change L at a thing can alone bring L to say any value, or retract, at that thing. Making it silent is not covered.

- **SomeoneInsideMay** (layer L) In every reached state, for every thing, some party who sends something from inside and is here may change L at it.

- **SomeoneMay** (layer L) In every reached state, for every thing, some party may change L at it.
  - That party may be one who cannot send anything from inside or is not here (a deployer, say).

- **InsideCan** (layer L, thing x) From the first state, histories from inside can bring L to say any value, or retract, at x.
  - "Parties who send something from inside" is no limit: every act in a history from inside is sent by such a party, so this is plain "can".

- **InsideCanAlways** (layer L, thing x) From every reached state, histories from inside can bring L to say any value, or retract, at x.
  - The same remark: the limit to inside parties adds nothing.

- **NoWallAround** (layer L) From every reached state, for any one act (from inside or not): for each thing separately, a history from inside can make L say there what that act would make it say; and for each standing on L that act would give, a history from inside can give it.
  - Each thing and each standing is reached separately, not all at once; what L rests on (below) is not covered; and the limit to inside parties adds nothing.

- **CanGive** (layer L) From every reached state, a party who sends something from inside and may both give and change L at a thing can alone bring any party who is here to may change L at that thing.
  - The giver need not be here.

- **CanGiveJustThis** (layer L) As CanGive, and in the state reached the receiver may change no other thing of L that she could not change before.
  - "Just this" holds only for change on L: she may come to see or give, or gain standing on other layers.
  - With StandingIsWholeLayer and a layer of two or more things, this can hold only when the receiver already may change.

- **OthersCanEnd** (layer L) From every reached state, if a party may change L at a thing and some other party who sends something from inside may give it, then the parties other than her who may give it (in that state) together can reach a state where she may no longer change it.

- **AnyOneCanEnd** (layer L) From every reached state, if two different parties may each give L at a thing and one of them sends something from inside, that one alone can reach a state where the other may no longer give it.
  - It ends the other's give, not her change: she may keep changing.

- **ReallyDecidesBy** (layer L, thing x) There are two reached states and an act such that all standing is the same in both, every layer says the same at every thing other than L at x, and the act is heard in one and refused in the other.
  - It does not require L to say different things at x in the two states, and the states may differ in what is left uncompared (below, here, answersFor, record, decidesBy): the difference in hearing can come from any of those, not from L at x.

- **DecidedByIsData** For every layer and thing that decides in some reached state, InsideCanAlways holds of it: from every reached state, histories from inside can make it say any value or retract.
  - "Inside" means anyone from inside, not those who answer for the layer.

- **CanComeToBeDecidedBy** Some layer and thing do not decide at the first state, and a history from inside can reach a state where they do.
  - It is exactly the negation of DecidedByIsFixed.

- **DecidedByIsFixed** In every reached state, whatever decides already decided at the first state.
  - Exactly the negation of CanComeToBeDecidedBy.

- **TheirsToSet** (layer L, thing c, range of values) L at c decides in every reached state; and from every reached state, a party who answers for L and sends something from inside can alone make L say at c any value in the range.
  - That party need not be here.

- **TightWall** (a set of required "never"s) For every act that cannot be sent from inside, there is a required thing P such that, with only that act added to the inside, some history reaches P from the first state.
  - It does not require that P is unreachable today. A required P that the inside can already reach makes every outside act pass, so the sentence holds of any design whose wall already fails one of its requirements.

- **ReadIsNearestFirst** In every reached state, what a layer reads at each thing is: what it says itself if not silent, otherwise what the nearest layer it rests on says, and so on through its below list; silent if all are silent.
  - Only the layer's own below list is consulted, not the below lists of the layers in it.

- **RestsOnGround** (state, party) The ground is in the below list of the party's own layer, and she may see the ground at every thing.

- **EveryoneRestsOnGround** In every reached state, every party who is here rests on the ground.
  - Cannot hold together with NewLayerRestsOnNothing once anyone comes to be here by an act from inside (her below list is then empty).

- **AnyoneCanRestOnGround** From every reached state, a party who is here and sends something from inside can alone reach a state where she rests on the ground.

- **NewLayerRestsOnNothing** At each act, a party who comes to be here has her own layer resting on nothing (an empty below list).
  - Conflicts with EveryoneRestsOnGround, see there.

- **GroundReachesAll** In every reached state, for a party who is here and a thing where her own layer and every layer it rests on, other than the ground, are silent, what her own layer reads there is what the ground says.
  - It does not require the ground to be in her stack. For a party not resting on the ground it forces the ground to be silent wherever her layers are, so with ReadIsNearestFirst and NewLayerRestsOnNothing a newcomer forces the ground silent at every thing her own layer is silent.

- **OwnReadsMoveOnlyByOwnActs** At each act, what every party other than the sender reads on her own layer stays the same.
  - A change to the ground, or to any layer others rest on, may then show to no one but its sender; this stands against GroundReachesAll whenever the ground's change would show through, and against CanMoveToGround and CanBeTriedFirst in use.

- **EntryGivesOwnLayer** At each act, a person who comes to be here then holds every deed on every thing of her own layer, answers for it, and is the only party with any standing on it.
  - Only persons; and if two parties share an own layer, the "only party" part fails or excludes the other.

- **CanAddToOwn** From every reached state, a person who is here can alone make her own layer say any value, or retract, at any thing where it is silent.
  - Unlike the sentences around it, it does not require her to send anything from inside, so a person who cannot act from inside makes it fail rather than being left out.

- **CanTakeBackOwn** From every reached state, a party who is here and sends something from inside can alone make her own layer silent at any thing. ("Take back" is silent, not retract.)

- **CanRestOnAnother** From every reached state, for any two parties who are here, the two together can reach a state where the second's own layer is in the below list of the first's.
  - The two may be the same party (her layer resting on itself), and neither is required to send anything from inside.

- **CanMoveToGround** From every reached state, if a party who is here has a value on her own layer at a thing, then she together with the parties who may change the ground at that thing (in that state) can reach a state where the ground says that value there.
  - It is met if the ground's holders do it with her taking no part.

- **CanBeTriedFirst** From every reached state, for any thing and any value or retract, there is a non-empty set of parties such that the parties who may change the ground at some thing (any thing) together can reach a state where the ground at that thing is unchanged, everyone in the set reads that value on her own layer, and everyone outside the set reads as before.
  - The set is chosen by the existential, not by anyone, and need not be here: if any party already reads that value, the empty history and a set of that one party meet it.

- **CannotTell** (party p, layer L) For any two histories from inside from the first state that are the same apart from acts on L sent by others than p, if p may see no thing of L at any point along either history, the two end states look the same to p (SeesSame).
  - Being able to see a single thing of L lifts the whole guarantee for L.
  - SeesSame does not compare her standing nor reads of other layers she may see, so a difference she could notice there is not ruled out.

- **NothingExposed** CannotTell holds for every party and every layer.

- **ShownOnlyIfHers** In every reached state, an act is shown to a party only if she sent it, or she may see some thing of the act's layer, or it is an ask to a layer she answers for, or it names an act she sent.
  - Seeing one thing of a layer lets every act on that layer be shown.

- **WhoAnswersSees** In every reached state, a party who answers for a layer may see every thing of it.

- **CanAlwaysAsk** (a relation saying to which layers a party may ask) In every reached state, for a party who is here, sends something from inside, and stands in that relation to a layer, she has an act from inside that asks that layer and is heard in that state.

- **AskChangesNothing** At each act that is an ask, what every layer says and reads and all standing stay the same.
  - It leaves out below, answersFor, decidesBy and here; an ask may change those. It covers refused asks too.

- **ReplyNamesItsAsk** At each heard act that is a reply to an act, the reply names that act, that act is in the record of its layer in the state before, and it is an ask to a layer the replier answers for in the state before.
  - Since EveryActKept keeps refused acts, a refused ask is "in the record" and may be replied to.

- **CanAlwaysReply** From every reached state, for every ask in the record (of its own layer) to a layer L, and every possible reply, some act from inside, sent by a party who answers for L, replies so to that ask and is heard.
  - Every reply must be heard, whatever it points to ("there" at any layer and thing): nothing lets a design refuse a false reply. Refused asks in the record count too.
  - If no party answers for L, it fails; CanReplyWhileAnswered is the version guarded against that.

- **CanReplyWhileAnswered** As CanAlwaysReply, but only when some party who sends something from inside answers for L in that state.
  - Same remarks on every reply being heard and refused asks counting.

- **AskIsShown** At each heard act that asks a layer, every party who answers for that layer after the act is shown the ask after the act.

- **AnswerIsShown** At each heard act, for every ask it names, the ask's sender is shown the act after it. Any act naming an ask counts, not only replies.

- **RefusedIsRaised** At each refused act, every party who answers for the act's layer after it is shown it after.

- **RoadStaysShown** From every reached state, an ask or a reply shown to a party stays shown to her in every state a history from inside leads to.

- **NoChainRevisits** At each heard act, for every ask it passed from (through a chain of asks naming asks), it does not ask the same layer as that ask, and does not ask the layer that ask was sent on.

- **InsideIsPeopleAgentsRuns** No act that can be sent from inside is sent by software or a deployer. (Not about states.)

- **OnlyKindMay** (kind, deed, layer, set of things) In every reached state, only parties of that kind may do that deed on that layer at things of the set.

- **OnlyKindChanges** (kind, layer, set of things) From every reached state, any act that changes what the layer says at a thing of the set is sent by a party of that kind.
  - Unlike the "at each act" sentences, it covers every act, including those that cannot be sent from inside.

- **StandingIsWholeLayer** In every reached state, a party who may do a deed at one thing of a layer may do it at every thing of that layer.
  - See CanGiveJustThis.

- **KeepsOldAnswers** (another design d', set of old acts) d' starts at the same first state as this design, and in every state (reached or not) each old act leads to the same state and is heard or refused alike.

- **TakesNothingFromInside** (another design d') Every act that can be sent from inside this design can be sent from inside d'.

## Least sure of

- **NothingByName**: what the map on states has to carry, and whether leaving standing out is meant.
- **TightWall**: what the `must` set is, and whether "P is unreachable today" was meant to be part of it.
- **ReallyDecidesBy**: whether the missing "L at x differs" is a slip.
- **CanBeTriedFirst**: who chooses the set and who is meant to act.
- **NoChainRevisits**: the second clause (not asking the layer the earlier ask was sent on) is read literally; its purpose is a guess.
- **SameInAnyOrder**: how narrow "any order" is once records must be equal.
