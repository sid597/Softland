# The store — source entry

This tree holds the code of the store that is built to stay. The implementation
lives beneath [softland/](softland/README.md). It holds the act: the one form of
what a maker gives to the store, and the check of that form. And it holds the
store's Rama module: the two depots of acts, the streaming gate and the
microbatch gate, the one walk by which both decide a thing, the record that each
gate keeps, and the reads by act-id. The module has those two depots and no
other. And it holds the door: the client code that takes a maker's act into a
depot, with the time written on it, and reads its answer back. And it holds the
read path: the client code by which a fact comes back out to a caller, once or
kept live.
The pure code owns no state. The module's state, the two depots and the records,
is durable in the cluster that runs it. The door owns no state: it borrows four
handles of Rama's client and holds one number, fixed at its opening. The read
path's state is the memory of one process: who looks at what, and the pushes
that they share.

The store comes out the same when its gates are run again over its two depots:
a gate reads no clock and no table of the other gate, and the acts of a lane
are one line in one depot partition. The
[decisions of 13 October 2026](#decisions-of-13-october-2026--the-store-comes-out-the-same-when-it-is-run-again)
say why, and the [verification map](../test-store/README.md) names the proof.

The rig (`src/proposal/rig-2026-09-25/`) is an example build, not a source: no
namespace of this tree requires it.

The store as a model, what it keeps, what can be asked of it, what it promises
and what cannot be got back from it, is in [MODEL.md](MODEL.md). Read it before
the parts.

Start with the question you are carrying:

| Question | Enter here |
|---|---|
| What does the store keep, what can I ask of it, and what does it promise? | [MODEL.md](MODEL.md) |
| What can I read back of an act, and what can I not get back? | [MODEL.md](MODEL.md), "What cannot be got back, said plainly" |
| Which of the store's answers can nobody forge? | [MODEL.md](MODEL.md), "What nobody can forge" |
| What is in this tree, and what state does each part own? | [softland/](softland/README.md), then [store/](softland/store/README.md) |
| What is an act, and why is a thing refused as one? | The namespace docstring of [act.clj](softland/store/act.clj), then its two declarations, the shape and the rules |
| What happens to a thing that arrives on the streaming depot, and why is it refused? | [store/](softland/store/README.md), "How the parts relate"; then the namespace docstring of [streaming_gate.clj](softland/store/module/streaming_gate.clj) |
| What happens to a thing that arrives on the microbatch depot, and when is its answer readable? | [store/](softland/store/README.md), "How the parts relate"; then the namespace docstrings of [microbatch_gate.clj](softland/store/module/microbatch_gate.clj) and of the walk that both gates call, [walk.clj](softland/store/module/walk.clj) |
| How does a maker's act get into the store, and how is its answer read? | The namespace docstring of [door.clj](softland/store/door.clj), then [door/](softland/store/door/README.md) for its choices and its words |
| How does a fact come back out to a tool, once or kept live, and what is it told of a lane that it may not see? | The namespace docstring of [read_path.clj](softland/store/read_path.clj), then [read_path/](softland/store/read_path/README.md) for its choices and its words |
| How are the tables made again, and how do I know that a second run gives the same? | A second module that mirrors the two depots and calls `add-gates-and-reads` of [module.clj](softland/store/module.clj) runs the store's own gates over them from their beginning. The [verification map](../test-store/README.md) names the proof that does it and compares every table |
| What does the gate not check? Which choices are the builder's, and which words did a session make? | [store/](softland/store/README.md): "What the gate does not check", "Engineering choices", "Words a session made" |
| What did Sid decide about the form of an act? | [Decisions of 6 October 2026](#decisions-of-6-october-2026), below |
| What did Sid decide about ending a permission, giving it again, and what a permission covers? | [Decisions of 20 and 21 November 2026](#decisions-of-20-and-21-november-2026--a-permission-ends-and-what-a-permission-covers), below |
| Why is a 33rd permission to one holder in a lane refused, and whose call is it? | [Mends and a decision of 7 December 2026](#mends-and-a-decision-of-7-december-2026--a-holders-permissions-the-letters-of-an-id-and-strings), entry 1, below |
| Which letters can an id hold, and why not every letter? | [Mends and a decision of 7 December 2026](#mends-and-a-decision-of-7-december-2026--a-holders-permissions-the-letters-of-an-id-and-strings), entry 2, below |
| Why is a string with half of a surrogate pair alone refused, by a gate, the door and the wire? | [Mends and a decision of 7 December 2026](#mends-and-a-decision-of-7-december-2026--a-holders-permissions-the-letters-of-an-id-and-strings), entry 3, below |
| Who writes a lane's limits, and why is its owner refused? | [Decisions of 8 December 2026](#decisions-of-8-december-2026--only-the-system-writes-a-lanes-limits), below |
| What is a stamp, and where is the time on an act? | The namespace docstring of [stamp.clj](softland/store/gate/stamp.clj); [Decisions of 14 October 2026](#decisions-of-14-october-2026--order-and-time-apart), below |
| Where can I challenge a behavior with an existing check? | [Verification map](../test-store/README.md) |
| What does the store rest on in Rama and not know? | [Open questions about Rama](OPEN-QUESTIONS-rama.md) |

"Act" is the word in this tree. The rig's code says "offer" for the same thing.

This tree has its own classpath, in two aliases of the root `deps.edn`. Both hold
`src-store` and `test-store` as `:replace-paths`. So the root `src` and
`resources`, the rig and the root's other dependencies are on neither, and a
require of any of them from here fails at load.

- `:store` holds Clojure alone as `:replace-deps`. The pure code and its three
  proofs run on it, the read path's five pure namespaces with their proof among
  them. It is the guard that the pure code
  needs nothing else: a pure namespace that came to require Rama would fail to
  load here.
- `:store-module` holds Clojure and Rama (`com.rpl/rama` 1.6.0), and the same JVM
  options. The module and its proof run on it, and so do the door and its proof,
  the read path with its proof and its measures, the proof that runs the gates
  again over the depots, and the measures of the gates. It is a whole alias and not an
  addition to `:store`: with Rama in `:store`, the guard above would be gone.
  Rama's helper library is left out; the module uses none of it.

The store requires JDK 21 or later, on every JVM that runs a door or a gate.
The one text writes a double with the JDK's `Double/toString`, which since JDK
19 gives the shortest text that reads back as the same double; an older JDK
writes some doubles otherwise (2e23 as `1.9999999999999998E23`, not `2.0E23`),
so two JVMs would take two digests of one act, and her signature signs one of
them. The door's proof pins those texts, and the bytes of the ids, both
digests and a signature, as literals (sitting 3, A2's line 8). The store
writes no text of a double of its own. `softland.store.door.text` asks the JVM
to write 2e23 as it loads, and throws when the text is not `2.0E23`, so a door
or a gate on JDK 17 or 18 does not start (`check-double-text!`).

Follow folder map → namespace docstring → function docstring, and read only the
branch that the question needs. A folder map explains its immediate children.
What a function takes, gives and does not handle is in its docstring. The
[rules for explanations](CLAUDE.md) of this tree govern this hierarchy: update a
function's docstring and the affected parent map in the same change as the code.
A source description is not a run; what a check observed belongs to the
verification tree.

## Decisions of 6 October 2026

Sid made these decisions on 6 October 2026, on a printed sheet. Where an entry
says "Sid decided", the answer is his tick. Three boxes were blank (6b, 6c and
11 C/D). For 6b and 11C a session proposed an answer and Sid agreed in chat the
same day; those entries say so. 6c is open only if he strikes 6b.
Some values are kept from today's code and were not decided; those entries say
so too. In Sid's words, these are high level, and he needs them here at least
until everything is built out. The words that they use are in the namespace
docstring of [act.clj](softland/store/act.clj).

Where each answer is in the record. He typed 1 A, 2 A, 3 A, 7 A, "8b-yes",
10 A and 11 A in one line (‹d4fd70ba›). The same line holds his question on 9,
"I think i need more explanation around 4,5,6", "for 12 a vs b???", and where
these go: "write in src-store/readme.md because these are high level and need
them there atlest we build everything out". His ticks are on three photographs
of the sheet, on his next line (‹61dbaec7›). The record keeps no image. A
session read the photographs and wrote down a mark for each question
(«3d4ee664»); for 4, 5, 6a and 12 that reading is all that the record holds.

1. **The act is the one form and the check of it; nothing else.** Sid decided.
   `act.clj` makes no act-id, and has no stand-in sealed form and no digest.
2. **The one form is the maker's act.** Sid decided. It is what a converter
   gives, before the door touches it. The door's additions (the act-id, the
   class, the seal) are the door's own small declaration, which contains the
   maker's; a gate checks what arrives against it. Since then the class is
   called the depot (9 October), the door also writes the time, and the seal
   was set aside on 12 October (entry 2 of that day): the door adds the
   act-id, the depot and the time. Since 28 November 2026 it adds the act-id
   and the time: a lane's depot is the lane's own fact (entry 3 of that day).
3. **The seal is below the form.** Sid decided. The act holds plain values. The
   door seals, and a gate refuses an unsealed value by its own rule. So the act
   has no sealed bytes, no lock id, no store keys, no placed keys, no mark, and
   one kind of fact. Its half on sealing was set aside on 12 October (entry 2
   of that day): the door seals nothing, and the store keeps no locks.
4. **Parts: `:version` and `:session` required; `:because-of` and
   `:claimed-when` optional.** A session's default, Sid's to turn: no line of
   his says it. It is a session's reading of his tick on the photographs
   («3d4ee664»). The picks of a session's that he had been shown that day
   said of the version the opposite: "version marker … the door adds it,
   not the maker" («a78296bc»; `src/proposal/design-pitfalls-review-2026-11-26/run-5-pages-that-say-decided.md`, break 4). The version is the edition of this
   list of parts, and the code knows 1. `:because-of` is an act-id.
   `:claimed-when` is an integer, the maker's own clock, a claim. Expected
   versions are not a part: `:based-on` and `:replaces` carry them. On
   28 November 2026 `:claimed-when` left the act (entry 2 of that day).
   On 2 December 2026 `:session` and `:because-of` left the act (entries 2
   and 3 of that day).
5. **The class and the act-id are not parts of the act.** A session's
   default, Sid's to turn: a session's reading of the photographs, as for
   entry 4. The
   door reads the layer and adds the class; an act that the store places
   itself always carries the class. The door makes act-ids: a session's
   default, Sid's to turn; the picks that he had been shown said "the maker
   makes the id (a random UUID) and the door completes the name"
   («a78296bc»; the same review, break 4). An act-id is
   `[layer class uuid]`: three slots, no scheme word, the last a random UUID.
   (That is the act-id of then. Since 28 November 2026 it is `[lane uuid]`,
   and no act-id names a depot: entry 3 of that day.)
   Sid asked on 7 October why it was called a name when "act-uuid" would be
   understood (‹9b8f461f›); it holds more than the UUID, so a session wrote
   act-id — his to change. The act still refers to
   act-ids, so the shape of an act-id stays declared. Derived from two of his
   rulings (the door makes the act-id; a series gets all its act-ids before its
   first act is sent), not his tick: act-ids are given on request, ahead of
   sending. The two class words are `:streaming` and `:microbatch`. Sid
   decided: they are his words for the two kinds of depot, "my streaming and
   microbatch" (‹12c9bd22›). What a later change of the two words would cost,
   read and not run: the word is in every act-id, and an act-id is in the
   log, with its own act and in each act that names it. (Of the act-id of
   then: since 28 November 2026 no act-id holds the word, entry 3 of that
   day.) Rama can write the
   records of a log again at a module update
   (`/mnt/data/projects/research/softland/rama-reference/docs/14-depots.md`, line 288). No key of a table holds
   the word (`answer-key` in `softland/store/record/rows.clj`).
6. **A fact is the named slots `{:e :k :v :replaces}`.** Sid decided:
   `:replaces` is optional, a fact id; `:v` is optional; a fact has no mark.
   Proposed by a session for a blank box (6b) and agreed by Sid in chat on
   6 October: a fact has no layer of its own. His words to the session's
   picks: "I think we agree on this" (‹61dbaec7›). When a session then wrote
   the box down as pending, he asked the same day "how did you come to the
   conclusion that this is pending?" (‹1aa6cc3b›). Also blank (6c): where a fact that
   names another layer is refused, on the face of the act or in the gate's
   decision; moot while 6b stands. Kept from today's code, not decided:
   a fact with no value is a retract.
7. **The rig is an example.** Sid decided. Its findings are evidence. No line of
   the form, no name and no call shape comes from its code.
8. **A permission is structured, and required.** Sid decided. It is
   `[who layer granted-in]`, or `[who layer granted-in parent]` where the parent
   is a permission. An act without one is refused `:no-permission`. One rule
   stays in the form: the permission's layer is the act's layer, else
   `:permission-not-in-layer`. Whether the permission stands is the gate's.
   Kept from today's code, not decided: a permission is 4 levels deep at most.
   A fact, checked on 12 October: the rig's code holds the same limit of four,
   and counts it as "root, session, agent, tool"
   (`src/proposal/rig-2026-09-25/src/rig/store/permit.clj`, line 22). On
   12 October he said yes to lifting it (entry 6 of that day). That build is
   done: a permission is now as deep as a value can be
   (`softland/store/act.clj`, `nesting`), and how deep stays his to say.
9. **An id is a readable keyword or a UUID; a key is a readable keyword only.**
   Sid decided the half on an id. The ids are an entity, who, a layer, a
   session, a subject and the layer slot of an act-id. A key is a fact's `:k`.
   The half on a key is a session's (found on 9 October). The question put to
   him was what an id is, and his line was "how can it be a keyword????? we
   can have10^x no of ids where will we find the keywords for them???"
   (‹d4fd70ba›). The session that answered wrote "Keywords were the rig's
   choice" and proposed the split itself, "a key is a keyword" («a78296bc»);
   no line of his takes up that half. On the photographed sheet a session
   read his tick at A, and beside it a note in his hand, "Keyword + uuid ???"
   («3d4ee664»).
   The rulings file of September says, in a session's words, "Keys are ids;
   word and grammar are facts about them", and lists "Keys as ids: confirmed"
   among the nine of 24 September. On that day he picked "5 (keys as ids):
   confirm" on a form of ten questions that a session built; it was the
   option that the form marked as the session's own lean (the rulings file,
   its last section). He has not ruled between the two. Until he
   does, the code holds a key to a readable keyword (the queue, K5). On
   28 November 2026, asked to confirm "both", he answered yes (entry 1 of that day).
10. **The microbatch hash entity is no part.** Sid decided. The depot derives
    it. On 13 October he decided that every act is placed by its layer key,
    the base too (entry 3 of that day): the microbatch depot derives no entity,
    and it places a thing by its `:layer` as the streaming depot does.
11. **`:based-on` is a map from a fact id to a carried stamp.** Sid decided.
    Proposed by a session for a blank box (11C) and agreed by Sid in chat on
    6 October: an outside thing is recorded as a fact first, so its basis is
    that fact. It rests on the same two lines of his as 6b (entry 6). Kept
    from today's code, not decided: the part is optional, and empty when absent.
12. **A carried stamp is an integer.** Sid decided. Kept from today's code, not
    decided: a carried stamp is below 2^62, an act names 256 subjects at most,
    and a value is inside 32 collections at most. On 28 November 2026
    `:subjects` left the act, and its limit with it (entry 2 of that day). A fact, checked on
    12 October: the rig's code holds the same three numbers
    (`src/proposal/rig-2026-09-25/src/rig/store/envelope.clj`, lines 74 to
    87). He asked on 6 October "is 2^62 big enough" (‹61dbaec7›); the record
    holds no answer to it. Closed by a session on
    6 October, waiting for his word: a carried stamp is not below zero, because
    no gate gives one. On 14 October the bound of 2^62 went: no gate reads a
    carried stamp, so its form alone holds it (entry 2 of that day).

## Decisions of 7 October 2026 — the store's module

Sid answered these in chat on 7 October 2026, one by one, on the sheet "The
store — the questions the gates need". The record holds his answers as three
lines of that morning: ‹27882354›, ‹32f65085› and ‹9b8f461f›. Words in
quotation marks are his, as he typed them. A reason that a session gave him
before he answered is marked as the session's. They shape the module built
next: the
depots, the gates and the record. As each part is built, its folder's README
carries the decision that shapes it and this section points there. What is not
yet decided is queued in
`src/proposal/backend-on-rama-2026-10-02/decisions/OPEN-QUESTIONS.md`; answers
never live there.

1. **Two depots, one for each gate: the streaming depot and the microbatch
   depot.** Sid decided (F6 A, Q7 a; ‹27882354›). The builds of 8 to 13
   October added three more: a depot of the clocks of batches, and a depot of
   answers for each gate. On 13 October he took the three out (entry 5 of that
   day). The module has these two.
2. **The record is in the gates' PStates.** Sid decided (F2 A). His line
   (‹27882354›):
   "f2 - A, note to self- it is recomputable given the version a act was
   proposed at it will be rejected every time so storing it a new
   depotdoesn't make sense". The build found that a second run of a gate
   over the acts depots did not give the same record. On 12 October he
   decided that what a gate decided also goes into a log (entry 1 of that
   day). On 13 October he took that log out again and had the store built so
   that a second run does give the same record (the aim and entry 5 of that
   day), with the version of the act as what a rule belongs to (entry 6). So
   his note of 7 October holds as he wrote it. The gates' PStates stay the
   record that the door and every read use.
3. **The members of a layer set its class, as a fact on the layer.** Sid
   decided (F1 A; ‹27882354›). The "third switch" of the 2 October drawing was never his
   agreement; this is.
4. **The base is a microbatch layer; every other layer starts streaming.** Sid
   decided (F4 C). Of the other layers: "members choose yes, default is
   streaming yes" (‹27882354›). Of the base: "Base:: Microbatch I think ...
   why should it be streaming??? instant vs a few ms", and his heuristic, in
   his words (‹32f65085›):
   "i think one heuristic is when I am doing personal work somethign I am
   engaging with directly and i know it is supposed to be fast like editor,
   canvas, 3d roaming around, live collaboration .. people expect it to be
   interactive .. if they are subscribed to something some other layer the data
   is coming from somewhere else that is not marked as live collaboration is
   fine to come a little bit delayed wdyt??"
   A session's, from that: the base, which everyone subscribes to, is the
   extreme of the second kind. His "a few ms" is not the build's figure; see
   entry 8 of 11 and 12 October, "The base's second is fine". What he means
   by the base is said on 13 October, under "What the base is"; that its acts
   are one line is entry 3 of that day.
5. **Each layer holds a copy of each grammar it uses; a gate reads on its own
   task.** Sid decided (F5 A). He asked "what is the cost of holding a copy vs
   fetching it from another task??" (‹27882354›), and met a session's answer
   with "copy .. i agree with your logic here" (‹32f65085›). The logic is the
   session's: a copy is bytes and a rare write; a fetch is a cross-task hop on
   every act. On 13 October he took the same side for the base's rows: a
   copy on every task (entry 4 of that day).
6. **The door reads a streaming act's answer from the record by act-id; the
   ack is a signal.** Sid decided (Q22 A): "so yeah A it is", after "ahh i
   understand why", where he says a session's reason back to it, "Because the
   ack can fail to carry it" (‹9b8f461f›). The session's reason in full: an
   ack can fail to carry the answer — an error for an act the gate accepted —
   and a microbatch act never has one.
7. **A rule for all code: what leaves a decision — an ack, a bell, a
   promotion's second act — is a signal; the truth is the record; read it by
   act-id.** Sid decided (F7 A), by the same line as Q22. He had asked of the
   two as one, "q22 & f7:::" (‹32f65085›); a session answered the two under
   one heading and gave its letters, "Q22 A, F7 A" («a02f36a4»); his "so yeah
   A it is" (‹9b8f461f›) is one answer to that. A gate reads its own record by
   act-id before it decides, so a repeat is answered, not decided twice.
8. **The gate refuses a setting key on an entity that is not the act's layer,
   as a recorded decision.** Sid decided (F8 C): "f8 C ok" (‹9b8f461f›), after
   "f8::: wdyt???" (‹27882354›) and "f8 :: still don't understand"
   (‹32f65085›). The reason is a session's, which it gave him before he
   answered («a02f36a4»): the door may warn early; the gate is the authority,
   because anything can append to a depot without the door, and the one form
   knows no store keys (decision 3 of 6 October). What can reach a depot is
   his decision of 12 October (entry 4 of "reading back out").
9. **The three limits are targets to optimise toward; the rig's measurements
   are the starting point, not a ceiling.** Sid decided (F9 b, c): "The limits
   are what we should be optimising for what we measured is starting point
   maybe a better optimised sytem will perform better", and "idk lets go by
   whats measured and we will know better when we build more and optimise"
   (‹27882354›). Two nodes on one machine is a question for production (F9 a):
   "it is fine to punt to later when i go to production" (‹32f65085›).
10. **The act's id is called act-id.** Sid asked why it was called a name when
    "act-uuid" would be understood (‹9b8f461f›); it holds more than the UUID —
    `[layer class uuid]`, the layer and the class route the act and find its
    answer (the act-id of then; since 28 November 2026 it is `[lane uuid]`,
    entry 3 of that day) — so a session wrote act-id; the word is his to change. **The word
    "class"** (streaming or microbatch) is borrowed and not accepted; it stays
    until Sid gives one. He gave it on 9 October: "depot" (entry 4 of that
    day). The code says "depot" since the rename of that day.

## Decisions of 8 October 2026 — who acts, and what the store reads

Sid answered these in chat on 8 October 2026, against a list of eight that the
build session put to him: the two questions of its own sheet (K1, K2) and six
rows of the sheet "The record, and who acts". Words in quotation marks are his,
of that day unless a date is given. The record holds his answers as two lines,
‹f3f530b8› and ‹751c2af7›; an earlier line, ‹d05a12e6›, holds the first five
of the eight. Their day in the record is 7 October, by its clock; by his it
was 8 October. Where a session read his answer onto a row, the entry says so.
He struck none of those readings that day; for one of them his own words on
the row were that he did not understand the question (entry 3). They shape
the gates' check of a permission, the making of a layer, the stamp and the
seal.

1. **The system stands at the top of the base's chain.** Sid decided (E1·H8
   A): "system" (‹f3f530b8›). His line of 6 October (‹ddf13d17›) names the
   three that act: a user, a
   group, or "the system basically software"; "if it is a system level thing
   like we as the architect of it are trying to do then it comes under that
   part".
2. **A signed-in user has a personal layer and a permission in it, without
   asking.** Sid decided (K2): "the user already is logged in as a user so
   they automatically have their personal layer and permissions" (‹f3f530b8›).
   A user who is not signed in is "just roaming around on what is open by the
   system or world group". He agreed, with "2. ok" (‹751c2af7›), to this form
   of it, which a session wrote: the system makes the layer and
   the permission at the first sign-in, and the person who creates a group
   makes the group's layer. The builder's part, not his: each layer is made by
   one act, its first, so that the making of a layer is in the acts depot
   (decision 2 of 7 October). When the system makes a personal layer, that
   act's who is the system and the permission that it names is the person's;
   his decision does not say under which permission the system acts there.
   Sign-in is not built.
3. **Permission is a hierarchy that ties back to one person.** Sid decided: a
   permission "ties back to a single individual", however deep the groups and
   agents go; to walk back along it comes down to who created the group,
   "invited who, who gave the permission to do xyz in their group". An act in
   a personal layer comes under the person's own permission (‹f3f530b8›). A
   session read three rows from this: each actor acts under
   its own permission (E4 A); whoever holds a permission can give one beneath
   it (E2 A; Sid: "I answered this in 4 imo"); the top of a chain is a person,
   or the system for the base, and never a session (E3·H7 B). The third is a
   session's reading and not his answer. His words on that row were "what and
   why is this question??? no me understand". A session replied that his
   fourth answer settles it («c738ecc3»), and his next line answered rows 2
   and 8 only (‹751c2af7›). The rulings file of September has, in a session's
   words, "The session is the root". The row waits for sign-in (the sheet
   "Before real data is kept", last page). On 9 October he
   decided that the system can hold many layers (entry 3 of that day), so
   "for the base" in this reading is no limit.
4. **A stamp holds the clock time and a counter.** Sid decided (H2 A):
   "clock-time+counter" (‹f3f530b8›). Whose clock, and what the counter
   counts, are his decisions of 13 October: the clock of the server that runs
   the door, written on the act before the depot, and a number counted per
   layer (entries 1 and 8 of that day). No gate reads a clock. Replaced on 14
   October: order and time are apart, and the stamp holds no time (entry 1 of
   that day).
5. **The store's keys in this build are three: the class, a permission, and
   the door's request for locks.** A session proposed the list (K1 A). Sid:
   "idk what else is missing or could be missing, so lets go" (‹751c2af7›). No
   layer names an owner as a fact. The words are his to change: "class" is borrowed
   (decision 10 of 7 October), and the request for locks is written
   `:lock-request`, a session's plain word, because "lease" is the rig's.
   Since then the class is the depot (9 October), the request for locks left
   the store's keys on 12 October (entry 2 of that day), and the read build
   added three settings (11 and 12 October, entries 1, 2 and 6): the store's
   keys are five (`softland/store/door/declaration.clj`, `store-keys`).

## Decisions of 9 October 2026 — the door's four questions

Sid answered these in chat on 9 October 2026, on the sheet "The door — four
questions before it is built": "4B and all else A" (‹15af6243›). Words in
quotation marks are his, of that day unless a date is given; some are
dictated, and are given as the dictation has them. The record holds his lines
of that morning as ‹941a29a5›, ‹85a64cfb›, ‹5ea945a8›, ‹a3dfb1b8›, ‹6d5e8c3c›
and ‹15af6243›, and two later ones as ‹ccc88e16› and ‹1a5ec25a›. It holds
‹6d5e8c3c› as a long prompt, where it cannot tell his typing from a paste.
What a session drew from an answer is marked as a session's. No code changes with them: for three the gates already do what he
chose, and the fourth waits for two words.

1. **A person's id says nothing: it is a UUID. Her sign-in accounts are joined
   to it by links that the store can erase.** Sid decided (?4 A). He asked
   first: "a person can sign in with multiple accounta so how will that work",
   as when "i want to replace my google account with a new one or disable my
   old google and use githib"; "if we go with uuid that would still be
   possible????" It is. The id is the person's and not an account's, so an
   account is added, replaced or removed by its link, and no act changes.
   A session's, from that: there is a link for each account, where the sheet
   said "one link"; the id is the store's own random id, never the number
   that Google gives an account; what a person is called is a fact about her,
   and not the link; and nothing that is written plain in an act is made from
   the person, her own layer's id and a session's id too, or the record names
   her there. Acts about her carry the same id in `:subjects`, so forgetting
   a person meets this at H11. Since 28 November 2026 an act has no
   `:subjects`: an act about her names her in a fact (entry 2 of that day). No code makes a person yet. Open, for sign-in:
   the queue, K7 to K10.
2. **One lock seals one value.** Sid decided (H1 A): "I think my stance is A.
   Because given A, any tool user layer group can decide by themselves what
   uh, a log delete means for different kind of values for their tool or
   layer" (‹5ea945a8›, dictated; "log" is the lock). His frame: "this is only about what
   gets deleted", and "how much uh, control do we have over what gets
   deleted". The gates already make a lock for each value, and refuse a second
   value under a used lock. A session's, from that:
   - A lock does one thing: it is destroyed when a value must be forgotten.
     Who may read is not its work.
   - Each write of a value is a new value, so this is a lock for each version.
   - H1 is three things. The floor is the least that a lock can seal, one
     value: it is code, and each written value keeps the lock that sealed it.
     The default is this answer; it can change for what is written after. The
     switch that moves a layer to one lock for each act (ruling 7 of the
     rulings file) is not built; it is built when a bulk layer asks for it.
     Values that share a lock can still be forgotten one by one: the others
     are written again under new locks and the shared lock is destroyed, and
     the others then lose their earlier versions.
   - His two cases, which the choice turned on (‹5ea945a8›). Against a lock for a sitting: "if it's
     like everything was written in one session, and then we want to forget something, but keep like
     ninety nine percent of it, that that might not be possible because uh, we have a single log for
     everything that was done". And the worry he raised against the fine grain: "if we delete a
     block. We might also want to delete uh, some thing more related to it. For example, some context
     around it that was added. Some relation link, etc., etc. And we might forget that. Uh, even
     though the intent would be to delete." A
     session's, from that: what a forget takes with it is chosen when forgetting, not when writing;
     the things around a forgotten value were written in other acts, sittings and layers, so a lock
     for each act or for each sitting would not have taken them either. The store owes the one who
     forgets the means to find them (the queue, K11; W8 of the reads sheet
     names "a forget" as an asker).
   - Set aside on 12 October (entry 2 of that day): the store keeps no locks,
     and no gate makes one. This entry says how a sealed end would be; the
     store has none.
3. **The system can hold many layers.** Sid decided (K3 A): "my preference is
   a uh, system can have uh, many layers" (‹6d5e8c3c›; and "all else A",
   ‹15af6243›). His picture: "what I will be
   providing in Softland is like code and then like a few layers that are
   built on top of it, kind of libraries", the "converters or importers,
   ingesters", "the default things that I will be making"; "any other person
   can make their own"; "other people can use either theirs or the system
   ones, or maybe it turns out like the other people's becomes the system one
   on some point". As with Linux, "we can like uh, basically draw a line of
   what we mean by what is being shipped by Linux and what is not being
   shipped by it". This replaces the reading "or the system for the base" in
   entry 3 of 8 October, which was a session's. A gate accepts such a layer
   today. A session's, from that: a layer is the system's when the system
   holds its first permission; the layer's first act writes that, so the line
   can be read from the record. A session's reason, beside his: the base is a
   microbatch layer and every other layer starts streaming (entry 4 of
   7 October), so with the base alone the system could hold nothing that
   answers one act at once. Open: how layers build on layers (W2 of the reads
   sheet), how a person's tool becomes the system's (K13), who may act as the
   system (K9), and whether the "world group" of his line of 8 October is the
   base (K14). His line of 2 October: "world is the open group that every
   group if make open their data publishes to".
4. **The store's own keys carry a namespace; they are not bare words.** Sid
   decided (K4 B). He asked what it is for, from the side of those who build
   on Softland: "if someone is building like 50 layers of uh, different tools
   on top of each other then they would have to answer it each time right",
   and "what are we trying to do here" (‹a3dfb1b8›). Between those two the
   same line has "or like you are saying the that uh, I have to decide it
   right now because then we would be exporting the thinking process and
   going more of the same question every time for like literally say like
   billions of times". That is a session's argument, which he says back to it
   inside his question. It is not a reason of his, and the record holds none
   of his for B: his answer is "4B and all else A". A session's answer, which
   he heard before he decided: B asks a builder nothing. It gives the bare
   words back
   to the tools; it keeps a tool's own fact from being read as the store's;
   and it leaves the store room for more keys, where a bare word taken later
   would change how old acts are read when the record is built again from the
   log. He gave the two words the same day: "softland.store" before the
   slash, and "yes to depot" for "class" (K6). They are the last two lines of
   ‹ccc88e16›, under a paste of a session's text; the record holds the whole
   line as a paste, and those two lines are in no session's text. Asked on
   13 October whether he typed them: "oh ok ok yes i did approve that my
   wording s". So the store's keys are
   `:softland.store/depot`, `:softland.store/permission` and
   `:softland.store/lock-request`, and a layer's depot is `:streaming` or
   `:microbatch` (the request for locks left the store's keys on 12 October,
   entry 2 of that day). Two sessions had put options to him; one preferred `store`
   and `gate`, the other `softland.store` and `depot`. A session's reasons for
   the pair that he chose: the store owns its whole namespace, so the word
   must be one that no tool would reach for; and "depot" says what the slot
   holds, in a word that the decisions already have (entry 5 of 6 October
   records the two words as "his words for the two kinds of depot"). On
   7 October he had met "gate" with "we are also using the gate order as of
   now would it not conflict with that" (‹27882354›), and "pace" with
   "Naming::: bro you total shit at it .." (‹32f65085›). The rename was made
   the same day. The code says
   "depot", the three keys of facts carry the namespace, and the part of a
   thing as it arrives is `:depot` (no part since 28 November 2026, entry 3
   of that day). The act's own part `:permission` keeps
   its word: only the key of a fact takes the namespace. Asked "Should a gate
   refuse a key in softland.store that the store does not know?", he said
   "yes" (‹1a5ec25a›). So a gate refuses such a fact with
   `:store-key-not-known`, a
   session's word, and a tool's own fact under the bare word `:class` or
   `:permission` is taken like any other. A session's reading, not his: the
   namespace is taken exactly, so a key in `softland.store.x` is not the
   store's (K15). Open, found that day: what a key is (entry 9 of 6 October;
   K5).

Open, and built to a working answer until Sid decides:

- **What a key is (K5).** The code holds a key to a readable keyword, with a
  namespace or without one. The rulings file of September says that a key is
  an id, and that its word and its grammar are facts about it. Closed on
  28 November 2026 (entry 1 of that day): a key is an id, a readable keyword
  or a UUID.

5. **Beside the four: what Sid said on 9 October that no box asked.** Positions in his
   words, kept here because the reads sheet asks about each; none is a tick on a row.
   The first three are of one dictated line (‹85a64cfb›).
   - How often a tool writes: "for an editor we do write things into it so each uh, word type or
     each letter that you type don't how often do those get synced these are also the decision that
     the tool has to make like how collaborative it is that that is a spectrum and that is a choice
     that uh, layers and tools and uh, groups can make". Bears on W4 and W5 of the reads sheet, and
     on K12.
   - Undo and redo: "what does undo and redo mean if it is like per value how much are we undoing
     and because like if we take that as an act then it becomes a little bit easier to think about it
     but maybe all this could be uh, tool choice because we cannot uh, make that decision right now".
   - The grain of a value and of an act: "the tool is deciding how much of their different actions
     are put together inside a single value or inside a single act".
   - The word for whatever makes an act: "maker is fine general word for what we are doing imo"
     (‹22f90886›).

## Decisions of 11 and 12 October 2026 — reading back out

Sid answered these in chat on 11 and 12 October 2026, on the sheet "Reading back
out, second sheet — what the read build needs from you"
(`src/proposal/backend-on-rama-2026-10-02/decisions/groups/g-reads.txt`). Words
in quotation marks are his, of those two days unless a date is given, as he
typed them. The record holds his lines as ‹601c6793› and ‹cad7d6b5› (11
October) and ‹191d9442› (12 October), and one "yes" after them. Where a session
read his answer onto a box, the entry says so. What a session drew from an
answer is marked as a session's, and what stays not decided is named. No code
changes with them. They shape the read build, whose starter is
`src/proposal/backend-on-rama-2026-10-02/BUILD-reads.md`.

1. **Who may see a layer: a setting on the layer, and a permission that says
   what it allows.** Sid decided (W1 C). On 10 October: "The owner of the layer
   decides they can say on the group members or everyone, so everyone's data in
   that layer is avaailble if the owner says so and people are joing it". Asked
   whether a members-only layer ever has someone who may see and not write:
   "yes ofc and I am not sure why is this a question as i have said many times
   the softland system is providing the full spectrum so". On 12 October he
   confirmed it with "yes", to these words of a session: "a layer has a
   setting, members or everyone, and a permission says see, or see and act. The
   three extras stay undecided, and the build treats them as temporary."
   A session's reading, which he did not strike: "members" is whoever holds a
   permission in the layer, since the store holds nothing else that the word
   could mean; "everyone" takes in a person who is not signed in (entry 2 of 8
   October). Not decided, and kept only so that the build can run:
   - A holder has one permission in a layer, as built. She cannot hold "see"
     from one giver and "act" from another. Decided on 21 November 2026: a
     holder can have more than one (entry 6 of 20 and 21 November): beside
     her permission for the layer, one for each run and each act.
   - The setting takes a second write. Who may write it is not said: his word
     is "the owner", and no layer names an owner as a fact (entry 5 of 8
     October). Decided on 20 November 2026: the layer's root holder alone
     (entry 3 of 20 and 21 November).
   - A new layer starts as "members" and the base as "everyone". With the
     reading above, a person who is not signed in then sees the base; that is
     half of the queue's K14.
   - A permission that says "see" cannot later be made "see and act" in that
     layer: a permission's place takes one write, and nothing ends a
     permission. A session read this in `gate/decision.clj`; it was not run.
     Replaced on 20 and 21 November 2026: a permission ends, and its holder
     can be given another (entries 1 and 2 of those days).
2. **Which layers a read looks through: the layer says, and a view may ask for
   another list.** Sid decided (W2 C): "yes", and "ok" after a session showed
   him two of its follow-ons. On 10 October: "Agrreee". A layer says which
   layers it builds on, in order, as a fact on the layer. A read gets that list
   when the view names none. A view may give another list, of layers that the
   asker may see. The two follow-ons that he was shown and let stand: a layer
   of the list that the asker may not see is left out, and the read says that
   it left one out; the nearest layer that holds a fact at a place wins, also
   when that fact says "nothing here". Three more are on the sheet and were not
   put to him one by one; they are a session's: the list is one more store key,
   and where a layer builds on two, the one who writes the fact states the
   order; a read is given a list, or a layer to walk the list from, and where a
   read starts and where a person's acts go are two choices of the view; the
   store key takes a second write.
3. **A read is done in the runtime, straight from the tables, with Rama's
   push.** Sid decided (W3): "I think yes", and then "ok". On 10 October: "the
   electric missionary client should read from the pstates directly
   correct??". His ruling on the sheet's last follow-on: "yeah i also don't
   consider it a cache". That follow-on: Rama's push keeps the current value in
   the runtime's memory, and Rama keeps it level; the read path shares one live
   read among those who look at the same thing, and ends it when the last one
   leaves. Rama's own page says "the current cached value" of it
   (`/mnt/data/projects/research/softland/rama-reference/docs/28-clj-defining-modules.md`); his ruling is on what it
   is. The other follow-ons are a session's, and he struck none: the read path
   is one piece of code in the runtime, and a tool asks it; "trusted and
   verified for their layer" is checked when a live read opens, and the read
   path keeps a live read on the permission too; a screen is shown the newest
   state; one push watches one value. On the last, see entry 6: one value can
   be a run of places.
4. **Only programs on machines that Sid runs may reach Rama's ports.** Sid
   decided (W9 A): "A", and then "yes". On 12 October: "this is a solved
   problem correct you can say the same for google.com ... even if someone hits
   to the server ip we can reject because of no permisisons or other
   techinques nginx etc.". What A carries, from the sheet: each program that
   can open the ports is trusted with the whole store, in any person's name; a
   program that is not trusted that far talks to the runtime; the rule is a
   setting of the network, set and checked when a cluster is first run for real
   data. A session's note to his line: Rama asks no name and rejects nothing,
   so the rejecting is done before Rama, by the network. Read in Rama's docs,
   not run.
5. **The tables keep a value plain, when a layer has not chosen otherwise.**
   Sid decided (W10 A): "A", and then "we are keeing everything plain see Z
   sections". The gate keeps the plain bytes that it already has when it
   checks a value. The copy in the log is the other sheet's Z2, under entry 9:
   that phase came after the read build, and entry 2 of 12 October then made
   the log plain too: the door seals nothing. A layer whose members hold their own locks keeps its values
   sealed in the tables too; that kind of layer is not built.
6. **What can be asked: a query written as data, made of a few words; and one
   more order for the keys that a layer marks.** His position, 11 October:
   "can this not be set for each user, tool, layer, group from data?? because
   we don't know how different tools,users or groups might want right?? so how
   do we decide on what we want is the query engine generalised enough that we
   can make query from data side??? which is what we will need.What we need
   For starters is defined by what is possible". On 12 October: "there can be
   thousands of tools that get build then like how are we deciding right
   now???" A session then ran what the sheet had left unrun, put the result and
   the following to him, and he answered "yes" (W11; it is box B with his
   change):
   - The first read build serves one place; one entity, or any run of
     neighbouring keys; and what points at a thing. Each can be asked once, or
     kept live.
   - A tool hands the read path a query written as data. Nobody decides what a
     tool asks. What is decided is the few words that a query is made of. A
     word that does not exist yet, such as finding by text or looking back, is
     added to the store once, in code.
   - "What points at a thing" is switched on by a fact on the layer that marks
     a key. For a marked key the gates keep the facts in one more order, by
     value.
   The run: one push can watch a run of neighbouring places in a table of the
   facts table's shape, and it sends only the changed, new or removed place.
   It cannot watch a whole table. In-process, one machine, Rama 1.6.0:
   `src/proposal/backend-on-rama-2026-10-02/reads/push-probe/RESULTS.md`.
   Not designed, and the builder's to propose: the form of the fact that marks
   a key, and who may write it; the facts of a key that were written before it
   was marked; the form of the new table; what it costs each write.
7. **From a fact, a read can get who wrote it, and under which permission.**
   Sid decided (W12 B), by a session's reading of "agree with you". What he
   agreed with, in the session's words to him: "keep the writer within reach
   for every fact, and let each tool choose whether to ask". The session told
   him that it read this as box B, and that the further parts of box C stay
   not decided; he did not object, and his "yes" of 12 October was to a summary
   that held "the writer with each fact". His first line on it, 11 October:
   "maybe it is needed for some groups or tools for some reason but this does
   not make it default to all that is going to be build on sofland". The answer
   to that line: a read that does not ask for the writer is sent nothing of it;
   the row keeps it within reach. Not decided: the whole act from a fact (box
   C): its session, because of which act, and what it stood on.
8. **The base's second is fine.** Sid decided (W13 Yes): "hmmm yes". The base
   stays a microbatch layer (decision 4 of 7 October). The sheet names two
   things that the read build does whichever he ticked; they are a session's,
   and he struck neither: it shows no fact of a batch that could still be tried
   again, and it never gives nothing for a place that holds a fact. A session's
   note, which he did not answer: with no optimistic update, whoever writes
   into the base waits that second to see her own fact. Since 13 October the
   base's gate closes no batch (entry 5 of that day), so nothing waits for a
   run that closes one: a maker reads her answer when the batch of her act is
   committed. A read still shows no fact that a second try could change,
   because a second try of a batch makes every row as the first made it.
9. **The other sheet comes after the read build.** Sid, 12 October: "all the Z
   phase can be done after this one imo". The sheet is "Before real data is
   kept" (`decisions/groups/g-check.txt`). His answers to it, with his lines
   of 11 October on its questions, are the section of 12 October below.

## Decisions of 12 October 2026 — before real data is kept

Sid answered these in chat on 11 and 12 October 2026, on the sheet "Before
real data is kept — what the check of 10 October leaves to settle"
(`src/proposal/backend-on-rama-2026-10-02/decisions/groups/g-check.txt`),
questions Z1 to Z6. Words in quotation marks are his, with their day; some
are dictated, and are given as the dictation has them. The record holds his
lines as ‹727f622d› and ‹cad7d6b5› (11 October) and ‹149ad161›, ‹9ba38b70›,
‹55b56bf3› and ‹071290dc› (12 October); his other lines of that evening are
in the same chat. Entry 7 answers a question that the sheet did not ask: the
read build's session found it. Where a session read his
answer onto a box, the entry says so. What a session drew from an answer is
marked as a session's, and what stays not decided is named. No code changes
with them. They shape the build whose starter is
`src/proposal/backend-on-rama-2026-10-02/BUILD-before-real-data.md`.

1. **Every table can be made again from the logs, and a lost machine is met
   by copies and backups.** Sid decided (Z1). **On 13 October he set aside
   the box that a session had proposed under this entry**, the log of what a
   gate decided and the rebuild that applies it (entry 5 of that day). The
   entry's own line stands and is met another way: the tables are made again
   by running the gates again over the two logs of acts, and a second run
   gives the same tables (the aim of that day). What follows is the record of
   12 October. On 11 October: "can't we just
   replay the log?? why it says A ?? when its deployed there will be a backup
   that will run and even if the main gets blown up we should be able to
   replay log and get to latest ...". A session answered that his sentence
   holds two losses. A lost machine takes the log with the tables, since both
   are on its disk; a copy on a second machine or a backup meets it. A table
   that is wrong, or that needs another form, while the log is whole, is what
   a replay meets. The session proposed a box that the sheet did not print: a
   gate decides once, and what it decided also goes into a log, so that a
   rebuild applies the answers and decides nothing again. On 12 October:
   "yes I think both are answerign different parts and I covered both and that
   is the correct answer". A session's reading: his "yes" is to that box. What
   comes with it:
   - Decision 2 of 7 October stands: the gates' PStates are the record that
     the door and every read use. Its reason does not; that entry says so.
   - The sheet's box B, a gate that reads no clock and makes no lock, is not
     taken. The stamp of 8 October (entry 4) stays.
   - A session's, which he was shown and did not strike: a replay that
     decides again gives another answer on the day that a rule of a gate
     changes, so an answer is kept and is not worked out again.
   - With entry 2 the store keeps no locks, so no table is outside the logs
     on their account. In the base the last stamp of a batch is in no act and
     in no answer, as the read build's session found; it goes into a log too.
     He was told so and did not object.
   - "Two depots, one for each gate" (decision 1 of 7 October) counted the
     depots of acts. The module already has a third depot, of the clocks of
     batches, from which no gate decides (the read build's receipt, section
     10, row 10), and this decision adds the log of answers. A session's
     note; nobody put it to him as a question.
   - Not designed: the form of that log, and of the rebuild. Not run: that
     the tables made again are the same.
2. **Every value is plain in the log, the store keeps no locks, and the
   shared logs are never cut.** Sid decided (Z2: plain, the sheet's box A,
   without the purge that the box held, and with no sealed end beside it). On
   11 October: "plain we will not
   store any locks and such by default it is up to the layer, tool, group etc
   if they want to for their they can and should but not by default and we
   are providing the spectrum." Asked on 12 October whether a forget may cut
   a value out of the log: "lets go with simple policy answer by default
   since this is spectrum. there is cost to be paid for replay .. I think the
   answer is we will not do the trim, say there is a sensitive organisation
   we might have a seperate depot for them specifically if that works not
   sure but i think one group or tool cannot mandate what we do for everyone.
   They can lock their values if they want add encryption and manage their
   (or we manage and host but we charge and also give them their local key)".
   A session's reading, which he was shown and did not strike: nothing is cut
   out of a shared log, by a trim or for a forget; and "there is cost to be
   paid for replay" says that a log which can be replayed stays whole.
   A session first read "not by default" as a store that keeps its locks for
   whoever chooses them, and cut the next build's contract so. That evening
   he asked: "we are removing all the locks right??" (‹9ba38b70›). The
   session laid out the two builds, and what keeping the locks would cost: a
   look for each act at the door and at a gate, in layers that lock nothing
   too; and code that is not in the form of the ends that he had named. He
   asked "Is there a harm in keeping it?", named one himself, "whenever we
   will build some code, it will always come up", and decided: "yeah lets
   remove it" (‹55b56bf3›). What comes with it:
   - The door seals nothing, a gate makes and opens no lock, and the store
     has no table of locks and no request for locks.
   - Decision 3 of 6 October, in its half "the door seals, and a gate refuses
     an unsealed value", and entry 2 of 9 October (one lock seals one value)
     are set aside. They are not reversed: they say how a sealed end is, and
     the store has none now. The request for locks leaves the store's own
     keys (entry 5 of 8 October).
   - The store can forget nothing until a later build. A delete is a
     retract: the thing is gone from now and stays in the past.
   - Whoever wants a value that only they can open seals it before it
     reaches the door, and keeps the lock. A session's, reasoned and not run:
     the store keeps what they give as any other value, and can check, order
     and show nothing inside it.
   - The code of the locks, with its proofs, stays in the repository at
     commit `13a1d65b`, the end of the read build.
   - The sheet's "time", how long a forgotten thing may stay in a plain log,
     is asked no more: nothing is cut.
   - His other ends, named and not built: a depot of its own for an
     organisation; and locks that we host for a charge and also hand to
     their owners. For the first, read in Rama's docs and not
     run: a depot can be added and destroyed at a module update, trimming can
     be set for one depot, and a cut is declared on one depot
     (`/mnt/data/projects/research/softland/rama-reference/docs/19-operating-rama.md`, lines 356, 422 and 424;
     `14-depots.md`, "Migrations"). It takes a deploy by whoever runs the
     store, and cannot be made from data. A gatherer's list of 12 October
     names about twenty places of the store's code that take the depots of
     acts to be two; no session checked them one by one.
   - The sheet quotes his line of 23 September as "gets deleted in some sense
     like it is not recoverable". The whole line (‹6304b683›) begins "what
     happens on delete or something it is dependent on the groups", asks
     whether it is "by carrying two different logs or uh, maintaining a
     cryptographic key", and puts the quoted part as "maybe is is there a
     choice that we have". In the line the quoted part is "gets uh, deleted in
     some sense like uh, it is not recoverable". It is no position of his for
     a cut of the log.
3. **The log is kept whole.** Sid decided (Z3 A), on 11 October: "forever
   never trim". Rama's trim setting stays off. A session's: with entries 1
   and 2 this holds for each log of the module, the two of acts, the clocks
   of batches and the answers; the read build's receipt asked it of the
   clocks of batches (section 10, row 11). Nobody has priced the disk. Since
   13 October the module's logs are the two of acts (entry 5 of that day).
4. **Whose reads are kept: a model's, always; a person's, until she turns it
   off.** Sid decided (Z4 B). On 11 October, of a model's reads: "yeah we
   should for them store it". Asked on 12 October what holds for a person
   when nobody has chosen: "yes by default if its not set then we take the
   side of spectrum that captures more because we are not choosing the
   destructive side by defualt that can happen even after but the other side
   cannot." A session had suggested the other box, C; this answer is his. A
   session's reading: his reason is a rule for a default wherever one end
   keeps and the other drops. A session's note: with entry 2, what was kept
   before she turned it off stays in the log. Not built, and not in the next
   build: nothing in the store says who is a model and who is a person until
   sign-in, and where such a line lands is not decided. The read path keeps
   nothing of a read today.
5. **Three machines, three copies and Rama's own backups, when real data is
   kept.** Sid decided (Z6 C). On 11 October: "idk but we will do it right as
   rama team will suggest and  i think that will include backups and all".
   On 12 October, told what Rama's pricing page shows: "yeah i am fine with
   $100 and the other hosting costs". What the page showed, fetched that day
   through a tool that gives a summary of a page, and read in full by no
   session: the free licence, two nodes, without Rama's own backups;
   "Bootstrap", three nodes with backups, 100 dollars a month. Not decided:
   which machines; and the number of tasks, which a session reckons and
   brings to him as one number before a cluster is launched. A session's,
   read and not run: with entry 1 the number of tasks can be changed later by
   a second run from the logs, with downtime
   (`/mnt/data/projects/research/softland/rama-reference/docs/19-operating-rama.md`, "Task scaling").
6. **The eight of Z5: yes to each.** Sid, 12 October: "yeah agree", to a
   session's "I would say yes to all eight". They are: backups to storage
   that is not this machine, and one restore, before real data is kept; one
   pass over this page and over the rulings file of September, which marks
   each entry as his, as a fact, or as a session's; "freezes" goes from the
   papers; the limit of four on the depth of a permission is lifted, and a
   bound on the size of an act takes its place; three lines for the method;
   the check's six reports, and a row in the queue for each thing on the
   sheet's last page, go into the repository; Rama's docs for the version
   that the store runs; one page that lists what must be true before real
   data is kept. The fourth is in the next build. Each of the others is a
   session's work of its own.
7. **An act from a maker who may not act is written to the log, and then
   refused. The door checks nothing first.** Sid decided, 12 October. The
   read build's session found that the request for locks had been a stop: a
   maker with no standing got no lock, so the door appended nothing of her
   act. With no locks (entry 2), either the door looks first and appends
   nothing for her, or it appends and a gate refuses. A session suggested the
   first. He asked how she could send at all with no access. A session
   answered that a polite tool sends nothing, and that a careless tool, a
   script, or a holder of "see" can: an act names its layer by id and needs no
   sight of it. His answer, dictated (‹071290dc›): "why don't we store both?
   Like the data is useful." Of a maker in good faith: "That can be raised to
   the place that they were trying to write." Of one in bad faith: "we will
   see like what they are trying to do", and "we have the data to make our
   systems better, but we also block them." Of what she sent: "this data
   would not be written down to our actual data, because it is denied." Of an
   author whose act is refused: "if they have it in the log, we can send them
   back, hey, this was rejected." And: "we are not choosing the destructive
   choice here." Then: "Yes, B". The session changed its suggestion to his:
   a check of a permission keeps neither bad content nor a flood out of a
   log, since a maker who may act can send both. What comes with it:
   - What is handed to the door is not lost when it is refused: the act is in
     the log, its answer says refused, and no fact of it is in the tables.
   - Not built, his three uses: to raise a refused attempt to the place that
     it was for; to see what a sender in bad faith does; to give an author
     back what was refused. Nothing reads a refused act today. A session's
     question, not yet asked of him: whether the owner of a place sees what a
     stranger sent, or only that she tried.
   - Not built, and due before a stranger can reach the door: a bound on how
     much one sender can put into the log, and a way to block a sender. A
     session's: a layer is decided on one thread, so a flood of refused acts
     at a layer slows its own makers; and what is written before a block
     stays.

## Decisions of 13 October 2026 — the store comes out the same when it is run again

Sid made these on 13 October 2026, in chat, after he went through the receipt
of the build before real data
(`src/proposal/backend-on-rama-2026-10-02/before-real-data/RECEIPT.md`). That
night he sent them as eight numbered decisions in the prompt of the build "run
again" (`src/proposal/backend-on-rama-2026-10-02/run-again/`). A session wrote
the prompt's text at his word, from his lines of the day, and he sent it; where
an entry gives a sentence as "the prompt's", it is in those words. Words in
quotation marks with an id of the record are lines that he typed or dictated;
dictated lines are given as the dictation has them. What a session drew from a
decision is marked as a session's, and what stays not decided is named.

The eight entries below have his eight numbers. Two things that the prompt
says before its list stand before them here: the aim, and what the base is.

The build "run again" built entries 1 to 5 and 8 in the night of 13 to 14
October. Its page and its receipt are in its folder.

**The aim: the store comes out the same when it is run again from its
depots.** The prompt's first lines: "The store has to come out the same when
it is run again from its depots. Today it does not, and it has five depots
where I decided two." This is his note of 7 October (decision 2 of that day):
"it is recomputable given the version a act was proposed at". What comes with
it:

- A proof that runs the store's gates a second time: a second module that
  mirrors the two depots and decides every act again from their beginning,
  with every row of every table compared. The prompt's: "Write first the
  proof that runs the store's gates again over its depots and compares every
  table ... It must fail on today's store." It failed on the store as it was,
  in 3,064 rows, and passes on the store as it is.
- A kept set of acts with the tables that they gave. The prompt's: "Keep the
  acts of both depots and the tables they gave as a fixture. Every later build
  must reproduce those tables from those acts, also with another number of
  tasks."
- A session's, which the build found and he has not seen: for a second run to
  give the same, a gate can read nothing whose order no depot holds. So a gate
  reads no clock (entry 1), no table of the other gate, and no count that it
  shares with another layer (entry 8).

**What the base is.** He said it on 13 October because sessions had built on
another meaning. His lines (‹4123e23c›, dictated): "The base there means like
the code that we are writing"; "any user who gets onboarded to Softland, they
have this uh, basic admin provided things that they can do. Maybe like
ingestors or some other stuff"; and of who changes it: "at that layer things
are only going to change by either me making the changes or a few set of
people or agents making the changes to the core of uh, system." The prompt's:
"It is not partitioned by an entity. I said the base is microbatch because it
does not need to be instant. I never decided that its acts are spread over
partitions." Decision 4 of 7 October stands: the base is a microbatch layer.
Not decided, the prompt's: "whether the layer that many people write into is a
separate layer from the base". Nothing is built for a microbatch layer with
many writers.

His line for the first three entries (‹f8a673a6›, dictated): "From my point of
view, it is the clock comes before the depot. There is local ordering and then
everything is partitioned by the layer key."

1. **The clock comes before the depot.** The prompt's: "The clock comes before
   the depot. The door writes the time on the act. No gate reads a clock."
   What comes with it:
   - The door adds the time to a maker's thing, beside the act-id and the
     depot. A stamp is made of that time, and the stamp of 8 October stands
     (entry 4 of that day). Changed on 14 October: no stamp is made of the
     time, which is a label beside it (entry 1 of that day). Since 28
     November 2026 the door adds no depot: the time is beside the act-id
     alone (entry 3 of that day).
   - Not decided, his list in the prompt: "what a second send of the same act
     carries as its time"; "what happens to a record that arrives with no
     time"; "what the time on the act is called"; "where a time that is far
     ahead is stopped". Each is built to a small working answer that the code
     marks "Not decided: kept for now"; the store's page lists them.
   - A session's, for him to weigh with the last of those four: the rule of 10
     seconds on a carried stamp was held against the gate's own clock. It is
     held against the time on the act. Through the door that is the clock of
     his server. A thing that is appended without the door carries a time that
     its sender wrote.
2. **Order is local.** The prompt's: "There is local ordering: the order Rama
   gives inside one partition." So the store has no order between two layers,
   and none between its two depots; what a gate decides rests on the order of
   one layer's acts alone.
3. **Every act is placed by its layer key, the base too.** The prompt's: "Every
   act is placed by its layer key, the base too. A layer is one line." Earlier
   that day he had asked of the base (‹7b869b91›, dictated): "why is it a case
   for us that we are having two partitions? And we will not be following the
   rule of uh, everything must stay in order, goes into one partition." Both
   depots place a thing by its `:layer`. A layer's acts are one partition, and
   their order is the depot's. Decision 10 of 6 October is met another way:
   the depot derives no entity.
4. **The base's rows: a copy on every task. One task decides, in the line's
   order.** The prompt's words. A session had put three ways to him: the
   base's rows on its one task, a copy on every task, or spread by entity as
   built. His answer (‹f5283354›): "ok B it is". The reasons are a session's,
   which he was shown: everyone reads the base, and with its rows on one task
   every read of it in Softland would run on one thread and share Rama's bound
   on live reads of one table on one task; and a copy is his own logic of 7
   October (decision 5 of that day). What a copy costs, a session's: the base
   is stored once on each task, a write to it is a write on each task, and a
   reader on another task sees a change a moment later than a reader on the
   base's own task. The build found one cost more: askers share a live read of
   the base only when their reads start from the same layer.
5. **Two depots. The depots of answers, the rebuild and the depot of batch
   clocks go.** The prompt's: "The two depots that hold the answers go, and
   the rebuild with them. The depot of batch clocks goes. Two depots stay."
   Of the depots of answers, after a session had argued to keep them
   (‹6f6300a5›): "no i will remove them this is weak logic imo". The session's
   three reasons for keeping them, which he read and decided against: a rule
   of a gate will change one day, and a second run would then decide an old
   act under the new rule; a table can be changed by the code that owns it,
   and a depot can only grow; and whatever is built later in Rama can be fed
   only by a depot. Entry 6 is his answer to the first. What comes with it:
   - Decision 1 of 7 October stands as he made it. The box under entry 1 of
     12 October, a log of what a gate decided and a rebuild that applies it,
     is set aside.
   - A gate closes no batch, and the door's reads wait for none.
   - Not designed: how a store with real data moves to another number of
     tasks. A session's, read in Rama's docs and partly run: Rama adds tasks
     by a new module that reads the old depots from their beginning, which is
     the second run of the aim.
6. **A change in what a gate accepts is a new version of the act. The old
   version's rules stay in the code.** The prompt's words, with: "This starts
   with the first real record. Until then the fixture is made again only when
   a rule is changed on purpose, and the receipt says so. In this build it
   means the rule on the page and the fixture; the code still knows one
   version." A session proposed the rule to him that day, as the answer to
   what a second run does with an old act when a rule of a gate has changed
   since («3a711556»), and the rule is in the prompt that he pasted, as its
   decision 6. A session's default, Sid's to turn: no line of his says it (`src/proposal/design-pitfalls-review-2026-11-26/run-5-pages-that-say-decided.md`, its inventory of 13
   October). What comes with it,
   a session's: a second run decides an act under the rules of the act's own
   version, so a fault in an old rule stays the answer of the acts that it
   answered; the correction is a new version, from then on.
7. **He is against the Rama setting that orders a layer's acts after a
   failure.** His line (‹278f6238›): "yeah i am against the setting as well
   ... so that is sorted what next?". The setting is
   `topology.stream.max.executing.per.task` at 1; the measure that he read is
   in the receipt of the build before real data, section 5. The prompt's:
   "Nobody has shown whether a failure in a fast layer can make acts that were
   in flight come out in another order when the store is run again. Run it
   and find out. If it can, look for a cheap way to close it. If there is
   none, say it on the store's page, and the proof names such acts." What the
   run found is on the store's page, under the order of a layer's acts after a
   failure.
8. **A number counted per layer. The door's clock is its server's. What the
   door cannot label stays as built.** The prompt's: "A number counted per
   layer. The clock the door carries is the clock of the server that runs the
   door. What the door does with a thing it cannot label stays as built." A
   session had put the three to him as things it would add or leave unless he
   said no, and his answer (‹febe1bee›) was: "to me the remaining ones and
   what to do with them seems right to me". What comes with it:
   - A gate keeps one last stamp for each layer. Two layers on one task count
     apart, so a layer's stamps do not depend on which layers share its task
     or on how many tasks the module has.
   - The door tells the maker of a thing that it cannot give an act-id to,
     and appends nothing for it, as it did.

How the build went, in the prompt's words: "Not the Rama skill's seven phases
on every piece." "Work in parts. Commit a part only when every proof passes, so
the store is whole wherever the night ends." And of the first proof, a
sentence that a session wrote and that he sent on as a line of its own
(‹932247ec›): "The first proof is the one exception: commit it while it still
fails, say which part makes it pass, and until that part is in it may go on
failing."

## Decisions of 14 October 2026 — order and time apart

Sid made these on 14 October 2026, in chat, from a page of his refinements
that a session wrote at his word
(`src/proposal/backend-on-rama-2026-10-02/order-and-time/REFINEMENTS.md`), and
from a session's questions on it. Words in quotation marks with an id of the
record are lines that he typed. Where he answered with a session's wording,
it says so.

1. **Order and time are apart, and order never uses the time.** His lines
   (‹aa212e6b›): "so we also make the order and time different is that what
   you saying??? btw my intent was the same"; (‹2f80019d›): "so from what i
   am understanding: order and time are different and we don't use the time
   for ordering. every thing that goes in depot has a time attached to it"; and, asked whether that was his
   direction, (‹296a2a7b›): "my intent was the same yes". What comes with it:
   - A stamp is the layer's count of decisions: the last stamp plus one, or 0
     for the layer's first, for an accept and a refusal alike.
   - The time on the act is a label. A gate writes it beside the stamp and no
     rule reads it. The rule of 10 seconds on a carried stamp went with it,
     and so did the bound of 2^45 on the time, whose one reason was the
     time's place in the stamp. Of the four things that 13 October left not
     decided, "where a time that is far ahead is stopped" fell away: a time
     far ahead is a wrong label and nothing else.
   - It replaces entry 4 of 8 October, his answer "clock-time+counter"
     (‹f3f530b8›) to the sheet's H2 A, "the wall time and a counter, in one
     integer". What it gives up: one number for "as of 15:00" in every
     layer. A session's view, which he did not rule on: that can be built
     later from the depots, which keep every act with its time and what it
     is based on.
2. **An act's stamp is not raised above the stamps that it carries, and no
   check holds a carried stamp against the layer's last stamp.** He answered
   a session's two questions with that session's wording, "Drop the jump
   above carried stamps? Yes." and "Keep the own-layer check? Leave it out:
   one rule fewer, and it protects nothing" (‹296a2a7b›; the words are those
   of «6c16b53a»), and with his own (‹f6a39dde›): "makes sense both of them".
   That an act came after what it is based on is read from its `:based-on`,
   by fact id. No gate reads a carried stamp, so its bound of 2^62 went.
3. **The time is on the rows and on the answer.** Asked whether the time goes
   on each fact's row and on the answer, he answered "1) yes" (‹296a2a7b›). A
   session's, for him to review: a read hands it when the query asks for it,
   as it hands who wrote a fact; and a refused thing keeps its time in its
   answer when it held a usable one.
4. **A thing that arrives with no time is refused.** "2) refuse"
   (‹296a2a7b›). It was built so on 13 October and kept for his word.
5. **Time travel is designed later.** "3) time travel will do later"
   (‹296a2a7b›). The refinements page holds what a session understood of it.

## Decisions of 20 and 21 November 2026 — a permission ends, and what a permission covers

Sid made these on 20 and 21 November 2026, on sheets that sessions put to him
while the runtime was planned: carbon, at the Antigravity terminal and on the
phone, and two Claude sessions. The page that gathers them, with the entries
that are not the store's, is
`src/proposal/runtime-2026-11-21/PROPOSAL.md`; its section "Where his words
are" says which of his lines the record holds. Words in quotation marks with
an id of the record are lines that he typed. A box that he ticked is given in
the words of the session that wrote it, and marked so. What a session drew
from an answer is marked as a session's, and what is not built is named.
Entries 1 to 3 are built (`softland/store/gate/chain.clj`,
`softland/store/gate/decision.clj`; what was run is in
`src/proposal/runtime-2026-11-21/BUILD-store-piece-1.md`). He said on 21
November that this section may be written: "3.yes" (‹95754ddf›), to a
session's question whether his decisions of these two days go on this page.

1. **A permission is ended by its giver or by anyone above it, and what was
   given beneath it ends with it.** Sid decided: "2A" (‹93a88844›), on
   carbon's box, in carbon's words: "You (or any ancestor in the grant chain)
   write a revoke act for bio-agent -> gate invalidates BOTH bio-agent AND
   lit-bot beneath it." A session's, each his to turn:
   - The end is a permission fact with no value, at the holder's place. What
     is beneath it is written nowhere: a gate reads the row of each
     permission above an act's own, at each decision.
   - A holder ends her own permission. The layer's first permission does not
     end.
   - The store's word is "end". His word in passing is "revoking"
     (‹45c7127b›); which word the product uses is his.
2. **After an end the holder can be given a permission again, and those
   beneath her are each given again.** Sid decided: "yess", and "I think we
   should be able to give the permissions again its never revoking once for
   all" (‹45c7127b›), to a session's option that held, in the session's
   words: "lit-bot does not come back by itself; someone gives it one again"
   («16e7e554»). It holds for every holder: "the permission question goes for
   all entities right not only the agents ??". A session's: a second give of
   the same parts has the same id, and the stamp of its row tells it from the
   first.
3. **Only the layer's root holder writes its settings:** who may see it, what
   it builds on, the keys it marks. Sid decided: "2A" (‹93a88844›), on
   carbon's box, in carbon's words: "ONLY the layer's root creator (or
   explicit owner) can change them." It answers his word of 10 October, "the
   owner" (entry 1 of 11 and 12 October). A session's: the root holder is the
   holder of the layer's first permission. Not built, and not asked of him:
   an "explicit owner", a layer that is handed to another holder.
4. **The layer is not the smallest thing a permission covers.** Sid decided:
   "so no it is not the smallest unit, a smallest unit will be the atomic
   unit I think each act is the smallest atomic unit right and we can have
   permission over that"; a layer is "a term or concept that i use to define
   arbitrary boundary over any set of context a human can define as much as
   they want" (‹45c7127b›). His cases: the acts of a person's sign-in, "those
   should only be either with the system for security or only the user since
   its personal"; and an audit or a benchmark, "where it should be possible
   to not give access to data to model or students so that we tell them
   answer eixists but we are testing you". Built on 21 November for what an
   act is taken under: a permission can cover one act (entry 6). Not built
   for what a reader sees: a thing is hidden by the layer that it sits in
   (entry 7).
5. **How much one yes covers is a spectrum.** Sid: "permissions is also like
   someone is asking for read write access and that has the spectrum of
   everytime to always allow and that can be per run of some
   task/query/agent" (‹45c7127b›). A session's reading: a permission says
   what it covers, from one act up to a layer, and how long it stands, for
   one act, for one run, or until it is ended; the default is the whole
   layer, until ended. Built on 21 November, in a session's forms
   (`softland/store/act.clj`, `covers`). He said of the choice between two
   forms of a yes for one act that it is the product's question
   (‹4eaf571e›): what a person is asked and shown is not in the store.
6. **A holder can have more than one permission in a layer at once.** Sid
   decided, on 21 November, in the chat of the session that built entries 1
   to 3: "I think yes it can have more than one permission because bio-agent
   is not a single thing we can run 10k instances of the same thing unloke a
   human so each instance can have different permisiion based on different
   uses it has or work so yes" (‹95754ddf›). It replaces what the read build kept and did not
   decide (entry 1 of 11 and 12 October, its first point). Built on 21
   November, in a session's form and not his decision: a permission sits on
   what it covers, the holder, one run or one act, and says which
   (`softland/store/gate/chain.clj`, `place`). Ten thousand instances of one
   agent are one who and ten thousand runs. A session's rule with it: a
   permission for a run or for an act gives nothing. Not built: two
   permissions for the layer that stand at once for one holder.
7. **A thing is hidden by its boundary.** It sits in a boundary that the
   reader does not hold; it is not cut out of one that she holds. Sid
   decided: "yes to boundary" (‹8fa7043a›). In the same line: "do we have to
   answer this now? I think there might already be engineering field work
   that is already done on how to do queries of these kinds optimally". So an
   exception inside a boundary is not ruled out for good. A session's
   gatherer read some of that work on 21 November, in the sources' own
   pages, and ran none of it: the labels on a cell of Apache Accumulo take
   "and" and "or" and no "not"; OpenFGA's page says that a relation with
   "but not" costs more to evaluate than one with "or". Nothing is built of
   a boundary smaller than a layer, or of an exception.
8. **Readers with the same clearance see the same thing.** His lean, put as a
   question: "iff the readers have same level of clearence they will all see
   the same thing and the permissions check should not be done on each
   individiaual entity/act that exists in a layer just because its granular",
   and "we only need to match the top ones or no???" (‹45c7127b›). A session
   agrees: a view is one for each clearance, and a gate makes one check for
   each act, since an act names the permission that it writes under.
9. **A layer's acts can be read by stamp, a refused one by its own who and by
   whoever holds a permission in the layer.** Sid typed "5.2 B I think"
   (‹93a88844›): each refused act can be read. Carbon then narrowed it: a
   visitor of a layer that everyone may see cannot read a refused act unless
   the layer turns that on, since anyone can send an act that will be
   refused. He agreed on the phone, in a line that the record does not hold:
   "We agree on 1,4,5,6,7". It serves his three uses of 12 October (entry 7
   of that day). Not built; the spec of the build is
   `src/proposal/runtime-2026-11-21/store-piece-3/SPEC.md`.

## Decisions of 25 November 2026 — the lane

Sid made this on 25 November 2026, in the chat of a Claude Code session, to a
note that the session put to him: "yes lane is the name" and "yes put in
readme" (‹d5172c3f›). The note stands below as he approved it, but for its
first sentence, which read "What one gate puts in order, and shows to its
members, is a lane." The session of the review of 26 November asked him: "May
the README sentence lose "and shows to its members"? It would read: "What one
gate puts in order is a lane."" He answered "5.yse" (‹e17932a7›, 27 November
2026).

What one gate puts in order is a lane. "Layer"
stays Sid's word, for a group of acts of any size; the store gives it no
meaning. In the entries above, where "layer" means what one gate puts in
order, read "lane".

## Decisions of 26 to 28 November 2026 — a permission has an id, what is lent or stands, owners, and everyone

Sid made these on 26 to 28 November 2026 across three passes: in the
permissions working session, in the design-pitfalls review session of the same
night, and in the permissions build orchestrator session on 27 and 28 November
(where he approved landing this section: "yes tighten anyone signed in and land
readme", item 27). The page that holds his words and the session readings built
on them is `src/proposal/permissions-2026-11-27/PERMISSIONS.md` (section 6,
items 1 to 27; section 12), with its four-batch build sheet in
`src/proposal/permissions-2026-11-27/BUILD.md` and its frozen stored shapes in
`src/proposal/permissions-2026-11-27/CONTRACT.md`. Words in quotation marks
with an id of the record are lines that he typed; replies from the working and
orchestrator sessions whose record ids had not yet been indexed when
`PERMISSIONS.md` was written are given word for word as recorded there. What a
session drew from an answer is marked as a session's, and what stays open is
named. All of the first slice is built across `src-store/` and its callers, and
the tenth making of `test-store/softland/store/run_again_fixture/` was made for
it.

1. **A permission is a give on an id of its own, an act names the give it acts
   under, and a holder can have any number of permissions in a lane.** Sid
   decided: on multiple permissions per holder, "each instance can have
   different permisiion based on different uses it has or work so yes"
   (‹95754ddf›, item 1; entry 6 of 20 and 21 November); on an act naming the
   give's id instead of carrying the permission written out inside its digest,
   "5. yeah" (‹e14a5bd4›, item 5). It replaces the written-out vector
   permission of 6 October and 20–21 November, the one-permission-per-holder
   place `(lane, holder)`, and the separate keys
   `:softland.store/run-permission` and `:softland.store/act-permission`. What
   comes with it, in the stored form (`CONTRACT.md` sections 2.1 to 2.4):
   - A give is a fact under `:softland.store/permission` whose entity `:e` is a
     UUID that its giver makes (and for a lane's first owner permission and its
     first `:anyone` permission, a deterministic version-8 UUID derived from
     the lane's id in `softland.store.gate.first-act`). Its value holds
     `:holder`, `:allows`, `:covers` (`[:default-group lane]` or
     `[:exact-act digest]`), `:given-by`, and when present `:session`, `:under`
     and `:lent-from`.
   - An act carries `:permission` as an optional UUID: omitted (`nil`) on a
     lane's making act and on an act that only ends permissions its author
     holds, and one UUID on every other act today. Each row of a fact holds the
     36-character text of that UUID, or no `:permission` when `nil`.
   - An id takes one permission for good: a permission never given, one that
     ended, and one for an exact act that was used are answered apart, and
     giving again after an end or a use is a new permission on a new UUID.
   - Each gate keeps a seventh table, `permissions-by-holder` (copied to every
     task in the base's gate), mapping each standing or changed default-group
     permission's `[lane, holder, session-or-*, id]` key to the stamp of its
     latest grant or change, and removing it on end.

   Since 2 December 2026 a permission holds no `:session`, and the key of
   `permissions-by-holder` is lane, holder, permission (entry 2 of that day).

2. **A party's id in the store says what kind of party it is.** Sid decided:
   "1a" (item 22), choosing visible party prefixes in the store while Auth
   keeps plain UUIDs and login `:session` is not renamed into a run. An author
   or an asker is `:person.<id>`, `:agent.<id>`, `:run.<id>`, or `:system`; a
   permission's `:holder` is one of those or everyone (`:anyone`,
   `:anyone-signed-in`), and everyone holds and never acts or asks.
   Since 2 December 2026 a run is the who of its own acts, and its id is the
   id of a session in Auth (entry 2 of that day).

3. **See and write are the two rights; passing to another person needs the
   right to give, while lending what you hold to an agent or a run comes with
   holding it.** Sid decided: on see and write as the two atoms, with what may
   be given on composed inside the permission, "yeah we on the same page for all 7 .. so what are the next pending ones?"
   (‹4fede476›, item 2); on splitting lending to one's own agents and runs from
   sharing with another person, "1. agree with your 2 split" (item 19); on
   keeping `Auth` `made-by` out of the gate and `seam` in this slice, "yeah
   confirm all 4 ..." and "yes" (item 24); on separating inviting named people
   from publishing to `:anyone` or `:anyone-signed-in`, "I go with option b as
   stated" (item 26). What comes with it:
   - `:allows` holds some of `:see true`, `:write :all`, `:give #{...}`, and
     `:owner true` (which requires all rights, `:everyone` in `:give` included).
   - Whoever holds `:see` or `:write` may lend it (`:lent-from` naming the give
     acted under) to an `:agent.<id>` or `:run.<id>` without holding `:give`.
     Passing a right to a `:person.<id>` requires that right inside `:give`;
     granting or raising for `:anyone` or `:anyone-signed-in` also requires
     `:everyone` inside `:give`, passed on only when the giver's `:give` holds
     both `:give` and `:everyone`.
   - Not built in this slice: runs as declared parties with start/end acts
     (items 8 and 11), write narrowed by kind of act, and checking whose agent
     an agent is at the store boundary. Today's login sitting stays on
     `:session` until runs land.

   Since 2 December 2026 a run acts as itself under a give lent to it, and an
   act carries no `:session` (entry 2 of that day).

4. **A give to a person stands on its own unless lent; a give to an agent or a
   run is always lent, is capped at each moment by what its lenders hold, and
   falls when any lender above it ends.** Sid decided: "5. yeah" (‹e14a5bd4›,
   item 5). It replaces entry 1 of 20 and 21 November for people invited into a
   lane: a person whose permission stands on its own (`:lent-from nil`) stays
   when the one who let her in loses hers, whereas a lent permission (`:lent-from`
   set, mandatory for `:agent.<id>` and `:run.<id>`, bounded at 32 in
   `softland.store.gate.chain`) never allows or covers more than every
   permission above it allows right now, and falls when any of them ends. What
   is made under a lent permission, or raised on a lent permission, is lent
   from it.

5. **Four parties may end a give, and a change in place keeps a give's id.**
   Sid decided: on who may end a give that is not their own, "2 yes,"
   (‹b09854a6›, item 18), and on demoted givers, "1. agree" (item 26). A
   permission is ended by: (a) its `:holder` (including a see-only holder, in
   an act naming that permission or `nil`); (b) its `:given-by`, in an act
   under the `:under` permission she gave it with, while that permission still
   stands and still lets her pass what the target holds to its holder; (c) the
   `:holder` of a permission it is `:lent-from`, directly or further up with no
   ended link between; or (d) an owner of what it covers, under her owner
   permission. Being covered by `:anyone` or `:anyone-signed-in` makes nobody
   its `:holder` for ending another person's borrow (item 24). A session's
   derivation (`PERMISSIONS.md` section 12, point 2; `BUILD.md` batch 3):
   writing a new `:allows` at an existing permission's UUID changes it in place
   without ending what was lent from it, requiring what giving needs for rights
   added and what ending needs for rights taken away.

6. **Several permission changes in one act pass or fail as one; owning is a
   give apart from the maker; a lane always keeps a standing owner and can be
   handed over in one act.** Sid decided: on atomic multi-change acts and
   one-act transfer, "7. i was reading the part before this so when i got to this i thought it should ablso be idempotent that is passed and failed as one  so yes i think so too." (‹5e1eac98›, item 7); on separating owner from
   maker, "6. yes owner is different from maker both can be same but also one is subset of another." (‹5e1eac98›, item 6); on
   multiple owners acting alone, keeping at least one owner, and handing over a
   lane in one act, "4. both yes" (‹e17932a7›) and "4. your recommendation"
   (item 21). It replaces entry 3 of 20 and 21 November ("only the layer's root
   holder writes its settings") and the rule that a lane's first permission
   never ends:
   - Each change in one act is checked against what its author held just before
     the act, and the result is checked as a whole: no permission named twice,
     no new permission left `:lent-from` one the same act ends, and at least
     one non-lent, non-sitting default-group `:owner` permission remaining in
     the gate's `:owners` set.
   - Any owner writes the lane's settings (`:softland.store/builds-on`,
     `:softland.store/marked-keys`, `:softland.store/who-may-read-acts`).
   - One owner may end or lower another owner's permission while at least one
     standing owner remains (`PERMISSIONS.md` section 12, open question 4;
     flagged and kept on 28 November, item 27).

   Since 2 December 2026 no permission is for a sitting, so every owner
   permission is "non-sitting" in the sense above (entry 2 of that day).

   On 7 December 2026, of who writes a lane's settings, Sid said, as typed:
   "any owner and owner is who has all the permissions access" (quoted in the
   brief of the build of the ceiling's numbers, 7 December 2026).

7. **"Seen by everyone" is a permission in the log to `:anyone` or
   `:anyone-signed-in`, and live views read permissions as one atomic unit.**
   Sid decided: on everyone as a holder in the log rather than a lane setting
   or a constant in code, "3. yes" (‹e17932a7›) and "3 yes" (item 20); on
   capping `:anyone-signed-in` to seeing and writing only, "yes tighten anyone
   signed in and land readme" (item 27); on leaving
   `:softland.store/who-may-read-acts` in place for now (written by any owner),
   "yes" (item 25); on reading permissions as one atomic unit on the lane's task
   and validating live views against the read set's stamps after the adversarial
   caching examination (`Loop 0d`), "2. can't we do them as a single atomic
   unit?", "go", and "1. agree" (items 23 and 26). What comes with it:
   - `:softland.store/who-may-see` is gone, and no value in code opens `:base`
     or any other lane; `:base` stays owned initially by `:system` and is
     opened by granting `{:see true}` to `:anyone` in the log. `:anyone` holds
     seeing only (`:anyone-only-sees`), and `:anyone-signed-in` holds seeing
     and writing only, never the right to give or owning
     (`:anyone-signed-in-only-sees-and-writes`); neither counts as an owner of
     a lane, and neither covers agents or runs directly (though a person may
     lend everyone's permission to an agent or a run under item 24).
   - Each gate exposes the single-turn query topology `"lane-rights"`, which
     returns `{:standing ... :read-set ...}` (and `:who-may-read-acts` for a
     read of `:acts`). A live read holds that standing only while its open Rama
     pushes match `:read-set` entry for entry (`:not-known-yet` otherwise), so
     a one-act permission transfer never shows a live viewer an intermediate
     `:may-not-see` state, on a streaming lane or on `:base` read from another
     task.
   - Open (`PERMISSIONS.md` section 9 and section 12): groups smaller than a
     lane, runs as parties and taking `:session` off the act, `refer`, conflict
     raising on two replacements of one fact (item 10), and who sees refused
     acts and the store's own facts (items 11 and 12 of section 12).

   Since 2 December 2026 a run is a party and `:session` is off the act
   (entry 2 of that day).

## Decisions of 28 November 2026 — the form of an act

Sid made these on 28 November 2026, in the chat of a Claude Code session, to
questions that the session put to him in one text («59efa1cb»), numbered 4a,
4b and 4c there. His answers are in ‹b8e1bdaf›: "Yes to all that i dont
explicitly comment below", "4b yes but then to get what we are removing how
would this work? Ok we can do it as ordinary fact as you mention", and "4c yes
should be controllable". Words in quotation marks for his answers are his, as
he typed them; each question is given in the session's words from «59efa1cb».
His yes covers each change as the question said it. What a session drew from
an answer, and every name and shape inside a change, is marked as a session's
and is his to turn. The three are one change, since each changes the bytes
that a digest is taken of.

1. **A fact's key is an id: a readable keyword or a UUID.** The question
   (4a, «59efa1cb»): "What happens today: a fact is thing, key, value, like
   (note-17, `:title`, "Groceries"). The key must be a plain word like
   `:title`. The change: a key may also be an id, pointing at a thing in the
   store. Why you would want it: you could define "priority" as a thing in
   your lane, with its own name and description, and use it as a key. Two
   people's "priority" would not clash, and renaming it touches no fact.
   Asked: confirm "both"? You typed "yeah both" on 26 November, but the
   question you were answering is not in the record." His answer (‹b8e1bdaf›)
   is the first line: "Yes to all that i dont explicitly comment below"; 4a,
   the key, had no comment of its own. It closes entry 9 of 6 October and K5.
   What comes with it, a session's:
   - `:k` has the shape of `:e`. A key that is a UUID is a plain key: the
     store's own keys stay keywords of the namespace `softland.store`. A lane
     marks such a key like any other, and a read names it in a place, at the
     end of a range and under `:points-at`.
   - No gate holds a key that is a UUID to being a thing of the lane: that it
     has a name and a description is its maker's to write, as facts on it.
   - The order of a range goes by the printed text of an id, where a keyword
     and a UUID are not apart: a UUID that begins with a digit comes before
     every keyword, and one that begins with a letter after them all
     (`softland/store/read_path/query.clj`).
2. **`:subjects` and `:claimed-when` are no parts of an act.** The question
   (4b, «59efa1cb»): "The change: both slots go. When needed, the same thing
   is said as an ordinary fact about the act, which reads can already find.
   Asked: yes to removing them? I say yes." His answer (‹b8e1bdaf›): "4b yes
   but then to get what we are removing how would this work? Ok we can do it
   as ordinary fact as you mention". What comes with it, a session's:
   - An act that carries either part is refused `:unknown-part`, as any act
     with a part that the form does not name. The form has eight parts.
   - Nothing read either part but the declaration's bound on the length of
     an id, which held each id of `:subjects` to it (`ids-of` in
     `softland/store/door/declaration.clj`). `:subjects` was written in seven
     places: the making act of a person's own lane, the act that writes her
     name, the lend that her yes page sends for an agent, and the give of the
     setup command (`softland/runtime/sign_in.clj` under `src-runtime/`), the
     command line's `give` (`softland/command/main.clj` under `src-command/`),
     and, in the server of 20 November 2026 (`softland/server/sign_in.clj`
     under `src-server/`), the making act of her own lane and each act that
     writes what Google said of her into `people`. Each of those acts already
     names the person or the agent in a fact of its own: the two making acts,
     the lend and the two gives in the `:holder` of the permission that they
     write, and the act of her name and the acts in `people` in the `:e` of
     each of their facts. So none of the seven writes a fact more, and what
     the part held is still in the act.
   - Where an act's own facts do not say whom it is about, its maker says it
     as a fact of the act: `{:e <the act's own uuid> :k :subjects :v #{…}}`.
     `:subjects` there is a maker's key and no store key: no gate reads it.
     No code writes such a fact today. A fact is read by whoever may see the
     lane, where the part of an act was read only by whoever may read the
     lane's acts whole; and a fact under a plain key needs a permission that
     allows writing. What a read finds with this form: the fact, by the
     act's id, as a place. Not, in general, the acts about a person by her
     id: a read of what points at a value matches the whole value, by its
     digest (`by-value-key` and `holds-this-value?` in
     `softland/store/record/rows.clj`), so it finds an act whose value is
     her one id and not one whose value is a set that holds her among
     others; one place holds one value; and a lane keeps that order only
     for a key that it marks, so the lane must mark `:subjects` first. The
     form by which a person's acts are found is open, and Sid's to turn.

   Since 2 December 2026 the form has six parts (entries 2 and 3 of that
   day).

3. **A lane's speed is to be changeable after the lane is made, and the depot
   word leaves an act's id. Changing a lane's speed is not built.** The
   question (4c, «59efa1cb»): "should a lane's speed be changeable after it is
   made? If yes, the word must leave the id. If no, it is a harmless copy and
   can stay. I say take it out." His answer (‹b8e1bdaf›): "4c yes should be
   controllable". It stands beside his line of 7 October (entry 4 of that
   day): "members choose yes, default is streaming yes" (‹27882354›). His yes
   covers a lane's speed being changeable after it is made and the depot word
   leaving an act's id, as the question put them. What a session drew from it,
   and his to turn: a lane's depot is said by the lane's own fact.
   - An act's id is `[lane uuid]` and a fact's id `[[lane uuid] index]`
     (`:act-id` and `:fact-id` in `softland/store/act.clj`). The thing that
     arrives on a depot is the maker's act with `:act-id` and `:door-time`
     added. It carries no `:depot`: a thing that does is refused
     `:unknown-part`.
   - A lane's depot is found in the lane's own fact, at
     `[lane :softland.store/depot]`, which its making act writes. The door
     reads it for each send (`softland/store/door.clj`): one read and one
     append for an act; for a series through `send-acts`, one read for each
     lane and one append for each act. The read by act-id reads the same fact
     in the same turn on the lane's task, one seek more and no round trip
     more, to know which gate's answers to read
     (`softland/store/module/door_reads.clj`).
   - Where a lane starts stays a pure function of its id (`depot-at-making`
     in `softland/store/gate/first_act.clj`): the base on the microbatch
     depot, every other lane on the streaming depot, the default. That is
     what lets both gates and the door agree on which gate makes a lane, with
     no read and no race between the two depots.
   - A maker who chooses another speed as she makes her lane is the same step
     as changing a made lane's speed later: a handing over of the lane from
     one gate to the other. Neither is built. A gate refuses a depot fact in a
     made lane with `:changing-a-depot-not-decided` when it names the other
     depot (`fact-fault` in `softland/store/gate/decision.clj`).
   - What a change of speed would still have to build, besides the handing
     over itself. The reads that pick a gate's tables by `depot-at-making`
     and not by the lane's fact: `sources.clj`, `acts.clj` and `lanes.clj`
     under `softland/store/read_path/`, and in `door_reads.clj` the query
     `lane-rights` and the read of the depot fact itself. A gate's word for
     an act of a lane that starts on the other depot, which reads the lane's
     id alone (`starts-with-the-other-gates-depot?` in `first_act.clj`). And
     what to do with a thing that an appender other than the door put on the
     other gate's depot: that gate refuses it
     `:lane-belongs-to-the-other-gate` and keeps the refusal in its own
     record, under the same answer key as the lane's own gate keeps the
     lane's answers (`answer-key` in `softland/store/record/rows.clj`). The
     digest no longer tells the two rows apart: when a thing carried its
     depot word in its act-id, a copy on the other gate's depot carried
     another act-id and so had another digest; now the same thing, bit for
     bit, can be answered by both gates under one answer key with one
     digest, and the door's test of whose answer a row is, by its digest
     (`answer` in `softland/store/door/words.clj`), cannot tell that
     refusal from the accept. And the read by act-id picks its record by the
     lane's depot as the fact says it now (`answer-by-act-id` in
     `door_reads.clj`), while an answer stays in the record of the gate that
     wrote it: after a change of speed, every earlier act's answer would be
     looked for in the other record, and where a copy was put there, its
     maker would read `:lane-belongs-to-the-other-gate` as the answer to an
     act that was accepted.

## Decisions of 2 December 2026 — a run is the who, lanes that an agent makes, and the log kept for good

Sid made these on 2 December 2026, before any act was kept for good, in two
chats side by side: a Claude Code session, whose texts the record holds, and
an Antigravity session, whose replies the record does not keep. He carried
texts between the two as pastes. The questions are the Claude Code
session's, in three texts: «ed4c8a42» (five questions, numbered 1 to 5,
which his lines call Q1 to Q5), «9e09b0c5» (five calls, with the session's
picks) and «37e071a8» (the same five put shorter, which ‹cb89b70c›
answers). His answers are ‹23c5e100›, ‹f63fde16› and ‹32ef864d›, typed in
the Antigravity chat (the first was then pasted into the Claude Code one,
in ‹45b62e17›), and ‹cb89b70c›. Words in quotation marks for his answers
are his, as he typed them; the record's `who` reads each as typed by him.
Each question is given in the session's words. His yes covers each call as
the question put it. What a session drew from an answer, every name and
shape in the code, and the two calls that he handed to the session
(entry 6) are a session's and his to turn.

They are built on `main` in `8c9cf57d` (the store) and `71881418` (the
runtime, the wire and the command line), from the session's spec
(«8d5bcbc5»). A review of the branch («6a636b38») gave eight findings, none
a fault in the store's new code; what it leaves open is at the end.
Entries 2 and 3 are one change to the form, since each changes the bytes
that a digest is taken of: an act has six parts, `:version`, `:who`,
`:lane`, `:permission`, `:based-on` and `:facts`. The count is a session's:
"The act comes down to six parts." («9e09b0c5»). The `:held` read, built
the same morning for A2 (`e6f756ae`, `a0040f4f`), is not in this section.

1. **The experiments' logs are kept for good, so the act's form is settled
   before their first act.** The question (Q1, «ed4c8a42»): "Are the
   experiments' logs thrown away afterwards? I say yes. If they are kept,
   the rename of `:session` and the fate of `:because-of` come first, since
   a log is never trimmed." His answer (‹23c5e100›): "Q1: no never why the
   fuck would i do that? the whole value of experiments is the log of
   experiments so it can be evaluated in future as well its a study in of
   itself." He also answered two questions of the Antigravity session,
   whose words the record does not keep (‹f63fde16›): "1. No they will run
   in the live depot" and "2. The act is the shape that needs to exist
   right now we only work after that is all set. the question is what is
   still pending and why?" It stands beside entry 3 of 12 October: the log
   is kept whole. A session's: from the experiments' first act, a change in
   what a gate accepts meets A5 (entry 6).

2. **A run is the who of its own acts, and `:session` leaves the act.** The
   question (1, «9e09b0c5»): "The run: the who (my pick) or a part?" The
   two shapes, as it set them out: "A part: `{:who :agent.X :run r7}`. Then
   `:run.<id>` has to leave the kinds of who, which changes entry 2 of 26 to
   28 November." and "The who: `{:who :run.r7}`, with no part in the place
   of `:session`." His answer (‹cb89b70c›): "1. the who". It builds item 8
   of the permissions page
   (`src/proposal/permissions-2026-11-27/PERMISSIONS.md`), asked as
   "Decision 8, restated: is a run a party of its own, declared by a start
   act and closed by an end act, with whom it acts for answered per give? I
   say yes." and answered "yes to 8 as you say the decision." (‹d0f62e81›).
   What comes with it, a session's:
   - An act that carries `:session` is refused `:unknown-part` (`:act` in
     `softland/store/act.clj`). No part and no key takes its place.
   - A run writes as `{:who :run.<id> …}` under a give whose holder is the
     run, lent by its instance: the lend rule of entry 4 of 26 to
     28 November. In a lane, that give is where the run starts, and its end
     is where the run ends there («9e09b0c5»). A give to a person for one
     sitting can no longer be said («8d5bcbc5»).
   - A permission holds no `:session`: a value with one is no permission
     (`:permission-value` in `softland/store/door/declaration.clj`), and
     `:permission-for-another-sitting` is gone. A permission for one exact
     act holds the act to its who.
   - The key of `permissions-by-holder` is lane, holder, permission
     (`by-holder-key` in `softland/store/record/rows.clj`). A read takes no
     sitting: a run asks as itself, `:asker :run.<id>`, and a query that
     carries `:session` is refused `:part-not-known`.
   - The runtime takes a connection's acts and questions as its caller's
     who, or as `:run.<its session>` (`run-of` in
     `softland/runtime/seam.clj` under `src-runtime/`), and as no other: an
     act as another run is refused `:send-as-another`. So a run's id is the
     id of a session in Auth. The command line's `run new` opens one and
     prints `{:run :run.<id>}`, `run end` closes it, and `--run` writes and
     asks as the run (`softland/command/main.clj` under `src-command/`).
   - An act sent again in another sitting has the same digest and gets its
     first answer.
   - The run-again fixture was made again, its thirteenth making, for a
     rule changed on purpose (`test-store/softland/store/run_again_fixture/`).

3. **`:because-of` leaves the act; what set an act off is said as a
   reference fact.** Before the question he asked (‹32ef864d›): "but
   because-of i think was initially used to carry the dependency relations
   between different acts how do we do that now?" The question (2,
   «9e09b0c5»): "`:because-of`: goes, with what set an act off said as a
   reference fact (my pick), or stays?" Its grounds: "As a part: only the
   act's maker says it, once. It holds one act, and no read can find it."
   and "As a reference fact (`:ref/as :set-off-by`): it takes many, has a
   kind, and is found from both ends." «37e071a8» put it as "`:because-of`:
   goes or stays." His answer (‹cb89b70c›): "2. yes agree". That his yes
   takes the pick of «9e09b0c5» is a session's reading. What comes with it,
   a session's:
   - An act that carries `:because-of` is refused `:unknown-part`.
   - No form of a reference is built, and no gate or read takes a fact as
     one; `:ref/as :set-off-by` is a sketch. It is the road that `:subjects`
     took (entry 2 of 28 November).

4. **An agent of his may make lanes for him, as drafts. For now a draft is
   never taken over: work enters his lane by an act there that refers to
   the draft's act. Taking a draft over in one act comes later.** The
   question (Q3, «ed4c8a42»): "May an agent of yours make lanes that you
   own, when your yes lent it that? It needs one more box on the yes page
   and one new word on the wire." His answer (‹23c5e100›): "Q3: yes it can
   make the lanes and its like a proposal from the agent to me", and "What
   I am not able to differentiate now is that the agent would essentiall
   have the same permissions as me on anything henceforth. not only until
   it creates, workts and presents to me. Once i accept the lane as mine
   the auth is not requestioned. Whereas the prompte a lane as mine should
   have its permissions re checked and presented or revoked automatically
   so as not to have a backdoor entry once its mine." The session traced
   that backdoor and gave three ways («9e09b0c5»): "A. A draft is never
   taken over. Work enters S by an act in S that refers to the draft's act.
   No agent of the run ever holds anything in S."; "B. Take over in one
   act. You give yourself a second owner permission and end F1 in the same
   act. Every lend made from F1 falls with it."; "C. Today. Each lend
   stands until somebody ends it." And: "So you need two instances of
   yours: your terminal, which holds write in S, and the orchestrator,
   which makes draft lanes and holds nothing in S." The question (3,
   «37e071a8»): "Draft lanes: A now and B later, the making act carrying
   the asker's lend and the lane's settings, and two instances of yours
   (terminal and orchestrator)." His answer (‹cb89b70c›): "3. yes to all
   three". The making act is entry 5. What comes with it, a session's:
   - The word `:make-lane` (`softland/wire/words.clj` under `src-wire/`):
     `{:word :make-lane :uuid u :builds-on [...] :marked-keys #{...}}`. The
     runtime sends, as the system, one act that makes the lane, with its
     first permission, the owner's, to his person, and a lend of seeing and
     writing to the agent that asked (`make-lane-now` in `seam.clj`). The
     lane's id, the act's UUID and the lend's id are derived from his root
     and the word's UUID, so the word said twice makes one lane. The
     command line's `lane new` says it.
   - Who may say it, as a guard against an agent that makes lanes without
     end. The Antigravity session raised that case, and he met it with
     "very cool yesss" (‹026d88d8›). Only an agent that he made himself may
     say it, by Auth's `:made-by`: he himself is refused `:not-an-agent`,
     and an agent that an agent made is refused `:made-by-an-agent`. It is
     paced at ten for each sign-in in sixty seconds, in each copy of the
     runtime (`:max-lanes-made-per-sign-in`, `:lane-window-ms`), a default
     in code.
   - A is how lanes are used: nothing in the store moves work from a draft
     into his lane. B's rules are built (entry 6 of 26 to 28 November), and
     since `8c9cf57d` a proof holds that one act that gives a second owner
     permission and ends the first lets every give lent from the first
     fall. The page for that act of his is not built, and neither is the
     read that lists every give in a lane, which the page needs to show
     what falls.
   - No code knows a terminal or an orchestrator: the two instances are his
     to make.

