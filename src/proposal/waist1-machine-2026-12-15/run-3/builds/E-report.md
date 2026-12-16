# Run 3, stage 2: build E (`path2/read-cover-fence`) mended against the frozen core (d7a609cc)

## The sentence (6), seed 20261215

- Before: FAILED, 652 of 51,629 questions, in 2 causes: row-order 563, agent-receipt 89.
- After: FAILED, the same 652. One cause is mended in E's code but the harness does not yet give E the input it reads (below); the other is left as a question.
- E's own proof (`clojure -M:store -m softland.store.cover-fence-proof`): 12 of 12 PASSED, 12 of 12 shown RED.

## Mended

**agent-receipt (89), law 40 at the fourth pass (Q12, letter B).** Law 40 now reads: "A refused act is read by its sender, the lane's owners and, for an agent's act, the person whose agent it is (law 60), and by nobody else." Run 2's E followed the third pass ("its sender and the lane's owners"). The law now backs the machine's direction (`seenBy` gives the receipt to `j.root`, which `actRoot` sets to the person whose agent it is from the policy's `agents`, law 60).
- `cover/read-refused` takes a third input, `:agent-of`: a function of a party giving the person whose agent it is (nil for a person). It is a fact of the base kept by another build (law 60), as `:may-see?` and `:owner?` are other builds'. Without it in `opts`, no agent's person is known and the receipt goes to the sender and the owners only (run 2's behaviour), so a caller that gives none does not break.
- Proof check 8 now draws agents as senders and readers, with a random `whose` map, and checks both: with `:agent-of` the person whose agent it is reads the receipt and nobody else beyond sender and owners; without it, sender and owners only. Its red copy (the part's readers read it too) still goes RED.

**Why the count did not move.** The harness's adapter (`proofs/compare/src/softland/compare/conform/e.clj` on `path2/conformance`, `answers`, the "seen" branch) passes E only `:may-see?` and `:owner?`. To hold E to the machine it needs `:agent-of` from the case: the record's `:root` of each judged act (what the generator draws for an agent's act, and what the machine reads when the policy names no `agents`), e.g. in `opts` `:agent-of (fn [who] (some #(when (= who (:who (act-of c (:act %)))) (:root %)) (:record c)))`, or per act by passing the judged's `:root` into the call. That file is the harness's, not mine to write. With it, I expect the 89 to go to 0; not run.

A side note for the harness: where the policy has no `agents`, the machine's `actRoot` falls back to the root of the agent's lend (`rootHolder` of the item it stood on). Law 40 and law 60 say "the person whose agent it is", not the root of the lend; the generator's cases have no `agents=`, so the machine reads the fallback there. Whether the fallback stays is the core's, not E's.

## Left

**row-order (563), left as a question; no answer has reached it.** The machine's `liveRows` gives the rows of a cell since its last replacing write as "the rows after it, then the replacing write" (`305,304`); E gives them in the line's order (`304,305`). As sets they are equal in every case. Law 39: "Without `:replaces`, both writes are kept and the conflict is raised, to the part's readers only; which one shows as newest is worked out at read, as a default that can change." The law does not say the machine's order. I hold E's order: E's default for newest (`:newest peek`) reads the line's order, so the latest write shows as newest; in the machine's order the same default would show the replacing write, though written earlier, as newest. The core itself reads `liveRows`'s order nowhere (it compares it only to a one-element list). G-report put it "For Sid, as a small matter"; faults.md has no row or answer for it. If the machine's order is wanted, E's `live-rows` and its `:newest` default change together.

## Not touched

F082 (the word "layer", waits on Q8), F112, F113 (the gate's parts of laws 37, 39, 40 that no build wrote) and F092 (the receipt of a taken act, which E has no function for) are not this harness's differences and are not mended here.

## Commits

On `path2/read-cover-fence`, in this worktree: one commit, `cover.clj`, `cover_fence_proof.clj` and this report (hash in the reply).
