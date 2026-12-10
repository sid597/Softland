# Differences — two blind read-backs set beside what they were read from

RUN 2, 11 December 2026. A gatherer set each read-back beside the text it was
read from. Its brief is `proofs/pages/briefs/run-2/c1-set-beside.md`, and it
read only `proofs/pages/3-statements.md`, `2-walks.md`, `4-forms.md`,
`proofs/Softland/Theory.lean`, the two read-back pages beside this one, and
`proofs/pages/findings/run-2.md`. This page collects differences. It judges
none of them: which side is right, and what to do about it, is for a session
that knows the product.

**How to read an entry.** Part 1 sets the wording of a statement (the sentence
under its heading in `3-statements.md`) beside what the reader of the forms
page wrote for the same id (`forms.md` here). For a walk it sets the walk's
steps in `2-walks.md` beside the reader's story. Part 2 sets the forms page's
entry for a name beside what the reader of the bare Lean wrote for that
definition (`lean.md` here). In Part 2 the first line is "Forms", followed by
"Docstring" where the docstring in `Theory.lean` says more than the forms page.
Where an id has several differences they are lettered, and "Known" is lettered
to match. A finding of RUN 1 (X60 to X101) is cited by its id where the forms
page names it at that entry. Its text was not on the pages read here, so
"named" means only that the forms page points to it.

**The second reader's "looks unintended" lines.** The second reader did not
write a section with that heading. It put the lines as indented bullets under
each definition. The gatherer learned that these bullets are those lines from
lines 42 and 50 of that reader's brief (`briefs/run-2/r2-read-back-lean.md`).
It saw them in a search for the word and read nothing else of that brief.
Every such bullet is listed below and marked *(looks unintended)*. Bullets
under a helper that the forms page does not name are in Part 2b.

**"Taken with".** A few differences come only from two definitions read
together. They are marked "taken with" and say which two.

## Counts

**Part 1, prose to forms: 74 entries compared, and all 74 differ** in at least
one point of what must be so. The 74 are the 59 statements of weight "must
hold", the five foundations and the ten walks. The difference is often a
condition that a form adds, and many of those are known.

**Part 2, forms to Lean: 102 definitions compared, of which 77 differ and 25
do not.** The forms page names 107 things in backticks, besides the file's
path:

- 94 are definitions in `Theory.lean`. Counting `W1` to `W10` as ten, that is
  102 definitions compared.
- 3 are theorems: `outsiders_alone_never`, `nobody_raises_herself` and
  `old_record_runs_the_same`. The second reader wrote nothing for them, so
  they are not compared.
- 10 are RUN 1 names that are not in `Theory.lean`: `InsideCan`,
  `CanComeToBeDecidedBy`, `DecidedByIsFixed`, `EveryoneRestsOnGround`,
  `GroundReachesAll`, `OwnReadsMoveOnlyByOwnActs`, `TiesBackToWhoAnswers`,
  `OthersCanEnd`, `CanAlwaysReply` and `RefusedIsRaised`. They have no
  read-back and are not compared.

The 25 with no difference: `EveryoneMaySeeGround`, `DecidedByIsData`,
`OnlyWithStanding`, `RoadOpen`, `WhoAnswersSees`, `AskIsShown`,
`AnswerIsShown`, `RoadStaysShown`, `EveryActKept`, `TightWall`,
`SomeoneInsideMay`, `NamesOnlyEarlier`, `TakesNothingFromInside`,
`SomeoneInsideHolds`, `HolderMayAll`, `HoldersArePeople`,
`ClosedOnlyOnPurpose`, `EntryFollowsGround`, `PointsKeep`, `OnlyKindChanges`,
`NewLayerRestsOnNothing`, `OldKindsJudgedAsBefore`, `Deploy`, `Runs`, `W10`.

**Part 2b: 9 helpers** that the forms page does not name, each with lines the
reader put under "looks unintended": `LentDown`, `ClosedForGood`,
`Unchanged`, `SeesSame`, `SentForAHolder`, `InsideCanAlways`, `DifferOnlyAt`,
`ReallyDecidesBy` and `CannotTell`.

## Part 1 — prose to forms

### S1@1 — "everyone" becomes "who has joined"; "has" becomes "may see" and "can rest on"
- Statement: "There is a shared ground, and everyone has what is in it."
- Read back: "At all times, everyone who has joined is allowed to see every spot of the common layer. And at any time, anyone who has joined can, on her own, make her own layer build on the common layer. That her layer already does so from the moment she joins is left to S75@1; parties who have not joined are not covered at all. ... (By the page's rule on X106, "at any time" here holds while her layer is not frozen for good.)"
- Difference: (a) Less: "everyone" becomes only those who have joined. No sentence covers a party who has not joined. (b) Something else: "has what is in it" becomes two things: permission to see, and a "can" to make her layer rest on the ground. That she has it without acting is not in this entry; it is left to S75. (c) More: a condition, "while her layer is not frozen for good". (d) Less: "There is a shared ground" is no sentence. The common layer is only a word that every design is given.
- Known: (a) X80, named on the forms page. (b) The entry's "Adds" ("having it from the start is a default, X60"), and X60, named on the forms page. (c) X106. (d) No.

### S2@1 — "kept as data" becomes "can be changed from inside"
- Statement: "What the ground holds is kept as data: the ingestors, converters, tools, sign-in ways and defaults."
- Read back: "At every content spot of the common layer, people acting in normal use can at any time get the common layer to have any value there. And every rule spot of the common layer can at any time be changed in normal use: the rules are data, not fixed in code. ... the second says only "change", not "to any value". Unclear: "the inside" names nobody; I read it as "some run of normal-use acts by whoever is allowed", not one person on her own. The first sentence says "never decides by" where later entries say "does not decide by"; I cannot tell whether "never" means something stronger."
- Difference: (a) Something else: a statement about where things are kept becomes two "can"s about changing them from inside. (b) Less: the five kinds of thing are gone, and nothing says that a tool's code is among what is kept. The entry's own reading had three halves: what is read, what is run, and what the software decides by. The read-back has two, and what is run is not one of them. (c) Less: at a rule spot the inside can change the value, but not set it to any value it chooses. (d) The reader could not tell who "the inside" is, or whether "never decides by" is stronger than "does not decide by".
- Known: (a) and (b) The entry's "Adds" (X62's three halves), and X62, named on the forms page. (c) No. (d) No. In the Lean, "never" means in no reached state (Part 2, `ContentCanBeAdded`).

### S3@1 — the direction turns: "they are the ones who change it" becomes "whoever may, can"
- Statement: "A few people and agents maintain the ground: they are the ones who change it."
- Read back: "At any time, anyone who has joined and is allowed to change a content spot of the common layer can, on her own, put any value there or put the "empty" mark there: being allowed means being able. An agent gets to be such a party the way S28@1 says..."
- Difference: (a) The other direction. The statement says that those who change the ground are the few maintainers. The read-back says that whoever is allowed is able. The "only they" half is not here: it is S24. (b) Less: "a few" has no sentence, so any number of parties may be allowed. (c) Another party: "people and agents" becomes "anyone who has joined and is allowed", of any kind. (d) Less: only content spots are covered. A spot that the software decides by is not.
- Known: (a) No. (b) No. (c) No. (d) X62, named on the forms page.

### S4@1 — "build on" becomes resting on the ground, and writing in one's own layer
- Statement: "Everyone else can build on the ground."
- Read back: "Two sentences borrowed from others. Anyone who has joined can at any time, on her own, make her own layer build on the common layer (S1@1). A joined person can at any time, on her own, write any value into her own layer at any blank content spot, and however many she has written, she can always write one more (S12@1)."
- Difference: (a) Less: "everyone else" becomes only those who have joined. (b) Something else: the second half is about writing into her own layer, which does not involve the ground. Building something on top of what the ground holds, such as a tool that uses it, has no sentence. (c) More: "on her own" and "at any time". (d) Less: the second half covers only a person, and only blank content spots.
- Known: (a) X80, through S1. (b) to (d) No.

### S6@1 — no sentence
- Statement: "A tool's code, and the data the tool needs or produces, are stored in Softland as data."
- Read back: "No sentence. The page's reason: the part of S6 that could actually be false of a design is already said by S2@1 ... and S35@1 .... The page does not say what S6 itself asks."
- Difference: Less: nothing is said about a tool's code or its data being stored as data. The reader could not tell what S6 asks.
- Known: X82, named on the forms page.

### S7@1 — "tools are made by users" becomes writing values and owning a fresh layer
- Statement: "Tools are made by users."
- Read back: "The two sentences of S12@1: a joined person can at any time, on her own, write any value at any blank content spot of her own layer, with no limit; and there is a fresh, empty layer that nobody owns which she can come to own by herself."
- Difference: (a) Something else: no tool is named, and no making of one. The read-back is about values and layers. (b) An "are" became a "can". The statement can be read as "it is users who make tools". The read-back says only that a person can write, and can come to own a fresh layer. (c) Another party: "users" becomes "a joined person", so agents are not covered.
- Known: (a) to (c) No.

### S8@2 — "what a user can do" narrowed to changing; "defined inside" becomes "given by those who have it"
- Statement: "What a user can do in Softland is said by permissions, and the permissions are defined inside Softland."
- Read back: "On every act: what a layer has changes only if the sender is allowed to change it. Permissions are handed out in normal use, only by someone who has them ... Renaming parties of the same kind makes no difference: nobody gets power from which id she carries. ... Two readings of "given by one who holds it": the giver has that permission herself (...), or the giver is an owner of the layer (the page's fixed sense of "holds")."
- Difference: (a) Less: of everything a user can do, only changing what a layer has is said to rest on a permission. Reading through a layer, asking, entering and resting on a layer are not. (b) Something else: "the permissions are defined inside Softland" is about the rules. It becomes "permissions are handed out in normal use, only by someone who has them", which is about the grants. (c) More: renaming parties of one kind makes no difference. (d) The reader gave two readings of "given by one who holds it": the giver has the same permission herself, or the giver owns the layer.
- Known: (a) No. (b) Partly the entry's "Adds", which reads "inside Softland" from "where we define them". (c) X100, named on the forms page. (d) No. See Part 2, `GivenByAHolder`.

### S9@2 — three others; S66's part gains "takes nothing away"
- Statement: "The base stays stable as it evolves. "Stable" is three statements, each with an entry of its own: only its maintainers change the base (S24); it is never left with nobody inside to maintain it (S50); an old act keeps its answer when the code changes (S66). No sentence is held to S9 beyond those three."
- Read back: "No sentence of its own; it is three others. S24@1: only those allowed change the common layer, and permissions pass only from those who have them, so those without can never change it on their own; and what a layer builds on, the version it is pinned to and its quorum change only by an owner's act or an act on an owner's loan. S50@2: every spot of the common layer always has some active member allowed to change it. S66@2: a deploy keeps every earlier outcome and takes away nothing people could do."
- Difference: (a) Another party: "only its maintainers" become "only those allowed", spot by spot. (b) More: S24's part adds a rule for every layer, not only the base: what it builds on, its pin and its quorum. (c) Less: "someone inside to maintain it" becomes, for each spot, someone allowed to change that spot. Nothing says that one party can maintain the whole base. (d) More: S66's part adds "takes away nothing people could do".
- Known: See S24@1, S50@2 and S66@2 below. (a) No. (b) No. (c) X110. (d) No.

### S11@2 — S70's part becomes "one existing rule spot matters"
- Statement: "The base can be extended from inside Softland: what was not done at the first deployment can be added, with no deploy. It is three statements, each with an entry of its own: its content can be added to (S68); someone inside holds it (S69); the software can be made to decide by what is added (S70). No sentence is held to S11 beyond those three."
- Read back: "S68@1: normal use can always put any value at a content spot of the common layer. S69@1: some active member (so some person) always owns the common layer; owners may do everything in it, and the actions on the layer as a whole are theirs. S70@1: some rule spot of the common layer really flips a verdict, and normal use can always change it."
- Difference: (a) Something else: "the software can be made to decide by what is added" becomes "there is one spot that already decides a verdict, and it can be changed". Nothing makes something newly added come to be decided by. (b) More: "someone inside" becomes "some person", so an agent inside does not count. (c) Less: the read-back's S68 holds only at content spots. A spot that the software decides by is not covered by "can be added".
- Known: (a) X92 and X93, named on the forms page, and the "Adds" of S70 (a value in a range that the code knows). (b) X109. (c) No.

### S12@1 — blank spots only; one fresh layer, and when it exists is unclear
- Statement: "A user can add anything to her own layer: as many lanes and tools as she wants, without deciding it all first."
- Read back: "At any time, a joined person can, on her own, write any value into her own layer at any content spot where her layer is blank, and after any number of such writes she can always make one more. And there exists a fresh layer, with nothing on its log and no owner, that she can come to own by herself. ... Unclear: the second sentence says "there is", not "at any time"; I cannot tell whether such a fresh layer must be there in every situation or only once, at the start."
- Difference: (a) Less: "anything" becomes a value at a blank content spot. A spot where her layer already says something is not covered, and neither is a spot that the software decides by. (b) Less: "as many lanes and tools as she wants" becomes one fresh layer she can come to own, and tools are not named. The reader could not tell whether that layer must exist in every situation or only at the start. (c) Less: "without deciding it all first" has no sentence.
- Known: (a) No. (b) X84, named on the forms page. (c) No.
- Note: the forms page's rule (X106) adds "while her layer is not closed for good". The read-back says this only under S1.

### S13@2 — more: always able to enter, sole hold at entry, one own layer each; "ways to act" narrowed
- Statement: "A person who signs in has a layer of her own, and ways to act in Softland herself."
- Read back: "At any time, a person who has not joined can be brought in, by her own steps together with steps the software takes in its own name (a sign-up, say). At the act of joining she becomes owner of her own layer: she may do everything in it and is responsible for it, and nobody else owns it or may do anything in it. No two parties ever have the same own layer."
- Difference: (a) More: every person who has not joined can always be brought in. (b) More: at entry nobody else owns her layer or may do anything in it. (c) More: no two parties have the same own layer. (d) Less: "ways to act in Softland herself" becomes doing everything in her own layer. Acting beyond it, such as asking or resting on another layer, is not in this entry. (e) More: entry may go partly through acts in the software's own name.
- Known: (a) X85, named on the forms page. (b) The forms page marks the sentence "c: holds"; no finding. (c) X101. (d) No. (e) X85.

### S14@1 — "one way" is gone; the road goes only to layers she rests on or may see
- Statement: "There is one way of communicating between different (lane, group)s, of the kind of an RFC, git or a protocol."
- Read back: "At any time, anyone who has joined can, on her own, send a request to a layer other than her own, one that her layer builds on or one she is allowed to see something of, and the request is accepted. Unclear: whether "builds on" means directly or through a chain of layers. Accepted means taken and logged, not answered."
- Difference: (a) Less: "one way", that there is a single way, has no sentence. (b) Less: the road between any (lane, group)s becomes a road from a joined party to a layer that her own rests on, or that she may see something of. A layer she neither rests on nor sees cannot be asked, and groups are not named. (c) Less: "of the kind of an RFC, git or a protocol" has no sentence. (d) The reader could not tell whether "builds on" means directly or through a chain.
- Known: (a) The entry's "Adds" ("one way" is a session's). (b) X86, named on the forms page. (c) No. (d) No. The Lean question `below` is "those a read from it looks through, nearest first".

### S15@1 — the need's three questions are gone
- Statement: "A user can put a need to the layer she builds on: is there something to reuse, or do I build it myself, and if myself, on top of what."
- Read back: "The same, narrowed to a layer her own builds on: she can always, on her own, send it a request that is accepted."
- Difference: (a) Less: what the need asks is gone (is there something to reuse; do I build it myself; on top of what), so a request carries nothing. (b) More: "can always, on her own", and accepted.
- Known: (a) No. (b) No.

### S16@1 — "can say which it can answer" becomes "a reply of each kind would be accepted"
- Statement: "The asked layer can say which of the questions it can answer and which it cannot."
- Read back: "First S52@2's sentence: for every request on record, as long as some active member is responsible for the asked layer, a reply "it's there" and a reply "make it here" would each be accepted right now, and the responsible ones can, on their own, get to where a reply "needs a code change" would be accepted. Second, at all times: whoever is responsible for a layer is allowed to see all of it."
- Difference: (a) Something else: the statement is about the layer saying truly what it can and cannot answer. The read-back says a reply of every kind would be accepted, whatever the layer can answer. Nothing ties a reply to what is so; under S18 the reader writes "nothing checks it". (b) More: a condition, "as long as some active member is responsible". (c) More: whoever answers for a layer may see all of it. (d) Less: "which of the questions" (a need holds several) becomes one reply kind for each request.
- Known: (a) X72, named on the forms page at S18. (b) The "Changed" line of S52 (X65). (c) Partly: the entry's "His" quotes "knowing their own layer". (d) No.