5. **The act that makes a lane may also lend to the agent that asked, and
   say the lane's settings.** The question (Q4, «ed4c8a42»): "In a lane
   made that way, is the agent also lent the lane's settings (marked keys,
   what it builds on)? Without it no program can mark `:ref/to`." His
   answer (‹23c5e100›): "Q4: The agents can at max lend the settings that
   it was given over the builds on it has, note its the max it can give not
   have to give always and yes same settings are lent as they were to the
   agent". The session found no right of settings in what a give allows,
   and gave two ways: "A new right in what a give allows. Your "at most
   what it was given" then holds by the lend rule that is already built."
   and "Settings said at birth. The making act carries the lane's marked
   keys and what it builds on." Then: "My pick is at birth, with the right
   left open." («9e09b0c5»). The question (3, «9e09b0c5»): "And may the
   making act carry the asker's lend and the lane's settings? That is a
   gate rule, to land before the first kept act." His answer is the "3. yes
   to all three" of entry 4. What comes with it, a session's:
   - When a making act's `:who` is `:system` and its first holder is a
     person, it may also hold one lend to an agent or a run, of some of
     `{:see true :write :all}`, under the first permission and lent from
     it. It may also hold the lane's `:softland.store/builds-on` and
     `:softland.store/marked-keys` (`making-act?` in
     `softland/store/gate/first_act.clj`). With two lends, a lend that
     allows giving or owning, or a lend in an act whose `:who` is not
     `:system`, it is no making act. Its rows are those of the same facts
     in a made lane, and `:only-an-owner-writes-a-setting` is not asked of
     it.
   - After the making act, a setting is an owner's alone, as before. What
     his Q4 line asks, an agent that lends on at most the settings it was
     given, is not built: the right is left open.

