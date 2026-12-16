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
  and to the page). Committed `9926fde6`.
- 18:13 Started: the mend (opus, max, 60 minutes; `briefs/1-mend.md`),
  told that red first's guards are keyed by ledger row, that the causes red
  first left without a guard (K336, K349, K344, K332) get one seen to fail
  before the change, and that the voice not used up and the cover taken
  twice are the core's to close here, each with a guard.
- 18:46 The mend returned (33 minutes, 223 tool rounds;
  `mend-report.md`, `next-edition.md` with the map's ten lines and six of
  its own). 14 of 15 causes closed; D15 (the statements' shared
  definitions) not begun. Runner's `lake build` of the core, the pairs,
  `Laws` and `LawsPairs`: all built but `Machine.Contract`, six "Type
  mismatch" errors (lines 240, 246, 456, 462, 468, 815), for change 2;
  `Edition3Pairs.lean` keeps C21 and C22 as `#check_failure`, as the map
  leaves them out. `lake env lean Machine/Edition4Pairs.lean`: no error,
  40 `#guard` lines (red first's 32 and the mender's 8: d7Voice, d10, d12,
  d14, each a red and a twin). Its readings, not the map's: D13, an act may
  name a voice it stands on; D14, under `stopsBySetting` the clock reads an
  item by its holder only if the state began with it. Its cost: the 13
  `Whole.begin` deploys in `LawsPairs/` no longer witness `ReachedWhole`.
  `git status`: the mend's 20 files, and other sessions' paths
  (`waist1-laws-graph-2026-12-16/part-2/make/view.py`,
  `canvas-report.md`), left. Committed `3a9bda3b`.
