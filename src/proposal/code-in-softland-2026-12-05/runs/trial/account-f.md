# Account of F

All three tasks show DONE from the trial's whole check. Task 1 ended
before the check could run. I printed its END on my own run of the four
proofs and a grep. Its whole check, run later, printed DONE.

## Task 1: the limit, 256 to 300
Read in this order: a grep for 256 over the tree (mostly noise: SHA-256,
RS256, id lengths, auth texts), then a grep for max-facts and max-act,
then `door/declaration.clj`, then the proofs that hold the numbers
(`pure_proof`, `door_proof`, `module_proof`, `read_path_pure_proof`),
then the READMEs.
- Choice: `max-act-bytes` is stated as max-facts x (max-value-bytes +
  8192). I scaled it to 22,118,400 so that a full act still passes,
  rather than keeping 18 MiB. Everything derived from it followed:
  19,748,400 for a full act, the proof's own act at the edge of the last
  step rebuilt with 337 facts, 900 rows, 19.7 MB and 39.3 MB in the
  store README, and `:run-start-places` from 256 to 300, since its
  docstring rests on "one act holds 256 facts".
- Also changed: the tests of 257 or 300 facts that were meant to be over
  the limit now use 301 or 310 facts. The module proof (Rama, not one of
  the four) was updated to match, but I did not run it.
- Awkward: the bench's `run-check.sh` would not parse at first (bash EOF
  at line 26), so neither the quick check nor the whole one ran during
  the task. I ran the four proofs myself.
- My own fault, which cost the most time: a Python replace had no assert
  on one string, so the literal 18874368 stayed in place. Five proofs
  failed on the first run, and a second run of about 10 minutes passed.
- Not sure of: whether 300 x 64 KiB acts fit Rama on a real cluster
  (module_proof not run). `read_measures.clj`'s 256 places is a choice
  of that measure, not the limit, and I left it. `src-store/README.md`
  entry 12 ("256 subjects") is about `:subjects`, which left the act,
  and I left it too.

## Task 2: `whoami`
Read: `src-command/softland/command/main.clj` (the `commands` list, `who!`,
`how`, `read-command`), then `command_pure_proof.clj`, which writes the
list out a second time on purpose.
- One entry added after `who`, with the same `who!` function. The proof's
  four listings were updated (as-typed, how-each-is-typed, the counts,
  the names that help gives).
- Awkward: the runtime on 8900 was down when I got to the live part. I
  paused as told, did task 3, then printed START again.
- Wanted: a README listing of the commands to update. There is none; the
  list in main.clj is the only one.

## Task 3: the rename to `following-stamp`
Read: a grep for next-stamp, then `gate/stamp.clj` and `line_statements.clj`.
- I renamed the function with sed over 5 files: the definition, the use
  in walk.clj, the proof, and two READMEs.
- Left as it was: the keyword `:next-stamp` in `line_statements.clj`. It
  is a field of the judge's form, which is written outside this tree and
  is not the function. The check noted it and did not count it.

## What I did not finish
Nothing is left of the three tasks. The module proof and the other proofs
that need a cluster were not run for task 1.
