# How an act is identified and stamped today

Path 2, brief A, step 0 (`proofs/PATH2-BUILD-SPEC.md:220`): a session's read-only
audit of 15 December 2026, of `main` at `6c953f86`. It holds facts and no
recommendation. Nothing here is Sid's decision, and no code was changed.

**How to read it.**

- A path that names no tree is under `src-store/softland/store/`, but for `seam.clj`
  and `sign_in.clj`, which are the runtime's, under `src-runtime/softland/runtime/`. A
  line number alone goes on from the path before it.
- Every line was traced in the code. **(run)** says that it was also seen on
  15 December in a throwaway script over the pure code and the seam, with no
  cluster; the script is not kept. "Check" names an existing check that holds
  the line; those checks were not run again for this page.
- Not covered: the branch `fix/store-confirmed-bugs` (`e2aec3b8`, not merged).
  It changes `act.clj`, `door/declaration.clj`, `door/text.clj`,
  `door/weight.clj`, `gate/decision.clj` and `gate/walk.clj`.

## In short

1. An act-id is `[lane uuid]` and no digest (`act.clj:106-107`). Over the wire
   the sender picks the UUID (`src-runtime/softland/runtime/seam.clj:630-632`).
2. The digest is taken after the act-id is made and covers it (`door.clj:285-290`).
   So the same six parts under two UUIDs have two digests (run). The digest is
   not on the depot's record (`door.clj:296`).
3. `:version` decides one thing: whether the check of the form takes the act
   (`act.clj:85`). A rule of a gate that is picked by it: not found.
4. The door adds two fields, `:act-id` and `:door-time`
   (`door/additions.clj:109-111`). Law 5 names four (`proofs/LAWS.md:50-53`); the
   other two, the base point and the rules edition: not found.
5. `:based-on` can make a gate refuse an act by its form, its count or the length
   of a lane id in it (`act.clj:89`, `door/declaration.clj:642`, `:626`). A check
   that reads which facts or stamps it names: not found.
6. Of what section 4 of `proofs/MACHINE.md` lists, an act today carries the id, the
   sender, the place, the door's time, and at most one id that it stands on. What
   it starts and what it ends are both said in `:facts`. The sign-in outcome, the
   base point and the rules edition: not found. Section 6 has the table.

## 1. The act-id

**At the door.**

- `act-id-for` gives the lane and a random UUID, with no round trip:
  `door.clj:253-256`. `act-ids-for` gives n of them: `door.clj:269-273`.
- A send takes an act-id or nil. A given one is used as it is; for nil the door
  makes a random one: `door.clj:285`.
- A given act-id is tested for two things: its lane can be an id, and it has the
  form and names the act's own lane: `door/additions.clj:65-73`,
  `door/declaration.clj:487-492`. The door cannot tell a UUID of its own from
  another: `door.clj:246-248`.
- An act that already holds an `:act-id` is not sent, `:add-its-parts`:
  `door/additions.clj:59-63` (run).

**Over the wire.**

- `:send` carries a bare UUID under `:act-id`, and so does each entry of
  `:send-all`: `src-wire/softland/wire/words.clj:166-169`, `:313-318`. A send with
  none, or with a whole `[lane uuid]`, is turned away (run).
- The seam asks the door for an act-id of the act's lane and puts the sender's UUID
  in the place of the door's: `src-runtime/softland/runtime/seam.clj:630-632`
  (run). Every send of the seam goes through it: `seam.clj:656`, `:678`, `:1000`.
  So the random UUID of `door.clj:256` is made for each of them and thrown away.
  The door makes one in two places more, `door.clj:273` and `:285`.
- The receipt gives the whole act-id back (`door.clj:299-301`), and `:answer` takes
  the whole one: `src-wire/softland/wire/words.clj:173-177`.
- Check: `test-runtime/softland/runtime/checks.clj:435-437`.

**Who picks the UUID.**

