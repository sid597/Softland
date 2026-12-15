# N1 · Brief A's build, broken before brief H stands on it

Night of 16 December 2026, one session (fable, xhigh), no subagent. Brief:
`N1-review-act-door.md` beside this page. A session's review of
`path2/act-door` (`git diff e2aec3b8..945f0dda`, worktree
`/mnt/data/projects/Softland-path2-act-door`). Nothing on the branch was
changed: every fix here is proposed, not made. Each break says how it was
shown: **[run]**, a run printed it, with the script's name and its line;
**[read]**, read in the code and not run. Every run was on a scratch copy of
the tree at `945f0dda`; the scripts and what each printed are at the end.
Paths are from `/mnt/data/projects/Softland`; `R3` and `R4` are
`src/proposal/waist1-machine-2026-12-15/run-3` and `run-4`; "the core" is
`git show af839ec6:proofs/Machine/Core.lean`, and its line numbers are of
that file.

## What comes to Sid

Six questions. Each has a position, so a "yes" answers it. Each was held
against `design-pitfalls` (its last section) before it was written here.

1. **`:based-on`: your form of 6 October, or any value?** On 6 October you
   decided it is "a map from a fact id to a carried stamp" (entries 11 and
   12). What was put to you since is one line (L11, answer 7): "`:based-on`
   is kept without being checked". Brief A read that as "of any form", and
   the build takes a string, a number or 25 MiB of anything there, and keeps
   it for good (B2). Once act 1 is kept, edition 1 cannot be made narrower.
   **Position: your form of 6 October stands; "not checked" means that no
   gate holds it against the record.**
2. **Inside what a voice agrees to, an act names its own items by their
   place in the act, not by their id. Yes?** As built, an owner act that
   seats a new owner has a content digest that only one sender with one pick
   can ever match, so a voice is not for "that act, whoever sends it" (Q13),
   and one refusal of that act ends every voice given for it (B1). The core
   already names them by place. **Position: yes. It changes no byte of act 1;
   it has to be settled before the first voice is kept.**
3. **Giving to everyone: does your option b of 26 to 28 November still
   hold?** You separated inviting named people from publishing to everyone
   ("I go with option b as stated", item 26): a give to everyone needed
   `:everyone` inside `:give`. The build makes `:give` one yes or no, as law
   24 words it. The laws and the core say nothing of what a give to everyone
   takes, so brief H has no rule to build. As built, whoever may invite one
   person may open the part to the world, and what was seen cannot be taken
   back. **Position: option b holds, and the permission's form gets a place
   for it before act 1.**
4. **A number on the size of an act that a lane or the base can set.** Law 9
   lists "the numbers under the code's ceilings" among the base's policy.
   Today a lane holds six such numbers (256 facts, 64 KiB a value, …). The
   build dropped them, and edition 1 has no piece and no limit that can say
   a size: a limit counts items started and nothing else. So from act 1 every
   lane takes 1,024 facts, a value of 1 MiB and 18 MiB of values in one act,
   and nobody can set less.
   **Position: say now that edition 1 ships so and that the sizes come back
   as a piece of the policy in a later list of fields (adding a piece harms
   no kept act); or have them added before act 1. Either is safe for the
   bytes; the first leaves the gap open in between.**
5. **How long may the door work on one thing: about 100 ms, or seconds?**
   Within the ten ceilings the door spends 2.4 s on one thing that a frame
   can carry, 3.9 s on another, and 18.7 s on one made in the server's own
   process (B3, the table of the ceilings). The ceilings can be raised later
   and not lowered while edition 1 is read, so the numbers are a door that
   opens one way at act 1. **Position: about 100 ms, the bound the store's
   own page names for one event. Three numbers then change before act 1 (the
   bits of a number, a count of the parts of a thing, and bytes counted as
   the text will cost), measured by whoever makes the change and shown to
   you as three numbers.**
6. **F1, one more line: what do the base's first acts carry as their sign-in
   stamp?** Law 16 excepts the base's first owner from having signed in. The
   form makes `:signed-in` required on every record, with the id of a
   sign-in way, and the door appends nothing without one (b1, F5). No
   sign-in way exists before the base's policy holds one. It is the first
   stamp of the first kept act. **Position: it belongs to your answer on F1;
   until then the form should not be read as settled there.**

## The verdict

**Ready for H to build on after the named changes.** The nine fields, the
four kinds of place, the kinds an act starts and the four ids stand as
built: no run broke them. Law 54's digest stands but for B4 and B8. No
change named here alters a byte of what she sends in act 1, apart from what
his answers to questions 1, 3 and 6 may narrow. What H must not stand on as
it is:

- `digest/content-hex`, for a voice or for a cover of one exact act (B1);
- a refusal for "the sender is not who signed in" that is answered under
  the act's id (B5);
- the ten ceilings as the bound of what one thing costs (B3);
- `pacing/room?` as the door's flood control (B6).

**Named changes**, all in brief A's own files:

| | Change | Break |
|---|---|---|
| N1 | `act/content` writes an item of the act's own by its index | B1 |
| N2 | `:based-on` in the form of 6 October, and a ceiling on its bytes | B2 (question 1) |
| N3 | The ceilings count what a part costs; three numbers | B3 (question 5) |
| N4 | Both proofs hold literals: the base's id, one id of each kind, both digests of one fixed act, one signature; the text of a double is the store's own, or the JVMs are named | B4 |
| N5 | `declaration/stray-reason` tests the sign-in's party against `:who` first | B5 |
| N6 | The kinds that pacing lets through have a number and a size of their own | B6 |
| N7 | A key of small order is no key | B7 |
| N8 | The door appends no keyword that does not read back | B8 |

## Breaks, worst first

### B1. The content digest fits one sender and one pick, for every act that names an item of its own **[run: b1, C1]**

- **What happens.** An owner act that seats a new owner starts her ownership
  and a new owner state whose seats name that ownership "by its id" (law
  17). The id is a hash of the act's id and the index (R2), and the act's id
  is a hash of the sender, the lane and her pick. `act/content` keeps that
  id as it is (`act.clj:1011-1024`), so the content holds the sender and the
  pick after all.
- **The run.** One change, "seat Ben beside Asha": the content digest is
  `11b1a3ad…` from Asha with pick 2, `850188b2…` from Asha with pick 3 and
  `7f549ee5…` from Zed with pick 2. Zed can send Asha's content under her
  digest, but then its new seat names no item of his act.
- **Why the proof passes.** Sentence 13 is shown on an act with one row,
  which names nothing of its own (`door_proof.clj:164-177`). `content`'s own
  note, "the content of an act can be made before its sender, her pick or
  its lane is known", is false for these acts.
- **What it costs.** Law 53 and Q13: "A voice is used up by the one act it
  lets through, whoever sends that act". Here only one sender with one pick
  can send it. A refused act uses up its id (K023, forced by laws 2 and 54),
  so if that one act is refused once (sent a moment early, a voice taken
  back, the owner state moved), no act can ever match the digest again and
  every voice given for it counts for nothing. Section L leaves open "who
  may send an act that takes T once its voices are in": the form answers it
  by accident.
- **The judge.** The core names an act's own items by index inside a
  content (`Id.inAct`, `Start.inAct`, :1250-1262; `contentOf`, :1276).
  `R4/forms.md` claimed this as D1: it is confirmed.
- **Which acts.** Every owner act that starts an ownership; a lend from a
  permission the same act starts. A making act names its own ownership too,
  but needs no voice.
- **Proposed fix (N1).** In `act/content`, an id that is the id of item `i`
  of this act is written as that index. `content` reads `:who`, `:lane` and
  `:pick` only to know its own ids (1,024 hashes at most); they stay outside
  the digest, so a proposer makes it with any stand-in sender. The act as
  she sends it keeps the hash ids (R2 stands). The other road, a seat that
  names an own item by index in the act itself, changes the bytes of every
  making act: not proposed.

### B2. `:based-on` takes any value, against his ruling of 6 October, and is kept for good **[run: b4 lines 1-2; b1, P1] [read for the ruling]**

- **His ruling.** `src-store/README.md`, Decisions of 6 October, entry 11:
  "**`:based-on` is a map from a fact id to a carried stamp.** Sid decided."
  Entry 12: "**A carried stamp is an integer.** Sid decided." Section K of
  `LAWS.md` retires neither.
- **What he was shown since.** `proofs/PASS-3.md:234`, L11: "`:based-on` is
  kept without being checked", in a list he approved whole. Law 39: "The
  code does not check it, and a part's rule may read it." Brief A turns that
  into "No check of its form, its count or an id in it gets an act refused".
  That is a second thing: that no gate holds it against the record does not
  say that it has no form.
- **What the build takes.** A string, a vector, a number
  (`act.clj:522`, `:value`). The ceiling of 4,096 entries counts the top
  entries only (`ceilings.clj:120-126`): a `:based-on` of one entry that
  holds 6,280,000 doubles passes the door and the gate's check says `:ok`.
- **What it costs.** No limit counts it (a limit counts items started) and
  `:act-bytes` does not (it sums the facts). An act that only ends one id
  can carry it, and that act has room at every pace (B6). So `:based-on` is
  a place for 25 MiB of anything in each act, kept for good. A part's rule
  that reads it later (law 39) has to read any shape that edition 1 took.
- **Proposed fix (N2).** On his word (question 1): the form of 6 October,
  and a ceiling on its bytes.

### B3. The ceilings bound what is turned away, not what the door pays for what passes **[run: b2, b4, b6]**

