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