| Road | The UUID | Where |
|---|---|---|
| A program, over the line | The program's own. The command line makes a random one for an act; for a file it keeps each in a journal, so a second run sends the same | `src-command/softland/command/main.clj:574`, `:703`; `:500-519`, `:549` |
| The page on which she gives her name | Random, made by the runtime as it draws the page, and posted back | `src-runtime/softland/runtime/http.clj:419`, `:427`; `src-runtime/softland/runtime/sign_in.clj:207` |
| What her yes lends to an agent | Made from her root and the sign-in | `sign_in.clj:304-313`, `:345` |
| The making act of her own lane | Random, offered at each entry; Auth keeps the first | `sign_in.clj:142`, `:150-153`; `src-auth/softland/auth/schema.clj:922-936` |
| The two acts of a deployment's setup | Made from fixed texts, the second also from the person's id | `sign_in.clj:422-423`, `:428-429`, `:450` |
| `:make-lane` | Made from the root and the word's UUID | `seam.clj:695-706`, `:823` |
| A caller in the door's own process that gives none | The door's random one | `door.clj:285`. Such a caller in `src-runtime`: not found (its two calls, `seam.clj:646` and `:684`, give one) |
| A program that appends without the door | Whatever it wrote. A gate tests the form, the length of the lane's text, and that the lane is the act's | `door/declaration.clj:733-741` |

The server of 20 November, which the runtime took the place of
(`src-runtime/README.md:15-17`), asks the door for whole act-ids
(`src-server/softland/server/seam.clj:534-539`). It writes `:session` on each act
(`src-server/softland/server/seam.clj:507`), and a gate refuses that `:unknown-part`
(run; `src-store/README.md:1756-1758`).

**A second arrival.**

- A gate that holds an answer under the act-id decides nothing and writes nothing,
  whether the act is the same or another: `gate/walk.clj:231-235` (run). It does not
  compare digests there. Check: `test-store/softland/store/module_proof.clj:1443`,
  `:1450-1453`.
- The door tells the two apart when the answer is read, by the digest: `:not-mine`,
  `door/words.clj:105-106`. Check: `test-runtime/softland/runtime/checks.clj:438-444`.
- The same six parts under two UUIDs are two acts, each decided, each with its own
  stamp (run). Under a permission for one exact act the first use spends it:
  `gate/decision.clj:898-921`, `:299`.

## 2. The digest

Three digests are taken of an act or a thing.

| Digest | Made | Of | Kept |
|---|---|---|---|
| **Of the thing** | At the door, `door.clj:290` (`door/digest.clj:303-312`), and again in the gate, `gate/walk.clj:123-124` (`door/digest.clj:158-190`) | The act as its maker gave it, with `:act-id` in it and the top-level `:door-time` taken out: `door/digest.clj:53-68` | Hex in the receipt, `door.clj:299-301`. 32 bytes in the answer's row, `record/rows.clj:67`, `record/tables.clj:48`. Hex in the line's row, `record/rows.clj:460`, `record/tables.clj:112` |
| **Of a stray** | In the gate, `gate/walk.clj:209` | The same, of whatever arrived: `door/digest.clj:84-87` | Hex in a set under the stray's word, `module/walk.clj:168-169`, `record/tables.clj:186` |
| **Of an act, for a yes to one exact act** | By the giver, `door/digest.clj:256-275`; by the gate, `gate/decision.clj:211-213` | The act's one form without `:act-id`, `:door-time` and `:permission`: `door/digest.clj:192-203`. Five parts (run) | In the permission, `[:exact-act hex]`, `door/declaration.clj:379`. Compared at `gate/decision.clj:303-305` |

A fourth SHA-256 is of one value, for the order by value, and not of an act:
`record/rows.clj:279-294`.

- How it is made: SHA-256 (`door/digest.clj:48-51`) over the UTF-8 of the one text
  of the thing (`door/text.clj:666-695`).
- The door's digest and the gate's are one for one record. Check:
  `test-store/softland/store/door_proof.clj:705-708`.
- What changes the digest of the thing (run): another UUID; facts as a list and not
  a vector (`door.clj:335-338`; check `test-store/softland/store/door_proof.clj:937-940`);
  `:based-on {}` given and not left out. Another time does not.
- None of those four changes the digest for a yes, and neither does another
  permission (run).
- A digest of exactly the six parts, without the act-id: not found. So
  `door/digest.clj` does not already do what `proofs/PATH2-BUILD-SPEC.md:50` asks.
- No verdict rests on the digest of the thing. The gate only writes it:
  `gate/decision.clj:1020-1024`, `:1141-1147`.
- A thing that throws while it is read, or that holds half of a surrogate pair
  alone, gets no digest at the door, which then appends nothing:
  `door/digest.clj:289-312`, `door.clj:291-292`.
- A caller of `hex-for-a-yes` in any `src-*` tree: not found. Checks call it:
  `test-store/softland/store/permission_proof.clj:234`.

## 3. `:version`