6. **Two calls that he handed to the session: A5, and how the experiments'
   runs are written.** The questions (4 and 5, «37e071a8»): "A5: settled
   before Experiment 1, or a freeze on gate rules until it is." and "What a
   Mira Layer is to you, and Q2." Q2 is «ed4c8a42»'s "One run is one agent
   on day 1, with who and run as one id until the run across lanes is
   designed. Yes or no." His answers (‹cb89b70c›): "4.bro i am spent i
   don't have in me to make any more decisions what is pending on a5 that
   might require later on to fix it i would rather do it now", and "about
   q2 same as 4". The session took both («8d5bcbc5»); each is a session's
   and his to turn:
   - A5: "Nothing that has to be done now, and nothing written during the
     experiments will need fixing for it." Its picks: "`:version` stays
     what `act.clj` says: the edition of the list of parts."; "No gate rule
     changes after the first kept act until the way to mark the rules'
     edition is built."; "Nothing is added to a thing for it now." By their
     titles only, it named what the freeze holds back, entries of
     `src/proposal/OPEN-FOR-SID.md`: B4, B5a, B7a, C4 and "both kept in one
     lane".
   - Q2: "Runs are built with this change, so the same agent run N times is
     written as N runs. An agent can still act as itself."
   - His fifth answer gives the store nothing to keep: "5. mira layes is
     just the mira schema that is to be used in experiment 2" (‹cb89b70c›).

