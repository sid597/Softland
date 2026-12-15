# Every stored shape, and what an act carries

> **Superseded for the forms by [run-4/shapes.md](../run-4/shapes.md)**, which holds every stored form as it stands on Sid's answers (sitting 2 and his replies after run 3). This page stays as the record of what each form was in the code on 15 December and what each road cost.

Written 15 December 2026 by the session that reconciled the build spec with
the laws (run 2). For Sid to read once. Every line is a session's. Nothing
here is decided by being written here, and nothing is built on an open form.
"The laws" are `proofs/LAWS.md` at its third pass (`a1bb6a51`). His rulings
are cited from `src-store/README.md` by day and entry.

## How to read it

Each shape has four parts: what it is on `main` **today**, what **the laws
ask**, its **standing**, and an **example**. The standing is one of three:

- **his ruling**, with the ruling named;
- **a session's proposal**: a form exists, he has not been asked, and it can
  be turned;
- **open**: no ruling gives it. Every form is shown with its cost. One is
  recommended, and none is picked.

A field name that is not in one of his rulings is a placeholder.

**Four kinds of stored thing. They differ in what a change costs later.**

| Kind | What it is | A change later costs |
|---|---|---|
| Kept for good | the record in a depot: the act, and what the door adds (2 Dec, entry 1: the logs are kept for good) | hard. An id that other acts cite, and bytes under a signature, cannot be changed at all |
| Rebuilt | every table. A second run of the gates over the depots gives the same tables (law 4; 13 Oct, the aim) | a second run. No table is a one-way door |
| Beside the lines | bytes that a writer put beside the line, and the email vault. They can be erased (laws 46 to 48) | their own |
| Fixed by Rama | the number of tasks | cannot be changed after launch |

**One-way doors** are marked ⛔. There are two that the laws name: the bytes
of an act id (section 14) and the number of tasks (section 15). Sections 1
to 4 are all "kept for good"; the fields in them that cannot be turned at
all are marked too.

Section 16 is the list of what is his to answer, in one place.

---

## 1. The act, as its sender sends it

**Today** (six fields, and a fact of four slots):

```clojure
{:version    1
 :who        :person.3f2a…                 ; a person, an agent, a run, or :system
 :lane       #uuid "…51"
 :permission #uuid "…9c"                   ; the give she acts under; can be absent
 :based-on   {[[#uuid "…51" #uuid "…a7"] 0] 41}   ; what she had seen; can be absent
 :facts      [{:e :note-17 :k :title :v "Groceries"}]}
```

**Standing of today's form: his rulings.** The fact's slots
`{:e :k :v :replaces}` (6 Oct, entry 6). `:based-on` as a map from a fact id
to a stamp she carried (6 Oct, entries 11 and 12; 14 Oct, entry 2). The
permission as the id of a give (26 to 28 Nov, entry 1). The kind of party in
`:who`, and a run as a who (26 to 28 Nov, entry 2; 2 Dec, entry 2). A fact's
key as an id (28 Nov, entry 1). No `:session` and no `:because-of` (2 Dec,
entries 2 and 3). Two things in it are a session's: the count of six, and
that `:version` names only the list of fields (2 Dec, entry 6; law 5 says
the same).

**The laws ask more of it.** Four of the asks need a new form (1a to 1d),
and each of those is open. The others change no field (1e).

### 1a. The place of the act: open

- **The laws ask.** An act has one place: one part of its lane, or the fixed
  path (law 57). A fact sits at `[lane part entity key]` (law 34). Today an
  act names a lane and no part.
- **Failed at step 0.** He answered "one act, one part". "Or the fixed path"
  was not in the question (`check-laws-v3.md`, law 57). Law 7 already gives
  the fixed path a clock of its own.

| Form | What it is | What it costs |
|---|---|---|
| A | A seventh field that every act carries: a part's id, or one reserved word for the fixed path | Every sender says it. A wrong place is refused with a clear word |
| B | A seventh field only on acts in a part. An act with none is on the fixed path | Absence means something, for good. An act that forgot its part is refused on the fixed path, with a word about owners |
| C | No field. The part rides in every fact, and the gate refuses an act whose facts name two parts | The part is repeated in each fact. "One act, one part" is then a refusal and not a shape |
| D | No field. The place is the part of the permission the act stands on | One id does two jobs, authority and place. An owner holds every part, so her write would not say where it goes |

Recommended: A. With it, a lane that has one audience uses one part, and that
part is a value like any other, not an absence.

### 1b. The three states of a row: open

- **The laws ask.** A fact row is a value, a hide or an inherit (law 38,
  lock 8). Today a fact with a value is a value and a fact with none is a
  retract. That a missing value means retract was "kept from today's code,
  not decided" (6 Oct, entry 6).

| Form | What it is | What it costs |
|---|---|---|
| A | A fifth slot that says `hide` or `inherit`. A fact with a value and no such slot is a value. A fact with neither is refused | A fifth slot in his form of 6 October |
| B | A fact with no value is a hide, as a retract is today. A fifth slot marks an inherit | A missing value means something, for good |
| C | Two reserved values stand for hide and inherit | A value that nobody can write as a value |

Recommended: A.

### 1c. Bytes beside the line: open

A row that names bytes carries their salted digest and not the bytes
(law 46). How such a row is told from a row whose value is a string is part
of section 12.