- The code knows one, 1: "The edition of the list of parts": `act.clj:32-34`.
- The part must be there and equal 1, or the word is `:unknown-version`:
  `act.clj:85`, `:450-452`. `1N` is taken too (run).
- **Where it is held.** In both gates, at the first stage after the test for a
  stray and the look for an earlier answer: `gate/walk.clj:147-148`,
  `door/declaration.clj:815`; one walk serves both, `module/walk.clj:80-81`. The
  refusal takes a stamp and is recorded under the act-id: `gate/walk.clj:131-132`,
  `:102-116` (run). Check, over the wire:
  `test-runtime/softland/runtime/checks.clj:480-483`.
- **Before `:unknown-part`.** For an act with a part that the list does not name,
  the version is read first: `act.clj:425-427`. Check:
  `test-store/softland/store/pure_proof.clj:1210`.
- **After `:no-door-time`.** For an act with no such part, the door's two fields are
  read before it: `door/declaration.clj:347-350`. Check:
  `test-store/softland/store/pure_proof.clj:1215`.
- **The one other place.** The digest for a yes is nil for an act of another
  version: `door/digest.clj:216-219` (run).
- It is not held at the door (`door/additions.clj:38-41`), on the wire
  (`src-wire/softland/wire/words.clj:390-392`) or at the seam
  (`src-runtime/softland/runtime/seam.clj:473-480`). An act of version 99 passes the
  check of the wire (run).
- Code in `gate/`, `module/`, `record/` or `read_path/` that reads an act's version:
  not found. Rules kept by version: not found.
- `act/parse` holds it as well (`act.clj:535-560`). A caller of `parse` in any
  `src-*` tree: not found.
- Who writes the 1: `src-runtime/softland/runtime/sign_in.clj:115`, `:202`, `:333`,
  `:439`; `src-runtime/softland/runtime/seam.clj:771`;
  `src-command/softland/command/main.clj:413`.
- Two entries of the store's README speak of it. 13 October: a change in what a gate
  accepts is a new version, and "the code still knows one version",
  `src-store/README.md:997-1002`. 2 December, a session's pick: it stays the edition
  of the list of parts, `src-store/README.md:1718-1720`.

## 4. What reaches the depot

| Field | Put there by | What a gate's check asks of it | When it is absent |
|---|---|---|---|
| `:act-id` | **the door** | `[lane uuid]`, its lane the act's and no longer than 256 characters: `door/declaration.clj:733-741` | A stray: no answer, its digest is kept, `gate/walk.clj:207-209` |
| `:door-time` | **the door**, from its server's clock, `door.clj:169`, `:286` | A whole number, 0 or more: `door/declaration.clj:349` | `:no-door-time` |
| `:version` | the maker | 1: `act.clj:85` | `:unknown-version` |
| `:who` | the maker. Over the wire the seam holds it against the caller, `src-runtime/softland/runtime/seam.clj:473-480` | A person, an agent, a run or `:system`: `act.clj:86`, `:356-360` | `:who-not-a-party` |
| `:lane` | the maker | An id: `act.clj:87` | The door sends nothing, `:make-an-act-id`: `door/additions.clj:69-70` |
| `:permission` | the maker | A UUID: `act.clj:88` | Read as none |
| `:based-on` | the maker | A map from fact ids to whole numbers, 0 or more: `act.clj:89`, `:110-117` | Read as `{}` |
| `:facts` | the maker | One or more of `{:e :k :v :replaces}`, of which `:v` and `:replaces` can be absent: `act.clj:90`, `:95-100` | `:malformed`; `:empty-act` for none in it |

- The door adds the first two and changes nothing else:
  `door/additions.clj:55-57`, `:109-111` (run). Check:
  `test-store/softland/store/door_proof.clj:700-702`.
- Each other field is on the depot as the maker gave it, in no normal form:
  `door.clj:335-338`. One that she left out is absent there (run). Rama's writing of
  a record may change what no check tells apart, such as an Integer to a Long:
  `door/text.clj:14-19`.
- The defaults, nil and `{}`, are made in the gate's memory: `act.clj:408-412`. What
  the gate keeps is the act as it arrived: `gate/walk.clj:109`,
  `gate/decision.clj:1148`.
- An act with any other field is refused `:unknown-part`: `act.clj:425-427`. The door
  does not check the form, so a depot can hold one: `door.clj:7-16`.
- A digest, a depot word, a base point, a rules edition, a sign-in outcome, a session
  or a signature on the record: not found (the list is closed, `act.clj:84-90`,
  `door/declaration.clj:347-350`).
