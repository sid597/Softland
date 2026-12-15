# Build B (path2/stands), run 3 stage 2: mended against the frozen core (d7a609cc)

Judge: `proofs/compare/run build B /mnt/data/projects/Softland-path2-stands` (harness at path2/conformance 7b9a60c0), seed 20261215, 10,000 cases, 138,218 questions.

## Result

- Before: FAILED, 521 differences (unnamed-source 211, uncited-ownership 88, foreign-cite 59, self-lend 59, empty-right 29, uncited-source 25, lend-not-hers 19, release-to-agent 17, other 14).
- After, the command as it stands: FAILED, 1,603. **The harness's adapter does not pass the act's stands**: `conform/b.clj` calls `(stands/may-start s (:who a) ...)` and `(stands/may-end s (:who a) ...)`, so B gets a bare party, which under law 59 names nothing, and every start or end that needs standing is refused. That file is the conformance branch's, not mine.
- After, with the adapter's two calls passing `{:who (:who a) :stands (:stands a)}` (a copy of `b.clj` with only that change, first on the classpath; scratch at `proofs/.lake/scratch/adapter/` in this worktree, git-ignored): FAILED, **88**, all of them self-lend 59 and empty-right 29, both left below. Zero of law 59's four causes, lend-not-hers, release-to-agent and other are left.
- The adapter change wanted, for the harness's owner: in `answers`, pass `{:who (:who a) :stands (:stands a)}` in place of `(:who a)` in both calls.

## Causes mended (src-store/softland/store/gate/stands.clj)

- **Law 59 (unnamed-source 211, uncited-ownership 88, foreign-cite 59, uncited-source 25).** `may-start` and `may-end` take the act, `{:who :stands}`, in place of the sender. Her standing is read only from the ids named: each named id must be started, stand up its chain, not be a row, and, for an ownership, give or lend, be hers (`:names-what-is-not-started`, `:stands-on-a-row`, `:names-what-does-not-stand`, `:names-what-she-does-not-hold`). A start's source must be among what she names (`:source-not-named`). An end's grounds: giver only by naming the id she gave it from; lender above only by naming a lend above that she holds; one owner only by naming her standing ownership. The holder of the permission itself names nothing (machine's `.holder`).
- **lend-not-hers 19 (laws 24, 60).** `:own-agent?` now defaults to no: "Until it is kept for an agent, a lend to that agent is a lend to someone else's agent" (law 60). A stored reaction is never "one's own agent or run": a lend to one needs the right to give.
- **release-to-agent 17 (law 45).** A release goes only to a stored reaction (`:release-not-to-a-reaction`), read from the id `reaction.<n>` (missing shape: `act/party-kind` has no kind for one).
- **other 14.** Gone with the above (they were releases to reactions and ends without a named standing).

## Left, where the law backs B, not the machine

- **self-lend, 59.** B refuses a lend to its own sender (`:to-herself`); the machine refuses a give to herself and takes a lend. Law 24: "Nobody raises her own standing", and no law forbids the lend (F073, "B follows"). Left; whether a self-lend is wanted is open, not mine.
- **empty-right, 29.** A give or lend of an empty right by one who may not give: B takes it, the machine refuses. Law 24: "Passing a right to another person needs the right to give it"; nothing is passed (F074, "B follows"). Left.

## Nothing waits on an open question. Not mended: F071 is answered by law 60 (default above; the caller passes the base's fact as `:own-agent?`); F072 (owner's permission seen by the same four) is not B's function.

## The proof (test-store/softland/store/stands_proof.clj)

`clojure -M:store -m softland.store.stands-proof`: All held, 16 passed, 12 copies red. Changed: the driver passes the act as her tool fills it (every right she holds that stands, law 59); the proof's own reading defaults whose agent to no (law 60), takes a reaction as never hers (law 24), and lets a lender above end only through a lend that stands (law 59 with Live); copy 9 takes the act.

## Commits

On path2/stands: fd7c1249 (stands.clj, stands_proof.clj, this report); this line in a second commit.
