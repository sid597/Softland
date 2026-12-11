# Twelve definitions read back from the bare Lean

Read from `Theory-bare.lean.txt`, with `Machine.lean` and `Overlay.lean` for
what they build on. Words kept from the file: `may`, `says`, `reads`, `shown`,
`holds`, `names`, `heard` (an act is heard at a state when it is taken there
rather than refused; a refused act changes nothing), `below` (the layers a
layer rests on), `staysAt` (whether a layer follows a layer below it or stays
at a numbered point of that layer), `saidAt` (what a layer said at a numbered
point of its record), `judgedAt` (the point of the ground an act is judged
at). "From inside" means every act of the history is one that can be sent
from inside, with no deploy. "Alone" (CanAlone) means: there is some history
from inside, every act of it sent by a party of the named group, that leads
from the given state to the goal; the empty history counts.

- **Causal** Of a history (a list of acts, oldest first): wherever an act b
  stands in it, every act that b names either stands earlier in the same
  history, or was already on the record, at the first start, of the layer
  that named act is on. It says nothing of whether that earlier act was heard
  or refused, and it reads the record at the first start, not at the state
  the history starts from.
  - "Earlier" is by position only: an act repeated in the history can name
    itself, the first copy satisfying the second.
  - A named act that was sent earlier but refused counts as earlier: Causal
    asks that it was sent, not that it was taken.

- **SeesSame** Of one party p and two states s and t, five things together:
  (1) for each layer p holds at s, that layer reads the same at s and at t,
  at every thing; (2) for each layer and thing p may see at s, the layer says
  the same there at s and at t; (3) p may exactly the same deeds on the same
  layers and things at s and at t; (4) exactly the same acts are shown to p
  at s and at t; (5) for each act sent by p, if every act it names is on the
  record of its layer at s exactly when it is at t, then that act would be
  heard at s exactly when it would be heard at t.
  - Whether p holds a layer is not compared: (1) is keyed on what she holds
    at s only, so she may hold a layer at one state and not at the other.
  - Layers she may see but does not hold are compared by `says` only, not by
    `reads`: what such a layer reads through what it rests on can differ.
  - Not compared at all: whether p is here, what she answers for, what any
    layer rests on, staysAt, a layer's number, any record (its acts or its
    length), saidAt, judgedAt, and where her standing came from (cameFrom,
    lent).
  - (5) asks nothing of an act of hers that names an act which is on the
    record at one state and not at the other.

- **HiddenFrom** Of a party p, a layer L and an act a: a is on L, a is not
  sent by p, a asks nothing, a replies to nothing, and a names no act sent by
  p. Acts of any author and any kind qualify; an act on any other layer is
  never hidden.
  - An act sent by an agent or run lent from p, acting for her, counts as
    hidden from p, since only `who a ≠ p` is checked.
  - An act whose voice lets p in to L, ends her holding of L or sets L's
    number, or an act that closes L, can be hidden from p: nothing in the
    body excludes voices or closes.
  - An act that names an act which in turn names p's act (one step removed)
    is hidden; only a direct name of p's act is excluded.

- **ToldTo** Of a party p, a layer L and an act a: a is on L, a is not sent
  by p, and either a asks something (of any layer), or a names an act that
  was sent by p and asks something.
  - "a asks something" is any ask on L by anyone else, to any layer: it does
    not need to be an ask of a layer p answers for, nor one shown to her. So
    every ask on L counts as told to every party but its author.
  - The second case counts any act on L that names an ask of p's, whether or
    not it replies to it.

- **ToldAlike** Of a party p, a layer L, a start state s and two histories h
  and h': take any act a that stands in h after a part h₁ and in h' after a
  part h₁', where h₁ and h₁' are the same but for acts hidden from p on L,
  and a is told to p on L. Then a is heard after h₁ from s exactly when it is
  heard after h₁' from s. In plain words: each act told to p on L gets the
  same verdict in both ways wherever the two ways have reached the same
  point as far as p is concerned.
  - Used as a premise of CannotTell, it lets a design escape: where the
    verdict on an ask on L, or on a reply to p's ask, depends on acts hidden
    from p, ToldAlike fails for that pair of ways and CannotTell then asks
    nothing of it. A leak through the verdict of a told act is thus assumed
    away, not excluded.

- **CannotTell** Of a party p and a layer L.
  Assumed, of a common past c and two ways on, h and h':
  1. c, h and h' are each histories from inside.
  2. c followed by h, and c followed by h', are each Causal: every act named
     in them was sent earlier in them or was on the record at the first
     start.
  3. h and h' are the same but for acts hidden from p on L: the other acts
     appear in both, in the same order, and each way may have hidden acts the
     other lacks, anywhere.
  4. The two ways are ToldAlike for p on L from the state after c: every act
     told to p on L gets the same verdict at matching points.
  5. At every point along h from the state after c, its start and its end
     included, p may no deed on any thing of L.
  6. The same along h'.
  Concluded: p SeesSame at the state after c and h and at the state after c
  and h'. That is: (1) every layer she holds after c and h reads the same at
  both ends; (2) every layer and thing she may see after c and h says the
  same at both ends; (3) she may the same deeds on the same layers and things
  at both ends; (4) the same acts are shown to her at both ends; (5) any act
  of hers would be heard alike at both ends, provided the acts it names are
  on the record alike.
  What she could still find out about L, in a design that holds it: anything
  SeesSame does not compare, if the design lets her observe it — how many
  and which acts are on L's record, who holds L or answers for it, L's
  number, what L rests on and whether it stays or follows, and whether she
  herself holds some other layer after a hidden act. She can find out whether
  a given act is on L by sending an act that names it and seeing whether it
  is heard (premise (5) of the conclusion excludes that case), and she learns
  every act on L that asks, replies or names an act of hers, since those are
  never hidden. Through a layer she may see but does not hold she could see
  L's effect in what that layer reads, since only its `says` is compared.
  - The case where an act names a hidden act, so that her own probe is judged
    differently, is left out by the guard on conjunct (5).
  - The ToldAlike premise (see above) lets a design escape where the verdict
    on a told act depends on hidden acts.
  - Holding is not compared, so a hidden act may change what she holds (other
    than through `may`) without breaking the sentence.

