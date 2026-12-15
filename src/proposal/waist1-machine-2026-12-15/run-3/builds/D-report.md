# Run 3, stage 2: build D mended against the frozen core (d7a609cc)

Branch `path2/line-editions`. Judge: `proofs/compare/run build D /mnt/data/projects/Softland-path2-line-editions` (seed 20261215).

**Before:** FAILED 5, 337 of 60,000 (order 262, other 51, cause-chain 24). **After:** PASSED 5, 0 of 60,000. D's own proof (`clojure -M:store -m softland.store.editions-proof`): 16 of 16, 28 of 28 copies red, covering 14 of 14.

## Causes mended

- **order (262):** `verdict` now asks in `judge`'s order (MACHINE.md §5): Live; then the two parts of standing the frame reads, where the act sits (a misplaced act in the code's name, as `Backed` does when `placed` fails) and its cause (`Backed`'s `caused`); then the edition's function (the rest of standing and the refusers); then the code's own checks (does nothing, one item into a slot, naming) of an act the edition takes, as the floor no edition passes. Before, D asked "does nothing" and the cause before Live and its slots before the edition.
- **cause-chain (24), law 44:** the row of the record keeps the act's `:chain` where it has a cause (`judged/row`, `judged/chain-of`; no `:chain` reads 0, an act with no cause). `cause-true-to-the-line?` now holds the chain to the held cause's plus one. The check of a reaction's cause against the record moved to `arrive`, before any verdict function, as `Line.answer` reads it.
- **other (51), law 59:** `live/stood-on-live?` refuses an act that stands on a row ("an act stands on … never on a row").
- **law 45, fourth pass** (no difference on this seed, the core's `caused`): a cause in another lane is refused, release or not; `cause-in-its-place?` no longer asks `:released?` for a cause with no place.
- **13 found on the second run (law 57, the core's `placed`):** a lend sits where what it is lent from sits; `placed?` admits a start that hangs on a source in the act's place.
- Proof mended to the same laws: sentence 10 (standing on a row is refused in Live's name), sentence 14 (cross-lane cause with a release refused; a chain not one longer refused; the maximum shown with a chain of 1; "no maximum, no length refused" asked of `cause-chain-short-enough?` itself, since a long chain now needs a long held chain).

- **Level 2, making (22 of sentence 8), law 55:** D's `naming-kept?` refused a lane's first owner state for naming nothing. It now admits, in the act that makes the lane (it starts a `:lane`), an owner state into an empty slot that names none (the core's `birth`). Traced on `pairs/make-and-write` with this worktree first on the classpath: D's frame takes the act (Live, place, cause, naming all pass). The 22 still show in level 2: the `refused.code` now comes from the edition's function the join builds (B's, C's and F's run 2 copies of standing and the refusers), not from D's frame. Not traced further in this budget.

## Left, and why

- **F080 (laws 4, 6):** an edition the gate does not hold is still refused (`:no-edition`), not a stop of the line. The harness gives every edition 0 to 31, so the judge does not see it; the step has no "stopped" answer yet. A build's mend, not done in this budget.
- **F081 / F016 (law 44):** `:max-causes` defaults to nil (no length refused); the Lean's default is 0. The number is not said: waits on a question.
- **F091:** a part's judging point keeps no time (D's reading of law 7); the harness does not compare it (12,441 points). Harness scope.
- **Not compared:** the harness builds D's line itself, and its rows carry no `:chain`, so a held cause that itself had a cause reads chain 0 there. No difference on this seed; a held caused act in a generated record would show one, which is the harness's form, not D's.
- **Edge not seen:** a person's act carrying a cause untrue to the record is `:cause`, which the harness's `verdict-text` names "code" while the machine says "backed"; no case on this seed.

## Commits

- `c66a7443` the mend (judged.clj, editions.clj, live.clj, editions_proof.clj).
- `53193f4d` this report; the making mend and this paragraph in the next commit.