- In the store, "stamp" is the lane's own count of decisions. The gate gives it, and
  an act does not carry its own: `gate/stamp.clj:28-35`, `gate/walk.clj:102`.

## 5. Who reads each field

**The act as a whole.**

| Reader | Takes | Where |
|---|---|---|
| The digest at the door | all but `:door-time` | `door/digest.clj:306-310` |
| The digest and the weight in the gate, one walk | all; `:door-time` is weighed and not digested | `door/digest.clj:176-187` |
| The check of the form in the gate | all | `door/declaration.clj:815`, `act.clj:396-429` |
| The digest for a yes, only under a permission for one exact act | all but `:act-id`, `:door-time`, `:permission` | `gate/decision.clj:211-213`, `door/digest.clj:205-229` |
| The table of things, which keeps the act whole when its weight is within the bound | all | `gate/decision.clj:1144-1148`, `module/walk.clj:162-163` |
| The read of a lane's acts, which gives it back as `:thing` | all | `read_path/acts.clj:267` |

**`:act-id`**

- The door, that the maker's act holds none: `door/additions.clj:62-63`.
- The test for a stray: `door/declaration.clj:733-741`.
- The rule that no fact replaces a fact of its own act, and the length of the lane:
  `door/declaration.clj:703-705`, `:625`.
- The walk, for its lane and the key of the answer: `gate/walk.clj:210-218`.
- The rows of the act: the answer's key and each fact's `:by-act`,
  `gate/decision.clj:1021-1023`, `:966-983`; the line's `:act`,
  `gate/decision.clj:1142-1147`.
- The record in memory, for proofs: `record/in_memory.clj:74`.
- Who reads those copies: whether a replaced fact is current, `record/rows.clj:140-146`;
  the fact id that a read gives, `read_path/answer.clj:71-76`; the act-id that a read
  of acts gives, `read_path/acts.clj:176-180`.
- The read of an answer takes an act-id from its caller, not from an act:
  `door.clj:458-470`, `module/door_reads.clj:112-125`, `record/rows.clj:672-712`.

**`:door-time`**

- The door, that the maker's act holds none: `door/additions.clj:62-63`.
- The check of its form: `door/declaration.clj:349`.
- The walk, to copy it to the rows: `gate/walk.clj:148`, `door/declaration.clj:179-183`.
  It is on the answer, each fact's rows and the line: `record/rows.clj:68`, `:114`,
  `:129`, `:338`, `:462`.
- The weight: `door/digest.clj:184-186`.
- A check that rests on it beyond its form: not found (`gate/decision.clj:37-38` says
  that none does).
- Who reads those copies: the answer, `record/rows.clj:78`, `door/words.clj:109-114`;
  the line's answer, `record/rows.clj:473`; a read that asks for `:time`,
  `read_path/answer.clj:69`.

**`:version`**

- The check of the form, at two calls: `door/declaration.clj:815`,
  `door/digest.clj:216`. Another reader, beside those of the whole act: not found.

**`:who`**

- The check of its form: `act.clj:86`. The length of its text:
  `door/declaration.clj:624`. Its bytes, counted once for each fact:
  `door/declaration.clj:803`.
- Standing: is she the holder of the act's permission, `gate/decision.clj:141`; does
  the act end only her own, `:152`; is it the system's act of limits alone, `:164`.
- The facts: may she end a permission, `gate/decision.clj:391-394`, `:408`; is she the
  giver that a give names, `:543`; is she the system, for a fact of limits, `:678`.
- The form of a making act: `gate/first_act.clj:109`, `:112`, `:123`, `:127`, `:177`,
  `:236`.
- The rows: each fact's, `gate/decision.clj:963`; the line and the rows by who,
  `gate/decision.clj:1143-1149`, through `door/declaration.clj:187-197`.
- Who reads those copies: a read that asks for `:writer`, `record/rows.clj:196-203`,
  `read_path/answer.clj:67`; who may read a decision whole, `read_path/acts.clj:128-130`,
  `:360`; an asker's own acts, `read_path/acts.clj:77-80`, `:304`.

**`:lane`**

- Rama's partitioner of both depots: `module.clj:89-90`.
- The door, for the act-id and to find the lane's depot: `door/additions.clj:38-53`,
  `:69-73`, `door.clj:284`, `:293`.
- The test for a stray: `door/declaration.clj:739`. The check of its form: `act.clj:87`.
  The length of its text: `door/declaration.clj:624`.
