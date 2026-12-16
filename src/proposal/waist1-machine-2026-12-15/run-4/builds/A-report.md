# A · report: the act, its ids and digests, and the door before the depot

15 December 2026. A session's report of the build of brief A (`R4/builds/A.md`),
run by S2 (`R4/track-s/S2-build-A.md`), on the branch `path2/act-door`, made
from `fix/store-confirmed-bugs` (`e2aec3b8`). `R4` and `R3` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-3` in the main tree;
the branch holds no `run-4/` but this file. A session does not judge its own
build: a fresh session should review the diff (`e2aec3b8..path2/act-door`).

## In short

- **Done.** All 22 sentences of brief A's "What done is" print `PASSED`
  (act proof 40 checks, door proof 28, no failure), and each was shown red once
  under a break of its own rule (table below). The code, both proofs and the
  door's README are commit `917033f4`; this report is the commit after it.
  Nothing merged, nothing pushed.
- **Before building.** Shapes' first list is empty. S4 names no break in a file
  that A changes. Brief A held against Sid's answers: every form traces to an
  answer, and its departures are the lines that shapes marks as a session's and
  his to stop (the kind word in each hash; F2's `[:person id]`; F3's "who signed
  in"). No stop was needed.
- **Not built as the brief says, two points.** The door's half of sentence 19 is
  built; the wire's reader, which reads a frame before the door, is not covered
  (S4's S-1). `door-proof` is now a pure proof, as the brief's command
  (`-M:store`) has it: the door's Rama calls (append, depot read, answer read)
  are held by no proof on this branch until brief H wires the gates.
- **For Sid.** Four new ceilings and one new rule of a number's form (below);
  today's per-lane limits have no home in edition 1 and are gone; today's
  permission value loses `:give` as a set (with `:everyone`) and `:owner`.
- **What breaks.** Every other proof of the store fails at compile, at
  `record/rows.clj:219` (`declaration/permission-value`, gone). The runtime, the
  wire and the command line do not compile against the new form. The list is
  below.

## Step 0: the audit against the branch

`audit-act-door.md` (of `main` at `6c953f86`) was held against the branch as it
stood on 15 December. `main` has no commit under `src-store/`, `test-store/`,
`src-wire/` or `src-runtime/` since the branch left it, and nothing else had
changed since the audit. What the branch changed of what the audit says:

- **`act.clj`** (mend 1): a number is held as it arrived, by its bits
  (`max-number-bits`, 217,706); `stripped` takes a decimal's zeros in powers of
  ten; `conform-parts` looks up no key that is no keyword. The audit's line
  numbers in `act.clj` still hold for the form (85 to 111).
- **`door/declaration.clj`**: a fifth stray word, `:lane-of-the-other-gate`
  (mend 4); `max-token-text`'s note names the bits. `:arrived-act` moved from
  lines 347 to 350 to 354 to 358.
- **`door/text.clj`**: a number over the bits is written `#number-too-long`.
- **`door/weight.clj`**: a big number is weighed from its bits.
- `door.clj`, `additions.clj`, `digest.clj`: unchanged, so every audit line on
  the act id, the digest and the stamps held as written: `[lane uuid]` with a
  random UUID (`door.clj:256`, `:273`, `:285`), a digest that covers the act id
  (`:290`), two additions (`additions.clj:109-111`).

## What was built

All in `src-store/softland/store/` unless named.

1. **The act's form** (`act.clj`). Nine fields: `:version` 1, `:who`, `:lane`
   and `:pick` (UUIDs), `:place` of four kinds (`[:part id]`, `[:fixed-path]`,
   `[:policy]`, `[:person <person>]`, the last two only in the base),
   `:stands-on` (a list of ids, each once), `:based-on` (any value the store can
   hold, kept as sent), `:facts` (one list of rows and items), `:ends` (a list
   of ids, each once). `:based-on` and `:ends` may be left out (`{}`, `[]`). A
   row is `{:e :k :v}` or `{:e :k :is :hide|:inherit}`, with `:replaces <row
   id>` optional. An act in the list of six before is refused
   `:old-list-of-fields`. `:permission`, the door's stamps and her signature
   are `:unknown-part` on the act.
