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
