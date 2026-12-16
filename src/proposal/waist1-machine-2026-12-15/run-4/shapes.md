# Every stored form, as it stands on Sid's answers

Written 15 December 2026 by the store track's first session (S1 of run 4),
from `proofs/LAWS.md` at its fifth pass, his answers of the second sitting
(`R3/sitting-2-answers.md`, cited Q n), his replies after run 3
(`R3/replies-after-run-3.md`, cited R n), and his rulings in
`src-store/README.md` (cited by day and entry). `R3` and `R2` are
`src/proposal/waist1-machine-2026-12-15/run-3` and `run-2`.

**Changed on 16 December 2026, after sitting 3**
(`src/proposal/waist1-machine-2026-12-15/run-5/sitting-3-answers.md`, cited
"3rd"): F1 is answered; `:based-on`, the sign-in outcome, the content digest
and the right to give are as his answers have them; and three lines follow
A2's first part (`run-5/A2-report.md` on `path2/act-door`). Each changed line
says so.

Every line is a session's. An answer is cited by its id and not retold.
`R2/shapes.md` stays as the page of what each form is **today** in the
code and of what each road cost; this page says only what the forms now
are. Nothing here is built.

"Edition 1" is the list of fields that the first kept act is written in:
number 1, made again (Q11, row 6). Whatever edition 1 accepts is kept for
good from act 1 on. A kind that edition 1 refuses for its form is added
later by a new list of fields, with edition 1 still read (law 6).

---

## At the top

### Forms with no answer that the first kept act needs

**None.** Every form that act 1 and the acts after it write was put to
Sid and answered: the place (Q2), what an act stands on (Q1), the three
states of a row (Q11 row 1), the list of fields (Q11 row 6), the owner
state (Q11 row 3), the permission (Q11 rows 4 and 5), the act id and its
digest (Q9), the signature (Q10), the base point (Q11 row 2), the lane's
id (Q16 line 5), the agent's id (R1), the item's id (R2), the door's
fifth stamp (Q8).

What is left inside those forms is how they are written: field names, how
a value is tagged, the order of a list. That is a session's (CLAUDE.md:
"names and shapes inside the code are yours"), and every such line that
fixes bytes kept for good is in the third list below, each his to stop.

### Laws that cannot be stated on the forms as written

Three findings. The first sits on act 1's road. None holds brief A: the
act's form holds each road, and each is a rule of the gate or a wording
of the laws.

**F1. How the base's first owner gets into the base's line (laws 1, 4, 8,
16, 23, 32, 55, 56, 57).** The core begins the base from a state that is
given (`State.base3`, Core.lean:2381): her ownership, the base's owner
state, her key. It never judges an act that makes them. The store has to
keep that state as acts in the base's depot: a second run of the gates
gives the same tables from the depots alone (law 4), and anything from
outside that a verdict needs enters as a fact sealed into a line
(law 8), so the first owner and her key cannot be a setting of the
deployment. Those acts sit on the base's fixed path (her seat and the
owner state) and in her own record (her key): two places, so two acts
(law 57). The laws then leave each act without a sender who may send it:

- `:system` holds nothing and never writes a fact into a part (law 23),
  and every act on the base's fixed path is signed (law 32), which
  `:system` cannot do. The ledger marks `:system` sending an unsigned act
  on a fixed path as a fault (K129).
- Only a person adds a key for herself, her first "by signing in"
  (law 56). The first owner is excepted from signing in only for being
  seated (law 16).
- The first owner state of a lane is started by its making act (law 55).
  The base has no making act: it is given (law 23).

The roads:

- **(a)** `:system` sends the base's first act unsigned, seating her and
  recording her key. Laws 23 and 32 each gain a line that excepts it.
  Cost: a key she does not hold (a typo at deploy, a wrong file) seats an
  owner nobody can act as, and nothing at deploy finds out.
- **(b)** She sends two acts herself. First her key, in her record of the
  base: unsigned, as law 32 already excepts her first key. Then her seat
  and the base's first owner state, on the base's fixed path, signed with
  that key. Law 32 needs no exception. Laws 16 and 56 gain "the first
  owner adds her first key at deploy, without signing in", and law 23
  says that her second act starts the base's first owner state. Cost: she
  holds her key at deploy and signs the second act herself.
