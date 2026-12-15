# Build F, run 4 stage 5, after the freeze (frozen core af839ec6)

Judge: `proofs/compare/run build F /mnt/data/projects/Softland-path2-allowed-intents` (sentence 7), seed 20261215, harness `176c2c11` on `path2/conformance`, under `Table.v3`. The "now" stage's report (K218) is this file at `ca202874`.

- **Before:** FAILED 7. Table: 1 field, `[:narrowing :level 1 2]`. 2 of 60,000 questions differ, both on new kinds (agents): making-seat (case f1600: agent a9, the base's record `agents=9:2`, makes a lane seated for person 2, who holds a right to make lanes; `makers=` holds no lend of it to a9; the machine says `policy`, F said none).
- **After:** FAILED 7, on the table alone: `[:door-distances :entry :absent :present]`, `[:lanes-pace :entry :absent :present]` (K217, below). 0 of 60,000 differ; 0 on the 2,370 new-kind cases. `out/F/v5.txt` is the harness's, not counted.
- F's proof: `clojure -M:store -m softland.store.allowed-proof`: 13 of 13, each shown red where it has a copy.

## Causes mended
- **making-seat (laws 55, 59, 25; K289's reading):** `policy-objects` (`gate/allowed.clj`) let an agent make a lane for the person the base's record gives it, with nothing more. Law 55: the agent "stands in it on its lend in the base"; law 25: it only borrows. Now a seat that is not the sender is taken only when it is `:root` and the sender holds a lend of a right to make lanes with her at the root: a new input `:lent-the-right?` (fn [sender person]), default none, whatever the policy says of persons. This is `mayMake`'s `makers.contains (sender, s.person)`. Proof sentence 10 gains four lines.
- **narrowing level (K293, law 19):** `kinds.clj` `:narrowing` level 2 to 1, as `Table.v3` (after the read, B12a): no limit reaches it.

## Rows of F's list
- K218, K228, K258: done at `ca202874`; still 0 count differences.
- K273: already so: `limit-objects` counts every item the act starts, a release among them; the past count is the caller's `:count`. Docstring says so now.
- K176, K255, K310: already so: F takes `:count` and `:root` as given; it never reads a lend's root. Docstring and proof sentence 4 now say: "the person whose agent the sender is by the base's record, else the sender".
- K210: done: `:owner-gives :one-owner` on `:given` and `:lent`, a column apart from `:started-by :give`/`:lend` (`optional-words`, checked by `problems`; Core's `ownerGive := .one`). No verdict of F reads it (standing is B's). Proof sentence 1 checks it.
- K217: done: kinds `:lanes-pace` and `:door-distances` in the policy (like `:cap`). This makes the 2 table differences that are left (below).
- K211, K215: already so: `:vault` and `:maker` sit in `:a-persons-record`.
- K212, K213, K214, K227: left, as `Table.v3` (challenge level 0; sign-in way ended, end level 1; row until replaced; end levels): no field differs.
- K220: left: close is told a removal by silence by `given` (`:rests-on-silence?`, `:silent-shape?`), never from the act alone.
- K056: left: `intents.clj`'s default (`:intent` in `:holds`) is an input.
- K252, K261: already so: the rule's read takes `:may-see?` as given; which right the act names is the judge's input.
- K282: done: `stale-rule` reads the part on every write with `:replaces`, whatever `:stale` (it skipped `:never`) and whatever the cell holds. Proof sentence 9 gains the line.
- K293: done (above). K259: already so: F does not judge standing or T for a lend of a hand. K270: already so: `over-a-ceiling` reads only the act; there is no lifetime count.
- K289: F does not judge where a maker sits (that is Live/Backed's). The agent's making is now read through a lend of the right, never as the agent's own right (law 25).

## Differences left (for the ledger)
- `[:lanes-pace :entry :absent :present]`, `[:door-distances :entry :absent :present]`. K217 asks for them. Law 55: "The door paces the making of lanes (law 49), by a number in the base's policy." Law 58: "The distances are data." `Table.v3` has no kind for either. That is the core's line for the next edition; I did not write it (my brief lists no file in the main tree).
- For the harness: `f.clj` does not pass `:lent-the-right?`, so F reads no lend of the right to make lanes. The generator puts no agent in `makers=` (`f.clj:246`), so no case shows this. A case that held one would differ. The input is `(fn [s p] (some #{[s p]} (:makers pol)))`.

## Commits
On `path2/allowed-intents`: one commit holding `gate/kinds.clj`, `gate/allowed.clj`, `allowed_proof.clj` and this report. Its id is in the reply.