- 18:47 Started, side by side: D15 alone (opus, max, 25 minutes;
  `1-mend.md` for one cause); fable's read (high; `1-read-fable.md`) and
  neon's read (agy; `neon-read.md`, log `agy-neon-read.log`; `agy usage`
  before: Gemini's week 5%), both told to read `git diff af839ec6
  3a9bda3b`, not the tree D15 is changing; and change 2's ten tries
  (sonnet, high, 15 minutes each; `1-try-false.md`), one for each of run
  4's ten false. The contract (`1-contract.md`) waits on D15, since both
  write `Reached.lean`.
- Tries returned (each with `R5/tries/<name>.md`):
  - `nonInterferenceForNamesNotHidden` (U, K336): open, not false. Run
    4's history is refused on the mended core (D12's `seenBy` drops the
    reaction's receipt; its `#guard` passes in Lean); no other break found;
    a proof needs two lemmas the contract lacks (`maySee`/`rightsSeenBy`
    read only items not hidden; `judge` of a person's act reads only those,
    `hersToLearn` and `reachedOf`). Importing
    `Machine.Proofs.Ed3.U_NonInterference_Proofs` died with exit 139. It
    wrote its scratch through a shell heredoc once (rule 11; scratch only).
  - `oneCountAppliesToEveryParty` (H, K340): still false, of the
    statement, by a new history (run 4's is now taken, D11). The
    statement's `heldCount` counts what the root started in the part,
    ended or not; the core counts what stands (law 51). A give ended, then
    a limit of 1, then one row: taken, while `heldCount + k ≤ n` reads
    `1 + 1 ≤ 1`. Restatement: `stands s.started s.ended it.id` in
    `heldCount`'s filter (only this statement reads it); for stage 3's
    mender. Runner's `lake env lean` of
    `.lake/scratch/try5/oneCountAppliesToEveryParty.lean`: no error;
    `oneCountAppliesToEveryParty_false` depends on `[propext, Quot.sound]`.
    The map had "the statement stands": a miss of the map, not of the core.
  - `theCodeHoldsNoLifetimeTotal` (J, K334): open, not false. Run 4's
    history is now all taken (D11); it holds by evaluation for n = 0, 1,
    3, 12. A proof needs an invariant of `Reached.lean`: started ids are
    distinct, and every ended id is of a started item that is not a row
    (a name for the contract's session).
  - `nonEscalation` (T, K337): the old text is false again on the mended
    core (`nonEscalation_false_still`, by `decide +kernel`, in its
    scratch); the map's restatement `nonEscalation'` is not broken by run
    4's history (translated to start from the base's first acts); not
    proved. A proof needs an invariant (every started item has a taken
    act in the record that started it), `tBacked_iff` in the contract, and
    the clock's items followed through `Line.step`; parts 2 and 3a go
    through the contract as in run 4. Rule 11 slips (a python heredoc,
    `sed -i`) in scratch only.
  - `nonInterference` (U, K336): open, not false. Run 4's history no
    longer breaks it (D12), also rebuilt from the base's first acts with
    both lines reached; a proof needs a lemma that the judge of a person's
    act reads only what is not hidden from her (the same lemma as its twin
    above). `#eval` only. One `sed -i` in scratch.
  - `aClosedLaneStaysReadable` (D, K342): open, not false. Run 4's
    history rebuilt from the base's first acts: under `Table.v5` the lend
    hung on the lane's "open" is refused (`.backed`), so it does not
    arise; under a table that lets any owner start the lend it still
    breaks (as the map says, the statement is said of `Table.v5`). A proof
    needs an invariant of `Table.v5`'s reached states (a given or lent
    that hangs has a source that is an ownership, given, lent, hand or
    maker), then run 3's `stands_end_lanes` carries over.
  - `aVerdictReadsHerStandingOnlyFromTheIdsItNames` (B, K338): run 4's
    history no longer breaks it (D13), but it is still false by a new
    history at a state no lane reaches: one more live ownership of hers
    that the act does not name (law 17's `seatsAccount` reads every
    ownership in the state) turns a taken owner act to `.refused .backed`.
    `_false` in its scratch, `#print axioms`: `[propext]`. Of the
    statement, not the core: said of reached states, or without
    `.ownership` among the kinds (its line, not tried); for stage 3's
    mender. The map had "the statement stands".
  - `whatAClosedLaneTakes` (D, K341): the old text is still false, as the
    map and his law 20 say (a voice in a closed lane is taken):
    `whatAClosedLaneTakes_false` from the empty base in its scratch
    (`fromEmpty.lean`, `[propext]`). The restatement ("any voice") is not
    broken; not proved. A proof needs two invariants of `Reached.lean` (a
    reached lane line carries `.lane n` and a reached base line is never
    closed; `State.ownersAsSaid` of a reached state as a theorem, today
    `everyReachedStateIsWellMade` is a `def`, `Reached.lean:200`).
  - `anActThatTakesTPassesInOneWay` (D, K343): open, not false. Run 4's
    history is now refused at its close (`[taken, taken, refused backed]`,
    D9's `payloadOk`); `payloadOk_names` and `taken_nonvoice_body` checked
    in its scratch with no `sorry`, so run 4's "has a body" and the map's
    restatement say the same of a taken act. A proof needs `takesT_tBacked`
    redone on `Table.v5` and an invariant (an ownership in `started` sits
    beside an owner state), for `Proofs/Ed4/`. Rule slips (`cp`, one
    `sed -i`) in scratch only.
  - `aVoiceIsUsedUpByTheActItLetsThrough` (D, K339): the old text is
    still false (one row written under two act ids, both taken: a row
    cites no voice, so D7's mend does not touch it); the restatement, with
    "those voices" read as the voices the act stands on that agree to it,
    is **proved** (`restated_proved`). Runner's `lake env lean` of its
    scratch: `_false` depends on `[propext]`, `restated_proved` on
    `[propext, Classical.choice, Quot.sound]`, no error. It proved an
    invariant no file gives, `voicesSlotless` (a voice of a reached line
    sits in no slot), passed to the contract's session. Stage 3's mender
    writes the restatement with the agreement clause. Rule 11 slips in
    scratch only.
  - **The ten, in sum (change 2's record):** no try found a fault of the
    mended core; run 4's ten histories are all closed by the mend. Three
    statements are still false of their text by a new history, each the
    statement's: K340 (`heldCount` counts ended gives), K338 (a state no
    lane reaches), K339 (the literal reading); the map had "the statement
    stands" for K340 and K338. One restatement proved (K339); six open,
    each with the lemma or invariant it needs, all handed to the
    contract's session. Nothing goes back to the mender from the tries.
- 18:54 D15 returned, closed (18:47 to 18:55): `rowsFor` and `sameFor` in
  `LawsDefs.lean` (C's and A's old names kept as aliases, so their text is
  unchanged), `World.emptyLane` and `ReachedWorld` in `Reached.lean`;
  `k275Red`/`k275Twin` restated under law 3 and passing; two pairs' guards
  changed under law 59. Runner's `lake build` of the core, the pairs,
  `Laws`, `LawsPairs`: "Build completed successfully (75 jobs)" (Contract
  not built, its six errors as before); `Edition4Pairs.lean`: no error.
  Twelve files under `Proofs/` name the changed definitions (its report).
  Committed `a0e5a0c9`, with eight tries' pages. All 15 causes closed.
- 18:55 Started: the contract and the invariants (opus, high, 45 minutes;
  `1-contract.md`), given the lemmas and invariants the tries named.
  Fable's reader asked to read D15's diff too (`3a9bda3b..a0e5a0c9`),
  10 minutes more; neon's read stays on the mend's diff.
- 18:59 Fable's read returned (`core-read-fable.md`; 15 changes read,
  D15's diff among them). Four breaks checked in Lean, all "the core is
  wrong": D7 (`usedBy` ends an exact cover when she lends it to her own
  agent or gives it on: `r1LendRed`, `r1GiveRed`), D9/K347 (a row taken
  under any holder, `:system` among them: `r2Red`), D13 (`namesSee` true
  of every item once the act stands on any voice: `r3Red`), D6 (a reaction
  counted to root `everyone` on a give to everyone with no lend:
  `r4Red`). Runner's `lake env lean
  .lake/scratch/read-fable5/Breaks.lean`: five `#guard` errors, lines 57,
  82, 116, 144, 180. By hand: D7's rights above a used lend tested by
  `rightOn`, not `rightNow`; D5's `basedOn` takes one id at two numbers.
  D10 left in `inEveryLine` (`LawsDefs.lean:213`). Its slip: a copy of
  `Core.lean` by shell redirect to `proofs/.lake/scratch/read-fable5.tmp`.
- 18:59 Started: the mender's one return (opus, max, a fresh session;
  `1-mend-after-read.md`) on fable's four, before neon and the contract
  are in, so the slot is not empty; their checked breaks will be sent to
  the same session. The contract's session told that `Core.lean` changes
  beside it, and to build again before it reports.
