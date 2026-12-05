# Account of S

All three tasks printed DONE in the whole check. T1 took about 17 min (1796503619 to 1796504619), T2 about 10 min, T3 about 6 min.
Most of the wall time went to the whole check (read-path-pure-proof alone runs about 5 min) and to the 6–16 s of each x1s call.

## T1: the limit, 256 to 300
Read order: `scan '256'` on the whole tree (99 parts, mostly SHA-256 and other 256s). I saved it to a file and filtered it myself.
Then `part` on `max-facts` and `max-act-bytes`. Then `out` and the quick check on the untouched tree: its list of 51 lines was the best
map of what depended on the number. Then a second `scan` for derived numbers (18,874,368, 16,851,968, 288, 257, `range 2xx/3xx`,
`run-start-places`), then `part` on each of about 25 parts, which I edited as text in my scratch folder with a python script that asserts
each replacement matched exactly as many times as expected. Then `set-part` on each, then `out`, the quick check (clean), and the whole check (DONE).
What I changed beyond the literal limit, by judgment:
- `max-act-bytes` 18,874,368 to 22,118,400 (its docstring defines it as `max-facts` x (`max-value-bytes` + 8,192)). Every doc and
  proof that names it follows. It stays a literal; I did not change it into an expression.
- The proof's `step-act-at-the-bound` built an exact edge at the old bound (288 facts). I rebuilt it for the new one: 337 facts,
  335 full values plus 30,000 and 35,436 bytes. The retract case moves to facts 335/336 with 65,436 + more.
- `full-act` sums: 300 x (65,536 + 292) = 19,748,400.
- `:run-start-places` 256 to 300. Its docstring justifies it by "one act holds 256 facts at most". The read-path proof and README follow.
  The checker listed only the comment, not the number. This is a choice: keeping 256 would leave the comment false.
- The store README's estimate of the costliest act: 300 rows, about 19.7 MB, 600 digests over about 39.3 MB, 600 writes, 900 rows.
- door_proof's "300 facts held to be too many" became 400. `acts-setting-cases` (range 256) plus one setting fact became range 300.
  The checker did not flag that one, but the pure proof would have failed without it.
- The module proof (not one of the four pure proofs, never run here): facts-256/257 became facts-300/301, :many-255 and :over-255
  became 299, and the expected numbers changed. I could not run it, so these edits are unverified beyond reading.
Left as is: max-id-text (256 characters, another limit), 256 KiB bounds, and the store README's "Decisions of 6 October" line "an act
names 256 subjects at most". It is about `:subjects`, which left the act, and it is a decisions section.
Awkward: set-part on a markdown section turned its kind into `lines` with no name (the text and rows stayed right). `scan` has no
way to exclude a pattern, so most of the output was SHA-256 noise.

## T2: `whoami`
Read order: `scan` for who/`who!`, `part` of `commands` (the one list that drives help and the "command not known" message),
`part` of `who!`, then `scan 'replace-secret'` to find every other place the commands are listed: command_pure_proof's `as-typed`,
`how-each-is-typed`, and two sentences or strings in `argument-checks`. I added a `whoami` entry after `who` in `commands`
(`:does who!`) and added it to those three proof places. The READMEs list no commands one by one, so nothing changed there.
Quick check showed identical output for who/whoami and help naming whoami. The whole check printed DONE.
Not sure: command_pure_proof is not among the four proofs, and I did not run it, so my edits to it are unverified.

## T3: rename next-stamp to following-stamp
`scan 'next-stamp'` found 9 parts, I ran `part` on each, applied a plain sed to every one, then `set-part`.
`named following-stamp` confirmed the definition. I also renamed the keyword `:next-stamp` in line_statements' judge's form, since a
scan found no other reader of it. The checker says the keyword was not counted, so that rename was a choice, not a requirement.
The whole check printed DONE.

## What I wanted and did not have
- A scan that is narrowed by a negative pattern or by a path list, and that runs faster than a 4.5 MB read of the whole tree each time.
- A replace across parts in one call (a rename was 9 JVMs, the limit 27): a `set-part` that takes many parts at once.
- A way to run one proof other than the whole check (e.g. command_pure_proof, module_proof) on my lane.
