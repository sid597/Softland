# Build B (path2/stands), run 3 stage 2: mended against the frozen core (d7a609cc)

Judge: `proofs/compare/run build B /mnt/data/projects/Softland-path2-stands` (harness at path2/conformance 7b9a60c0), seed 20261215, 10,000 cases, 138,218 questions.

## Result

- Before: FAILED, 521 differences (unnamed-source 211, uncited-ownership 88, foreign-cite 59, self-lend 59, empty-right 29, uncited-source 25, lend-not-hers 19, release-to-agent 17, other 14).
- After, the official command (its adapter now passes the act's `:stands`): **PASSED, 0 of 138,218.**
- On the way: with the first mend only, 88 were left (self-lend 59, empty-right 29), which I had wrongly read as law 24 backing B; the ledger (K222, K223; faults F073, F074, "B follows") had ruled that B follows the machine. Mended in the second commit.

## Causes mended (src-store/softland/store/gate/stands.clj)

- **Law 59 (unnamed-source 211, uncited-ownership 88, foreign-cite 59, uncited-source 25).** `may-start` and `may-end` take the act, `{:who :stands}`, in place of the sender. Her standing is read only from the ids named: each named id must be started, stand up its chain, not be a row, and, for an ownership, give or lend, be hers (`:names-what-is-not-started`, `:stands-on-a-row`, `:names-what-does-not-stand`, `:names-what-she-does-not-hold`). A start's source must be among what she names (`:source-not-named`). An end's grounds: giver only by naming the id she gave it from; lender above only by naming a lend above that she holds; one owner only by naming her standing ownership. The holder of the permission itself names nothing (machine's `.holder`).
- **lend-not-hers 19 (laws 24, 60).** `:own-agent?` now defaults to no: "Until it is kept for an agent, a lend to that agent is a lend to someone else's agent" (law 60). A stored reaction is never "one's own agent or run": a lend to one needs the right to give.
- **release-to-agent 17 (law 45).** A release goes only to a stored reaction (`:release-not-to-a-reaction`), read from the id `reaction.<n>` (missing shape: `act/party-kind` has no kind for one).
- **other 14.** Gone with the above (they were releases to reactions and ends without a named standing).

- **self-lend 59 (laws 24, 25).** A lend to herself hangs and is capped by what she holds, so it raises nothing: `:to-herself` now refuses only a give to herself.
- **empty-right 29 (law 24).** Passing needs the right to give, whatever is passed: `:no-right-to-give` now asks for a right to give even when the right passed is empty.

## Nothing is left and nothing waits on an open question. Not mended: F071 is answered by law 60 (default above; the caller passes the base's fact as `:own-agent?`); F072 (owner's permission seen by the same four) is not B's function.

## The proof (test-store/softland/store/stands_proof.clj)

`clojure -M:store -m softland.store.stands-proof`: All held after both mends. Changed: the driver passes the act as her tool fills it (every right she holds that stands, law 59); the proof's own reading defaults whose agent to no (law 60), takes a reaction as never hers (law 24), and lets a lender above end only through a lend that stands (law 59 with Live); copy 9 takes the act.

## Commits

On path2/stands: fd7c1249 (law 59, 60, 45 mends, proof, report), de0c2087 (report), and the self-lend and empty-right mend with this report.
