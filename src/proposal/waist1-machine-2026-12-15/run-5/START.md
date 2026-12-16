# Run 5, the core's fourth edition: state, step by step

Not frozen yet. When M1 freezes, its commit id goes on this page's first
line as `Frozen: <id>`, and the launcher starts M2 on that line.

The runner (M1, then M2) appends one line at each return. Times are IST,
16 December 2026 unless a line says otherwise, each read with `date`.

- 17:46 M1 starts. The runner is opus 5.5 (`claude-opus-5-5`) at high
  effort (its process: `claude --model opus --effort high --permission-mode
  auto -n M1`); the conformance worktree is among its working directories;
  `rm proofs/.lake/scratch/run5-launch-check` was refused without a question
  ("this session has no approval surface ... denied automatically"), so
  `denyInsteadOfPrompting` is on. `git log --oneline -1`: `10603f31`.
  `git status --short`: `?? proofs/All.lean`,
  `?? proofs/Softland/M1/Scratch.lean`,
  `?? src/proposal/waist1-laws-graph-2026-12-16/part-2/shots/` (the first
  and last are other sessions'; left as they are). `agy usage`: Gemini's
  week 5% left (to 2026-12-17T09:31:47Z), five-hour 100%. Sid's answers on
  the base's first owner (3rd B, road b) and K318 (3rd A, "person") are in
  `proofs/LAWS.md`, "The sixth pass", so stage 0 goes on.
- 17:48 Started, stage 0: the tree (sonnet, high; `briefs/0-tree.md`) and
  the briefs (opus, high; `briefs/0-briefs.md`), both the runner's briefs.
- 17:49 The tree returned. Runner's `lake build Machine`: "Build completed
  successfully (180 jobs)"; `LawsCheck.lean:72`: "95 statements of the laws
  proved, 10 proved false, 16 stuck, of 121"; `Check.lean:22`: "53
  statements proved, 22 stuck or false, of 75". The worker counted 69
  `#guard` lines in `Edition2Pairs.lean` and 126 in `Edition3Pairs.lean`,
  both built green. `Core.lean`, `LawsDefs.lean`, `Reached.lean` unchanged
  since `af839ec6`; `Contract.lean` (`5dfb7fac`) and `NextAct.lean`
  (`1f30751c`) were made after that freeze, in run 4's stage 3.
  `core-digest.md` 561 lines. The worker reports one `rmdir` of its own was
  denied without running. `git status`: only the run's files and the three
  other sessions' paths named at 17:46.
- 17:51 Started, stage 1: the cause map (fable, xhigh;
  `briefs/1-cause-map.md`), as soon as it and `briefs/COMMON.md` were on
  disk (the runner asked the briefs session to write those two first, and
  not to change them after), while the briefs session writes the rest.
- 17:57 The briefs returned: 29 briefs and `builds-lists.md`, committed
  `564a223f`. `git status`: only the run's files and the three other
  sessions' paths. Its points for the runner, and what the runner does:
  red first is started now beside the map, keyed by ledger id as in run 4;
  run 5's proofs go in `proofs/Machine/Proofs/Ed4/`, and `3-lawscheck` may
  take `Ed3/` out of `proofs/Machine.lean`'s imports; the runner writes
  `neon-4-list.md`, `arbiter-page.md` and `gate.md`, reruns the digest at
  the freeze and adds `Edition4Pairs` to `Machine.lean` once it builds;
  **for M2**: `5-table` needs A's commit, and `builds.edn` pins `945f0dda`
  while `path2/act-door` stands at `48550e64`; `path2/store` does not exist
  yet, so no build is known merged onto it (check again before stage 5);
  Gemini's week has 5% left (run 4's rule: wait if under 3%). Its own
  rule, kept: a pipeline of two sections takes the full road if either
  does. Worst case of stage 3: 58 agents; the contract no longer runs in
  stage 3 (change 2 moves it to stage 1, `1-contract.md`).
- 17:57 Started: red first (opus, high; `briefs/1-red-first.md`), beside
  the map.
- 18:04 Red first returned (`red-report.md`), before the map: 32 `#guard`
  lines, keyed by ledger row, sitting 3's answers (`roadB…`, `line7…`) and
  the session's line (`cover…`). Runner's `lake env lean
  Machine/Edition4Pairs.lean` on edition 3: 14 guards fail by evaluation
  ("Expression … "), one cannot be evaluated, and three lines do not
  compile for want of the shapes the guards propose (`Sender.deploy`,
  `Act.basedOn`, `Party.everyone`). Causes it gives no guard: the
  statement's mends (K337, K339, K342, K341's statement half), K343 (the
  arbiter's), K336, K349, K344, K332 (history named, not written in its
  budget), C21 and C22 still red in `Edition3Pairs.lean`. Committed
  `af326100`.
- 18:13 The map returned (`cause-map.md`, 604 lines; 22 minutes, in its
  budget of 30). 15 causes, D1 to D15. Of the 10 false: 5 to a cause (K334
  and K340 to D11, K336 twice to D12, K338 to D13), 5 to their statement
  (K337, K339, K341, K342, K343). Roads: full for A, B, D, E, F, G, H, I,
  J, T, U; the contract road for C and S. Every one of the 16 stuck has a
  route; none is left on memory or time. Ten lines left out, for
  `next-edition.md`; five rows for the ledger. **New, which its scratch
  showed in Lean on edition 3** (`proofs/.lake/scratch/map5/Map5.lean`;
  the runner has not run it): under `Table.v5` a voice is not used up by
  the act it lets through (one owner, one voice, the same hand act under
  picks 660 and 661: `[taken, taken, taken]`), so K339 is a fault of the
  core and not only its statement's; and one cover of one exact act lets
  the act through twice (the review's B9). By the cut of 16 December these
  hold act 1 if the store shares them: a point for the page, and for the
  store's sessions to be told, not for this run to mend in their files.
  The runner keeps the map's three picks (D10, the core's mend of K344, the
  base stamping `b.length - 1`; D6, a lend from a right everyone holds is
  refused, the closed default while laws 24 and 44 stand apart as a ledger
  row; D7, a use written as an end in `State.take`) and its leaving K280's
  second half out (a lane's id made from its maker would change every
  history that makes a lane; `faults-before-act-1.md` had placed it in
  edition 4, a session's placement, not Sid's; it goes to `next-edition.md`
  and to the page).
