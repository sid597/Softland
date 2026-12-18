# Brief C, part C1: the callers on the new list of fields

Branch `path2/callers`, made from `path2/store` at `085f8697`. Four commits,
one per concern, and this page. Nothing is merged or pushed.

| Commit | What |
|---|---|
| `40297644` | The wire: S-1 refused; the words carry no act id on a send and the lane on an answer; `:make-lane` is no word; `softland.wire.acts` builds acts. |
| `8564c2e1` | Auth: one pick, `:own-lane-pick`, in place of the lane's id and the making act's UUID. |
| `968dc203` | The runtime: its acts come from `softland.wire.acts`; the seam sends with a sign-in outcome and asks answers by lane and act id; the system sends no act. |
| `2c34ea05` | The command line: acts with picks, `--stands-on` and `--part`; `lane new` sends its own making act; the journal keeps picks. |

## The four sentences of C1

Each was shown red once, and each prints `PASSED` now.

1. **No caller writes or reads an act id of the form before.**
   `command_pure_proof.clj`, `before-checks`. It scans the runtime, the
   command line, Auth and the wire, with strings and comments left out, for
   `act-id-for`, `permission-key`, `owner-allows`, `limits-key`,
   `making-uuid`, `send-as-system`, `:make-lane`, the old permission parts,
   and an act sent beside an act id. It also checks that every kind of act
   the callers build parses (`act/parse`), with a pick and no act id.
   Red: the same scan of the tree at `085f8697` found 64 places, among them
   `seam.clj` `send-as-system`, `act-id-for`, `making-of-a-lane`,
   `permission-key`, `owner-allows` and `limits-key`.
2. **The same act sent again after a crash of the command line gets the
   first answer.** `command_pure_proof.clj`, `crash-checks`. It sends a file
   of three acts through the real `send-file!` with a stand-in store. That
   store prepares each act with the door's own `additions/prepared`, so the
   act id comes from who, lane and pick, and it keeps the first answer per
   act id. The process "dies" after the store took the acts, and a new run
   sends the file again. Result: the same act ids, answers 1, 2 and 3, and
   three acts taken in all. Red: with a journal that keeps no pick, the
   answers were 4, 5 and 6 and the store took 6 acts.
3. **The frame of S-1 is refused in under 10 ms.** `test-wire` pure proof.
   Red at `085f8697`: reading 1, 2, 4 and 8 decimals of 65,533 zeros in a
   set took 976 ms, 1,792 ms, 3,568 ms and 7,123 ms. Nine of them as the
   keys of a map took 8,007 ms, and one in an act's row 892 ms. Now each
   frame is `[:no :a-decimal-with-too-many-zeros]` in 0.9 to 2.3 ms on a warm
   reader. One caveat: the first frame that a fresh JVM reads takes 17 to
   24 ms while the scan is compiled. The check times a reader that has
   refused one such frame before, as a running wire has, and its sentence
   says so.
4. **No record of Auth holds a lane's id or an act's id that it did not
   make from a pick.** `reference_proof.clj`. It checks the fields of all
   40 record classes of `softland.auth.schema` and the keys of the
   reference's state after two persons entered. Red: run against the
   schema and reference at `085f8697`, it found 12 fields. Among them were
   `RootEntered` `own-lane` and `making-uuid`, `AccountLinked`,
   `AccountLinking`, `EnterEvent`, `SignInRec` and `LiveSignIn`, and the
   reference's `:own-lane` and `:making-uuid`.

## The pure proofs

| Proof | At the branch's head |
|---|---|
| `clojure -M:wire -m softland.wire.pure-proof` | 51 passed, 0 failed |
| `clojure -M:auth -m softland.auth.reference-proof 7` | 239 passed, 0 failed |
| `clojure -M:auth -m softland.auth.module-check` | 51 passed, 0 failed |
| `clojure -M:auth -m softland.auth.module-harness reruns` (no cluster) | 14 passed |
| The Auth module held to the reference on an in-process cluster, behind the lock (`module-check 11 200 …/launch-module`) | 3 passed: 200 histories in 185 s |
| `clojure -M:runtime -m softland.runtime.command-pure-proof` | 54 passed, 0 failed |
| `clojure -M:runtime -m softland.runtime.pure-proof` | **does not load on this branch**; 40 passed, 0 failed over scratch stand-ins (below) |

**The runtime's pure proof waits on brief H.** At `085f8697`,
`softland.store.read-path` and `softland.store.module` do not load:
`gate/first_act.clj:102` names `declaration/permission-value`, which
brief A removed. That file belongs to brief H. The seam requires the
read path, and `main` requires the module, so the runtime's pure proof
cannot load until H changes them. Before this branch it failed earlier, at
the wire (`words.clj:73 No such var: declaration/ceiling`).

I ran the proof with two scratch namespaces put before the store on the
classpath: a read path whose functions give a word, and a module whose
`Store` is nil. These are under the session's scratch folder and are not
committed. Over them, the runtime's files load and all 40 checks pass,
the series of acts sent through the door's real `send-acts` among them.

## What was built

- **The wire.**
  - `frame.clj` refuses, as no frame, a decimal token whose digits end in
    more zeros than the door's `:trailing-zeros` ceiling (64). It reads that
    number from `softland.store.door.ceilings`, so the wire and the door
    hold one number. The check runs in the same single scan that bounds a
    token's length, before the reader builds a set or a map. A decimal
    inside a string or a comment is let through, and zero (`0.000M`) is not
    counted. `token-fault` and `decimal-zeros` are public, so a later
    reader can reuse them.
  - `words.clj`:
    - `:send` has no `:act-id`, and `:answer` takes `:lane`, `:act-id`
      (a UUID) and `:digest`.
    - The word `:make-lane`, with its `:limits`, is gone.
    - `max-frame-bytes` is the door's thing-bytes ceiling, plus one
      part's room for each of the 65,536 parts, plus 64 KiB. The check at
      the ceilings fills a real act to within 64 KiB of the bytes ceiling.
  - `acts.clj` (new) is the one builder of the acts that a tool sends most:
    a lane's making act (`making`, with her ownership and a first owner
    state), rows (`rows`), and a right given or lent (`permission`). The
    runtime and the command line build each of these kinds here.
- **Auth.** `enter` takes and gives `:own-lane-pick`, and every record
  that held `own-lane` and `making-uuid` holds that one pick. One pick is
  enough because the store makes the lane's id from her and the pick, and
  the making act's id from her, the lane and the pick (`R4/shapes.md`,
  line 7). `who-is` gives `:own-lane-pick`. The spec (`SPEC.md`) and
  `QUESTIONS.md` say so in a dated paragraph each. Sid's line of 15
  December, which closed question 4, is kept as written.
- **The runtime.**
  - The seam sends each act with the outcome of its who's sign-in. That
    outcome comes from a function the opener gives (`:signed-in`); with
    none, the door says `:stamp-the-sign-in`.
  - An answer is asked by lane and act id.
  - A series is sent under its first act's who. An act of another who in
    the series is `:send-as-another`, and nothing is sent.
  - `send-as-system`, `make-lane-now`, `act-id-of`, `lanes-paced` and the
    numbers `:lane-window-ms` and `:max-lanes-made-per-sign-in` are gone.
  - At her first sign-in, her own lane's making act is hers, with her as
    maker and owner (law 55). `send-her-making` sends it for her, and
    takes only a making act whose lane is made from her and its pick.
  - The caller keeps her pick, and gets her own lane and her ownership
    from it (`own-lane-of`, `ownership-of`).
  - Her name is a row in the tools' default part of her lane, standing on
    her ownership.
  - What her yes lends is a `:softland.store/lent` of the rights she ticked,
    from her ownership, under a pick made from her root and the sign-in.
    For one root and sign-in, that pick has the same value the act's UUID
    had before.
  - `setup!` now only invites the first person in Auth and says whether
    the base is made. It no longer sends the system's base acts.
- **The command line.**
  - `write`, `give` and `lane new` build their acts with `softland.wire.acts`.
  - `--permission` is replaced by `--stands-on`, and `--part` is new.
  - `give` lends when the giver or the holder is an agent or a run, and
    gives otherwise.
  - `lane new` sends its own making act, with this program as maker and
    her as owner.
  - `send`'s journal keeps `{:who :act :pick}`. A journal of the form
    before (`:uuid`) cannot be read, so it is not written over. A file's
    act that holds its own `:pick` keeps it.

## Changes beyond the page

- `src/proposal/runtime-2026-11-21/spine/auth/SPEC.md`. Auth's contract
  names the pick, and the making act is hers. A dated paragraph says why.
- `http.clj`. What a yes lends is a set of rights, found by the lend's item
  id (`lent-at-yes`). It reads a right of the `:held` answer as a key of
  the entry or of its `:allows` (`rights-of`). The command line's
  `allowing` does the same. The `:held` answer's form belongs to the read
  path, which is brief H's, so both readings are a guess at it (see below).
- I fixed three checks of the wire's pure proof that always passed: they
  handed a vector or `true` where a test was expected. Two of the
  command line's checks read an old act id, `[:lane uuid]`, and a fact
  shape `:fact`; they now read `:row`.
- `test-runtime/…/README.md`: the row of `make_lane_proof.clj` says the
  word is gone and that C2 rewrites the proof.

## Choices for those who use Softland, and where they live

Each of these is a default, said as one. None of them is fixed in the store.

- **The tools' default part is the part whose id is the lane's own id**
  (`softland.wire.acts/default-part`). A part is any id (law 34). A tool
  that names another part (`--part`) writes there.
