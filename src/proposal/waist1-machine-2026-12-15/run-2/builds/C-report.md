# Brief C, `path2/voices`: report

Written 15 December 2026 by the session that carried out brief C of run 2.
Every line is a session's. Nothing here is decided.

## Done or not

Done. The proof prints `PASSED` for all 14 sentences. Every sentence was
also shown red: 37 copies, each with one rule taken out, failed the check
(per sentence: 6, 1, 1, 4, 3, 3, 2, 4, 1, 2, 3, 2, 4, 1). No copy passed
and none threw. The run takes about 4 seconds and exits 0.

- Code commit: `56bede8d` on `path2/voices`. This report is committed after
  it. The reply to the main session gives the id of that last commit.
- Worktree: `/mnt/data/projects/Softland-path2-voices`, made from `main` at
  `a882f38a`.

## The files

The code is split three ways, as the brief allows:

- `src-store/softland/store/gate/voices.clj` holds the owner state, the
  owner act, voices, backing by T, the close, a closed lane, and `judge`
  and `run`, the one way in.
- `src-store/softland/store/gate/silence.clj` holds the challenge, the
  "I am here", answering, timing out, and removal by silence, with its rule
  written both ways.
- `src-store/softland/store/gate/signing_keys.clj` holds adding and revoking
  a signing key.
- `test-store/softland/store/voices_proof.clj` is the proof.

Every rule that a sentence names is a named entry in a list of checks, such
as `lawful-rules`, `owner-act-checks` or `removal-rules`. An act is refused
with the word of the first check it fails. Most red copies are that list with
one entry taken out. The others are one function written out again in the
proof with one line changed.

## What I read, what I ran

- **Read.** `CLAUDE.md`, `src-store/CLAUDE.md`, `proofs/LAWS.md` (all of
  it), `proofs/MACHINE.md` §1 to §11, `proofs/PASS-3.md` "After the third
  pass", `run-2/mend-list.md`, `run-2/check-laws-v3.md` (the failures, and
  the rows for laws 21, 52 and 53), `run-2/shapes.md` §7, §8 and §11, and
  `statements.md`.
- **The Lean.** I read the named definitions of `proofs/Machine/Core.lean`,
  the `Table.v3` value and its fields. In `Pairs.lean` I read the pairs of
  sentences 10 and 11.
- **Core.lean was mid-change.** `run-2/mend-core-report.md` was not on disk,
  and `Core.lean` had changes in the main tree that were not committed. I
  read that working copy. Where it and the laws differ I took the laws, the
  brief and mend items 5, 7, 8, 9 and 13.
- **Ran.** `clojure -M:store -m softland.store.voices-proof`, from the
  worktree's root. It printed 14 `PASSED` and 37 `RED`, with 0 failures.
  - I also checked that a broken rule gives a non-zero exit. With one rule
    of `lawful-rules` removed, sentence 1 failed and the run exited 1.
  - I ran one trace in scratch (see "For Sid", the timer that was off).
  - Lean was not run, and no cluster was used.

## Each input, and its default

Each of these is an input, not decided. Each is a key of `voices/defaults`.

| Input | Default | Where it is open |
|---|---|---|
| `:wins?`, a function of an owner state and a set of ownership ids | their weights reach T | section L; `shapes.md` 8 |
| `:answers` | `:here-or-voice` (law 21 as written). `:any-taken-act-on-the-fixed-path` is built and checked too (sentence 7) | step 0, law 21; section L, her own challenge |
| `:takes-T?`, a function of an act and what the judge reads | law 52's list. The owner act and the close take T whatever it says | step 0, law 52 |
| `:voice-dies-with-its-state?` | true | section L |
| `:voice-can-be-taken-back?` | true | section L |
| `:voice-can-be-lent?` | false | section L |
| `:close-takes` | `#{:challenge :here :voice-for-a-removal-by-silence :voice-for-an-act-that-only-takes-away :removal-by-silence}`. An act that only takes away is always taken. The timer cannot change after close, whatever this says | `PASS-3.md` L23 |
| `:margin` | 0 (the law as written) | `PASS-3.md` P16 |
| `:first-key-means` | `:first-ever`. `:whenever-she-holds-none` is built and checked (sentence 13) | `PASS-3.md` P15 |
| `:may-send?` | anyone | section L |
| `:signed-in?`, `:holds-a-key?` | `(constantly false)`. The caller gives them, read from the base | laws 3, 16 |

The brief's table does not have the next two. I added them as inputs (see
"Missing shapes"):

| Input | Default |
|---|---|
| `:borrows-from?`, a function of a party and an ownership id | `(constantly false)` |
| `:base?` | false |

## What I assumed

- **An act's form in memory.** It follows `MACHINE.md` §4:
  `{:id :sender :place :stamp :signed? :starts [items] :ends #{ids}}`.
  - The lane's "open" is an item of kind `:open`, which the close ends.
  - An ownership is no item of its own: it is a seat of the owner state.
    It is live while it is a seat of the current state. Once an owner act
    ends it, its id is in `:ended`.