### 1d. The signature: open

- **The laws ask.** Where signatures are on, every act on the fixed path is
  signed, and fixed code checks the signature against the key the base holds
  (law 32). Today no act is signed (19 Nov).
- **What is signed.** The digest of what she sent, the same digest the line
  keeps beside the act id (law 54). One digest serves both, since both mean
  "these are the bytes she sent".

| Form | What it is | What it costs |
|---|---|---|
| A | Beside the act on the record, as the door's stamps are: which key, and the signature | A second thing beside the act that the sender made |
| B | An eighth field of the act | A signature cannot cover the field that holds it, so the digest needs an exception |

Recommended: A. ⛔ The scheme and the bytes under the signature cannot be
turned for acts already kept: every kept signature has to stay checkable
(law 6). No scheme is chosen. Brief A names Ed25519 as its default input,
since the JDK has it.

### 1e. What stays, and what is only code

| Ask of the laws | Standing | What changes |
|---|---|---|
| `:replaces` is optional, names one row of its cell and needs see (law 39) | his ruling (6 Oct, entry 6; lock 10) | Nothing in the form |
| `:based-on` is kept on every act and the code does not check it (law 39) | his ruling (list 3, L11) | Today its form, its count and the length of a lane id in it can each get an act refused. Only a ceiling of the code may bound it (law 49) |
| A person's act carries no cause (law 42) | his ruling (2 Dec, entry 3) | Nothing |
| `:version` names only the list of fields (law 5) | a session's pick of 2 Dec, in law 5 as a stated line | It becomes 2 if 1a or 1b adds a field or a slot |
| The id an act stands on | a session's proposal | It stays one id, `:permission`: a right, or an ownership. Today two kinds of act arrive with none. Under the laws an act that ends a permission stands on what lets its sender end it (law 28), and the system's act that writes limits is retired (section K) |
| The new things an act can say: a voice, a challenge, an "I am here", the owner act, the close, a rule, a limit, a setting, a hold on bytes, a signing key | a session's proposal | Each is a fact under one of the store's own keys, as a permission is today. A new kind adds a key of the store and no field of the act |

**Example, if the recommended forms were taken** (a write into the part
`:notes` that replaces an earlier row):

```clojure
{:version    2
 :who        :person.3f2a…
 :lane       #uuid "…51"
 :place      :notes
 :permission #uuid "…9c"
 :facts      [{:e :note-17 :k :title :v "Groceries, Friday"
               :replaces [#uuid "…a7" 0]}]}
```

---

## 2. What the door stamps

**Today:** two things, the act id and the door's time.

**The laws ask** five. The door stamps the act id, the time, the rules
edition and the base point, and only a base point that exists (law 5). It
also runs the sign-in way and puts the outcome on the act: the person, which
verifier, and the base point. No token and no email enters a line (law 31).

```clojure
{:act-id          #uuid "8f1c…"        ; made from her, the lane and her pick: section 14
 :door-time       1797300000123
 :rules-edition   3
 :door-base-point 4812
 :signed-in       {:person :person.3f2a… :verifier :google :at 4790}}
```

**Standing.** That the door stamps the time: his ruling (13 Oct, entry 1;
14 Oct, entries 3 and 4). That it stamps the rules edition and the base
point: his (lock 2). That only the outcome of a sign-in enters a line: his
(lock 6). The names, and that the stamps sit flat beside the act's fields:
a session's proposal, as today's two do.

Three lines here are a session's and he has not been asked:

- **"A base point that exists" is read as "a base point that the lane's own
  task already holds".** Each task holds a copy of the base's policy
  (section 6e), and copies arrive at different moments. The door already
  makes one read on the lane's task for each send. It reads there how far
  that task's copy is whole and stamps that point or an earlier one. Then no
  gate ever needs a point it does not hold. Cost: none in round trips;
  section L of the laws lists "that the door's stamp costs no extra hop" as
  unverified, and brief H has to show it.
- **Law 5 names four stamps and law 31 adds a fifth.** The sign-in outcome
  is on the act and only the door can put it there. The two laws do not
  clash, but law 5's "four things" is not the whole list.
- **What the outcome holds for an agent or a run: open.** See 2a.

### 2a. Whose agent an agent is: open (a missing shape)

- **The need.** A lane is born with one owner: the person who made it, or
  the person whose agent made it (law 55). By default any person who has
  signed in may make a lane. When her agent sends the making act, the new
  lane's gate has to know whose agent it is, and no lend exists yet in a
  lane that is not made. Today the runtime knows it from Auth and sends the
  making act as `:system` (2 Dec, entries 4 and 5).

| Form | What it is | What it costs |
|---|---|---|
| A | She lends "make lanes for me" to her agent in the base. Each task's copy of the base holds that lend (law 3 already lets a verdict read "any right to make lanes") | One act in the base for each agent. The copies grow with agents as well as people |
| B | The door stamps the person behind the agent in the sign-in outcome | The gate believes the door's word for who owns a new lane. Law 32 forbids that for a key |

Recommended: A. His line of 2 December asked it as "when your yes lent it
that", which is a lend.

### 2b. What a base point counts: open