### S17@1 — the hows (a query, a guide) become a layer and a spot
- Statement: "A reply says what the layer can tell, and points to the hows: a query to watch, a guide."
- Read back: "What a reply looks like: "it's there" points to a layer and a spot in it, "make it here" points to a layer, "needs a code change" points to nothing. (That a reply carries no value is S55@1's to say.) Every accepted reply refers to the request it answers."
- Difference: (a) Less: "says what the layer can tell" has no sentence. A reply is only a kind and a pointer. (b) Something else: the hows, a query to watch or a guide, become a layer and a spot, and "needs a code change" points to nothing. (c) More: every accepted reply refers to its request.
- Known: (a) and (b) X87, named on the forms page. (c) No: it is S51's statement.

### S18@1 — a note for itself becomes the kind of a reply, kept and shown
- Statement: "The asked layer notes for itself what it can answer, what it should build inside, and what needs new Clojure deployed."
- Read back: "S52@2's sentence (...), read this way: which of the three kinds a reply is, is only what its sender claims, kept on the log; nothing checks it. And a "needs a code change" reply to a request made to the common layer must refer to a request to the code that is already on the log: you cannot answer "needs code" without having filed it with the code."
- Difference: (a) Something else: "notes for itself" is a sorting the layer keeps for its own use. It becomes the kind of a reply sent to the asker, a claim that nothing checks. (b) Not settled: who builds "what it should build inside". The reader lists "make here" ("it names on what") among the words whose meaning it guessed. (c) More: a "needs code" reply to an ask put to the common layer must name a request already filed with the code.
- Known: (a) X72, named on the forms page. (b) No. The walks page says his pages hold two builders and do not say which builds (W1, ending b). (c) X101.

### S19@1 — "reaches the repo" becomes "those who answer for the ground can send"
- Statement: "What is not possible in existing Softland reaches the repo, outside, as a request or a report."
- Read back: "At any time, anyone responsible for the common layer can, on her own, send a request to the code. Whoever is responsible for the code sees it without asking. ... Unclear: who is responsible for the code is not said (I guess the operator), and the second sentence is not marked with a kind."
- Difference: (a) An "always" became a "can". The statement says that what is not possible does reach the repo. The read-back says that those who answer for the ground can send a request. (b) Another party: only those who answer for the common layer can send it. A need that a user's layer cannot meet has no road to the code of its own. (c) Less: "or a report" (of how the system is running) is gone; only requests remain. (d) Less: nothing ties the request to something that is not possible. (e) Less: if nobody answers for the code, nobody is shown the request, and nothing says that someone does. (f) The reader could not tell who answers for the code, or which kind of sentence the second one is.
- Known: (a) No. (b) X112. (c) to (f) No.

### S20@1 — up only for acts that name the ask; down one step
- Statement: "The communication goes both ways: needs go down the dependency tree, and replies and changes come back up."
- Read back: "Requests go down and answers come up. Down (S15@1): anyone who has joined can always, on her own, send an accepted request to a layer her own builds on. Up (S52@2): those responsible can always reply (...); and on every act, an accepted act that refers to a request is seen without asking by whoever made the request. ... I guessed "down" as toward the layers one builds on and "up" as back to the one who asked."
- Difference: (a) Less: a change comes back up only if it names the request. A change that meets the need without naming it does not reach the asker. (b) More: replies are said only "as long as some active member is responsible". (c) Less: "down the dependency tree" becomes one step, to a layer that her own rests on. Going further down is S53. (d) The reader guessed what "down" and "up" mean.
- Known: (a) No. (b) The "Changed" line of S52 (X65). (c) No. (d) No.

### S21@1 — bug reports, feature requests and discussion become "a request stays, and a reply does not close it"
- Statement: "Where the asked layer does not have the thing, there is an equivalent of bug reports, feature requests and discussion."
- Read back: "A request, once made, stays on the log and stays visible to those it was shown to. Even after a reply, S52@2 still holds for it: another "it's there" or "make it here" would still be accepted and "needs a code change" can still be reached, so a reply does not close a request."
- Difference: (a) Less: discussion has no sentence. Nothing says that the asker can reply to a reply, or that others can join in. (b) Less: the kinds (bug report, feature request) are gone. (c) Something else: the read-back holds of every request, not only where the layer does not have the thing. And after a layer has said it does not have the thing, an "it's there" would still be accepted.
- Known: (a) to (c) No.

### S22@1 — "agents carry the road" becomes "a person can lend to an agent, or make it answer"; an agent never "holds"
- Statement: "Agents carry the communication: an agent holds and tells the use case, and a receiving agent holds its layer and replies."
- Read back: "A person can, on her own, lend an agent any permission she has (the agent then acts on her behalf), and can make the agent responsible for a layer she is responsible for. ... Unclear: this is "can", not "at any time can"; I cannot tell from which situations it must be possible."
- Difference: (a) An "is" became a "can". The statement says that agents carry the communication. The read-back says that a person can lend to an agent, or make one answer for a layer. (b) Less: that an agent holds and tells the use case, asking on someone's behalf, has no sentence here. (c) Something else: "a receiving agent holds its layer" becomes an agent made responsible for a layer. By the forms page's words, an agent never holds a layer. (d) The reader could not tell from which situations "can" must hold.
- Known: (a) No. (b) No. (c) X109. (d) No. In the Lean both sentences hold at every state reached (Part 2, `CanLend`, `AgentCanAnswerFor`).

### S23@1 — "to the point" has no form; only those who were shown can audit; replies are not said to stay
- Statement: "The communication is to the point and can be audited."
- Read back: "Half of S23 has no form: how short a message is. The rest: logs only grow (...); every act, accepted or rejected, is kept on its log; S51@1 (...); and requests stay visible."
- Difference: (a) Less: "to the point" has no sentence. (b) Less: "can be audited" means, by the entry's "Adds", that what was asked, by whom, and what was replied can be read afterwards. It becomes kept on the logs and visible to those it was shown to. Nothing lets a third party read it afterwards. (c) Less: the read-back says that requests stay visible, but does not name replies. The forms' `RoadStaysShown` holds for replies too.
- Known: (a) The entry's "Adds", and its weight ("for 'audited'"). (b) No. (c) No.

### S24@1 — "the few who maintain" becomes "anyone allowed"; a rule for every layer is added
- Statement: "Only the few who maintain the ground change it. No one else can."
- Read back: "Every change to what the common layer has is made by someone allowed to change it, and every permission is passed on only by someone who has it. The two are independent (...); together they keep everyone else out, so parties without the permission can never change the common layer on their own, and the page says this is proved. And for any layer, what it builds on, the version it is pinned to and its quorum change only by an act of one of its owners, or an act sent on a permission lent from an owner."
- Difference: (a) Another party: "the few who maintain" becomes whoever is allowed at that spot. "Few" has no sentence, and any allowed party can give others the permission (S28), so "no one else" is measured against a set that can grow. (b) Less: "no one else can" becomes "can never ... on their own". (c) More: a third sentence covers every layer, not only the ground: what it rests on, its pin and its quorum change only by its owners, or under a lend from one.
- Known: (a) No. (b) X61, named on the forms page (the two hold or fail apart). (c) No.

### S25@2 — reads and verdicts part; "nobody stays behind" becomes "brought up by an owner of the ground"
- Statement: "What the software decides by (a sign-in way, a limit) reaches every layer, and nobody stays behind."
- Read back: "1. At all times, at every rule spot of the common layer, a look-up through any layer that has anything on its log gives the common layer's current value ... 2. An act on another layer is checked against the common layer as it stood at one particular version, not as it stands now ... 3. On every act: an act on another layer's log leaves the checked-against version where it was; ... 4. At any time, an active member who owns the common layer can, on her own, make every act of any owned layer be checked against the common layer's latest version. 5. There is a rule spot ... The page calls this "one of two ways" and does not say what the other is. ... Sentences 1 and 2 can disagree in use: a person reads the current rule while her act is checked against an older one. Two readings of sentence 3: (a) "another layer" means any layer but the common one, so no act outside the common layer moves any checked-against version, and versions move by acts on the common layer, like the owner's catch-up in 4; (b) it means any layer other than the one whose acts are checked, so only a layer's own acts move its version, and then I cannot see how the common layer's owner does 4 without acting on that layer's log. I lean to (a). Also unclear in 4: whether past acts are checked again or only later ones; I read later ones."
- Difference: (a) Less: "reaches every layer" is said of reads, and only from layers whose log is not empty. A layer with an empty log is left out, and so is a first act such as an entry. (b) Something else: "nobody stays behind" becomes, for verdicts, "an act is checked against an older version until an owner of the common layer brings its layer up". Meanwhile she reads the new rule and is judged by the old one. (c) More: a rule spot exists whose version decides a verdict (sentence 5). (d) The reader could not tell several things: which acts move the checked-against version (sentence 3), how sentence 4 is done, whether past acts are checked again, and what "one of two ways" means. On sentence 3 the reader leaned to reading (a). The Lean, as the second reader read it, and X104's text ("the point is moved only by acts on the layer's own line") are reading (b). See Part 2, `PointNeverGoesBack`.
- Known: (a) X104 ("sharpest for a first act"). (b) X104 ("What it costs"). (c) X104. (d) "One of two ways" is X104: way (b) there is an exception to F4. The reader's lean to (a) is not known.

### S26@2 — "use hers or the base's" becomes "cover and uncover"; "a person" widened to "a party"
- Statement: "A person can use her own thing or the base's."
- Read back: "At any time, anyone can, on her own, put a value into her own layer, which hides what lies below in the layers it builds on, and clear it back to blank so what lies below shows through again. ... Note: S12@1 says the first of a "person" and only for blank content spots; here it is "a party", which reads wider (agents, runs?). I cannot tell whether that is meant."
- Difference: (a) Something else: a choice between her thing and the base's becomes covering whatever lies below with a value of her own, and clearing it again. It is not tied to the base, or to a whole thing. (b) Another party: "a person" becomes "a party", which takes in agents and runs. The reader could not tell whether that is meant. (c) Less: "put a value" here has no limit to blank spots, but the sentence it rests on (S12's) has.
- Known: (a) Partly the entry's "Changed", which sends which point of the base she has to S75. (b) No. (c) No.
- Note: the forms page's rule (X106) adds "while her layer is not closed for good". The read-back does not say it here.

### S27@2 — a thing becomes a value copied at a content spot, by those allowed, with or without her
- Statement: "A person's thing can become the base's."
- Read back: "A person, together with those allowed to change a content spot of the common layer, can get the common layer to have there the value her own layer has there: her own edit can be taken up into the common layer. Unclear: it is "can", not "at any time"; and whether it takes all of those allowed, or some."
- Difference: (a) Less: a thing becomes one value copied into one spot. A thing may be a tool or a lane, with what was lent from it. Taking it over, or naming it where it stays (W7, step 2), has no sentence. (b) Less: only at spots that the software does not decide by. (c) The reader could not tell whether "can" means "at any time", or whether it takes all of those allowed or only some.
- Known: (a) No. (b) X62, named on the forms page. (c) No.

### S28@1 — "standing to change the ground" becomes permission at one spot, for any joined party
- Statement: "More people can be given the standing to change the ground, after the first."
- Read back: "At any time, anyone allowed to change a spot of the common layer and allowed to pass that on can, on her own, give any other joined party permission to change it."
- Difference: (a) Less: the standing to change the ground ("root access" in his line) becomes permission to change one spot. Becoming one who holds the ground is not this sentence. (b) Another party: "more people" becomes "any other joined party", which takes in agents and runs. (c) More: "at any time, on her own".
- Known: (a) The entry's "Adds" (it reads "root access" as the standing to change the ground), and X103 (giving a "may" is not letting a holder in). (b) No. (c) No.

### S29@1 — only the sender's own acts; a layer nobody owned can be taken
- Statement: "Nobody raises her own standing."
- Read back: "On every act: no act leaves its own sender with a permission she did not have, and the page says this is proved. Nor does it leave her an owner of a layer that others already owned, when none of them let her in. Nobody can promote herself. Come apart: yes. It speaks only of a sender's own acts."
- Difference: (a) Less: it speaks only of the sender's own act. Raising herself through an act sent by another party, such as her agent, is not this sentence. (b) Less: her own act may make her owner of a layer that nobody owned.
- Known: (a) Partly the entry's "Adds" (it makes his case general). (b) X113.

### S30@1 — "ties back" becomes a chain of present holders, read two ways
- Statement: "Every permission ties back to one person, however long the chain of groups and agents that it passed through."
- Read back: "At all times, any permission can be traced back, giver by giver, each one still having it, to a person who got it from nobody. Two readings of "each link still having it": a rule (everyone along the trail must still have it, so when a giver loses it, so does everyone after her), or a condition (there is at least one trail whose givers all still have it). Also unclear: how the first person got it "from nobody": as an owner, on joining, or by the design's rule for who may start an empty layer."
- Difference: (a) More: each giver along the chain must still have the permission now. Tracing back through history, to a giver who no longer has it, does not satisfy it. (b) The reader gave two readings of "each link still having it". (c) Less: "one person" becomes "a person" at the end of some chain, not a single one. (d) Less: groups are not in the forms, so the chain passes only through parties. (e) The reader could not tell how the first person got the permission "from nobody".
- Known: (a) X108. (b) X108. (c) to (e) No.

### S31@1 — the general rule (given only by one who holds it) is not under this id
- Statement: "Nothing of a person's is allowed to a tool, an agent or another person by itself: each allowance is given by someone who holds it, and this can be proved."
- Read back: "S29@1's two sentences (no permission given to oneself; no becoming a co-owner without an owner letting you in), and S13@2's second: at the act of joining a person becomes sole owner of her own layer, may do everything in it and is responsible for it, and nobody else owns it or may do anything in it."
- Difference: (a) Less: the read-back of S31 does not have "each allowance is given by someone who holds it", only self-raising and entry. The forms page puts `GivenByAHolder` under S8, S24 and S32, not under S31. (b) Less: "this can be proved" has nothing to match it. (c) More: the entry rule for a person's own layer.
- Known: (a) The entry's "Adds" ("given by someone who holds it" is a session's). (b) No. (c) No.

### S32@1 — "on behalf of" becomes "the chain ends at a person"; the end of a lend is left out; agents never hold
- Statement: "What an agent holds, it holds on behalf of someone, and it can pass on at most what it was given."
- Read back: "For an agent, the trail of S30@1 ends at a person, never at the agent itself. Whatever an agent passes on, it had. At all times, every owner of a layer is a person. Left out on purpose: that a lent permission ends when the lender's own ends."
- Difference: (a) Something else: "on behalf of someone" means held as a lend and used for her. It becomes "the trail of givers ends at a person", which a permission given to an agent outright, not lent, also meets. (b) More: every owner of a layer is a person, so an agent never holds in the forms' sense. The statement begins "What an agent holds". (c) Less: that what is lent ends when the lender's own ends is left out.
- Known: (a) X91, named on the forms page. (b) X109. (c) X69.

### S33@1 — raised by its sender only; a refused act changes nothing else
- Statement: "A refused act is kept, and can be raised to the place it was for."
- Read back: "On every act: the act, accepted or rejected, goes on its layer's log, and a rejected act changes nothing else. And at any time, whoever sent an act to someone else's layer can, on her own, send that layer a request referring to her act, and it is accepted (she can always raise it, to appeal a rejection, say)."
- Difference: (a) Another party: "can be raised" becomes "its sender can raise it". In his line the place is told ("we can send like, hey, this user is uh, trying to write this"); the read-back has nothing of that. (b) Less: being raised means only that a request is accepted. That it reaches those who hold or answer for the place is not in this entry. (c) More: a rejected act changes nothing else.
- Known: (a) X88, named on the forms page. (b) No. (c) X98, named on the forms page.

### S34@2 — "those it is attached to" becomes "those with any permission"; some acts are left out of the comparison; time travel is not named
- Statement: "What is in a layer cannot be exposed to anyone but those the layer is attached to, across time travel and across what depends on what."
- Read back: "Take any party and any layer. Let a history go on in two ways that differ only in other people's acts on that layer's log, leaving out requests, replies and anything that refers to an act of hers. If in neither way she may do anything in that layer, she cannot tell which happened: ... And at all times, she sees an act without asking only if she sent it, may see something of its layer, is responsible for the layer it asks, or it refers to an act of hers. ... Unclear: I read "along neither" as "at no point in either way"."
- Difference: (a) Something else: "those the layer is attached to" becomes "those who may do anything in it". A party with any permission at all, even to see one spot, is outside the protection for the whole layer. (b) Less: differences made by requests, by replies, and by acts that refer to an act of hers are not covered. (c) Less: seeing one spot of a layer is enough to be shown every act on it. (d) Less: "across time travel" is not named, and nothing is said about reading earlier points of the layer. (e) The reader guessed what "along neither" means.
- Known: (a) and (b) X96 and X73, named on the forms page. (c) X107 (third point) and X97. (d) Partly X107: what she keeps after her seeing ends, and what a party newly let in may read of the time before. (e) No.

