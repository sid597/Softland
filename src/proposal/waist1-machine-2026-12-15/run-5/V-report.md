# V: build C, an "I am here" and a challenge stand on an ownership

16 December 2026, one session (opus, high), no subagent. Brief:
`V-voices-two-checks.md` beside this page. `R4` is
`src/proposal/waist1-machine-2026-12-15/run-4`. The harness's paths are in
the worktree `/mnt/data/projects/Softland-path2-conformance` (branch
`path2/conformance`), C's in `/mnt/data/projects/Softland-path2-voices`
(branch `path2/voices`). Scratch files are under
`proofs/.lake/scratch/v/` in the conformance worktree.

## The counts

| | Before (C at `e4b58322`) | After (C at `5a4b4dac`) |
|---|---|---|
| Sentence 4, C's 10,000 cases | PASSED, 0 of 67,468 questions | PASSED, 0 of 67,468 questions |
| Sentence 9 | FAILED: **1 of 906, 1 of 255** (h326, n326, act 7) | **PASSED: 0 of 906, 0 of 255** |
| Acts compared in sentence 9 | 9,687 of 10,010 (2,706 of 2,787) | 9,691 of 10,010 (2,710 of 2,787) |
| The other sentences | 1–3, 5, 6, 8, 10, 11 PASSED; 7 FAILED on F's table alone | the same; sentence 8 PASSED, 0 of 463 |
| C's proof | 14 of 14, 42 red copies | 16 of 16, 46 red copies |

Each count, its command and the file that shows it (commands from the
conformance worktree's root unless named):

- Sentence 4 before: `proofs/compare/run build C
  /mnt/data/projects/Softland-path2-voices`, at `e4b58322`;
  `proofs/.lake/scratch/v/before-build-C.txt`.
- The whole run before: `proofs/compare/run conform 20261215`;
  `proofs/.lake/scratch/v/before-conform.txt`. It is the kept
  `proofs/compare/conform-run.txt` at `66888705` line for line, apart from
  the time it took. So it prints what `R4/night/sign-in.md` says, and the
  work went on.
- C's proof, red: `clojure -M:store -m softland.store.voices-proof` in
  C's worktree at `7b003225`; `proofs/.lake/scratch/v/proof-red.txt`:
  FAILED 15, FAILED 16, the other 14 PASSED.
- C's proof after: the same command at `5a4b4dac`;
  `proofs/.lake/scratch/v/proof-after.txt`: 16 of 16 PASSED, 46 red
  copies RED, 0 failures.
- Sentence 4 after: the builder's command again, at `5a4b4dac`;
  `proofs/.lake/scratch/v/after-build-C.txt`.
- The whole run after: `proofs/compare/run conform 20261215` with
  `builds.edn` at C's mend; `proofs/compare/conform-run.txt` at
  `aef61567` (a copy of `proofs/.lake/scratch/v/after-conform.txt`).

## The mend

`silence/stands-on-her-ownership?` (`src-store/softland/store/gate/silence.clj`):
an id the act names in `:stands` is the ownership of a seat of the current
owner state, and that seat's person sent the act. Both `challenge-checks`
and `here-checks` ask it for `:not-an-owner`, in place of
`seat-of-person`, which read her seat whatever the act named. This is the
machine's `herself` and `oneOwner` (Core at `af839ec6`, lines 1834 and
1844): `ownsNow`, an ownership among what the act stands on that its
sender holds (`stood`, line 956), law 59.