Not built, and open:

- **The end of a run.** `run end` closes the run's session in Auth and
  writes nothing in the store: what was lent to the run stands until a
  lender above it ends it. And a run, like any holder, may lend what it
  holds to another person's agent without the right to give (entry 3 of 26
  to 28 November; B5 in `src/proposal/OPEN-FOR-SID.md`). The review asks
  for his word on this before the first kept act («6a636b38», finding 1;
  B8 in that file).
- **A run is a name, not a wall.** A connection that may act as the run may
  also act as its agent, with all that the agent holds. The command line's
  own words for `run new`, "What the run may do is what is given to it",
  say more than the code does. Two of the runtime's refusals have no proof:
  of another sign-in's session, and of a closed one, named as the run. The
  review would have mended both before the merge («6a636b38», findings 2
  and 3).
- **One id for a run and for a session in Auth** (`run-of`). Entry 2 of 26
  to 28 November says, in a session's reading of his "1a", that a login
  `:session` is not renamed into a run.
- **What still holds a session.** Auth's `:making-session`, kept in Auth's
  log at each first sign-in, which nothing reads; a page's `:session-for`;
  `:in-a-session` on `:send`; and `:driven-by` (F16, under C1 in
  `src/proposal/OPEN-FOR-SID.md`). The review asks for his word on
  `:making-session` before the first person enters («6a636b38», finding 5;
  A9 in that file).