- **The content of an act** is its place, what it starts and what it ends.
  The brief says it also holds "the owner state it stands on". I left the
  state out: law 53 keeps the state a voice was given under apart from what
  it agrees to, and an owner act names its state in what it starts. The
  Lean's `contentOf` is the same three things. The brief's line follows
  `MACHINE.md` §8.
- **The content is read inside in one place.** The brief says the functions
  "never look inside" the content. In a closed lane, a voice has to be sorted
  by what it is for: a voice for a removal by silence, a voice for an act
  that only takes away, or another voice. So `closed-word` reads inside the
  content, and nothing else does. The Lean does the same (`silentShape`).
- **Signatures.** A voice carries `:signed?` in the voice, as the brief's
  form has it. Every other act on the fixed path carries it on the act.
  Both are taken as given.
- **A second challenge** against an owner who is already challenged is
  *taken*, and changes nothing. Every open challenge counts, so the first
  one keeps her clock running. That is what lets her own challenge stop her
  clock under the second value of `:answers`.
- **Law 16 on keys** is asked of each new owner. When an owner act switches
  signatures on, it is asked of every owner. An owner who is already seated
  and loses all her keys is not blocked by it.
- **Revoking another's key.** The default list says it takes T, and then
  the voices must reach T. If a caller's `:takes-T?` says it does not take
  T, my code refuses the revoke outright: I read law 56's "by its person, or
  by the base's owners by T" as a rule (step 0, law 52).
- **What a removal by silence leaves** is checked on the weights: T becomes
  law 21's number. If `:wins?` were a stored set of winning sets, this shape
  check would have to change. It reaches no further than `:wins?` does.
- **Weights in sentence 9** are swept as rising lists. Every other order is
  only a relabelling of the same owners. In all, 2,100 lawful states are
  checked, with every removal and every set of voters.

## Missing shapes

These parts are written as far as the brief's forms allow.

1. **Who sent an owner act or a close.** Neither starts an item that she
   holds, and the judge's form keeps no sender for them. So under
   `:any-taken-act-on-the-fixed-path` they do not answer a challenge. The
   same holds for taking a voice back. The Lean has the same limit
   (`anyFixedActAnswers`).
2. **A lend of an ownership to an agent**, for `:voice-can-be-lent?`. I took
   it as `:borrows-from?`, a function the caller gives. A lent voice names
   the ownership it speaks for at `[:holds :for]`. The permission chain that
   would back it is not in this brief.
3. **Whether the line is the base.** In the base, signatures are always on
   (law 32) and the base never closes (law 20). I took this as the input
   `:base?`.
4. **Where a signing-key act sits** (L22). Key acts are given the place
   `:signing-keys` in the proof. The code checks no place for them.

## For Sid

- **Two of the laws could not be written exactly as worded.**
  - **Law 20, "nothing else changes its owners".** This needs a reading of
    which voices a closed lane takes. L23 gives one, and I built it as the
    input `:close-takes`.
  - **Law 53, "its owner can take it back before the act lands".** The code
    also lets her take a voice back *after* the act lands. That changes
    nothing, except that the answer it gave a challenge still counts.
- **Laws 21 and 52 failed step 0.** Each is built for both readings, as an
  input. Under `:takes-T?`, law 52's list and laws 22 and 56 still disagree
  (see "Revoking another's key" above).
- **Where the Lean and the laws differ:**
  - The content of an act (see above).
  - I found no other difference in what I read of `lawfulState`, `answers`,
    `timedOut`, `bySilence`, `tBacked` and `Family.silence`. This was a
    reading, not a run. The only Lean answers the proof holds are the ones
    copied by hand for the four named pairs (sentence 10) and the three
    pairs of sentence 11, and the code gives each of them.
- **Histories that a person would want to see before choosing:**
  - **A challenge sent while the timer is off counts as soon as it is
    switched on.** Traced in scratch, not in the proof:
    - owners ana 2, ben 2 and cy 1, with T 3 and the timer off;
    - ana challenges cy at time 0;
    - at 500, ana and ben switch the timer on, with a set time of 100;
    - at 501, cy's time has already run out.

    The laws let anyone challenge with the timer off. The Lean does the
    same. Either a challenge needs the timer on, or the clock starts at the
    later of the challenge and the switch-on. This is not an input today.
  - **`:answers`.** Under the second value, an owner who is challenged
    keeps herself seated by challenging others, without ever sending an "I
    am here" (sentence 7, the case "her own challenge of another").
  - **`:voice-dies-with-its-state?` off.** This lets
    `aVoiceSurvivesAChangeOfOwners` through again (sentence 5).
  - **`:margin`.** Take a timer of 10 and a margin of 3, with challenges at
    0 and a removal stamped at 10. Under the law as written the removal is
    taken; with the margin it is refused (sentence 14). P16's trace is the
    same shape.
  - **`:first-key-means`.** P15's two traces stand. The proof shows only that
    each value behaves as named (sentence 13).
- **Assumed beyond the table of inputs:** `:borrows-from?`, `:base?`, the
  act's form, the lane's "open" item, ownerships as seats, law 16 asked of
  new owners only, and a second challenge being taken.
