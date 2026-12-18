# Wire checks

[Parent: softland](../README.md) · [Wire source entry](../../../src-wire/README.md).

A check is explained once, by its sentence in its test file; a run prints that
sentence.

| File | What it checks | State that it changes |
|---|---|---|
| [proof.clj](proof.clj) | Nothing: it is what the proofs share, one way to say a check and to end the process with a status. | The counts of the run, in memory. |
| [pure_proof.clj](pure_proof.clj) | By cases: a credential, the words and their check, one frame (its longest token, its numbers, the frames made to be slow, timed, one after a `#` among them, and a series of acts with more than 65,536 tokens, which reads), that the scan finds the tokens the reader reads, over texts made at random, that a frame is what the writer makes (every form beginning with `#` that it writes of values of the door's at random, and no other: each character after a `#`, every tag but `uuid`, metadata, RC1b's `#:` frames timed), the acts a caller builds, held against the store's own check, and what waits for a slow reader. | None. |

**What a pass shows.** Each rule of the forms holds for the cases written; and
for 500 random runs of a live read's messages, a reader for whom a part waited
and was merged ends with the same answer as one who took each message.

**What no check reaches.**

- The words as a ClojureScript program would read them. The files are Clojure,
  and the browser's client is not built.
- What a frame costs to read beyond the cases written. No bound is set on how
  many tokens a frame holds, so a frame of small tokens costs what its bytes
  cost: about two seconds for 25 MB of one-digit numbers, measured once, by
  no check (`run-5/callers-report.md`). A set or a map whose members all have
  one hash costs the square of their count: 10 ms in a visitor's frame, and
  1.8 s in 1 MB, measured once.