- **The runs** are the table of the ceilings below. The door's whole step
  on one thing within every ceiling: 2,362 ms (383 whole numbers of 217,706
  bits, 25 MB, fits a frame), 3,859 ms (a set of 3,100,000 whole numbers,
  fits a frame), 3,234 ms (a set of 2,890 vectors that differ at their last
  part), 18,744 ms (8,300,000 decimals of a 1 and 64 zeros, which only the
  server's own process can hand it). Each was appended.
- **Sentence 19 itself fails on an input its proof does not try.** A
  frame's worth of one-digit numbers (14,900,000 of them, two characters
  each) is turned away in 317 ms; 9,900,000 empty vectors in 183 ms. The
  proof's bound is 100 ms, and it tries two things, both turned away at
  their first part (`door_proof.clj:324-344`).
- **`:thing-bytes` says more than it holds.** It counts "as the thing's one
  text has them or fewer" (`ceilings.clj:65-69`): a double counts 3 and
  writes up to 24 characters, a decimal of 65 digits counts 2. Under a
  ceiling named 25,165,824 bytes the door appends a thing whose one text is
  140,473,973 bytes and which the serialiser in Rama's jar writes as
  56,736,499 bytes (b6).
- **Why.** The ceilings bound the walk that checks them. After it the door
  takes the digest, which makes the text of every number (a number of
  65,536 digits takes the JVM about 6 ms) and sorts every set and map by
  the texts of its parts. Neither cost is bounded by a count of bytes.
- **Law.** Law 49: "The code holds ceilings on one act and one turn." K019:
  "the ceilings also bound what it costs to refuse an act". The store's own
  note gives the target: "the bound of one act is the bound of one event:
  about 100 ms of a gate's work" (`declaration.clj:59-67`). A gate that
  takes the digest again, as today's does, pays the door's figure a second
  time on a task's thread **[read, not run]**.
- **One way.** `declaration/check` holds every thing on every run to
  today's numbers (`declaration.clj:369`). A lower number later would refuse,
  on a second run, an act that was taken (laws 4 and 6). So the ceilings can
  be raised and never lowered while edition 1 is read, unless they are made
  numbers of the rules edition.
- **Proposed fix (N3).** On his word (question 5): the walk counts a part by
  what its text costs (a double as 24, a decimal by its digits before the
  zeros go); a ceiling on how many parts one thing holds; a far lower
  ceiling on the bits of a number, since the text of a number costs more
  than its length. Whoever makes it measures the three numbers.

### B4. No proof holds the bytes that are kept for good **[run: the proofs on a changed copy]**

- **The run.** In a second scratch copy, three lines changed: the id's
  first word `softland/id/` to `softland/ID/` (`ids.clj:97`), the hash
  `SHA-256` to `SHA-512/256` (`digest.clj:47`), and the text of a UUID
  `#uuid` to `#id` (`text.clj:117`). Every id, both digests and every
  signature are then other bytes. Both proofs still print all their
  sentences `PASSED`: 40 of 40 and 28 of 28. The base's id printed
  `6fd55c97-…` where the build's is `854baadd-…`.
- **Why.** The sentence "the ids of this edition, fixed for good" compares
  `ids/act-id` with `ids/id-of`, the function with itself
  (`act_proof.clj:169-173`). The digests are held only to each other and to
  a length of 32.
- **The text of a double is the JVM's** **[read]**. `text.clj:104` writes a
  double with `Double/toString`. JDK 19 changed what that prints for some
  doubles (its release note gives 2e23: `1.9999999999999998E23` before,
  `2.0E23` since). Not run: this machine has no JDK older than 21. A door
  and a gate on two JVMs, or a second run on another, would then take two
  digests of one act, and her signature signs that digest.
- **Proposed fix (N4).** Literals in both proofs: the base's id, one id of
  each kind, law 54's digest and the content digest of one fixed act that
  holds a value of each class, and one signature. The store writes a
  double's text itself, or its page names the JVMs.

### B5. A thing that names another's `:who` is refused under her id, so anyone signed in can use her id up **[run: b5, B1]**

- **The run.** Zed, signed in as himself, sends a thing with Asha's `:who`,
  her lane and her pick. The door appends it. `stray-reason` gives nil: the
  act id is made from the thing's own `:who`. The gate's check refuses it
  `:sender-not-who-signed-in`. Its act id is the id of Asha's own act. If he
  sends her act itself, bit for bit, it has her id and her digest.
- **What it costs.** The build's own page says a refusal of the check is
  answered "under its own act id" (`door/README.md:93-95`), and a refused
  act uses up its id (K023). So Asha's act, when it comes, is "another thing
  under it" or "the same act, answered: refused". It is never judged.
- **Who can do it.** Anyone signed in who knows her party and the lane and
  can find her pick. A pick is hers to choose: one that counts 1, 2, 3 can
  be tried (the session's note under R2 says so); a random one cannot.
- **Law.** Law 54: "The gate checks the sender's half, so nobody else can
  use her ids." The ledger, K168: "the gate checks the sender's half first,
  so nobody else can use up her id". The core has one `sender.who`, the
  party that signed in: an act whose id is not made from it is refused in
  the code's name and holds no id (`Line.held`, :2365; `Line.answer`,
  :2403). The record has two, `:who` and `:signed-in`'s, and the build makes
  the id from the first and tests it against itself.
- **Proposed fix (N5).** In `declaration/stray-reason`: a thing whose
  sign-in names another party than its `:who` is a stray, answered under no
  id. No stored byte changes.

### B6. The kinds that pacing always lets through are a way around every pace **[run: b1, P1]**

- **The run.** With a pace of zero and a million acts already sent in the
  window, `pacing/room?` gives true for: an act that ends one id and
  carries 1 MB in `:based-on` (the door appends it, the gate's check says
  `:ok`); a thing under the key of an "I am here" whose payload is 1 MB
  (appended; refused for its form); a thing that is no act at all, with
  `:facts []` and `:ends [1]` (appended; refused `:unknown-version`).
- **Why.** `kind-of-act` reads `:facts` and `:ends` and nothing else
  (`pacing.clj:15-33`), the door checks no form, and a depot keeps a thing
  for good whatever a gate decides of it (law 2; `door.clj:19-22`).
- **Law.** Law 58 asks that the pacing "always leaves each person room for
  acts that only take away and for an 'I am here'". It does not ask that
  they be free of every pace. Law 49: "The door turns a flood away before
  the depot." If the door's pacing is this function, anyone signed in
  writes 25 MiB a thing into a depot as fast as she can send, under the two
  names.
