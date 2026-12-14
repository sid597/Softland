Model opus, effort high. Waits for nothing: it can start as soon as this file is on disk.

# D · `path2/line-editions`: the line's record, an act id used once, a clock for each place, the rules editions, and Live

## The goal

Write, as new pure Clojure files, the frame of the store's gate: what
happens to every act that arrives, before and after it is judged.

- The line keeps one row for every arrival, taken or refused.
- It keeps every act id it has seen, with the digest of what was sent and
  the verdict, and never judges an id twice.
- Each part of a lane, and its fixed path, keeps a clock of its own, and an
  act is judged at the later of its own stamp and its place's clock.
- Every rules edition that was ever shipped stays runnable, and an act is
  judged by the edition of its judging point.
- **Live**, the first of the gate's three verdict functions: every id the
  act touches is at the stage the act needs.

Write the proof beside it. You wire nothing into the module and you change
no existing file. The other two verdict functions (does the sender have the
standing; does a limit, a rule or a close object) are other briefs'. Your
step takes them as functions.

The laws are `proofs/LAWS.md`, sections A and B (laws 1 to 9 and 54) with
laws 39, 42, 44, 45 and 57. They are the authority. A computable Lean model
exists and is named below; it is a session's proposal, and where it and the
laws differ the laws stand and you report the difference.

## What exists

Read these in the main tree, at these paths. Tonight's pages may not be in
your worktree, so read them here and write only there.

- `/mnt/data/projects/Softland/CLAUDE.md` and
  `/mnt/data/projects/Softland/src-store/CLAUDE.md`: how this repository
  and the store's tree are written. Code says what happens; a check with
  its sentence says what must hold; a short note only for a why, a trap or
  a limit; no README and no map of the tree.
- `/mnt/data/projects/Softland/proofs/LAWS.md`: laws 1 to 9, 39, 42, 44, 45,
  54, 57, and section L.
- `/mnt/data/projects/Softland/proofs/MACHINE.md`, §1 to §5, §7 and §11.
- `/mnt/data/projects/Softland/proofs/Machine/Core.lean`: `Stamp.later`,
  `find`, `slotItems`, `isLatest`, `namesOk`, `liveWith`, `Live`, `placed`,
  `oncePerSlot`, `reachedOf`, `judgingPoint`, `State.take`, `step`,
  `Judged`, `Line`, `run`, and for the record of act ids `Act.sent`,
  `Act.idOk`, `Cause`, `Line.held`, `Line.causeOk`, `Answer`, `Line.answer`
  and `Line.step`. Another session is changing this file tonight. If
  `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md`
  is not on disk, the file is mid-change: take the rules from the laws,
  from this brief and from
  `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/mend-list.md`
  (items 1, 2, 3 and 6), and say so in your report.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/statements.md`,
  items 1 and 9. Each row has a pair of short histories in
  `/mnt/data/projects/Softland/proofs/Machine/Pairs.lean`.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/shapes.md`,
  sections 3, 5, 6a, 6b, 7 and 14. The bytes of an act id, what a cause
  holds and the place of an act are open and are Sid's. You fix none.
- `/mnt/data/projects/Softland/proofs/PASS-3.md`, "After the third pass":
  L20, L22, L25 and L26, none answered.
- Today's store, as what exists and not as a base:
  `/mnt/data/projects/Softland/src-store/softland/store/gate/stamp.clj`
  (one count for a lane, raised by every decision) and
  `/mnt/data/projects/Softland/src-store/softland/store/gate/walk.clj`
  (a thing that comes again finds its answer; the digests are not
  compared).

## Where you work

- From `/mnt/data/projects/Softland` run
  `git worktree add -b path2/line-editions /mnt/data/projects/Softland-path2-line-editions main`.
  If the branch or the folder is already there, delete nothing: report it
  and stop.
- Write and commit in that worktree and nowhere else. No push, no merge, no
  rebase onto another branch. No attribution line of any kind in a commit
  message.
