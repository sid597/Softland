# Build C, run 3 stage 2: mended against the frozen core (d7a609cc)

Judge: `/mnt/data/projects/Softland-path2-conformance/proofs/compare/run build C /mnt/data/projects/Softland-path2-voices`, seed 20261215, 67,425 questions.

| | official command | same, with the adapter passing `:stands` |
|---|---|---|
| before | FAILED, 1,805 (cited-voice-not-for-it 1,205; other 273; uncited-voices 179; owner-act-off-state 148) | - |
| after | FAILED, 644 (all "machine true, C false": 505 other, 139 uncited-voices) | PASSED, 0 of 67,425 |

The 644 left are not the build's: the harness's adapter for C (`proofs/compare/src/softland/compare/conform/c.clj`, `c-act`, line 98, conformance branch) does not hand C the ids an act names (`:stands`), so under law 59 C finds no voice it may count and refuses. One change there makes the sentence green: add `:stands (set (:stands a))` to the act map in `c-act`. I may not write on that branch; the patched copy I ran with is `proofs/.lake/scratch/cmp/softland/compare/conform/c.clj` in this worktree (git-ignored), put first on the same classpath as the command's.

## Causes mended

- **cited-voice-not-for-it, uncited-voices, owner-act-off-state (law 59).** An act now carries `:stands`, the ids it stands on. `voices.clj`: `cited`, `cited-voices`, `speaks-for` (one voice's ownership for a content, or nil), `stands?` (every voice it names counts for its content, else refused: a dead voice, or one for another act, is "a right she does not hold"). `backed?` and `owner-act-backed?` count only the voices the act names; a live voice it does not name is not read. An owner act must also name the current owner state in `:stands` (law 59, "the owner state it was written against"), beside `:replaces` (law 17). `backers` keeps a 3-arity over every voice held, for a tool.
- **other: timedout 271 + tbacked 2 (law 21, fourth pass).** Her own challenge of another, taken after a challenge against her, stops her clock: law 21 now makes "any taken act of hers on the fixed path" the default. `defaults :answers` is now `:any-taken-act-on-the-fixed-path` (was `:here-or-voice`); docstring of `silence/answers?` says so. The two tbacked "other" were removals by silence that turned on the same clock.

## The proof (`test-store/softland/store/voices_proof.clj`)

`clojure -M:store -m softland.store.voices-proof`: 14 of 14 sentences PASSED, 37 red copies RED, 0 failures. Changes: a `her-tool` that fills `:stands` (current state and the voices that count for the act) where an act names none, as law 59 has the tool do; `verdicts`/`end-of` run through it; `backers-copy` takes the voices; sentence 7 names `:here-or-voice` where it meant the old default.

## Left

- The 644 of the official command: the adapter, above. Not a question; the harness's to mend.
- Open, not mended: the stored form of the owner state's `stops` (C reads the setting as one input, not per owner state); `:margin` stays 0 (law 21's distances of law 58 are not numbers yet). F077 (a take-back after the act lands) and F078 (two challenges in one act) unchanged: no difference in this sentence.

## Commits

On `path2/voices`, one commit: voices.clj, silence.clj, voices_proof.clj, this report.
