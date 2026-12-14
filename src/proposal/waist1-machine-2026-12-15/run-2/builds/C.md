Model opus, effort high. Waits for nothing: it can start as soon as this file is on disk.

# C · `path2/voices`: the owner state, voices, acts that take T, silence, and a person's signing keys

## The goal

Write, as new pure Clojure files, the part of the store's gate that judges
what the owners of a lane do together: whether an owner state is lawful,
whether an act that takes T has the voices it needs, when an owner's time
has run out, what a removal by silence may change, what a closed lane still
takes, and who may add or revoke a signing key. Write the proof beside it.
You wire nothing into the module and you change no existing file.

This is the heaviest of tonight's five builds. In the Lean model of the
gate, most of 1,200 lines is here.

The laws are `proofs/LAWS.md`, section D (laws 16 to 23, 52, 53) with laws
32, 33 and 56. They are the authority. A computable Lean model exists and
is named below; it is a session's proposal, and where it and the laws
differ the laws stand and you report the difference.

## What exists

Read these in the main tree, at these paths. Tonight's pages may not be in
your worktree, so read them here and write only there.

- `/mnt/data/projects/Softland/CLAUDE.md` and
  `/mnt/data/projects/Softland/src-store/CLAUDE.md`: how this repository
  and the store's tree are written. Code says what happens; a check with
  its sentence says what must hold; a short note only for a why, a trap or
  a limit; no README and no map of the tree.
- `/mnt/data/projects/Softland/proofs/LAWS.md`: laws 16 to 23, 32, 33, 52,
  53, 56, 58, sections K and L, and "The third pass" for answers 1, 2, 4
  and 12.
- `/mnt/data/projects/Softland/proofs/MACHINE.md`, §8, §9 and §11.
- `/mnt/data/projects/Softland/proofs/Machine/Core.lean`: `Family`,
  `weightOf`, `Family.weighted`, `Family.silence`, `Family.pageRule`,
  `Seat`, `OwnerState`, `lawfulState`, `answers`, `openChallenges`,
  `timedOut`, `bySilence`, `tBacked`, `seatsAccount`, `voiceSigned`.
  Another session is changing this file tonight. If
  `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md`
  is not on disk, the file is mid-change: take the rules from the laws,
  from this brief and from
  `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/mend-list.md`
  (items 5, 7, 8, 9 and 13), and say so in your report.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/statements.md`,
  item 2 and the rows named in "What done is". Each has a pair of short
  histories in `/mnt/data/projects/Softland/proofs/Machine/Pairs.lean`.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/shapes.md`,
  sections 7, 8 and 11. The stored form of the owner state is open and is
  Sid's. You fix none.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/check-laws-v3.md`:
  laws 21 and 52 failed the check against what was put to Sid. You build on
  both, and each is an input below.
- `/mnt/data/projects/Softland/proofs/PASS-3.md`, "After the third pass":
  P15, P16 and L23, none answered.
- Today's store has no owner state, no voice and no signing key. An owner
  today is a permission that allows everything
  (`/mnt/data/projects/Softland/src-store/softland/store/gate/decision.clj`).
  Nothing of it is a base for this build.

## Where you work

- From `/mnt/data/projects/Softland` run
  `git worktree add -b path2/voices /mnt/data/projects/Softland-path2-voices main`.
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
  `clojure -M:store -m softland.store.voices-proof`.

## The files you own

All new. You touch no other file.

- `src-store/softland/store/gate/voices.clj`
- `test-store/softland/store/voices_proof.clj`
- `src/proposal/waist1-machine-2026-12-15/run-2/builds/C-report.md` (make
  the folder if it is not there)

If `voices.clj` grows past what one file reads well, split it into
`gate/voices.clj`, `gate/silence.clj` and `gate/signing_keys.clj`, all new,
and name them in your report.

## The forms your functions take

Forms in memory, for your functions and your proof. They are not stored
forms: brief H maps whatever is stored onto them.

