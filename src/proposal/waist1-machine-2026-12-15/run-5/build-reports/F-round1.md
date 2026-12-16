# Build F, run 5 stage 5, round 1 (frozen core `28c5f962`, edition 4)

Judge: `proofs/compare/run build F /mnt/data/projects/Softland-path2-allowed-intents` from the conformance worktree (seed 20261215). Outputs kept in this worktree, `proofs/.lake/scratch/r5F1/` (`before.txt`, `after2.txt`, `proof.txt`).
- **Before** (harness `65fbfa12`): FAILED 7. `.v5`: 3,086 of 60,000 differ (silent-voice-level 2,627, other 391, count 68), 703 on the 2,391 new-kind cases. Table: 6 fields. `.v3`: the same 3,086 and 6 fields.
- **After:** PASSED 7. `.v5`: 0 of 60,000, 0 of the 2,391 new-kind cases, table 0 fields. `.v3`: 0, table 0 fields. The run read the conformance worktree as it stood, with the harness session's uncommitted `f.clj` (line 41 maps `:lanespace`/`:doordistances` to F's `:lanes-pace`/`:door-distances`). That is why the 4 name fields are gone. I changed no name.
- F's proof: `clojure -M:store -m softland.store.allowed-proof`: 13 of 13, each shown red where it has a copy.

## Causes mended
- **A voice at level 0 (D4, law 20: "A closed lane takes any voice: a voice by itself changes nothing, and the act it is for is what is judged when it lands"). 2,627 + 391.** `kinds.clj`: `:voice` level 0, and the word `:of-the-act-it-names` is gone, as `Lvl.named` is. `allowed/level` reads only the table. `close-word` and `:close-takes` lose the two voice words, since close never reaches level 0. The 391 "other" were the same cause: F refused a voice in a closed lane with `close` unless it named a removal or an act that only takes away.
- **A narrowing at level 0 (D4, law 20: a closed lane takes "the ending or the narrowing of a permission").** `kinds.clj` `:narrowing` level 1 to 0 (table field).
- **The act's own counted starts (K340, law 19). 68.** `limit-objects` counted every start, a hold among them. It now counts only the starts of a `:counted` kind (row, given, lent, release), as `refuser`'s `Kind.counted` filter does. Smallest case `f172`: cap 1, count 0, a row and its hold; the machine says none, F said limit.
- **What stands now (K334, law 51: "The code holds no lifetime total for a lane"; D11 `countHeld`).** `count-for` takes a new `stands?` (4-arity). A row counts while it is a live row of its cell (`live-rows`, keyed by place and slot). Any other counted item counts while `stands?` says so: Live knows the chain, so it is given. The 3-arity keeps every item standing. No difference showed in sentence 7: the harness passes the machine's own `count`.
- **`:based-on` per act (K348).** It is once per act, a map from an id to a number. The ceiling counts its entries (`bounded-count`), no longer the starts that carry one. This affects no case: the generator draws no `based-on`.
- Proof: sentences 2, 4, 5, 6 and 12 restated with these changes. Sentence 3 gains a narrowing. Sentence 5 is now "what the party holds now". Sentence 13's `hHeld`/`eHeld`/`g4` history is `[T T T T]`, as edition 4's `Pairs.lean:529`.

## Rows of F's list
- K218, K228, K258: done (run 4). They are now read with K340/K334: the count is of counted items that stand.
- K334, K340: **mended** (above). K348: **followed** (above).
- F1, deploy stamp: already so. F takes `:signed-in?` as an input (`policy-objects`). Signing in the first owner by the deploy stamp is the caller's job, and the harness passes it.
- K273: already so. A release is `:counted`. K176, K255, K310: already so (`count-root`).
- K210: already so (`:owner-gives :one-owner`). K211, K215: already so (`:a-persons-record`).
- K217: already so. F keeps `:lanes-pace`/`:door-distances`. Mapping them to the machine's names is the harness's job, and its uncommitted `f.clj` does it.
- K212, K213, K214, K227, K220: left as the machine has them. No field differs.
- K056, K252, K261, K259, K270, K289: left (already so).
- K282, K293: already so. K321: the narrowing is now at level 0, not level 1: edition 4's D4 supersedes the row's "level 1". It is still under no limit. A closed lane takes it.

## Differences left: none in sentence 7.

## The harness's
- `join.clj:386` (sentence 8's step) calls `allowed/count-for taken root place` (3-arity). Its entries carry no `:id`/`:slot`/`:replaces` and no `stands?`, so the step still counts a lifetime total. Smallest case: `Pairs.lean` `hHeld ++ [eHeld]`, then `g4`. The machine says T; the step, counting 301 after its end, would say limit. Fix: give each entry the start's `:id`, `:slot` and `:replaces`, and pass `stands?` from the line's ended ids (and chain).
- Sentence 7 depends on the uncommitted `f.clj` name map. Until it is committed, `65fbfa12` shows 4 name fields.

## For a third round
- Nothing in sentence 7. `allowed/only-takes-away?` no longer has a caller and could go.

## Commits
One commit on `path2/allowed-intents`: `gate/kinds.clj`, `gate/allowed.clj`, `allowed_proof.clj` and this report. The id is in the reply.