- **`src-server/`** still writes `:session` on its acts, which a gate now
  refuses, so its proofs cannot pass on `main`. Where that tree goes is his
  («6a636b38», finding 4).
- **Depots from before.** A second run refuses a making act that carried
  `:session`, so a store's depots and Auth's log from before this build are
  thrown away together («6a636b38», finding 6).
- **What the system may write.** At the store, nothing ties the agent of a
  making act's lend to the lane's person; the runtime does. The runtime
  sends the agent's `:builds-on` and `:marked-keys` unchecked, so a bad
  value leaves a refused act of the system in the log («6a636b38», finding
  7).
- **Not built:** the form of a reference (C2 in `OPEN-FOR-SID.md`), a right
  of settings (entry 5), taking a draft over and the read and page that it
  needs (entry 4), and a count of lanes made that lasts, by person and not
  by sign-in.
- **A5** (entry 6), and the rules' edition with it.
- **Real data.** Entry 5 of 12 October holds three machines, three copies
  and Rama's own backups "when real data is kept". Whether the experiments'
  log is that data, and where that list stands before Experiment 1's first
  act, was not checked.

## Mends and a decision of 7 December 2026 — a holder's permissions, the letters of an id, and strings

Three changes of one day, each from a break that Experiment 1's two runs found,
as an Antigravity session listed them for Sid: the first three of its list "A.
Plain Bugs", which he pasted into another session (‹d32932a6›, its second
paste). Entries 1 and 3 are no decision of Sid's: each mends what the store
must hold whatever anyone chooses, a session's work, and his to turn; entry 3
departs from the words of his entry 7 of 12 October, and says how. Entry 2
holds his pick of a bound, A2; how far it reaches is said apart. Each was built
from a prompt that he pasted: entry 1 from ‹2bfba921›, entries 2 and 3 from
‹ae3d0ac5›. He had asked the Antigravity session for a "prompt for 2 and 3"
(‹7e1b3e32›); the record does not keep what that session wrote.