- In both, the base's id is a fixed id of the code, made like a lane's
  id from `:system`'s name and a fixed pick (law 23: "the name the
  software writes under"), so that every gate knows the base without a
  read.

**Answered on 16 December: road (b)** (3rd B; his words: "road b"). Laws 16,
23, 31 and 56 hold it at the sixth pass. Until the base's policy holds a
sign-in way, her acts in the base carry the sign-in outcome of section 3
with `:deploy` as its verifier; the gate takes it only in the base, only
from the first owner, and only until the policy has ever held a sign-in
way: once one is added, `:deploy` is refused for good. The setup step makes her person id and her
keys, a spare among them by default.

**Position, as it was put: (b).** Every act on a fixed path stays signed, `:system` sends
nothing, and deploy proves that she holds the key the base is rooted in.
This needs his word before act 1 is kept, not before brief A: brief A
builds the form, the id functions and the signature check, which hold
either road; the rule for the base's first acts is brief H's and the core's
(the core's third edition, run 4, should judge them, not start from a
given state).

**F2. Law 57's fourth place says "one person's keys"; more than her keys
sits there.** Law 60's record of whose agent an agent is is "a fact of
the base that only that person sets", the owners' leave for her new first
key (law 56, Q14) is about her, and the core puts both there, with a
person's right to make lanes (`Sits.person`, Core.lean:526; `Table.v3`).
Law 57 names no other place in the base for them. On the form: the fourth
kind of place names the person and not "keys" (section 1), so its bytes
hold whichever wording lands. A wording for the next pass of the laws:
"one person's record". **Landed in the sixth pass** (law 57).

