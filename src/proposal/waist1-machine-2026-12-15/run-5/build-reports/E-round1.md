# Run 5, stage 5, build E, round 1 (`path2/read-cover-fence`, frozen core `28c5f962`)

Harness `path2/conformance` 65fbfa12, `proofs/compare/run build E <this worktree>`, seed 20261215.

## The sentence (6)
- Before: PASSED, 0 of 51,364 questions under `Table.v5`; 0 under `.v3`; new kinds 0 of 2,626 cases (draft 1,496, narrowing 960, agents 1,539). Shown by the run's output, before any edit.
- After: the same, PASSED 6, 0 under `.v5`, 0 under `.v3`, 0 on new kinds. E's own proof: 13 of 13 PASSED, 13 of 13 shown RED (`clojure -M:store -m softland.store.cover-fence-proof`).

## The causes the generated cases do not reach
E's cases draw senders that are persons and agents only, and no holder `all`. A scratch script (`proofs/.lake/scratch/E-round1/d12-d6.clj`, run from the conformance root with this worktree's `src-store` first; it writes nothing) adds to each of E's 3,000 first cases an owner's give to everyone (see on part 5), a give to a person who owns nothing (write on part 5), a lend from it to `reaction.7`, and a refused row of `reaction.7` whose record's root is that person (as `actRoot` gives a stored reaction), and asks her `seen`. Then `.v5`:
- **D12** (a receipt no longer follows the count, `Line.seenBy`, `Core.lean:2797`): E against the machine, 0 differences of 3,000 cases. A mutant of E that gives the receipt to the root of the lend (edition 3's reading) differs on 3,000 of 3,000 (e.g. `seen 2`: machine `receipts=-`, mutant `P.r7.801~refused.rule`), so the cases reach the cause. E was already so: its `:agent-of` names a person for an agent only. Now pinned: `read-refused`'s doc says a root on the receipt is never read (K336), and proof sentence 13 (a reaction's or a run's refusal is not read by the root of its lend; its RED copy is edition 3's reading).
- **D6** (what everyone holds): rows of part 5 shown by the give to everyone match (e.g. `rows=304` for person 2) because E takes `:may-see?` as given (B's input; here the machine's `maySee`). E holds no holder, so nothing in E follows D6. Whether an agent reads what everyone holds is the core's open line (`R5/next-edition.md:25`); the harness asks `seen` of persons only, so it is not compared.
- **D15's reached world**: E is pure; what it reads of a world is the base's record, `owner?` and `may-see?`. The harness sets each root as `actRoot` does (`e/with-roots`). Assumed, not checked: the items my script adds are reachable states (they were not run through `World.step`).

## The rows of my list (rule 8)
- K226, K254 (leave): left; 0 row-order differences (the harness compares rows as a set).
- K203, K204 (take, done): already so since run 4, `:at-a-layer-she-may-not-see :stop` and `:stopped-at` (proof 4, 12).
- K205 (take): already so, `told-to-writer` tells law 36's three things and no count (proof 7).
- K202 (take): already so, `:reads-the-part?` defaults to `(constantly true)`, which tells the least.
- K206 (leave): already so, an agent's refusal is read by its person through `:agent-of` (proof 8).
- K255, K310 (leave): already so, with no record, sender and owners only (proof 8, third clause).
- K253 (leave): already so; `:agent-of` is the base's record, and under `.v5` the harness makes the agent's id from the person it names (T3).
- K277, K209 (leave, done): stand as run 4 left them (`told-to-writer`'s `:base`, `raise-refused`).
- K265 (follow): already so; E's `:may-see?` is see of the part, which the machine's `maySee` reads through `seesPart` (C9, `Core.lean:982`).
- K207, K208 (leave): left.
- K329 (follow, likely a mend): **not done**. The frozen core has no read of one exact act: `R5/next-edition.md:10` still holds K329 and `Line.seenBy` serves rows by `maySee` only. There is nothing to follow, and E adds no read the machine does not have.
- K336 (follow): done, as D12 above (already so in behaviour; pinned by doc and sentence 13).

## Differences left
None. Nothing where the law backs E against the machine.

## The harness's
No difference. One gap: E's generator draws no stored reaction or run as a sender and no `all` holder, so D12 and D6 are not compared in sentence 6. The smallest case: owner person 1; give from her ownership to person 2 (write on part 5); a lend from it to `reaction.7`; a refused row of `reaction.7`; `seen 2` gives `receipts=-` on the machine.

## For a third round
- K329: E gains a read of one exact act when the core gains one (law 29: "one value, a part or one exact act, and see is a right of it").
- Whether an agent sees what everyone holds (`next-edition.md:25`): E follows `:may-see?` either way.

## Against the rules
The frozen `Core.lean` was extracted with `git show … >` into the session's scratchpad to read it (rule 11: nothing under a session's scratchpad). A Python heredoc only counted two strings (no write).

## Commits
One commit on `path2/read-cover-fence`: `cover.clj` (doc of `read-refused`), `cover_fence_proof.clj` (sentence 13), this report.