### 1. A holder holds 32 permissions over a lane at most

A session built it on 7 December 2026 from a prompt that he pasted to have it
built: the prompt is the text of an Antigravity session in which he had typed
"ok so tell me the bug and the solution so i can delegate it to opus-max for
implementation" (‹876518ce›). Each rule below is that session's or the
building session's, and his to turn.

**The finding.** Experiment 1's report says that a probe lent 33 permissions
to one holder in one lane (P1.12b): the gate took each, and from then on every
read of that holder's rights in that lane answered `:too-many-permissions`. A
read of rights takes at most 32 keys of a holder's run in the order by holder,
in one turn of the task that it does not give back; no gate kept a run within
that.

**What is built.**

- A gate refuses an act that would leave one holder with more than 32
  permissions over the lane's default group that were not ended, with the word
  `:holder-would-hold-too-many-permissions`, for the act whole. What counts is
  the holder's keys after the act: those before it, less the ones that the act
  ends, with the ones that it gives. So one act that ends one of hers and gives
  her one at 32 is taken. A permission for one exact act has no key by holder
  and is not counted. A permission that fell with one above it was not ended:
  it keeps its key, and counts, until its holder or an owner of the lane ends
  it, since a read examines its key too; its lender cannot, once the lender's
  own has ended (`holders-fault` in
  [gate/decision.clj](softland/store/gate/decision.clj); the number is
  `max-holder-permissions` in [record/rows.clj](softland/store/record/rows.clj),
  which the read path takes too).