- **NothingExposed** Every party, of every kind (person, agent, run,
  software, deployer), and every layer, the ground, the code and her own
  layer included: CannotTell holds of that party and that layer.

- **CanStayOrFollow** From every state that can be reached from the first
  start, for every layer L other than the ground that rests on the ground
  (the ground is among the layers below L), that is not closed for good, and
  that someone holds: the holders of L at that state, acting alone as a group,
  can reach a state where L stays at a numbered point n of the ground, with n
  within the ground's record then, and the ground said at n, at every thing,
  just what the ground says now; and, separately, the holders of L alone can
  reach a state where L follows the ground (stays at no point).
  - The group is all holders of L together: the sentence holds if only all of
    them acting jointly can do it; it does not say any one holder can.
  - Holders at the state are counted whether or not they are here or able to
    act inside.
  - Only staying on the ground is covered; a layer that rests on another
    layer gets no such choice from this sentence, which the name seems to
    promise in general.
  - The point must say what the ground says now, not that it is now's point:
    any earlier point that said the same at every thing will do.
  - Each half is satisfied by the empty history when L is already in that
    position.

- **CanAddToOwn** From every state that can be reached, for every party p of
  kind person who is here, whose own layer is not closed for good, and who
  holds her own layer; and for every thing x where neither the ground nor
  her own layer decides by x, and where her own layer says nothing at x
  (silent): for every non-silent `says` (a value or "nothing here"), p alone
  can reach a state where her own layer says it at x.
  - A design escapes by marking many things as decided by on the ground or
    on her own layer (`decidesBy`): the sentence then asks nothing at those
    things. Only other sentences (on `decidesBy`) limit this.
  - It covers only adding where her layer is silent; changing what she has
    already said is not covered here (the name promises only adding).
  - Agents are not covered, only persons.

- **CanRestOnAnother** From every state that can be reached, for any two
  different parties p and q, both here, where p's own layer is not closed for
  good and p holds her own layer: p and q, acting alone together (each act
  sent by p or by q), can reach a state where q's own layer is among the
  layers p's own layer rests on.
  - The "can" is satisfied by acts of q alone: the sentence does not say p
    can do it herself, nor that q must agree; either one's acts will do.
  - q may be of any kind (software and deployer included) if here, and q's
    layer need not be open or seen by p: p must be able to rest on it all the
    same.
  - It says nothing of what p's layer then reads, nor whether it follows q's
    layer or stays at a point.
  - The empty history satisfies it when q's layer is already below p's.

- **RoadStaysShown** Two things, each at every act sent from inside at a
  state that can be reached. (1) If the act asks something of a layer L and
  is heard, then at every state reachable afterwards by a history from
  inside, the act is shown to its author and to every party who answers for
  L at that later state. (2) If the act is heard and names an act that asks
  something, then at every state reachable afterwards, the act is shown to
  the author of that named ask.
  - (2) covers any heard act that names an ask, not only a reply: a forward
    that names an ask is shown to the asker; the named ask need not have been
    heard.
  - Only one link of the road is covered: a reply to a forwarded ask is shown
    to the forwarder (who sent the ask it names), not to the first asker. The
    name "road" seems to promise the whole chain.
  - A reply is not required to be shown to others who answer for L.

- **JudgedAtItsPoint** For any two histories from inside, from the first
  start, both Causal, whose records agree on every layer other than the
  ground: for every act a not on the ground, if a's point (judgedAt) after
  each history lies within the ground's record after that history, if the
  ground said the same at every thing at a's point in the one as at a's point
  in the other, and if each act a names on the ground is on the ground's
  record after the one exactly when it is after the other, then a is heard
  after the one exactly when it is heard after the other. The two points may
  be different numbers; only what the ground said at them must match.
  - A design escapes by setting an act's point past the end of the ground's
    record: the premise then fails and the sentence asks nothing. Other
    sentences bound the point only for heard acts.
  - Acts on the ground are not covered.

## Least sure

- **CannotTell**: what remains findable depends on what a party can observe,
  which the file does not model beyond SeesSame; the list above reads what
  SeesSame leaves out, not what she can in fact see.
- **ToldAlike**: whether an act repeated in a history is matched at every
  pair of places whose parts before agree, as I read it.
- **SeesSame (5)**: I read `heard` at an end state as "would be heard if
  sent now", not as a fact about an act already sent.
- **JudgedAtItsPoint**: whether "the records agree off the ground" was meant
  to leave the ground's own state free beyond the point, as it does.