- **A lane born with one owner starts with T 1, her weight 1, voices
  counted by weight, no timer, and law 53's three voice defaults**
  (`acts/owner-state-of-one`). The lane's owners change this by T with an
  owner act.
- **Signatures are off in a lane the callers make.** They are on only where
  the caller says (`:signatures?`). Law 32 puts them on the base and on a
  lane that opted in.
- **Her own lane is made with no setting** of its own. Its depot is the
  door's default, streaming, as for any lane but the base.
- **A command makes a new pick each time it is run, and a file keeps its
  picks.** So a command run twice is two acts, and a file sent twice is its
  acts once.

## What could not be built as the page says

- **The runtime's pure proof cannot pass on this branch.** It needs brief
  H, which changes `gate/first_act.clj` and the read path. It passes over
  the stand-ins. My position: **C2 needs H3 (the read path), not only H2.**
  The launcher has C2 wait on H2 alone.
- **An agent's `lane new` can be built but not yet taken.** Under law 55
  the agent's lane is a draft. It stands on a lend of a right to make
  lanes in the base, and the agent needs a whose-agent record (law 60).
  No flow writes either: her yes lends rights in her own lane only. My
  position: her yes, or a page of hers, writes the whose-agent record and
  lends `:softland.store/right-to-make-lanes` in the base. Who may make a
  lane is policy (law 55), so that is the base owner's choice. Until then
  a gate refuses an agent's making act. This is a finding for C2 and for
  Sid's page of the yes.
- **Agent ids are still `derived :agent root uuid`, not
  `ids/agent-id person pick`** (law 60). Auth makes the actor and its
  sign-in from the word's UUID. Moving them to law 60's hash changes
  Auth's actors and the agents' parties. That belongs to the same piece
  of work as the whose-agent record (C2).
- **`setup!` sends none of the base's first acts.** Road (b), the deploy
  stamp and keys are C2's by the page. Where her private keys are kept is
  a proposal for Sid. Until C2, a deployment from this branch has no
  base.
- **The `:held` answer.** The yes page and the command line read rights
  from it in two forms, because its edition-1 form is H3's. C2 should hold
  both readers to H3's form and remove the other reading.
- **Pacing callers** (`door/pacing room-under`) needs the base's policy. It
  is C2's.
- **The cluster proofs of the runtime** (`checks.clj`, `drive.clj`,
  `make_lane_proof.clj` and the attacks) still build acts of the form
  before. They run behind the lock and are C2's. `src-server` (the server
  of 20 November) still names `:own-lane`. It is on no alias these
  proofs use, and I did not touch it.
- **A neighbour of S-1 that I measured but did not build.** A whole number
  of 65,000 digits reads in 40 ms, and eight of them in a vector in
  312 ms. A ratio of 32,760/32,760 digits reads in 119 to 157 ms. A
  signed-in frame holds hundreds of such tokens, which is about 15 to 50 s
  of a thread. The door refuses both: `:number-bits` is 256, and a ratio
  is `:malformed`. My position: the wire should hold a number token to
  what the door's ceilings let through, digits for 256 bits, and refuse a
  ratio token, as it now does for zeros. The store needs no change for
  this.
- **For the store** (brief A's and H's files, not touched):
  `gate/first_act.clj` must stop naming `declaration/permission-value`
  before anything that requires the store's module or read path can load.

## For the review

A fresh session should review `git diff 085f8697..2c34ea05` (27 files,
+1,246 −915). Three things are worth breaking first:

- the zero count in `frame/decimal-zeros`, against EDN's number grammar;
- `seam/send-her-making`, which is the one send for a who that has no
  caller;
- the journal of `send-file!` across a crash.

## C1b: mend of H3-independent RC1 breaks (17 December 2026)

Each break that RC1 found in C1 (`39c24bbb`) and that needs neither brief
H's module nor its read path is mended, except that one new cost of the
wire, found here, is open (below, "Open"). Each fix was shown red on the
source of `39c24bbb` with the new tests, then green.

### The proofs

| Proof | On C1's source, new tests | Now |
|---|---|---|
| `softland.wire.pure-proof` (51 at C1) | 57 passed, 9 failed | 66 passed, 0 failed |
| `softland.runtime.command-pure-proof` (54 at C1) | 53 passed, 6 failed | 59 passed, 0 failed |
| `softland.runtime.pure-proof` (40 at C1), over stand-ins | 39 passed, 5 failed | 44 passed, 0 failed |
| the same, over `path2/module`'s `src-store` at `b19682b1`, read only | not run | 44 passed, 0 failed |
| `module-harness unfit-record`, behind the cluster lock | `ArityException`, 10 arguments to `->EnterEvent`, exit 1 | 2 passed, 0 failed |
| `module-harness reruns` | not run | 14 passed, 0 failed |
| `reference-proof 7` | not run | 239 passed, 0 failed |
| `module-check` | not run | 51 passed, 0 failed |

- The runtime's pure proof still does not load on this branch by its own
  command: `gate/first_act.clj` names `declaration/permission-value`, which
  brief A took out. It needs the stand-ins, or H3's `src-store`, until C2.
  Its docstring says so.
- The harness's mode is `unfit-record`; the page wrote `unfit-records`. It
  starts an in-process cluster.
- The runtime's cluster proofs were not run. They are C2's.

### What a frame costs now

Warm, in ms, the last of up to three reads, on this machine. C1 read every
frame of this table; now each is refused before a number is made.

| The number | One, in 64 KiB (a visitor) | Fifty in one frame, about 3.3 MB |
|---|---|---|
| `[#_7000…0M 1]` | 41.28 → 1.85 | 2,024.80 → 0.51 |
| `[1#_7000…0M]` | 40.40 → 0.69 | not run |
| `1#_36rzz…` | 110.33 → 0.06 | not run |
| `1#_` and a ratio | 23.51 → 0.32 | 1,071.37 → 0.21 |
| `9999…9M` | 41.05 → 0.55 | 1,997.33 → 0.16 |
| `36rzz…` | 108.67 → 0.06 | 5,326.38 → 0.06 |
| `0xff…` | 61.27 → 0.06 | 2,926.19 → 0.06 |
| `0777…` | 33.58 → 1.18 | 1,568.98 → 0.26 |
| a ratio, 32,700 digits a side | 22.87 → 0.10 | 1,081.11 → 0.21 |

- The pure proof holds each of its attack frames under 10 ms. Its slowest
  was 5,332.74 ms on C1's source, and 0.52 ms in the last run.
- The first frame that a new process reads took 18.5 ms, while the JVM
  compiled the scan.
- The ratios of the C1 column had repeated digits, whose common divisor is
  cheap to find. RC1's took 155 ms, so that column says too little there.
- Small tokens have no bound on their count, as Sid said on 17 December:
  1 million one-digit numbers read in 155 ms, and 12.6 million (25.2 MB) in
  1.96 s. Both are about what they were.

### What was built

**The wire** (`42245f1f`).
- One scan walks a text as the EDN reader does and hands on each token
  outside strings and comments. A number ends at `#`. A symbol or a keyword
  does not, since the reader goes on through it. So this is not the page's
  blind split at `#`: the store takes `:a#1/b` as an id, and a blind split
  would have refused it as a ratio. 3,000 random texts in the proof hold the
  scan to `clojure.edn`'s own tokens, and 60,000 more passed once outside it.
- New words: `:a-number-too-long`, over 300 characters, and `:a-ratio`. A
  run over 65,536 characters is still `:a-token-too-long`. `4/2`, which EDN
  reads as 2, is refused too.
- `:read-the-frame` names every word, and a test holds the list to
  `frame/faults`.
- `words/check` refuses an entry of `:send-all` that holds `:act` or
  `:act-id`: `:part-not-known` at `:acts`. Before, it answered `:ok`.
- `frame/read-each` reads a file of forms under a frame's rules.

**The command line** (`3cd70f23`).
- `write e k nil` sends `{:e e :k k :is :hide}`, and `act/parse` gives `:ok`.
  There is no `--inherit` flag: an act in a file that `send` takes can say
  `:is :inherit`.
- `send` reads the whole file with the wire's reader, and refuses with the
  journal untouched a text that no frame could carry, an empty file, a thing
  that is no map, and a `:pick` that is no UUID, nil among them. The result
  holds `:why`, and `:at` for the act's place.
- A journal that does not hold, whole, a who, an act and a UUID pick in each
  entry is not written over. Twelve forms are tested, the one of
  `{:uuids … :session …}` and an empty file among them.
- One more way to poison the journal, which RC1 did not name: a number of
  296 hex digits is short enough to read and prints as about 357 decimal
  digits, which do not read. So the journal's text is read back before it is
  written.
- `keep!` forces the new file, moves it, then forces the directory. The test
  holds the order of the calls. No machine was stopped to try it.

**The runtime** (`3564eb22`).
- `send-her-making` takes only the act that `acts/making` builds for that
  person and pick, and only for a who that is `:person.` and a UUID.
  `ids/party-uuid`, which the page names, gives nil for a person, so the
  check goes through the UUID and back.
- `send-all-now` holds every act against the sender and against the series'
  one who before anything else. A mixed series sends nothing and gets one
  `:send-as-another`. Nobody's sign-in is asked for unless an act is sent.
- The print of `(:gave done)` is gone.

**Auth** (`75591e3b`): the harness's `->EnterEvent` takes its nine fields.

### Open