- The shell is zsh: an unquoted variable is not split into words.
- Never read `src/app/server/env.clj` or a `.env` file. Name an environment
  symbol; never its value.
- You write no Rama. If you read or explain Rama code, load the `rama`
  skill first. If you ever run a check on a cluster, it runs behind `flock`
  on
  `/mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
  Nothing in this brief needs a cluster.
- Run the proof from the worktree's root:
  `clojure -M:store -m softland.store.editions-proof`.

## The files you own

All new. You touch no other file.

- `src-store/softland/store/record/judged.clj`: the line's row and the
  record of act ids.
- `src-store/softland/store/gate/editions.clj`: the clocks, the judging
  point, the table of editions, and the step.
- `src-store/softland/store/gate/live.clj`: Live.
- `test-store/softland/store/editions_proof.clj`
- `src/proposal/waist1-machine-2026-12-15/run-2/builds/D-report.md` (make
  the folder if it is not there)

## The forms your functions take

Forms in memory, for your functions and your proof. They are not stored
forms: brief H maps whatever is stored onto them.

```clojure
;; a place: any value. The laws name two kinds: [:part <id>] and :fixed-path
;; a point: {:base 4812 :edition 3}, and on the fixed path also :time

;; an act, as the gate has taken it apart
{:id        <act id>
 :digest    <the digest of what the sender sent>
 :sender    <party>                  ; :person.<uuid> :agent.<uuid> :run.<uuid> :system
 :place     <place>
 :stamp     {:base 4812 :edition 3 :time 1797300000123}   ; the door's
 :position  207                      ; in the base only: its own position in the base's line
 :starts    [{:id … :kind … :slot … :replaces … :holds …} …]
 :ends      [<id> …]
 :stands-on [<id> …]
 :based-on  <anything>               ; kept; never read
 :cause     nil}                     ; or {:act <id> :place <place> :chain 2}, on a stored reaction's act

;; an item: a start, with the act's place and the point it was judged at
{:id … :kind … :slot … :replaces … :holds … :place <place> :judged-at <point>}

;; the line: what the gate keeps for one lane
{:record  [<row> …]                  ; one for every arrival, in order
 :ids     {<act id> {:digest … :verdict …}}
 :started [<item> …]                 ; only grows
 :ended   #{<id> …}                  ; only grows
 :reached {<place> <point>}}         ; moved only by a taken act

;; a row of the record
{:act <act id> :digest … :verdict :taken        ; or [:refused <word>]
 :place <place> :judged-at <point> :door-time … :who <party>}