- A gate reads a holder's run only for an act that gives a permission over the
  default group, and only when no other check refuses the act. A plain write,
  a change in place, an end alone and a give for one exact act read nothing
  more.
- The read of an asker's rights counts the keys of each run of its plan apart,
  32 for each. It had counted 32 over a person's own run and everyone's
  together, so a person could be told `:too-many-permissions` with every run
  within 32: a person at 32, beside 20 permissions to anyone that fell. The
  prompt did not name that bound; the building session took it out. The cost
  is in the worst turn. A turn of `lane-rights` examines at most 96
  permissions where it examined 32, and 128 for what another holder holds
  where it examined 64, and each can cost up to 32 rows, its own among them:
  3,072 reads of a row at most where it was 1,024, and 4,096 where it was
  2,048, in one turn that holds the task, a second or two for every lane on
  it. Only acts made for it reach that: lends in chains 32 deep, under many
  holders, by someone who may give in the lane.

**Why 32.** It is the bound that the read had. Each permission that a read
examines can cost a row for each permission of its chain, up to 32, in a turn
that holds the task; 64 would double the worst turn. The one number is both
the read's bound and the gate's rule, so that the two cannot come apart again;
a later change of it is a change of a gate rule (A5, below). It is a number in
code, not a fact that a person or a lane sets: a floor that keeps one turn
bounded.

**Beside what stands.** Entry 1 of 26 to 28 November says in its bold line, a
session's words, that a holder "can have any number of permissions in a lane".
Sid's line is "I think yes it can have more than one permission" (‹95754ddf›).
Over the lane's default group a holder now holds 32 at once; for one exact act
each, any number.

### 2. An id holds no UTF-16 unit from U+D800 on (A2)

**The finding.** An entity whose id held a letter outside the first plane was
taken by a gate and read back as an entity, and a run that named it as an end
was turned away (`:range-end-not-ordered`): a table keeps its keys by code
point, Rama was seen to cut a range by Java's order of Strings, and the two
orders part only where a text holds a UTF-16 unit from U+D800 on
([OPEN-QUESTIONS-rama.md](OPEN-QUESTIONS-rama.md), 5). So the store took an id
on write that it would not take as the end of a read.

**His word.** Of whether such letters belong in ids (‹876518ce›): "3. hmmm
should we use these types of characters for ids, ids are not something that any
reader would have to read so what exists there does not matter from the user
pov, its also not a password kind of thing that would be benefiting from the
range of randomness, then there is if we decide to not be able to add them then
we need to first figure out the list of all such. If we allow them then we need
to figure out how to solve them and what is the trade off there. So I don't
have visibility into the tradeoffs for this". Then (‹340262e7›): "3. A2 so we
can cover the chinese script as well, not sure what benefit we get for the id
but fine ... ok wait is this uuid or a general key-value pair's key you calling
an id because uuid is system given so doesent matter for A1 or A2 but if its
for all kv then it does matter immensely". What A1 and A2 said, and what he was
told of his last question, are in the Antigravity chat and not in the record.
Eleven minutes later he asked that session for a "prompt for 2 and 3"
(‹7e1b3e32›). The prompt that he pasted gives A2 as "restrict `act/readable-keyword?` so
neither a keyword's `namespace` nor its `name` may contain any UTF-16 code unit
`>= 0xD800`", one that keeps Chinese "as direct keyword IDs and fact keys `:k`".
His pick is the bound at U+D800, so that Chinese stays; that it reaches the key
of every fact is the prompt's, and his question about that is the one above.

**What is built, a session's.**

- An id is a UUID, or a keyword that reads back and holds no UTF-16 unit from
  U+D800 on (`id-keyword?` in [act.clj](softland/store/act.clj)): a lane, an
  entity, a fact's key, a who, a holder, and each id that a setting or a
  permission names. So an id that can be written can be the end of a run, as
  it can be read.
- An act that names another is refused: `:malformed` for an entity or a key;
  `:who-not-a-party` for its who; `:permission-fact-not-a-permission` for the
  holder of a give or its giver; `:builds-on-fact-not-a-list-of-lanes` and
  `:marked-keys-fact-not-a-set-of-keys` for a setting. A lane that is no id
  gets no act-id from the door; a thing appended past the door under such a
  lane is a stray, kept with no answer (`:act-id-malformed`), where a lane with
  such a letter was answered before. A query that names one is turned away by
  its shape, with the word of its part: `:entity-not-named`,
  `:range-not-named`, `:held-not-named`, `:lanes-not-a-list-of-lanes` and the
  like.
- The bound is on ids, and not on `readable-keyword?` as the prompt had it.
  The key of a table is made of ids and never of a value, whose order by value
  goes by its digest; so a keyword in a value is held to reading back alone,
  and `:v :tag/𠮟` is taken, where the prompt's rule would refuse it.
  Whether a keyword in a value should hold the bound too is his.
- The query's rule `:range-ends-are-ordered` and its word
  `:range-end-not-ordered` are gone: no end that passes the query's shape can
  break it. The read path's guards stay, as the prompt asked of
  `clean-holder-run`: those that test a run's ends cannot fire while ids hold
  the bound, since an end is made of ids, and `row-in` can still meet a key of
  another hand (`outside-the-agreed-range?` in
  [rows.clj](softland/store/record/rows.clj)). Taking out the ones that cannot
  fire is a cleanup not done.
- What the bound costs: an id holds no letter outside the first plane, the
  rare Han letters among them (𠮟, U+20B9F, which Japanese writes) and
  the living scripts of that plane, such as Adlam, Osage and Hanifi Rohingya;
  and none from U+E000 on, where the compatibility and presentation forms are,
  and the wide and narrow ones (Ａ, U+FF21). A UUID, or a keyword below
  U+D800, is the way on, and such a letter can stay in a value.

**Wider than the order needs.** The two orders part only where one text holds
a letter outside the first plane and the other holds one from U+E000 to U+FFFF
at the same place. Leaving out either class alone removes every case: of
200,000 random pairs of ids, those with letters below U+D800 and outside the
first plane parted 0 times, those with letters below U+D800 and from U+E000 on
0 times, and those with all three 44,735 times (a probe of 7 December, on
`before?` and Java's `compareTo`). So a bound that leaves out U+E000 to U+FFFF
alone would keep the letters outside the first plane, the rare Han letters and
those scripts among them, and lose only the compatibility, presentation and
wide forms. A2 leaves out both, which holds also if Rama's fault, whose cause
was not found, is more than the order. Which bound it is, is his; a change of
it is a change of a gate rule, best made before the first kept act.

**Not as the prompt says.** The prompt says that A2 keeps "Hindi/Devanagari"
among direct ids. It does not, and nothing did before: a keyword reads back,
for the store, by a pattern that takes letters and digits and no mark
(`token-pattern` in [act.clj](softland/store/act.clj)), and Devanagari,
Bengali, Tamil and Thai write with marks, as Arabic does with its vowels and
Hebrew with its points, and as any letter written in two parts (NFD) does. So
`:नमस्ते` is no id and no value, though EDN and Clojure read it back. Whether
the pattern should take marks, and with that which of two spellings of one text
an id is, is his.

### 3. A string holds no half of a surrogate pair alone

**The finding.** A string that held half of a surrogate pair alone, such as
`"a\ud834"`, passed `value?`. Experiment 1's neon run found that the JDK's
WebSocket refused to send a frame that held one, and that when such bytes went
to the runtime another way, it closed the connection (P1.13 of its report). On
a depot, Rama's writing of a record puts `?` in the place of the half, so a
gate takes `"a?"` and the place reads back as `"a?"`; and the digest is the
same for both, since Java's UTF-8 of each is `a?`. The store gave back another
string than it was given.

**Why it is floor.** What the store takes it gives back as given; nobody can
rightly want a string of theirs kept as another. So this is a mend and no
choice of anyone's.

**What is built, a session's.**

- A string is a value only when each surrogate in it is half of a pair, at
  every depth (`well-formed-string?` in [act.clj](softland/store/act.clj)). An
  emoji or a musical symbol, each a pair, is a value as before. An act whose
  fact holds such a string is refused `:malformed`, and a query that asks what
  points at one is turned away.
- The door appends no thing whose text holds one, in a string or a keyword,
  and says `:read-the-act` (`readable-hex-of` in
  [digest.clj](softland/store/door/digest.clj)): the gate cannot see the half,
  which Rama has changed before the gate reads the thing. The door judges no
  form, so it says none of a gate's words. A client that appends without the
  door still has `"a?"` kept: the door's proof runs both on this module.
- On the wire, a frame whose form holds one, in a string, a keyword, a symbol
  or a character, is no frame (`:an-unpaired-surrogate`,
  [frame.clj](../src-wire/softland/wire/frame.clj)): the runtime turns it away
  before it reads the word, and the command line, which reads each of its
  frames back before it sends it, sends none. A text of a word (`text?`) and a
  digest hold none either. Auth refused one already (`carried?`).
- `text/utf8-count` still counts a half alone as one byte, as Java writes it;
  no gate is given such a string to count.

**Beside entry 7 of 12 October.** That entry, Sid's, reads "An act from a maker
who may not act is written to the log, and then refused. The door checks
nothing first", and holds his "why don't we store both? Like the data is
useful" (‹071290dc›). The door's new test departs from its words: such a thing
is not appended, so the log holds no trace of the attempt. The log could not
hold it as given in any case: what Rama keeps is the changed string, and a gate
takes that one. A way that keeps the attempt as well exists: the door appends
the thing's text with the half written as an escape, under a part of its own
that a gate refuses. That is a new form of what the log keeps; it, or the
door's test as built, is his to say.

### What the three meet

- **A5.** Entry 6 of 2 December holds a session's pick: "No gate rule changes
  after the first kept act until the way to mark the rules' edition is built."
  Entries 1 and 2 change what a gate takes. Entry 3 changes what the door
  appends; a gate, which is never given half of a pair, takes what it took.
  No act has been kept for good.
  Experiment 1's two runs, of 5 and 6 December, each ran on Rama's in-process
  cluster in the cloud container of the model that ran it, and their stores
  ended with it: the neon run's report says it ran "against live in-process
  `src-runtime` (`Store` + `Auth` Rama IPC + Jetty HTTP/WS)", and the Fable
  run's says "That night's store ended with its container, and the acts are
  kept as files." Sid said on 2 December that the experiments "will run in the
  live depot" (‹f63fde16›); these two did not. So the freeze has not begun,
  and the three come before it. Entry 1, as first written, said that
  Experiment 1's log was kept, and asked whether the mend turned the pick; it
  was not kept, and the mend does not. The Fable run's acts, kept as files,
  would be held to these rules if they were sent again.
- **The run-again fixture** was not made again. Its acts hold four letters
  outside ASCII (日, 本, ß, ö), all below U+D800, no string with half of a
  pair, and no holder near 32; its tables come out the same.

## Decisions of 8 December 2026 — only the system writes a lane's limits

One rule of a gate, decided before the first act that is kept for good: who
may write a lane's limits. Entry 6 of 2 December holds that no gate rule
changes after that act until the rules' edition is built, and "What the three
meet" of 7 December says that no act has been kept yet.

Sid's rule for what is settled now, as the build's brief gives it: "anything
that has to be has to be in clojure code i want to decide now anythign that
can be data i don't want to sdecide now".

| # | What was put to him | His word |
|---|---|---|
| 1 | Only the system writes a lane's limits. The lane's owner asks. | "Yes I agree and this seems right to me." |
| 2 | The system's act gets into a made lane by a third exception: an act of the system that writes only the lane's limits needs no permission. | "yes to all" |
| 3 | A making act carries limits only when the system makes it. | "yes to all" |
| 4 | The word a gate gives when it refuses anyone else's limits act: `:only-the-system-writes-limits`. | "yes to all" |
| 5 | The key keeps its name, `:softland.store/limits`. | "yes to all" |

Where these words come from: the brief of this build, which he pasted on
8 December 2026 to have it built. The record on his machine holds no line that
he typed between 05:39 and 07:17 UTC that day, and none with these words, so
this section cannot give their ids; they stand here as the brief gives them.

Who asks, who says yes, what is free and what a person's numbers are can be
data, or a program that changes any day. None of it is decided.

### What it narrows, for limits only

- **Entry 6 of 26 to 28 November**, "Any owner writes the lane's settings", and
  his line of 7 December beneath it, "any owner and owner is who has all the
  permissions access". Both stand for what a lane builds on, its marked keys
  and who may read its acts whole. An owner no longer writes the limits.
- **What a making act may carry.** Entry 5 of 2 December let the system's
  making act hold the lane's settings of what it builds on and its marked
  keys, and the build of the ceiling's numbers, of 7 December, let any making
  act hold the lane's limits too (a point of that build's brief, a session's
  text that he pasted to have it built). A making act now holds limits only
  when its `:who` is `:system`. The other two settings are as they were.

### What comes with it, a session's

- **A limits fact from anyone but the system is refused.** In a made lane, a
  valued fact under `:softland.store/limits` in an act whose `:who` is not
  `:system` gets `:only-the-system-writes-limits`: the lane's owner, and an
  act under a yes for that exact act. The check reads the act's `:who` and
  nothing of its permission (`fact-fault` in
  `softland/store/gate/decision.clj`). Three words come before it, as they
  did, in an act that is heard under a permission, whoever sent it: a limits
  fact that names a fact to replace which is not the current one is
  `:replaced-fact-not-current`, a limits fact on another entity than the lane
  is `:setting-not-on-the-lane`, and a retract under the key is
  `:store-key-retract-not-built`. From the system with no permission the last
  two are `:no-permission`: the act that needs none holds one valued fact on
  the lane, and these are not that act.
- **The system's limits act needs no permission.** An act whose `:who` is
  `:system`, that names no permission, and whose one fact is a valued fact
  under the key on the act's own lane, is heard in a made lane: the third act
  that needs no permission, beside the making act and the act that ends only
  its author's own (`standing`, `system-writes-only-the-limits?`). With any
  other fact in it, it is `:no-permission`; in a lane that is not made, it is
  `:lane-not-made` or `:lane-belongs-to-the-other-gate`. It is held to the
  limits that stood before it, to the floor and to the ceiling. The floor's
  ground is now that the system can always write a lane's limits again. Where
  the system holds a permission in the lane, as in the base, its act under
  that permission is taken as before; its limits fact is read by its `:who`
  there too.
- **A person's making act that holds limits does not make the lane.** It is
  refused `:only-the-system-writes-limits` at its standing
  (`making-act-but-for-its-limits?` in `softland/store/gate/first_act.clj`),
  so no limits are read for it and it is kept at the smaller bound. The same
  act without the limits is a making act, held to the store's default limits:
  it is taken when it fits them, and refused with the lane's word when the
  limits were what let it in, as an act that marks 33 keys is. So a person's
  own making act makes a lane at the default limits and no other. The
  system's making act is held to the limits that it writes, as before.
- **A gate checks the act's `:who` and no sender, so who may send an act in
  the system's name is the runtime's part, as `MODEL.md` already says of every
  act.** Any program that can reach the depots can name `:system`, and so can
  write the limits of any made lane between the floor and the ceiling. The
  runtime's seam refuses a caller's act whose `:who` is not her own, and only
  its own code sends as the system.