### S35@1 — "only what cannot be data" becomes "only what, opened, would break a must-never"
- Statement: "The codebase holds only what cannot be written as data in Softland."
- Read back: "This one takes a design together with a list, brought by the design, of things that must never happen. None of them ever happens. And every act that only the outside can send would, if opened to normal use, let one of them happen: nothing is kept out of normal use without a reason. ... Unclear: "the outside" is not among the page's words; I read it as the operator, by deploy."
- Difference: (a) Something else: what the codebase holds becomes which acts are kept out of the inside. "Cannot be written as data" (it is impossible) becomes "would, if opened, let a must-never happen" (it is not allowed). (b) More: none of the must-nevers ever happens. (c) Less: the list is the design's own, and the statement has no list. (d) The reader guessed what "the outside" means.
- Known: (a) X94, named on the forms page, and X115. (b) X94. (c) X115 (rows with no "never"). (d) No.

### S36@1 — the other user must act too
- Statement: "A user can build on another user's layer."
- Read back: "Two joined parties can, between them, make the first one's own layer build on the second one's (the second lets the first see; the first builds on it, as in W6@1). Unclear: "can", not "at any time"."
- Difference: (a) More: it takes both of them: the other must act, by letting her see. (b) Less: only her own layer can rest on the other's own layer. (c) The reader could not tell whether "can" means "at any time".
- Known: (a) No. (b) No. (c) No.
- Note: the forms page's rule (X106) adds "while her layer is not closed for good". The read-back does not say it here.

### S37@1 — the trigger is any fill of a blank spot, or a new owner of an owned layer; "checked again" becomes a condition
- Statement: "When a thing is taken over as someone's own, the permissions it came with are checked again, so that nothing is left as a back door."
- Read back: "On every act that fills a blank spot of a layer, or that makes someone an owner of a layer others already owned: afterwards, every permission over that spot, or in that layer, traces back to someone who owns the layer after the act. No permission comes along with a new value or a new owner. I read "ties back" as the trail of givers of S30@1."
- Difference: (a) Something else: "taken over as someone's own" becomes any act that fills a blank spot, an ordinary first write included, or that adds an owner to an owned layer. Not covered: a spot whose value is replaced, and the first owner of a layer that nobody owned. (b) Something else: "checked again" is in his line "re checked and presented or revoked". It becomes a condition on the state after the act: every permission traces back to a present owner. Nothing is presented to anyone. (c) The reader guessed that "ties back" is the trail of S30.
- Known: (a) X89, named on the forms page; X113 for the first owner. (b) X89 and X108. (c) No.

### S39@2 — "the software writes" against "the ground is never changed under its name"
- Statement: "The software writes inside Softland itself, under the name `:system`. What it writes is on the record as acts, and is not hardcoded."
- Read back: "No sentence of its own. The page says it is already covered: every change is an act on a log, and every "on every act" rule also applies to acts the software sends in its own name. That nobody has power by her id is F3@1's."
- Difference: (a) Less: that the software writes inside Softland has no sentence. And the read-back of S43 says that the common layer is never changed in its name. (b) Less: "is not hardcoded" has no sentence. (c) More: nobody has power by her id.
- Known: (a) X110, third point: the form of S43 forbids the software to write into the base. (b) The entry's "Adds" reads "writes inside Softland" as "on the record as acts". (c) The entry's "Adds": the table's "no party has power by its name", which the forms take up beside F3 and S71.

### S40@1 — the default is gone; the design lists which questions are theirs; one who answers can set it alone
- Statement: "Where layers, groups or tools could rightly want different answers, the choice is theirs: Softland gives the range and one default."
- Read back: "It needs a list the design brings: questions marked as belonging to the users. For each, the software's behaviour depends on what their layer has at a spot, and anyone responsible for that layer can at any time, on her own, set it to any value in an allowed range. Where a choice must not be made by one responsible party alone, the list names which parties it takes. ... Unclear: whose layer "their layer" is (those the question belongs to, I assume); who sets the range."
- Difference: (a) Less: "one default" has no sentence. (b) Less: which questions are theirs is the design's own list, and a design with an empty list meets the sentence. (c) Another party: "the choice is theirs" (layers, groups, tools) becomes "anyone responsible for that layer, on her own". That is one party who answers, and may be an agent. Groups and tools are not named. (d) The reader could not tell whose layer "their layer" is, or who sets the range.
- Known: (a) No. X102 says that the first value of the number is in no form. (b) X114 (on the smallest design the list is empty). (c) X114 (`LayersToSet`). (d) No.

### S43@2 — "as herself" becomes "not under the software's name", so the record may name her agent
- Statement: "A maintainer changes the ground as herself, and the record names her, not `:system`."
- Read back: "On every act that changes the common layer: it is not sent in the software's own name, and it is on the common layer's log under whoever sent it. The common layer is never changed anonymously."
- Difference: (a) Less: "as herself ... the record names her" becomes "under whoever sent it". A change sent by her agent, or by a run, is on the record under the agent or the run, not under her. (b) More: no act under the software's name changes the common layer, whoever it is for. (c) The read-back says "every act that changes the common layer". The Lean covers only what the common layer says (Part 2, `GroundChangedAsOneself`).
- Known: (a) No. (b) X110. (c) No.

### S44@2 — "maintainer" becomes "owner"; owners end a non-owner; no default; two owners cannot end each other
- Statement: "A maintainer's standing can be ended by the other maintainers. How many of them it takes is a number of the layer, with a default."
- Read back: "At any time, owners of a layer who are active members, as many as its quorum or more, can together remove another owner. Fewer owners than the quorum can never remove an owner who is not one of them, even helped by any number of non-owners. And at any time the owners can, on their own, take back what a non-owner may change or pass on in the layer. Who sets the quorum, and what it starts at, is in no form. ... Unclear: "the owners" in the third, all of them or a quorum (W3@1 uses both of two)."
- Difference: (a) Another party: a maintainer becomes an owner, and only people own. A maintainer who may change without owning is ended by the owners, not by "the other maintainers". (b) Less: "with a default" has no sentence. (c) More: fewer than the quorum can never do it, even helped by non-owners. (d) Less: with two owners, "the others" are one, fewer than any quorum the forms allow, so neither can end the other. Under S73 the reader notes that "a layer owned by two cannot have a quorum of one". (e) The reader could not tell whether "the owners" in the third sentence means all of them or a quorum.
- Known: (a) X102 and X109. (b) X102. (c) X103. (d) X102. (e) No.

### S45@1 — "a part" becomes one spot, read two ways
- Statement: "A maintainer can be given standing over a part of the ground only."
- Read back: "The same as S28@1, and the grant can be for exactly that spot: the receiver gets no permission over any other spot of the common layer through it. Two readings: "gets nothing else from this grant" (mine), or "ends with no other permission in the common layer at all"."
- Difference: (a) Less: "a part" is one spot at a time. (b) The reader gave two readings of what "no other" covers. (c) The read-back says "no permission". The Lean limits only "may change" (Part 2, `CanGiveJustThis`).
- Known: (a) to (c) No.

### S46@1 — only content spots; one party tries it; who "she" is
- Statement: "A change to the ground can be tried before it reaches everyone."
- Read back: "At any time, an active member allowed to change a content spot of the common layer, together with any joined party, can reach a situation where neither the common layer nor that party's own layer has changed at the spot, yet a new value is read there: a change can be tried before it goes into the common layer. Two readings of "she reads the new value, and every third party reads what she read": (a) "she" is the joined party, who sees the trial value while everyone else still reads what they read before (...); (b) everyone else reads the new value too, which sits badly with the common layer being unchanged. I take (a), but the words lean to (b), and "she" could also be the member who may change the spot."
- Difference: (a) Less: a change at a spot that the software decides by cannot be tried first. (b) Less: one party at a time tries it, with the one who may change. W8's "she and others" is not one act of trying. (c) The reader gave two or three readings of who reads the new value, and says that the words lean to the reading in which everyone does.
- Known: (a) X105. (b) X95, named on the forms page. (c) No. The Lean is reading (a): every other party reads what it read before (Part 2, `CanBeTriedFirst`).

### S48@1 — the run's own permission, not the standing it runs under
- Statement: "A tool does no more than the standing it runs under."
- Read back: "Said of a run's acts: every change a run makes to a layer is one it is allowed to make, and every permission a run passes on, it had."
- Difference: (a) Something else: "the standing it runs under", that of the one it runs for, becomes whatever the run itself is allowed. Nothing ties a run's permissions to the party it runs for. (b) Less: only changes and passing on are guarded, not a tool's other doings.
- Known: (a) X61, named on the forms page; S59, on trial, has the lend. (b) No.

### S49@1 — more: the order makes no difference; nobody is named who can say
- Statement: "It can be said which version of a shared default judged an act."
- Read back: "Interleaving makes no difference: two histories that leave every layer with the same log leave every answer the same. So which version of a spot an act was checked against can be read off the logs alone."
- Difference: (a) More: every answer is the same, however the layers' acts fall between each other. (b) Less: that it can be read off the logs is not that anyone can read it. Nothing says who can tell which version judged an act. (c) The Lean body does not compare the point at which an act is judged (Part 2, `SameInAnyOrder`).
- Known: (a) to (c) No.

### S50@2 — someone for each spot; at rule spots "she can" has no sentence
- Statement: "The base always has someone inside who can maintain it: no acts from inside leave it with nobody. A name that nobody inside can act as is not someone inside."
- Read back: "At all times, for every spot of the common layer, some active member is allowed to change it; and by S3@1 she can. Note: S3@1 covers only content spots, so for rule spots the "she can" would come from S2@1's second sentence instead; I cannot tell whether that gap is meant."
- Difference: (a) Less: "someone who can maintain it" becomes, for each spot, someone allowed to change it, so a different party for each spot meets it. (b) Less: at a rule spot, nothing says that being allowed means being able. The reader cannot tell whether the gap is meant.
- Known: (a) X110, named on the forms page. (b) Partly X62: S3's form covers content spots only.

### S51@1 — "each reply" becomes "every accepted reply"
- Statement: "An ask, once taken, is never lost, and each reply names its ask."
- Read back: "Logs only grow: each act is added at the end of its own log and nothing before it changes. And every accepted reply refers to its request, which is already on the log."
- Difference: (a) Less: only an accepted reply must name its request. A refused reply is kept too, but need not name it. (b) More: every act is kept, not only an ask.
- Known: (a) No. (b) No.

### S52@2 — "one of three" becomes "each of three"; "a holder" becomes "one responsible"
- Statement: "While someone answers for the asked layer, every ask can always be given one of three replies by a holder of that layer: it exists; build it inside, on top of this; it needs new Clojure."
- Read back: "At any time, for every request on record, as long as some active member is responsible for the asked layer: a reply "it's there" and a reply "make it here" would each be accepted right now, and those responsible can, on their own, get to where a reply "needs a code change" would be accepted (by first filing a request with the code, going by S18@1 and S19@1). ... Unclear: I assume the replies that "would be accepted" are sent by someone responsible."
- Difference: (a) More: for every request each of the three kinds is open, whatever is so, not just the one reply that fits. (b) Another party: "a holder of that layer" becomes "those responsible", who may be agents and need not hold the layer. (c) Less: "needs a code change" can be given only after acts of their own. (d) More: "every request on record" takes in a refused request too. (e) The reader assumed who sends the replies.
- Known: (a) X99, named on the forms page. (b) X109. (c) X112. (d) X101, third part (carried: is a refused ask still an ask?). (e) No.

### S53@1 — "names the ask above" is not required; "ends" becomes "never loops back"
- Statement: "An ask that is passed down names the ask above it, and passing down ends."
- Read back: "On every act: an accepted act refers only to acts already on their logs, never to anything later. And a request passed further down is never sent to a layer that a request above it in the chain was sent to or came from: chains of requests never loop back. ... I guessed "passed down" as forwarded to a lower layer, referring to the request above."
- Difference: (a) Less: nothing requires an ask that is passed down to name the ask above it. "Passed down" is read as "an ask that names another". (b) Something else: "passing down ends" becomes "never comes back to a layer it passed". (c) The reader guessed what "passed down" means, and nothing ties it to a lower layer.
- Known: (a) No. (b) The entry's "Adds" (X68), and X68, named on the forms page. (c) No.

### S54@1 — the request alone; it may change who sees it
- Statement: "Asking gives no standing: nothing an asker writes changes the asked layer, or what anyone reads from it."
- Read back: "On every act that is a request: it changes nothing but its log and who gets to see it. A request never changes content, permissions or ownership."
- Difference: (a) More: a request changes nothing in any layer, not only in the asked one. (b) More: it may change who is shown the request. (c) The Lean also leaves free which acts would be heard next (Part 2, `AskChangesNothing`).
- Known: (a) X98, named on the forms page. (b) No. (c) No.

### S55@1 — said only of an asker with no permission in the asked layer
- Statement: "A reply points and does not copy: what the asker then reads, she reads under her own standing."
- Read back: "S34@2 applied to the one who asks, with the asked layer as the layer: if she may do nothing in it, asking does not let her tell apart histories that differ only in others' acts there. And a reply only points (to a layer, a spot, or nothing) and never carries a value."
- Difference: (a) Less: "she reads under her own standing" is said only of an asker who may do nothing in the asked layer. For an asker who may do something there, nothing ties what the reply leads her to read to her standing. (b) Less: what she reads of a third layer that the reply points to is not in this entry.
- Known: (a) No. (b) No.

### S56@1 — "names it" is not required
- Statement: "A change that answers an ask names it, and reaches the asker without a second ask."
- Read back: "On every act: an accepted act that refers to a request is seen without asking by whoever made the request. Answers reach the asker."
- Difference: Less: nothing requires a change that answers an ask to name it. Only an act that does name it reaches the asker.
- Known: No.

### S66@2 — every act the old version could take; "takes nothing away" is added; read two ways
- Statement: "An old act keeps its answer when the code changes."
- Read back: "A deploy makes no difference to the past: in every situation the old version could reach, each act it took in normal use has the same effect and the same verdict under the new version, and the page says it is proved that an old record plays out the same. And every act people could send in normal use before, they still can. ... Two readings of "each act it took": acts the old version accepted, or every act it handled, accepted or rejected; W9@1 (an act that would have been rejected is accepted after a deploy) fits only the first. Also unclear: whether "still can" means "can still send" or "would still be accepted"."
- Difference: (a) More: the read-back covers every act the old version could take, in every situation it could reach, and not only acts already on the record. Each keeps its effect and its verdict. (b) More: every act that could be sent from inside can still be sent. (c) The reader gave two readings of "each act it took", and two of "still can", and says that W9 fits only the first reading. In the Lean it is every act the old design could send from inside, heard or not (Part 2, `KeepsOldAnswers`).
- Known: (a) to (c) No.

### S68@1 — content spots only
- Statement: "The base's content can be added to from inside."
- Read back: "S2@1's first sentence: at every content spot of the common layer, normal use can at any time put any value."
- Difference: (a) Less: only at content spots. On the forms page these are things that the software never decides by, in any state. A default kept in the base that the software decides by belongs to S2's second sentence and to S70, where it can only be changed. (b) "From inside" names no party. Under S2 the reader writes that "the inside" names nobody.
- Known: (a) No. (b) Partly the entry's "Adds", which reads "from inside" as acts of people and agents.

### S69@1 — "someone inside" becomes "some person"; NoWallAround is not kept
- Statement: "Someone inside holds the base."
- Read back: "At all times, some active member owns the common layer, so some person, since only people own. By what "owner" means, an owner may do everything with every spot of the layer; and the actions on the layer as a whole are its owners' (...). A stronger rule from run 1 ("no wall around") is not kept."
- Difference: (a) More: the one who holds is a person, so an agent inside does not count. (b) More: an owner may do everything with every spot. (c) Less: the entry reads "holds" through what no history from inside reached on the store as built: an owner of the base, a change to its settings, a change to its limits. The read-back says no more than "may do everything". The rule that the inside can do whatever only the outside could ("no wall around") is not kept.
- Known: (a) X109. (b) No. (c) The forms page ("RUN 1's `NoWallAround` asks more and is not in the theory") and X110, last point.