- **A set or a map whose members share one hash.** EDN's reader builds it in
  time that grows with the square of the count. Strings made of `Aa` and
  `BB` have one hash: 2,000 of them in 54 KB, which a visitor can send, read
  in about 10 ms; 8,192 in 238 KB in 154 ms; 32,768 in 1.1 MB in 1.8 s. By
  the same growth a signed-in frame of 25 MB would hold a thread for about a
  quarter of an hour; I did not run that. No bound on numbers reaches it,
  and C1 has the same reader. It was not in this page, so I built nothing.
  My position: it should be closed before strangers can sign in, by a bound
  on members of one hash in one set or map, in a reader of our own or in
  the scan.
- **`src-server`** (the server of 20 November) reads frames with
  `frame/longest-token`. Its pure proof does not compile on this branch:
  `declaration/ceiling` was taken out of the store before C1b. So the
  change of the scan was not checked there.

### For the review

A fresh session should review `C1b`, or `C1b` and `C2` together. Worth
breaking first: the scan against the reader (`frame/scan`); the journal
across a crash; a series that mixes two whos.

`git diff --stat 39c24bbb..HEAD`, before the commit of this section:

```
 src-command/softland/command/README.md             |  10 +-
 src-command/softland/command/main.clj              | 152 ++++++---
 src-runtime/softland/runtime/main.clj              |   3 +-
 src-runtime/softland/runtime/seam.clj              |  78 +++--
 src-wire/softland/wire/README.md                   |   2 +-
 src-wire/softland/wire/frame.clj                   | 351 ++++++++++++++-------
 src-wire/softland/wire/words.clj                   |  19 +-
 test-auth/softland/auth/module_harness.clj         |   2 +-
 test-runtime/softland/runtime/README.md            |   7 +-
 .../softland/runtime/command_pure_proof.clj        | 173 +++++++++-
 test-runtime/softland/runtime/pure_proof.clj       | 132 ++++++--
 test-wire/softland/wire/README.md                  |  13 +-
 test-wire/softland/wire/pure_proof.clj             | 283 +++++++++++++++--
 13 files changed, 952 insertions(+), 273 deletions(-)
```

## C2a: the callers on the store, as far as Clojure alone goes (17 December 2026)

Built in a cloud clone (`R5/CLOUD.md`), on `cloud/c2a-callers-act-1`,
made from `216d9454` ("C1b done:"), against `path2/module` at
`1546126a` in a worktree that was only read, given to the aliases with
`-Sdeps` in place of the branch's `src-store`. Nothing started a
cluster. Nothing was merged; only that branch was pushed.

Step 0 (`R5/CLOUD.md`): the clone was at `85356a1`; OpenJDK 21.0.13.1
ran; Clojure 1.12.8.1686 was installed by the session under
`$HOME/.local` and ran; `lake` was not installed and was not needed.

### The proofs

| Proof | `216d9454`, its own tests | `216d9454`, the new tests | Now |
|---|---|---|---|
| `softland.wire.pure-proof` | 66 passed | 3 failed | 70 passed, 0 failed |
| `softland.runtime.command-pure-proof` | 59 passed | the journal: 2 failed; the reads, `give` and `run end`: 9 failed, then an `ArityException` at `stands-on-for`; `give` and `run end` run alone: 5 of 5 failed | 65 passed, 0 failed |
| `softland.runtime.pure-proof`, on `1546126a`'s store | 44 passed | a scratch script of six checks, each red (below) | 62 passed, 0 failed |
| `softland.auth.reference-proof 7` | 239 passed | 3 failed | 243 passed, 0 failed |
| `softland.auth.module-check` | 51 passed | (its new names are the new write's) | 51 passed, 0 failed |

- The runtime's pure proof stands in for nothing of the store. It
  stands in for Rama's two client calls of the door (as before) and for
  the door's read, whose `:ways` `1546126a` does not give: `{:base-point
  0 :ways [{:id <a way> :word :google}]}`, the page's form exactly. Her
  first acts, her making act, a write, a lend to a run and its end are
  each stamped by the store's own door (`additions/prepared`) and
  judged by the store's own gate in memory (`gate.seam/step`).
- Red of the runtime, on `216d9454` against `1546126a`'s store (the
  scratch script's output): the old agent id is not law 60's; after a
  definite refusal the old sign-in tells Auth nothing and says nothing
  of the pick; on a base with no owner the old sign-in writes `[:enter]`
  to Auth; the old `born?` asks a query that the read path refuses
  (`{:refuse :part-not-known :at :lanes}`); the old `setup!` sends no
  act of the base's; the old program opens the seam with no
  `:signed-in`, so every send ends `:stamp-the-sign-in`.

### Part C2's sentences

1. PASSED: "No caller writes or reads an act id of the form before".
2. PASSED: "The same act sent again after a crash of the command line
   gets the first answer".
3. PASSED: "The frame of S-1 is refused in under 10 ms". RC1b's `#:`
   frames (8.4 s on `216d9454`) are refused in under 10 ms too.
4. PASSED: "No record of Auth holds a lane's id or an act's id that it
   did not make from a pick", with the new write among the records.
5. Not run: cloud. Owed on Sid's machine.
6. Every pure proof passes. The cluster proofs do not load against
   `1546126a`'s store (below, "Owed"), so they are owed with more than
   a run.
7. Not run: cloud. What `serve` asks before it lets anyone in is held
   purely (`way-in-checks`): no owner, then no live way of the runtime's
   word, then the read's own word, each stops a sign-in before Auth is
   written.

### What was built

**The wire** (`fc4b091b`, RC1b break 1). A frame is a text that
`frame/write` could have written. Of the forms that begin with `#`, the
writer makes `#uuid` and `#{` of the values the door takes
(`frame/written-hash-forms`); every other `#` form and every `^` is
refused as `:a-form-the-wire-does-not-write`. Held both ways: 2,000
random values of the door's written and read back; `#` followed by 773
characters, 12 tags and 25 other forms refused.

**The command line's journal** (`97f58cdc`, RC1b breaks 2 and 4). A
file of acts typed by hand is read with `clojure.edn`, so comments,
`#_` and `#:` are hers to type. Each act is then written as the wire
writes it, held to a frame's rules, read back, and must be the same:
equal as Clojure says and of one text as the door writes it; else
nothing is written or sent, and the result names the act. The journal
keys acts by law 54's digest text of the act as typed, so `1` and `1N`
are two acts, and a resend after a crash is the same one.

**Auth** (`b5d9dc6c`, Sid's call of 17 December). A new write,
`own-lane-refused {:person :refused K :pick K' :at}`. While K is the
pick she holds and her lane is not marked as made, K' takes its place
and every enter after gives it. It answers `{:turned P}`, P the pick
she holds after it, so the write sent again gives the same. Once her
lane is made the pick is hers for good: the write is refused
`:own-lane-made`. A crash, a timeout or an answer that waits turns
nothing. In the reference model, the module, the client, `fit`,
`SPEC.md` and the histories. The contract has 23 functions and 15
writes.

**The runtime** (`b7117003`).
- `setup` makes her person id and two Ed25519 keys, and sends the
  base's five first acts of road (b) in order, each stamped `:deploy`
  (`first_acts.clj`): her first key, unsigned; her spare key; her seat
  with the base's owner state; her voice; the act that adds the first
  sign-in way. The last four are signed with her first key. The same
  person and keys make the same five acts, so setup run again after a
  crash sends them again and gets their first answers. Auth is told of
  her only once all five are taken.
- Each send's sign-in outcome `{:who :verifier :at}` is made by the
  seam from the door's read of the act's lane: the live way whose word
  is the runtime's, and the read's base point. A read that throws gives
  `:reach-the-store` and keeps the thread's interrupt; nothing is
  swallowed.
- `serve` lets nobody sign in, Auth unwritten, until the base has its
  owner and a live way of the runtime's word (`sign-in/way-in`).
- Her making act refused for good tells Auth to turn her pick; the
  sign-in says so (`:pick-turned`).
- An agent's id is `ids/agent-id` of her and a pick (law 60), in
  `make-agent-now` and at her yes; when she makes it herself she sends
  her record that it is hers (`acts/whose-agent`).
- Queries are in the read path's form: `born?` asks `[:lane]` of the
  base lane; `name-of` reads through `[lane part]`; `held-now` asks
  one `:lane`.

**The command line and the page** (`00b9e528`).
- Reads name their part (law 34): `read`, `entity`, `raised`, `watch`
  take `--part`, and a read goes `:through [[lane part]]`. `held` asks
  one lane.
- `allowing`, `stands-on-for` and the page's `rights-of` read `:held`
  as the store gives it: an ownership backs any part; a permission backs
  its own part when every right the act needs is `true` (no more `false`
  read as held) and it covers no exact act. The yes page finds its lend
  by `:id`.
- `give` stands on what holds `:give` too unless the holder is the
  program or its own run, and gives `:permission`, item 0 of its act.
- `run end` (B8): `give` keeps a lend to a run in `sign-in.edn`
  (`:lent-to-runs`) before it is sent. `run end` sends, for each, an act
  of the lender's that ends it, standing on what it was lent from, under
  a pick made from the permission's id; then closes the session. A lend
  whose end was taken leaves the file. The proof found that an end
  standing on nothing is refused `:live` by the store's gate (law 59:
  she may name a permission only through what she lent it from); the
  end stands on it now, and the gate takes it.
- `raised` answers `:not-built-yet`, asks nothing and throws nothing.

### Changes beyond this page and part C2

- The wire refuses `^` (metadata) as well as `#` forms it does not
  write. The writer makes no metadata, so the rule is the page's, but
  `^` is not named there.
- A fault of one act in a typed file now names it with `:at`.
- `points-at` and `acts` are gone from the command line: act 1's read
  path answers neither, and part C2 says to remove `:points-at`.
- `give` with no `--stands-on` takes the first entry in the store's
  order (her ownerships, then permissions, the latest first). C1 took
  the oldest permission.