2. **The kinds** (`act.clj`, `kinds`, `shapes`). Seventeen store keys, each
   with its payload declared as data, as `R4/shapes.md` §6 gives them: given
   and lent permissions, a narrowing, an ownership, an owner state, the lane's
   open, a voice, a challenge, an "I am here", a setting, a limit, a piece of
   the policy, a hand, a key, the leave for a new first key, whose agent, a
   right to make lanes. Settings by name: `:depot`, `:builds-on`,
   `:marked-keys`, `:who-may-read-acts`; pieces by name: `:cap`,
   `:longest-chain-of-lends`, `:who-may-make-a-lane`, `:pace-of-making-lanes`,
   `:door-distances`, `:sign-in-way`. A stored rule, a global rule, a release, a
   hold, a row with `:digest` and an act with `:cause` or `:because-of` are
   refused `:waits-for-a-later-edition`.
3. **The ids** (`door/ids.clj`, new). `id-of` makes an act's (sender, lane,
   pick), a lane's (maker, pick), an agent's and a run's (person, pick) and an
   item's (act id, index) id: SHA-256 of `softland/id/<kind>` and each input as
   ` <bytes>:<text>`, the first 16 bytes as a UUID of version 8 with its
   variant set. `made-from?` is the check. `base-lane` is `(lane-id :system
   #uuid "00000000-…-000000000000")`, written beside the function with its
   note. `party` and `party-uuid` write and read `:agent.<id>`, `:run.<id>`.
4. **The two digests** (`door/digest.clj`). `digest`/`hex-of` is law 54's: of
   the thing without the five stamps and `:signature`, in the one text. 
   `content-digest`/`content-hex` is of `:version`, `:place`, `:facts`, `:ends`
   in their one form (`act/content`), 32 bytes; it replaces `hex-for-a-yes`.
   `weighed` keeps its walk and now leaves the stamps and signature out of the
   digest and adds their bytes to the weight.
5. **The stamps** (`door/additions.clj`, `door.clj`). `prepared` adds
   `:act-id`, `:door-time`, `:rules-edition` (1), `:base-point` (what the
   opener's function gives for the lane) and `:signed-in` (as the caller gives
   it, in its form), and nothing else. The door makes no random UUID.
6. **The ceilings** (`door/ceilings.clj`, new). `over` gives nil or the first
   ceiling broken: the counts of `:facts`, `:stands-on`, `:ends`, `:based-on`
   (each counted to one past its ceiling), then one walk that stops at the first
   fault: depth, id length (keywords outside a value), token length (keywords
   in a value), bits of a number, trailing zeros of a decimal, bytes. The door
   calls it first; `declaration/check` calls it first too.
7. **The signature** (`door/signature.clj`, new). `fault` checks an Ed25519
   signature over law 54's digest against `{:scheme :public}`; another scheme is
   `:scheme-not-known`. The door does not call it.
8. **The pacing** (`door/pacing.clj`, new). `room?` always leaves room for an
   act that only takes away and an "I am here"; a making act needs room under
   `:lanes-made` as well as `:acts`.

## The 22 sentences