The machine asks only that the ownership is an item of hers; whether it is
live is asked before, in Live. C keeps no ownership as an item: one is live
while the current owner state seats it (C's own `:not-live`), so C reads
the seat in the current state. Under C's model the two say the same.

In the proof, her tool (`her-tool`) now names her ownership in the
current state beside the owner state and the voices: law 59 has the tool
fill in what the act stands on, and the gate read only that. Sentence 6's
four direct calls of the judge now go through the tool, as every other
sentence's acts do.

Commits on `path2/voices`:
- `7b003225`: red first, sentences 15 and 16.
- `5a4b4dac`: the mend.

Commit on `path2/conformance`:
- `aef61567`: `builds.edn` at `5a4b4dac` (`silence.clj` and
  `voices_proof.clj` at their new SHA-256; `:report` stays `e4b58322`,
  with a comment that this page is the mend's report) and the kept run.
  The run writes a copy only where one is missing, so I wrote the two
  copies under `proofs/compare/out/builds/C/` over with `git show
  5a4b4dac:<path>`; sentence 2 checks them byte for byte.

## The two sentences, red first

- **15.** An "I am here" is taken only when it stands on an ownership of
  her own that the current owner state seats, among the ids the act names
  (laws 21, 59): a seat of hers that the act does not name stands for
  nothing. In a lane of three owners (ana :oa, ben :ob, cy :oc): cy's
  "I am here" naming nothing (h326's case), only the owner state, :oa, or
  :s0 :oa :ob is refused `:not-an-owner`; dee, with no seat, naming :oc is
  refused; cy naming :oc after an owner act removed her is refused; cy
  naming :oc, or :s0 and :oc, is taken.
- **16.** The same for a challenge: ana's challenge of cy naming nothing,
  :s0, :ob or :s0 :ob :oc is refused; dee naming :oa is refused; cy,
  removed, naming :oc is refused; ana naming :oa (and :s0 :oa) is taken,
  also after cy's removal.
- Each has two red copies: the check taken out, and the check as C had it
  (her seat read from the owner state). Both RED.

## The challenge's history

Written by hand in the harness's case text
(`proofs/.lake/scratch/v/challenge-cases.txt`), run through the machine
and the step with `proofs/.lake/scratch/v/challenge.clj` (on the run's
classpath, through `proofs/.lake/scratch/n2/step`):

```
case vch1
item id=101 kind=ownership holder=p3 pay=none slot=- src=- hangs=0 replaces=- place=fixed stamp=0.0.0
item id=102 kind=ownership holder=p4 pay=none slot=- src=- hangs=0 replaces=- place=fixed stamp=0.0.0
item id=100 kind=ownerstate holder=sys pay=owners/2/8/0/101:3:1,102:4:1 slot=0.0 src=- hangs=0 replaces=- place=fixed stamp=0.0.0
item id=99 kind=lane holder=sys pay=none slot=- src=- hangs=0 replaces=- place=fixed stamp=0.0.0
reached fixed 0.1.1
policy ways=7,8 keys=1:11,2:12,3:13,4:14 maxlends=- signedin=1,2,3,4 cap=0 global=- lanesbyright=0 makers=- agents=-
act 1 id=P.p3.907 who=p3 way=7 at=0 key=- place=fixed stamp=0.0.2 stands=- ends=- cause=-
astart 1 id=670 kind=challenge holder=p3 pay=person/4 slot=- src=- hangs=0 replaces=-
q run run
end
```

p3 and p4 are the two owners (weight 1 each, T 2). p3 challenges p4 and
names nothing she stands on. `vch2` is the same naming the owner state
100; `vch3` names her ownership 101; `vhr1` is an "I am here" of p3 naming
101.

| | stands | Machine | Step, C at `e4b58322` | Step, C at `5a4b4dac` |
|---|---|---|---|---|
| vch1 | – | refused.backed | **taken** | refused.backed |
| vch2 | 100 | refused.backed | **taken** | refused.backed |
| vch3 | 101 | taken | taken | taken |
| vhr1 | 101 | taken | taken | taken |

Files: `challenge-before.txt` and `challenge-after.txt`. (A first writing
had the owner state before the ownerships and no lane item; there the
machine refused every case `backed`, vch3 and vhr1 too. Written in the
generator's order, with its lane item 99, the controls are taken. I did not
find which of the two it was.)

## Why sentence 4 did not show it

Two causes, both in the harness, neither in C. Not changed (the brief: a
line here, not a change to the generator).

1. **Sentence 4 never asks C to judge a mark.** Its questions of C are
   `lawful`, `wins`, `silence`, `page`, `timedout` and `tbacked`
   (`proofs/compare/src/softland/compare/conform/c.clj`, `answers`).
   The one act of each case is the target of an act that takes T (a close
   or an owner act, `one-case`), asked only `tbacked`. A challenge or an
   "I am here" is only ever an item of the line, read by `timedout`. So
   `here-checks` and `challenge-checks` are not run at level 1 at all.
2. **Sentence 9's generator draws every mark standing on her ownership.**
   `random-act` (`gen.clj`, `:here` and `:challenge`) gives the act
   `:stands [(:id o)]`, `o` an ownership of the sender that stands, and
   draws a challenge only with two owners. The flaws (`flaw`) add an id to
   `:stands` and never take one away. The only mark that stands on nothing
   is the fallback act when the drawn kind gives none (`gen.clj:428`): an
   "I am here" at a part, held by a party picked apart from the sender,
   with no key. `flaw` moves it to the fixed path one time in 160 (a flaw
   0.15, flaw 5 one in six, the fixed path one place in four), and the
   holder is its sender only when the two picks agree. h326's act 7 is that act (`h326-act7-out.txt`: key nil,
   payload `[:body [:none]]`, stands `[]`). Counted over the run's
   histories (`h326-act7.clj`): of 1,001 marks, 410 "I am here"s stand on
   no ownership of their sender, 0 challenges; of the 410, 1 is on the
   fixed path with its holder its sender (h326), and in the new kinds 1 of
   118 (n326). A challenge standing on nothing is never drawn.

## A third check of the same kind, not mended

The machine starts a **voice** by `herself` too (Core 1844: `ownsNow`, or
a voice lent to her). C's `voice-checks` `:not-an-owner` reads her seat in
the owner state the voice is given under (`counts-for`, `voices.clj:153`,
`seat-of-person`), not what the act stands on. A history shows it, against
C at `5a4b4dac` (`voice-cases.txt`, output `voice-out.txt`): p3's voice for
a close, under owner state 100, naming nothing (vvo1) or only 100 (vvo2):
machine `refused.backed`, step `taken`; naming 101 (vvo3): both taken. The
generator always draws a voice standing on her ownership (`gen.clj`,
`:voice`), so no run shows it.

I left it as it is. It is outside the brief's two checks, and it is not a
copy of the same line: C keeps a voice given under a replaced state, from
an owner of that state, as dead and taken (law 53, K189), where the
machine asks for an ownership of hers that stands now. Which of the two a
mend should follow needs reading law 53 against `herself`; that is for the
next brief on C.

## What was checked and what was assumed

**Checked:**
- The before-run against `R4/night/sign-in.md`, as above; the builder's
  command for C, PASSED 4, before and after.
- Sentences 15 and 16 FAILED on C as it was, and PASSED after the mend,
  each with two red copies RED.
- The challenge's history before and after, with its controls.
- h326's act 7 as generated, and the count of marks standing on nothing.
- That C reads her seat for standing nowhere else but the voice's
  `counts-for` (`grep seat-of-person`).
- The whole run after, all eleven sentences: against the before-run,
  only `builds.edn`'s lines and sentence 9's change (h326 and n326 gone,
  4 + 4 acts more compared, PASSED). No other history differs, and every
  red run is still RED.

**Assumed, not checked:**
- That C's model, where an ownership is live exactly while the current
  owner state seats it, never meets a live ownership of the machine's that
  the current owner state does not seat. C's owner act ends exactly the
  ownerships its state drops (`states-the-whole-change?`), and the
  machine's Live is asked before `herself`. No history drawn here has
  either side otherwise.
- That an agent never sends a mark that the machine takes. The machine's
  `ownsNow` asks for an ownership the sender holds, and an agent holds
  none; C's check asks for a seat whose person sent it. No case here tried
  it.

No source was edited while a run had a step to start: the before-runs ended
before the first edit, and the after-runs started after the last commit on
`path2/voices` and the change to `builds.edn`.
