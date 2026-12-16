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

## Round 2 (R4/harness.md, "Round 3": F's 18 of the step, and readNeon13Red)
- **Sentence 7, after:** FAILED 7 on the table alone (K217's two kinds, as before); 0 of 60,000 differ, 0 on the 2,366 new-kind cases (harness at 886006f4). Proof: 13 of 13, each shown red where it has a copy. The step was not run: it runs only from the copies in `builds.edn`.
- **count (15), F's part, mended:** `count-for` counted every entry of a level-2-or-3 act. `countFor` (Core.lean) counts items whose kind is `Kind.counted` (row, given, lent, release), whatever the act's level. Law 19: "A lane limit applies only to ordinary writes into parts and to the giving of permissions". Now: column `:counted true` on those four kinds (`kinds.clj`, an optional word), and `count-for` counts entries whose `:kind` the table counts. An entry with no `:kind` is still counted by level 2 or 3, so the step is no worse until the harness passes `:kind`. Proof sentence 4 now has holds and limits in the past that are not counted, and a release that is; `line-run` gives one entry for each item started.
- **count, the harness's part, not mended (not mine):** (1) `join.clj` `root-of` (191) gives an agent the root person of the lend it stands on. Law 43: "For an agent she is the person whose agent it is (law 60), not the person at the root of a lend it uses". The machine's `actRoot` reads `agents=`. Worked by hand on the smallest history, g-f027Red (`agents=9:4`, limit 2, a9 rows 501 and 502 on p1's lend 320). The machine counts to p4: 1 + 1 = 2, so taken. The step counts to p1: lend 320 + 501 + 1 = 3, so `limit`. F's mend does not change this case. (2) `run-history` adds one entry for each start of a taken act, with no `:kind`, so holds and controls of level 2 or 3 acts are counted. Fix: give each entry the start's `:kind`. The other 14 were not worked one by one. The run's text "(not releases)" is wrong of the frozen core: `Kind.counted` holds `.release`.
- **Table entries (3: key-in-unmade-lane ×2, k289Twin), D's or the harness's, not F's:** F's table has `:key` and `:maker`, both `:sits :a-persons-record`, the machine's `.person`. The harness gives D the place `[:record n]`, and D's `sits-at?` (`editions.clj:168`) compares the word to the place with `=`, so it never admits a record. The machine's `placed` admits `.person` in the holder's record (C6). No word in F's table can match `[:record n]` for every n. Fix: D's `sits-at?` should admit `:a-persons-record` at `[:record holder]`, as `:part` admits any part.
- **readNeon13Red (D or F): settled, D's.** F's `:narrowing` sits `:part`, and so does the machine's entry (`Table.v3`: `sits := .part`). The rule that refuses a narrowing in part 6 of a right on part 5 is a conjunct of `placed` (Core.lean, "after the read, B13": "a narrowing sits where the permission it narrows sits", law 57), not a word of the table. D's `placed?` is where law 57 is judged, so the mend belongs to D.
- Against COMMON rule 11: the `:counted` lines of `kinds.clj` went in through a Python heredoc, not the Edit tool.
- Commit: one commit holding `kinds.clj`, `allowed.clj`, `allowed_proof.clj` and this report; the id is in the reply.

## Round 3 (R4/harness.md "Round 6": K270, `pairs/reaction-counts-limit-2` act 4)
- **The difference, read in Lean** (`lake env lean --stdin` in the conformance worktree, `Table.v3`, nothing written): the machine says `limit`, the step `taken`. `actRoot fired` is p1 (the reaction r7 stands on lend 330, whose root is ownership 101, p1); `countFor` = 2 (lend 330 and row 500, both rooted at p1); 2 < 2 + 1, so `limit`. The step counts to r7 itself: 0.
- **Cause:** the party counted to. Law 43: "For an agent she is the person whose agent it is (law 60), not the person at the root of a lend it uses; for a run or a stored reaction, the person at the root of its lend." The law backs the machine. F's `limit-objects` said "else the sender itself as a party, never the root of a lend", which is wrong for a run or a reaction; the harness's `root-of` (`join.clj:288`, "F's round 2") copied it and so lacks `actRoot`'s third branch. F's `count-for` is not at fault: it counts to the root it is given.
- **Mended in F:** `count-root` (`allowed.clj`), `actRoot` (C12): a person herself; an agent, her person by the base's record, else the agent; a run or a stored reaction, `:lend-root` (the holder at the root of the first right it stands on and holds), else itself. `limit-objects`'s text says the same. Proof sentence 4 has a reaction on ann's lend counted to ann (2 of a lend and a row), her agent to her, a reaction with no lend to itself.
- **Not closed in sentence 8:** the harness computes the root itself and does not call F, and it is not mine to edit (5eb0c0ec). Fix in the harness: `root-of` calls `allowed/count-root` with `:lend-root` = `rootHolder` of the first of `(:stands a)` held by the sender, both where F is given `:count` (`join.clj:311`) and where `run-history` roots a taken act's entries (`:475`); otherwise the reaction's own row is also rooted at r7 for later counts.
- **Sentence 7, after:** FAILED 7 on the table alone (K217's two kinds); 0 of 60,000 differ, 0 on the 2,391 new-kind cases. Proof: 13 of 13, each shown red where it has a copy.