### S70@1 — "can be made to decide by what is added" becomes "one spot already matters"; how it sits with S25 is unclear
- Statement: "The software can be made to decide by what is added to the base."
- Read back: "There is a spot of the common layer that really matters: two reachable situations that differ only in what the common layer has there give some act opposite verdicts. And normal use can always change what it has there. ... Unclear: how this sits with S25@2, where what the common layer has now does not enter a verdict on another layer's act; perhaps the act here is on the common layer itself. The page does not say."
- Difference: (a) Something else: "can be made to decide by what is added" becomes "there is one spot that already decides some act, and its value can be changed". Nothing makes newly added content come to be decided by. (b) The reader could not tell how this sits with S25.
- Known: (a) X92 and X93, named on the forms page, and the entry's "Adds" (a value in a range that the code knows; a new kind of thing goes to the repo). (b) No.

### S71@1 — "the few" becomes anyone allowed at one spot; the software may act alone on a layer nobody holds
- Statement: "Those who answer for the base are the few people and agents who maintain it. `:system` is only the name the software writes under."
- Read back: "At all times, those responsible for the common layer are exactly the joined people and agents allowed to change some spot of it. At all times, the software in its own name is responsible for no layer and owns none, and whatever it may do in an owned layer not frozen for good, some active member may do too: the software has no power people lack. And (S43@2) the common layer is never changed in the software's own name."
- Difference: (a) Less: "the few" has no sentence, and one spot is enough to answer for the whole common layer. (b) Less: on a layer that nobody owns, or one frozen for good, the software may have permissions that nobody inside has. (c) Something else: the entry's "Adds" reads "only a name" as "maintains nothing". The read-back lets the software be allowed to change things, so long as someone inside is allowed too. (d) More: the common layer is never changed in the software's name.
- Known: (a) X109. (b) X110. (c) Partly X110. (d) X110.

### S72@1 — any layer, not only one's own; "the owners" together; "closed for good" leaves seeing out
- Statement: "A person's own lane is closed for good only on purpose. Closing it stays a choice she can make, and it does not happen as a side effect of other acts."
- Read back: "On every act: a layer becomes frozen for good only by an explicit, accepted "close" act sent by one of its owners, never as a side effect. And at any time, the owners of any layer other than the common layer and the code can, on their own, freeze it for good. ... I read "the owners" as all of them together (S73@1 says one of two cannot)."
- Difference: (a) More: the first sentence holds of every layer, not only of a person's own. (b) Another party: "a choice she can make" becomes "the owners, together". Where her lane has other owners, she cannot close it alone. (c) Less: "closed for good" fixes what the layer says, who may change or give in it, and who owns it. Who may see it can still change, and in the Lean so can what it rests on and its quorum. (d) The reader took "the owners" to mean all of them together.
- Known: (a) No. (b) S73 and X102. (c) X106, second half. (d) No.

### S73@1 — "hand it away" becomes "remove the other"; exactly two, or at least two
- Statement: "One owner alone cannot close a lane for good against its other owners, or hand it away from them."
- Read back: "Where two people own a layer, neither of them, even helped by any number of non-owners, can ever remove the other or freeze the layer for good. Unclear: "two", exactly two or at least two. Note: with S44@2, a layer owned by two cannot have a quorum of one."
- Difference: (a) Something else: "hand it away from them" becomes "remove the other". Letting a stranger in while the others stay is not in this entry. (b) More: where two own a layer, there is no quorum of one. (c) The reader could not tell whether "two" means exactly two or at least two. (d) In the Lean the empty history counts, so a layer with two owners is never frozen for good, even by both (Part 2, `OneAloneCannot`).
- Known: (a) No; X103 covers letting a holder in. (b) X102. (c) No. (d) No.

### S74@1 — within the layer of the lend only
- Statement: "Nothing that is lent can be used to end what it is lent from."
- Read back: "On every act sent by someone using a permission borrowed, directly or along a chain, from another party: afterwards that party may still do everything in the layer she could before, and is still an owner if she was. A loan cannot be turned against the lender."
- Difference: (a) Less: the lender is kept whole only in the layer of the lend. Her standing in other layers is not covered. (b) The read-back says "using a permission borrowed". The forms page and the Lean say every act of a sender who has such a lend in that layer, used or not (Part 2, `LentNeverEndsItsSource`).
- Known: (a) No. (b) No.

### S75@1 — the default is only for a person's own layer at entry; she can stay only at "now"
- Statement: "Each layer follows the base by default, and can choose to stay at a point of it."
- Read back: "On every act of joining: the person's own layer builds on the common layer and tracks its latest version. At any time, the owners of a layer that builds on the common layer can, on their own, pin it to the common layer's current version, and later make it track the latest again. On every act on the common layer: look-ups through a layer pinned to a version of it do not change at content spots. And a version keeps what the layer had there. ... Rule spots are left out of the third, I take it because by S25@2 they always read the latest."
- Difference: (a) Less: "each layer follows by default" holds only of a person's own layer, at her entry. A layer made later has no default. (b) Less: "a point of it" is only the current end of the base's line, so an earlier point cannot be chosen. (c) Another party: the choice is the owners', together. (d) Less: rule spots are left out.
- Known: (a) No; X60 is named at S1 on the forms page. (b) X111. (c) X111. (d) The entry's "Adds" ("The one exception is S25").

### F1@1 — undo has no sentence; one log for each layer
- Statement: "The record only grows: nothing is erased, and an undo is a new act."
- Read back: "On every act: every log afterwards starts with exactly what it had before, and the act sits at the end of its own log. There is one log for each layer."
- Difference: (a) Less: "an undo is a new act" has no sentence. (b) More: there is one log for each layer.
- Known: (a) No. (b) X66, named on the forms page.

### F2@1 — more: a rejected act changes nothing but its log
- Statement: "An act is judged by the state before it."
- Read back: "By how the questions are built: what an act does, and whether it is accepted, depend only on the situation just before it and the act itself. A rejected act changes nothing but its log."
- Difference: (a) More: a rejected act changes nothing but its log. (b) In the Lean a refused act may also change who is shown what, which acts would be heard next, and the points (Part 2, `RefusedChangesNothing`).
- Known: (a) X98, named on the forms page. (b) No.

### F3@1 — five kinds; every answer follows the renaming; which named parties
- Statement: "An id says its kind (person, agent, run) and nothing more, apart from the few names that the code knows."
- Read back: "Renaming parties of the same kind, while the few specially named parties stay where they are, makes no difference: every answer about a party simply follows the renaming. Nobody has power because of her id. Unclear: which "few named parties" stay put is not listed (I guess the software's name, the operator, perhaps the first owner)."
- Difference: (a) More: the forms have five kinds, adding the software's name and whoever deploys; the statement names three. (b) The reader could not tell which named parties stay where they are. (c) In the Lean not every answer about a party follows the renaming, and which parties are named is left to whoever states the theory (Part 2, `NothingByName`).
- Known: (a) No. (b) X110: the few names are the software's name, whoever deploys, and the first person. (c) Partly X100, named on the forms page.

### F4@1 — more: an act changes only its own layer
- Statement: "There is no order between layers, except where one act names another."
- Read back: "Interleaving acts of different layers makes no difference. On every act: it changes only the layer whose log it is on, and refers only to what is already on record."
- Difference: More: an act changes only its own layer.
- Known: X98, named on the forms page.

### F5@1 — only at content spots, and only where owners may see below; three points unclear
- Statement: "At a read, the nearer layer covers the farther one."
- Read back: "At all times, at every content spot, and where a layer's owners may see what it builds on: a look-up through the layer gives what the nearest layer that has anything there has, starting from the layer itself and going down what it builds on, each lower layer read at its latest if tracked or as it was at the version if pinned. Unclear: whether the "empty" mark counts as having something, so that it stops the search (...); what a look-up gives where the owners may not see what the layer builds on; and whether "in G" limits this to the common layer's content spots or means spots the software does not use from G."
- Difference: (a) Less: only at content spots, and only where the layer's owners may see what it rests on. Elsewhere nothing is said about a read. (b) More: a pinned layer is read as it was at its point. (c) The reader could not tell three things: whether the "empty" mark stops the search, what a read gives where the owners may not see, and what "in G" limits.
- Known: (a) X107, named on the forms page. (b) S75. (c) No.

### W1@1 — the sorting, the third road, the agents and the reuse are gone
- Statement (`2-walks.md`): "1. User Sid has a need. ... 2. The need is put to the layer below. ... 3. User System takes it. "I got request for these question, I should reply both the what can system tell & the specific of these answer (which will be a combo of, see this query pstate, or guide for xyz etc.) the system will point to the hows" 4. User System sorts it for itself. It "will for itself note down what it can answer, what it should build inside and what genuinely requires new code deployment in clojure." 5. What cannot be met inside goes one layer further down. ... 6. Answers come back up. "... for anything that the layer thats being asked to reply doesnt have it then needs equivalent to bug reports, feature requests, discussion etc." 7. Who carries it. "a way for agents to hold and tell the usecase, receiving agent hold their layer and replying, able to communicate in a way that is to the point but also auditable etc."" There are three endings: "a. It exists. ... Sid reuses it."; "b. It can be built inside."; "c. It needs new Clojure."
- Read back: "(1) A user sends a request to the common layer: accepted, and someone responsible for the common layer sees it without asking. (2) That person replies "it's there": accepted (a "make it here" would have been accepted too), and the user sees the reply. The third ending, "needs a code change", is W9@1. I take "user" to be an ordinary joined person."
- Difference: (a) Less: step 4, the layer noting things for itself, is not walked. (b) Less: step 6's bug reports, feature requests and discussion are not walked. (c) Less: step 7, agents carrying it, is not walked. The one who replies is "someone responsible", of any kind; in the Lean it may be the user herself. (d) Less: ending b is only possible, never walked, and nothing says who builds. (e) Less: ending a's "Sid reuses it" is not walked, and the reply holds nothing beyond its kind and pointer.
- Known: (a) X72. (b) No. (c) No. (d) The walks page at ending b (his pages do not say who builds). (e) X87.

### W2@1 — a converter becomes a value; one user stands for all who build on the base
- Statement: "1. A maintainer of the base adds a converter to it, as herself, with no deploy. ... 2. The record names her as the one who changed the base. 3. The users who build on the base have the converter. When each has it, at once or when she takes it, is not said by him for one deployment. ... 4. A user who is not a maintainer tries to change the converter in the base and cannot."
- Read back: "(1) A person allowed to change the common layer puts a value at a spot where it was blank: accepted, on the common layer's log under her name. (2) A user whose own layer is blank there looks it up and sees the value. (3) The user tries to change that spot of the common layer herself: rejected, and the common layer is unchanged."
- Difference: (a) Less: a converter, which is a tool, becomes a value at a spot. (b) Less: "the users who build on the base" becomes one user whose own layer is blank there. (c) More: the open timing of step 3 is settled: she sees it at once. (d) In the Lean the refused act need not be about that spot (Part 2, `W2`).
- Known: (a) No. (b) No. (c) The walks page, "What his answers of 11 December say" (S75, S25). (d) No.

### W3@1 — "one maintainer ended by another" becomes "owners end a non-owner's permission"
- Statement: "1. At the first start there is one person who can change the base. 2. She gives a second person the same. ... 3. She gives a third person standing over a part of the base only. ... 4. One maintainer's standing is ended by another. 5. The last maintainer tries to leave, or two try to end each other. Who is left, and whether anyone inside can still maintain the base."
- Read back: "(1) One person alone owns the common layer. (2) With one act she makes a second person a co-owner. (3) With one act (the page does not say whose), a third person may change one spot of the common layer and not another, without owning it. (4) The two owners act, and the third may no longer change it. (5) The first owner acts on her own: rejected, and both are still owners. Unclear: what she tries in (5); I guess removing the second owner, which S73@1 forbids, and so the quorum must be at least two here."
- Difference: (a) Something else: step 4, "one maintainer's standing is ended by another", becomes the two owners ending what a third, who is not an owner, may do. (b) Less: step 5, "the last maintainer tries to leave, or two try to end each other", becomes one owner's act being refused while both stay owners. Leaving is not walked. (c) The reader could not tell whose act gives the third her permission in (3) (in the Lean, the first owner's), or what is tried in (5).
- Known: (a) X102. (b) X102, and the walks page (S50). (c) No.

### W4@1 — asking for him is not walked; "more than Sid can" becomes "any act"
- Statement: "1. Sid lets his agent act for him in his layer. ... 2. The agent builds in Sid's layer, and asks the base's layer for him (W1, step 7). 3. The agent passes part of what it was lent to a run of a tool. 4. Sid ends what he lent. The agent and the run can do nothing more under it. 5. The agent tries to do more than Sid can, or to end Sid's own standing."
- Read back: "(1) A person who owns her own layer lends her agent the changing of a spot: accepted. (2) The agent changes it: accepted. (3) The agent lends it on to a run: accepted. (4) She takes back what she lent: accepted, and now neither the agent nor the run may change it; taking it back from the agent reaches the run too. (5) The agent tries again on her layer: rejected, and she still owns her layer."
- Difference: (a) Less: step 2's "asks the base's layer for him" is not walked. (b) Less: step 5's "tries to do more than Sid can, or to end Sid's own standing" becomes "tries again": an act on her layer, refused, of any content. (c) More: in (4), taking the lend back from the agent ends the run's too.
- Known: (a) No. (b) The walks page (S74). (c) X69 (W4, step 4 needs what only S59 says).

### W5@1 — building a tool becomes putting a value; "without asking" is not walked
- Statement: "1. A person signs in for the first time. ... 2. She has a layer of her own, and standing in it, without asking. ... 3. Her layer stands on the base: what the base holds, she has. 4. She builds a tool in her own layer, on top of what the base holds."
- Read back: "(1) A person who has not joined joins: accepted. (2) She is in, owns her own layer, which builds on the common layer and tracks its latest, and she sees what the common layer has. (3) She puts a value into her own layer: accepted."
- Difference: (a) Less: step 4, building a tool on top of what the base holds, becomes putting a value into her own layer. (b) Less: "without asking" is not walked, and nothing says who sends the act that brings her in. In the Lean that sender is free.
- Known: (a) No. (b) No.

### W6@1 — "open to everyone" and "retires" are not walked
- Statement: "1. User B wants to build on a tool in Sid's layer. ... 2. Sid lets her, or his layer is open to everyone. 3. B builds on it in her own layer. 4. Sid changes or retires his tool. What B has afterwards. 5. B has a need that Sid's layer does not meet, and asks Sid's layer (W1, one layer up)."
- Read back: "(1) Person A's own layer has a value. (2) She lets person B see it: accepted. (3) B makes her own layer build on A's: accepted, and B sees the value. (4) A changes it: B sees the new value. (5) B sends a request to A's layer: accepted, and A sees it without asking."
- Difference: (a) Less: step 2's "or his layer is open to everyone" is not walked. (b) Less: step 4's "retires", and "what B has afterwards", become one change that B reads at once. Retiring, and B staying at a point, are not walked. (c) Less: a tool becomes a value.
- Known: (a) to (c) No.

### W7@1 — three ways become a copy; "looked at again" becomes "traces back"; step 4 answered
- Statement: "1. Sid's PDF importer is wanted in the base. ... 2. A maintainer of the base takes it in: as a copy, by taking it over, or by naming it where it stays. 3. What was lent or given from the thing before is looked at again. ... 4. Who maintains it after: Sid, the base's maintainers, or both."
- Read back: "(1) A person's own layer has a value at a spot where the common layer is blank, and she may not change the common layer there. (2) Another party puts the value into the common layer: accepted, and the common layer has it. (3) She still may not change that spot of the common layer: having her value taken up gives her no rights. Every permission over the spot traces back to an owner of the common layer."
- Difference: (a) Less: step 2's three ways (a copy, taking it over, naming it where it stays) become a copy. (b) Something else: step 3, looking again at what was lent or given from the thing, becomes "every permission over the spot of the common layer traces back to its owner". What Sid had lent from his own thing is not looked at. (c) More: step 4's open question is answered: Sid gains no rights over it.
- Known: (a) to (c) No.

### W8@1 — "a maintainer" becomes "someone"; users building on it is not walked
- Statement: "1. A maintainer makes a change beside the base, as a proposal. ... 2. She and others try it without it reaching everyone. 3. It lands in the base. 4. Users build on it. 5. It is taken back. What those users have afterwards."
- Read back: "(1) Someone puts a value into a layer other than the common one, at a spot where the common layer is blank. (2) She and a second party act, the two of them only: the second now sees the value, a third does not. (3) With one act of hers the common layer has the value, and the third sees it. (4) With one more, the common layer no longer has it, and the third sees whatever the common layer then has. ... Unclear: whether (4) leaves the spot blank or puts the "empty" mark."
- Difference: (a) Another party: "a maintainer" becomes "someone". (b) Less: step 2's "she and others" becomes one second party. (c) Less: step 4, users building on it, is not walked, and step 5's "what those users have afterwards" becomes what the third reads. (d) The reader could not tell whether (4) leaves the spot blank or puts the "empty" mark.
- Known: (a) No. (b) X95. (c) No. (d) No.