- **The need.** The base point is on every kept act, and a writer learns
  the point she was judged at (law 36). So whatever it counts, every
  sender learns from two of her own acts how much of it happened in the
  base between them. A person's first sign-in and each of her signing keys
  is an act in the base. Law 36 asks that a lane-wide number is per part or
  hidden, and says it of lanes.

| Form | What it counts | What it costs |
|---|---|---|
| A | Every arrival in the base's line: its position (the Lean's form) | A sender learns how many acts the base got, refused ones too |
| B | The base's taken acts that changed the policy or a person's record | A sender learns how many of those there were: new people and new keys among them. One more count for the base's gate to keep |

Recommended: B. Neither hides everything. A number that moved only with
the policy would hide people, but a gate reads a person's keys "as of" the
same point, so one number has to cover both.

---

## 3. What the core stamps on a stored reaction's act

**Today:** nothing. No stored reaction exists, and `:because-of` left the
act on 2 December.

**The laws ask.** The core stamps the cause on each act that a stored
reaction sends, and the act's id comes from that cause, so a second run does
not fire it twice (laws 42, 54). A chain of causes has a maximum length
(law 44). A reaction writes only into the part it read, unless it stands on
a release (law 45).

**Standing: open** (`PASS-3.md`, L26, marked [shape], not answered). That
the core stamps a cause is his (lock 10). What the stamp holds is not.

| Form | What the stamp holds | What it costs |
|---|---|---|
| A | The id of the act that fired the reaction | Law 44 cannot be checked across lanes: neither gate reads the other lane, so a chain that goes back and forth under releases runs for ever |
| B | That id, and the place that act sat in | Law 45 can be checked. Law 44 still cannot across lanes |
| C | That id, the place, and how long the chain of causes is so far | Both can be checked. Across lanes the gate believes the core's runner for the length, as it believes a door |

Recommended: C, as L26 says. The number for law 44 waits for the
interpreters (section L). When the act that fired the reaction sits in
another lane, the stamp names no place. When it sits in the same lane, the
gate checks the stamp against its own line and does not have to believe
it.

```clojure
{:cause {:act #uuid "8f1c…" :place :notes :chain 2}}
;; and the id of the reaction's act is made from: the reaction, the lane,
;; and a pick made from the cause's id and the act's place in what the
;; reaction sent (section 14)
```

---

## 4. The depot's record

**Today:** the sender's act with `:act-id` and `:door-time` added. Two
depots, each placed by the lane. A refused thing is in the depot too.

**The laws ask:** the sender's act (section 1), the value she picked for
its id (section 14), her signature where signatures are on (1d), the door's
stamps (section 2), and for a stored reaction's act the core's stamp
(section 3). Only a door appends to a depot
(law 58).

**Standing: his rulings.** Two depots, one for each gate (7 Oct, entry 1;
13 Oct, entry 5; answer 10). Every act is placed by its lane, the base too
(13 Oct, entry 3). An act from a maker who may not act is written to the
depot and then refused (12 Oct, entry 7). The log is kept whole (12 Oct,
entry 3; 2 Dec, entry 1). What rides beside the act is sections 1d, 2
and 3.

```clojure
{;; hers
 :version 2 :who :person.3f2a… :lane #uuid "…51" :place :notes
 :permission #uuid "…9c"
 :facts [{:e :note-17 :k :title :v "Groceries"}]
 ;; hers, beside the act: the value she picked for its id (section 14),
 ;; and where signatures are on her signature
 :pick #uuid "c2d0…"
 :signature {:key #uuid "…k1" :bytes "…"}
 ;; the door's
 :act-id #uuid "8f1c…" :door-time 1797300000123
 :rules-edition 3 :door-base-point 4812
 :signed-in {:person :person.3f2a… :verifier :google :at 4790}}
```

---

## 5. The line's record of act ids