Each `PASSED` line is from the runs of `917033f4` (`clojure -M:store -m
softland.store.act-proof`, exit 0, "40 passed, 0 failed"; `… door-proof`, exit
0, "28 passed, 0 failed"). Each red line is from a run on a scratch copy of the
tree with one break applied to the source, the worktree's file restored after
(script and results in this session's scratchpad, lost at a restart).

| # | Proof | Break shown red | The red line |
|---|---|---|---|
| 1 | act | `ids.clj`: hash only the first input | `FAILED [A 1] For each kind of id, the same inputs give the same id, and another input gives another.` (36 passed, 4 failed) |
| 2 | act | `ids.clj`: the agent's and run's word made "lane" | `FAILED [A 2] An id of one kind is never equal to an id of another kind made from the same inputs: …` (38, 2) |
| 3 | act | `made-from?` true whenever an id is made | `FAILED [A 3] The check of an id says yes for the inputs it was made from and no for any other …` (39, 1) |
| 4 | act | `item-id` gives `[act-id index]` | `FAILED [A 4] An item's id is made from its act's id and its index in :facts, …` (34, 6) |
| 5 | act | `:place-in-its-lane` always true | `FAILED [A 5] An act with no place, or with a place of none of the four kinds, …` (38, 2) |
| 6 | act | `:stands-on-names-each-once` always true | `FAILED [A 6] :stands-on is a list of ids: …` (38, 2) |
| 7 | act | `:each-row-says-one-state` always true | `FAILED [A 7] A row that is a value, a hide or an inherit goes in and comes out as it was; …` (39, 1) |
| 8 | act | `old-list?` never asked | `FAILED [A 8] An act in today's list of fields is refused for its form, with its word.` (39, 1) |
| 9 | act | `:based-on` shaped as a map of ids to stamps | `FAILED [A 9] :based-on is kept as it was sent, and no form, count or id in it gets an act refused …` (38, 2) |
| 10 | act | `:cause` an optional value | `FAILED [A 10] An act that carries a cause is refused for its form.` (37, 3) |
| 11 | act | a waiting kind taken | `FAILED [A 11] Each kind of edition 1 goes in and comes out; …` (39, 1) |
| 12 | door | law 54's digest keeps the signature | `FAILED [A 12] Law 54's digest is of what she sent: …` (26, 2) |
| 13 | door | the content digest covers `:who` | `FAILED [A 13] The content digest is the same for two acts that differ only in :who, …` (27, 1) |
| 14 | door | the door adds `:session` | `FAILED [A 14] The door adds the five stamps and nothing else; …` (23, 5) |
| 15 | door | a random act id stamped | `FAILED [A 15] The act id the door stamps is the one made from her :who, :lane and :pick.` (27, 1) |
| 16 | door | base point stamped one ahead | `FAILED [A 16] The base point the door stamps is never ahead of the one its function gave it.` (25, 3) |
| 17 | door | `:signed-in` takes `:email` and `:token` | `FAILED [A 17] No record holds a token or an email: …` (25, 3) |
| 18 | door | depth ceiling raised to 100,000 | `FAILED [A 18] A thing over a ceiling (…) is turned away with nothing appended and no digest taken.` (25, 3) |
| 19 | door | trailing zeros not checked | `FAILED [A 19] The door turns away the heaviest thing that fits in a frame …` (25, 3) |
| 20 | door | the door refuses an act that stands on nothing | `FAILED [A 20] The door asks nothing about standing: …` (27, 1) |
| 21 | door | every signature accepted | `FAILED [A 21] A signature over law 54's digest by a key is accepted for that key …` (27, 1) |
| 22 | door | an "I am here" and a taking away paced as acts | `FAILED [A 22] The pacing leaves room for an act that only takes away …` (27, 1) |

Sentence by sentence, what the run shows:

1. Five kinds: same inputs, same id; another sender, lane, pick, maker, person,
   act id or index, another id (16 comparisons, all as expected).
2. A lane's, an agent's and a run's id from `:person.asha` and one pick: three
   ids.
3. `made-from?` is yes for each kind's own inputs (5) and no for thirteen
   others, a wrong kind and a nil pick among them.
4. `item-ids` of the same act twice are equal, three distinct UUIDs, none the
   pair; a `:replaces` given as `[act-id 0]` is refused `:replaces-not-16-bytes`.
5. No place, and eight shapes of no place, are `:place-not-one-of-four`; the
   policy and a person's record outside the base are `:place-only-in-the-base`;
   `[:part :notes]`, `[:part <uuid>]`, `[:fixed-path]`, and in the base
   `[:policy]` and `[:person :person.asha]`, come out as given.
6. A set, one id, a keyword, a list of lists, and no `:stands-on` are
   `:stands-on-not-a-list-of-ids`; an id twice is
   `:stands-on-names-an-id-twice`; `:permission` is `:unknown-part`.
7. A value, a hide, an inherit, each with and without `:replaces`, come out as
   given; `{:e :k}`, `:v nil`, a value with `:is` (both slots) are refused; `:is
   :gone` is `:row-slot-not-hide-or-inherit`.
8. Four acts of the old six fields, with and without `:permission`, are
   `:old-list-of-fields`.
9. Nine shapes of `:based-on` (negative stamps, pairs, a vector, a string,
   another lane's ids, 4,096 entries) are taken, and the one form holds each as
   sent; on the record (door proof) each is `identical?` to what was sent and
   the gate's check takes it.
10. `:cause`, `:because-of` and a nil `:cause` are `:waits-for-a-later-edition`.
11. 28 items, every one of the 17 kinds, come out in their one form; the five
    waiting things are `:waits-for-a-later-edition`.
12. One act through two `prepared` calls, at two times, base points 4812 and
    4900, two sign-ins, signed by two keys: one digest, equal to `hex-of` of
    both records and of the act, and to the gate's `weighed`; eight changes
    (pick, place, stands-on, based-on, a value, ends, `:based-on` left out,
    facts as a list) give eight more digests.
13. Six acts that differ in `:who`, `:pick`, `:lane`, `:stands-on`, `:based-on`
    or lack them share the content digest; four that differ in version, place,
    a value, or ends do not (version 2 has none); it is 32 bytes.
14. The record's new keys are the five stamps; the record without them equals
    her thing; her pick, her signature and her facts are the same objects.
15. The stamped act id equals `ids/act-id` of her who, lane and pick, passes
    `made-from?` and the stray test, and is the same at another time and point;
    another pick gives another; a record with another act id or another pick is
    `:act-id-not-made-from-the-act`.
16. Functions giving 0, 7, 4812 and `Long/MAX_VALUE` are stamped as given; -1,
    a string, a double, a throw, and no function are `:stamp-the-base-point`;
    the function is asked for the act's lane.
17. The gate's check refuses `:token` and `:email` on the record, in
    `:signed-in`, in `:signature` (`:unknown-part`); the door refuses a sign-in
    with `:email` or `:token` (`:stamp-the-sign-in`); `act/parse` refuses
    `:email`.
18. For each of the ten ceilings, a thing one past it gives `{:could-not
    :fit-the-ceilings :ceiling <name>}`, the one text was fed 0 times; a thing
    just within is appended and its digest taken. The gate's check gives each
    ceiling's word for the same things.
19. Printed: "800 decimals of a 1 and 10,000 zeros, one in each of 800 rows,
    turned away in 0.106 ms, the bound 100 ms"; "in one row's value … 0.168 ms";
    "a value 600 sets deep turned away in 0.035 ms". 800 such decimals are
    8,003,893 characters of EDN, within a signed-in frame (29,884,416).
20. Four acts from senders with no standing (no ids, an id nobody gave, an
    agent nobody recorded, `:system` on the base's policy) are appended; an act
    the gate will refuse for its form is appended and the gate's check refuses
    it `:row-says-two-states`.
21. The signature holds for its key and digest, and for the digest of the
    record with its signature and stamps on; another key, another digest, a
    flipped bit, a hex digest and bytes that are no hex do not hold; `:rsa` is
    `:scheme-not-known`; a short key is `:key-malformed`.
22. At four paces, from zero to a million, a taking away and an "I am here"
    always have room; a making act is paced by `:lanes-made`; any other act by
    `:acts`.

## Every change beyond the brief

From `git diff --stat e2aec3b8 917033f4` (14 files, 2,828 insertions, 4,316
deletions):

| File | Beyond the brief |
|---|---|
| `act.clj` (653) | The engine gains `[:entry kinds waits row]` and `:seq-of` takes `{:max n}`. `party-kind` now requires an agent's and a run's id to be a UUID (R1 makes it a hash). New leaves: `:holder` (not `:system`, law 23), `:person-party`, `:borrower-party`, `:plain-key`, `:word`, `:key-hex`, `:hex`. Two rules kept from the list before in new words: one row per cell in one act (`:cell-named-twice`, today's `:place-named-once`), and no row replaces an item of its own act (`:replaces-own-item`). `:empty-act` when an act starts and ends nothing. `:v nil` is no value. `rules-fault`, `content`, `row?`, `kind-of`, `store-key?` are new public functions. |
| `door.clj` (398) | `act-id-for` and `act-ids-for` are gone. `open` takes `{:base-point f :read-every-ms n}`; `send-act` takes the thing and the sign-in; `send-acts` a list of things and one sign-in; `answer-of` takes the lane as well as the act id, and calls the module's query with `lane act-id`. It requires nothing of `gate/` or `record/` now: the depot a lane starts with is in `additions.clj` (`depot-at-making`, `depot-as-said`), a second copy of `gate/first_act.clj`'s, which still compares with `:base`. |
| `door/README.md` (385) | Written again for what the code now does. |
| `door/additions.clj` (221) | Holds the door's whole step before the depot as one pure function (`prepared`), so that the pure proof holds it. `rules-edition` 1. |
| `door/ceilings.clj` (266, new) | The walk counts a thing's bytes as its one text has them or fewer (numbers from their bits and digits), not by `weight.clj`'s measure, so that no act within today's other ceilings is turned away. `refusal-words` for the gate. |
| `door/declaration.clj` (926) | Removed: the lane's limits (`default-limits`, `floor`, `size-words`, `lane-limits`, `limits-value`, `held-to`), the store-key table and its rules, `permission-value`, `owner-allows`, `act-id-in-lane?`, `ceiling`. New: `stamp-parts`, `beside-parts`, `text-ceilings`, the rule `:signed-in-is-the-sender` (shapes line 8), the stray word `:act-id-not-made-from-the-act` in place of `:id-too-long` and `:act-id-of-another-lane`. In the checked one form a row with a value holds `:text` and no `:v`; an item keeps its payload, whose text counts in `:act-bytes`. |
| `door/digest.clj` (315) | `hex-for-a-yes`, `hex-of-the-act`, `act-for-a-yes` gone. `readable-hex-of` also reads the stamps and the signature for half a surrogate pair. |
| `door/ids.clj` (180, new) | as built. |
| `door/pacing.clj` (54, new), `door/signature.clj` (87, new) | `signature/public-hex`, for her tool, beyond the brief. |
| `door/text.clj` (22) | `max-depth` is `act/max-depth` and 4 (was 3): a kind's payload is one collection deeper than a fact. A note that the ceilings turn away a number over the bits before a digest. |
| `door/words.clj` (64) | Ten words: new `:fit-the-ceilings`, `:stamp-the-sign-in`, `:stamp-the-base-point`; `:make-an-act-id` now names `:who`, `:lane` or `:pick`; a word can carry `:ceiling`. |
| `test-store/…/act_proof.clj` (1,081) | Written again for the new form. |
| `test-store/…/door_proof.clj` (2,492) | Written again as a pure proof. The cluster proof of the door that it was (299 checks on the branch) is gone from this file; see "Not built as the brief says". |

`weight.clj` and `wait.clj` are unchanged.

## Choices for someone who uses Softland, and where each lives

| Choice | Where it lives |
|---|---|
| The ceilings, old and new (`ceilings.clj`) | Code only we can change; the floor of law 49. Numbers under them are the base's policy as data when pieces for them exist. |
| A decimal ends in 64 zeros at most | Code. Its normal form (`1E+10000M`) always passes. |
| A row's `:v nil` is no value: a person cannot keep nil as a value; she hides or inherits | Code (the form). |
| One row per cell in one act | Code (the form), carried from the list before. |
| Settings are four names, each with its value's shape | The names and shapes are code; each value is a fact an owner sets. |
| The pieces of the policy are six names, each with its value's shape | Names and shapes code; values are facts the base's owners set by T. |
| A limit counts the items started, only (`:counts :items-started`) | Code until finer counts are data (law 43, section L); `:at-most` is a fact. |
| A permission's rights are three booleans; `:give` is the right to give what she holds | Code (the form); each right is a fact of the permission. |
| `:system` holds nothing (law 23) | Code (the form). |
| The pacing: room for a taking away and an "I am here" at every pace | Code (law 58). The pace of making lanes is a fact of the base's policy; the pace of other acts is the runtime's. |
| The rules edition stamped, 1 | Code. |
| The base's id, from `:system` and the pick of zeros | Code, kept for good. |
| Ed25519 the one scheme | Code; the scheme is a fact of each key, so a later edition adds one. |

## What could not be built as the brief says

1. **Sentence 19 reaches the door, not the frame.** The door turns both things
   away in under a millisecond, but a frame is read before the door by the
   wire's reader, which builds each set and map, and Clojure hashes each
   decimal in them with the JDK's strip: about 0.9 s for a decimal of 65,533
   zeros (S4, S-1). `src-wire` is in no brief's files. Position: the same
   ceiling at the wire, a decimal token whose digits end in more than 64 zeros
   is no frame, so the wire and the door agree; Sid's to place.
2. **The door's Rama calls are held by no proof on this branch.** The brief runs
   `door-proof` with `-M:store`, which has no Rama, and the gates and module do
   not compile against the new form (brief H). So the proof holds `prepared`,
   the door's whole step before the depot, and `door.clj` was only loaded with
   Rama (`clojure -M:store-module -e "(require 'softland.store.door)"`, which
   loaded). The append, the depot read, the answer read and the acks are not
   run. Position: brief H's module proof holds them, through `door.clj`, once
   the gates take the form; the query `answer-by-act-id` must then take a lane
   and an act id.
3. **`:based-on` is held to being a value the store can hold.** A ratio, a Java
   object or a value 257 collections deep is refused `:malformed`. That is the
   floor of anything in the record (the depot must keep it as sent and its one
   text must write it), not a check of its form, count or ids.
4. Nothing else. Every session's line of shapes' third list was built as
   written.

## What comes to Sid

- **Ceilings new with this list of fields**, each a session's: `:stands-on`
  1,024 ids and `:ends` 1,024 ids (as `:facts`); a thing's bytes 25,165,824
  (18 MiB of values and 6 MiB of form, the wire's own arithmetic); a decimal's
  trailing zeros 64 (S-1; without it the act of 800 decimals is not turned
  away); a thing's depth 260 (today's 256 and the four collections a value sits
  in). No ceiling of today changed its number.
- **Today's fields that the laws do not name, kept or dropped:**
  - dropped: the lane's limits fact (`:softland.store/limits`, six per-act
    numbers per lane with defaults 256 facts, 1,024 based-on, 64 KiB a value,
    18 MiB an act, 64 builds-on, 32 marked keys). Edition 1 has no home for
    them: law 49 makes ceilings the code's, law 9 makes numbers under them the
    base's, and shapes' pieces do not list them. An act is now held only to the
    code's ceilings.
  - dropped: in a permission, `:give` as a set of rights with `:everyone` (may
    give to everyone), and `:owner` (now the ownership kind); `:given-by` and
    `:under` leave the payload (the gate writes who gave it; `:from` names what
    it was given or lent from).
  - dropped: the `[lane uuid]` act id, and the digest that covered it.
  - kept as settings: depot, builds-on, marked keys, who may read acts.
  - kept: `:door-time`, whose name is still a session's.
- **Session lines that could not be built as written:** none.
- **His answers that could not be built as said:** none. Two wordings of the
  laws do not fit the form as answered: law 57's "one person's keys" (F2; the
  form says `[:person id]`, which holds either wording) and law 31's "person
  id" (F3; the outcome names the party who signed in). F1 is not built here.

## Brief H's proofs that now fail, and why

Run on the branch at `917033f4`:

| Proof | How it fails |
|---|---|
| `pure-proof`, `read-path-pure-proof`, `permission-proof` (`-M:store`) | Compile: `record/rows.clj:219`, no such var `declaration/permission-value`. |
| `mends-proof` (`-M:store`) | Compile: `gate/first_act.clj:102`, the same var. |
| `module-proof`, `read-path-proof`, `run-again-proof` (`-M:store-module`) | Compile, at `rows.clj:219`. `read-path-proof` and `run-again-proof` ran behind the cluster lock and failed there before starting a cluster. `module-proof`'s run waited behind other sessions' runs on the lock and I stopped it; loading its namespace with Rama on the path, which starts no cluster, fails at the same line. |

Why: the gates, the record and the read path read the list of fields before
(`:permission`, `[lane uuid]` act ids, the store-key table, the lane's limits,
the digest for a yes). Every name of my files that another file uses and that
is gone:

- `record/rows.clj`: `declaration/act-id-in-lane? ceiling permission-key permission-value`
- `gate/walk.clj`: `declaration/held-to`
- `gate/decision.clj`: `declaration/ceiling lane-limits limits-key permission-key second-write-settings setting-keys store-key?`, `digest/hex-for-a-yes hex-of-the-act`
- `gate/chain.clj`: `declaration/permission-key`
- `gate/first_act.clj`: `declaration/floor lane-limits limits-key owner-allows permission-key permission-value`
- `read_path/query.clj`: `declaration/default-limits store-key?`; `read_path/answer.clj`: `declaration/store-key?`
- tests: `permissions.clj`, `read_path_proof.clj`, `module_proof.clj`, `pure_proof.clj`, `line_statements.clj`, `permission_proof.clj`, `gate_measures.clj`, `read_path_pure_proof.clj`, `run_again_proof.clj` use the same names, and `door/act-id-for`, `door/act-ids-for`, `additions/reading`, `series-word`, `thing-to-append`, `digest/act-for-a-yes`.

## The callers outside the store

- **`src-runtime`**. `seam.clj`: `door/act-id-for` is gone; `send-act` takes
  `(thing signed-in)`, `send-acts` `(things signed-in)`, `answer-of` `(lane
  act-id digest wait)`; `declaration/limits-key`, `owner-allows`,
  `permission-key` are gone. Every act it builds needs the new form (`:pick`,
  `:place`, `:stands-on`, kinds in place of permission facts), and each send a
  sign-in outcome `{:who :verifier :at}`, where `:verifier` is the id of a
  sign-in way's piece of the base's policy. `main.clj:99`: `door/open` needs
  `:base-point`, a function from a lane to the base point that its task holds.
  `sign_in.clj`: `owner-allows`, `permission-key` gone; its making act and
  setup acts need the new form, and the base's first acts are F1's.
  `test-runtime/pure_proof.clj` counts `door/send-acts?` in the seam's text.
- **`src-wire`**. `words.clj`: `declaration/ceiling` and `limits-value` are gone
  (the frame's arithmetic reads `(:act-bytes declaration/ceiling)`; the number
  is now `(:act-bytes declaration/text-ceilings)`); `:send` carries an act id
  that is now made from the act, so the word need not carry one; `:answer`
  names the shape `:act-id`, which `act/shapes` no longer declares, and needs
  the lane. `frame.clj` loads (it uses `act/well-formed-string?` and
  `declaration/max-token-text`, both kept); S-1 is its.
- **`src-command`**. `main.clj`: `declaration/permission-key` gone; its acts and
  its journal of act ids need the new form, a journal of picks.
- **`src-auth`**. No name of mine. Its records `:own-lane` and `:making-uuid`
  become picks from which ids are made (S4, A-4).
- **Pages not in my files that this makes false**: `src-store/README.md` and
  `src-store/softland/store/README.md` where they describe the act's form and
  the door; `test-store/softland/store/README.md`, which maps `door-proof` as a
  cluster proof.

## What I read, what I ran, what I assumed

- **Read.** S2's brief, brief A, `R4/shapes.md` whole, `R4/review-fix-branches.md`
  whole, `R3/sitting-2-answers.md`, `R3/replies-after-run-3.md`,
  `R3/next-edition.md`, `proofs/LAWS.md` whole (fifth pass), ledger rows K019,
  K023, K030, K053, K218, K228, K258, `audit-act-door.md` whole,
  `audit-module-rama.md` items 12 to 14, the repository's and the store's
  `CLAUDE.md`, the build style, and every file I changed as the branch had it.
  Of `proofs/Machine/Core.lean`, lines 90 to 300 (`Party`, `Place`, `Covers`,
  `Right`, `ActId`, `Kind`, `RowVal`, `Seat`, `OwnerState`), after the build:
  the build agrees with each (a right is a cover and three booleans, false by
  default; four places; the owner state's fields and defaults); the core's
  separate kinds `signInWay`, `cap`, `lendMax`, `lanesBy` are pieces of the
  policy by name here, as shapes §6 has them. Of `src-store/README.md`, the
  decision of 28 November on the form of an act. Not read: the other
  "Decisions of …" sections that the brief names, and `Core.lean`'s lines 30
  to 89 and 301 to 450; their substance was taken from shapes, which cites
  them field by field.
- **Ran.** Both proofs at `917033f4` (above); the 22 red runs; the other pure
  proofs and the loads of the cluster proofs (above); a load of `door.clj` and
  the new namespaces with Rama on the path; a scan of every caller for names of
  my files that are gone. No cluster was started.
- **Assumed.**
  - That brief H gives the door a base-point function whose value the lane's
    task holds; the door stamps what it is given.
  - That a frame's reader and Rama's read of a depot's record cost what S4
    measured; the trailing-zeros ceiling was chosen from that, not run on Rama.
  - That the time bound of sentence 19 (100 ms) is for the door's step; it does
    not include the wire's reader.

## Commits

- `917033f4`: the form, the ids, the digests, the ceilings, the door, the
  signature, the pacing, both proofs and the door's README.
- The commit that adds this report, after it.
