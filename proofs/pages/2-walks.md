# 2 Walks — examples gone through step by step

Drafted by RUN 1 on 10 December 2026. Sid accepted the ten walks as drafted
on 11 December (D3, ‹bd689ca6›: "yes to the rest", of packet A's line "the
paragraph of the machinery and the ten walks, as drafted"). Only his word
changes a walk ([WORK.md](../WORK.md)). "Walk" is a session's word for his
"example of process". A step in quotation marks is his, from his handwritten pages
(‹253a8749›, [transcribed](sids-notes-2026-12-10.md)) or from the line whose id
is given ([sources.md](sources.md), [sources-earlier.md](sources-earlier.md)).
Every other step is a session's.

W1 is his. W2 to W10 are proposed by sessions so that the machinery is walked
whole; each says which of his lines it leans on. A walk is used twice later:
statements are read off it, and it must be a history that a design can run.

## The layers the walks pass through

```
   N users like sid          each with a layer of their own
        |
   "User Sid"                one user's layer
        |   builds on
   "User System"             the base: the first layer inside Softland
        |   builds on
   "Outside Softland Repo"   the codebase: Clojure, deployed
```

His words: "there are 3 work-layers"; "on codebase, first softland layer: the
base and the next "sid" layer, N similar users" (‹6b504219›).

### W1 · v1 · agreed (D3)

**A need goes down, and its answer comes back: the import of a PDF.** His.

1. User Sid has a need. "I want to import pdf into the system is there code
   that I can reuse or do I have to build it myself, if myself what am I
   building on top of."
2. The need is put to the layer below. "All this should be answerable by
   system like which of these question are answerable by the system which are
   not. Having only this much will give clarity and signal to both sid and
   system."
3. User System takes it. "I got request for these question, I should reply
   both the what can system tell & the specific of these answer (which will be
   a combo of, see this query pstate, or guide for xyz etc.) the system will
   point to the hows"
4. User System sorts it for itself. It "will for itself note down what it can
   answer, what it should build inside and what genuinely requires new code
   deployment in clojure."
5. What cannot be met inside goes one layer further down. "Outside Softland
   Repo: Get requests or reports of how the system is running and requires
   more code to be deployed as clojure because something is not possible in
   existing softland."
6. Answers come back up. "the replies and changes and all that should flow
   back up as well. E.g for the replies like "watch this pstate" thats it but
   for anything that the layer thats being asked to reply doesnt have it then
   needs equivalent to bug reports, feature requests, discussion etc."
7. Who carries it. "a way for agents to hold and tell the usecase, receiving
   agent hold their layer and replying, able to communicate in a way that is
   to the point but also auditable etc."

The three endings, as a session reads steps 3 to 5:

- **a. It exists.** The reply points to it ("see this query pstate", "guide
  for xyz"). Sid reuses it.
- **b. It can be built inside.** His pages hold two builders and do not say
  which builds when: Sid, in his own layer ("do I have to build it myself, if
  myself what am I building on top of"), and User System, in the base ("what
  it should build inside").
- **c. It needs new Clojure.** User System passes a request or a report to
  the repo. A deploy changes what exists, and the change and the reply come
  back up to Sid.

### W2 · v1 · agreed (D3)

**A maintainer changes a shared thing.** A session's.

1. A maintainer of the base adds a converter to it, as herself, with no
   deploy. (Leans on: "A few people and agents maintain it", ‹b8efca83›.)
2. The record names her as the one who changed the base.
3. The users who build on the base have the converter. When each has it, at
   once or when she takes it, is not said by him for one deployment. (Leans
   on: "it would be a thing that will affect everyone in Softland world",
   ‹4123e23c›, 13 Oct; "other people can use either theirs or the system
   ones", ‹6d5e8c3c›, 9 Oct.)
4. A user who is not a maintainer tries to change the converter in the base
   and cannot. (Leans on: "And no one else would have access to it",
   ‹4123e23c›.)

### W3 · v1 · agreed (D3)

**Maintainers change.** A session's.

1. At the first start there is one person who can change the base.
2. She gives a second person the same. (Leans on: "later on I want to add
   multiple other users who have root access. How would that work?",
   ‹61d83548›, 18 Nov.)
3. She gives a third person standing over a part of the base only. (Leans on
   his line on granularity, ‹80b8d52d›, 24 Nov.)
4. One maintainer's standing is ended by another.
5. The last maintainer tries to leave, or two try to end each other. Who is
   left, and whether anyone inside can still maintain the base.

### W4 · v1 · agreed (D3)

**An agent acts for its person.** A session's.

1. Sid lets his agent act for him in his layer. (Leans on: "any token we all
   know is always "on behalf of"", ‹7a626d9d›, 26 Nov.)
2. The agent builds in Sid's layer, and asks the base's layer for him (W1,
   step 7).
3. The agent passes part of what it was lent to a run of a tool.
4. Sid ends what he lent. The agent and the run can do nothing more under it.
5. The agent tries to do more than Sid can, or to end Sid's own standing.

### W5 · v1 · agreed (D3)

**A new user arrives.** A session's.

1. A person signs in for the first time. (Leans on: "can I sign-in from google
   and have a layer and ways to interact with the system myself?", ‹2083e352›,
   9 Dec.)
2. She has a layer of her own, and standing in it, without asking. (Leans on:
   "the user already is logged in as a user so they automatically have their
   personal layer and permissions", ‹f3f530b8›, 7 Oct.)
3. Her layer stands on the base: what the base holds, she has.
4. She builds a tool in her own layer, on top of what the base holds. (Leans
   on: "i can add anythig to user i can create as many lanes tools etc as i
   want", ‹2abcfb34›, 9 Dec.)

### W6 · v1 · agreed (D3)

**One user builds on another.** A session's.

1. User B wants to build on a tool in Sid's layer. (Leans on: "a user can
   combine differents parts from different ones and then its their editor
   layer which can then be further taken by other users and built on top",
   ‹7d7c5649›, 21 Oct.)
2. Sid lets her, or his layer is open to everyone.
3. B builds on it in her own layer.
4. Sid changes or retires his tool. What B has afterwards.
5. B has a need that Sid's layer does not meet, and asks Sid's layer (W1, one
   layer up).

### W7 · v1 · agreed (D3)

**A person's thing becomes the base's.** A session's.

1. Sid's PDF importer is wanted in the base. (Leans on: "maybe it turns out
   like the other people's becomes the system one on some point", ‹6d5e8c3c›,
   9 Oct.)
2. A maintainer of the base takes it in: as a copy, by taking it over, or by
   naming it where it stays.
3. What was lent or given from the thing before is looked at again. (Leans on:
   "the prompte a lane as mine should have its permissions re checked and
   presented or revoked automatically so as not to have a backdoor entry once
   its mine", ‹23c5e100›, 2 Dec.)
4. Who maintains it after: Sid, the base's maintainers, or both.

### W8 · v1 · agreed (D3)

**A shared change is tried, lands, and is taken back.** A session's.

1. A maintainer makes a change beside the base, as a proposal. (Leans on:
   "it can make the lanes and its like a proposal from the agent to me",
   ‹23c5e100›.)
2. She and others try it without it reaching everyone.
3. It lands in the base.
4. Users build on it.
5. It is taken back. What those users have afterwards. (Leans on: "what does
   undo and redo mean … maybe all this could be uh, tool choice", ‹85a64cfb›,
   9 Oct.)

### W9 · v1 · agreed (D3)

**The codebase ships, and it comes back up.** A session's; it is ending c of
W1 seen from below.

1. The repo holds a request from the base's layer.
2. Whoever deploys ships new Clojure.
3. Every act already in the record keeps its answer. (Leans on: "The store has
   to come out the same when it is run again from its depots", the store's
   aim of 13 October, a session's text at his word.)
4. The base's layer can now do what it could not, and answers the waiting ask.
5. The answer reaches the user who asked, with no second ask from her.

### W10 · v1 · agreed (D3)

**A refused act is raised.** A session's.

1. A user writes where she may not.
2. The act is kept and refused. (Leans on: "why don't we store both? Like the
   data is useful.", ‹071290dc›, 12 Oct.)
3. It is raised to the place it was for. (Leans on: "That can be raised to the
   place that they were trying to write. And we can send like, hey, this user
   is uh, trying to write this. Does she have an access or not to your tool or
   your group?", ‹071290dc›.)
4. A holder of that place gives her standing, or does not.

## What his answers of 11 December say to the walks' open steps

The walks stand as drafted. Three of their steps ask something that D2 has
since answered; the answers are statements, in
[3-statements.md](3-statements.md), and the walks are run with them.

- **W2, step 3** ("at once or when she takes it"): each layer follows the
  base by default and can choose to stay at a point of it (S75); what the
  software decides by reaches every layer (S25).
- **W3, step 5** ("whether anyone inside can still maintain the base"):
  someone inside always can (S50).
- **W4, step 5** ("or to end Sid's own standing"): nothing that is lent can
  be used to end what it is lent from (S74).

## What no walk covers yet

- Two deployments that share a base and merge (‹7c1d0b32›, 17 Nov). The
  machinery in [1-machinery.md](1-machinery.md) is one deployment.
- Forgetting: something that must be made unreadable for good.
- A sign-in way that is itself kept in the base, and changed there.