**F3. Law 31 says the sign-in outcome is "person id, which verifier, base
point". For an agent's act there is no person in it.** The door stamps no
person behind an agent: the gate reads whose agent it is from the base
(law 60, Q5's turn; `R2/shapes.md` §2a, form B, refused because the gate
would believe a door's word). On the form: the outcome names the party
who signed in (section 3). A wording for the next pass: "the id of who
signed in". **Landed in the sixth pass** (law 31).

### Forms that wait by their nature

Edition 1 carries none of these. An act that carries one is refused for
its form, and a later list of fields adds it.

- **What the core stamps as a cause** (laws 42, 44, 45; K024, K039). No
  stored reaction runs before the interpreters are merged (section L). A
  person's act carries no cause (law 42), so edition 1 has no cause
  field.
- **Stored code**: a lane's stored rule (law 13), a global rule (law 9), a
  sign-in way as code run at the door (law 30), a release (law 45, K216).
  Each waits for the interpreters (lock 1; section L, "the exact
  operations"). Until then law 39's default on a stale write is held in
  the code, as the law says, and a sign-in way is a piece of the policy
  that names a way the runtime holds (section 6).
- **Where bytes beside the line are stored** (laws 46, 47; K042). No
  upload is on the road to act 1 (K230). Edition 1 has no hold and no row
  that names bytes.
- **The email vault** (law 48). It sits beside the lines and is not a
  form of a line. No brief builds it; the act that erases an entry is an
  act on the base's line that only takes away, added with it.
- **The number of tasks** (answer 9; K044). Not a form of a record, and
  the one door here that Rama cannot reopen. **His number is 32** (3rd
  C1), as a setting of the launch.
- **The size of one act as a number of the base or of a lane** (laws 9,
  50; 3rd lines 3 and 5), and **the place that lets someone who is not an
  owner give to everyone** (law 24; 3rd line 7). Both are due before a
  second person: `run-5/later.md`.

### A session's lines inside a form, each his to stop

1. **The kind of id goes into its hash.** Four ids are hashes: an act's
   (sender, lane, pick), a lane's (maker, pick), an agent's (person,
   pick), an item's (act id, index). A lane's and an agent's take the same
   two inputs, so without more, the lane Asha makes with pick p and the
   agent she records with pick p have one id. Each hash also takes a word
   for its kind, so an id of one kind is never an id of another (the note
   for brief A in `R3/replies-after-run-3.md`).
2. **A row is an item.** Law 54 gives "each item that an act starts" an id
   from the act's id and its index, and the core holds a row as an item
   (`Kind.row`). So a row's id is that hash too, and `:replaces` and
   `:based-on` name a row by it. Today a row's id is the pair
   `[act-id index]`, which R2 says is never written as an id.
3. **One order for what an act starts.** Everything an act starts, rows
   and other items, is one list, `:facts` (his word for the list, 6 Oct,
   entry 6). An item's index is its place in that list. What an act ends
   is a list of its own, `:ends`: under the three states a fact with no
   value no longer means an end (Q11 row 1).
4. **Two digests, for two jobs.** Law 54's digest is of what was sent: it
   tells a resend from another thing under the same id. A second digest is
   of what an act does (its content): it is what a voice agrees to
   (law 53) and what a permission for one exact act covers (law 29). The
   content digest covers the list of fields' number, the place, `:facts`
   and `:ends`, and not the sender, the pick, the lane, `:stands-on` or
   `:based-on`. Two of those are forced: the act a voice lets through
   names the voice in `:stands-on` (law 59), so a content that held
   `:stands-on` could never be agreed to; and a voice counts for that act
   "whoever sends that act" (Q13), so the content cannot hold the sender.
   The other three are a session's: the pick and the lane go with the
   sender; `:based-on` is what she had seen, which the code does not check
   (law 39). The core holds `basedOn` inside a row's content today, and
   `R3/next-edition.md` asks it to take it out or say so; this line takes
   it out.
5. **The content digest is 32 bytes.** Ids are 16 bytes (Q9): to take
   another's id one needs a second sender and pick for it, about 2^122
   tries. A content digest is chosen by whoever proposes the content, who
   could make two contents with one digest and get a voice for the
   harmless one: at 16 bytes that is about 2^64 tries. At 32, 2^128.
6. **Law 54's digest leaves out the signature and its key.** The
   signature signs that digest (Q10), so it cannot be inside it; and the
   same act signed again with another of her keys is the same act sent
   again (`R3/next-edition.md`: today's core calls it another thing).
7. **The making act's own pick makes the lane's id.** The lane's id is the
   hash of the kind word for a lane, its sender and the making act's pick.
   No second pick rides on the act.
8. **The sign-in outcome names the party who signed in** (F3), and
   `:verifier` is the id of a piece of the base's policy, the sign-in way.
   Until sign-in ways are stored code, that piece names a way the runtime
   holds (section 6). The act keeps its sender's `:who` and the outcome's
   party apart, since each has its own writer; a thing in which they
   differ is a stray, answered under no id (A2's first part, N5). For an
   act sent at deploy the verifier is the word `:deploy` (3rd B).
9. **A run's id is made as an agent's.** The core models an outside run as
   an agent (`Party.agent`, Core.lean:92). R1 is said of agents only.
10. **Ed25519 is the one scheme of the first edition.** Q10 left which one;
    the JDK has it. The scheme is a value of the key (Q10), so a later
    edition adds another and every kept signature stays checkable.
11. **An id is written as a UUID**: the first 16 bytes of SHA-256, with
    the UUID's version and variant bits set, which keeps 122 bits of the
    hash. Today's ids are UUIDs, and Rama and Clojure carry them as they
    are.
12. **The payload of each kind** in section 6: its field names and how a
    value is tagged. The content of each is the law's or his answer's; the
    names are a session's.

### Fields the judge reads that the stored act does not keep

Held against `Act` of the core's edition 2 (`proofs/Machine/Core.lean`
at `d7a609cc`, lines 392 to 425), field by field in section 1's last
table.

- **`cause`**: edition 1 has no cause field (above), so every act of
  edition 1 has the core's `none`, and a cause is refused for its form.
  The core reads it only for a stored reaction's act.
- **`Body.row`'s `digest`**: edition 1 has no row that names bytes
  (above), so every row of edition 1 has the core's `none`.

Every other field the core reads is kept: in what she sent, beside it, or
in the door's stamps. Run 4's stage 6 holds edition 3's new fields against
the same table.

---

## 1. The act, as she sends it

Edition 1's fields. Each is hers, and law 54's digest covers each.

| Field | Form | Laws | Answer | Brief |
|---|---|---|---|---|
| `:version` | `1` | 5, 6 | Q11 row 6 | A |
| `:who` | the sender: a person, an agent, a run or `:system`; never a stored reaction in edition 1 | 23, 24, 25, 42, 60 | 2 Dec, entry 2; R1 (an agent's id); line 9 above | A |
| `:lane` | the lane's id, 16 bytes; the partition key of both depots | 34, 54, 55 | Q9 (not inside the act id); Q16 line 5 | A |
| `:pick` | 16 bytes she chooses; the same act sent again carries the same pick | 54 | Q9 | A |
| `:place` | one of four kinds, one field: a part of the lane, the lane's fixed path, and in the base also the base's policy or one person's record | 7, 34, 36, 56, 57 | Q2; F2 | A |
| `:stands-on` | a list of item ids, each once: the permission or hand it uses, her ownership, the owner state it was written against, the voices it counts | 17, 53, 59 | Q1 | A (the form); H (the verdict) |
| `:based-on` | a map from a 16-byte id to a whole number from 0 up to 2^62 − 1, at most 4,096 entries, and nothing else. What an id names and what a number counts is the tool's; the code holds it against nothing | 39, 49 | 6 Oct, entries 11 and 12; list 3 (L11); 3rd line 2 | A |
| `:facts` | what the act starts, in order: rows and other items (section 6) | 26, 34, 38, 54 | 6 Oct, entry 6; Q11 rows 1, 3, 4, 5; R2 | A (each kind's form); H (the verdict) |
| `:ends` | a list of item ids that the act ends by name | 17, 26, 28, 56 | his rulings of 26 to 28 Nov, entries 1, 4, 5 | A |

- `:permission`, one id, is gone: `:stands-on` holds what an act stands
  on (Q1). An act that carries `:permission` is refused for its form.
- An act may leave `:based-on` and `:ends` out; each is then empty. Every
  other field is required.
- A lane's id, an agent's id and an item's id are sections 4 and 6.
- **The place, as a value** (line 12): `[:part <id>]`, `[:fixed-path]`,
  `[:policy]`, `[:person <person id>]`. A part's id is an id as an
  entity's is: a readable keyword or a UUID (6 Oct, entry 9; 28 Nov,
  entry 1). The last two are valid only in the base. Whether the place is
  the right one for what the act starts is the gate's (law 57), not the
  form's.

**Example** (a write into the part `:notes` that replaces an earlier row,
standing on her permission there):

```clojure
{:version    1
 :who        :person.3f2a…
 :lane       #uuid "51c0…"
 :pick       #uuid "c2d0…"
 :place      [:part :notes]
 :stands-on  [#uuid "9c11…"]
 :based-on   {#uuid "a7e4…" 41}
 :facts      [{:e :note-17 :k :title :v "Groceries, Friday"
               :replaces #uuid "a7e4…"}]}
```

**Each field of the core's `Act` (edition 2), and what keeps it.**

| Core field | Stored |
|---|---|
| `id` (`.picked sender lane value`) | `:who`, `:lane`, `:pick`; and the door's `:act-id`, their hash (section 4) |
| `id` (`.caused sender cause`) | none in edition 1 (a cause waits) |
| `sender.who` | `:who`, which the gate holds equal to `:signed-in`'s party (line 8) |
| `sender.verifier` | `:signed-in` `:verifier` (section 3) |
| `sender.signedAt` | `:signed-in` `:at` (section 3) |
| `sender.key` | `:signature` `:key`, beside the act (section 2) |
| `place` | `:place` |
| `stamp.base` | `:base-point` (section 3) |
| `stamp.edition` | `:rules-edition` (section 3) |
| `stamp.time` | `:door-time` (section 3) |
| `starts` | `:facts`; each start's `id` is the hash of `:act-id` and its index, made and not stored (section 4) |
| `starts[i].kind`, `holder`, `payload` | the entry's kind and payload (section 6); a row's holder is the sender |
| `starts[i].slot` | a row's `:e` and `:k`; a setting's or a piece's name (section 6) |
| `starts[i].src`, `hangs` | a permission's `:from`, and its kind, given or lent (section 6) |
| `starts[i].replaces` | a row's `:replaces`; for an owner state, the owner state named in `:stands-on` (law 59) |
| `Body.row` `basedOn` | `:based-on`, kept for the act whole and not per row |
| `Body.row` `digest` | none in edition 1 (bytes wait) |
| `ends` | `:ends` |
| `standsOn` | `:stands-on` |
| `cause` | none in edition 1 (a cause waits) |
| `Act.sent` (what the line compares) | law 54's digest, in the record of act ids (sections 5 and 7) |

## 2. What rides beside her act

| On the record | Form | Laws | Answer | Brief |
|---|---|---|---|---|
| `:signature` | where signatures are on: `{:key <key id> :bytes <…>}`. It signs law 54's digest. The scheme is the key's value, not the signature's | 32, 33, 54 | Q10; lines 6 and 10 | A (the check, a pure function); H (when it is asked, and against which key) |

- It is hers and outside the digest (line 6). Several keys are one voice
  (law 33): `:key` says which.
- Where signatures are on: every act on the fixed path of the base, and of
  a lane that opted in by T; every act on a person's record, her first
  key apart (law 32, Q2). The gate checks it against the key the base
  holds at the point the act is judged at, never on a door's word
  (law 32).

## 3. What the door stamps

Five things, before the depot (law 5; Q8). Nothing else, and nothing she
sent is changed.

| Stamp | Form | Laws | Answer | Brief |
|---|---|---|---|---|
| `:act-id` | 16 bytes: the hash of `:who`, `:lane`, `:pick` (section 4) | 5, 54 | Q9 | A |
| `:door-time` | a whole number, the door's clock in milliseconds | 5, 21, 58 | 13 Oct, entry 1; 14 Oct, entries 3, 4 | A |
| `:rules-edition` | a whole number; only one every gate holds (K030) | 5, 6 | lock 2 | A (the stamp); H (the editions) |
| `:base-point` | a whole number: how many of the base's taken acts changed its policy or a person's record. Only a point the lane's own task already holds | 5, 7, 36 | Q11 row 2; lock 2 | A (the stamp, from a function it is given); H (the function) |
| `:signed-in` | `{:who <party> :verifier <item id, or :deploy> :at <base point>}`: who signed in, through which sign-in way, as of which point; `:deploy` for an act sent at deploy, before the base holds a sign-in way. No token and no email | 23, 30, 31 | lock 6; Q8; F3; 3rd B | A (the stamp, from its caller); the runtime and Auth (the sign-in); H (when `:deploy` is good) |

"A base point that exists" is read as one that the lane's own task holds,
so that no gate needs a point it does not have (`R2/shapes.md` §2, a
session's line that stands). That the stamp costs no extra hop is
unverified (section L); brief H shows it.

## 4. The ids

| Id | Made from | Checked | Laws | Answer | Brief |
|---|---|---|---|---|---|
| An act's | the word for an act, its sender, its lane, her pick | by the gate, against the sender and the lane the act lands in | 54 | Q9 | A (the function and its check); H (the call) |
| A lane's | the word for a lane, its maker, the making act's pick | by the gate, at the making act | 54, 55 | Q16 line 5; line 7 | A; H |
| An agent's | the word for an agent, its person, her pick | by the gate, when she records the agent as hers: a record under an id not made from her is refused | 54, 60 | R1 | A; H |
| An item's | the word for an item, the act's id, the item's index in `:facts` | made by the gate as it takes the act; never sent | 26, 54, 59 | R2; line 2 | A (the function); H |

- Each is 16 bytes, one hash, opaque: it shows no sender and no position
  (law 54). The bytes: line 11. The kind word: line 1.
- The same act sent again gives the same ids, items included (R2).
- An agent's record carries her pick, so that the gate can make the hash
  again (section 6).
- Every id of the items an act starts is known to its sender before she
  sends it, since the act's id is. So an owner act can name in its new
  owner state the ownership it starts in the same act (law 17).
- The base's id: F1.
- A person's id stays as the runtime makes it today: opaque (9 Oct), and
  not a hash of these.

## 5. The two digests

| Digest | Of | Kept | Laws | Answer | Brief |
|---|---|---|---|---|---|
| What was sent | every field of section 1, in the one text the store has for a thing. Not the signature, not its key, not a stamp of the door | beside the act's id in the line's record of ids (section 7); rebuilt | 54 | Q9; line 6 | A |
| The content | `:version`, `:place`, `:facts`, `:ends`, with an item of the act's own written by its place in the act and not by its id. Not `:who`, `:pick`, `:lane`, `:stands-on`, `:based-on` | inside what holds it, for good: a voice's `:agrees-to`, a permission's cover of one exact act | 29, 53 | Q11 row 4 (the cover); Q13 (any sender); lines 4, 5; 3rd line 4 | A |

Both are SHA-256 over the UTF-8 of the one text (`door/text.clj`). The
first is the whole 32 bytes, as today. The content digest is the whole 32
bytes (line 5).

## 6. What an act starts: the kinds of edition 1

Each is an entry of `:facts`. A row is `{:e :k …}` with a plain key. Any
other kind is an entry under one of the store's own keys, whose value is
its payload. The kinds and where each sits are the core's `Table.v3`.
What starts and ends each is the gate's (brief H): the table says only the
payload.

| Kind | Sits | Payload | Laws | Answer | Brief |
|---|---|---|---|---|---|
| Row | a part | `{:e <id> :k <key> :v <value>}`, or in place of `:v` the slot `:is :hide` or `:is :inherit`. A fact with neither, or with both, is refused. `:replaces <row id>` is optional | 34, 38, 39 | 6 Oct, entry 6; Q11 row 1 | A |
| Permission, given or lent | a part | `{:holder <party, or everyone, or everyone signed in> :covers <cover> :see :write :give :from <permission id>}`. Given or lent is the kind. A cover is one value: `[:part <id>]` by default, or `[:exact <part id> <content digest>]`. `:give` passes a right to a named party, for good; a permission whose holder is everyone is started only by an owner (the gate's rule), and the place that lets someone else publish waits for a later list of fields | 24, 25, 26, 28, 29 | Q11 rows 4, 5; 26 to 28 Nov, entries 1, 3, 4, 5, 7; 20 and 21 Nov, entry 5; 3rd line 7 | A |
| Narrowing | a part | `{:of <permission id> :to {:covers :see :write :give}}`: the right left. The permission keeps its id | 25, 26 | Q11 row 5 | A |
| Ownership | the fixed path | `{:person <id>}`; started only inside an owner act or a making act | 17, 18, 28 | lock 3; call 1 | A |
| Owner state | the fixed path | `{:seats [{:ownership <id> :person <id> :weight n}…] :T n :counting :weights :timer <nil, or set time> :signatures <bool> :voice {:dies-with-state true :taken-back true :lent false} :stops-clock :any-taken-act-on-the-fixed-path}`; the state it was written against is in `:stands-on` | 17, 18, 21, 53, 59 | Q11 row 3; Q4; Q16 line 6; call 1 | A |
| The lane's "open" | the fixed path | `{}` and the lane's settings, if the making act says them. Ending it by T is the close; the base has none | 20, 55 | answer 6; Q6; Q15 | A |
| Voice | the fixed path | `{:agrees-to <content digest> :under <owner state id>}`; ending it is taking it back. It says nothing of what kind of act it is for: a closed lane takes any voice | 20, 53 | answer 1; Q13; Q16 line 6; 3rd line 6 | A |
| Challenge | the fixed path | `{:against <ownership id>}` | 21 | answer 2; K032 | A |
| "I am here" | the fixed path | `{}` | 21 | answer 2 | A |
| Setting | a part, or the fixed path | `{:name <keyword> :value <value>}`; a slot by name. A keyword in the value is held to the length of an id (A2's first part) | 17, 36, 52 | — (law 36's controls; today's depot, builds-on and marked keys become settings by name) | A |
| Limit | a part | `{:counts <what> :at-most n}`; by default it counts items started (K218, K228, K258). Edition 1 has that one word; a size of one act is a further word, in a later list of fields | 43, 50 | call 7; 3rd line 5 | A |
| A piece of the policy | the base's policy | `{:piece <name> :value <value>}`; a slot by name. Pieces of edition 1: a cap, the longest chain of lends, who may make a lane, the pace of making lanes, the door's distances, a sign-in way. A sign-in way's value names a way the runtime holds, until ways are stored code. A keyword in the value is held to the length of an id (A2's first part) | 9, 22, 30, 44, 49, 50, 55, 58 | answers 4, 6; Q16 lines 3, 4 | A |
| Hand | the base's policy | `{:holder <party> :piece <name>}` | 22, 52 | answer 4; Q3; Q16 line 4 | A |
| Key | a person's record | `{:public <bytes> :scheme :ed25519}`; a key of small order is no key (A2's first part, N7) | 32, 33, 56 | answer 4; Q10; Q14; line 10 | A |
| Leave for a new first key | a person's record | `{}`; started by the base's owners by T | 56 | Q14 | A |
| Whose agent | a person's record | `{:agent <agent id> :pick <16 bytes>}` | 3, 60 | Q5; R1; R3 | A |
| A right to make lanes | a person's record | `{:holder <party>}`, and `:from <right id>` when it is her lend of her own right to her agent; it is what her agent's draft stands on (Q6) | 3, 52, 55 | answer 6; Q6 | A |

- **Refused for their form in edition 1** (they wait): a stored rule, a
  global rule, a release, a hold on bytes, a row that names bytes, a
  cause.
- **Today's `:softland.store/who-may-read-acts`** lets a lane name who
  reads its acts whole. Law 40 lets only the sender, the lane's owners and
  the person whose agent sent it read a refused act. It is carried into
  edition 1 only as a setting that law 40 bounds; brief H holds it there.
- **The store's own keys** are keywords of the namespace `softland.store`
  (28 Nov, entry 1). A plain key in that namespace is refused.

## 7. The depot's record, whole

```clojure
{;; hers, under law 54's digest
 :version 1 :who :person.3f2a… :lane #uuid "51c0…" :pick #uuid "c2d0…"
 :place [:part :notes] :stands-on [#uuid "9c11…"]
 :facts [{:e :note-17 :k :title :v "Groceries"}]
 ;; hers, beside it, where signatures are on
 :signature {:key #uuid "7a1e…" :bytes "…"}
 ;; the door's
 :act-id #uuid "8f1c…" :door-time 1797300000123
 :rules-edition 3 :base-point 4812
 :signed-in {:who :person.3f2a… :verifier #uuid "0b7d…" :at 4790}}
```

Two depots, each placed by the lane (7 Oct, entry 1; 13 Oct, entries 3
and 5; answer 10). An act from a sender who may not act is written to the
depot and refused by a gate (12 Oct, entry 7). Only a door appends
(law 58).

## 8. What is rebuilt: the tables

A second run of the gates over the depots gives every table (law 4), so no
table is a door that opens one way. Their forms are brief H's, and
`R2/shapes.md` §§5, 6 and 11 hold the proposals of run 2. What these
answers change in them:

- **The record of act ids**: key lane and act id; value law 54's digest,
  the verdict and its word, the position in the line. A refused act uses
  up its id (K023).
- **Items, started and ended**: keyed by lane and the item's 16-byte id
  (R2). A permission's row keeps who gave it, the id it was given from and
  the id it is lent from (Q11 row 4; law 26), which the gate writes from
  the act.
- **Each task's copy of the base**, by base point (answer 11): the policy's
  pieces and hands; each person's sign-in standing, keys, leave, agents
  and rights to make lanes (laws 3, 60).

## 9. Every law that speaks of a form

"Yes" is: the law can be stated on the forms of this page as written.

| Law | Speaks of | Stated? |
|---|---|---|
| 1 | the line only grows | Yes |
| 2 | judged once, kept taken or refused | Yes; a refused act uses its id (K023) |
| 3 | what a verdict reads of the base | Yes: the base point and each task's copy; whose agent (law 60) |
| 4 | a second run | Yes, but for the base's first acts: F1 |
| 5 | the five stamps; `:version` | Yes |
| 7 | what a base point counts; points per place | Yes |
| 8 | what comes from outside enters a line | Yes, but for the base's first owner: F1 |
| 13 | a rule refuses only | Waits: no stored rule in edition 1 |
| 15 | a call out is an intent on a line | Yes: an intent is a row (K056) |
| 16 | an owner signed in first; a key when seated | Not for the base's first owner: F1 |
| 17 | the owner act; the owner state | Yes |
| 18 | after-state; one seat per person | Yes |
| 20 | the close; a closed lane | Yes |
| 21 | the timer, challenge, "I am here", the clock | Yes |
| 22 | the policy by T; a hand | Yes |
| 23 | the first owner named at deploy; `:system` | Not as written: F1 |
| 24, 25 | give and lend; lends narrow and fall | Yes |
| 26 | a permission's id, giver, given from, lent from; narrowing | Yes |
| 28 | who ends a permission | Yes |
| 29 | see and write per part; a cover is one value | Yes, with the content digest (line 4) |
| 30 | a sign-in way | Yes as a piece of the policy; as stored code it waits |
| 31 | the sign-in outcome | Not for an agent as written: F3 |
| 32 | signatures | Yes, but for the base's first acts: F1 |
| 33 | several keys, one voice | Yes |
| 34 | `[lane part entity key]` | Yes |
| 36 | lane-wide numbers per part or hidden; four places | Yes |
| 38 | three states of a row | Yes |
| 39 | `:replaces`; `:based-on` kept, not checked | Yes |
| 40 | who reads a refused act | Yes; bounds today's who-may-read-acts (section 6) |
| 42 | a cause | Waits |
| 43 | one count; whose it is | Yes: the item's root, which the gate writes |
| 44 | the longest chains | Yes for lends (a piece); for causes it waits |
| 45 | a release | Waits |
| 46, 47 | bytes beside the line; their hold | Wait |
| 48 | the email vault | Waits; not a form of a line |
| 49 | ceilings before the depot | Yes |
| 50 | a lane's limit under the base's cap | Yes |
| 52 | which owner powers take T | Yes: a rule of the gate, on these forms |
| 53 | voices | Yes, with the content digest (line 4) |
| 54 | the ids and the digest | Yes |
| 55 | making a lane; drafts | Yes |
| 56 | keys and the leave | Yes, but for the base's first owner: F1 |
| 57 | one place | Yes, but the fourth place holds more than keys: F2 |
| 58 | what a door is assumed to do | Yes: the stamps and the policy's distances |
| 59 | what an act stands on; one refusal | Yes |
| 60 | whose agent; an agent's id | Yes; its fact sits in her record: F2 |

## 10. Against `R2/shapes.md`

Each of its open forms (§16) and where it now stands.

| `R2` | Now |
|---|---|
| 1. The place, 1a | Q2: one field, four kinds (section 1) |
| 2. The three states, 1b | Q11 row 1: a slot (section 6) |
| 3. The signature, 1d | Q10: beside, says which key, scheme a value of the key (section 2) |
| 4. Whose agent, 2a | Q5 turned, R1: a fact of the base under an id made from her (sections 4, 6) |
| 5. What a base point counts, 2b | Q11 row 2 (section 3) |
| 6. The cause, §3 | waits (K024) |
| 7. The owner state, §8 | Q11 row 3, with Q4 and Q16 line 6 (section 6) |
| 8. A permission, §9 | Q11 rows 4 and 5 (section 6) |
| 9. Bytes beside the line, §12 | waits (K042) |
| 10. The act id, §14 | Q9 (section 4) |
| 11. The number of tasks, §15 | answer 9: brief H measures; one number before launch |
| Edition 2 or 1 made again | Q11 row 6: 1 made again |
| What the act stands on, 1e | Q1: a list (section 1) |
| The id of an item, of a lane, of an agent | R2, Q16 line 5, R1 (section 4) |
| Law 5's four stamps and law 31's fifth | Q8: five (section 3) |