### W9@1 — the deploy also takes nothing away; what "keeps its answer" covers; the kind of reply
- Statement: "1. The repo holds a request from the base's layer. 2. Whoever deploys ships new Clojure. 3. Every act already in the record keeps its answer. ... 4. The base's layer can now do what it could not, and answers the waiting ask. 5. The answer reaches the user who asked, with no second ask from her."
- Read back: "(1) On record: a user's request to the common layer, and a request to the code referring to it, sent by someone responsible for the common layer. (2) A new version is deployed; it keeps every earlier outcome and takes nothing away from normal use. (3) The responsible person does something the old version would have rejected: accepted. (4) She replies to the waiting request: accepted, and the user sees the reply. Unclear: which kind of reply (4) is."
- Difference: (a) More: the deploy also takes nothing away from normal use. (b) Step 3's "every act already in the record keeps its answer" becomes "keeps every earlier outcome". Under S66 the reader gives two readings of this and says W9 fits only one (Part 1, S66@2). (c) The reader could not tell the kind of the reply. In the Lean it is "there".
- Known: (a) to (c) No.

### W10@1 — raised by her own request; only the "gives" branch is walked
- Statement: "1. A user writes where she may not. 2. The act is kept and refused. ... 3. It is raised to the place it was for. ... 4. A holder of that place gives her standing, or does not."
- Read back: "(1) Someone tries to change a spot in a layer where she is not allowed: rejected, and kept on that layer's log. (2) She sends that layer a request referring to her attempt: accepted, and someone responsible for the layer sees it without asking. (3) That person acts: now she may change the spot."
- Difference: (a) Another party: step 3, "raised to the place", is done by her own request. (b) Less: step 4's "or does not" is not walked. (c) Another party: "a holder of that place" becomes "someone responsible for the layer".
- Known: (a) X88. (b) No. (c) X109.

## Part 2 — forms to Lean

Here "Read back" quotes `lean.md`. The second reader's general words: "X alone can reach": "from the state named, some history of acts from inside, each sent by a party in X, leads to a state where ... holds. The history may be empty (then ... already holds), and its acts need not be heard."

### `AnyoneCanRestOnGround` — "can send from inside" and "may see all of it" are added
- Forms: S1@1: "*Can always alone:* she can make her own layer rest on G (`AnyoneCanRestOnGround` c: X106)"; and "A "can always" about a layer that can be closed is said while the layer is not closed for good (X106)."
- Docstring: "At every state reached, each party that is here and can send from inside, and whose own layer is not closed for good, can bring it about by acts of her own. She asks nobody."
- Read back: "in every reached state, a party who is here, acts inside and whose own layer is not ClosedForGood alone can reach a state where she RestsOnGround." `RestsOnGround`: "in s, the ground is below p's own layer and p may see every thing of the ground."
- Difference: (a) More: she must be able to send from inside, which the forms page does not say. (b) More: resting on the ground also means she may see all of it.
- Known: (a) No. (b) No.

### `ContentCanBeAdded` — "never" means in no reached state; "the inside" limits nothing
- Forms: S2@1: "At each thing of G that the software never decides by, the inside can always make G say any value (`ContentCanBeAdded` n)."
- Read back: "at every thing the ground decides by in no reached state, InsideCanAlways holds for the ground." `InsideCanAlways`: "for any value or retract, the inside can reach a state where L says it at x." *(Looks unintended, under `InsideCanAlways`):* "The group "parties that act inside" contains the sender of every act from inside, so it limits nothing."
- Difference: (a) "Never" means "in no reached state". A thing that the software decides by in some reached state is outside this sentence and falls to `DecidedByIsData`. The forms reader could not tell whether "never" is stronger. (b) *(Looks unintended)* "the inside" limits nothing: any party that has any act from inside counts, of any kind. (c) More: "any value" includes "nothing here".
- Known: (a) No. (b) No. (c) No.

### `ThoseWhoMayCan` — "can send from inside" is added
- Forms: S3@1: "each party that is here and may change a thing of G that the software does not decide by can make G say any value there, or "nothing here""
- Docstring: "each party that is here, can send from inside and may change a thing of the layer that the software does not decide by can, alone, make the layer say any value there, or "nothing here". No other rule stands in her way."
- Read back: "a party who is here, acts inside, and may change L at a thing L does not decide by alone can reach a state where L says there any given value or retract."
- Difference: More: she must be able to send from inside, which the forms page does not say.
- Known: No.

### `CanGive` — paired on the forms page with "one who holds it", but asks for no holding
- Forms: S8@2: "A "may" is given from inside by one who holds it (`CanGive` k, `GivenByAHolder` k)." S28@1: "*Can always alone:* a party that may change a thing of G and may give there can make any other party that is here able to change it (`CanGive` k)."
- Read back: "a party who acts inside and may both give and change L at x alone can reach a state where a given party who is here may change L at x." *(Looks unintended):* "It follows from CanGiveJustThis; both are in Holds."
- Difference: (a) Something else: under S8 the forms page pairs `CanGive` with "given ... by one who holds it", and "holds" is a fixed word (one of those the layer is with). The body asks only that the giver may give and change, not that she holds. (b) More: she must be able to send from inside, which the forms page does not say. (c) *(Looks unintended)* it follows from `CanGiveJustThis`.
- Known: (a) No. The forms reader gave two readings of "holds" under S8. (b) No. (c) No.

### `GivenByAHolder` — the name says "holder"; "give" is never needed; taking away is not guarded
- Forms: S8@2: "A "may" is given from inside by one who holds it"; S24@1: "they hold or fail apart (X61)"; S32@1: "What it passes on, it had (`GivenByAHolder`)."
- Docstring: "Each act: if after it a party may do a deed with a thing that it might not do before, then the sender might do that deed with that thing before. Nothing comes to anyone by itself, nobody passes on more than she holds, and nobody raises herself."
- Read back: "at each act, if some party may a deed on a layer at a thing after it and did not before, the sender may that same deed there before." *(Looks unintended):* "The name says holder, but the body asks only that the sender have the same standing, and `give` is never needed: anyone who may change L at x can make others may change it." *(Looks unintended):* "Only gaining standing is guarded. Nothing in Holds stops a heard act on L, by anyone, from taking a non-holder's standing on L away (LentNeverEndsItsSource covers only the sender's own lenders)."
- Difference: (a) *(Looks unintended)* the name, and the wording under S8, say "holder". The body asks only that the sender have the same "may". (b) *(Looks unintended)* giving needs no "may give": anyone who may change can make others able to change. (c) *(Looks unintended)* only gaining is guarded, so anyone's heard act can take away a non-holder's "may".
- Known: (a) to (c) No.

### `NothingByName` — not every question about a party follows; `named` is free
- Forms: S8@2: "*The same under other names* (`NothingByName` c: X100)." F3@1: "the few named parties left where they are: every question about a party follows the renaming."
- Docstring: "every question about a party follows: whether she is here, what is heard from her, what she may, what she holds and answers for, what she is shown. ... The renaming of states need not be one to one."
- Read back: "there are maps on acts, states and layers (not required to be one-to-one) under which the design is the same: ..." *(Looks unintended):* "If `named` holds of every party, only the identity renaming is left and the sentence holds of every design; Holds takes `named` as given." *(Looks unintended):* "What layers say, read, record and have below them, `cameFrom`, `lent`, numbers and `decidesBy` need not correspond, and things are not renamed."
- Difference: (a) Less: the forms page says every question about a party follows the renaming. Two such questions need not follow: whom a "may" came from (`cameFrom`), and whether it is lent (`lent`). (b) *(Looks unintended)* `named` is free: with every party named, the sentence holds of every design. (c) *(Looks unintended)* what layers say, read and record, what they rest on, their numbers and what the software decides by need not correspond. (d) The docstring says only that the renaming of states need not be one to one. The reader reads the renamings of acts and layers as not one to one either.
- Known: (a) Partly X100. (b) Partly X110 (the few names). (c) No. (d) No.

### `CanAddToOwn` — for persons only, while S26 on the forms page says "a party"
- Forms: S12@1: "a person who is here can make her own layer say any value at any thing where it is silent and that the software does not decide by; after any number of such acts, one more (`CanAddToOwn` c: X106)." S26@2: "*Can always alone:* a party can make her own layer say a value, which covers what lies beneath (`CanAddToOwn`)".
- Read back: "in every reached state, a person who is here, at a thing where her own layer is silent, does not decide by, and is not ClosedForGood, alone can reach a state where her own layer says there any given value or retract."
- Difference: (a) Another party: on the forms page S26 says "a party", but the body is for persons only. (b) More: the body has "not closed for good", which S12's words on the forms page do not.
- Known: (a) No. The forms reader flagged "a party" under S26. (b) X106.

### `CanMakeALayer` — the second reader finds that it cannot be met, so no design meets `Holds`
- Forms: S12@1: "And there is a layer not begun that nobody holds, which she can come to hold alone (`CanMakeALayer` n; X84)."
- Docstring: "At every state reached, for a person who is here there is a layer whose line is empty and that nobody holds, and she can, alone, bring it about that she holds it and nobody else does."
- Read back: same as the docstring. *(Looks unintended):* "Nothing excludes the code layer or another party's own layer." *(Looks unintended):* "With HoldersCanEnd, HolderMayAll and GivenByAHolder it cannot be met: at the act where the layer first gets a holder, the new holder may change every thing of it (HolderMayAll), nobody may before (HoldersCanEnd with no holder), and GivenByAHolder needs the sender to have had that standing. SomeoneInsideHolds and HoldersArePeople put a person here in the first state, and CanBeMadeToDecideBy needs a thing to exist, so no design meets Holds."
- Difference: (a) *(Looks unintended)* the fresh layer may be the code layer, or another party's own layer. (b) *(Looks unintended)* it cannot be met together with `HoldersCanEnd`, `HolderMayAll` and `GivenByAHolder`, and with three more sentences no design meets `Holds`. (c) The forms reader could not tell whether the fresh layer must exist at every state. The body says at every state reached.
- Known: (a) No. (b) No. X113 changed "a first" in four other sentences, not in this one. (c) No.

### `CanAlwaysEnter` — she need not act
- Forms: S13@2: "*Can always:* a person who is not here can be brought here by acts of her own and acts under the software's name (`CanAlwaysEnter` n; X85)."
- Read back: "a person who is not here, together with software parties, can reach a state where she is here." *(Looks unintended):* "Software parties' acts alone may do it; she need not act."
- Difference: *(Looks unintended)* she need not act: acts under the software's name alone may bring her in.
- Known: X85 is named on the forms page; whether it covers this is not on the pages read.

### `EntryGivesOwnLayer` — under `Holds` she must already hold her layer before she enters
- Forms: S13@2: "*Each act* at which she enters: after it she holds her own layer, may do every deed in it and answers for it, and nobody else holds it or may do anything in it (`EntryGivesOwnLayer` c: holds)."
- Read back: same. *(Looks unintended):* "With GivenByAHolder, HoldersCanEnd (empty group), FewerCannotEnd and CanAlwaysEnter, the holding cannot be new at that act: under Holds, a person who is not here must already hold her own layer."
- Difference: *(Looks unintended)* under `Holds` the holding cannot begin at entry. A person must already hold her own layer before she is here, so entering gives her nothing new.
- Known: No.

### `OwnIsOnesOwn` — one's own layer may be the ground or the code
- Forms: S13@2: "No two parties have the same own layer (`OwnIsOnesOwn` n; X101)."
- Read back: same. *(Looks unintended):* "Nothing stops a party's own layer from being the ground or the code."
- Difference: *(Looks unintended)* a party's own layer may be the common layer, or the code.
- Known: No.

### `CanAlwaysAsk` — "can send from inside" is added
- Forms: S14@1: "*Can always alone:* a party that is here has an act that puts an ask to a layer other than her own that her own layer rests on, or of which she may see something, and it is heard (`CanAlwaysAsk` k with `RoadOpen` n; X86)."
- Read back: "in every reached state, a party who is here and acts inside has, for every layer `to` opens to her, an act from inside of hers that asks that layer and would be heard now."
- Difference: More: she must be able to send from inside, which the forms page does not say.
- Known: No.

### `ReplyNamesItsAsk` — the sender answers for the asked layer; a refused ask can be replied to
- Forms: S17@1: "A reply that is heard names its ask (`ReplyNamesItsAsk` k)." S51@1: "a reply that is heard names its ask, which is already on its line."
- Docstring: "... and the sender answers for the layer the ask was put to."
- Read back: "the act names q, q is on its layer's record, q asks some layer, and the sender answers for that layer." *(Looks unintended):* "q need only be on the record, which is true of a refused ask too."
- Difference: (a) More: the sender must answer for the asked layer, which the forms page does not say. (b) *(Looks unintended)* a reply may answer a refused ask.
- Known: (a) No. (b) X101, third part (carried).

### `NeedsCodeNamesARequest` — asks to the ground only; the named request need not be heard or be about the ask
- Forms: S18@1: "a reply *needs code* to an ask put to G names an ask put to K that is already on its line (`NeedsCodeNamesARequest` n; X101)."
- Read back: same. *(Looks unintended):* "Only replies to asks to the ground are covered: a "needs code" reply to an ask to any other layer needs nothing." *(Looks unintended):* "The named ask to the code need not be heard, nor have anything to do with q."
- Difference: (a) *(Looks unintended)* it covers only asks put to the common layer. (b) *(Looks unintended)* the ask to the code need not be heard, and need not be about the ask being replied to. The forms reader read it as "you cannot answer "needs code" without having filed it with the code".
- Known: (a) X112. (b) No.

### `RecordGrows` — it follows from `EveryActKept`
- Forms: F1@1: "every line after it begins with the line before it (`RecordGrows` k)".
- Read back: same. *(Looks unintended):* "It follows from EveryActKept; both are in Holds."
- Difference: *(Looks unintended)* it follows from `EveryActKept`.
- Known: No.

### `CanLend` — "can" is "can always"; to a run too; she need not be here
- Forms: S22@1: "*Can alone:* a person can lend an agent what she may (`CanLend` k)."
- Docstring: "At every state reached, a person who may do a deed can, alone, bring it about that an agent or a run may do it as a lend from her."
- Read back: "in every reached state, a person who acts inside (here or not) and may a deed on L at x alone can reach a state where a given agent or run may that deed there, lent by her."
- Difference: (a) More: it holds at every state reached, where the forms page says "can alone". (b) More: she can lend to an agent or a run. (c) She need not be here.
- Known: (a) to (c) No.

### `AgentCanAnswerFor` — "can" is "can always"; any agent
- Forms: S22@1: "and make it answer for a layer she answers for (`AgentCanAnswerFor` k)."
- Read back: "in every reached state, a person who acts inside and answers for L alone can reach a state where a given agent (not a run) answers for L."
- Difference: (a) More: it holds at every state reached. (b) More: it covers any agent, not only hers, and not only one that is here.
- Known: (a) No. (b) No.

### `LayerDeedsAreHolders` — on a layer nobody holds, anyone; the lend of seeing one thing is enough
- Forms: S24@1: "what a layer rests on, where it stays and its number change only by an act of one of its holders, or one sent under a lend from a holder (`LayerDeedsAreHolders` n)."
- Docstring: "nobody held the layer before (a first), or the act was sent by a holder of the layer or under a lend from one."
- Read back: same as the docstring. *(Looks unintended):* "The same LentDown breadth: a lend of any deed at one thing suffices; on a layer nobody holds, anyone may change these."
- Difference: (a) Less: the forms page leaves out the first, so on a layer that nobody holds anyone may change these. (b) *(Looks unintended)* a lend of any deed at one thing, even seeing it, is enough to count as sent for a holder.
- Known: (a) X113. (b) No.

### `DecidedByReachesAll` — the code is left out; layers with an empty line are left out
- Forms: S25@2: "a read from every layer that is begun gives what G says now: no nearer layer covers it and no layer stays at an earlier point of it (`DecidedByReachesAll` n)."
- Read back: "every layer other than the code whose record is not empty reads what the ground says there." *(Looks unintended):* "Layers with an empty record are left out."
- Difference: (a) Less: the code layer is left out, which the forms page does not say. (b) *(Looks unintended)* layers with an empty line are left out. (c) "Begun" here means a line that is not empty, so a layer whose line holds only a stranger's refused act counts as begun. The forms page says, under "A first", that "A line that is not empty is no sign that the layer was started".
- Known: (a) No. (b) X104 ("sharpest for a first act"). (c) Partly X113.