- **Not built, and not decided:** a word by which an owner asks for limits, a
  program that answers, and where an ask and its answer are kept; which raises
  are free, need a yes or cost money; numbers for each person; what a new lane
  starts with; stopping a lane through its limits. The runtime's `:make-lane`
  still passes its caller's limits to the system's making act: every ask is
  given, up to the ceiling. That is the runtime's default today and no rule of
  the store. No word of the runtime changes a made lane's limits. So today
  only an agent that its person made sets a lane's limits, by what it asks at
  the lane's making. The lane's owner cannot, at the making or after:
  `:make-lane` refuses a person (`make-lane-now` in
  `src-runtime/softland/runtime/seam.clj`), her own making act holds no
  limits, the lane that the system makes at her sign-in names none, and no
  word changes them afterwards.
- **The run-again fixture was made again** for this rule, its sixteenth
  making; its README says what changed in the hand and what the store with the
  new rule gave when it was fed the fifteenth's records.

## Decisions of 8 December 2026 — every act that a gate takes is kept whole

One rule of a gate, and how a gate weighs a thing, decided before the first act
that is kept for good. The build of that day found that a gate could take an act
and not keep it: the weight counted a decimal's text and, on top of it, the
digits that it holds, so that an act in its normal form of 256 facts of 64 KiB,
each a vector of `1M`, which every lane takes at its default limits, weighed
44,744,253 bytes against a bound of 33,554,432; and the trailing zeros of a
decimal, which the declaration does not count, weighed without a bound
(`/mnt/data/projects/research/softland/kept-weight-2026-12-08/`).

| # | What was put to him | His word |
|---|---|---|
| 1 | Point 3 of the plan: (3a) a number weighs its text plus only what its text hides, so an act in normal form weighs its own text, which changes the weight in line rows; (3b) a gate refuses an act it can't keep whole, a new gate rule with a new reason word; (3c) the bound set by arithmetic beside it | "Yes, build 3a, 3b and 3c" |
| 2 | The reason word of that refusal | `:too-heavy-to-keep` |

Where these words come from: a question that the build's session put to him in
its own words on 8 December 2026, after he pasted the plan of 3a to 3c, a
session's text, with no line of his own above it. His answers are the two
options that he chose, given here as the session wrote them, without the
"(Recommended)" that the session put after each.

### What it changes

- **3a.** In a thing that the declaration took, a decimal weighs its one text
  and the trailing zeros that its text strips, a byte each, and no more
  (`weighed` in `softland/store/door/digest.clj`). So an act in its normal
  form weighs the bytes of its one text. A thing that the declaration refused
  is weighed as before.
- **3b.** After every other check, an act whose weight is over
  `max-kept-weight` is refused `:too-heavy-to-keep`, and none of its facts is
  written (`not-kept-whole` in `softland/store/gate/decision.clj`, at the
  stage of the places in `softland/store/gate/walk.clj`). So no line row of a
  taken act says `:too-heavy`.
- **3c.** `max-kept-weight` is 39 MiB, where it was 32 MiB, Sid's call of 22
  November 2026; the arithmetic is beside it. An act in its normal form weighs
  23.7 MiB at most at the store's ceiling, and one that the wire carries 38.6
  MiB at most: a decimal sent written out, such as `120000000000M`, weighs its
  one text, `1.2E+11M`, and the zeros that it strips, more than the frame
  held of it. `:max-thing-weight-of-one-read` is the same number.

### What comes with it, a session's

- **A whole number with an `N` weighs its text.** The plan asked whether `1N`
  could weigh as `1`, its normal form, to keep the bound at 32 MiB. It could,
  with the text walk handing such numbers to the weight; it would not keep the
  bound at 32 MiB, since the decimals above take an act that the wire carries
  to 38.6 MiB. So the build kept to decimals.
- **An act that is not weighed gets the word too.** No act that the declaration
  took can be one: its parts are values, ids and the act's own parts, each of a
  class that the weight knows, and the declaration read each of them.
- **Two numbers, one value.** `:max-thing-weight-of-one-read` is written in
  `softland/store/read_path/query.clj` as well, so that the wire and the command
  line, which load that namespace, load no code of a gate; the read path's pure
  proof holds the two equal.
- **The run-again fixture was made again** for the weights of the kept acts
  that hold a decimal, its seventeenth making; its README says what changed.

## Decisions of 8 December 2026 — a decimal weighs what it holds, and which acts a gate promises to keep

One rule of how a gate weighs, and what the number of the rule above promises,
decided before the first act that is kept for good. It replaces 3a's weight of a
decimal and 3c's number, of the section above; 3b, the refusal and its word,
stands as it is.

The build of the section above worked its number, 39 MiB, out from the wire's
frame, and a review of that day found by reading that an act through the wire
could pass it. A later build was to bring the number back to 32 MiB by a new
weight of a decimal, with new arithmetic from the frame. It stopped: it built an
act, read it with the wire's reader, held it to the declaration at the store's
ceiling, and weighed it.

| What was measured, one act of 29,878,693 bytes of frame | |
|---|---|
| What `:act-bytes` counts of it | 18,858,254, of 18,874,368 at the ceiling |
| Its one text | 24,749,171 bytes, 23.60 MiB |
| Its weight by the rule of the section above | 48,579,171 bytes, 46.33 MiB, over that section's 39 MiB |
| Its weight by the rule of this section | 34,624,323 bytes, 33.02 MiB, over 32 MiB |

Two spellings made it. Eighteen values are maps that the frame writes as EDN's
namespaced map, a namespace of 3,000 letters once for 347 keys: about 5 KB of
frame for 1 MiB of one text, so the frame does not bound the text. And 2,383
decimals are each written `1`, 10,000 zeros and `M`: nine bytes of one text,
`1E+10000M`, for 4,153 bytes of unscaled value, so neither the frame nor
`:act-bytes` bounds what a decimal holds. A third, run apart: `[0N]0N` a
thousand times is 8,001 bytes as it arrived and 6,001 in its normal form
(`/mnt/data/projects/research/softland/decimal-weight-2026-12-08/`, on Sid's
desktop).

| # | What was put to him | His word |
|---|---|---|
| 1 | The stopped build's two bases for the number, either of which keeps 32 MiB: (a) `:act-bytes` counts each value as it arrived, with what a decimal hides; (b) the promise covers acts in their normal form, and an act in another spelling that weighs more is refused `:too-heavy-to-keep`, through the wire too. This session's reply took (b) at 32 MiB, with the stopped build's weight of a decimal, and wrote the points of the build | "that session is closed you do it" |

Where these words come from: he pasted the stopped build's report into another
session on 8 December 2026, with no line of his own. That session answered with
its pick, (b) at 32 MiB, and a brief for the session that had stopped. His line
is his whole answer to that reply. The pick and its grounds are the session's;
his line is the go to build what the reply put (‹92da6315›, 18:01 UTC, answering
«3c660aef»).

### What it changes

- **A decimal weighs what it holds.** In a thing that the declaration took, a
  decimal weighs the larger of its one text and the bytes of its unscaled
  value, read from the length of its bits (`weighed` in
  `softland/store/door/digest.clj`). `1.50M` weighs the four bytes of `1.5M`;
  `1.000000000000M` weighs six. The weighing strips no zeros of its own. A thing
  that the declaration refused is weighed as before.
- **`max-kept-weight` is 32 MiB again**, and `:max-thing-weight-of-one-read`
  with it.
- **What the number promises: an act in its normal form.** Such an act weighs
  the bytes of its one text, 23.7 MiB at most at the store's ceiling: 18 MiB of
  values, 5,978,837 bytes around them and the door's act-id and time. So no act
  in its normal form within the ceiling is refused `:too-heavy-to-keep`, by
  whatever road it came.
- **An act in another spelling can be refused so, through the wire too.** The
  limits of a lane count an act's normal form, which is what the rows of its
  facts hold; the weight counts the thing as it arrived, which is what the line
  keeps. Between the two stand the zeros that a decimal hides, and a byte for
  each whole number with an `N` that fits in a long. Nothing counts those but
  the weight. An act of ordinary spelling stays under the
  number: `1.50M` and `12.00M` weigh their text, and 8.3 MiB lie between the
  heaviest normal form and the number. Its writer sends the normal form, which
  is what the wire already says of its own frame
  (`softland.wire.words/max-frame-bytes`).
- **The number is no longer worked out from the frame.** The frame bounds how a
  thing was written on the wire, and no part of what a gate keeps.

### What was not chosen, a session's

- **(a), `:act-bytes` counts the thing as it arrived.** One count would bound
  two things, what the fact rows hold and what the line keeps, and
  `:value-bytes` and the token's bound would still count the normal form.
- **Turning EDN's namespaced map away at the wire.** It closes one spelling
  and leaves the others.
- **A door that appends the normal form** would make every act through it
  arrive in that form. It is no rule of a gate, so it can be built on any day;
  it changes what a depot holds, and it was not put to Sid.

### What comes with it, a session's

- **The run-again fixture was made again** for the weights of the kept acts
  that hold `1.50M`, its eighteenth making; its README says what changed.
- **Found beside it, not mended.** One strip of a decimal of 65,533 zeros took
  0.89 s on Sid's desktop, and in the run above the declaration's check took
  47 s and the weighing 48 s for the one act. The store's page already says
  that each thing pays the strip, a stranger's too
  (`softland/store/README.md`, "One cost is in the digest's walk itself").

## Mends of 13 December 2026 — a number as it arrives, the order of two checks, a holder's run, and the other gate

Four changes of one day, on the branch `fix/store-confirmed-bugs`. None is a
decision of Sid's. He pasted a prompt that asked for them, a session's text
with no line of his own, which named four faults of the store as built and
called them independent of the choices that wait for him; the record holds
its words in no line of his and in no session's text. Each rule below is the building session's, and his to
turn. No act is kept for good yet, so no rule here changes the answer of a
kept act. `softland.store.mends-proof` holds each, by the walk in memory, and
the checks of the other proofs that said the earlier behaviour say the new
one.

### 1. A number is held as it arrived, and a decimal's zeros go out without the JDK's strip

**The finding** is the last line of the section above: the JDK strips a
decimal's trailing zeros in time that grows with their square, and each walk
that makes a decimal's text or its normal form paid it, for a stranger's
thing too. The prompt named it by the 47 seconds and by the decimal of 65,533
zeros; those are two measures of 8 December. The 47 seconds were one act of
2,383 decimals of 10,000 zeros each, and one strip of 65,533 zeros took
0.89 s.

**What is built.**

- `stripped` in [act.clj](softland/store/act.clj) gives what the JDK's
  `stripTrailingZeros` gives, unscaled value and scale, by powers of ten that
  double. The normal form of a value, the one text and the check of a token
  call it. 65,533 zeros: 4 ms where the JDK's took 949. The act of 8 December
  is decided whole in 1.1 s, where its check took 47.4 s and its weighing
  47.6 s (Sid's desktop, JDK 21).
- `max-number-bits`, 217,706: the bits of a number of 65,536 digits, which is
  `max-token-text`. A big whole number or a decimal over it, as it arrived,
  makes its value no value: the shape refuses the act
  `:number-or-keyword-too-long`, from the length of the number's bits, and the
  one text writes the number `#number-too-long`. `1` and a million zeros with
  an `M` is decided, digest and answer, in under 0.1 ms.
- A key of a thing that is no keyword is no part and is not looked up.

**What it narrows.** A decimal whose unscaled value as it arrived is over the
bound, and whose text in its normal form is within `max-token-text`, was
taken and is refused: `1` and 70,000 zeros with an `M`. The wire carries no
such number, since it holds each token of a frame to `max-token-text`; only an
appender other than the door's road could send one. The maker's `parse` gives
the word too, so `softland.store.act/reasons` holds seven words.

**What the prompt asked and is not built.** It asked for a bound on "raw act
byte size before EDN/BigDecimal parsing". The store parses no text of an act:
a thing arrives as a value, from the wire's reader or from Rama's reading of a
depot's record, and the wire holds its own frame and tokens to bounds
(`softland.wire.frame`), outside the three trees that the prompt allowed. A
gate's work on a thing is now of the order of its bytes, and "the door bounds
nothing" stands as it did.

**Found beside it, not mended.** Clojure's own hash of a decimal strips its
zeros with the JDK. A map of more than eight keys and every set take that hash
of each key or part as they are built. So a decimal of 65,533 zeros as a key
or as a part of a set costs 0.87 s where the collection is built: in the
wire's reader, in the runtime, and in Rama's reading of the depot's record on
the gate's task, before any code of the store runs. The mend would be at the
wire or at the door, a rule on a decimal that is a key or a part of a set; it
is a choice, and Sid's.

### 2. What an author may do is asked before what a fact replaces

**The finding.** `places` asked first whether each fact that an act names to
replace is current, and then what the act's author may do. So an act of one
who may not write was refused `:replaced-fact-not-current` when the fact that
it named was stale, and `:permission-does-not-allow-writing` when it was
current: anyone with standing in the lane, a stranger who sees through
everyone's permission among them, learned from the word whether a fact was
still the one at its place.

**What is built.** The order of `fault-before-the-bound` in
[gate/decision.clj](softland/store/gate/decision.clj): a setting that is not
on the lane; what the author may do with each fact; each fact that names
something to replace; the result as a whole.

**What it changes beside.** Of an act with two faults the first word in the
order is given, so three pairs changed their word. A stale fact beside a
setting on another entity: now `:setting-not-on-the-lane`. A stale fact by one
who may not do what the fact asks: now the word of that. And in "Decisions of
8 December 2026 — only the system writes a lane's limits", "What it narrows",
the sentence "Three words come before it" holds for two of the three: a
limits fact that names a stale fact, from one who is not the system, is now
`:only-the-system-writes-limits`.

**Not mended.** One who may write and not see is still told whether the fact
that she names is current: that is the answer to her own act. The checks of a
change of a permission compare what the act says with what the permission
says before they ask who may change it, so their words tell one with standing
who names a permission's id what it says; the words of `standing` tell anyone
whether an id was given, ended or used, as "Decisions of 26 to 28 November
2026" has them. Neither was in the prompt, and neither is changed.

### 3. A holder's run: a permission that fell holds no give back, and a lend through everyone that gives nothing more is refused

It changes entry 1 of "Mends and a decision of 7 December 2026", a session's
rules: there a permission that fell with one above it "counts, until its
holder or an owner of the lane ends it".

**The findings.** Two, of one bound. A person whose permission was ended and
given again could lend her own agent nothing, when she had lent it 32 before:
those fell, kept their keys and counted, and she could not end them, her own
having ended. And one who holds a permission only through everyone may lend
what it allows to any agent or run, her own or another's, with no right to
give, which is how an agent comes into an open lane: so one stranger lent
another person's agent 32 permissions to see, in one act, and from then on no
give to that agent was taken.

**What is built.**

- A gate reads the keys of a holder's run where it read their count
  (`[:holder-run from to limit]`): the same one read of the table.
- When the count alone would refuse an act, the gate reads the row of each
  permission of the run and the rows above it, and those that fell do not
  count. An accept takes their keys out of the order by holder. A fallen
  permission never stands again, since an end is for good, so no read misses
  the key; its row stays, and it is ended as before.
- An act under a permission that everyone holds, or under one lent from such
  a one, is refused `:lend-through-everyone-gives-nothing-more` when a lend of
  it gives its holder nothing that the holder does not already borrow, at
  this moment, from the same permission of everyone's. So through one such
  permission a run takes a key for each right that it allows, two at most.

**What it costs.** A run that is examined costs a row for each permission of
the chain of each of its keys: 1,056 rows at most for one holder, at the
bound, with every permission lent 32 deep, which only one who may give in the
lane can build. An act through everyone pays the examination at each lend; an
act of anyone else only where the count would refuse it.

**What it does not hold, and what it takes.** A lane with sixteen permissions
that everyone holds lets 32 keys of strangers into one run; only one who may
give to everyone makes those. A lend that is refused so stands on another's
lend: when that one ends, the holder is lent to again. And one who holds a
named permission with no right to give can still lend a borrower 32 times.
Whose agent an agent is, the store does not know (B5a and B8 of
`src/proposal/OPEN-FOR-SID.md`); a rule on who may lend to whose agent is
Sid's, and this entry makes none.

### 4. A thing for a lane of the other gate is a stray

**The finding** is B7a of `src/proposal/OPEN-FOR-SID.md`: both gates keep an
answer under one key, so the same thing on both depots, which an appender
other than the door can put there, had an accept and a refusal
`:lane-belongs-to-the-other-gate` under one act-id with one digest; and the
wrong gate kept a line and a count of stamps for a lane that it never had.

**What is built.** `begin` in [gate/walk.clj](softland/store/gate/walk.clj):
for a thing whose lane starts with the other gate's depot, the gate reads the
row of the lane's depot from its own record with the answer's read, and where
it holds none, the thing is a stray, `:lane-of-the-other-gate`: its digest is
kept under the word and nothing under the lane's keys. The test is the one
that `standing` made, moved before every write. `standing` still gives its
word when asked.

**What it takes.** The maker of such a thing reads no answer. The door sends
nothing to the gate that does not have the lane, so she is an appender other
than the door. Entry 6 of "Decisions of 2 December 2026" names B7a among what
a freeze of the gate's rules holds back after the first kept act; no act is
kept yet. What a change of a lane's depot would still have to build, in
"Decisions of 28 November 2026 — the form of an act", is one item shorter:
the other gate holds no stale answer for the lane.