- The key of each place that a decision reads or writes: `gate/decision.clj:94`, `:100`,
  `:104`, `:825`, `:890`, `:939`, `:962`.
- Which gate the lane starts with: `gate/decision.clj:108`.
- The chain of a permission: `gate/decision.clj:132`, `:184`, `:287`, `:409`.
- Other checks: a setting sits on the lane, `gate/decision.clj:168`, `:518`; the owners,
  `:447`, `:681`; a replaced fact is of the lane, `:512`; a holder's count, `:761`, `:784`.
- The form of a making act: `gate/first_act.clj:103`, `:126`, `:150`, `:167`, `:228`,
  `:261`.

**`:permission`**

- The check of its form: `act.clj:88`. Its bytes, counted once for each fact:
  `door/declaration.clj:804-806`.
- Standing: `gate/decision.clj:185-193`, `:292-307`. That it names none: `:222`.
- What it says and allows now: `gate/decision.clj:131-133`.
- Does it cover one exact act, and is it then used up: `gate/decision.clj:211-213`,
  `:916-920`. Is it held through everyone, for the bound on what is kept:
  `:1091-1092`.
- The form of a making act, which names none: `gate/first_act.clj:240`.
- The rows of each fact: `gate/decision.clj:964`. Who reads the copy: a read that asks
  for `:permission`, `record/rows.clj:205-213`, `read_path/answer.clj:68`.

**`:based-on`**

- The check of its form: `act.clj:89`, `:110-117`. Refused `:malformed` (run).
- Its count: `door/declaration.clj:642`. Over the store's 4,096 (`:107`, `:823-824`):
  `:too-many-based-on-for-the-store` (run). Over the lane's number, 1,024 by default
  (`:69`, `:880-882`): `:too-many-based-on` (run).
- The length of the lane in each fact id: `door/declaration.clj:626`. Refused
  `:id-too-long` (run).
- A check that reads which facts or stamps it names: not found (`gate/stamp.clj:22-26`
  says that none does). An act based on a fact that no act wrote is taken (run).
- A row with a field for it: not found (`record/tables.clj:39-115`). It comes back only
  inside `:thing`, `read_path/acts.clj:267`. Outside the store, the command line's
  `raised` reads it there: `src-command/softland/command/main.clj:599-608`.

**`:facts`**

| Slot | Read by |
|---|---|
| The list | Its count, `door/declaration.clj:641`. Each fact's place in it, which is the index of its fact id, `gate/decision.clj:967-970`. The form of a making act, `gate/first_act.clj:230-251`. Every check below takes each fact in turn |
| `:e` | Its form, `act.clj:97`, and length, `door/declaration.clj:628`. The place's key, `gate/decision.clj:94`, `:969`. One fact for a place, `door/declaration.clj:700-701`. A permission's own id, a UUID, `door/declaration.clj:661-664`, `gate/decision.clj:494`, `:597`, `:641`, `:946`, `:952-953`. A setting's lane, `gate/decision.clj:168`, `:518`. The order by value, `gate/decision.clj:890`. A making act, `gate/first_act.clj:128`, `:152-153`, `:167`, `:243`, `:261` |
| `:k` | Its form, `act.clj:98`, and length, `door/declaration.clj:628`. A key of the store's own is known, `door/declaration.clj:651-654`. Which rule holds its value, `door/declaration.clj:564-572`. Plain or the store's, `door/declaration.clj:789`, `gate/decision.clj:832-835`. A permission, `gate/decision.clj:112`. Which check can refuse it, `gate/decision.clj:664-684`. A marked key, `gate/decision.clj:849`. A making act, `gate/first_act.clj:166`, `:178`, `:231-233` |
| `:v` | Its form, `act.clj:99`. Its one text, tokens and bytes, `door/declaration.clj:777-795`. Under a plain key nothing more: the gate keeps the text and sets `:v` to nil, `door/declaration.clj:760-762`, `:793`. Absent: an end or a retract, `gate/decision.clj:116`, `:665`. Under a store key, what it says, `gate/decision.clj:421`, `:452`, `:540`, `:579`, `:675`, `:740`, `:945`, `:973`, `gate/first_act.clj:232-251`, `:262`. The row holds its text, `record/rows.clj:118-119` |
| `:replaces` | Its form, `act.clj:100`, and length, `door/declaration.clj:629`. It names no fact of its own act, `door/declaration.clj:703-705`. The row at the place is read, `gate/decision.clj:482`, and must be that fact's, or `:replaced-fact-not-current`, `gate/decision.clj:511-513`. The digest for a yes, to make up an act-id that no fact replaces, `door/digest.clj:231-239` |