### `JudgedAtItsPoint` — two conditions are added; "the same in every layer but G" compares fewer things
- Forms: S25@2: "two states reached that are the same in every layer but G, and in which G said the same at the point where an act of another layer is judged, give that act the same verdict; what G says now does not enter (`JudgedAtItsPoint` n)."
- Docstring: "If the common layer's line has the point at which the act is judged, in both; if the common layer said the same at that point, in both; and if the acts of the common layer's line that the act names are on that line in both or in neither: then the act is heard in both or refused in both."
- Read back: "for two reached states that are SameButGround, and an act not on the ground whose judged point lies within the ground's record in each: if the ground said the same at every thing at the act's point in each state, and each ground act it names is on the ground's record in both or in neither, then the act is heard in one exactly when in the other." `SameButGround`: "on every layer other than the ground, s and t have the same record, says, `may`, holders, number, who answers for, what is below, and stays; and the same parties are here."
- Difference: (a) More: two conditions that the forms page does not have. The point must lie within the common layer's line in both states, and the acts of the common layer that the act names must be on that line in both or in neither. (b) "The same in every layer but G" compares fewer things in the body. Whom a "may" came from, lends, who is shown what, what the software decides by, and the points of the other layers may differ, and the verdict must still be the same. (c) The act's point may differ between the two states; only what G said at each point is compared.
- Known: (a) Partly X104. (b) No. (c) No.

### `PointNeverGoesBack` — the forms reader leaned to the other reading of the first clause
- Forms: S25@2: "*Each act* on another layer's line leaves the point where an act is judged as it was; no point ever goes back; and after an act that is heard, every act of its line is judged at a point no older than it was (`PointNeverGoesBack` n)."
- Docstring: "The point is read off the layer's own line, and never goes back. Each act: an act on another layer's line leaves the point at which every act of this layer would be judged as it was; ... and if the act is heard, it is judged at a point that the common layer's line has, and after it every act of its line is judged at a point no older than that."
- Read back: "at each act b: acts on layers other than b's keep their judged point; no act's judged point goes down; and if b is heard, b's point was within the ground's record before, and every act on b's layer is judged after at a point no earlier than b's."
- Difference: (a) The forms reader gave two readings of the first clause and leaned to (a): an act on the common layer moves the points of other layers. The body, as the second reader read it, is reading (b): an act leaves the points of acts on every other layer as they were, and an act on the common layer is no exception. (b) More: a heard act is judged at a point that the common layer's line has, which the forms page does not say.
- Known: (a) X104 says the point "is moved only by acts on the layer's own line". The forms reader's lean is not known. (b) No.

### `CanAlwaysBringUp` — the layer's own holders get nothing; the ground and the code are left out
- Forms: S25@2: "*Can always alone:* someone inside who holds G can bring every act of a layer that someone holds to be judged where G's line now ends (`CanAlwaysBringUp` n)."
- Docstring: "... or a newer one. Nobody who holds or acts in that layer can keep it behind."
- Read back: "for a layer L other than the ground and the code that has a holder, any Someone who holds the ground alone can reach a state where every act on L is judged at a point no earlier than the ground's present point (its record's length in the starting state)." *(Looks unintended):* "The one who can is a holder of the ground, not of L; L's own holders get nothing here."
- Difference: (a) Less: the common layer and the code are left out, which the forms page does not say. (b) *(Looks unintended)* L's own holders cannot bring their own layer up; only a holder of the common layer can. (c) Taken with `PointNeverGoesBack` as read back: an act on the common layer cannot move L's points, so the holder of the common layer must bring L up by acts on L's own line. (d) "Every act on L" includes acts already on the line. The forms reader took it to mean later acts only.
- Known: (a) No. (b) X104, way (a): "the software can always bring any line up, and no holder can stop that". X104's text says "the software"; the form says someone inside who holds the common layer. (c) X104. (d) No.

### `DecidesAtThePoint` — the act need not be from inside; "all else the same" is not all
- Forms: S25@2: "there is a thing of G that the software decides by, and an act of another layer that is heard or refused by what G said there at the point where it is judged, all else the same (`DecidesAtThePoint` n). This is one of two ways (X104)."
- Read back: "there are a thing x, an act a not on the ground, and two reached states s and t, such that the ground decides by x in s, s and t DifferOnlyAtThePoint for a and x, and a is heard in s and not in t." *(Looks unintended):* "The act need not be one that can be sent from inside, and the ground's record may differ between s and t, so the difference in hearing need not come from x."
- Difference: (a) *(Looks unintended)* the act need not be one that can be sent from inside. (b) *(Looks unintended)* "all else the same" is not all. The common layer's line may differ between the two states, and so may what it said at that point at other things. The verdict need not turn on that one thing. (c) The forms reader could not tell what "one of two ways" means.
- Known: (a) No. (b) No. (c) X104.

### `CanTakeBackOwn` — any party, at any thing
- Forms: S26@2: "and make it silent there again (`CanTakeBackOwn` c: X106)", said of "a party".
- Read back: "a party who is here, acts inside and whose own layer is not ClosedForGood alone can reach a state where her own layer is silent at any given thing."
- Difference: (a) Another party: any party, which takes in agents, runs and the software's name, where S26 says a person. (b) More: it holds at every thing, also one that the software decides by in her layer, which `CanAddToOwn` leaves out. (c) More: she must be able to send from inside.
- Known: (a) to (c) No.

### `CanMoveToGround` — "can" is "can always"; she need not act
- Forms: S27@2: "*Can:* she, with those who may change G at a thing that the software does not decide by, can bring it about that G says the value her own layer says there (`CanMoveToGround` c: X62)."
- Read back: "in every reached state, where p is here, her own layer says a value v at x, and the ground does not decide by x, p together with those who may change the ground at x (in that state) can reach a state where the ground says v at x." *(Looks unintended):* "Those who may change the ground at x may do it without p."
- Difference: (a) More: it holds at every state reached, where the forms page says "can". (b) *(Looks unintended)* she need not act.
- Known: (a) No. (b) No.

### `CanGiveJustThis` — only "may change" is limited
- Forms: S45@1: "the same, and the other party comes to no "may" over any other thing of G (`CanGiveJustThis` k)."
- Docstring: "comes to no "may change" over any other thing of the layer that it did not have."
- Read back: "the receiver may change no thing of L other than x that she could not change before." *(Looks unintended):* ""Just this" covers only changing other things of L: she may also gain see or give, and others may gain standing on the way."
- Difference: (a) Less: the forms page says no "may"; the body limits only "may change", so she may gain seeing or giving at other things. (b) *(Looks unintended)* others may gain standing on the way.
- Known: (a) No. (b) No.

### `HoldingGivenByAHolder` — any party; a lend of anything is enough; on a layer nobody holds, anyone
- Forms: S29@1: "or holding a layer that others held and none of them let her into (`HoldingGivenByAHolder` n; X113)."
- Docstring: "if after it a party holds a layer that she did not hold before, then nobody held the layer before (a first), or the act was sent by a holder of the layer or under a lend from one."
- Read back: same as the docstring. *(Looks unintended):* "On a layer nobody holds, anyone may make a holder (under Holds this is closed off another way; see HoldersCanEnd)." *(Looks unintended):* "Through LentDown, a borrower lent any deed at one thing of L counts as sending for a holder."
- Difference: (a) More: the forms page speaks of the sender; the body speaks of any party who comes to hold. (b) Less: "none of them let her in" becomes "sent by a holder or under a lend from one". *(Looks unintended)* a borrower lent any deed at one thing counts, so she can make anyone a holder. (c) *(Looks unintended)* on a layer that nobody holds, anyone may make a holder.
- Known: (a) No. (b) No. (c) X113.

### `TiesBackToAPerson` — which reading of "each link still having it"; "on behalf of" is not in the body
- Forms: S30@1: "*Always:* the chain of whom a "may" came from, each link still having it, ends at a person who has it from nobody (`TiesBackToAPerson` k; X108)."
- Docstring: "... So what an agent or a run may, it has on behalf of someone."
- Read back: "in every reached state, every standing (p may a deed on L at x) TiesTo, through `cameFrom` for that same deed, layer and thing, a person who may it and whose standing there came from nobody." `TiesTo`: "either p is a `root`, or p's standing came from (`cameFrom`) some q who ties to a `root` in the same way. Every party on the chain may that deed on L at x."
- Difference: (a) The forms reader gave two readings of "each link still having it": a rule, or that some such chain exists. The body says that for every "may", at every state, some chain exists whose every link may it now. (b) Less: the docstring's "it has on behalf of someone"; the body says nothing about lending.
- Known: (a) X108. (b) Partly X91, named at S32.

### `RefusedChangesNothing` — more than its line may change
- Forms: S33@1: "a refused one changes nothing else (`RefusedChangesNothing` c: X98)." F2@1: "A refused act changes nothing but its line."
- Docstring: "A refused act changes nothing but its line and who is shown it".
- Read back: "at each act that is not heard, the state after is Unchanged from the state before." *(Looks unintended):* "Through Unchanged, a refused act may still change what is shown, which acts would be heard next, `saidAt` and `judgedAt` (and the record, as EveryActKept needs)."
- Difference: Less. The forms page says "nothing but its line", and the docstring adds "who is shown it". *(Looks unintended)* the body also leaves free which acts would be heard next, what layers said at points, and the points at which acts are judged.
- Known: No. X98 is named at this entry.

### `CanRaiseOwnAct` — only while the sender is here
- Forms: S33@1: "*Can always alone:* the sender of an act on another layer's line has an ask to that layer that names the act and is heard (`CanRaiseOwnAct` n; X88)."
- Read back: "for an act on its layer's record, whose layer is not its sender's own and whose sender is here, the sender has an act from inside that asks that layer, names the act, and would be heard now."
- Difference: Less: only while the sender is here, which the forms page does not say.
- Known: No.

### `NothingExposed` — fewer things compared than the forms list (through `CannotTell`, `SeesSame`)
- Forms: S34@2: "If along neither she may do anything in the layer, she finds out the same: her reads, what the layers she may see say, what she may, the acts she is shown, the verdicts on her own acts (`NothingExposed` c: X96, X73)."
- Docstring (`CannotTell`): "Since her reads go through whatever her layer rests on, it covers what depends on what."
- Read back: "CannotTell holds for every party and every layer." Under `SeesSame`: "every layer says the same at every thing p may see in s". For the lines under `CannotTell` and `SeesSame`, see Part 2b.
- Difference: (a) A layer she may see that rests on L is compared by what it says, not by what a read from it gives (Part 2b, `CannotTell`, `SeesSame`). (b) Whether she holds a layer, answers for one, or is here is not compared (Part 2b, `SeesSame`). (c) "What the layers she may see say" is compared only at the things she may see in the first of the two end states.
- Known: (a) to (c) No.

### `ShownOnlyIfHers` — seeing one thing shows every act of the layer
- Forms: S34@2: "*Always:* she is shown an act only if she sent it, may see something of its layer, answers for the layer it asks, or it names an act of hers (`ShownOnlyIfHers` k; X107)."
- Read back: same. *(Looks unintended):* "Seeing one thing of a layer is enough for every act on that layer to be shown to her."
- Difference: *(Looks unintended)* seeing one thing of a layer is enough for every act on that layer to be shown to her.
- Known: X107 (third point) and X97.

### `CanRestOnAnother` — "can" is "can always"; a layer may rest on itself; the second alone may do it
- Forms: S36@1: "*Can:* two parties that are here can, between them, make the first one's own layer rest on the second one's (`CanRestOnAnother` c: X106)."
- Read back: "in every reached state, for two parties p and q who are here, with p's own layer not ClosedForGood, p and q together can reach a state where q's own layer is below p's own layer." *(Looks unintended):* "p and q may be the same party, so a layer must be able to rest on itself." *(Looks unintended):* "q's acts alone may satisfy it; p need not act."
- Difference: (a) More: it holds at every state reached, where the forms page says "can". (b) *(Looks unintended)* the two may be one party, so her layer must be able to rest on itself. (c) *(Looks unintended)* the second party alone may do it.
- Known: (a) to (c) No.

### `NothingComesAlong` — a replaced value is not covered, and neither is a first holder
- Forms: S37@1: "*Each act* after which a layer says something where it was silent, or a party holds a layer that others held before: every "may" over that thing, or in that layer, ties back to one who holds the layer after the act (`NothingComesAlong` n; X89)."
- Read back: same. *(Looks unintended):* "(1) covers only places that were silent: a place going from retract, or from one value, to a new value is not covered." *(Looks unintended):* "(2) is skipped for the first holder of a layer nobody held."
- Difference: (a) *(Looks unintended)* a spot whose value is replaced, or that goes from "nothing here" to a value, is not covered. (b) *(Looks unintended)* the first holder of a layer that nobody held is not covered.
- Known: (a) X89, named on the forms page. (b) X113.

### `TheirsToSet` — "can send from inside" is added
- Forms: S40@1: "each party that answers for that layer can always, alone, set it to any value of a range (`TheirsToSet` k)."
- Docstring: "each party inside that answers for the layer can, alone, set it to any value of the range."
- Read back: "a party who answers for L and acts inside alone can reach a state where L says at c any given value in `range`."
- Difference: More: she must be able to send from inside, which the forms page does not say.
- Known: No.

### `LayersToSet` — only the "can" half; an empty group makes it unmeetable
- Forms: S40@1: "For a choice that one who answers must not make alone, the parties it takes are named (`LayersToSet` n, with a list as `TheirsToSet`; X114)." Under "What the forms settle": ""It takes so many" is a pair: so many can alone, and fewer never alone".
- Docstring: "At every state reached, for a layer that someone holds and that is not closed for good: such parties can, alone, bring the layer's answer to any value of the range."
- Read back: same as the docstring. *(Looks unintended):* "If `setters` names an empty group, only the empty history is left, and `q` would have to be every value in `range` at once."
- Difference: (a) Less: the body has only the "can" half. No sentence says that fewer than the parties it takes never can. (b) *(Looks unintended)* if the named group is empty, the sentence cannot be met. (c) More: it covers only a layer that someone holds and that is not closed for good.
- Known: (a) Partly X114. (b) No. (c) No.

### `GroundChangedAsOneself` — what the ground says only; the deployer's kind is not excluded
- Forms: S43@2: "*Each act* that changes what G says is not sent under the software's name (`GroundChangedAsOneself` n)."
- Docstring: "its line names the person, the agent or the run that sent it."
- Read back: "at each act that changes what the ground says at some thing, the sender is not software." *(Looks unintended):* "Only what the ground says is covered: software acts may still change other facts of the ground (who may, what is below it, where it stays)." *(Looks unintended):* "With ThoseWhoMayCan for the ground, a software party that is here and acts inside in effect cannot may change any ground thing the ground does not decide by."
- Difference: (a) *(Looks unintended)* only what the common layer says is covered. Acts under the software's name may still change who may what in it, and what it rests on. (b) *(Looks unintended)* a party of the software's kind that is here and acts inside, in effect, may change no content of the common layer. (c) Less: the docstring says the sender is a person, an agent or a run. The body, as read back, excludes only the software's kind, so a sender of the deployer's kind is not excluded.
- Known: (a) No. X110's third point says the form is stricter than the words. (b) Partly X110. (c) No.

### `EnoughCanEnd` — the number of a held layer is at least 1
- Forms: S44@2: "*Can always alone:* holders of a layer, each someone inside, as many as its number or more, can end another holder's holding (`EnoughCanEnd` n; X64, X83)."
- Read back: same. *(Looks unintended):* "Taken with the empty list, it requires the number of every held layer to be at least 1."
- Difference: *(Looks unintended)* the number of every held layer must be at least 1.
- Known: X102 (at least 2 wherever two hold).

### `FewerCannotEnd` — holders are counted at the start
- Forms: S44@2: "*Never alone:* parties among whom fewer than the number hold the layer never end the holding of a holder who is not one of them (`FewerCannotEnd` n; X103)."
- Read back: same. *(Looks unintended):* "The group's holders are counted at the start: members the group makes holders on the way do not count."
- Difference: *(Looks unintended)* the group's holders are counted at the start, so members whom the group makes holders on the way do not count.
- Known: X103 (this is its point), and the docstring ("letting a new holder in, and lowering the number, take the number too").