**Today:** a table `answers`, from (lane, the act's UUID) to the verdict,
the lane's count, the time and the digest. A gate that finds an answer under
an id decides nothing. It does not compare digests, so another thing under a
used id gets no word of its own.

**The laws ask.** An id is used once in a line. The same act arriving again
under it is answered and not judged again. Another thing under it gets a
word and changes nothing. The digest of what was sent is kept beside the id
(law 54).

**Standing.** That a repeat is answered and not decided twice: his (7 Oct,
entries 6 and 7; answer 8). The table's form: a session's proposal, and
rebuilt.

One line is not answered: a refused act uses up its id, so "a refused act
changes nothing" is true of everything but this record (`PASS-3.md`, L25).
Law 54 already says it; law 2's words do not.

| Key | Value | Example |
|---|---|---|
| lane, act id | the digest of what was sent; the verdict (taken, or refused with its word); its position in the line | `[#uuid "…51" #uuid "8f1c…"] → {:digest "9a0b…" :verdict :taken :at 207}` |

---

## 6. The tables

**All of these are rebuilt by a second run, and all are a session's
proposals.** Keys are given as a list of what they hold. Brief H picks the
Rama form of each by what a read costs on disk: one lookup for one key, one
lookup and a run of neighbours for a range.

### 6a. The line

| Table | Key | Value | Today |
|---|---|---|---|
| The line | lane, position | one row for each arrival, taken or refused: the act id, the verdict and its word, the place, the point it was judged at (base point and rules edition), the door's time, who sent it, its weight | `line`, by the lane's count. It has no place and no judging point |
| The things | lane, position | the thing as it arrived, when the gate keeps it | `things`. A taken act is kept whole (8 Dec). A refused thing is kept up to a bound |

```clojure
[#uuid "…51" 207] → {:act #uuid "8f1c…" :verdict :taken :place :notes
                     :judged-at {:base 4812 :edition 3}
                     :door-time 1797300000123 :who :person.3f2a… :weight 212}
```

**Three numbers that today's one "stamp" holds together.** Today a lane has
one count, raised by every decision, taken or refused (14 Oct, entry 1, in a
session's drawing). The laws need three, and they move differently:

| Number | Moves on | Who sees it |
|---|---|---|
| The position in the line | every arrival | nobody outside the store: it is lane-wide, and law 36 hides every lane-wide number |
| A row's position in its part | a taken act in that part | whoever may see the part. It is what `:based-on` carries |
| The point a place has reached (base point, rules edition) | a taken act in that place (law 7) | the writer, for her own act (law 36) |

### 6b. What the judge reads

`MACHINE.md` §3, with the record of act ids of section 5 as a fourth thing.

| Table | Key | Value | Today |
|---|---|---|---|
| Started | lane, item id | the item as its act started it: kind, holder, place, slot, what it holds, the id it came from, whether it hangs on that id, the item of its slot that it named, the point its act was judged at | A permission is one row of `facts`, written over at each change and each end. No other kind has an item |
| Ended | lane, item id | the position of the act that ended it | No such set. The tables of owners and of permissions by holder list what has not ended, and shrink |
| Reached | lane, place | base point, rules edition; on the fixed path also the door's time | One count for each lane. A refused act raises it |

```clojure
;; started
[#uuid "…51" #uuid "…9c"] → {:kind :given :holder :person.3f2a… :place :notes
                             :holds {:see true :write true}
                             :from #uuid "…01" :hangs false
                             :judged-at {:base 4700 :edition 3}}
;; ended
[#uuid "…51" #uuid "…9c"] → 311
;; reached
[#uuid "…51" :notes] → {:base 4812 :edition 3}
```

Started and ended only grow, and no row of either is written twice. That is
what lets "whether a permission stands" be a reading with nothing stored: it
stands when it is started, is not ended, and nothing it hangs on is ended.

### 6c. Folds kept as tables, so that a read is one lookup

Each says nothing that started, ended and reached do not say.

| Table | Key | Value | Used for |
|---|---|---|---|
| The latest of a slot | lane, place, slot | item id | the current owner state, rule, limit or setting |
| The rows of a cell | lane, part, entity, key | the rows since the last write that replaced | a read, and the default rule on a stale write (law 39) |
| Rights by holder | lane, holder | item ids | what a party holds (today's `permissions-by-holder`) |
| Voices by what they name | lane, the digest of the act's content | voice ids | the tally of an act that takes T (law 53) |
| Open challenges | lane, the owner challenged | the challenge | silence (law 21) |
| The count | lane, root person, part | a number | limits (laws 43, 50) |

The cell's key has a part and an entity. The spec's `$$says` had neither:
it was `lane → key`, which dropped the `:e` of 6 October.

### 6d. Indexes for reads

Indexes that no verdict reads (law 14): facts by value for a marked key, the
acts of one sender, open intents (section 16, last line). They stay as
today, per part.

### 6e. Each task's copy of the base

**Today:** the base's rows are copied whole to every task (13 Oct, entry 4).
The streaming gate reads nothing of the base. No table answers for an
earlier point.

**The laws ask.** Each task holds the base's policy and each person's
standing and keys, by base point, and a verdict reads them at the point the
act is judged at (law 3; answer 11; section K).

**Standing.** That each task holds them by base point: his (answer 11). The
tables: a session's proposal.

| Table (on every task) | Key | Value |
|---|---|---|
| The policy, by base point | piece, base point | the value of that piece from that point on (section 10) |
| People, by base point | person, what (a sign-in way she is known by; a signing key; a right to make lanes), base point | from that point on: there, or gone (section 11) |
| How far this task's copy is whole | — | one base point |

A read "as of point p" is the entry at the greatest point not above p: one
lookup on disk. The third table is what the door reads (section 2) and what
the gate checks before it judges.

**Two jobs that 13 October held together are apart now.** What a gate reads
of the base is the policy and people, by base point. What a reader reads of
the base's ordinary parts was the reason he gave for a copy on every task:
"everyone reads the base". Answer 11 narrows the gate's copy and says
nothing of readers. A copy of the base's ordinary parts for readers is a
read index that no verdict reads, and brief H keeps it or drops it by what
reads cost.

---

## 7. The kinds of item

**Today:** plain facts, and six keys of the store's own (the lane's depot, a
permission, who may read acts whole, what a lane builds on, its marked keys,
its limits). An owner is a permission with `:owner true`.

**The laws ask** for the kinds below. An item starts once, ends at most
once, and its id is never used again (law 26).

**Standing: a session's proposal** (`MACHINE.md` §11, as the mend list of
run 2 changes it). Each row cites the law it comes from. The table is data.

| Kind | Sits | Started by | Ended by | Law |
|---|---|---|---|---|
| Row | its part | the sender's write right on the part | never; a write that replaces supersedes the cell's earlier rows | 34, 38, 39 |
| Permission, given | the part it is on | the sender's right, with the right to give | its holder; its giver while the permission she gave it from stands; any one owner | 24, 26, 28 |
| Permission, lent (to an agent, a run, a stored reaction; a release) | the part it is on | the sender's right; for a release, her see on the source | its holder; a lender above; any one owner. It falls when what it was lent from ends | 25, 45 |
| Hold on bytes | the part of its row | the upload, with its row | its writer (the person at the root); the owners by T for another's | 46, 47 |
| Rule, limit, setting | the part it governs | any one owner | a new value replaces it | 13, 50, 52 |
| Ownership | fixed path | only inside an owner act | only inside an owner act | 17, 28 |
| Owner state | fixed path | the owners, by T, naming the state it replaces | the next owner act | 17, 18 |
| The lane's "open" | fixed path | the making of the lane, as the base's policy allows | the close, by T; never in the base | 20, 55 |
| Voice | fixed path | one owner, signed where signatures are on | herself, before the act lands | 53 |
| Challenge | fixed path | one owner against another | it is answered, or her time runs out | 21 |
| "I am here" | fixed path | the owner herself | never: it is a mark | 21 |
| A piece of the policy (a sign-in way, a cap, a global rule, a number) | the base; not a part | the base's owners by T, or whoever they handed that piece to | a new value replaces it | 9, 22, 56 |
| A hand of a piece of the policy | the base; not a part | the base's owners by T | its holder; any one of the base's owners | 22; L24, not answered |
| Signing key | the base; not a part | its person: the first by signing in, a further one signed by a key she has | its person; the base's owners by T | 32, 33, 56 |
| A right to make lanes | the base; not a part | "given in the base": the law does not say by how many of its owners. The Lean takes one | not said. The Lean: its holder, or one of the base's owners | 55 |
| Vault entry | beside the lines | the door, at her first sign-in | its person; the base's owners by T for another's | 48 |

Three rows rest on something not answered:

- **Where the base's own kinds sit.** Law 57 gives an act a part or the
  fixed path. Law 56 says the policy and a person's keys are not parts. On
  the base's fixed path every act needs a key signature (law 32), which the
  act that adds a first key cannot have (`PASS-3.md`, L22, [shape]).
- **Where an end by T sits,** other than the owner act and the close
  (section L). The Lean puts an end where the thing it ends sits.
- **Which powers take T.** Law 52 calls its list a default with a number for
  each power open as data, while laws 22, 28 and 56 say four of the entries
  as rules (failed at step 0).

---

## 8. The owner state

**Today:** no such thing. Owning is a permission that allows everything.
The gate keeps the set of owner permissions of a lane, and any one owner
may end another's (retired: section K, "28 Nov: one owner may end another").

**The laws ask.** Each owner's voice has a weight of at least 1 and each
lane a number T of at least 1. The owner act states the whole change at
once: each ownership it keeps, ends or starts, by its id, each weight, T,
the silence timer's setting, and whether signatures are on. It names the
owner state it was written against (law 17). The state it leaves has to be
able to reach T, and with two or more owners none reaches T alone, counted
by person (law 18).

**Standing.** What an owner act states: his (lock 3; call 1: "yeah i agree
to these four chages sgtm"). The stored form of the state: **open**
(section L, "the stored form of the owner state and of a permission").

| Form | What is stored | What it costs |
|---|---|---|
| A | The seats (ownership id, person, weight), T, the timer, signatures | "Founders and investors must each agree" cannot be said by one T (section L, parked). A later form for it would be a second kind of state |
| B | The sets of owners that win, listed | Large for many owners. Law 17's weights and T have to be worked back out to show them |
| C | The seats, the timer, signatures, and a rule of how voices are counted, as a value. Today's value is "weights against T" | One more level in the stored state. A second way of counting is then a second value and not a second kind |

Recommended: C. Law 17 fixes what today's value holds either way.

```clojure
{:seats      [{:ownership #uuid "…o1" :person :person.3f2a… :weight 2}
              {:ownership #uuid "…o2" :person :person.77b0… :weight 1}
              {:ownership #uuid "…o3" :person :person.c41d… :weight 1}]
 :counting   [:weights-against 3]      ; form C; form A stores :T 3
 :timer      {:on true :set-time 604800000}
 :signatures false
 :replaces   #uuid "…s4"}              ; the owner state it was written against
```

A voice is kept with the owner state it was given under, apart from what it
agrees to (law 53):

```clojure
{:kind :voice :holder :person.77b0… :place :fixed-path
 :given-under #uuid "…s4"                       ; the owner state
 :agrees-to   "5be2…"}                          ; the digest of the act's content
```

Its three defaults (it is dead once that state is replaced; she can take it
back before the act lands; it cannot be lent) are fields with those values,
since the laws say they may become settings (section L).

---

## 9. A permission

**Today** (a fact under the store's permission key, at an id its giver
makes):

```clojure
{:holder :person.77b0… :allows {:see true :write :all :give #{:see}}
 :covers [:default-group #uuid "…51"] :given-by :person.3f2a…
 :under #uuid "…01"            ; the permission she gave it with
 :lent-from #uuid "…01"}       ; only when it is lent
```

**The laws ask.** See and write are separate rights, per part (law 29). A
permission has its own id, and keeps the name of who gave it and the id of
the permission it was given from (law 26). A give to a person stands on its
own; what is lent falls when a lender ends (laws 25, 26).

**Standing.** Its own id, the giver's name, lent or standing, who may end
it: his (26 to 28 Nov, entries 1, 3, 4 and 5; lock 5; list 3). Per part: his
(lock 7). The stored form: **open** (section L).

| Form | What is stored | What it costs |
|---|---|---|
| A | One id it came from, and a mark that says whether it hangs on that id (the Lean's form) | If a group ever lends, the one who gave and the one whose right it hangs on can differ, and one id cannot say both |
| B | Two ids: the permission it was given from, and the permission it is lent from, absent for a give (today's two fields) | For every permission of today the two are the same id or the second is absent: one more field that says nothing new yet |

Recommended: B. It is today's form, and the finer of the two.

```clojure
{:kind :lent :holder :agent.9d02… :place :notes
 :holds {:see true :write true}
 :given-by :person.3f2a… :given-from #uuid "…9c" :lent-from #uuid "…9c"}
```

**Three things in his rulings that no law names.** They stand unless he
turns them, and brief H carries each as it is today:

- a permission for one exact act (`:covers [:exact-act digest]`). His
  ruling is that how much one yes covers is a spectrum (20 and 21 Nov,
  entry 5); the form is a session's;
- everyone as a holder, `:anyone` and `:anyone-signed-in` (26 to 28 Nov,
  entry 7). Section K lists entries 1, 3, 4 and 5 of those days as standing
  and does not name entry 7;
- a permission changed in place under its id (26 to 28 Nov, entry 5, a
  session's derivation). The machine has no such act: an item starts once.
  Under the laws a change is an end and a new permission, or a new item in
  a slot.

---

## 10. The policy

**Today:** the base is a lane that `:system` owns (retired: section K). The
ceilings are numbers in the code. Sign-in is in another module, Auth.

**The laws ask.** The base's policy reaches every lane and does not grow
with the number of people (law 9). It is a kind of its own and not a part
(law 56). A change takes T of the base's owners, unless by T they handed
that piece to someone (law 22).

**Standing.** That it is data in the base, changed by T: his (laws 9 and
22; answer 4). Its pieces as a table: a session's proposal. Where an act on it
sits: open (L22, section 7).

| Piece | Holds | Law |
|---|---|---|
| A sign-in way | stored code that the door runs; live or ended | 12, 30 |
| A cap | the highest value a lane's limit can have in force | 50 |
| A global rule | a stored rule that judges rows only and looks only at the act | 9 |
| Who may make a lane | by default anyone who has signed in | 55 |
| The pace of making lanes | a number the door paces by | 55 |
| The longest chain of lends | a number, under a ceiling in the code | 44 |
| The distances of a door | how far a door's time may be off, and how far behind its base point may be | 58: "the distances are data". The law does not say where |

Law 9's own list is the first three. Laws 44 and 55 put the next three in
the policy (`check-laws-v3.md`, "Other findings"). That the distances sit
here too is a session's.

```clojure
[[:sign-in-way :google] 4100] → {:code "…" :live true}
[[:sign-in-way :google] 5210] → {:live false}
[[:cap :act-bytes]      0]    → 18874368
[[:lend-chain]          0]    → 8
[[:who-may-make-a-lane] 0]    → :anyone-signed-in
```

No number in these rows is chosen. The distances of law 58 have none
(section L). If the gate is to add them to the timer (`PASS-3.md`, P16,
not answered) a verdict reads them, and they have to be here.

---

## 11. A person's standing and signing keys, by base point

"Key" in the laws is a person's signing key. In the store's tree "key" is
the key of a fact. This page says "signing key".

**Today:** a person's sign-in is in Auth. The store holds nothing of it, and
no store holds a signing key.

**The laws ask.** Only a person is an owner, and she must have signed in
(law 16). A sign-in way establishes who she is as of the point the act is
judged at (law 30). The base is the only authority on a signing key, and a
key revoked there stops working in every lane (law 32). Several keys are
one voice (law 33). Only she adds a key: her first by signing in, a further
one signed by a key she has. She revokes it, or the base's owners do by T
(law 56).

**Standing.** His (lock 6; answers 4 and 11). The form of the rows: a
session's proposal.

```clojure
;; on every task
[:person.3f2a… [:known-by :google] 4790] → :there
[:person.3f2a… [:key #uuid "…k1"]  4795] → {:public "…32 bytes…"}
[:person.3f2a… [:key #uuid "…k1"]  5990] → :gone       ; revoked
[:person.3f2a… [:may-make-lanes]   4790] → :there
```

**Open: a person with no key left** (`PASS-3.md`, P15, not answered). Once
her last key is revoked, the law does not say whether signing in gives her
a first key again. If it does, a stolen sign-in is enough to give her voice.
If it does not, a lost key puts her off every fixed path for good. The Lean
takes the stricter reading until he answers.

**Unverified** (section L): that each task can hold these at the size of a
real deployment. The rows grow with people times tasks.

---

## 12. Bytes beside the line

**Today:** nothing sits beside the line. A value is in the line, up to the
lane's limit.

**The laws ask.** A writer may put bytes beside the line and write only
their digest into the line. A hold on bytes is per part and is made only by
uploading them. The digest is salted, so that once the bytes are gone it
cannot confirm a guess. No verdict reads the bytes. Bytes for a refused act
start no hold; the door may keep them for a set time, for a resend
(law 46). The writer erases her own; the owners erase another's by T; the
digest stays (law 47).

**Standing.** That bytes sit beside the line and can be erased: his
(lock 9). Where they are stored, and the form of the row: **open**.

| Form | Where the bytes are | What it costs |
|---|---|---|
| A | In a store outside Rama, written by the door before the act is appended. An erase is an act in the line; a worker outside performs it and writes back that it is done (law 15) | The bytes are outside Rama's replication and backups, and need their own |
| B | In a table of the module, fed by a third depot that is trimmed | A third depot, where he decided two (13 Oct, entry 5). A depot only grows: the bytes stay in it until it is trimmed, so an erase is not done when its act is taken |

Recommended: A. The salt is kept with the bytes and erased with them. If it
were in the line, the digest could confirm a guess for good.

```clojure
;; in the line: the row
{:e :report-3 :k :scan :bytes "d41f…"}         ; the salted digest
;; in the line: the hold, an item
{:kind :hold :holder :person.3f2a… :place :notes :of [#uuid "8f1c…" 0]}
;; beside the line
[#uuid "…51" :notes "d41f…"] → {:salt "…" :bytes "…"}
```

How the row says "these are bytes" (a slot of its own, as drawn, or a form
of value) goes with 1b.

---

## 13. The email vault

**Today:** on `main` an email is hashed with plain SHA-256 at sign-in. On
the branch `fix/auth-before-first-act` it is hashed under a secret that the
runtime reads from the environment as `SOFTLAND_EMAIL_KEY`. The value is
his to set. No vault exists.

**The laws ask.** An email never enters a line (law 31). Two stores can
erase, the bytes beside the line and the email vault, and nothing else can.
A person erases her own entry, and the base's owners another's by T
(law 48).

**Standing.** That it exists and can be erased: his (lock 6; call 7). Its
form and its home: a session's proposal, and none of the eight briefs builds
it.

```clojure
:person.3f2a… → {:email-sealed "…"}     ; beside the lines, not in Rama's depots
```

The act that erases an entry is an act in the base's line that only takes
away (law 19). The entry itself is outside every line.

---

## 14. ⛔ The bytes of an act id: open

**Today:** `[lane uuid]`. Over the wire the sender picks the UUID. The
digest covers the id. No gate checks who sent a thing.

**The laws ask** (law 54, answer 8):

- the id is made from its sender and a value she picks;
- the gate checks the sender's half, so nobody else can use her ids;
- it is used once in a line;
- it is opaque: it shows no position in the lane and no sender;
- for a stored reaction the value comes from its cause;
- a lane's id is made the same way, from its maker.

Section L leaves two things to brief A: the exact bytes, and whether the
lane sits inside the id. Both are kept for good in every act that cites
another.

**How it is made.**

| Form | What the id is | What it costs |
|---|---|---|
| A | Two halves in the clear: the sender's id and her pick | It shows the sender wherever the id is cited. That is against the law's "no sender" |
| B | One hash of the sender, the lane and her pick. The pick rides beside the id on the record, so that the gate can make the hash again | One more field on the record. To check a cited id one needs the record of the act it names |
| C | The hash of B, with the pick as a visible second half | The pick shows wherever the id is cited. A program that counts its picks then shows its count |

Recommended: B. Walked through the hostile case: someone sends an act under
one of her ids. The gate makes the hash again from that sender's own name
and gets another id, so the act is refused. It never reaches the line's
record of ids, and her id stays hers.

**How long.**

| Form | What it is | What it costs |
|---|---|---|
| A | 16 bytes, in the shape of a UUID (the store already makes such UUIDs from a hash for a lane's first permission) | 122 bits of the hash are kept. Finding a second sender and pick for a given id takes about 2^122 tries |
| B | 32 bytes, the whole hash | Twice the bytes in every row, every fact id and every `:based-on` |

Recommended: A.

**Whether the lane sits inside.**

| Form | What it is | What it costs |
|---|---|---|
| A | The id is `[lane uuid]`, as today | The lane's text, up to 256 characters, rides in every citation, though `:based-on` and `:replaces` point inside the part (law 39) and never need it |
| B | The id is the UUID alone. The lane is hashed into it, so one id names one act in the whole store. A citation that crosses lanes is the pair of lane and id | Whoever reads an answer by id passes the lane beside it. `act.clj`'s two shapes change |

Recommended: B.

**The pick.** Recommended: 16 bytes that the sender chooses, as the UUID she
sends over the wire today. A second send of the same act carries the same
pick, has the same id, and is answered.

```clojure
:pick   #uuid "c2d0…"
:act-id (uuid-from (sha-256 "softland act" :person.3f2a… #uuid "…51" #uuid "c2d0…"))
        ;; = #uuid "8f1c…"
;; a lane's id, made the same way from its maker
:lane   (uuid-from (sha-256 "softland lane" :person.3f2a… #uuid "…pick"))
```

---

## 15. ⛔ The number of tasks

**Today:** 4, in process (`src-runtime/softland/runtime/main.clj:135`). The
unmerged branch `fix/auth-and-deploy-readiness` deploys with `--tasks 4
--threads 2 --workers 1`.

**His ruling:** several tasks from day one (answer 9). The number is brief
H's, from Rama's guidance, and is shown to him before launch. On 12 October
(entry 5) it was left as "not decided: ... the number of tasks, which a
session reckons and brings to him as one number before a cluster is
launched".

**What Rama says** (its page on operating a cluster,
`rama-reference/docs/19-operating-rama.md`, lines 242 to 246 and 481 to
491):

- the number must be a power of two;
- it cannot be changed after launch. It is the upper limit on threads, and
  so on machines;
- "choose a number in anticipation of how much your application will grow
  in the next couple years";
- "there is some overhead per task, so you shouldn't set the number of
  tasks too high. Having something like 16 tasks per thread is reasonable";
- "We recommend starting off with no more than 32 tasks per thread";
- the way to more tasks later is a new module that reads the old depots from
  their beginning. It "only works if your processing is deterministic" and
  needs "careful coding and significant downtime".

**What is Softland's own in it.**

- Every task holds a copy of the policy and of each person's standing and
  signing keys (answer 11). Each change of them in the base is a write on
  every task. Both grow with the number.
- The way to more tasks later is the second run of law 4, which the store
  has to be able to do for its own reasons. It is not free: a second module
  over mirrors needs the same number of tasks today, and the way that keeps
  a lane on the task of its hash is open
  (`src-store/OPEN-QUESTIONS-rama.md`, question 14).

**Recommended: 64.**

| Number | At the 2 threads of the deploy branch | Room to grow | Cost |
|---|---|---|---|
| 32 | 16 tasks for a thread: Rama's "reasonable" | to 32 threads | half the copies of 64 |
| **64** | 32 for a thread: the most Rama recommends at the start | to 64 threads. At 4 threads it is 16 for a thread | 64 copies of the policy and of people; a change in the base is 64 writes |
| 128 | 64 for a thread: over what Rama recommends | to 128 threads | twice 64, and over the guidance today |

- **Why 64.** It is the largest number inside Rama's guidance at the size
  the store would launch with, and 4 threads puts it at Rama's "reasonable".
  The copies are small while people are few. If they grow heavy, the laws
  already name the way out as a later edition: a root in the policy with a
  proof on the act, which takes people out of the copies (section L).
- **When 32 wins.** If the overhead of a task on one small machine is
  heavy. It was not measured. Before the number is shown to him as a
  number, brief H launches the module with 32 and with 64 and reports
  memory at rest and how long a change in the base takes to reach every
  task.
- **Not 4.** That is the number of the proofs and of the deploy branch, and
  it would cap the store at 4 threads for good.

---

## 16. What is his, in one list

**Open forms** (the recommended letter in brackets; nothing is built on it):

1. The place of an act: a seventh field, and what the fixed path is called
   in it. 1a [A].
2. The three states of a row. 1b [A].
3. Where a signature rides, and the scheme. 1d [A]. ⛔ for kept acts.
4. Whose agent an agent is, when it makes a lane. 2a [A].
5. What a base point counts. 2b [B]. It is on every kept act.
6. What the core stamps as a cause. Section 3 [C]. This is L26.
7. The stored form of the owner state. Section 8 [C].
8. The stored form of a permission. Section 9 [B].
9. Where bytes beside the line are stored, and how a row names them.
   Section 12 [A].
10. ⛔ The bytes of an act id: how it is made [B], how long [A], whether
    the lane sits inside [B]. Section 14.
11. ⛔ The number of tasks. Section 15 [64].

One more, smaller: no act has been kept for good yet (`NOW.md`, its first
line). So the new list of fields could be edition 1 made again, and not
edition 2. Brief A is written for 2, with 1 still read.

**Questions of `PASS-3.md`, "After the third pass", that a shape here rests
on** (none has been put to him): P15 (section 11), P16 (section 10), L22
(sections 7 and 10), L24 (section 7), L25 (section 5), L26 (section 3).

**Where two laws, or a law and a ruling of his, do not agree:**

- Laws 22, 28 and 56 say as rules what law 52 calls defaults (step 0).
- Laws 32, 36, 56 and 57 on the base's own kinds (L22).
- Law 9's list of what the policy holds is short of laws 44 and 55.
- Law 5 names four stamps of the door; law 31 puts a fifth thing on the act
  that only the door can put there.
- Law 54: an id "made from its sender" whose "sender's half" the gate
  checks, and which "shows no sender". Both hold only if the id is a hash
  (section 14, form B).
- Law 55 drops the draft of 2 December, entry 4: a lane that an agent makes
  is a draft, and for now a draft is never taken over (step 0).
- 2 December, entry 5, has the runtime send the making act as `:system`.
  Under laws 54 and 55 the lane's id is made from its maker and the gate
  checks it against the sender, so the maker has to be the sender. The form
  of 2 December was a session's; his words there do not name `:system`.
- 13 October, entry 4, copies the base's rows to every task so that reads of
  the base do not run on one task. Answer 11 makes the gate's copy the
  policy and people only (section 6e).
- Three things in his rulings on permissions that no law names (section 9).

**Intents.** The spec's outbox was a table that the gate wrote. Under law 15
a call out is "an intent on a line": a row. Which rows are intents is the
part's own matter, as data. The store keeps at most an index of the open
ones, which no verdict reads (section 6d). No stored shape is asked of him
for it.