## 6. Section 4 of `MACHINE.md` against today

The left column is `proofs/MACHINE.md:65-67`, with its words as `:33-39` define
them.

| `MACHINE.md` §4 | An act today | Where |
|---|---|---|
| **Id** | `:act-id`, `[lane uuid]` | `act.clj:106-107` |
| **Sender** | `:who`, one party: a person, an agent, a run or `:system`. A gate checks no sender; the seam holds it for its own callers | `act.clj:86`, `:356-360`; `src-store/softland/store/README.md:257-264`; `src-runtime/softland/runtime/seam.clj:473-480` |
| her sign-in outcome: **person** | For a person it is the `:who`. The person behind an agent or a run: not found on the act. The seam knows her (the caller's `root`) and sends the act as it came | `src-runtime/softland/runtime/seam.clj:144-157`, `:652-659` |
| her sign-in outcome: **verifier** | not found | the closed list, `act.clj:84-90`, `door/declaration.clj:347-350` |
| her sign-in outcome: **base point** | not found | the same |
| **One place**, a part or the fixed path | `:lane`, one for each act. A part of a lane: not found | `act.clj:87`; a fact's slots, `act.clj:95-100` |
| **Stamp**: the base point | not found | the same closed list |
| **Stamp**: the rules edition | not found | the same closed list |
| **Stamp**: the door's time, on the fixed path | `:door-time`, on every act | `door.clj:286`, `door/additions.clj:109-111` |
| **The items it starts** | No list of its own. In `:facts`, a fact with a value writes the row of its place; under the permission key, at a place that is empty, that gives a permission whose id is its `:e`. A fact's own id is its position, `[act-id index]`, which the act does not write out | `gate/decision.clj:967-976`, `:670`; `act.clj:109-111` |
| **The ids it ends by name** | No list of its own. In `:facts`, a fact under the permission key with no value ends the permission whose id is its `:e`. Anything else that is ended by an id: not found. A retract under a plain key writes a row with no value at its place. A permission for one exact act is spent by the act taken under it, which names it in `:permission` | `gate/decision.clj:114-116`, `:668`; `record/rows.clj:100-101`; `gate/decision.clj:898-921` |
| **The ids it stands on** | `:permission`: one id, or none. More than one: not found | `act.clj:88` |

Three fields of today are not in §4: `:version` (`act.clj:85`); `:based-on`
(`act.clj:89`), which `proofs/MACHINE.md:145-146` names in its §7; and a fact's
`:replaces` (`act.clj:100`), which `proofs/MACHINE.md:140` names there too.

## 7. The rows that the spec left to this step

`proofs/PATH2-BUILD-SPEC.md:29-32` leaves it to this step to hold its rows against
the code.

| Line, row | It says | The code |
|---|---|---|
| 36, `:version` | the edition of the list of parts | The same: `act.clj:32-34` |
| 37, `:who` | the sender; a run is a who | A run is one: `act.clj:340`, `:356-360`. It is what the sending program wrote: `src-store/softland/store/README.md:257-264` |
| 38, `:lane` | the lane, and the partition key | The same: `act.clj:87`, `module.clj:89-90` |
| 39, `:permission` | "unchanged, and required on every act but a lane's making act" | Today a gate also hears two other kinds of act that name none: one that only ends permissions its author holds, and the system's that only writes the lane's limits. `gate/decision.clj:308-315` (run, for the second) |
| 40, `:based-on` | "No gate reads it for a verdict" | What it says is read by none. Its form, count and lane ids can refuse the act: section 5 |
| 41, `:facts` | key → value, or retract | A list of `{:e :k :v :replaces}`: `act.clj:90`, `:95-100`. A third state of a fact: not found |
| 43, because-of | a reserved key inside `:facts` | Not found among the store's six keys, `door/declaration.clj:252-287`. As a part it is refused `:unknown-part`; check `test-store/softland/store/act_proof.clj:176-178` |
| 50, `:act-id` | the digest of the six parts; the writer cannot choose it; same parts, same id | None of the three: section 1 |
| 50, a second arrival | writes nothing, and gives the standing answer | The same: `gate/walk.clj:231-235`, `door/words.clj:100-114` |
| 51, `:door-time` | the door's clock | The same: `door.clj:169`, `:286` |
| 52, `:door-base-point` | new | not found |
| 53, `:rules-edition` | new | not found |
