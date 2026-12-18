# Run 4, stage 5, build E (`path2/read-cover-fence`), after the freeze (af839ec6)

Harness `path2/conformance` 176c2c11, `proofs/compare/run build E <this worktree>`, seed 20261215, compared under `Table.v3`.

## The sentence (6)

- Before: FAILED, 158 of 51,364 questions (agent-receipt 154, other 4); on new kinds 95 of them (2,623 new-kind cases).
- After: FAILED, the same 158 (95 on new kinds). E's proof: 12 of 12 PASSED, 12 of 12 shown RED (`clojure -M:store -m softland.store.cover-fence-proof`).
- **All 158 are the harness's side, not E's and not the core's.** The generator of E's cases writes each judged act's `:root` itself: `e.clj:122` `:root (if (t/person? (:who a)) (:who a) (t/person (g/pick r persons)))`, a random person for an agent's act; `gen.clj:519` adds the base's `agents=` record after it. The machine's `Line.seenBy` (`Core.lean:2519`) reads `j.root` from the case's record as given; it does not run `actRoot`. So the frozen core's C12 (`actRoot`, `Core.lean:963`: an agent's act counts to the first record's person, else to the agent itself) never reaches these cases. They are records the frozen core cannot reach. Smallest case: `agents=10:2,10:4`, act of `a10` refused, the case's record says root `p1`; `actRoot` gives person 2, so the machine on a reached line would show `p1` nothing, as E does.
- Shown by a run, not assumed: a scratch script (`/tmp/claude-1000/s/973381680781/scratchpad/e-root-check.clj`) runs E's sentence through `main/one-build` with each record's `:root` set as `actRoot` sets it (a person: herself; an agent: the first claim's person in the first policy's `agents=`, else the agent). Result, before and after this mend: "0 answered otherwise than the machine … PASSED 6" (10,000 cases, 2,626 new-kind). The 4 "other" are the same cause the other way (E gives the receipt to the record's person, the case's random root is someone else).
- Mend, for the harness (not mine to write): `e.clj` should set `:root` after `with-agents` as `actRoot` does, or ask the machine to compute it. The cause text of `:agent-receipt` ("the person at the root of the agent's lend") is edition 2's and is stale.

## The rows of my list (rule 8)

- K226, K254 (leave): left; E keeps the line's order, the harness compares rows as a set (0 row-order differences).
- K203 (take, as K092): done. `:at-a-layer-she-may-not-see` defaults to `:stop` (was `:go-past`); both values still checked (proof 4, 12).
- K204 (take): done with K203: under `:stop` the read returns `:stopped-at`, so by default she is told where it stopped.
- K205 (take): already so: `told-to-writer` gives limits, act-only rules and her point, no count (proof 7).
- K202 (take): already so: `:reads-the-part?` defaults to `(constantly true)`, which tells the least.
- K206, K255, K310 (follow): already so since run 3: `read-refused` gives an agent's receipt to the person `:agent-of` names, and with no record to the sender and the owners only. The root-check run above shows E equal to the machine's `actRoot` on every case.
- K253 (follow): already so: `:agent-of` is the base's record, an input; under `.v5` that record can only name the person the agent's id is made from (law 60). E does not read a person off the id itself, as the frozen core's `actRoot` does not either.
- K277 (follow): done for E's part. A read for an agent: `read-part`, `read-refused` take any party as reader (already so). No hidden count on a receipt: already so (`receipt-keys` drop `:position`). The base's cap and global rules: `told-to-writer` now tells `:base {:cap :global-rules}` when the controls carry it, seeing or not, as `Line.hersToLearnAt` (`Core.lean:2553`) does (proof 7 extended).
- K209 (mend): done for E's part: new `raise-refused`, given exactly to whoever may read the receipt, carrying the receipt as she reads it (no hidden count), addressed to the lane's owners (proof 8 extended). How owners answer a raise is not built; the machine has no raise to compare with. The stale refusal is F's.
- K265 (follow): already so: E takes `:may-see?` as see of the part now; the harness gives it the machine's `maySee` (`seesPart`, C9).
- K207 (leave): left; nothing to build.
- K208 (leave): left; the names lose "layer" at the join (brief H).

## Differences left

158, none where the law backs E against the machine: the machine and E agree on every reached record (the run above). Law 40: "A refused act is read by its sender, the lane's owners and, for an agent's act, the person whose agent it is (law 60), and by nobody else." The case's random root breaks "by nobody else"; the harness takes it.

## Commits

One commit on `path2/read-cover-fence`: `cover.clj`, `cover_fence_proof.clj`, this report.
