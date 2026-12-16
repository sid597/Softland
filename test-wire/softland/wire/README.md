# Wire checks

[Parent: softland](../README.md) · [Wire source entry](../../../src-wire/README.md).

A check is explained once, by its sentence in its test file; a run prints that
sentence.

| File | What it checks | State that it changes |
|---|---|---|
| [proof.clj](proof.clj) | Nothing: it is what the proofs share, one way to say a check and to end the process with a status. | The counts of the run, in memory. |
| [pure_proof.clj](pure_proof.clj) | By cases: a credential, the words and their check, one frame (S-1's decimals among them, timed), the acts a caller builds, and what waits for a slow reader. | None. |

**What a pass shows.** Each rule of the forms holds for the cases written; and
for 500 random runs of a live read's messages, a reader for whom a part waited
and was merged ends with the same answer as one who took each message.

**What no check reaches.**

- The words as a ClojureScript program would read them. The files are Clojure,
  and the browser's client is not built.
- What a frame costs to read beyond the cases written: a token over the bound,
  and a decimal with more zeros than the door's ceiling, are turned away fast.
  The cost of the largest frame that is within the bounds is not held by a
  check; nor is a whole number or a ratio within the token's bound, which the
  reader makes in tens of milliseconds each (`run-5/callers-report.md`).