- `main` opens the store's `door-read` query itself
  (`rama/foreign-query`); the pure proof's source check lets that one
  query through.
- The seam keeps `door-read` and the way's word in place of a
  `signed-in` function; `send-at-deploy` and `agent-of` are new and
  public.
- New words: `:find-a-way-in` and `:reach-the-store`, each 503.
- The wire's `acts.clj` builds two new acts: `whose-agent` and
  `ending`.
- Auth's enter of a linked account gives her root's pick as it stands,
  not the copy its link kept, so a turned pick reaches every way in.
- `runtime/main` takes `--key-out` and `--sign-in-way`.

### Choices for those who use Softland, and where they live

- **Which way the runtime signs people in through**: `--sign-in-way`,
  default `google` (`runtime/main.clj`). The runtime takes the live way
  whose word matches; the base may hold more.
- **Where her active private key goes**: only the file of `--key-out`,
  made new and `rw-------`; it holds her person id, the active key's
  private half (PKCS#8, hex), the spare's public half and the way's
  word (`first_acts.clj`). A conductor without `--key-out` stops; an
  in-process `serve` without it keeps the keys in memory and writes
  nothing. The spare's private half is printed once, at setup.
- **Her spare key is registered at deploy**, beside the first.
- **The picks of the first acts** are made from her person id and the
  step's name, so a setup run again is the same acts.
- **A refused making act turns her pick once per refusal**; her next
  sign-in sends the act under the new pick.
- **`whose-agent`** is sent when she makes an agent herself, at a
  browser. An agent that an agent makes has no such record yet.
- **`give` needs `:give` to any agent**, hers too: the command line
  does not read whose agent an agent is. Law 24 lets her lend to her own
  agent without it; `--stands-on` does that by hand.
- **`run end` ends only what this program lent after this build**, and
  only lends whose lender is the program or that run: the session it
  connects in acts as no one else.

### What is not built, and my position

- **Pacing** (`door/pacing/room-under` against the read's
  `:pace-of-making-lanes`): not built. The door's read is there to
  build it on; I did not sort it against the cut's tests.
- **A lend of the right to make lanes for an agent's `lane new`**: no
  flow writes one, as in C1. Her own lane is made by her making act,
  which needs none. If `lane new` from the command line is on act 1's
  road, this meets test 5.
- **`seam/ownership-of`** still gives her ownership from birth, not the
  live one. It is wrong only after her ownership is replaced, which
  nothing on the road does.
- **`raised`**: after act 1, as the page says.

### Owed on Sid's machine (not run: cloud)

- Sentence 5: `setup`, a first sign-in, her making act and one write
  on the in-process cluster, each answer read back by lane and act id.
- Sentence 7: `serve` before and after `setup`.
- The runtime's cluster proofs. They do not load against `1546126a`:
  `test-runtime/softland/runtime/permissions.clj` requires
  `softland.store.gate.first-act`, which that store does not have, and
  ten proof namespaces (`checks`, `proof`, `cluster-proof`,
  `two-lines-proof`, `make-lane-proof`, `command-proof`,
  `command-review-proof`, `line-review-proof`, `review-faults-proof`,
  `worker-kill-proof`) stand on it and on permission forms of before
  brief A (`:allows`, `declaration/owner-allows`). About 3,000 lines
  must be moved to the store's forms before they can run, and only a
  cluster can check that move, so it was not made here. `drive`,
  `open-session-proof`, `clock-ahead-proof` and the attacks load.
- Auth's cluster proofs (`module_harness`), with the new write and the
  changed enter.
- `serve` against the real `:ways`, once `H4m` is in.

### Found, reported, not mended

- A `java.math.BigInteger` that fits a long is read back as a long, of
  another door text. Typed values are `BigInt`, so only Java code makes
  one. Later.
- The Node command line (`src-cli`) passes a frame's text as typed, so
  a `#:` typed there is now refused by the wire. Test 3 if that program
  is on act 1's road.
- The command proof's list of names of before (`names-of-before`)
  holds `:lent-from`, which is now the store's own key in a `:held`
  entry. No caller reads it today; one that does will be flagged.

### What comes to Sid

- Whether the cluster proofs' move to the store's forms is its own
  session on his machine, before sentences 5 and 7 can be run with
  them.
- The pushed branch is `cloud/c2a-callers-act-1`, the name
  `R5/CLOUD.md` gives, not the branch this cloud session was started
  on, which holds `main`.

### For the review

A session does not judge its own build. A fresh session should review
`216d9454..cloud/c2a-callers-act-1`, above all: the five first acts
against road (b) and the store's gate; the outcome the seam makes from
the door's read; `own-lane-refused` under replay; `give`'s `:give` and
`run end`'s acts.

## C2b: the callers on a cluster (17 December 2026)

Model: `gemini-4-neon` (effort `xhigh`, started in pi via `launch C2b`).
Built on `path2/callers` from `ca21bf99` ("C2a done, cluster proofs
owed:"), in `/mnt/data/projects/Softland-path2-callers`, against
`/mnt/data/projects/Softland-path2-module/src-store` at `03a31dad`
("H4m done, cluster proofs owed:", read only; untouched). Every cluster
run ran behind
`flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`,
with ephemeral loopback ports (`ServerSocket. 0`) and no real Rama node
touched (`D1m` ran beside this session). Nothing merged, nothing pushed.

### What ran

All five pure proofs (with `H4m`'s `src-store` via `-Sdeps` where store
is on the path):

| Proof | Result |
|---|---|
| `softland.wire.pure-proof` | 70 passed, 0 failed |
| `softland.runtime.command-pure-proof` | 65 passed, 0 failed |
| `softland.runtime.pure-proof` | 62 passed, 0 failed |
| `softland.auth.reference-proof 7` | 243 passed, 0 failed |
| `softland.auth.module-check` (pure) | 51 passed, 0 failed |

Auth on a 4-task in-process cluster (behind `cluster.lock`):

| Proof | Result |
|---|---|
| `softland.auth.module-harness own-lane-refused` (new) | 6 passed, 0 failed |
| `softland.auth.module-harness says` | 6 passed, 0 failed |
| `softland.auth.module-harness unfit-record` (with unfit `OwnLaneRefusedEvent`) | 2 passed, 0 failed |
| `softland.auth.module-harness invitations 2` | 11 passed, 0 failed |
| `softland.auth.module-harness not-reached` | 3 passed, 0 failed |
| `softland.auth.module-harness late-open` | 3 passed, 0 failed |
| `softland.auth.module-harness partial-outage` | 2 passed, 0 failed |
| `softland.auth.module-harness ends-with` (pure) | 1 passed, 0 failed |
| `softland.auth.module-harness reruns` (pure) | 14 passed, 0 failed |
| `softland.auth.module-check 11 200 softland.auth.module-harness/launch-module` | 3 passed, 0 failed (200 histories, 17,119 steps, 15,073 writes, 158,113 reads, 622 watches in 201.0 s) |

The callers on Rama's in-process cluster against `H4m`'s real `Store`
module, real door (`door-read`, `:ways`, `answer-by-act-id`) and real
read path (behind `cluster.lock`, with `-Dsoftland.store.path` for CLI
subprocesses):

| Proof | Red run | Green run |
|---|---|---|
| `softland.runtime.road-proof` (Sentences 5, 7, `give`, `run end`) | `red-sentence-7`: Sentence 7 FAILED (auth written with no owner/way); `red-sentence-5`: Sentences 5 & 7 FAILED (503 with `:ways` absent); unmodified `command/main.clj`: 2 FAILED (`give` to own run refused `:backed`; refused lend stuck in `:lent-to-runs`) | 5 passed, 0 failed |
| `softland.runtime.proof` (3 copies + `checks.clj`) | did not load at `ca21bf99` (`first-act`) | 80 passed, 0 failed |
| `softland.runtime.command-proof` (real CLI subprocesses + `run end`) | did not load at `ca21bf99` (`first-act`) | 22 passed, 0 failed |
| `softland.runtime.command-review-proof` (real CLI subprocesses) | did not load at `ca21bf99` (`first-act`) | 12 passed, 0 failed |
| `softland.runtime.line-review-proof` | did not load at `ca21bf99` (`first-act`) | 15 passed, 0 failed |
| `softland.runtime.review-faults-proof` | did not load at `ca21bf99` (`first-act`) | 6 passed, 0 failed |
| `softland.runtime.two-lines-proof` | did not load at `ca21bf99` (`first-act`) | 3 passed, 0 failed |
| `softland.runtime.open-session-proof` (real CLI subprocesses) | `setup!` lacked `:person :keys :way` | 5 passed, 0 failed |
| `softland.runtime.clock-ahead-proof` | `setup-first-person!` lacked `:person :keys :way` | 4 passed, 0 failed |
| `softland.runtime.attacks.slow-readers` | old act form & `:lanes` query | 1 passed, 0 failed |
| `softland.runtime.attacks.yes-page` | `setup-first-person!` lacked `:person :keys :way` | 1 passed, 0 failed |
| `softland.runtime.attacks.closed-session` | old act form (`:permission`, `:act-id`) | 1 passed, 0 failed |
| `softland.runtime.attacks.unwatched-standing` | `setup-first-person!` lacked `:person :keys :way` | 1 passed, 0 failed |
| `softland.runtime.attacks.lost-replacement` (real CLI subprocesses) | `setup-first-person!` lacked `:person :keys :way` | 1 passed, 0 failed |
| `softland.runtime.attacks.sign-in-pace` | `setup-first-person!` lacked `:person :keys :way` | 1 passed, 0 failed |
| `softland.runtime.attacks.watch-caps` | `:lanes` query | 1 passed, 0 failed |
| `softland.runtime.cluster-proof` | did not load at `ca21bf99` (`first-act`) | moved & loads cleanly; live real-node kill run is `D2`'s |
| `softland.runtime.worker-kill-proof` | did not load at `ca21bf99` (`first-act`) | moved & loads cleanly; live real-node kill run is `D2`'s |

### Part C2's sentences

1. PASSED (`command-pure-proof`): no caller writes or reads an act id of
   the form before.
2. PASSED (`command-pure-proof`, `command-proof`,
   `command-review-proof`): the same act sent again after a crash of the
   command line gets the first answer.
3. PASSED (`wire/pure-proof`): the frame of S-1 (and C1b/C2a frames) is
   refused in under 10 ms.
4. PASSED (`auth/reference-proof`): no record of Auth holds a lane's id
   or an act's id that it did not make from a pick.
5. PASSED (`road-proof`, shown red via `red-sentence-5` when `:ways` is
   absent from `door-read`): on the in-process cluster, `setup` and the
   base's five first acts, a first sign-in, her making act and one write
   are each taken, and each answer is read back by lane and act id.
6. PASSED as read in `R5/C2b-callers-on-a-cluster.md`: every pure proof
   and every moved in-process cluster proof of the runtime, the wire,
   the command line and Auth passes; `cluster_proof` and
   `worker_kill_proof` are moved and load cleanly (waiting on a real
   node in `D2`); `make_lane_proof` is named below as waiting under
   `R5/ACT-1-CUT.md`.
7. PASSED (`road-proof`, shown red via `red-sentence-7` when
   `sign-in/way-in` is bypassed): on a base with no owner, or with no
   sign-in way (first four acts only), `serve` takes no act and no
   sign-in from anyone else (Auth and store depots untouched); after
   `setup` it does.

### What the cluster showed that the pure proofs did not

- **Real callers bug mended (red first): `command/main.clj` `give!`
  skipped `:give` for own-session runs (`own-holder?`).** In `C2a`'s
  `command_pure_proof`, `client/say` was mocked to accept every send and
  `who` was a person, so `give :run.<own-session> <lane> act` picked a
  newer permission without `:give` ahead of one with `:give`. On the
  real store gate (`stands.clj:574`), `passes-on?` is always true for a
  borrower (an agent or a run is never `person?`) and also for any
  `:run.*` (runs have no `:whose-agent` record). The real gate refused
  the lend with `:refused :backed`. Shown red in `road_proof.clj`, then
  mended: `give!` always requires `:give` in `needs` (`#{:see :give}` /
  `#{:see :write :give}`), and `own-holder?` is removed.
- **Real callers bug mended (red first): definitively refused `give` to
  a run stayed stuck in `:lent-to-runs`.** `lent-to-run!` persists the
  expected permission in `sign-in.edn` before sending (for crash
  safety), and `give!` never removed it when the gate definitively
  refused the lend (`:answer :refused`), leaving a permanent phantom
  entry whose `run end` would always be refused `:live`. Also, `run end`
  left an empty `:lent-to-runs {}` map behind after clearing its last
  run. Shown red in `road_proof.clj`, then mended: `drop-lent-to-run!`
  removes definitively refused run lends (keeping unanswered/crashed
  lends for `run end`) and removes `:lent-to-runs` when empty.
- **Law 36 `:stamp` shape on real cluster answers.** `door_reads.clj`
  returns `:stamp` as the judging point (`{:base n :edition 1}` or
  `{:base n :edition 1 :time t}`), not a unique line position. Checks
  that previously compared distinct `:stamp` values across a series
  (`cluster_proof/store-worker-killed!`, `command_review_proof`) would
  falsely fail on the real store; updated to check distinct `:act-id`,
  identical `[:act-id :digest :answer]` (including `:time`) on repeat,
  and readback of written values.
- **Real `:ways`, `whose-agent`, K092 `:left-out`, `:live` refusal, and
  road (b) deploy lock all agreed with the callers.** `door-read` on
  both the base task and streaming lane tasks returned
  `[{:id <way-id> :word :google}]` after act 5; unsigned `whose-agent`
  at `/yes` and browser `:make-agent` was accepted on `[:person who]` in
  the base; K092 multi-lane read stops at an unshown topmost layer
  (`:not-shown` + `:beneath-one-not-shown`); ended permissions refuse
  writes with `:live` (was `:permission-ended`) and live watches emit
  `:anew` with `:why :not-shown` (was `:may-not-see`); and a second
  `setup!` with another person/keys is refused at `:make-the-base` by
  the closed deploy lock before Auth is touched.
- **Store observation (not edited, reported for Sid):** Law 24 says
  "lending what one holds to one's own agent or run (law 60) comes with
  holding it", while `stands.clj` + `join.clj` only allow `:whose-agent`
  for `:agent.*` (never `:run.*`) and always require `:give` when a
  borrower passes a right on. Because `/yes` lends `#{:see :write}`
  without `:give`, an agent approved at `/yes` cannot run `give` to a
  run or sub-agent until she lends it `:give` separately. Not a cut-test
  blocker for act 1, because Sid is owner of her own lane and no
  act-1 flow requires ungranted sub-lending.

### The ten proofs

| Proof | One-line summary | Status | Checks left out (no meaning under new forms / after act 1) |
|---|---|---|---|
| `checks.clj` | End-to-end runtime checks across three copies (sign-in, `/yes`, sends/repeats, run acts, watches, agents, invitations, accounts, secret rotation, bounds) | **Moved & PASSED** (via `proof.clj`, 80/80) | Reading a permission as a `:stores-own-facts` row (replaced by reading `:held` in its exact H3 form); `:permission` field on `:place` read-back (not in H3 read path); `:points-at` in raw surrogate test (switched to `:place`). |
| `proof.clj` | Three-copy IPC proof: unborn base, road (b) `setup` (idempotence, deploy lock, expiry/renewal, post-entry no-op), Auth depot privacy, lost email key, and `checks.clj` | **Moved & PASSED** (80/80) | Calling `setup!` for a second distinct owner on an already-born base (impossible under road (b)'s single-use deploy lock; expiry/privacy/lost-key checks now run cleanly on their own IPC cluster and via `auth/invite`). |
| `cluster_proof.clj` | Multi-process proof on a live `--conductor` cluster: `setup`, `checks.clj`, runtime kill/resend, Store worker kill/resend, Auth worker kill, 6,000 watched roots | **Moved & loads cleanly** (real-node run is `D2`'s; `C2b` must not run/kill a real node beside `D1m`) | Distinct `:stamp` count across 40 acts (Law 36: `:stamp` is judging point, not position; replaced with distinct `:act-id`, identical repeat answers, and value readback). |
| `two_lines_proof.clj` | Live watch revocation across two copies when a permission ends directly, via a parent in a lend chain, or for a run | **Moved & PASSED** (3/3) | None weakened; updated `:may-not-see` → `:not-shown` and `:permission-ended` → `:live`. |
| `make_lane_proof.clj` | Tests the removed `:make-lane` wire word, 10-lanes/min pacing, agent lane creation, and per-lane `:limits` | **Waiting (not moved)** | Belongs to `R5/ACT-1-CUT.md` "After act 1": "The callers do not pace the making of lanes against the base's policy" (C2a), "No flow lends an agent the right to make lanes, so an agent's `lane new` is refused" (Sid, 17 Dec), and per-lane `:limits` (sitting 3: lane size numbers come later as data). Making her own lane is held in `road_proof.clj` and `proof.clj`. |
| `command_proof.clj` | Real CLI subprocess proof (`clojure -M:command`): classpath guard, `sign-in`, `write`/`read`/`entity`/`held`/`watch`, `send`, `agent new`/`end`, `give`, `run new`/`end`, refusals | **Moved & PASSED** (22/22) | Multi-lane `raised` (after act 1 in `ACT-1-CUT.md`; checked as honest `:not-built-yet` exit 1); `acts` and `points-at` (removed in C2a, not in act-1 read path); agent `lane new` with `--builds-on`/`--marked-keys`/`--limits` (after act 1 in `ACT-1-CUT.md`). |
| `command_review_proof.clj` | Real CLI subprocess proof of CLI argument/flag/EDN validation, file edit & resend across `new-session`, broken journal protection, exit statuses | **Moved & PASSED** (12/12) | None weakened; `--permission` flag check updated to `--stands-on`, edited-act check compares `[:act-id :digest :answer]`. |
| `line_review_proof.clj` | WebSocket wire/line protocol and client fault handling (duplicate watch id, watch cap, max waiting words, standing end vs `:sign-out`, CLI recovery) | **Moved & PASSED** (15/15) | None. |
| `review_faults_proof.clj` | Regression proof for five runtime/CLI faults (non-blocking Jetty pings, `/yes` double-answer truth, closed session timer backstop, standing failure, lost `:replace-secret` reply) | **Moved & PASSED** (6/6) | None. |
| `worker_kill_proof.clj` | Runs `cluster_proof.clj`'s two Rama worker kills (`store-worker-killed!`, `auth-worker-killed!`) alone against a live `--conductor` cluster | **Moved & loads cleanly** (real-node run is `D2`'s) | None. |

Beside those ten, the nine other IPC proofs that already loaded were
updated for road (b) `setup!` and the new act/query forms where needed,
and all nine passed: `open_session_proof` (5/5), `clock_ahead_proof`
(4/4), and all seven `attacks/*` (`slow_readers`, `yes_page`,
`closed_session`, `unwatched_standing`, `lost_replacement`,
`sign_in_pace`, `watch_caps`: 1/1 each).

### Changes beyond this page

- Added `test-runtime/softland/runtime/road_proof.clj` (holding
  Sentences 5 and 7, `run end`, and the two red-first `give!` checks,
  plus `red-sentence-5` and `red-sentence-7` modes) and updated
  `test-runtime/softland/runtime/README.md`.
- Updated `open_session_proof.clj` and three attack proofs
  (`attacks/closed_session.clj`, `attacks/slow_readers.clj`,
  `attacks/watch_caps.clj`) so all nine non-ten IPC proofs also pass
  against `H4m` instead of breaking on road (b) `setup!` or `:lanes`.
- Added an unfit `OwnLaneRefusedEvent` check inside
  `module_harness/check-unfit-records!` beside the new
  `own-lane-refused` cluster mode.

`git diff --stat ca21bf99..HEAD` (before the commit of this report and
README):

```
 src-command/softland/command/main.clj              |  65 ++--
 test-auth/softland/auth/module_harness.clj         | 113 +++++-
 .../softland/runtime/attacks/closed_session.clj    |   6 +-
 test-runtime/softland/runtime/attacks/harness.clj  |  22 +-
 .../softland/runtime/attacks/slow_readers.clj      |  10 +-
 .../softland/runtime/attacks/watch_caps.clj        |  18 +-
 test-runtime/softland/runtime/checks.clj           | 230 +++++++------
 test-runtime/softland/runtime/cluster_proof.clj    |  83 +++--
 test-runtime/softland/runtime/command_proof.clj    | 277 +++++----------
 .../softland/runtime/command_pure_proof.clj        |  31 +-
 .../softland/runtime/command_review_proof.clj      |  34 +-
 test-runtime/softland/runtime/line_review_proof.clj|  20 +-
 .../softland/runtime/open_session_proof.clj        |   6 +-
 test-runtime/softland/runtime/permissions.clj      | 181 +++++-----
 test-runtime/softland/runtime/proof.clj            | 121 +++++--
 .../softland/runtime/review_faults_proof.clj       |  14 +-
 test-runtime/softland/runtime/road_proof.clj       | 377 +++++++++++++++++++++
 test-runtime/softland/runtime/two_lines_proof.clj  | 121 ++++---
 .../softland/runtime/worker_kill_proof.clj         |   9 +-
 19 files changed, 1111 insertions(+), 627 deletions(-)
```

### Choices for those who use Softland

- **`give` from the command line always asks for `:give` in `needs`**
  (`src-command/softland/command/main.clj`, `give!`), because the
  command line always acts as a borrower (an agent or a run), and the
  store's gate (`stands.clj:574`) requires `:give` for any lend by a
  borrower or to a run. Anyone passing `--stands-on` explicitly can
  still name any permission id.
- **Definitively refused lends to a run are dropped from `:lent-to-runs`,
  and `:lent-to-runs` is removed from `sign-in.edn` when empty**
  (`src-command/softland/command/main.clj`, `drop-lent-to-run!`). Unanswered
  or crashed lends remain in `:lent-to-runs` so a subsequent `run end`
  still ends them.

### What `D2` needs to know to run `setup` and `serve` on a real node

1. **Merge first (or keep `-Sdeps` + `-Dsoftland.store.path`).** Until
   `path2/module`, `path2/callers` and `path2/deploy` are merged onto
   one tree, `:runtime` needs `-Sdeps` pointing at `H4m`'s `src-store`
   and subprocess CLI proofs need
   `-J-Dsoftland.store.path=<path-to-H4m-src-store>`.
2. **Required environment and flags on `--conductor`:**
   - `SOFTLAND_EMAIL_KEY`: 43-char base64url (32 random bytes); required
     on `--conductor` for both `setup` and `serve`, and MUST be the same
     key across `setup` and every `serve` copy (both print its 8-char
     mark). Keep apart from Rama backups.
   - `setup`: requires `--conductor <host> --conductor-port <port>`,
     `--first-person-email <addr>`, and `--key-out <path>` (must not
     exist on first run; created `0600`; holds person id, active Ed25519
     PKCS#8 hex, spare public hex, and `--sign-in-way` word, default
     `google`). Capture the spare private key printed once to stdout at
     first run. Re-running `setup` after a crash or expired invitation
     MUST pass the same `--key-out` (same person + keys -> idempotent
     replay of all 5 acts; a different person/keys is refused by the
     closed deploy lock).
   - `serve`: requires `--conductor <host> --conductor-port <port>`,
     `SOFTLAND_EMAIL_KEY`, and either `SOFTLAND_GOOGLE_CLIENT_ID` /
     `--google-client-id` (real Google) or
     `--stand-in-google --thrown-away` (rehearsal only).
     - Before `setup` (`born?` false): `serve` on `--conductor` exits 1
       refusing to serve an unborn store.
     - After partial `setup` (owner seated, no live way matching
       `--sign-in-way`): `serve` starts with a warning and refuses all
       sign-ins (`503` / `:find-a-way-in`) and all acts until the way is
       live.
     - After full `setup`: `serve` takes sign-ins and acts; `setup`'s
       5th act adds `{:id <way-id> :word <sign-in-way>}` to the base and
       copies it via `$$copy` to all 32 tasks.
3. **32-task microbatch copy propagation:** Immediately after `setup`
   sees act 5 `:accepted` on the base's task, `$$copy` on another task
   (where a person's new own lane hashes) can lag by a few milliseconds
   (`microbatch_gate.clj`). If the very first sign-in hits
   `:find-a-way-in` during that window, Auth does NOT turn
   `:own-lane-pick` (only a definite gate `:refused` turns it), so
   retrying sign-in sends the exact same making act cleanly.
4. **Live multi-process & worker-kill proofs ready for `D2`:**
   `softland.runtime.cluster-proof` and
   `softland.runtime.worker-kill-proof` are moved to the new forms and
   load cleanly; `D2` can run them directly against the rehearsal node's
   `--conductor` once both `Store` and `Auth` modules are deployed
   (note: Auth's module also needs a memory setting per `ACT-1-CUT.md`,
   RD1 8).

### What comes to Sid

- No finding outside `C2b`'s brief met a test of `R5/ACT-1-CUT.md`.
- **Law 24 / CLI `give` to a run or sub-agent:** Because `stands.clj`
  requires `:give` whenever a borrower lends on (and `:whose-agent` does
  not cover `:run.*`), a CLI approved at `/yes` (which lends `#{:see
  :write}`) cannot `give` to a run or sub-agent until she lends it
  `:give`. Fine for act 1; worth knowing before the second person or
  CLI-driven runs become routine.
- **Part C2's sentence 6 reading:** `make_lane_proof.clj` is left as
  waiting (after act 1 per `R5/ACT-1-CUT.md`), and `cluster_proof.clj` /
  `worker_kill_proof.clj` are moved and loaded with their live real-node
  kill run deferred to `D2`. Both readings are Sid's to turn.

## C2m: the callers and outer-boundary mend before act 1 (18 December 2026)

Model: `Gemini 4 Neon` (`gemini-4-neon`, provider: `google-ai-ultra`).
Built on `path2/callers` from `1636ff6f` ("C2 done:"), in
`/mnt/data/projects/Softland-path2-callers`, against
`/mnt/data/projects/Softland-path2-module/src-store` at `03a31dad`
("H4m done", read only; untouched). Every cluster proof ran behind
`flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`
with ephemeral loopback ports (`ServerSocket. 0`) and no real Rama node
touched (`D2` ran beside this session). Kept red/green outputs and
helper runners live under
`/mnt/data/projects/research/softland/path2-callers/c2m/`. Nothing merged,
nothing pushed.

### The 10 items: red then green

All 10 items from `R5/C2m-callers-mend-act-1.md` (4.5 remaining `RC2a`
findings + 5 `ROB` outer-boundary code findings) were reproduced red
against `1636ff6f` using `RC2a`'s and `ROB`'s own kept scripts (plus
supplemental checks in `c2m/scripts/`), mended cleanly, and re-run green:

1. **`run end` retry, exit status, and answer projection (`RC2a` Finding 1, plus Finding 5 re-verified; `src-command/softland/command/main.clj`):**
   - **Red (`c2m/red/rc2a-probe-command.txt`):** on `:nothing-yet`,
     `:refused :live`, `{:answer {:could-not :read-the-answer}}`,
     `{:could-not :reach-the-store}`, and cross-run `:send-as-another`,
     1st `run end` closed the session unconditionally and exited `0`,
     printed `{:answer nil}` for `{:answer {:could-not :read-the-answer}}`,
     left `:refused :live` stuck in `:lent-to-runs`, returned `status-of
     {:ended [] :closed {:could-not :reach-auth}} -> 0`, and left 2nd
     `run end` (retry) dead behind `{:could-not :find-her-session :why
     :closed}`.
   - **Green (`c2m/green/rc2a-probe-command.txt`):** `run-end!` closes
     the run's session only when every kept lend's ending act is
     `:accepted`; cross-run lends (`:who :run.<other>`) connect in
     `<other>`'s session; if the run's session was already closed
     out-of-band while kept lends remain, program-owned ending acts still
     go out on the program's own session; `end-entry` projects
     `(:could-not (:answer sent))` beside `(:could-not sent)` and
     `(get-in sent [:answer :answer])` plus `:reason`; `:refused :live`
     (already-gone lend) is pruned from `:lent-to-runs`, reported with
     `:reason :live` and exit `1` without silently closing, so retrying
     `run end` closes the session with exit `0`; `status-of` checks every
     entry of `:ended` and `:closed` (`status-of {:ended [] :closed
     {:could-not :reach-auth}} -> 1`). All failure cases stay retryable
     with `closed?= false` and `status= 1`. `RC2a` Finding 5 (`give!`
     Cases A–D2 against `03a31dad`'s real gate) stayed green.
2. **`send` journal `act-key` & `as-the-wire-reads` (`RC2a` Finding 2; `src-command/softland/command/main.clj`):**
   - **Red (`c2m/red/rc2a-probe-command.txt`):** `act-key(unsigned) ==
     act-key(signed)? true` (reused dead refused pick `same-pick?= true`),
     `no :who vs :who <other>` / `:who <self> vs no :who` gave
     `same-act-key=false same-sent-digest=true`, and `symbol foo`,
     `char \a`, `100E2147483647M`, and 270-deep vectors passed
     `acts-of-file` as `:ok` and collided in `act-key`.
   - **Green (`c2m/green/rc2a-probe-command.txt`):** `act-key` hashes
     `(dissoc act :who)` and includes `(text/text (:signature bare))`
     when present (`act-key(unsigned) == act-key(signed)?: false`,
     `same-pick?= false`; `no :who` vs `:who <other>` / `:who <self>`
     both `same-act-key=true same-sent-digest=true`); `as-the-wire-reads`
     checks `door-readable?` (`digest/readable-hex-of` non-nil and no
     `#other` / `#too-deep` in `text/feed`), refusing `100E2147483647M`,
     `symbol foo`, `char \a`, and 270-deep nested vectors with
     `[:no :not-door-readable]` before writing any journal or sending.
3. **Per-lane `door-read` in `send-all-now`, non-UUID `:lane` guard, and single atomic `door-read` per send (`RC2a` Finding 3; `src-runtime/softland/runtime/{seam,main}.clj`):**
   - **Red (`c2m/red/rc2a-probe-seam-serve.txt`):** `send-all` across
     `[lane1(bp=5,w2) lane2(bp=3,w1)]` and reverse order both refused act
     2 with `:refused :backed`; `send-now` with `:lane nil` / `:not-a-uuid`
     called `door-read` (`[nil :not-a-uuid]`) and returned `:reach-the-store`;
     1 `send-act` made 2 `door-read` calls and stamped mismatched
     `{:base-point 5 :signed-in {:at 4}}`.
   - **Green (`c2m/green/rc2a-probe-seam-serve.txt`, `c2m/green/c2m-rc2a-extra.txt`):**
     `outcomes-for-series` resolves `outcome-of` once per distinct UUID
     lane and groups by `:signed-in`, so both `[lane1 lane2]` and
     `[lane2 lane1]` returned `[{:answer :accepted} {:answer :accepted}]`
     with each act stamped from its own lane's task; non-UUID `:lane`
     skips `door-read` (`door-read called with: []`) and returns
     `{:at :lane :could-not :make-an-act-id :appended :nothing}`;
     `seam/base-point-reader` wired in `main/start` reuses the single
     `door-read`'s `:base-point` via dynamic `*base-points*`
     (`door-read call count for 1 send-act (via main/start): 1`,
     `{:base-point 4 :signed-in {:at 4}}`). *(Note: unmodified
     `probe_seam_serve.clj` §3 hardcodes `(fn [lane] (:base-point (door-read lane)))`
     directly on `#'door/->Door` bypassing `main/start`, so §3 is verified
     through `main/start` in `c2m-rc2a-extra.txt` and `pure_proof.clj`.)*
4. **`--sign-in-way` validation & durable `--key-out` (`RC2a` Finding 4; `src-runtime/softland/runtime/{main,first_acts,sign_in}.clj`):**
   - **Red (`c2m/red/rc2a-probe-first-acts.txt`):** `(keyword ":google")`
     produced `::google`, `write-keys!` returned `[:ok]` writing an
     unreadable `--key-out`, acts 1–3 were taken before 4–5 failed, and
     `read-keys` loaded a `0644` world-readable key file as `:ok`.
   - **Green (`c2m/green/c2m-rc2a-extra.txt`, `c2m/green/rc2a-probe-first-acts.txt`):**
     `first-acts/valid-way?` enforces `act/id-keyword?` within
     `:keyword-bytes`; `main/way-word-of` strips at most one leading `:`
     (`":google"` → `:google`) and rejects invalid words (`"::google"`,
     `""`, `"bad way"`, emoji, >1024 B) with exit `2` before opening the
     cluster, touching `--key-out`, or sending any act; `write-keys!`
     refuses invalid `:way` with `[:no :bad-way]` without creating a file
     (unmodified `probe_first_acts.clj` §8 now throws `FileNotFoundException`
     when trying to `slurp` the non-existent file); `sign-in/setup!` also
     refuses invalid `:way` before `send-at-deploy`; `write-keys!` writes
     through a single exclusive `0600` `FileChannel` handle + `.force true`
     + atomic non-overwriting publish (hard-link + unlink on POSIX with
     `ATOMIC_MOVE` fallback without `REPLACE_EXISTING` for FAT32 USB
     sticks) + parent directory `fsync`, preserving `:file-is-there` on
     existing files and dangling symlinks; `read-keys` fails closed with
     `[:no :unsafe-file-permissions]` on `0644` files and `main/hers`
     exits `2` telling the operator to `chmod 600`.
5. **`main/start` fail-fast on `"door-read"` open (`RC2a` Finding 6, first half; `src-runtime/softland/runtime/main.clj`):**
   - **Red (`c2m/red/c2m-extra.txt`):** throwing from `(rama/foreign-query
     cluster module "door-read")` was swallowed; `main/start` returned a
     degraded runtime with `door-read = nil`.
   - **Green (`c2m/green/c2m-extra.txt`, `c2m/green/c2m-rc2a-extra.txt`):**
     `main/start` returns `{:could-not :find-the-module :module … :query
     "door-read" :threw … :said …}` immediately without opening `door`,
     `read-path`, or `auth` (preserving thread interrupt status).
6. **Bound pending WebSocket pongs (`ROB` Finding 1; `src-runtime/softland/runtime/jetty.clj`):**
   - **Red (`c2m/red/rob-a04-line-reach-binary-pings.txt`):** unread ping
     flood climbed heap from `130 MiB` to `1241 MiB` (`+1111 MiB`).
   - **Green (`c2m/green/rob-ws-attacks-visitors-on.txt`):** `AtomicLong`
     + `WriteCallback` disconnects when in-flight pongs exceed
     `:max-pongs-waiting` (default `16`); even with `:allow-visitors? true`,
     `rob.a04-line/pings` immediately hit `Connection reset by peer` with
     heap flat at `129 MiB` (`+0 MiB`).
7. **Disable WebSocket `permessage-deflate` (`ROB` Finding 5; `src-runtime/softland/runtime/jetty.clj`):**
   - **Red (`c2m/red/rob-a07-deflate-ratio.txt`):** `101,
     Sec-WebSocket-Extensions: permessage-deflate;client_no_context_takeover`;
     65,431 B packed to 121 B and accepted.
   - **Green (`c2m/green/rob-ws-attacks-visitors-on.txt`):**
     `createWebSocket` calls `(.setExtensions resp (Collections/emptyList))`;
     `Sec-WebSocket-Extensions` is empty and a compressed RSV1 frame closes
     the socket with `opcode 8`.
8. **Bound concurrent connections & shorten HTTP idle timeout (`ROB` Finding 7; `src-runtime/softland/runtime/{jetty,main}.clj`):**
   - **Red (`c2m/red/rob-a06-sockets-limit.txt`, `c2m/red/c2m-extra.txt`):**
     connector `idleTimeout = 200000` ms, no `ConnectionLimit`; under
     `ulimit -n 700`, 509 silent sockets exhausted FDs (`open files 0`).
   - **Green (`c2m/green/rob-a06-sockets-stalled.txt`, `c2m/green/rob-a06-sockets-limit.txt`, `c2m/green/c2m-extra.txt`):**
     `ConnectionLimit` attached (default `2000`, configurable via
     `:max-connections` / `--max-connections`); connector HTTP idle
     timeout lowered to `30000` ms (configurable via `:http-idle-ms` /
     `--http-idle-ms`; WebSocket `idle-ms` stays `60000` ms). Stalled HTTP
     POST ended in `30 s` (down from `200 s`); under `ulimit -n 700` with
     `:max-connections 50`, server FDs stayed bounded at `295` (returning
     to `243`), never exhausting FDs.
9. **Reject unauthenticated `/line` upgrades by default (`ROB` Finding 4; `src-runtime/softland/runtime/{http,main}.clj`):**
   - **Red (`c2m/red/rob-a04-line-reach-binary-pings.txt`):** upgrade with
     no cookie/header returned `101 {:hello {:visitor true}}` and 2,001
     reads reached the read path.
   - **Green (`c2m/green/rob-a04-line-reach.txt`, `c2m/green/c2m-extra.txt`):**
     `:allow-visitors?` defaults to `false` (CLI flag `--allow-visitors`
     off by default); `http/accept` returns HTTP `401`
     `{:could-not :find-her-sign-in :why :no-credential}` with zero
     upgrades and zero reads reaching the read path. Existing visitor
     tests (`proof.clj`, `cluster_proof.clj`, `open_session_proof.clj`,
     `attacks/watch_caps.clj`) explicitly pass `:allow-visitors? true` /
     `--allow-visitors`, and `pure_proof.clj`, `road_proof.clj`, and
     `open_session_proof.clj` assert default `401` rejection.
10. **Global window cap on unauthenticated `POST /sign-in/program` asks (`ROB` Finding 2) + `--trusted-proxy` warning (`ROB` Finding 6) (`src-runtime/softland/runtime/{seam,http,main}.clj`, `src-wire/softland/wire/words.clj`):**
    - **Red (`c2m/red/rob-a01-surface.txt`):** 300 posts from 300 `/64`s
      of one IPv6 `/48` produced `{200 299, 429 1}` (`389` Auth asks kept,
      `415,229` bytes); no startup warning for HTTPS without
      `--trusted-proxy`.
    - **Green (`c2m/green/rob-a01-surface.txt`, `c2m/green/c2m-rc2a-extra.txt`):**
      `seam/ration-program-ask!` enforces a global cross-address sliding
      window cap (`:max-program-asks 30` per `:program-ask-window-ms
      600000` ms) checked in `http/program-asks!` **before** `way-in` and
      Auth, returning HTTP `429` `{:could-not :take-more :why
      :program-asks-paced :most 30}`. In `rob.a01-surface` §3, all 300
      posts across 300 IPv6 `/64`s returned `{429 300}` and total Auth
      asks stayed capped at `30`. **Tradeoff (plainly noted in docstrings):**
      exhausting this cap blocks new program sign-in asks until the window
      moves on, while browser sign-in stays completely unaffected.
      `main/proxy-warning` prints a loud `WARNING:` at `serve` startup
      whenever `--origin` starts with `"https://"` and `--trusted-proxy`
      is empty.

### All proofs and kept review scripts green

**Pure proofs (against `03a31dad`'s `src-store`):**

| Proof | Result |
|---|---|
| `softland.wire.pure-proof` | 70 passed, 0 failed |
| `softland.runtime.command-pure-proof` | 71 passed, 0 failed |
| `softland.runtime.pure-proof` | 72 passed, 0 failed |
| `softland.auth.reference-proof 7` | 243 passed, 0 failed |
| `softland.auth.module-check` | 51 passed, 0 failed |

**`ROB` & `RC2a` kept scripts (`c2m/green/`):** `rob.a01-surface`,
`rob.a02-csrf`, `rob.a03-jwt`, `rob.a04-line reach`, `rob.a06-sockets
stalled`, `rob.a06-sockets limit` (with `:max-connections 50`),
`rob.a07-deflate ratio` (default 401 and `:allow-visitors? true`),
`rob.a08-rest`, `c2m-rob-ws ws-attacks` (`pings`, `binary`, `ratio` with
`:allow-visitors? true`), `probe-command`, `probe-seam-serve`,
`probe-first-acts`, `probe-auth`, `probe-wire`, `probe-misc`,
`probe-cluster`, and `c2m-rc2a-extra` / `c2m-extra` — all green.

**Cluster proofs behind `cluster.lock` (against `03a31dad`'s `src-store`,
`-Dsoftland.store.path` set for subprocess CLI proofs):**

| Proof | Result |
|---|---|
| `softland.runtime.road-proof` | 6 passed, 0 failed |
| `softland.runtime.proof` | 80 passed, 0 failed |
| `softland.runtime.command-proof` | 22 passed, 0 failed |
| `softland.runtime.command-review-proof` | 12 passed, 0 failed |
| `softland.runtime.line-review-proof` | 15 passed, 0 failed |
| `softland.runtime.review-faults-proof` | 6 passed, 0 failed |
| `softland.runtime.two-lines-proof` | 3 passed, 0 failed |
| `softland.runtime.open-session-proof` | 5 passed, 0 failed |
| `softland.runtime.clock-ahead-proof` | 4 passed, 0 failed |
| `softland.runtime.attacks.slow-readers` | 1 passed, 0 failed |
| `softland.runtime.attacks.yes-page` | 1 passed, 0 failed |
| `softland.runtime.attacks.closed-session` | 1 passed, 0 failed |
| `softland.runtime.attacks.unwatched-standing` | 1 passed, 0 failed |
| `softland.runtime.attacks.lost-replacement` | 1 passed, 0 failed |
| `softland.runtime.attacks.sign-in-pace` | 1 passed, 0 failed |
| `softland.runtime.attacks.watch-caps` | 1 passed, 0 failed |
| `probe-cluster` (`RC2a`) | green (all 7 sections) |
| `cluster-proof`, `worker-kill-proof` | load cleanly (`:loaded-ok`; live node run is `D2`'s) |

### Changes beyond this page

- `src-runtime/softland/runtime/sign_in.clj` (`setup!`): also checks
  `(first-acts/valid-way? way)` before `send-at-deploy` so programmatic
  callers (not only CLI `main/-main`) cannot commit acts 1–3 with an
  invalid `:way`.
- `src-wire/softland/wire/words.clj`: added `:program-asks-paced` to the
  docstring of `:take-more` in `could-nots`.
- `src-command/softland/command/main.clj` (`run-end!`): added out-of-band
  closed-session fallback so if a run's Auth session already expired or
  closed while program-owned lends remain in `:lent-to-runs`, `run end`
  still sends those program-owned ending acts on the program's own
  session (and still exits `1` reporting the closed-session error under
  `:closed`).
- `src-command/softland/command/main.clj` (`as-the-wire-reads`): in
  addition to `(nil? (digest/readable-hex-of back))` (which catches
  `#unreadable` such as `100E2147483647M`), also walks `text/feed`'s
  held callback to refuse `#other` (symbols, characters, records) and
  `#too-deep` (vectors nested >260 deep), because `text/feed` renders
  those without throwing.

`git diff --stat 1636ff6f..HEAD` (before this report commit):

```
 src-command/softland/command/main.clj              | 171 ++++++++---
 src-runtime/softland/runtime/first_acts.clj        | 142 +++++++--
 src-runtime/softland/runtime/http.clj              |  31 +-
 src-runtime/softland/runtime/jetty.clj             |  84 ++++--
 src-runtime/softland/runtime/main.clj              | 167 +++++++---
 src-runtime/softland/runtime/seam.clj              | 149 +++++++--
 src-runtime/softland/runtime/sign_in.clj           |  50 +--
 src-wire/softland/wire/words.clj                   |   2 +-
 test-runtime/softland/runtime/attacks/harness.clj  |   8 +-
 .../softland/runtime/attacks/watch_caps.clj        |   4 +-
 test-runtime/softland/runtime/cluster_proof.clj    |   2 +-
 .../softland/runtime/command_pure_proof.clj        | 136 +++++++--
 .../softland/runtime/open_session_proof.clj        |  15 +-
 test-runtime/softland/runtime/proof.clj            |   3 +-
 test-runtime/softland/runtime/pure_proof.clj       | 336 ++++++++++++++++++++-
 test-runtime/softland/runtime/road_proof.clj       |   4 +
 16 files changed, 1074 insertions(+), 230 deletions(-)
```

### Defaults chosen for operators/users and where they live

- **`--sign-in-way` parsing (`src-runtime/softland/runtime/main.clj`,
  `way-word-of`; `first_acts.clj`, `valid-way?`):** default `:google`;
  strips at most one leading `:` (`:google` → `:google`), and rejects
  anything that is not `act/id-keyword?` within the door's 1,024-byte
  keyword ceiling.
- **Unauthenticated `/line` upgrades (`src-runtime/softland/runtime/http.clj`,
  `options-of`/`accept`; `main.clj`, `--allow-visitors`):** `:allow-visitors?`
  defaults to `false` (returns HTTP `401` `:find-her-sign-in`
  `:no-credential`); opt-in via `:allow-visitors? true` or
  `--allow-visitors` once a part is given to everyone.
- **Pending WebSocket pong cap (`src-runtime/softland/runtime/jetty.clj`,
  `default-max-pongs-waiting`; `main.clj`, `--max-pongs-waiting`):**
  default `16` waiting pongs per connection before disconnecting.
- **Concurrent Jetty connections (`src-runtime/softland/runtime/jetty.clj`,
  `default-max-connections`; `main.clj`, `--max-connections`):** default
  `2000` via Jetty's `ConnectionLimit`.
- **Plain HTTP connector idle timeout (`src-runtime/softland/runtime/jetty.clj`,
  `default-http-idle-ms`; `main.clj`, `--http-idle-ms`):** default
  `30000` ms (30 s; WebSocket `idle-ms` stays `60000` ms).
- **Global unauthenticated `POST /sign-in/program` window cap
  (`src-runtime/softland/runtime/seam.clj`, `default-numbers`):**
  `:max-program-asks 30` across all addresses per
  `:program-ask-window-ms 600000` (10 minutes); overridable via
  `--max-program-asks` and `--program-ask-window-ms`. Tradeoff:
  exhausting it blocks new program asks until the window slides, while
  browser sign-in is unaffected.
- **Already-gone lends on `run end` (`src-command/softland/command/main.clj`,
  `run-end!`, `end-prunable?`):** `:refused :live` is pruned from
  `:lent-to-runs`, reported with `:reason :live` and exit `1` without
  closing the session on that run, so a retry closes cleanly with exit
  `0`.

### Found and not mended (sorted by `R5/ACT-1-CUT.md`)

- **Unchanged `"later"` items (not touched per `ACT-1-CUT.md`):** `RC2a`
  Findings 7, 8, 9 and the HTTP `200` status half of Finding 6; `ROB`
  Findings 8–18 and deploy-only items (`ROB` Findings 3, 6 proxy setup,
  `-XX:+ExitOnOutOfMemoryError`, Google OAuth Testing mode — `D2`'s).
- **Observed while running `probe_seam_serve.clj` §3:** direct callers
  constructing `door/open` manually outside `main/start` must wrap their
  `door-read` with `seam/base-point-reader` to share the seam's atomic
  `door-read` turn (`main/start` does this automatically). Not a fault
  in the callers; sorted **later** (only affects custom in-JVM callers).