```clojure
;; a point: where an act was judged. :time is the door's time, read only on the fixed path
{:base 4812 :edition 3 :time 1797300000123}

;; the owner state: an item on the fixed path
{:id <id> :kind :owner-state :place :fixed-path
 :replaces <id of the owner state it was written against>
 :holds {:seats      [{:ownership <id> :person <party> :weight 2} …]
         :T          3
         :timer      nil                    ; off, or {:set-time <milliseconds>}
         :signatures false}}

;; a voice: an act of its own by one owner, which lands before the act it is for
{:id <id> :kind :voice :holder <party> :place :fixed-path :judged-at <point>
 :holds {:given-under <id of an owner state>
         :agrees-to   <the content of the act it is for, as one value>
         :signed?     true}}

;; a challenge, and an "I am here"
{:id <id> :kind :challenge :holder <party> :place :fixed-path :judged-at <point>
 :holds {:against <ownership id>}}
{:id <id> :kind :here :holder <party> :place :fixed-path :judged-at <point>}

;; a signing key, in the base
{:id <id> :kind :signing-key :holder <person> :holds {:signed-by <key id or nil>}}

;; what the judge reads
{:started [<item> …]                 ; in the order they were started
 :ended   #{<id> …}
 :reached {:fixed-path <point>}}
```

"The content of an act" is what a voice agrees to: the act's place, what it
starts and ends, and the owner state it stands on. Your functions compare
it for equality and never look inside.

## The rules, from the laws

1. **A lawful owner state** (laws 16, 17, 18). Every weight is at least 1
   and T is at least 1. The owners can reach T. With two or more owners,
   none reaches T alone. Owners are counted by person, and a person holds
   one ownership in a lane at a time. Only a person is an owner.
2. **The owner act** states the whole change at once and names the owner
   state it was written against. It is refused if that state is no longer
   the current one. A challenge or an "I am here" does not change that
   state (law 17).
3. **A voice** is an act of its own by one owner. It lands before the act
   it is for and says which act, with what content. It is kept with the
   owner state it was given under, apart from what it agrees to (law 53).
   A voice that names an owner state other than the current one is refused
   when it arrives. Where signatures are on, it is signed (law 32); you
   take `:signed?` as given, the check of the signature is brief A's.
4. **An act that takes T** is taken only if the live voices that name it
   reach T, each owner counted once with her weight. For a removal by
   silence the number is lower: rule 6 (laws 17, 53).
5. **Silence** (law 21). By T the owners may switch on a timer with a set
   time; it is off by default.
   - Any one owner may challenge another. Nobody else may. A challenge
     against an owner already challenged changes nothing.
   - Only a taken act of hers on the fixed path stops her clock: an "I am
     here", or a voice of hers on any act that takes T. An answer counts
     once it is taken: taking the voice back later does not open the
     challenge again.
   - An owner may send an "I am here" whether the timer is on or off.
   - The fixed path's clock only moves forward, by taken acts. A challenge
     starts at the later of that clock and its own door time. A removal
     counts the later of the two as now.
   - Her time has run out when a challenge against her has been open for at
     least the set time.
6. **A removal by silence** is an owner act that removes only owners whose
   time has run out. It needs the lower of T and the weight of the owners
   who remain. T becomes that same number. It changes nothing else: no
   weight, no other ownership, no setting (law 21).
7. **A closed lane** still takes the voices that an erase by T needs, and
   removal by silence still works in it; nothing else changes its owners
   (law 20).
8. **Signing keys** (laws 32, 33, 56). Only a person adds a key for
   herself: her first by signing in, any further one signed by a key she
   already holds. A key is revoked by its person, or by the base's owners
   by T. Several keys of one person are one voice.

## What is open, and the input you take for it

Nothing below may stop you. Each is an input of your functions with the
default given, and your report lists each as "an input, not decided".

| Matter | Where it is open | Input, and its default |
|---|---|---|
| The stored form of the owner state: weights and T, or the sets that win | `LAWS.md`, section L; `shapes.md` 8 | `:wins?`, a function of an owner state and a set of ownership ids. Default: their weights reach T. Write the silence rule both ways, as "the sets that won and lie inside those who remain, with all who remain added" and as law 21's lower number, and check that they agree (sentence 9) |
| Which acts of hers answer a challenge | **Law 21 failed step 0.** It keeps an "I am here" or a voice; "any taken act of hers on the fixed path" was what was put to Sid | `:answers`, one of `:here-or-voice` (the default, the law as written) and `:any-taken-act-on-the-fixed-path`. Build and check both |
| Whether her own challenge of another stops her clock | section L | Covered by the input above: it does under the second value and not under the first |
| Which acts take T beyond the owner act and the close, and how many owners each other power takes | **Law 52 failed step 0.** It calls a default what laws 22 and 56 say as rules | `:takes-T?`, a function of an act. Default: the owner act, the close, erasing another's bytes or vault entry, a change of the base's policy or the handing of a piece of it, the revoking of another's key |
| The three defaults of a voice | section L: they may become settings of the owner state | `:voice-dies-with-its-state?` true, `:voice-can-be-taken-back?` true, `:voice-can-be-lent?` false |
| What a closed lane takes so that removal by silence works | `PASS-3.md`, L23 | `:close-takes`, a set. Default: a challenge, an "I am here", a voice for a removal by silence or for an act that only takes away, and the removal itself. The timer's setting cannot change after close |
| Whether the gate adds the door's two distances to the set time | `PASS-3.md`, P16 | `:margin`, default 0 (the law as written) |
| A person with no key left | `PASS-3.md`, P15 | `:first-key-means`, one of `:first-ever` (the default) and `:whenever-she-holds-none` |
| Who may send an act that takes T once its voices are in | section L | `:may-send?`, default: anyone |
| Whether she has signed in, and whether she holds a key | read from the base by the gate (laws 3, 16) | `:signed-in?` and `:holds-a-key?`, functions of a person, given by the caller |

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

