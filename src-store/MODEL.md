# The store as a model

[Store source entry](README.md)

What the store keeps, what can be asked of it, what it promises, and what cannot
be got back from it. Each sentence points to the file that says it in full: read
the pointer when the sentence is not enough. The numbers are not copied here;
[the last section](#the-numbers-and-where-each-is-set) names each one and the
place that sets it. This page keeps the [rules for explanations](CLAUDE.md) of
this tree: it changes in the same commit as a change to what the store keeps,
what can be asked of it, or what it gives back.

## In one breath

The store is where makers write facts, and nothing written is ever erased. A
maker is a converter, the screen or an agent. A fact is one statement: an
entity, a key and a value, as in "chair-7, colour, green". Facts arrive in acts:
one or more facts that one maker sends into one lane under one act-id. A gate
takes or refuses each act whole. It judges the act's form and its maker's
standing, and reads nothing of what a tool's values say. Taken or refused, the
act stays in its lane's line of acts for ever. A reader reads through a stack
of lanes that she chooses: at each place, the nearest lane that holds a fact
wins.

In an engineer's words: an append-only, permissioned entity–attribute–value
store, with one total order in each lane and overlay reads, built on Rama.

## The words

| The store's word | What it is | An engineer would say |
|---|---|---|
| fact | One statement: entity, key, value. It may name an earlier fact that it replaces. A fact with no value is a retract: it says "nothing here". | EAV triple; tombstone |
| key | What a fact says of its entity: an id (below). | attribute |
| place | One entity and one key. A lane holds one current fact at each place. | cell |
| act | One or more facts that one maker sends into one lane, taken or refused whole. | atomic batch, transaction |
| act-id | `[lane uuid]`. The door makes it on request, before the act is sent, with no read. It names no depot: the lane's own fact says which depot the lane is on. | transaction id |
| fact id | `[act-id index]`: one fact of one act. | version id |
| lane | A home for facts, with its own line of acts in one order. | namespace |
| depot | Where a lane's acts arrive: `:streaming`, each act decided as it arrives, or `:microbatch`, acts decided in batches. The base is the one microbatch lane. A lane's depot is written in a fact of its own, `[lane :softland.store/depot]`, by its making act. | write mode; log |
| stack | The lanes that one read looks through, nearest first. | overlay view |
| permission | A give on a UUID of its own under `:softland.store/permission`, holding `:holder` (a party or `:anyone` / `:anyone-signed-in`), `:allows` (`:see`, `:write`, `:give`, `:owner`), `:covers` (`[:default-group lane]` or `[:exact-act digest]`), `:given-by`, and optional `:under` and `:lent-from`. An act names the UUID it acts under (`nil` on a making act or self-end). A lent permission (`:lent-from`, mandatory for agents and runs) is capped at each moment by what its lenders hold and falls when any of them ends; a standing permission to a person stays when her inviter leaves. | grant; capability; scope; revocation |
| a yes | A permission whose `:covers` is `[:exact-act digest]`: on a UUID of its own, for the act as its maker made it, and used up by the act that is taken under it. | one-time grant; approval |
| run | A party, `:run.<id>`: one sitting of a program, which acts and asks as itself. A give for one run is a give whose holder is the run, lent by its instance, the agent whose run it is; when the instance ends that give, the run's next act is refused. An act carries no sitting. | session; sitting |
| stamp | An act's number in its lane's order, with no gaps. A refused act gets one too. | per-lane sequence number |
| mark | A key that a lane indexes by value, so that a read can ask what points at a value. | secondary index |
| limits | The numbers that a gate holds each act of a lane to: its facts, the entries of its `:based-on`, the bytes of one value and of the act, and the lanes and keys that a setting fact of the act names. They bound what one act writes, not what the lane holds. A lane's own limits are a setting, `[lane :softland.store/limits]`; a number that it does not name is the store's default, and no lane names one over the store's ceiling. | per-tenant limits; quotas |
| the base | The one lane that everyone subscribes to. | |
| the system | The id that makes the base, and each lane for a person: her own, and one that a program of hers asks for. | |

An id (an entity, a who, a lane, a fact's key) is a UUID, or a keyword that
reads back and holds no UTF-16 unit from U+D800 on: no letter outside the first
plane, and none from U+E000 on ([act.clj](softland/store/act.clj),
`id-keyword?`). ASCII and the letters of Latin, Greek, Cyrillic, Arabic, Hebrew,
Han, kana and Hangul, among others, lie below it; so every id can be an end of a
range. A keyword whose letters need a mark, as Devanagari's do, does not read
back by the store's pattern and is no id ([README.md](README.md), 7 December
2026, entry 2). The store's own keys are keywords. A value is nil, a boolean, a
string in which each surrogate is half of a pair, a keyword that reads back, a
UUID, an integer of any width, a finite double, a big integer, a decimal, or a
plain map, vector or set of these ([act.clj](softland/store/act.clj), `value?`).
A keyword in a value is not held to the rule of an id. "Act" and "depot" are
Sid's words. "Key" is the key of a fact; an encryption key would be a "lock".

## The path of one act

```text
maker      a converter, the screen, an agent
  │ an act
  ▼
door       reads the lane's depot; adds the act-id and the time of its server's
  │        clock; checks nothing of the act
  ▼
depot      the lane's line: each act as it arrived, taken or refused, never trimmed
  │
  ▼
gate       decides each act once, in the lane's order, on its form and its standing
  │
  ▼
record     answers: under each act-id, the verdict, the reason, the stamp,
  │                 the time and the act's digest
  │        facts: the current fact at each place, from taken acts only
  │        facts by value: the same facts in the order of their values,
  │                 under the keys that a lane marks
  │        line: each decision of a lane by its stamp, with its answer, and
  │                 the act again as it arrived when the gate keeps it
  │
  ├──▶ door        reads an act's answer back by act-id
  └──▶ read path   reads facts through a stack, once or kept live
```

The parts, and how a thing passes through them, are in
[store/README.md](softland/store/README.md).

## One act, start to finish

An illustration of the rules as built; it was not run. The base says that
chair-7's colour is red and that its material is oak.

1. **Asha makes a lane, asha-draft.** A lane is made by its first act, which
   names no `:permission` and writes the lane's depot on the lane's own entity
   and the lane's first owner permission on `(first-permission-id lane)` (plus
   an `:anyone` see permission on `(first-anyone-id lane)` when opened at
   making) ([gate/first_act.clj](softland/store/gate/first_act.clj),
   `making-act?`). The depot is not hers to choose: the base starts microbatch
   and every other lane streaming (`depot-at-making`). The act's `:who` must be
   the holder or `:system`. A gate checks no sender, so any program that can
   send can make any lane that is not made
   ([store/README.md](softland/store/README.md#what-the-gate-does-not-check-said-plainly)).
   A new lane has no `:anyone` permission unless one is written in the log, and
   reads as building on nothing, marking nothing and holding its acts to the
   store's default limits until a fact says otherwise (`starts-with`). A making
   act may write what the lane builds on and the keys that it marks. It writes
   the lane's limits only when the system makes it, and is then held to the
   limits that it writes; a person's making act that holds limits is refused
   `:only-the-system-writes-limits`, and the lane is not made. When the system
   makes a lane for a person, the same act may also lend to one agent or run some of seeing and
   writing, under her first permission and lent from it: a lane that a program
   asks for is born as it means it, with what it may do there.
2. **She says what it builds on.** A lane has four settings that take a second
   write, each a fact on the lane's own entity: who may read its acts whole, the
   lanes that it builds on in order, the keys that it marks, and its limits. A
   setting can be written again and never retracted. Any standing owner of
   the lane writes the first three. Only the system writes the limits: its
   act of that one fact needs no permission in a made lane, and a limits
   fact from anyone else is refused `:only-the-system-writes-limits`, the
   lane's owner and an act under a yes for that exact act among them
   ([gate/decision.clj](softland/store/gate/decision.clj), `fact-fault` and
   `standing`;
   [README.md](README.md#decisions-of-8-december-2026--only-the-system-writes-a-lanes-limits)).
   A gate checks the act's `:who` and no sender, so who may send an act in
   the system's name is the runtime's part, as of every act. The depot is
   written once
   ([door/declaration.clj](softland/store/door/declaration.clj), `store-keys`).
   Opening a lane to everyone is a permission in the log to `:anyone` (`:see`
   only) or `:anyone-signed-in` (`:see` and `:write`).
3. **She writes a fact:** chair-7, colour, green. The act names her `:who` and
   the permission that it writes under. It can also carry `:based-on`, the
   facts that she read, each with that fact's stamp as her read gave it
   ([act.clj](softland/store/act.clj), `shapes`): six parts in all, with
   `:version`, `:lane` and `:facts`. An act that carries any other part, a
   sitting or an act that it answers among them, is refused `:unknown-part`.
   The depot keeps all of it, and no read gives `:based-on` back
   ([below](#what-cannot-be-got-back-said-plainly)). Whom an act is about, and
   when its maker says that it was made, are no parts of the act: a maker who
   wants either kept says it as a fact of the act.
4. **The store decides.** asha-draft is streaming, so the gate decides the act
   as it arrives, and her ack says that the gate has run and its rows are
   visible. The answer is taken, or refused with a reason; either way the act
   gets the next stamp. The answer that counts is the one that the door reads
   back by act-id. It gives the verdict, the reason of a refusal, the stamp and
   the time, and tells her act from another under the same act-id by the act's
   digest; it never gives the act itself
   ([door/words.clj](softland/store/door/words.clj), `answer` and `acks`). In
   the base the ack says only that the depot holds the act: the answer is there
   once the batch that decides it is committed, so the maker asks again.
5. **Ben tries to read it,** with no permission in asha-draft. A read names its
   lanes as a list, nearest first, or names one lane and takes that lane's
   builds-on list ([read_path/query.clj](softland/store/read_path/query.clj)).
   Named as asha-draft then base, the read leaves asha-draft out, says so, and
   gives red from the base. Started from asha-draft, the read takes asha-draft
   alone, since its list is a fact of a lane that Ben may not see: he gets
   nothing, and the same note
   ([read_path/lanes.clj](softland/store/read_path/lanes.clj), `in-order`).
6. **Asha gives Ben a permission.** A give is an act writing a
   `:softland.store/permission` fact on a fresh UUID, naming `:holder`
   (`:person.ben`), `:allows`, `:covers` (`[:default-group asha-draft]`),
   `:given-by` and `:under`, and optional `:lent-from`. Passing a right to a
   person requires that right inside `:give` (`:everyone` too when granting to
   `:anyone` or `:anyone-signed-in`), whereas lending `:see` or `:write` to an
   `:agent.<id>` or `:run.<id>` comes with holding it. A holder can have more
   than one permission in a lane at once, 32 at most over its default group,
   and `:allows` can be changed in place at an existing UUID
   ([gate/decision.clj](softland/store/gate/decision.clj)).
   Ben reads again from asha-draft and gets green, with the lane that won
   (asha-draft), the fact id and its stamp. The base still says red.
7. **Both change the same place.** Ben writes blue, replacing the green fact by
   its fact id: taken. Asha then writes yellow, replacing the same fact: refused,
   since that fact is no longer current. A replace works only on a fact of the
   act's own lane ([record/rows.clj](softland/store/record/rows.clj),
   `written-by?`), so a fact of the base can only be covered. A fact that names
   nothing to replace becomes current: the last in the lane's order wins.
8. **Asha's connection drops,** and she sends the act again under the same
   act-id. The first decision under an act-id is the only one, and she is given
   it. A different act under a used act-id is not decided again, and its sender
   is told "not mine" ([door/words.clj](softland/store/door/words.clj),
   `answers`).
9. **Ben builds on Asha.** ben-notes builds on asha-draft. A read from ben-notes
   looks at ben-notes, then asha-draft, and no further: the base is not read,
   though asha-draft builds on it. Ben names the base in his lane's list, or
   names the whole list in his read.

   ```text
                 colour    material
   ben-notes       ·          ·        nearest
   asha-draft     blue        ·
   - - - - - - - - - - - - - - - -     a read whose list is asha-draft alone stops here
   base            red       oak       furthest
   ```

   Each read falls down its column until it meets a fact. With the base in the
   list, the colour is blue and the material oak; without it, there is no
   material. How far a read walks is a working answer for Sid
   ([read_path/lanes.clj](softland/store/read_path/lanes.clj), `in-order`).
10. **Ben keeps a read live.** Each change to a place that he watches is pushed
    to him. Two acts on one place can come as one change, so a caller that must
    see every act cannot rest on a live read; a place never comes with an answer
    older than one that came before ([read_path.clj](softland/store/read_path.clj)).
11. **Asha retracts the colour** in asha-draft: chair-7, colour, no value. The
    retract is asha-draft's fact at that place and the nearest, so a read from
    asha-draft finds no colour, and the base's red is hidden too. A read of the
    base alone still gives red
    ([read_path/answer.clj](softland/store/read_path/answer.clj)).
12. **Asha ends Ben's permission.** An end is an act: a permission fact with no
    value, on that permission's UUID. Four parties may end a permission: its
    holder (including a see-only holder, naming that permission or `nil`), its
    `:given-by` under the `:under` permission while that still stands and lets
    her pass what the target holds, a lender above on `:lent-from`, or an owner
    of the lane; an act that would leave no standing owner is refused, and a
    lane can be handed over to a new owner in one act. Ben's blue stays, and the
    log holds his acts. What was `:lent-from` an ended permission falls with it,
    while a person's standing permission (`:lent-from nil`) stays when her
    inviter leaves. A live read whose standing ends leaves asha-draft and says
    so. Giving again after an end is a new permission on a new UUID
    ([gate/chain.clj](softland/store/gate/chain.clj);
    [gate/decision.clj](softland/store/gate/decision.clj)).
13. **Asha's agent lends to its run, and Asha says yes for one act.** Her
    agent, `:agent.bio`, borrows from Asha (`:lent-from` set). It lends to one
    run of its own, `:run.<id>`, a give whose holder is the run and which is
    lent from its own; the run acts as itself under it until the agent ends
    it. Asha can also grant a yes on a fresh UUID whose `:covers` is
    `[:exact-act digest]`, with the digest of the act as `:agent.bio` made it
    before the act has an act-id or a permission
    ([door/digest.clj](softland/store/door/digest.clj), `hex-for-a-yes`).
    `:agent.bio` sends the act under any act-id of its own: it is taken, and
    the yes is used up (`use-row`). The same act sent again under another act-id
    is refused `:permission-used-up`; a try that is refused uses nothing, and a
    permission ID takes one permission for good
    ([gate/decision.clj](softland/store/gate/decision.clj)).

## What the store keeps

Four kinds of thing.

- **The acts.** Each act as it arrived, with all that it carries, is in its
  lane's depot. A lane's acts are one line of one depot partition, and the
  depots are never trimmed ([module.clj](softland/store/module.clj);
  [store/README.md](softland/store/README.md)).
- **What the gate made of each act.** Its answer: the verdict, the reason of a
  refusal, the stamp, the time, and the act's digest, the SHA-256 of its one text
  without the time ([record/rows.clj](softland/store/record/rows.clj),
  `answer-row`; [door/digest.clj](softland/store/door/digest.clj)). The last
  stamp of each lane ([record/tables.clj](softland/store/record/tables.clj),
  `task`). And, under a marked key, each fact again in the order of its value's
  digest, the SHA-256 of the value's one text
  ([record/rows.clj](softland/store/record/rows.clj), `value-digest`).
- **The present.** The current fact at each place, with its value, its act, its
  index in the act, its stamp, its time, its writer and its permission
  ([record/tables.clj](softland/store/record/tables.clj), `facts`). A new fact at
  a place takes the place of the row: the tables are the present, and the history
  is in the depots.
- **Each lane's line.** For each decision of a lane, taken or refused, a row
  under its stamp: the uuid of its act-id, its answer again, the who that the
  act names and its weight; under the same key, the act again as it arrived,
  when the gate keeps it; and a row under the who that the act names
  ([record/rows.clj](softland/store/record/rows.clj), "The line";
  [gate/decision.clj](softland/store/gate/decision.clj), `line-writes`). A gate
  keeps an act again when it weighs no more than 32 MiB from a sender with
  standing: her permission stands, or the act makes its
  lane, ends only her own permissions, or is the system's and writes only the
  lane's limits. It keeps no more than 256 KiB from a sender with none, or
  when the declaration refused it (`kept-bound`). A gate takes no act that it
  could not keep whole: one over 32 MiB that every other check took is refused
  `:too-heavy-to-keep` (Sid, 8 December 2026). An act in its normal form weighs
  the bytes of its one text, 23.7 MiB at most at the store's ceiling, so none
  is refused so; an act in another spelling can weigh more, by the zeros that
  its decimals hide, and its writer sends the normal form (`max-kept-weight`
  has the ground). So an act over its bound is a
  refused one, in its depot alone, and its row says so. A stray, and a
  second thing under a used act-id, are in no line. So the act's bytes are
  kept twice: once in its depot, and once in its line, in the tables.

The tables are made from the depots: a second run of the gates over the two
depots makes the same tables
([decisions of 13 October](README.md#decisions-of-13-october-2026--the-store-comes-out-the-same-when-it-is-run-again);
the proof is named in the [verification map](../test-store/README.md)).

## What can be asked

- **A read,** through the read path: a query written as data
  ([read_path/query.clj](softland/store/read_path/query.clj)). It asks for one
  place, one entity, a range of neighbouring places, or what points at a value
  under a marked key, once or kept live
  ([read_path.clj](softland/store/read_path.clj)).
- **Its lanes,** as a list nearest first, or as one lane and its builds-on list
  ([read_path/lanes.clj](softland/store/read_path/lanes.clj)). A lane that the
  asker may not see is left out, and the answer says so. An asker who is not
  signed in sees only the lanes where `:anyone` holds `:see`. A run asks as
  itself, `:asker :run.<id>`, and sees what is given to it.
- **What every answer names.** For each place: the lane that won, the fact id,
  and the stamp of that fact. A writer names that fact id in `:replaces` and
  carries that stamp in `:based-on`. On request the answer also gives the
  writer, the permission and the time
  ([read_path/answer.clj](softland/store/read_path/answer.clj)).
- **An act's answer,** through the door, by act-id: accepted, refused, nothing
  yet, or not mine ([door.clj](softland/store/door.clj), `answer-of`;
  [door/words.clj](softland/store/door/words.clj)).
- **A lane's acts, by stamp,** through the read path: the decisions of one
  lane from a stamp on, in the order of its stamps, taken and refused, each
  with its answer and the act whole as it arrived; at most a count, and acts
  of a bounded weight in all, and the stamp where the next read begins
  ([read_path/acts.clj](softland/store/read_path/acts.clj)). It is asked once
  and not kept live. Whoever holds a permission that stands in the lane reads
  each decision whole. A visitor of a lane that everyone may see reads her
  own whole and every other as its stamp alone, unless the lane's first
  holder set who may read its acts to everyone. An asker is given her own
  acts in any lane, one that she may not see too, and nothing else of it.
  An act that the gate kept not is given with its answer and the word of
  why.

## What the gate judges

- **The form:** the act's declared shape and rules
  ([act.clj](softland/store/act.clj)), inside the door's declaration, which adds
  the store's keys and the limits
  ([door/declaration.clj](softland/store/door/declaration.clj)). Under a plain
  key a gate reads nothing of a tool's value: it keeps the value's text, counts
  its bytes and, under a marked key, hashes it (`with-texts`).
- **The size:** the declaration counts an act's facts, the entries of its
  `:based-on`, the bytes of each value and of the act, and the entries of a
  setting that names lanes or keys, and refuses an act over the store's
  `ceiling` before a gate reads any fact of its lane: only the answer under the
  act's act-id and the lane's last stamp, which every decision reads. A limit
  over the ceiling is refused so too, and so is a value with a part that EDN
  writes as one token outside a string, a number or a keyword, of more
  than 65,536 characters, in any lane (`max-token-text`). A gate decides
  the sender's standing first; then it reads the lane's limits and holds the
  counts to them, the default where the lane names none (`held-to`). So the
  answer to a sender with no standing says nothing of the lane's numbers. An
  act is held to the limits that the lane's line holds before it, so a change
  of limits holds from the next act on, and a making act to the limits that it
  writes. The lanes that a builds-on fact names, and the keys that a
  marked-keys fact names, are counted in the fact that an act writes, not in
  what the lane holds. A refusal for size names the bound and whose it is:
  `:too-many-facts` for the lane's number, `:too-many-facts-for-the-store` for
  the ceiling, and so for each limit (`size-words`). A fault of a rule is the
  act's word whatever its counts.
- **The standing:** the permission UUID that the act names stands in the record
  for the act's `:who` (or `:anyone-signed-in` for a signed-in person), covers
  the act (`[:default-group lane]` or an unused `[:exact-act digest]`), every
  lender above it on `:lent-from` stands, and the
  effective `:allows` permits what the act writes
  ([gate/decision.clj](softland/store/gate/decision.clj);
  [gate/chain.clj](softland/store/gate/chain.clj)); or `:permission` is `nil`
  and the act makes a lane that is not made
  ([gate/first_act.clj](softland/store/gate/first_act.clj)) or only ends
  permissions its `:who` holds.
- **A replace:** the fact that an act replaces is current, in the act's own
  lane ([record/rows.clj](softland/store/record/rows.clj), `written-by?`).
- **The store's own keys:** six, each with its shape, its entity, and whether
  it takes a second write: `:softland.store/depot`,
  `:softland.store/permission`, `:softland.store/who-may-read-acts`,
  `:softland.store/builds-on`, `:softland.store/marked-keys`, and
  `:softland.store/limits`. A retract
  under any store key other than `:softland.store/permission` is refused; under
  `:softland.store/permission` it ends that permission
  ([door/declaration.clj](softland/store/door/declaration.clj), `store-keys`).
- **Who writes a setting, and who ends or changes a permission:** any standing
  owner of the lane writes three of its four second-write settings, and only
  the system writes the fourth, its limits; a permission is
  ended by its holder, its giver (while her `:under` stands and passes it), a
  lender above on `:lent-from`, or a lane owner, and every act leaves at least
  one standing owner on the lane
  ([gate/decision.clj](softland/store/gate/decision.clj)).
- **How many one holder holds:** no act leaves a holder with more permissions
  over a lane's default group, not ended, than a read of the holder's rights
  takes whole ([gate/decision.clj](softland/store/gate/decision.clj),
  `holders-fault`). A permission that fell with one above it does not count:
  it keeps its key until a give to its holder would pass the bound, and that
  accept takes the key out. One who holds a permission only through everyone
  lends a holder nothing that it already borrows from the same permission.

What a gate does not check is said plainly in
[store/README.md](softland/store/README.md#what-the-gate-does-not-check-said-plainly).

## What nobody can forge

Five things are made by a gate, from the act and its own rows: an act's stamp,
its verdict, its digest, the order by value under a marked key, where a read
finds a place only when a gate wrote that value there, and the use of a yes for
one act, the end at the yes's place that the accept of its act writes. Everything
else is what a maker said: its `:who`, all that its act carries, and every fact
of a tool.

## What the store promises

- An act is taken whole or refused whole.
- In a lane, acts have one order, the stamp, with no gaps and with the refusals
  in it. Between lanes there is no order, except where one act names another.
- A depot is never changed and never trimmed. The tables hold the present.
- A second run of the gates over the depots makes the same tables.
- The time on an act is a label: no gate orders or decides by it
  ([decisions of 14 October](README.md#decisions-of-14-october-2026--order-and-time-apart);
  [gate/stamp.clj](softland/store/gate/stamp.clj)). The act has no part for a
  maker's own clock.

## What cannot be got back, said plainly

- **What an act carried besides its facts,** for an act over its bound, or
  for an asker who may not read it whole. The depot holds its `:based-on` and
  `:version`; the
  line holds the act whole when the gate kept it
  ([record/tables.clj](softland/store/record/tables.clj), `things`), and the
  read of a lane's acts gives it to whoever may read it whole. An act over
  its bound is in its depot alone. The read of acts reaches an act by its
  stamp; whether a read should reach "the whole act from a fact" is not
  decided
  ([decisions of 11 and 12 October](README.md#decisions-of-11-and-12-october-2026--reading-back-out),
  entry 7).
- **An act by its act-id, in one read.** The read by act-id gives the act's
  answer, its stamp among it, and not the act. No row keeps where in its
  partition the act is ([gate/stamp.clj](softland/store/gate/stamp.clj);
  [record/rows.clj](softland/store/record/rows.clj), `answer-row`). The line
  keeps it by its stamp: a second read, of the lane's acts from that stamp
  and one at most, gives it to an asker who may read it.
- **A fact that was replaced, and the facts that one act wrote.** A table holds
  the current fact at each place. A fact's row names its act, and no table is
  kept by act ([record/tables.clj](softland/store/record/tables.clj)).
- **A lane's refusals alone.** The read of a lane's acts gives each of its
  decisions in the order of the stamps, refusals among them; no read gives
  the refusals and nothing else.
- **Every fact under one key,** in one read.
- **Who sent an act.** For the store, `:who` is what the sending program said.
  Beyond its form as an author party, a gate holds it only against the
  permission UUID that the act names (which is public in the record), or against
  the form of a making act, of a self-end or of the system's limits act, and
  against `:system` for a fact under the limits key. A gate checks no sender
  ([store/README.md](softland/store/README.md#what-the-gate-does-not-check-said-plainly)).
- **A table that only the read path can read.** Each program that can open
  Rama's ports is trusted with the whole store, in any person's name. The one
  check of who may see is in the read path, which is a client
  ([decisions of 11 and 12 October](README.md#decisions-of-11-and-12-october-2026--reading-back-out),
  entry 4).
- **A forget.** The store can forget nothing until a later build
  ([decisions of 12 October](README.md#decisions-of-12-october-2026--before-real-data-is-kept),
  entry 2).
- **A computation over facts.** The store keeps facts and reads them back; it
  computes nothing over what they say.

## Not decided, and not built

Each is said in full where its code is.

- How far a read walks from a lane: its own list and no further is a working
  answer ([read_path/lanes.clj](softland/store/read_path/lanes.clj),
  `in-order`).
- Groups of acts smaller than a lane, two-way multi-target references
  (`refer`), and keeping
  concurrent replacements of one fact to raise the conflict at read
  (`src/proposal/permissions-2026-11-27/PERMISSIONS.md`, sections 6, 9 and 12).
- Changing a made lane's depot, or starting a lane on the other depot
  ([README.md](README.md#decisions-of-28-november-2026--the-form-of-an-act),
  entry 3).
- How deep a `:lent-from` chain can be (`max-chain-depth` in
  [gate/chain.clj](softland/store/gate/chain.clj)), and how deep a value
  nests (`softland.store.gate-measures`, D5). The store's ceiling of a lane's
  limits rests on Sid's calls of 7 December 2026, its grounds beside `ceiling`
  in [door/declaration.clj](softland/store/door/declaration.clj).
- How a person changes the limits of a lane that is already made. Only the
  system writes them, and the lane's owner asks: the word by which she asks,
  what answers, and where an ask and its answer are kept are not built, and
  none of it is decided
  ([README.md](README.md#decisions-of-8-december-2026--only-the-system-writes-a-lanes-limits)).
  Today the runtime's `:make-lane` passes its caller's limits to the system's
  making act, and no word changes them afterwards. Its caller is an agent
  that its person made, and never the person: so today only an agent sets a
  lane's limits, at the lane's making, and the lane's owner cannot, at the
  making or after.
- A gate's check of a key's grammar. Sid decided that each lane holds a copy of
  each grammar that it uses, and that a gate reads it on its own task
  ([decisions of 7 October](README.md#decisions-of-7-october-2026--the-stores-module),
  entry 5). The check is not built
  ([door/declaration.clj](softland/store/door/declaration.clj)).

## The numbers, and where each is set

| What is bounded | Where it is set |
|---|---|
| The facts of one act, the entries of its `:based-on`, the bytes of one value under a plain key and of the act, the lanes that one lane builds on, and the keys that it marks | each lane's own, in its fact under `:softland.store/limits`; where it names none, `default-limits`, [door/declaration.clj](softland/store/door/declaration.clj); no lane over `ceiling`, nor under `floor`, the same |
| The characters of an id or a key | `max-id-text`, the same |
| The characters of one part of a value that EDN writes as one token outside a string, in every lane | `max-token-text`, the same; the wire's scan of a frame shares it |
| The weight of an act that a gate keeps again, from a sender whose permission stands | `max-kept-weight`, [gate/decision.clj](softland/store/gate/decision.clj) |
| The same, from a sender with none, or for a thing that the declaration refused | `max-kept-weight-with-no-standing`, the same |
| How deep a value nests, and a permission | `max-depth`, [act.clj](softland/store/act.clj) |
| The permissions over a lane's default group that one holder holds there, not ended | `max-holder-permissions`, [record/rows.clj](softland/store/record/rows.clj) |
| The lanes that a read names, 65; a read through one lane takes it and each lane of its builds-on fact, so as many as the ceiling lets a lane build on and one | `max-lanes-of-one-read`, [read_path/query.clj](softland/store/read_path/query.clj) |
| A read's runs, checks, pushes and wait | `default-numbers`, the same |
| The decisions of one read of a lane's acts, and the weight of its acts in all | `:max-acts-of-one-read` and `:max-thing-weight-of-one-read`, the same |