```

## The rules, from the laws

1. **Every act is judged once,** by the state before it, and is kept
   whether taken or refused. A refused act changes nothing (law 2), but
   that its id is used (law 54).
2. **An act id is used once in a line** (law 54). In this order:
   - The id has to be made from the act's own sender. A thing whose id is
     not is refused, and is **not** written into the record of ids: if it
     were, anyone who learned one of her ids could use it up before she
     sends. It still gets a row in the record of arrivals.
   - If the line already holds the id: with the same digest, the act is
     answered with the kept verdict and is not judged; with another digest,
     it gets a word of its own. Either way nothing changes, and no row is
     added.
   - Otherwise it is judged, and its id, digest and verdict are kept.
3. **Clocks** (law 7). Each part keeps the newest base point and rules
   edition it has judged by, and so does the fixed path, which also keeps
   the door's time. An act is judged at the later of its own stamp and what
   its place has reached, each coordinate by itself. Only a taken act moves
   its place's clock, to its judging point. No clock goes back. In the base
   an act is judged at its own position in the base's line.
4. **Editions** (law 6). An old act keeps its answer when the code changes.
   A table goes from a rules edition to the function that judges under it.
   An entry is never edited; a new edition is a new entry. An act is judged
   by the entry of the edition in its judging point.
5. **A second run** over the same acts with the same stamps gives the same
   record, the same ids, the same started, ended and reached (law 4).
   Nothing but the acts in their order and their stamps goes into a
   verdict: no clock, no random number, no other lane (laws 3, 8).
6. **`:based-on`** is kept on every act and no check reads it (law 39).
7. **Live** (`MACHINE.md` §5):
   - each id the act starts is new in the line;
   - each id it ends by name is started and not ended;
   - each id it stands on stands;
   - an item of a slot that it stands on is the latest of its slot;
   - if it names an item of a slot as the one it replaces, that item is
     still the latest of that slot.
8. **Slots** (`MACHINE.md` §7). A slot holds one value at a time: its latest
   item. An act starts at most one item into a slot. An owner state must
   name the state it replaces. A row may name one row of its own cell
   (`:replaces`). A rule, a limit or a setting names none: the latest wins.
9. **One act, one place** (law 57). What an act starts sits where its kind
   sits, and an act that ends a thing sits where that thing sits. An owner
   act, a voice, a challenge and an "I am here" sit only on the fixed path
   (law 17). A row sits only in a part (law 34). The place is not the
   sender's to choose.
10. **A stored reaction's act** carries a cause that the core stamped. Its
    id is made from that cause, so the same cause never gives two acts
    (law 42). A chain of causes has a maximum length (law 44). The act sits
    in the place of its cause unless it stands on a release (law 45). An
    act with a cause is sent by a stored reaction and by nobody else. Where
    the line itself holds the act that fired the reaction, the gate does
    not believe the stamp: that act was taken, it sat where the stamp says,
    and its chain was one shorter. Where the line does not hold it, the
    cause is in another lane (law 3), the stamp has to say so by naming no
    place, and it is believed as a door's stamp is.

## What is open, and the input you take for it

Nothing below may stop you. Each is an input of your functions with the
default given, and your report lists each as "an input, not decided".

| Matter | Where it is open | Input, and its default |
|---|---|---|
| The bytes of an act id | `LAWS.md`, section L; `shapes.md` 14 | `:made-by?`, a function of an act that says whether its id is made from its sender. Brief A builds the real one. For your proof, an id that is a pair of sender and pick |
| A refused act uses up its id | `PASS-3.md`, L25. Law 54 says it; law 2's words do not | It does |
| An act that starts nothing and ends nothing | `PASS-3.md`, L20. No law says it | `:refuse-an-act-that-does-nothing?`, default true |
| What the cause holds, and the longest chain of causes | `PASS-3.md`, L26; section L has no number | The three things in the form above. `:made-from-cause?`, a function of an act. `:max-causes`, default nil: no length is refused |
| Which senders are stored reactions | no party of today's store is one (`act.clj` has a person, an agent, a run and `:system`) | `:reaction?`, a function of a party. Default: none is. For your proof, a party of your own |
| Where the base's own kinds sit (its policy, a person's keys) | `PASS-3.md`, L22 | A place is any value the caller gives, and every place has a clock. You need to know only the two that the laws name |
| "Or the fixed path" | **Law 57 failed step 0** (`run-2/check-laws-v3.md`): Sid answered "one act, one part", and the fixed path was not in the question | The fixed path is a place with a clock of its own, as law 7 already has it |
| Where an act that takes T sits, other than the owner act and the close | section L | Where the thing it ends sits |
| Where each kind sits, and whether a start into a slot names the item it replaces | the table of kinds, which brief F writes as data | `:kinds`, a map from a kind to `{:sits … :naming …}`. For your proof, write out the rows you need from `MACHINE.md` §11 |
| Whether an id stands | brief B | `:stands?`, a function of the line and an id. Default: started and not ended |
| The other two verdict functions | briefs B, C and F | An entry of the table of editions is a function of the line, the act and the judging point that returns `:taken` or `[:refused <word>]`. Your step calls Live first, then that function |

If you find that a rule cannot be written without a shape or a rule that
this brief does not give, stop that part, write "missing shape" with what
is missing in your report, and go on with the rest.

## What done is

The proof prints each sentence below after `PASSED` or `FAILED`, and ends
with a non-zero exit when one failed.

Each sentence is also **shown red once**. For each, the proof holds a copy
of the function under check with that one rule taken out, runs the same
check on the copy, and prints `RED` and the sentence when the check fails
on it, as it must. A copy on which the check still passes is a failure of
the proof.

1. An act that arrives under an id the line holds is not judged: with the
   kept digest it is answered with the kept verdict, with another digest it
   gets its own word, and in both cases the line is unchanged.
2. A thing whose id is not made from its own sender is refused and its id
   is not used.
3. A refused act changes nothing but that its id is used.
4. An act is judged at the later of its own stamp and what its place has
   reached, each coordinate by itself; in the base, at its own position.
5. Only a taken act moves a clock, it moves only the clock of its own
   place, and no clock goes back.
6. An act is judged by the function of the rules edition in its judging
   point, and adding an edition changes no row that was judged under an
   older one.
7. A second run over the same acts and stamps gives the same record, ids,
   started, ended and reached; and an arrival changes no earlier row.
8. A run that reads the kept verdicts and judges nothing gives the same
   started, ended and reached as the run that judged.
9. Changing `:based-on` changes no verdict.
10. Each id an act starts is new, each id it ends by name is started and
    not ended, and each id it stands on stands; an act that breaks one is
    refused in Live's name.
11. An act adds at most one item to a slot; an owner state that does not
    name the latest one is refused; a row that names a row which is no
    longer the latest of its cell is refused in Live's name only when the
    caller says so.
12. An owner act, a voice, a challenge and an "I am here" are taken only on
    the fixed path, a row only in a part, and an end only where the thing
    it ends sits.
13. An act that starts nothing and ends nothing is refused.
14. A stored reaction's act whose id is not made from its cause, whose
    chain is longer than the maximum, which sits outside the place of its
    cause with no release, or whose stamp is not true to an act that the
    line itself holds, is refused; a person's act that carries a cause is
    refused; with no maximum set, no length is refused.
15. The histories of `Pairs.lean` for `theStateOnlyGrows`,
    `anIdStartsOnce`, `theFixedPathIsNotTheSendersChoice`,
    `anEndSitsWhereWhatItEndsSits`, `anActAddsOneItemToASlot` and
    `theBaseAtItsOwnPositionDoesNot` give the answers the Lean gives.
    (Write each history out as data in the proof, with the answer copied
    from the Lean file and the name of its pair beside it. Do not run Lean:
    the harness of brief G does that.)
16. On 10,000 generated histories, sentences 3, 5 and 7 hold after every
    act.

**On sentence 11.** Law 39 makes "stale" a rule of the part, as data, with
a default. So the check that a replaced row is still the latest is not
Live's own for a row: it belongs to the refusers, which brief F builds.
Live checks it for an owner state always, and for a row only when the
input `:stale-in-live?` is true. Its default is false.

Done is: all sixteen print `PASSED`, each of 1 to 14 has printed `RED`
once, the files and the report are committed on `path2/line-editions`, and
the report says what you read, what you ran, what you assumed, each input
you took, and the last commit's id.

## What comes to Sid

Nothing is decided here. Put in your report, under "For Sid": any rule of
laws 1 to 9 or 54 that you could not write as it is worded; any place where
the Lean model and the laws differ, the order of rule 2 among them;
anything you had to assume that is not in the table of inputs.

## What not to touch

- Every file but the five you own. No existing file of `src-store/` or
  `test-store/`, no README, and never a "Decisions of …" section.
- `proofs/`, `NOW.md`, and every page under `src/proposal/` but your
  report.
- The main tree, every other worktree, and the branches
  `fix/store-confirmed-bugs`, `fix/auth-before-first-act` and
  `fix/auth-and-deploy-readiness`. You need none of them.

## The judge

`proofs/LAWS.md` for what must hold. The Lean model for how a rule can be
computed, where it agrees with the laws. `src-store/CLAUDE.md` for how the
code and its proof are written.

## Your last reply

At most 15 lines: done or not; the files you wrote and the last commit's
id; how many sentences passed and how many were shown red; what stopped
you, if anything did. Everything else goes in the report.