1. An owner state is lawful exactly when every weight and T are at least 1,
   the owners can reach T, with two or more owners none reaches T alone,
   and no person holds two ownerships.
2. An owner act that names an owner state other than the current one is
   refused, so of the owner acts written against one state at most one is
   taken.
3. An act that takes T is backed exactly when the owners whose live voices
   name its content reach T, each owner counted once.
4. A voice for other content, a voice of a party who is no owner in the
   state it was given under, and a second voice of the same owner each add
   nothing; a voice that names an owner state other than the current one
   is refused when it arrives.
5. A voice is dead once the owner state it was given under is replaced, its
   owner can take it back before the act lands, and it cannot be lent; with
   each of the three settings turned, the check turns with it.
6. Only an owner may challenge, only another owner, and a challenge against
   an owner already challenged changes nothing.
7. An owner's time has run out exactly when a challenge against her has
   been open for the set time with no "I am here" and no voice of hers
   taken since; under the other value of the input, any taken act of hers
   on the fixed path answers too.
8. A removal by silence removes only owners whose time has run out, needs
   the lower of T and the weight of those who remain, sets T to that
   number, and is refused if it changes a weight, another ownership or a
   setting.
9. For two to five owners with weights of one to five and every T that
   makes the state lawful, the two ways of writing the silence rule pass
   the same acts, every removal leaves a lawful state, and none lets one
   remaining owner act alone while two or more remain.
10. The named histories give the Lean's answers: weights 5, 0, 1 with T 6
    (`theFloorOfOneIsNeeded`); weights 2, 2, 2 with T 5
    (`severalAreRemovedInOneAct`); four owners of weight 1 with T 2
    (`aRaceAtFourOwnersOfOne`); three owners of weight 2 with T 3
    (`noRaceAtThreeOwnersOfTwo`). (Write each out as data in the proof, with
    the answer copied from `Pairs.lean` and the name of its pair beside it.
    Do not run Lean: the harness of brief G does that.)
11. Three histories that the laws before the third pass let through are
    refused: a voice for a close that outlives a change of owners
    (`aVoiceSurvivesAChangeOfOwners`); one person with two ownerships who
    reaches T alone (`onePersonReachesTAlone`); and in a closed lane a
    voice for an erase by T is taken, where `noVoiceInAClosedLane` had it
    refused.
12. A closed lane takes a challenge, an "I am here", a voice for a removal
    by silence or for an act that only takes away, and the removal itself,
    and takes no other change of its owners and no change of the timer.
13. A first key is taken only from its person by signing in, a further key
    only when signed by a key she holds, and a key is revoked only by its
    person or by the base's owners by T; with the other value of the input,
    a person who holds no key gets a first key again.
14. With the margin set, no owner is removed without enough voices before
    the set time and the margin have passed on the stamps; with the margin
    at 0 the rule is the law as written.

Done is: all fourteen print `PASSED`, each has printed `RED` once, the
files and the report are committed on `path2/voices`, and the report says
what you read, what you ran, what you assumed, each input you took, and
the last commit's id.

## What comes to Sid

Nothing is decided here. Put in your report, under "For Sid": any rule of
laws 16 to 23, 52, 53 or 56 that you could not write as it is worded; any
place where the Lean model and the laws differ; any history in which the
two values of an input give a result that a person would want to know of
before she chooses; anything you had to assume that is not in the table of
inputs.

## What not to touch

- Every file but the ones you own. No existing file of `src-store/` or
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
