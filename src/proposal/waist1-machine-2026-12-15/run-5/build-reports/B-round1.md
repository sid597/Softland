# Build B (`path2/stands`), run 5 stage 5, round 1 (core `Frozen: 28c5f962`, harness 65fbfa12)

**Sentence 3, seed 20261215** (`proofs/compare/run build B /mnt/data/projects/Softland-path2-stands`, from the conformance worktree). Before: PASSED, 0 of 138,053 questions under `.v5`, 0 under `.v3`; new kinds 0 of 2,381 cases (narrowing 1,121, draft 1,084, agents 1,386). After (run twice, the last after the final edit): the same, PASSED 3, 0 and 0, new kinds 0. B's proof (`clojure -M:store -m softland.store.stands-proof`): 19 PASSED (16 and three new case lists), 12 RED on the copies, "All held".

## Causes mended (`src-store/softland/store/gate/stands.clj`), each shown with `clojure -M:store -e` and now in B's proof
- **A cover of one exact act used up (laws 26, 29; the core's `usedBy`, D7; "Exact cover").** New `used-by` (seen, act `{:who :stands :digest :src|:srcs :ends}`, part): the right a write stands on, among the ids named, when it now covers one exact act and reaches this act, and each right above it in its chain whose cover now is that act; ids ended by name or already ended left out. The record (D) ends them with the act; a second act under it then gets `:names-what-does-not-stand`. Shown: `[2]` for the act, `[]` for another digest, `[4 3]` up a chain, `[]` for a part-wide cover. A voice used up (law 53) is not B's.
- **Everyone (law 24, D6; "Everyone").** Default `:covered-by?` is now the core's `Item.heldBy`: her own, or for a person what everyone (`:anyone`, `:anyone-signed-in`) holds; agents, runs, reactions not. `names-why` lets what everyone holds pass for any sender, as `liveWith`. Three start rules: `:everyone-holds-only-a-give` (nothing lent to it), `:only-an-owner-gives-to-everyone` (from her own ownership; the right to give does not reach it), `:lent-from-what-everyone-holds` (law 25). A person gives on from what everyone holds when it carries give, as the core's person arm.
- **Who may see a permission (law 28, K175, K267).** New `sees-item?` (party, or an act read only from its ids, the core's `seesItem`/`namesSee`): an owner; the holder (everyone's: anyone); the giver while what she gave from stands; a lender above while her own lend stands; a part's item by see of the part; a person's record, that person (`[:person p]`, an assumed shape); a hand not by the four.
- **`:replaces` needs see (laws 29, 39, 55; K295, K317).** `may-write` takes `:replaces`: refused `:replaces-unseen` unless a right the act names sees the part now; a draft's base ids (`:outside`) carry write and no see.

## The rows of B's list (rule 8)
| Row | What became of it |
|---|---|
| K222, K284, K223, K285 | already so (run 4): a lend to herself taken; an empty right to another needs give |
| K171, K245 | already so: `:own-agent?` only for a person sender |
| K175, K267 | done: `sees-item?` (above) |
| K172, K306, K276 | already so: a release from a person to a stored reaction, falling with its see; `:system` holds nothing |
| K174, K281, K307, K265 | already so: `narrowed`/`right-now`, exact cover and `may-write` (run 4 round 3) |
| K252, K283, K291, K328, K338 | already so: standing from the named ids only, one word for not hers and not there; the `.live`/`.backed` word is D's |
| K289 | already so: B starts no maker; a maker held by an agent is refused (`:not-a-permission`, shown) |
| K287 | already so: a hand lent as a piece meets the maximum (max 0 gives `:chain-too-long`, max 1 `:yes`, shown) |
| K294 | done in B's part: `:outside` is said to hold only ids whose lend in the base stands; `liveWith`'s side is D's and the caller's |
| K295, K317 | done: `:replaces` needs see; `:outside` carries none |
| K259 | already so (round 3, C2) |
| Exact cover, Everyone | done (above) |

## Differences left: none. The harness's (sent, not mended); the first shown with `clojure -M:store -e`
- **Everyone's name.** The harness writes the machine's everyone as `:everyone` (`text.clj` 37, 45); B's everyone is `act/everyone` (`:anyone`, `:anyone-signed-in`), so B reads `:everyone` as a borrower. Smallest case: ownership 101 of p1 on part 5, act p1 standing on [101] starts a give 600 to `all` from 101: the machine takes it, B with `:everyone` refuses (`:borrower-only-borrows`); with `:anyone`, `:yes`. `b.clj` needs `:everyone` mapped (and its docstring, "the machine has no holder that is everyone", is stale). `gen.clj` draws no everyone, so nothing compares it yet.
- **Use of a cover.** The cases give B the machine's `ended`, which already holds what `usedBy` ended, so `used-by` is not asked; a question "used" on an act with an exact cover would compare it.

## For a third round
Nothing of B's list. Whether the harness then shows a difference on everyone or on `used-by` is for round 2.

## Against the rules
I wrote the frozen `Core.lean` (`git show 28c5f962:… >`) into the session's scratchpad to read it, against rule 11 (no scratchpad). About 36 tool rounds.

## Commits
One commit on `path2/stands` after `fc587a88`: `stands.clj`, `stands_proof.clj`, this report.