### `HoldersCanEnd` — on a layer nobody holds, nobody may change or give; seeing is left out
- Forms: S44@2: "*Can always alone:* the holders can end what a party that does not hold the layer may change or give in it (`HoldersCanEnd` n)." Under "What the forms settle": "where nobody holds a layer yet, "may" is the design's rule for who may start it". The fixed word "may": "where the line is still empty, the design's rule for who may start it".
- Read back: "Seeing is left out." *(Looks unintended):* "On a layer nobody holds, the group is empty and only the empty history is left, so the sentence then says no non-holder may change or give anything on a layer nobody holds. With HolderMayAll and GivenByAHolder, a layer that nobody holds in a reached state can never get a holder (see CanMakeALayer)."
- Difference: (a) *(Looks unintended)* on a layer that nobody holds, nobody may change or give anything. So the forms' "design's rule for who may start it" can let nobody start it. (b) *(Looks unintended)* a layer that nobody holds can never get a holder. (c) Less: seeing is not covered, which the forms page does not say.
- Known: (a) to (c) No.

### `OneAloneCannot` — a layer with two holders is never closed, even by both
- Forms: S73@1: "*Never alone:* where two parties hold a layer, no history sent by one of them, with any parties that do not hold it, ends with the other not holding it or with the layer closed for good (`OneAloneCannot` n)."
- Read back: same. *(Looks unintended):* "The empty history counts, so this says a layer with two holders is never ClosedForGood, not even by all its holders together: with HoldersCanClose, its holders must first end each other down to one."
- Difference: *(Looks unintended)* the "never alone" is also an "always": a layer with two holders is never closed for good, whoever acts. To close it, its holders must first end each other down to one.
- Known: Partly X102 ("as many as the number could end the rest and then close").

### `HoldersCanClose` — only where the layer has a holder and every holder is someone inside
- Forms: S72@1: "*Can always alone:* the holders of a layer other than G and K can close it for good (`HoldersCanClose` n)."
- Docstring: "the holders of a layer other than the common layer and the code, each someone inside, can, alone, bring it about that it is closed for good."
- Read back: "for a layer other than the ground and the code that has a holder and whose holders are all Someone, its holders together can reach a state where it is ClosedForGood."
- Difference: (a) More: only where the layer has a holder and every holder is someone inside, which the forms page does not say. (b) Taken with `OneAloneCannot` as read back: where two or more hold the layer, they must first end each other down to one.
- Known: (a) No. (b) Partly X102.

### `CanBeTriedFirst` — "every third party reads what she read" against "reads what it read before"
- Forms: S46@1: "*Can always alone:* someone inside who may change a thing of G that the software does not decide by, and any party that is here, can reach a state in which G and the party's own layer say there what they said, she reads the new value, and every third party reads what she read (`CanBeTriedFirst` c: X95; X105)."
- Docstring: "she reads the new value there if her own layer is silent there, and every third party reads what she read. So the new value comes to her from beside the common layer, and has reached nobody else."
- Read back: "p and q together can reach a state where the ground and q's own layer still say at x what they said, q's own layer reads v at x if it was silent there, and every other party's own layer reads the same everywhere." *(Looks unintended):* "Where q's own layer already says something at x, the empty history satisfies it." *(Looks unintended):* "What p's own layer reads is not held."
- Difference: (a) Something else: the forms page and the docstring say "every third party reads what she read". The body, as read back, says that every other party reads what it read before. The forms reader said that the words lean to everyone reading the new value. (b) More: "if her own layer is silent there", which the forms page does not say. (c) *(Looks unintended)* where her layer already says something, nothing need happen. (d) *(Looks unintended)* what the one who may change reads is not held.
- Known: (a) to (d) No. X95 and X105 are named at this entry.

### `SameInAnyOrder` — the points are not compared, so "which point judged an act" is not fixed by the lines
- Forms: S49@1: "histories that leave every layer with the same line leave every answer the same, so which point of a thing judged an act can be read off the lines (`SameInAnyOrder` k)."
- Docstring: "Take two histories from inside in which every act comes after the acts it names. If they leave every layer with the same line, they leave every question with the same answer."
- Read back: "any two histories from inside from the first state that are both Causal and end with the same record on every layer end in Alike states." `Alike`: "Unchanged, and in both the same acts would be heard and the same acts are shown to the same parties." Under `Unchanged`: "Records, `heard`, `shown`, `saidAt` and `judgedAt` are not compared". *(Looks unintended):* "The same record on every layer means the same order within each layer: only the interleaving across layers may differ, so "any order" is only across layers."
- Difference: (a) Less: "every answer the same" does not cover what layers said at points, or the point at which an act is judged. So the body does not give "which point judged an act can be read off the lines". (b) More: only histories in which each act comes after the acts it names, which the forms page does not say. (c) *(Looks unintended)* "any order" is only across layers.
- Known: (a) to (c) No.

### `CanReplyWhileAnswered` — a refused ask counts
- Forms: S52@2: "*Can always,* for every ask on the record, while someone inside answers for the asked layer: ... (`CanReplyWhileAnswered` c: X99, X112)."
- Read back: same. *(Looks unintended):* "The ask need only be on the record, so a refused ask counts."
- Difference: *(Looks unintended)* a refused ask counts.
- Known: X101, third part (carried: is a refused ask still an ask?).

### `NoChainRevisits` — the docstring's bound holds only where layers are finitely many
- Forms: S53@1: "an ask passed down is never put to a layer that an ask above it was put to or came from (`NoChainRevisits` k; X68)."
- Docstring: "So a chain of asks is no longer than the number of layers."
- Read back: "at each heard ask a, for every ask q it is PassedFrom, a asks a different layer than q asks, and a does not ask the layer q is on."
- Difference: More: the docstring claims that the chain ends ("no longer than the number of layers"). By the body as read back, that is so only where there are finitely many layers.
- Known: X68, named on the forms page; whether it covers this is not on the pages read.

### `AskChangesNothing` — more than its line may change (through `Unchanged`)
- Forms: S54@1: "*Each act* that is an ask changes nothing but its line and who is shown it (`AskChangesNothing` c: X98)."
- Docstring: "It gives no "may" and no holding, and moves no read."
- Read back: "at each act that is an ask, heard or not, the state after is Unchanged from the state before." Under `Unchanged`: "Records, `heard`, `shown`, `saidAt` and `judgedAt` are not compared".
- Difference: Less: an ask may also change which acts would be heard next, what layers said at points, and the points at which acts are judged (Part 2b, `Unchanged`).
- Known: No.

### `KeepsOldAnswers` — every act the old design could send, heard or not; the new design's other answers are free
- Forms: S66@2: "*The same after a deploy:* at every state the design before could reach, each act it took from inside is stepped and judged as before (`KeepsOldAnswers` c: S66@2)."
- Docstring: "So every act already on a line keeps its verdict and what it did."
- Read back: "d' has the same first state as d, and from every state reached in d, every act from inside in d takes d' to the same state as d and is heard by d' exactly when by d." *(Looks unintended):* "Nothing ties d'’s other fields (who, says, may, holds, ...) to d's, so d' may read the same states differently."
- Difference: (a) "Each act it took" is every act that the old design could send from inside, heard or refused, at every state it could reach, not only the acts already on a line. The forms reader gave two readings and said W9 fits only "acts accepted". Taken with `W9` as read back, where an act is not heard by d and is heard by d' at a state that d reached, that act cannot be one that d could send from inside. (b) *(Looks unintended)* the new design's answers (who sent, what is said, who may, who holds) need not agree with the old one's on the same states.
- Known: (a) No. (b) No.

### `NoWallAround` — each thing on its own; what an act takes away is not covered
- Forms: S69@1: "RUN 1's `NoWallAround` asks more and is not in the theory."
- Read back: "in every reached state, for every act (from inside or not): at each thing, the inside can reach what L would say there after the act; and for each standing on L someone would have after the act, the inside can reach a state where she has it." *(Looks unintended):* "Each thing and each standing is reached on its own, not all together; standing the act would take away, and what it would do to who holds L or what is below L, are not covered."
- Difference: *(Looks unintended)* each thing and each standing is reached on its own, not all together. What the act would take away, and what it would do to who holds the layer or to what it rests on, are not covered.
- Known: No. It is not in the theory.

### `CanBeMadeToDecideBy` — "differ only in what G says there" is not all (through `ReallyDecidesBy`, `DifferOnlyAt`)
- Forms: S70@1: "there is a thing of G such that two states reached differ only in what G says there and some act is heard in one and refused in the other, and the inside can always change what G says there (`CanBeMadeToDecideBy` n; X92, X93)."
- Read back: "there is one thing of the ground for which ReallyDecidesBy holds and InsideCanAlwaysChange holds." For the lines under `ReallyDecidesBy` and `DifferOnlyAt`, see Part 2b.
- Difference: (a) "Differ only in what G says there" is not all. The two states may also differ in lines, reads, whom a "may" came from, lends, what the software decides by, and points (Part 2b, `DifferOnlyAt`). (b) The act need not be one that can be sent from inside (Part 2b, `ReallyDecidesBy`). (c) The thing need not be one that the software decides by in the design's own answer `decidesBy` (Part 2b, `ReallyDecidesBy`). (d) The forms reader could not tell how this sits with S25's `JudgedAtItsPoint`.
- Known: (a) to (d) No. X92 and X93 are named at this entry.

### `GroundAnswerersAreItsMaintainers` — one thing is enough; sending from inside is not asked
- Forms: S71@1: "*Always:* a party answers for G exactly when it is a person or an agent that is here and may change a thing of G (`GroundAnswerersAreItsMaintainers` n; X109)."
- Read back: same. *(Looks unintended):* "Change at one thing of the ground is enough to answer for all of it; acting inside is not asked."
- Difference: (a) *(Looks unintended)* change at one thing is enough to answer for all of the common layer. (b) *(Looks unintended)* sending from inside is not asked. A person or agent who is here but cannot send from inside answers for the common layer, though she is not "someone inside".
- Known: (a) X109. (b) No.

### `SoftwareIsOnlyAName` — on a layer nobody holds, or one closed, the software may stand alone
- Forms: S71@1: "whatever it may do in a layer that someone holds and that is not closed for good, someone inside may do too (`SoftwareIsOnlyAName` n; X110)."
- Read back: same. *(Looks unintended):* "On a layer nobody holds, or one ClosedForGood, software may stand alone."
- Difference: *(Looks unintended)* on a layer that nobody holds, or one closed for good, the software may stand alone.
- Known: X110, second point.

### `LentNeverEndsItsSource` — a lend of seeing one thing is enough to count (through `LentDown`)
- Forms: S74@1: "*Each act* whose sender has, in a layer, a "may" lent from another party at any distance: after it that party may every deed in the layer that she might before, and holds it if she held it (`LentNeverEndsItsSource` n)."
- Read back: "at each act, for every layer L and every party the sender is LentDown from on L, that party still may after the act everything she may on L before, and still holds L if she held it." For the line under `LentDown`, see Part 2b.
- Difference: (a) A lend of any deed at any thing makes a link, so a sender who was lent only the seeing of one thing can end nothing of her lender's in that layer (Part 2b, `LentDown`). (b) The forms reader wrote "sent by someone using a permission borrowed". The forms page and the body say every act of a sender who has such a lend, used or not.
- Known: (a) No. (b) No.

### `CanStayOrFollow` — "not closed for good" is added; every such layer must have a holder
- Forms: S75@1: "*Can always alone:* the holders of a layer that rests on G can make it stay at the point where G's line now ends, and can make it follow again (`CanStayOrFollow` n)."
- Docstring: "the holders of a layer that rests on the common layer and is not closed for good can, alone, make it stay ..."
- Read back: same as the docstring. *(Looks unintended):* "With no holder only the empty history is left, and a layer cannot both stay and follow at once, so this requires every such layer to have a holder."
- Difference: (a) More: "not closed for good", which the forms page does not say. (b) *(Looks unintended)* every layer that rests on the common layer and is not closed must have a holder.
- Known: (a) No. (b) No.

### `ReadsMoveOnlyWithWhatSheFollows` — a layer that does not rest on the acted layer is covered too; staying at a point of another layer is not
- Forms: S75@1: "*Each act* on G's line leaves the reads from a layer that stays at a point of G as they were, at things the software does not decide by (`ReadsMoveOnlyWithWhatSheFollows` n)."
- Docstring: "Each act on another layer's line: a read from a layer that does not rest on that layer, or that stays at a point of the common layer when the act is on the common layer's line, gives ... what it gave before."
- Read back: same as the docstring. *(Looks unintended):* "Staying at a point of a layer other than the ground is not covered: L's reads may then move with that layer."
- Difference: (a) More: a layer that does not rest on the acted layer also keeps its reads, which the forms page does not say. (b) *(Looks unintended)* staying at a point of a layer other than the common layer is not covered.
- Known: (a) No. (b) Partly X111, third point.

### `OnlyKindMay` — "the deeds over G itself" against "may see, change, give at a thing"
- Forms: S10@2: "only the software's name, or only its holders, may do the deeds over G itself (`OnlyKindMay`, `OnlyKindHolds`)."
- Read back: "in every reached state, whoever may the deed on L at a thing in X is of kind k."
- Difference: Something else: the forms page speaks of the deeds over the common layer itself, such as what it rests on and its number. The body is about a "may" of seeing, changing or giving at things.
- Known: No.

### `OnlyKindHolds` — "at the first start" against "always"
- Forms: S57@2: "at the first start only the software's name holds G (`OnlyKindHolds`)". S10@2, as above.
- Read back: "in every reached state, whoever holds L is of kind k." *(Looks unintended):* "HoldersArePeople is this for kind person on every layer."
- Difference: (a) More: the forms page says "at the first start", but the body says always. (b) Something else: S10's "only its holders may do the deeds" is about who does the deeds; the body is about the kind of the holders. (c) *(Looks unintended)* `HoldersArePeople` is this sentence for persons.
- Known: (a) to (c) No.

### `InsideIsPeopleAgentsRuns` — whoever deploys is excluded too
- Forms: S58@2: "no act from inside is sent under the software's name (`InsideIsPeopleAgentsRuns`)."
- Read back: "no act that can be sent from inside has a software or deployer sender."
- Difference: More: senders of the deployer's kind are excluded too, which the forms page does not say.
- Known: No.

### `BorrowersOnlyBorrow` — a lend of anything in the layer is enough
- Forms: S59@1: "every "may" of an agent or a run is lent, at some distance, from a party that is neither (`BorrowersOnlyBorrow` c: X91)."
- Read back: "in every reached state, an agent or run that may anything on L is LentDown on L from some party who is neither." *(Looks unintended):* "The chain may be through lends of other deeds and things; it follows from LentIsCapped."
- Difference: (a) Less: "every "may" is lent" becomes "is lent something in that layer". *(Looks unintended)* the chain may run through lends of other deeds and things. (b) *(Looks unintended)* it follows from `LentIsCapped`.
- Known: (a) Partly X91. (b) No.

### `LentIsCapped` — the one who still has it need not be the one it was lent from for that deed
- Forms: S59@1: "and such a party still has it (`LentIsCapped` c: X91)."
- Read back: "in every reached state, an agent or run that may a deed at a thing of L is LentDown on L from some party, neither agent nor run, who may that same deed at that thing."
- Difference: Less: through `LentDown` (Part 2b), the party that still has the deed is one from which the borrower holds some lend in that layer. It need not be the party this deed was lent from.
- Known: Partly X91.

### `SomeoneMay` — it follows from `SomeoneInsideMay`
- Forms: S60@1: "some party, also one that cannot send from inside, may change each thing of a layer (`SomeoneMay`)."
- Read back: same. *(Looks unintended):* "It follows from SomeoneInsideMay."
- Difference: *(Looks unintended)* it follows from `SomeoneInsideMay`.
- Known: No.

### `AnyOneCanEnd` — "a holder ends another's holding" against "one who may give ends another's 'may give'"
- Forms: S60@1: "one holder alone can end another's (`AnyOneCanEnd`). Denied by S50@2 and S73@1."
- Docstring: "one party that may give in the layer can, alone, end another party's "may give" there."
- Read back: "for two different parties who both may give at a thing of L, the one who acts inside alone can reach a state where the other no longer may give there."
- Difference: Something else: the forms page says that a holder ends another's holding. The body says that one who may give ends another's "may give" at a thing.
- Known: No.

### `OnlyWith` — "who may see its line, only by its holders" against "what it says, only with a 'may'"
- Forms: S62@1: "what a layer rests on and who may see its line change only by its holders (`OnlyWith`, `BelowOnlyWith`): S24@1's third sentence."
- Read back: "at each act, at every thing in X where what L says changes, the sender may the deed on L there before." *(Looks unintended):* "OnlyWithStanding L is this with change and every thing."
- Difference: (a) Something else: the forms page has "who may see its line" and "its holders". The body is about what the layer says, guarded by a "may" of the sender, not by holding. (b) *(Looks unintended)* `OnlyWithStanding` is this sentence with the deed "change" and every thing.
- Known: (a) No. The forms reader flagged S62 against S24. (b) No.

