# Run 4, stage 5: build D mended to the frozen core (af839ec6)

Judge: `proofs/compare/run build D /mnt/data/projects/Softland-path2-line-editions` (harness 176c2c11, seed 20261215, `Table.v3`; `.v5` cases in `out/D/v5.txt`, not counted).

**Before:** FAILED 5, 883 of 60,000 (draft-live 572, other 275, order 36); 631 of them on new kinds. **After:** FAILED 5, 574 (draft-live 572, order 2); the 572 all on draft cases. D's proof (`clojure -M:store -m softland.store.editions-proof`): 16 of 16, 28 of 28 copies red.

**With the draft standing passed (a check, not the judge):** a copy of the harness's `d.clj` under `proofs/.lake/scratch/cmp/` (not committed) gives D `:outside` from the case's `makers=` (the machine's `draftPairs`, its seats test left out); the same sentence then gives 2 of 60,000, both `order` (output: `proofs/.lake/scratch/D-check.txt`).

## Causes mended

- **other 275 and order 34 (law 59, the core's C4):** `live/stood-on-live?` now refuses an item of the line the act stands on that is not the sender's, an owner state or a voice apart (`:anyones-kinds`, default `#{:owner-state :ownerstate :voice}`; `:ownerstate` is the machine table's name, which the harness hands D).
- **draft-live 572 (law 55, K309 D's half, `liveWith`'s draft branch):** new frame input `:outside`, a fn of the line, the act and the judging point giving the base's ids the sender stands on in a draft; Live lets such an id through while the line has not started it (`:outside-ids` into `live/live`; with none, `live/live` is the machine's `Live`). Default: none. **The harness passes no `:outside`, so the 572 stay in the judge**; the check above shows they close once it does. The harness's `opts` (sentence 5) and `join.clj` (the step) need the machine's `draftStanding`.
- Proof: sentence 10 gains "a right she does not hold is live-refused" and the `:outside` let-through (and that an id the line started is asked as any other); sentence 15's `theStateOnlyGrows` follows edition 3 (`dRow` is `R .live`, Pairs.lean 184).

## Differences left (2)

- d7462: p3 stands on p1's voice that names content c1, not the act's content; the machine refuses in Live (judge's B6c: "the voices it counts", law 59). D's line holds the voice's code but not what it stands for; D's Live cannot compare it. Voices are C's.
- d10338: r7's row names the row it replaces, standing on nothing; the machine refuses in Live (`namesHers`, C5: law 39/59, see of the part from the rights she names). What she may see is standing (B's); D's Live has no input for it.

## The list (rule 8)

- K309, K294: done as above (`:outside`; an id the line started is still asked by `stands?`, so no draft id skips `stands`). K309's row half was done in run 3 and stands.
- K023, K194: **not done.** `:a-refused-act-uses-its-id?` is still an input (default true). Budget.
- K168, K225, K236: already so (left as they are).
- K030, K198: **not done.** An edition the gate does not hold is still refused `:no-edition`, not a stop of the line: D's step has no "stopped" answer, and the harness gives every edition 0 to 31, so the judge cannot see it. Budget.
- K197: **not done.** `:max-causes` still defaults to nil; the harness sets 8.
- K196, K199, K200, K201, K249, K269, K283, K286, K263, K312, K271: follow; the frozen core's, through the harness (its ids and digests); no D difference on this seed.

## Breach

The first edit of `live.clj` went through a Python heredoc, not the Edit tool (COMMON rule 11). Later edits used Edit.

## Commits

The commit after `79eb5719` on `path2/line-editions`: `live.clj`, `editions.clj`, `editions_proof.clj`, this report.

## Round 2 (after the freeze; harness 886006f4)

**Judge before:** FAILED 5, 2 of 60,000, both `order` (R4/harness.md, Round 2). **After:** the same 2, the same cases (`proofs/compare/run build D <worktree>`, output in `proofs/.lake/scratch/D-round2.txt`, not committed; 1 on new kinds, narrowing). D's proof: 16 of 16, 29 of 29 copies red.

- **K023, K194: done.** `:a-refused-act-uses-its-id?` is gone; `arrive` keeps every judged act's id (`judged/keep-judged`), with no input. Sentence 3 says so. The harness still passes the key (`d.clj:113`, `join.clj:288`); D ignores it.
- **K030, K198: done.** An act whose judging point names an edition the gate does not hold stops the line: answer `[:stopped e]`, no row, no id, line `:stopped {:id :edition}` (`e/stopped`); every later act gets the same answer and changes nothing, until that act arrives again to a gate holding the edition, which goes on from it. Asked after the held-id and sender checks, before any judging. `verdict` called directly answers `[:stopped e]`, never `:no-edition`. Sentence 6 shows it; new red copy "a stopped line goes on judging". The judge cannot see it (editions 0 to 31).
- **K197: done.** `:max-causes` defaults to 8, the machine's `code.maxCauses` in `Table.v3` (Core.lean 2647, a session's number), and must be a number (nil no longer means "no maximum"). Sentence 14 and its red copy follow.
- **The 2 `order` differences: left.** Same as round 1's d7462 and d10338, now sorted as order because D's Live lets them through and a later check refuses. The law backs the machine: law 59, "an act that names an item that is not hers is refused in the same words as one that names an item that is not there", and "the voices it counts". The machine's `judge` (Core.lean 2278-2289) refuses in Live with `namesHers` (C5: a row that names the row it replaces needs see of the part from the rights she names; d10338) and B6c (a voice of another that it stands on must name the act's content; d7462). D's frame has neither: what she may see is B's standing and what a voice counts for is C's. Closing them takes a Live input of the kind `:outside` is (fn of line, act and outside ids, default: all pass), passed by the harness from the machine's `namesHers` and B6c; not built in this round's budget.

Commit: the one after `a41c89ab` on `path2/line-editions`: `editions.clj`, `editions_proof.clj`, this report.