- **Proposed fix (N6).** The two kinds have a number of their own, which
  her other acts cannot use up; and a thing is one of them only when it is
  small and holds nothing else (a taking away needs no `:based-on`; an "I am
  here" is `{}`).

### B7. A key of small order takes one signature for every digest **[run: b1, S1]**

- **The run.** The public key `01` and 31 zero bytes, and the signature
  made of the same 32 bytes and 32 zero bytes: `signature/fault` gives nil
  for three different digests. The form takes the key.
- **What it costs.** Sentence 21, "refused for any other key or digest", is
  false for that key. A person who records it, or whose tool does, has
  signatures that anyone can make: a door can then act as her where
  signatures are on, and she can later say that a voice was not hers. Only
  she can put the key in her record, so it harms her and those who count on
  her signature.
- **One way.** A key that edition 1 takes stays a key (law 6), and her key
  is among the base's first acts.
- **Proposed fix (N7).** `:key-hex`, or `signature/fault` as
  `:key-malformed`, refuses the points of small order.

### B8. The door appends a value that the depot does not give back as sent **[run: b3; b1, L3]** Not new with this build.

- **The run.** A row's value that is a keyword with no namespace and a
  slash in its name (`(keyword nil "a/b")`). The door appends it, digest
  `2b679ee7…`. After the serialiser inside Rama's jar the record holds
  `:a/b`, a keyword with a namespace; its digest is `b1f8b4cf…`, and the
  gate's check takes it, where it refuses the value as sent (`:malformed`).
  So the store would take an act with a value she did not send, under a
  digest that is not hers, and she reads "not mine" for her own act.
- **How far.** Only a caller in the server's own process can make such a
  keyword: the wire's reader cannot. I ran the serialiser's two functions,
  not a depot.
- **Why it is in this build's files.** `digest/readable-hex-of` exists so
  that the door "appends … none that a depot would not keep as given"
  (`digest.clj:218-245`). It tests for half of a surrogate pair and not for
  a keyword that does not read back. The door before the build had the same
  gap.
- **Proposed fix (N8).** `readable-hex-of` also refuses a keyword for which
  `act/readable-keyword?` is false.

### B9. Smaller

- **A row with `:v nil` and the slot is taken, as a hide** **[run: b1, F1]**.
  Sentence 7 says a row with both is refused. An optional part that is nil
  is read as absent (`act.clj:737-741`). It comes out as `{:e :k :is :hide}`,
  not as it was sent.
- **An id in a setting's value is held to 65,536 letters, not 256**
  **[run: b5, B2]**. A marked key of 60,000 letters passes the door and the
  gate's check; the same keyword as a row's key is over `:id-text`. The
  walk takes everything under `:value` as a value (`ceilings.clj:104-108`).
- **The same ends in another order are another content** **[run: b1, C2]**.
  So are the same seats. The proposer's order has to be kept by the sender.
- **A cover of one exact act fits any number of acts** **[run: b1, C3]**.
  The content leaves out the pick, so ten picks give one digest. The
  README's entry 1 of 26 to 28 November says, of the stored form that came
  with his ruling, that a permission "for an exact act that was used" is
  answered apart from one that stands. Whether a cover is used up is the
  gate's rule; the core does not use it up (`Right.reaches`, :1287). For
  brief H and the core.
- **`ids/id-of` gives one id for two keywords that print alike**
  **[run: b1, I1]**: `(keyword nil "person.a/b")` and
  `(keyword "person.a" "b")`. Neither is a party, and the door refuses the
  first, so no act reaches it. The function's note says "the counts keep the
  inputs apart whatever they hold".
- **Sentence 16 is shown by a tautology** **[read]**. The door stamps what
  its function gives, so it is "never ahead" of it. That the point is one
  the lane's task holds is the function's, which is brief H's
  (`door_proof.clj:218-227`). The report says so.
- **A sign-in "as of" a later point than the act's own base point is
  stamped and passes the gate's check** **[run: b5, B3]**. No check of the
  core reads it (`Sender.signedAt`, :462).
- **A note that the laws make false** **[read]**. `declaration/time-part`:
  "The time is a label: no rule of the code reads it". Law 21's clock reads
  the door's time on a challenge.
- **`content` gives a digest for a content that no rule takes**
  **[run: b1, C4]**: a row with two states; the policy outside the base.
  Harmless: the gate takes the digest of an act it has parsed.

## The 22 sentences

Both proofs were run again in the worktree. Each prints every sentence
after `PASSED` and exits 0.

- `clojure -M:store -m softland.store.act-proof`: "Checks: 40 passed, 0
  failed, 0 errors, in 12 groups." Shown: the base's id
  `854baadd-043a-8101-a02d-6512de3ba73c`; an act's id
  `e2a6cc9a-965b-8c4f-a6f2-6b4fcc1ba36f`.
- `clojure -M:store -m softland.store.door-proof`: "Checks: 28 passed, 0
  failed, 0 errors, in 8 groups." Shown: the ten ceilings; the rules edition
  1; the 800 decimals turned away in 0.146 ms as rows and 0.160 ms in one
  value, the value 600 sets deep in 0.045 ms, the bound 100 ms; 8,003,893
  characters of EDN against a frame of 29,884,416 bytes.

| # | Sentence, in short | What its proof does not cover, or passes for, or lets through |
|---|---|---|
| 1 | the same inputs, the same id | Held as a relation only. No literal: B4 **[run]**. |
| 2 | kinds never share an id | Nothing found. The kind's word and the counted inputs keep an act's id from an item's (b1, I2) **[run]**. |
| 3 | the check of an id | Nothing found for the door's inputs. Two keywords that print alike check as one (B9) **[run]**. |
| 4 | an item's id | Nothing found. |
| 5 | the place | Nothing found for the four kinds. A part, and a row's entity, whose id is in the store's own namespace is taken (b1, F2) **[run]**; the README (28 November, entry 1) speaks of that namespace for keys only, so no ruling is broken. |
| 6 | `:stands-on` | Nothing found. |
| 7 | a row's three states | `:v nil` with the slot is taken (B9) **[run]**. |
| 8 | the old list refused | Nothing found. |
| 9 | `:based-on` as sent | Passes for a reading he was not asked about (B2). The count ceiling sees the top entries only **[run]**. |
| 10 | a cause refused | Nothing found. |
| 11 | each kind in and out | Nothing found in the forms as `shapes.md` gives them. What the form takes and a gate has to refuse: a give to `:anyone` with write and give (b1, F3) **[run]**. |
| 12 | law 54's digest | Not held by a literal, and a double's text is the JVM's (B4). A value the depot gives back otherwise has two digests (B8) **[run]**. |
| 13 | the content digest | Holds only for a content that names no item of its own (B1) **[run]**. "Differs when `:version` differs" is shown by a nil: no other version has a content. |
| 14 | five stamps and nothing else | Nothing found. |
| 15 | the act id from her `:who`, lane and pick | True, and that is B5: the id follows the `:who` she wrote, whoever signed in **[run]**. |
| 16 | the base point never ahead | A tautology (B9) **[read]**. |
| 17 | no token, no email | Shown for names of parts. A value, `:based-on` and a pick hold whatever she writes; the sentence is true of what the door stamps. |
| 18 | over a ceiling, nothing appended | Holds for each ceiling as the walk counts it. The bytes are a lower bound of the text (B3), `:based-on`'s count is of its top entries (B2), an id under `:value` is held as a token (B9) **[run]**. |
| 19 | the heaviest thing turned away within the bound | Two named things. A frame's worth of one-digit numbers is turned away in 317 ms; and what passes costs the door seconds (B3) **[run]**. |
| 20 | no standing asked | Nothing found. |
| 21 | the signature | A key of small order (B7) **[run]**. |
| 22 | the pacing | The free kinds are a way round it (B6) **[run]**. |

## The ids

- **Two inputs with one id, across kinds.** None found. The hash takes the
  kind's word first, and each input with the count of its bytes, so a
  lane's, an agent's and a run's id from one person and one pick are three,
  an act's id is never an item's, and a keyword that holds the framing of
  the next input makes another id (b1, I2) **[run]**.
- **Two inputs with one id, inside a kind.** One, at the function only: two
  keywords with one printed text (B9) **[run]**. Through the door: none
  found.
- **One input with two ids.** None found. A UUID has one text, a whole
  number one, a party one spelling: an agent's id in capital letters is no
  party (`ids.clj:156-165`) **[read]**.
- **One value, two ids** **[run: b1, I4] [read]**. The making act's own
  pick makes the act's id and the lane's id (a session's line, 7 of
  `shapes.md`). The two differ in what a refusal does: a refused making act
  uses up its id (K023), and then no act can make that lane, since the
  lane's id holds the same pick. A tool that named the lane ahead for a
  series has to name another. It is in the list of what is kept for good.
- **Whose id it is** is B5.

## The two digests

- **Two acts that do different things with one content digest.** None
  found by its text: a string is quoted, a map is ordered by its keys'
  texts, a set by its parts', and each class of value has its own mark
  **[read]**. By design it leaves out the sender, so a challenge, an "I am
  here", a row or a voice from two senders has one content, and it leaves
  out the lane, which the place of a voice or of a permission holds. One
  content from any number of picks is one digest (B9, the exact cover).
- **One act with two content digests.** The order of `:ends` and of seats
  (B9); an item of its own, by sender and pick (B1) **[run]**. Not: a list
  for a vector, a part left out for its default, `1N` for `1`, `1.0M` for
  `1.00M`: each has one content digest **[run: b1, L1]**.
- **Law 54's digest, one act written two ways** **[run: b1, L1]**. A list
  for a vector, `:ends` left out, nil or `[]`, `:based-on` left out or `{}`,
  `:version 1N` for `1`: five ways of writing one act, each parsed to the
  same one form, each with another digest. That is Q9 as answered ("covers
  what she sent"), and it means a tool that builds her act again for a
  resend has to write it the same way, or it is another thing under her id.
- **Two things with one law 54 digest** **[run: b1, L1, L2]**. `1.0M` and
  `1.00M`; an Integer and a Long; two symbols (the text writes a class it
  does not know by the class's name). No act that a gate takes holds a
  class the text does not know, and the two decimals are equal, so no harm
  was found. It is a digest of what she said, not of her bytes.
- **The door's digest against the gate's.** B8 **[run]**, and the JVM's
  text of a double (B4) **[read]**.

## The ten ceilings

"Door" is `additions/prepared`, the door's whole step before the depot.
"Gate's check" is `declaration/check` of what the door would append: not
the door, but the next thing that reads it. One run each, on this desktop
(JDK 21.0.13), after 200 small acts. Scripts b2 and b4.

| Ceiling | A heavy thing just under it | Door | Gate's check |
|---|---|---|---|
| `:facts` 1,024 | 1,024 rows, each a set of 2,990 whole numbers | 1,012 ms | 1,468 ms, `:act-too-large-for-the-store` |
| `:stands-on` 1,024 | 1,024 ids | 0.9 ms | 0.7 ms |
| `:ends` 1,024 | 1,024 ids | 0.8 ms | 0.5 ms |
| `:based-on` 4,096 | 4,096 entries of 1,520 doubles | 766 ms | 407 ms |
| | one entry that holds 6,280,000 doubles (the count does not see it) | 652 ms | 418 ms, `:ok` |
| `:depth` 260 | 32,000 chains of 255 vectors in one value | 707 ms | 1,713 ms, `:value-too-large-for-the-store` |
| `:id-text` 256 | 1,024 rows, an entity and a key of 255 letters each | 10.7 ms | 10.9 ms |
| `:token-text` 65,536 | a set of 380 keywords of 65,535 letters | 128 ms | 101 ms |
| `:number-bits` 217,706 | 383 whole numbers of 217,706 bits | **2,362 ms** | 1.3 ms |
| | the same as 17 rows of 16 | 1,549 ms | 7.9 ms, `:number-or-keyword-too-long` |
| `:trailing-zeros` 64 | 383 decimals of 65,500 digits that end in 64 zeros | 949 ms | 186 ms |
| | 446,000 decimals of a 1 and 64 zeros, a frame's worth | 1,188 ms | 1,172 ms |
| | 8,300,000 of them, the bytes ceiling's worth (no frame carries it) | **18,744 ms** | 19,073 ms, `:ok` |
| `:thing-bytes` 25,165,824 | one string of 25,164,000 letters | 195 ms | 14 ms |
| | a set of 3,100,000 whole numbers of 7 digits | **3,859 ms** | 818 ms |
| | a set of 2,890 vectors of 2,890 zeros, alike but for the last | **3,234 ms** | 499 ms |
| over `:thing-bytes` | 14,900,000 one-digit numbers, a frame's worth | 317 ms, turned away | |
| | 9,900,000 empty vectors | 183 ms, turned away | |

- **The zeros of a decimal (S-1).** With 64 as the ceiling, Clojure's hash
  of the 383 decimals above takes 659 ms and of the 446,000 small ones
  1,022 ms (b2, line H). Each reader that builds them into a set or the keys
  of a map again pays that once more. Before the ceiling one such decimal
  cost 0.9 s, so the ceiling does what it was added for, and a frame of
  them still costs about a second for each such read.
- **The four counts** cost nothing to check. Two of them bound little:
  `:based-on` (its top entries) and `:facts` (1,024 rows can hold 25 MiB).

## What is kept for good

Every choice that fixes bytes a later edition cannot change while edition 1
is still read (law 6), with who could rightly want it otherwise. "Line n" is
line n of the third list at the top of `R4/shapes.md`, a session's and his
to stop.

1. **The bytes of an id** (`ids.clj:16-24, 67-99`). SHA-256 of
   `softland/id/<kind>` and each input as a space, the count of its bytes, a
   colon and its text; the first 16 bytes; version 8 and the variant set,
   so 122 bits. Inside it: the five words `act`, `lane`, `agent`, `run`,
   `item` (line 1), and **the party as it prints**, `:person.<id>` with its
   colon and its prefix. Who: whoever names parties. A change of how a
   party is written leaves every old id made from the old spelling.
2. **The base's id**, `854baadd-043a-8101-a02d-6512de3ba73c`, from `:system`
   and the pick of zeros (F1's line). One for every deployment of this
   code. Who: someone who runs two bases. Nothing in an act says which
   deployment it was made for, so a copy of a deployment takes every signed
   act of the one it was copied from **[read]**.
3. **A lane's id comes from the making act's own pick** (line 7). One
   value, two jobs (see "The ids"). Who: a tool that names a lane before it
   is made, and whose making act is refused once.
4. **A run's id is made as an agent's**, under a word of its own (line 9).
5. **An item's index counts rows and other items in one list** (line 3).
6. **Law 54's digest**: SHA-256 of the one text of the thing without six
   parts by name. The text is all of `door/text.clj`: a map in the order of
   its keys' texts, a list apart from a vector, `#uuid`, `N`, `M`, a decimal
   without its zeros, and a double as the JVM prints it (B4). Who: whoever
   deploys on another JVM; every tool that signs.
7. **What she writes is under the digest as she wrote it.** A tool that
   builds an act again must write it the same way ("The two digests"). Who:
   tool makers. By Q9; it should be on the tool's page.
8. **The content digest**: its four fields (line 4), the one form with its
   defaults filled in, an item of its own by its id (B1), ends and seats in
   the order written, 32 bytes (line 5). Kept inside each voice and each
   exact cover.
9. **The signature**: Ed25519 over the 32 bytes of the digest and nothing
   else, with no word before them that says what is being signed. Who: a
   person who uses the same key elsewhere. `{:key :bytes}`, hex in small
   letters. A key is any 32 bytes (B7).
10. **The nine names, the four places as vectors, `:is :hide` and
    `:inherit`.** A nil `:v` is no value, though `[nil]` is one. Who: a tool
    that mirrors data that holds nulls. A later list can take it.
11. **The seventeen kinds, their keys and their fields** (line 12); four
    settings and six pieces by name. Three fields are a list of one word
    today: `:counting :weights`, `:stops-clock
    :any-taken-act-on-the-fixed-path`, `:counts :items-started`. The core's
    owner state holds a list of what stops the clock (:359); the form can
    say one. A permission's rights are three yes or no (question 3).
12. **Three rules of the form that no law names**: one row for a cell in
    one act, no row that replaces an item of its own act, no empty act.
    The core has the first and the third (`eachStart`, `refuseEmpty`). Law
    39 keeps both writes of two acts; in one act the form refuses the
    second. Who: a tool that writes one cell twice at once. A later list can
    lift each.
13. **`:based-on` of any form** (B2, question 1).
14. **The five stamps**, their names and forms. `:signed-in` is required on
    every record (question 6). Its `:at` is held to nothing (B9).
15. **The ceilings, downward** (B3): ten numbers, and with them
    `:value-bytes`, `:act-bytes` and `max-depth`. Who: whoever runs the
    store and wants less.
16. **How a party is written**: `:person.<id>`, `:agent.<36 characters>`,
    `:run.<36 characters>`, `:system`, `:anyone`, `:anyone-signed-in`.

## What the judge reads

Field by field of the core's `Act` (:487) and what reads it: can a second
run of the gates get it from what the depot holds (law 4)? `R4/forms.md`'s
claims were tested against the core's lines and, for D1, by a run.

| Core field | From the depot? | Where it cannot: whose mend, and the bytes |
|---|---|---|
| `id` picked: sender, lane, value | Yes: `:who`, `:lane`, `:pick`; `:act-id` is their hash. | |
| `id` caused; `cause` | No: edition 1 refuses a cause. | A later list of fields. |
| `sender.who` | Yes, but the core has one and the record two (`:who`, `:signed-in`'s). The core's `idOk` (:513) is the store's stray test only once that test reads the sign-in. | The form's check (B5). No bytes. |
| `sender.who`, an agent's person | Not from `:agent.<hash>`. From the base's record of whose agent it is, at the point (law 3); at the recording, from `{:agent :pick}` and the sender (:1676). | None needed. |
| `sender.verifier` | Yes: `:signed-in :verifier`. | The base's first acts: question 6. |
| `sender.signedAt` | Yes: `:signed-in :at`. No check reads it (:462). | |
| `sender.key` | Yes: `:signature :key`, and the bytes, which the core does not hold. | |
| `place`, `stamp.base`, `stamp.edition`, `stamp.time` | Yes. | |
| `starts`, in order; each `id` | Yes: `:facts`; the id is made (:522). Inside a content the core writes an own item by index, the store by its hash: **D1 confirmed** **[run]**. | The form's digest (B1, N1). Kept for good from the first voice; no byte of act 1. |
| `kind` | Yes for edition 1's kinds. A hand lent to her own agent (`.lent` with a piece, :1647, :1820) has no stored form: a hand is `{:holder :piece}` with nothing it is lent from **[read]**. | `shapes.md`'s; a later list can add it. Not on act 1's road. |
| `holder` | Written for a permission, a hand, a right to make lanes, whose agent; else the sender or the place's person. **D2, confirmed in part** **[read]**: the core's content holds each holder (`bodyAll`, :1266), and an owner state's holder is its sender (:1682), so the core's own content of an owner act holds the sender, against Q13. The store's does not. | The core's. No bytes. |
| `slot`, `hangs`, `replaces` | Yes: a row's `:e` and `:k`, a name; the kind; a row's `:replaces`, and for an owner state the one named in `:stands-on`. | |
| `src` | Yes: `:from`, `:of`. A voice's is her one ownership among `:stands-on` (:1689). | Brief H: a voice act that stands on two ownerships is refused. |
| payload: right, row value, num, person, piece | Yes. A challenge names an ownership; the person is read through the seat. | |
| payload: `owners` | Yes: seats, T, timer, signatures, counting, the three voice defaults. `stops` is a list in the core (:359) and one word in the form: every stored state is the core's default. | Narrower, not missing. |
| row `digest`; payload `rule` | No: bytes and stored rules wait. | A later list. |
| row `basedOn` | Per act and outside the content; in the core per row and inside it (:377, :1224). **D3 confirmed** **[read]**. | The core's (its next edition already has the line). |
| a voice's content, whole (`.names c`) | No: the digest only. **G1 confirmed** **[read]**. Equality is the same on a digest (:1490, :2285). One read needs the content: the level of a voice in a closed lane (`Act.level`, :2153; law 20). `voiceSigned` (:1517) is covered where every fixed-path act is signed; `answers` (:1356) is off in `Table.v5`. | Either. The core's: a closed lane takes any voice, which counts for nothing there, as it keeps a dead voice (law 53) and takes an "I am here"; then no byte changes. The form's: a voice says what it is for; then a voice gains a field, kept for good from the first voice. Position: the core's. |
| a voice's `under`; `ends`; `standsOn` | Yes. | |
| `Act.sent` (:508) | Yes: law 54's digest leaves out what the core clears (the stamp, the verifier, the key). | |

## What the build dropped

- **The lane's six size numbers** (`:softland.store/limits`). **None
  found** for dropping them; two laws point the other way. Law 9: the
  policy holds "the numbers under the code's ceilings (law 49)". Law 50:
  "Any one owner sets the lane's limits, under a cap from the base's
  policy". His ruling that only `:system` writes them (8 December) is
  retired in section K, which says who may write them, not that they go.
  What a limit may count is open in section L ("finer counts … and what a
  limit may count"). The build followed `shapes.md` §6, whose list of pieces
  has no size. Question 4.
- **`:give` to everyone.** **None found** for dropping it. His ruling:
  `src-store/README.md`, Decisions of 26 to 28 November, entry 3: "on
  separating inviting named people from publishing to `:anyone` or
  `:anyone-signed-in`, 'I go with option b as stated' (item 26)", with
  "granting or raising for `:anyone` or `:anyone-signed-in` also requires
  `:everyone` inside `:give`". For `:give` as one yes or no, found: law 24,
  "the right to give it, which a permission carries or not". Section K
  keeps "everyone as a holder (Q11)" and says nothing of what a give to
  everyone takes. The core has no party that is everyone. Question 3. The
  two caps of entry 7 (`:anyone` only sees; `:anyone-signed-in` only sees
  and writes) were the gate's before and stay brief H's.
- **`:owner` in a permission.** **Found.** Law 26: "Every permission, an
  ownership among them, has its own id". Law 17: the owner act states "each
  ownership it keeps, ends or starts, by its id (law 26), each weight, T".
  Section K retires "28 Nov: one owner may end another". An ownership is a
  kind of its own with a seat and a weight.
- **Not in the report's list, and dropped:** the form of `:based-on` (B2,
  question 1). **Found, for the fact with no value:** "a fact with no value
  is a retract" was "kept from today's code, not decided" (6 October, entry
  6), and law 38 replaces it: "Hide and inherit are said by a slot of their
  own, never by a missing value."

## For brief H and for the core, not for Sid

- **H.** The stray test before the record of ids (B5). A gate that takes
  the digest again pays what the door paid (B3). The ceilings as numbers of
  the rules edition (B3). Whether an exact cover is used up (B9). A voice
  act stands on one ownership. `shapes.md` §6 calls a piece of the policy "a
  slot by name": for a sign-in way that would let the base hold one, where
  the core holds several, each ended by name (:2693-2695); the form takes
  two in one act (b1, F4). The caps on what everyone holds (26 to 28
  November, entry 7).
- **The core's next edition.** D2: the holder inside a content. D3. G1, if
  the mend is the core's. A hand lent to her own agent has no stored form.

## What was run, what was checked, what was assumed

- **Run.** The two proofs, in the worktree, as they are. Six scripts (b1 to
  b6) and the two proofs once more on a changed copy, all on scratch copies
  made with `git archive 945f0dda src-store test-store deps.edn | tar -x`.
  JDK 21.0.13, Clojure 1.12.4. b3 and b6 ran with Rama's jar on the path
  (`-M:store-module`) and started no cluster. No cluster lock was taken.
  `git status` of the worktree is clean after the runs.
- **Read whole.** As they stand at `945f0dda`: `act.clj`, `door.clj`, every
  file under `door/` but `wait.clj`, both proofs, the build's report. Brief
  A, `R4/shapes.md`, `R4/forms.md`, `proofs/LAWS.md`,
  `R3/sitting-2-answers.md`, `R3/replies-after-run-3.md`. Of the core at
  `af839ec6`: lines 94 to 533, 548 to 807, 950 to 1010, 1120 to 1335, 1466
  to 1540, 1640 to 1705, 1755 to 1925, 2125 to 2300, 2355 to 2440 and 2660
  to 2762. Of `src-store/README.md` on the branch: the Decisions of 6
  October, of 20 and 21 November, of 26 to 28 November, of 28 November, and
  the table of 8 December on limits. The first 150 lines of
  `R4/review-fix-branches.md`. Ledger rows K019, K023, K030, K053, K168.
- **Not read.** The diff line by line against `e2aec3b8` (I read the files
  at the tip, and two greps of the door before the build). The callers
  outside the store. The other "Decisions of …" sections.
  `audit-act-door.md`. `R3/next-edition.md` beyond one grep. The rest of
  the core.
- **Assumed.**
  - That a depot's record goes through the serialiser as
    `taoensso.nippy/freeze` and `thaw` in Rama's jar do. The build's own
    notes say Rama's serialiser is Nippy; I ran those two functions, not a
    depot.
  - That a refusal of `declaration/check` is answered under the act's id.
    The build's README says so; the gate that does it is brief H's.
  - That brief H's gate takes the digest of a thing again, as today's gate
    does.
  - What JDK 19 changed in `Double/toString`: from its release note as I
    know it, not run.
  - The timings are one run each on one desktop. They are sizes, not
    measures: good to a factor of two.

## The runs

Make a scratch copy and run a script from it:

```
S=<a scratch folder>; mkdir -p $S/tree
git -C /mnt/data/projects/Softland archive 945f0dda src-store test-store deps.edn | tar -x -C $S/tree
cd $S/tree && clojure -M:store -e '(load-file "<the script>")'         # b1, b2, b4, b5
cd $S/tree && clojure -M:store-module -e '(load-file "<the script>")'  # b3, b6: Rama's jar, no cluster
```

The scripts were in this session's scratchpad, which a restart loses. They
are here whole, as they ran.

### What each printed

b1:

```
I1 two keywords, one printed text: ":person.a/b" ":person.a/b" equal? false | one lane id? true | one act id? true | made-from? of the other: true | usable at the door: false true | a party: nil nil
I2 the join: a keyword that holds the framing of the next input: false | an act's id against an item's from the same two UUIDs and 3: false
I3 a :who that is a UUID, at the door: :appended | at the gate: :who-not-a-party
I4 the making act of a lane and the lane, one sender and one pick: act id #uuid "9a7326d0-bb6e-8f56-b185-ff97e29529c2" lane id #uuid "f553f0df-4fb6-8148-a8b7-99ae26cf822c"
L1 law 54's digest of one act written another way; each is parsed to the same one form:
    facts as a list | same law-54 digest: false | same content digest: true | same parse: true
    :ends left out | same law-54 digest: false | same content digest: true | same parse: true
    :ends nil | same law-54 digest: false | same content digest: true | same parse: true
    :based-on left out | same law-54 digest: false | same content digest: true | same parse: true
    :version 1N | same law-54 digest: false | same content digest: true | same parse: true
    :version (int 1) | same law-54 digest: true | same content digest: true | same parse: true
    a row's :v 1.0M and 1.00M | same law-54 digest: true | the two print 1.0M 1.00M
L2 two things that differ in a symbol: door :appended :appended | one law-54 digest? true | gate: :unknown-part
L3 a value that is a keyword with no namespace and a slash in its name: door :appended | digest of the thing as sent equals digest of the thing with the keyword read back from its text? false | gate's check of each: :malformed :ok
C1 an owner act that seats Ben, the same change: parse :ok | content digest, Asha pick 2: 11b1a3ad79b4 | Asha pick 3: 850188b2741c | Zed pick 2: 7f549ee55c73 | all one? false
   Zed sends Asha's content as it was agreed to: one digest? true | is its new seat an item of Zed's act? false
C2 the same two ends in another order: one content digest? false
C3 one content, ten picks of two senders: digests 1
C4 a content that no rule takes still has a digest: two states in a row true | the policy outside the base true
F1 a row with :v nil and the slot: {:ok {:who :person.asha, :place [:part :notes], :pick #uuid "00000000-0000-0000-0000-000000000002", :lane #uuid "85548ac1-603d-83f5-adba-c8e0ca195662", :stands-on [#uuid "00000000-0000-0000-0000-000000000003"], :facts [{:e :n, :k :t, :is :hide}], :version 1, :ends [], :based-on {}}}
F2 a row whose entity is in the store's namespace: :ok | a part in it: :ok
F3 a given permission to :anyone with write and give: :ok
F4 two sign-in ways in one act of the policy: :ok
F5 the first act of the base with no sign-in outcome to stamp: {:could-not :stamp-the-sign-in}
S1 a public key that is the point of order 1, one signature, three digests: nil nil nil | the form takes the key: :ok
P1 at a pace of zero, after a million acts in the window: room for an act that only ends and carries 1 MB in :based-on: true :takes-away | door: :appended | gate's form: :ok
   room for a thing under the key of an "I am here" that holds 1 MB: true | door: :appended | gate's form: :payload-not-of-its-kind
   room for a thing that is no act, with :facts [] and :ends [1]: true | door: :appended | gate's form: :unknown-version
```

b2 (three of its things were over the count of `:based-on`, which a set or
a vector placed there as the whole value meets first; b4 puts them one map
deeper):

```
T facts: 1,024 rows, each a set of 2,990 whole numbers       door    1012.4 ms :appended | gate's check    1468.2 ms :act-too-large-for-the-store
T stands-on: 1,024 ids                                       door       0.9 ms :appended | gate's check       0.7 ms :ok
T ends: 1,024 ids                                            door       0.8 ms :appended | gate's check       0.5 ms :ok
T based-on: 4,096 entries, each 1,530 doubles                door     180.6 ms {:ceiling :thing-bytes, :could-not :fit-the-ceilings} | gate's check -
T depth: 32,000 chains of 255 vectors in one value           door     706.8 ms :appended | gate's check    1712.9 ms :value-too-large-for-the-store
T id-text: 1,024 rows with an entity and a key of 255 letters door      10.7 ms :appended | gate's check      10.9 ms :ok
T token-text: a set of 380 keywords of 65,535 letters        door     128.3 ms :appended | gate's check     100.6 ms :ok
T number-bits: 383 whole numbers of 217,706 bits             door    2361.8 ms :appended | gate's check       1.3 ms :ok
T number-bits, as rows: 17 rows of 16 such numbers           door    1549.0 ms :appended | gate's check       7.9 ms :number-or-keyword-too-long
T trailing-zeros: 383 decimals of 65,500 digits, 64 zeros    door     949.1 ms :appended | gate's check     185.9 ms :ok
T trailing-zeros: 446,000 decimals, a 1 and 64 zeros (a frame's worth) door       0.1 ms {:ceiling :based-on, :could-not :fit-the-ceilings} | gate's check -
T trailing-zeros: 8,700,000 such decimals (the bytes ceiling's worth) door       0.1 ms {:ceiling :based-on, :could-not :fit-the-ceilings} | gate's check -
T thing-bytes: one string of 25,164,000 letters              door     194.5 ms :appended | gate's check      14.4 ms :ok
T thing-bytes: a set of 3,100,000 whole numbers of 7 digits  door       0.1 ms {:ceiling :based-on, :could-not :fit-the-ceilings} | gate's check -
T thing-bytes: a set of 2,890 vectors of 2,890 zeros, alike but for the last door    3233.6 ms :appended | gate's check     498.7 ms :ok
H Clojure's hash of the 383 decimals of 65,500 digits: 659.2 ms; of the 446,000 small ones: 1021.9 ms
```

b3:

```
N a keyword with no namespace and a slash in its name | door: appended, digest 2b679ee791a7 | after the serialiser: :a/b clojure.lang.Keyword | the gate's digest of what the depot gives: b1f8b4cf4932 | one digest? false | gate's check before: :malformed after: [:ok ":a/b"]
N a keyword with a space in its name | door: appended, digest 50aa88b0f875 | after the serialiser: :a b clojure.lang.Keyword | the gate's digest of what the depot gives: 50aa88b0f875 | one digest? true | gate's check before: :malformed after: :malformed
N an Integer | door: appended, digest ba7d73404711 | after the serialiser: 7 java.lang.Integer | the gate's digest of what the depot gives: ba7d73404711 | one digest? true | gate's check before: [:ok "7"] after: [:ok "7"]
N a BigInteger | door: appended, digest 17f519599b96 | after the serialiser: 7 java.math.BigInteger | the gate's digest of what the depot gives: 17f519599b96 | one digest? true | gate's check before: [:ok "7"] after: [:ok "7"]
N a decimal 1.00M | door: appended, digest f8fc74b10499 | after the serialiser: 1.00M java.math.BigDecimal | the gate's digest of what the depot gives: f8fc74b10499 | one digest? true | gate's check before: [:ok "1M"] after: [:ok "1M"]
N a sorted map | door: appended, digest 473bb06b481a | after the serialiser: {:a 2, :b 1} clojure.lang.PersistentTreeMap | the gate's digest of what the depot gives: 473bb06b481a | one digest? true | gate's check before: [:ok "{:a 2 :b 1}"] after: [:ok "{:a 2 :b 1}"]
N a subvector | door: appended, digest c170468de437 | after the serialiser: [2 3] clojure.lang.PersistentVector | the gate's digest of what the depot gives: c170468de437 | one digest? true | gate's check before: [:ok "[2 3]"] after: [:ok "[2 3]"]
N a list in a value | door: appended, digest 002998cd573e | after the serialiser: (1 2) clojure.lang.PersistentList | the gate's digest of what the depot gives: 002998cd573e | one digest? true | gate's check before: :malformed after: :malformed
```

b4:

```
T based-on: 4,096 entries, each 1,520 doubles                        door     765.8 ms :appended | gate's check     407.3 ms :ok
T based-on: one entry that holds 6,280,000 doubles                   door     652.1 ms :appended | gate's check     417.7 ms :ok
T based-on: one entry, a set of 3,100,000 whole numbers of 7 digits  door    3858.7 ms :appended | gate's check     818.0 ms :ok
T trailing-zeros: 446,000 decimals of a 1 and 64 zeros (a frame's worth) door    1188.4 ms :appended | gate's check    1171.9 ms :ok
T trailing-zeros: 8,300,000 such decimals (the bytes ceiling's worth) door   18744.3 ms :appended | gate's check   19072.8 ms :ok
T over thing-bytes, fits a frame: 14,900,000 one-digit numbers       door     316.9 ms {:ceiling :thing-bytes, :could-not :fit-the-ceilings} | gate's check -
T over thing-bytes, fits a frame: 9,900,000 empty vectors            door     183.0 ms {:ceiling :thing-bytes, :could-not :fit-the-ceilings} | gate's check -
```

b5:

```
B1 Zed's thing under Asha's :who, lane and pick: door :appended | a stray? nil | the gate's check: :sender-not-who-signed-in | its act id is the id of Asha's own act: true | one digest? false | Asha's own act, alone: :ok
   Zed sends Asha's act itself, bit for bit, before she does: gate's check :sender-not-who-signed-in | one id and one digest with hers? true
B2 a marked key of 60,000 letters, in a setting's value: door :appended | gate's check: :ok | the same keyword as a row's key: door {:ceiling :id-text, :could-not :fit-the-ceilings}
B3 a sign-in as of base point 999 on an act stamped at base point 1: door [:appended {:base-point 1, :signed-in {:who :person.asha, :verifier #uuid "00000000-0000-0000-0000-000000000028", :at 999}}] | gate's check: :ok
B4 Double/toString of 2e23 on this JVM 21.0.13.1 : 2.0E23 | law 54's digest of an act that holds it: 510bbda916e0
```

b6:

```
Z the ceiling: 25165824 | door: :appended | bytes of the thing's one text: 140473973 | bytes as the serialiser in Rama's jar writes it: 56736499
```

The proofs on a changed copy (a second scratch copy, three lines changed
with `sed`, then the two commands of the proofs):

```
97c97   ids.clj     (str "softland/id/" word)           ->  (str "softland/ID/" word)
227c227 digest.clj  (MessageDigest/getInstance "SHA-256") ->  (MessageDigest/getInstance "SHA-512/256")
542c542 text.clj    (uuid? x) (str "#uuid \"" x "\"")   ->  (uuid? x) (str "#id \"" x "\"")
(the line numbers are of the three files written one after another)
SHOWN the base's id #uuid "6fd55c97-9108-8652-91f3-3059364a6fc2" made from :system and the pick #uuid "00000000-0000-0000-0000-000000000000"
act-proof:  Checks: 40 passed, 0 failed, 0 errors, in 12 groups.
door-proof: Checks: 28 passed, 0 failed, 0 errors, in 8 groups.
```

### The scripts

<details><summary>b1.clj: the ids, the two digests, the form, the signature, the pacing</summary>

```clojure
(require '[softland.store.act :as act]
         '[softland.store.door.additions :as additions]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.digest :as digest]
         '[softland.store.door.ids :as ids]
         '[softland.store.door.pacing :as pacing]
         '[softland.store.door.signature :as signature])
(import '[java.util UUID HexFormat] '[java.security KeyPairGenerator Signature])

(defn u [n] (UUID. 0 n))
(def asha :person.asha) (def ben :person.ben) (def zed :person.zed)
(def lane (ids/lane-id asha (u 1)))
(def sign-in {:who asha :verifier (u 40) :at 12})
(defn through
  ([thing] (through thing (:who thing)))
  ([thing who] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in (assoc sign-in :who who)})))
(defn word [ready] (if (:could-not ready) (dissoc ready :appended) :appended))
(defn gate [ready] (let [c (declaration/check (:thing ready))] (if (contains? c :ok) :ok (:refuse c))))
(defn say [label & xs] (println (apply print-str label xs)) (flush))
(def her-act {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
              :facts [{:e :note-17 :k :title :v "Groceries"}]})

;; ---------------------------------------------------------------- the ids
(let [k1 (keyword nil "person.a/b") k2 (keyword "person.a" "b")]
  (say "I1 two keywords, one printed text:" (pr-str (str k1)) (pr-str (str k2)) "equal?" (= k1 k2)
       "| one lane id?" (= (ids/lane-id k1 (u 2)) (ids/lane-id k2 (u 2)))
       "| one act id?" (= (ids/act-id k1 lane (u 2)) (ids/act-id k2 lane (u 2)))
       "| made-from? of the other:" (ids/made-from? :act (ids/act-id k1 lane (u 2)) k2 lane (u 2))
       "| usable at the door:" (declaration/usable-id? k1) (declaration/usable-id? k2)
       "| a party:" (act/party-kind k1) (act/party-kind k2)))
(say "I2 the join: a keyword that holds the framing of the next input:"
     (= (ids/id-of :lane (keyword (str "a 36:" (u 1))) (u 2)) (ids/id-of :lane :a (u 1) (u 2)))
     "| an act's id against an item's from the same two UUIDs and 3:"
     (= (ids/id-of :act (u 2) (u 2) (u 3)) (ids/id-of :item (u 2) 3)))
(say "I3 a :who that is a UUID, at the door:" (word (through (assoc her-act :who (u 9)) asha))
     "| at the gate:" (gate (through (assoc her-act :who (u 9)) asha)))
(say "I4 the making act of a lane and the lane, one sender and one pick: act id" (ids/act-id asha (ids/lane-id asha (u 7)) (u 7))
     "lane id" (ids/lane-id asha (u 7)))

;; ------------------------------------------------- law 54's digest, written two ways
(let [d digest/hex-of
      base (assoc her-act :ends [] :based-on {})
      ways {"facts as a list" (assoc base :facts (apply list (:facts base)))
            ":ends left out" (dissoc base :ends)
            ":ends nil" (assoc base :ends nil)
            ":based-on left out" (dissoc base :based-on)
            ":version 1N" (assoc base :version 1N)
            ":version (int 1)" (assoc base :version (int 1))
            "a row's :v 1.0M for 1.00M" nil}]
  (say "L1 law 54's digest of one act written another way; each is parsed to the same one form:")
  (doseq [[what x] ways :when x]
    (say "   " what "| same law-54 digest:" (= (d base) (d x)) "| same content digest:" (= (digest/content-hex base) (digest/content-hex x))
         "| same parse:" (= (act/parse base) (act/parse x))))
  (let [a (assoc-in base [:facts 0 :v] 1.0M) b (assoc-in base [:facts 0 :v] 1.00M)]
    (say "    a row's :v 1.0M and 1.00M | same law-54 digest:" (= (d a) (d b)) "| the two print" (pr-str (get-in a [:facts 0 :v])) (pr-str (get-in b [:facts 0 :v])))))
(let [a (assoc her-act :odd 'one) b (assoc her-act :odd 'two)]
  (say "L2 two things that differ in a symbol: door" (word (through a)) (word (through b))
       "| one law-54 digest?" (= (:digest (through a)) (:digest (through b))) "| gate:" (gate (through a))))
(let [k (keyword nil "a/b") x (assoc-in her-act [:facts 0 :v] k)
      back (assoc-in her-act [:facts 0 :v] (keyword (subs (str k) 1)))]
  (say "L3 a value that is a keyword with no namespace and a slash in its name: door" (word (through x))
       "| digest of the thing as sent equals digest of the thing with the keyword read back from its text?"
       (= (digest/hex-of x) (digest/hex-of back)) "| gate's check of each:" (gate (through x)) (gate (through back))))

;; ---------------------------------------------------------------- the content digest
(let [x (ids/item-id (ids/act-id asha lane (u 100)) 0)           ; Asha's ownership, started earlier
      state (ids/item-id (ids/act-id asha lane (u 100)) 1)       ; the owner state that stands
      owner-act (fn [who pick]
                  (let [own (ids/item-id (ids/act-id who lane pick) 0)]
                    {:version 1 :who who :lane lane :pick pick :place [:fixed-path] :stands-on [x state]
                     :facts [{:softland.store/ownership {:person ben}}
                             {:softland.store/owner-state
                              {:seats [{:ownership x :person asha :weight 1} {:ownership own :person ben :weight 1}]
                               :T 2 :counting :weights :signatures false
                               :voice {:dies-with-state true :taken-back true :lent false}
                               :stops-clock :any-taken-act-on-the-fixed-path}}]}))
      a1 (owner-act asha (u 2)) a2 (owner-act asha (u 3)) z1 (owner-act zed (u 2))
      copied (assoc z1 :facts (:facts a1))]
    (say "C1 an owner act that seats Ben, the same change: parse" (:refuse (act/parse a1) :ok)
         "| content digest, Asha pick 2:" (subs (digest/content-hex a1) 0 12)
         "| Asha pick 3:" (subs (digest/content-hex a2) 0 12) "| Zed pick 2:" (subs (digest/content-hex z1) 0 12)
         "| all one?" (= (digest/content-hex a1) (digest/content-hex a2) (digest/content-hex z1)))
    (say "   Zed sends Asha's content as it was agreed to: one digest?" (= (digest/content-hex a1) (digest/content-hex copied))
         "| is its new seat an item of Zed's act?"
         (= (get-in copied [:facts 1 :softland.store/owner-state :seats 1 :ownership]) (ids/item-id (ids/act-id zed lane (u 2)) 0))))
(let [a (assoc her-act :facts [] :ends [(u 5) (u 6)]) b (assoc a :ends [(u 6) (u 5)])]
  (say "C2 the same two ends in another order: one content digest?" (= (digest/content-hex a) (digest/content-hex b))))
(let [c (fn [who pick] (digest/content-hex (assoc her-act :who who :pick pick)))]
  (say "C3 one content, ten picks of two senders: digests" (count (set (for [w [asha zed] p (range 5)] (c w (u p)))))))
(say "C4 a content that no rule takes still has a digest: two states in a row"
     (some? (digest/content-hex (assoc her-act :facts [{:e :n :k :t :v 1 :is :hide}])))
     "| the policy outside the base" (some? (digest/content-hex (assoc her-act :place [:policy]))))

;; ---------------------------------------------------------------- the form
(say "F1 a row with :v nil and the slot:" (act/parse (assoc her-act :facts [{:e :n :k :t :v nil :is :hide}])))
(say "F2 a row whose entity is in the store's namespace:" (:refuse (act/parse (assoc her-act :facts [{:e :softland.store/x :k :t :v 1}])) :ok)
     "| a part in it:" (:refuse (act/parse (assoc her-act :place [:part :softland.store/owner-state])) :ok))
(say "F3 a given permission to :anyone with write and give:"
     (:refuse (act/parse (assoc her-act :facts [{:softland.store/given {:holder :anyone :covers [:part :notes] :see true :write true :give true :from (u 30)}}])) :ok))
(say "F4 two sign-in ways in one act of the policy:"
     (:refuse (act/parse (assoc her-act :lane ids/base-lane :place [:policy]
                                :facts [{:softland.store/piece {:piece :sign-in-way :value :google}}
                                        {:softland.store/piece {:piece :sign-in-way :value :passkey}}])) :ok))
(say "F5 the first act of the base with no sign-in outcome to stamp:"
     (word (additions/prepared (assoc her-act :lane ids/base-lane :place [:person asha] :stands-on []
                                      :facts [{:softland.store/key {:scheme :ed25519 :public (apply str (repeat 64 "a"))}}])
                               {:door-time 5 :base-point (fn [_] 0) :signed-in nil})))

;; ---------------------------------------------------------------- the signature
(let [hexf (HexFormat/of)
      identity-point (str "01" (apply str (repeat 62 "0")))
      key {:scheme :ed25519 :public identity-point}
      sig {:key (u 71) :bytes (str identity-point (apply str (repeat 64 "0")))}
      d1 (digest/digest her-act) d2 (digest/digest (assoc her-act :pick (u 9)))
      d3 (digest/digest (assoc her-act :facts [{:softland.store/i-am-here {}}] :place [:fixed-path]))]
  (say "S1 a public key that is the point of order 1, one signature, three digests:"
       (signature/fault key d1 sig) (signature/fault key d2 sig) (signature/fault key d3 sig)
       "| the form takes the key:" (:refuse (act/parse (assoc her-act :lane ids/base-lane :place [:person asha] :facts [{:softland.store/key key}])) :ok)))

;; ---------------------------------------------------------------- the pacing
(let [blob (apply str (repeat 1000000 "x"))
      away {:version 1 :who zed :lane lane :pick (u 2) :place [:part :notes] :stands-on [] :facts [] :ends [(u 5)] :based-on blob}
      here {:version 1 :who zed :lane lane :pick (u 3) :place [:fixed-path] :stands-on [] :facts [{:softland.store/i-am-here blob}]}
      junk {:facts [] :ends [1] :anything blob :who zed :lane lane :pick (u 4)}]
  (say "P1 at a pace of zero, after a million acts in the window: room for an act that only ends and carries 1 MB in :based-on:"
       (pacing/room? away {:acts 1000000} {:acts 0}) (pacing/kind-of-act away) "| door:" (word (through away)) "| gate's form:" (gate (through away)))
  (say "   room for a thing under the key of an \"I am here\" that holds 1 MB:" (pacing/room? here {:acts 1000000} {:acts 0})
       "| door:" (word (through here)) "| gate's form:" (gate (through here)))
  (say "   room for a thing that is no act, with :facts [] and :ends [1]:" (pacing/room? junk {:acts 1000000} {:acts 0})
       "| door:" (word (through junk)) "| gate's form:" (gate (through junk))))
(shutdown-agents)
```

</details>

<details><summary>b2.clj: a heavy thing just under each ceiling</summary>

```clojure
(require '[softland.store.act :as act]
         '[softland.store.door.additions :as additions]
         '[softland.store.door.ceilings :as ceilings]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.ids :as ids]
         '[softland.store.door.text :as text])
(import '[java.util UUID] '[java.math BigDecimal BigInteger])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def lane (ids/lane-id asha (u 1)))
(def base {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
           :facts [{:e :n :k :t :v 1}]})
(defn ms [f] (let [t0 (System/nanoTime) got (f)] [(/ (- (System/nanoTime) t0) 1e6) got]))
(defn through [thing] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in {:who asha :verifier (u 40) :at 0}}))
(defn run [label make]
  (System/gc)
  (let [thing (make)
        [door-ms ready] (ms #(through thing))
        said (if (:could-not ready) (dissoc ready :appended) :appended)
        [gate-ms checked] (if (:could-not ready) [nil nil] (ms #(declaration/check (:thing ready))))]
    (println (format "T %-58s door %9.1f ms %s | gate's check %s" label door-ms (pr-str said)
                     (if gate-ms (format "%9.1f ms %s" gate-ms (if (contains? checked :ok) ":ok" (pr-str (:refuse checked)))) "-")))
    (flush)))
(dotimes [_ 200] (through base))                                  ; warm the JIT on a small act
(def ten-64 (.pow BigInteger/TEN 64))

(run "facts: 1,024 rows, each a set of 2,990 whole numbers"
     #(assoc base :facts (mapv (fn [i] {:e (keyword (str "n" i)) :k :t :v (into #{} (range (* i 10000) (+ (* i 10000) 2990)))}) (range 1 1025))))
(run "stands-on: 1,024 ids" #(assoc base :stands-on (mapv u (range 1024))))
(run "ends: 1,024 ids" #(assoc base :ends (mapv u (range 1024))))
(run "based-on: 4,096 entries, each 1,530 doubles"
     #(assoc base :based-on (into {} (map (fn [i] [(u i) (mapv (fn [j] (- (/ (+ 1.0 i j) 3.0e300))) (range 1530))])) (range 4096))))
(run "depth: 32,000 chains of 255 vectors in one value"
     #(assoc base :facts [{:e :n :k :t :v (mapv (fn [i] (loop [v i d 0] (if (< d 255) (recur [v] (inc d)) v))) (range 32000))}]))
(run "id-text: 1,024 rows with an entity and a key of 255 letters"
     #(assoc base :facts (mapv (fn [i] {:e (keyword (str (apply str (repeat 250 "e")) i)) :k (keyword (apply str (repeat 255 "k"))) :v 1}) (range 1024))))
(run "token-text: a set of 380 keywords of 65,535 letters"
     #(assoc base :based-on (into #{} (map (fn [i] (keyword (format "%s%05d" (apply str (repeat 65529 "v")) i)))) (range 380))))
(run "number-bits: 383 whole numbers of 217,706 bits"
     #(assoc base :based-on (mapv (fn [i] (.add (.shiftLeft BigInteger/ONE (int (dec act/max-number-bits))) (BigInteger/valueOf (inc (* 2 i))))) (range 383))))
(run "number-bits, as rows: 17 rows of 16 such numbers"
     #(assoc base :facts (mapv (fn [r] {:e (keyword (str "n" r)) :k :t
                                        :v (mapv (fn [i] (.add (.shiftLeft BigInteger/ONE (int (dec act/max-number-bits))) (BigInteger/valueOf (inc (* 2 (+ i (* r 16))))))) (range 16))})
                               (range 17))))
(run "trailing-zeros: 383 decimals of 65,500 digits, 64 zeros"
     #(assoc base :based-on (mapv (fn [i] (BigDecimal. (.multiply ten-64 (.add (.pow BigInteger/TEN 65435) (BigInteger/valueOf (inc (* 10 i))))))) (range 383))))
(run "trailing-zeros: 446,000 decimals, a 1 and 64 zeros (a frame's worth)"
     #(assoc base :based-on (mapv (fn [_] (BigDecimal. (.pow BigInteger/TEN 64))) (range 446000))))
(run "trailing-zeros: 8,700,000 such decimals (the bytes ceiling's worth)"
     #(assoc base :based-on (mapv (fn [_] (BigDecimal. (.pow BigInteger/TEN 64))) (range 8700000))))
(run "thing-bytes: one string of 25,164,000 letters"
     #(assoc base :based-on (apply str (repeat 25164000 "b"))))
(run "thing-bytes: a set of 3,100,000 whole numbers of 7 digits"
     #(assoc base :based-on (into #{} (range 1000000 4100000))))
(run "thing-bytes: a set of 2,890 vectors of 2,890 zeros, alike but for the last"
     #(assoc base :based-on (into #{} (map (fn [i] (conj (vec (repeat 2889 0)) i))) (range 2890))))

;; what a reader pays that builds a set or a map of such decimals again (S-1): Clojure's hash
(let [ds (mapv (fn [i] (BigDecimal. (.multiply ten-64 (.add (.pow BigInteger/TEN 65435) (BigInteger/valueOf (inc (* 10 i))))))) (range 383))
      [t _] (ms #(reduce (fn [a d] (+ a (hash d))) 0 ds))
      small (mapv (fn [_] (BigDecimal. (.pow BigInteger/TEN 64))) (range 446000))
      [t2 _] (ms #(reduce (fn [a d] (+ a (hash d))) 0 small))]
  (println (format "H Clojure's hash of the 383 decimals of 65,500 digits: %.1f ms; of the 446,000 small ones: %.1f ms" t t2)))
(shutdown-agents)
```

</details>

<details><summary>b3.clj: the serialiser in Rama's jar against the door's digest</summary>

```clojure
(require '[taoensso.nippy :as nippy]
         '[softland.store.act :as act]
         '[softland.store.door.additions :as additions]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.digest :as digest]
         '[softland.store.door.ids :as ids])
(import '[java.util UUID])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def lane (ids/lane-id asha (u 1)))
(defn act-with [v] {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
                    :facts [{:e :n :k :t :v v}]})
(defn through [thing] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in {:who asha :verifier (u 40) :at 0}}))
(defn gate [thing] (let [c (declaration/check thing)] (if (contains? c :ok) [:ok (:text (first (:facts (:ok c))))] (:refuse c))))
(doseq [[what v] [["a keyword with no namespace and a slash in its name" (keyword nil "a/b")]
                  ["a keyword with a space in its name" (keyword "a b")]
                  ["an Integer" (int 7)]
                  ["a BigInteger" (biginteger 7)]
                  ["a decimal 1.00M" 1.00M]
                  ["a sorted map" (sorted-map :b 1 :a 2)]
                  ["a subvector" (subvec [1 2 3] 1)]
                  ["a list in a value" (list 1 2)]]]
  (let [ready (through (act-with v))]
    (if (:could-not ready)
      (println "N" what "| door:" (:could-not ready))
      (let [record (:thing ready)
            back (nippy/thaw (nippy/freeze record))
            v2 (get-in back [:facts 0 :v])]
        (println "N" what "| door: appended, digest" (subs (:digest ready) 0 12)
                 "| after the serialiser:" (pr-str v2) (.getName (class v2))
                 "| the gate's digest of what the depot gives:" (subs (digest/hex-of back) 0 12)
                 "| one digest?" (= (:digest ready) (digest/hex-of back))
                 "| gate's check before:" (pr-str (gate record)) "after:" (pr-str (gate back)))))))
(shutdown-agents)
```

</details>

<details><summary>b4.clj: the rest of the ceilings' timings</summary>

```clojure
(require '[softland.store.act :as act]
         '[softland.store.door.additions :as additions]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.ids :as ids])
(import '[java.util UUID] '[java.math BigDecimal BigInteger])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def lane (ids/lane-id asha (u 1)))
(def base {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
           :facts [{:e :n :k :t :v 1}]})
(defn ms [f] (let [t0 (System/nanoTime) got (f)] [(/ (- (System/nanoTime) t0) 1e6) got]))
(defn through [thing] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in {:who asha :verifier (u 40) :at 0}}))
(defn run [label make]
  (System/gc)
  (let [thing (make)
        [door-ms ready] (ms #(through thing))
        said (if (:could-not ready) (dissoc ready :appended) :appended)
        [gate-ms checked] (if (:could-not ready) [nil nil] (ms #(declaration/check (:thing ready))))]
    (println (format "T %-66s door %9.1f ms %s | gate's check %s" label door-ms (pr-str said)
                     (if gate-ms (format "%9.1f ms %s" gate-ms (if (contains? checked :ok) ":ok" (pr-str (:refuse checked)))) "-")))
    (flush)))
(dotimes [_ 200] (through base))

(run "based-on: 4,096 entries, each 1,520 doubles"
     #(assoc base :based-on (into {} (map (fn [i] [(u i) (mapv (fn [j] (- (/ (+ 1.0 i j) 3.0e300))) (range 1520))])) (range 4096))))
(run "based-on: one entry that holds 6,280,000 doubles"
     #(assoc base :based-on {:seen (mapv (fn [j] (- (/ (+ 1.0 j) 3.0e300))) (range 6280000))}))
(run "based-on: one entry, a set of 3,100,000 whole numbers of 7 digits"
     #(assoc base :based-on {:seen (into #{} (range 1000000 4100000))}))
(run "trailing-zeros: 446,000 decimals of a 1 and 64 zeros (a frame's worth)"
     #(assoc base :based-on {:seen (mapv (fn [_] (BigDecimal. (.pow BigInteger/TEN 64))) (range 446000))}))
(run "trailing-zeros: 8,300,000 such decimals (the bytes ceiling's worth)"
     #(assoc base :based-on {:seen (mapv (fn [_] (BigDecimal. (.pow BigInteger/TEN 64))) (range 8300000))}))
;; turned away: a frame of 29,884,416 bytes holds 14.9 million one-digit numbers, each two characters
(run "over thing-bytes, fits a frame: 14,900,000 one-digit numbers"
     #(assoc base :based-on {:seen (vec (repeat 14900000 7))}))
(run "over thing-bytes, fits a frame: 9,900,000 empty vectors"
     #(assoc base :based-on {:seen (vec (repeat 9900000 []))}))
(shutdown-agents)
```

</details>

<details><summary>b5.clj: another's :who; an id in a setting's value; a sign-in as of a later point</summary>

```clojure
(require '[softland.store.act :as act]
         '[softland.store.door.additions :as additions]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.digest :as digest]
         '[softland.store.door.ids :as ids])
(import '[java.util UUID])
(defn u [n] (UUID. 0 n))
(def asha :person.asha) (def zed :person.zed)
(def lane (ids/lane-id asha (u 1)))
(defn through [thing who at] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in {:who who :verifier (u 40) :at at}}))
(defn gate [ready] (let [c (declaration/check (:thing ready))] (if (contains? c :ok) :ok (:refuse c))))
(def hers {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
           :facts [{:e :note-17 :k :title :v "Groceries"}]})
;; Zed is signed in. He sends a thing that names Asha, her lane and her next pick.
(let [his (assoc hers :facts [{:e :x :k :y :v "anything"}])
      forged (through his zed 0)
      real (through hers asha 0)]
  (println "B1 Zed's thing under Asha's :who, lane and pick: door" (if (:could-not forged) (:could-not forged) :appended)
           "| a stray?" (pr-str (declaration/stray-reason (:thing forged)))
           "| the gate's check:" (gate forged)
           "| its act id is the id of Asha's own act:" (= (:act-id forged) (:act-id real) (ids/act-id asha lane (u 2)))
           "| one digest?" (= (:digest forged) (:digest real))
           "| Asha's own act, alone:" (gate real))
  (let [copy (through hers zed 0)]
    (println "   Zed sends Asha's act itself, bit for bit, before she does: gate's check" (gate copy)
             "| one id and one digest with hers?" (and (= (:act-id copy) (:act-id real)) (= (:digest copy) (:digest real))))))
(let [long-key (keyword (apply str (repeat 60000 "k")))
      x (assoc hers :place [:fixed-path] :facts [{:softland.store/setting {:name :marked-keys :value #{long-key}}}])
      row (assoc hers :facts [{:e :n :k long-key :v 1}])]
  (println "B2 a marked key of 60,000 letters, in a setting's value: door" (let [r (through x asha 0)] (if (:could-not r) (dissoc r :appended) :appended))
           "| gate's check:" (gate (through x asha 0))
           "| the same keyword as a row's key: door" (let [r (through row asha 0)] (if (:could-not r) (dissoc r :appended) :appended))))
(println "B3 a sign-in as of base point 999 on an act stamped at base point 1: door"
         (let [r (through hers asha 999)] (if (:could-not r) (:could-not r) [:appended (select-keys (:thing r) [:base-point :signed-in])]))
         "| gate's check:" (gate (through hers asha 999)))
(println "B4 Double/toString of 2e23 on this JVM" (System/getProperty "java.version") ":" (Double/toString 2e23)
         "| law 54's digest of an act that holds it:" (subs (digest/hex-of (assoc-in hers [:facts 0 :v] 2e23)) 0 12))
(shutdown-agents)
```

</details>

<details><summary>b6.clj: what the bytes ceiling lets through</summary>

```clojure
(require '[taoensso.nippy :as nippy]
         '[softland.store.door.additions :as additions]
         '[softland.store.door.ceilings :as ceilings]
         '[softland.store.door.ids :as ids]
         '[softland.store.door.text :as text])
(import '[java.util UUID])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def base {:version 1 :who asha :lane (ids/lane-id asha (u 1)) :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
           :facts [{:e :n :k :t :v 1}]})
(let [thing (assoc base :based-on {:seen (mapv (fn [j] (- (/ (+ 1.0 j) 3.0e300))) (range 6280000))})
      ready (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in {:who asha :verifier (u 40) :at 0}})]
  (println "Z the ceiling:" (:thing-bytes ceilings/ceilings) "| door:" (if (:could-not ready) (:could-not ready) :appended)
           "| bytes of the thing's one text:" (text/utf8-count (text/text (:thing ready)))
           "| bytes as the serialiser in Rama's jar writes it:" (alength ^bytes (nippy/freeze (:thing ready)))))
(shutdown-agents)
```

</details>