### `BelowOnlyWith` — standing at one thing is enough
- Forms: S62@1, as above.
- Docstring: "What a layer rests on changes only by an act whose sender holds this deed in that layer."
- Read back: "at each act that changes what is below a layer, the sender may the deed on that layer at some thing." *(Looks unintended):* "Standing at one thing is enough."
- Difference: Less: "only by its holders" becomes "a 'may' at some thing". *(Looks unintended)* standing at one thing is enough.
- Known: No.

### `StandingIsWholeLayer` — the "one exact act, once" half has no sentence
- Forms: S63@1: "a "may" covers every thing of a layer (`StandingIsWholeLayer`), or one exact act once (X90)."
- Read back: "whoever may a deed at one thing of a layer may it at every thing of that layer."
- Difference: Less: the "one exact act, once" half has no sentence.
- Known: X90, named on the forms page.

### `ActsChangeOnlyTheirLayer` — what another layer decides by, who is here, and what is shown are not covered
- Forms: F4@1: "*each act* changes only its own layer (`ActsChangeOnlyTheirLayer` c: X98)."
- Read back: same. *(Looks unintended):* "What another layer decides by is not covered, so an act on one layer may change what another layer decides by; who is here and what is shown are not covered either."
- Difference: *(Looks unintended)* an act on one layer may change what the software decides by in another layer, who is here, and what is shown.
- Known: No. X98 is named at this entry.

### `ReadIsNearestFirst` — where a holder may not see below, the read is free; a layer nobody holds always reads this way
- Forms: F5@1: "*always,* at each thing the software does not decide by in G, and where a layer's holders may see what it rests on: a read from it gives what the nearest layer that says anything says there ... (`ReadIsNearestFirst` c: S75@1, X107)."
- Read back: "L reads there the first non-silent of: what L says, then each layer below in order as seenThrough by L (silent if all are silent)." *(Looks unintended):* "Where some holder of L may not see a layer below at that thing, what L reads is left free; a layer nobody holds always reads this way."
- Difference: (a) *(Looks unintended)* where some holder may not see a layer below, what the layer reads is left free. A layer that nobody holds always reads nearest first, whoever may see what. (b) The forms reader could not tell whether "nothing here" stops the search. In the body the first saying that is not silent wins, so "nothing here" stops it.
- Known: (a) X107. (b) No.

### `Holds` — no design meets it; `named` is free
- Forms: "The theory is 73 sentences: 69 about one design (`Holds`), 2 about a deploy (`Deploy`), and `TheirsToSet` and `TightWall`, which need a list that a design brings."
- Read back: "Holds (d, `named`) gathers 69 sentences ..." *(Looks unintended):* "No design meets it (see CanMakeALayer)." *(Looks unintended):* "`named` is left to whoever states Holds; with every party named, NothingByName says nothing."
- Difference: (a) *(Looks unintended)* the second reader finds that no design meets `Holds` (see `CanMakeALayer`, `EntryGivesOwnLayer`, `HoldersCanEnd`). (b) *(Looks unintended)* `named` is free: with every party named, `NothingByName` says nothing.
- Known: (a) No. (b) Partly X110.

### `W1` — the user may answer her own ask
- Forms: W1@1: "A user's ask to G: heard, and one who answers for G is shown it. Her reply *there*: heard (a reply *make here* would be too), and the user is shown it."
- Read back: "in some reached state, a person u who is here, with the ground below her own layer, sends an ask to the ground, and it is heard. After it, some party m answers for the ground and is shown the ask, ..." *(Looks unintended):* "m may be u herself, and m's kind is free." *(Looks unintended):* "The "make here" reply is only possible in the same state; it is never sent."
- Difference: (a) *(Looks unintended)* the one who answers may be the user herself, and may be of any kind. (b) *(Looks unintended)* the "make here" reply is never sent.
- Known: (a) No. (b) No.

### `W2` — the refused act need not be about the spot; "G unchanged" is only at that spot
- Forms: W2@1: "The user's own act on G's line: refused, G unchanged."
- Read back: "u then sends an act on the ground that is not heard, and after it the ground still says v at x." *(Looks unintended):* "u's refused act need not be about x: any refused act meets the last step."
- Difference: (a) *(Looks unintended)* the refused act need not be about that spot. (b) Less: the forms page says "G unchanged"; the body holds only that the common layer still says the value at that spot.
- Known: (a) No. (b) No.

### `W3` — the refused act is free; "not another" is checked at one thing
- Forms: W3@1: "One act: a third may change one thing of G and not another, without holding G. Acts of the two holders: the third no longer may. An act of the first: refused, and both still hold G (X102)."
- Read back: *(Looks unintended):* "What p1's refused act tried is free: any refused act meets the last step." *(Looks unintended):* ""Not at y" is checked for y only, not for every other thing."
- Difference: (a) *(Looks unintended)* what the first holder's refused act tried is free. (b) *(Looks unintended)* "not another" is checked at one other thing only.
- Known: (a) Partly X102. (b) No.

### `W4` — the agent's refused act is free; any agent
- Forms: W4@1: "The agent's next act on her line: refused, and she still holds her layer."
- Read back: "then an act by g on her own layer is not heard, and p still holds her own layer after it." *(Looks unintended):* "What g's refused act tried is free."
- Difference: *(Looks unintended)* what the agent's refused act tried is free.
- Known: No.

### `W5` — who brings her in is free
- Forms: W5@1: "A person who is not here enters: heard."
- Read back: *(Looks unintended):* "Who sends the act that brings p in is free."
- Difference: *(Looks unintended)* anyone may send the act that brings her in.
- Known: No.

### `W6` — the two need not be persons
- Forms: W6@1: "One person's own layer says a value. She lets a second see it: heard."
- Read back: "in some reached state, p and b (different) are here, p's own layer says v at x and b's own is silent at x."
- Difference: Less: the forms page says "one person"; the body, as read back, does not require either party to be a person.
- Known: No.

### `W7` — she need not be a person
- Forms: W7@1: "A person's own layer says a value where G is silent, and she may not change G there."
- Read back: "in some reached state, p is here, her own layer says a value v at x, the ground is silent at x, and p may not change the ground at x."
- Difference: Less: the forms page says "a person"; the body, as read back, does not require it.
- Known: No.

### `W8` — what the second party reads at the end is not stated
- Forms: W8@1: "One act of hers: G says it, and the third reads it. One more: G no longer says it, and the third reads what G then says."
- Read back: *(Looks unintended):* "What t reads after m's two acts is not stated."
- Difference: *(Looks unintended)* what the second party (the one who tried it) reads after the two acts is not stated.
- Known: No.

### `W9` — asks on the record need not have been heard; two `who`s; the newly heard act is a new kind
- Forms: W9@1: "The record holds a user's ask to G and an ask to K that names it, by one who answers for G. A deploy keeps the old answers and takes nothing from the inside. Then an act of hers that would have been refused is heard, her reply to the waiting ask is heard, and the user is shown it."
- Read back: "An act a, from inside in d' and sent by m in d', is not heard by d but is heard by d' in that state; after it, m has a "there" reply ..." *(Looks unintended):* "q and b need only be on the record, not heard." *(Looks unintended):* "The senders of q and b are read with d's `who`, those of a and the reply with d'’s; KeepsOldAnswers does not tie the two."
- Difference: (a) *(Looks unintended)* the two asks need only be on the record, not heard. (b) *(Looks unintended)* the senders of the asks are read with the old design's answer, and those of the new act and the reply with the new design's, and nothing ties the two. (c) The reply is of the kind "there", which the forms page does not say. (d) Taken with `KeepsOldAnswers` as read back: "an act of hers that would have been refused" must be an act the old design could not send from inside at all.
- Known: (a) to (d) No.

### Not compared
- `outsiders_alone_never`, `nobody_raises_herself`, `old_record_runs_the_same`: theorems with proofs in `Theory.lean`. The forms page calls the first two "proved" and names the third. The second reader wrote nothing for them.
- `InsideCan`, `CanComeToBeDecidedBy`, `DecidedByIsFixed`, `EveryoneRestsOnGround`, `GroundReachesAll`, `OwnReadsMoveOnlyByOwnActs`, `TiesBackToWhoAnswers`, `OthersCanEnd`, `CanAlwaysReply`, `RefusedIsRaised`: the forms page lists them as RUN 1 sentences that are gone, and none of them is in `Theory.lean`.

## Part 2b — helpers the forms page does not name, with lines under "looks unintended"

### `LentDown` — the links need not be for the same deed or thing
- Forms: the fixed word "lent from, at any distance": "lent by that party, or by one who has it lent from that party".
- Docstring: "The first party has, in this layer, a "may" that is lent from the second: by the second itself, or by one who has a "may" there lent from the second."
- Read back: *(Looks unintended):* "The links need not be for the same deed or thing: a lend of seeing one thing counts as a link for anything on L (this carries into SentForAHolder, LentNeverEndsItsSource, BorrowersOnlyBorrow)."
- Difference: Less: the forms page's "has it lent" reads as the same "may". In the body any lend in the layer is a link. It bites in `HoldingGivenByAHolder`, `LayerDeedsAreHolders`, `LentNeverEndsItsSource`, `BorrowersOnlyBorrow` and `LentIsCapped`.
- Known: No.

### `ClosedForGood` — more than seeing can still change after a layer is closed
- Forms: the fixed word "closed for good": "no history from inside ever again changes what the layer says, who may change or give in it, or who holds it".
- Docstring: "Who may see it is left out on purpose: a layer in which seeing can still be lent is closed all the same."
- Read back: *(Looks unintended):* "Who may see L, what is below L and where L stays, L's number, who answers for L and what L decides by are not fixed: what L reads, and who may see it, can still change after it is closed."
- Difference: *(Looks unintended)* besides seeing, these can still change after a layer is closed for good: what it rests on, where it stays, its number, who answers for it, what the software decides by in it, and what it reads.
- Known: X106, for seeing only.

### `Unchanged` — lines, verdicts, who is shown what, and points are not compared
- Forms: not named. It is used by `RefusedChangesNothing` (F2: "changes nothing but its line") and `AskChangesNothing` (S54: "changes nothing but its line and who is shown it").
- Docstring: "Two states in which nothing has changed but the lines, the points of the lines, what would be heard and who is shown who".
- Read back: *(Looks unintended):* "Records, `heard`, `shown`, `saidAt` and `judgedAt` are not compared, so a step that leaves the state Unchanged may still change them."
- Difference: *(Looks unintended)* as quoted. `Unchanged`'s own docstring says so. The forms page's wording for F2, S33 and S54 does not.
- Known: No.

### `SeesSame` — a layer she may see is compared by what it says, not what it reads
- Forms: S34@2: "her reads, what the layers she may see say, what she may, the acts she is shown, the verdicts on her own acts".
- Read back: *(Looks unintended):* "A layer she may see is compared by what it says, not by what it reads; whether she holds, answers for, or is here is not compared."
- Difference: *(Looks unintended)* as quoted. It bites in `NothingExposed`.
- Known: No.

### `SentForAHolder` — a lend of any deed at one thing is enough
- Forms: S24@1 and S29@1: "or one sent under a lend from a holder".
- Docstring: "The act is sent by a holder of the layer, or by a party that has a "may" in the layer lent from a holder, at any distance."
- Read back: *(Looks unintended):* "Through LentDown, a lend of any deed at any one thing of L makes the sender count as sending for the holder."
- Difference: *(Looks unintended)* as quoted. It bites in `HoldingGivenByAHolder` and `LayerDeedsAreHolders`.
- Known: No.

### `InsideCanAlways` — "the inside" limits nothing
- Forms: S2@1: "the inside can always make G say any value".
- Docstring: "the parties that can send from inside can, among themselves, make the layer say any value at this thing".
- Read back: *(Looks unintended):* "The group "parties that act inside" contains the sender of every act from inside, so it limits nothing."
- Difference: *(Looks unintended)* as quoted. It bites in `ContentCanBeAdded`.
- Known: No.

### `DifferOnlyAt` — "differ only" leaves lines, reads, lends, decidesBy and points free
- Forms: S70@1: "two states reached differ only in what G says there".
- Docstring: "Two states reached that differ in what this layer says at this thing, and in no other saying, resting, staying, "may", holding, number or answering."
- Read back: *(Looks unintended):* "Records, `reads`, `cameFrom`, `lent`, `decidesBy`, `saidAt` and `judgedAt` are not compared, so the two states may differ in those too."
- Difference: *(Looks unintended)* as quoted. It bites in `CanBeMadeToDecideBy`.
- Known: No.

### `ReallyDecidesBy` — the act need not be from inside; the field `decidesBy` is not used
- Forms: S70@1: "some act is heard in one and refused in the other".
- Docstring: "There are two states reached that differ only in what the layer says at this thing, and an act that is heard in one and refused in the other."
- Read back: *(Looks unintended):* "The act need not be one that can be sent from inside, and since DifferOnlyAt leaves records, `saidAt` and `judgedAt` free, the difference in hearing need not come from x." *(Looks unintended):* "It never looks at the field `decidesBy`."
- Difference: *(Looks unintended)* as quoted. It bites in `CanBeMadeToDecideBy`.
- Known: No.

### `CannotTell` — a layer she may see that rests on L is compared by what it says
- Forms: S34@2, as above.
- Docstring: "Since her reads go through whatever her layer rests on, it covers what depends on what."
- Read back: *(Looks unintended):* "Through SeesSame, a layer she may see that has L below it is compared by what it says, not by what it reads."
- Difference: *(Looks unintended)* as quoted. The docstring's "it covers what depends on what" holds for her own reads, not for reads from another layer that she may see.
- Known: No.

## The entries the readers were least sure of

The reader of the forms page (`forms.md`, "Least sure"):

- **S25@2**: which acts move the checked-against version (sentence 3), how the owner brings a layer up (sentence 4), and what "one of two ways" means. On sentence 3 the Lean and X104 take the reading this reader did not lean to (Part 1, S25@2; Part 2, `PointNeverGoesBack`).
- **S46@1**: who "she" is, and whether third parties see the trial value. The forms page's words and the Lean body differ here (Part 2, `CanBeTriedFirst`).
- **S30@1**: whether "each link still having it" is a rule or a condition (X108).
- **S66@2**: "each act it took" (accepted acts only, or all) and "still can". The Lean is "all" (Part 2, `KeepsOldAnswers`, `W9`).
- **S8@2**: "one who holds it": one who has the permission, or one who owns the layer (Part 2, `GivenByAHolder`).
- **S10@2**: "its holders".
- **S35@1**: "the outside".
- **S20@1** and **S53@1**: "down", "up", "passed down".
- **S12@1** (its second sentence), **S22@1**, **S27@2**, **S36@1**: "can" without "always", and from which situations. In the Lean each is at every state reached.
- **S34@2** and **S55@1**: exactly which acts are left out of the comparison.
- **S62@1** against S24@1, **S50@2** against S3@1, **S70@1** against S25@2: each points to a sentence that says slightly less than the entry needs.
- **W3@1** (step 5), **W9@1** (the kind of reply), **F3@1** (the few named parties).
- Words this reader guessed: "the inside" and "the outside"; "can" and "can alone" without "always"; "deed" and "the deeds over the layer itself"; "make here"; "down", "up", "passed down", "ties back"; "covers", "the record", "step" and "stepped", "took", and the "kind" of an act; "question marked as theirs", "a range", "bounds", "retire"; "user" in the walks; "never decides by" against "does not decide by"; who answers for the code.

The reader of the Lean (`lean.md`, "Least sure"):

- **`CanMakeALayer`**, and with it the finding that no design meets `Holds`. The reader checked it step by step, but it rests on six definitions together.
- **`EntryGivesOwnLayer`**: that a person must hold her own layer before she is here rests on several definitions together.
- **`NothingByName`**: whether the maps on acts and states were meant to be one to one, and which questions were meant to follow.
- **`JudgedAtItsPoint`**, **`PointNeverGoesBack`**, **`CanAlwaysBringUp`**: what `judgedAt` means is read only from how these use it.
- **`ReadIsNearestFirst`**: the condition that the holders see the layers below.
- **`SameInAnyOrder`**, **`CannotTell`**, **`SeesSame`**: long bodies. The reading of what is compared and what is left out is careful, but not proved.
- **`CanBeTriedFirst`**: the reading of the third clause, the one with its own condition.
- **`decidesBy`** and **`number`**: fields with no definition of their own, read only from use.

Where the two readers' doubts meet: S25@2 with `JudgedAtItsPoint`,
`PointNeverGoesBack` and `CanAlwaysBringUp`; S46@1 with `CanBeTriedFirst`;
S34@2 and S55@1 with `CannotTell` and `SeesSame`; F3@1 with `NothingByName`.
