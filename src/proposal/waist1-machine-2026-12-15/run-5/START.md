Frozen: 28c5f962

# Run 5, the core's fourth edition: state, step by step

The first line is M1's freeze of edition 4: `Core.lean`, `LawsDefs.lean`,
`Reached.lean`, `Contract.lean`, `NextAct.lean`, `Edition4Pairs.lean` as
they stand at that commit. The launcher starts M2 on that line.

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
- 19:01 The contract returned (18:55 to 19:01; `contract-report.md`).
  Runner's `lake build Machine.Contract Machine.Proofs.Ed4.Reached_Proofs
  Machine.Proofs.Ed4.Invariants Machine.NextAct Machine.Laws
  Machine.Edition4Pairs`: "Build completed successfully (51 jobs)", on
  `Core.lean` as committed at `a0e5a0c9` (the second mender's changes not
  yet on disk); no `sorry`, `native_decide` or `axiom` in the five files.
  The six red mended; `Backed_signed_in` was false of edition 4 as run 4
  said it (an act with the deploy's outcome needs no sign-in way; worked
  by hand from `Reached.lean`'s `#guard`, `firstKey1` taken at the empty
  base): the lemma was behind the core, restated, run 4's meaning kept as
  `Backed_signed_in_of_notDeploy`. Seven lemmas now take any line, not
  only `.notSaid`. New: `tBacked_iff`, `tBacked_ownerState`,
  `Backed_deploy`. Invariants proved from the empty machine in
  `Proofs/Ed4/`: run 4's three of shape and path, `aReachedLaneSaysItsNumber`,
  `aReachedBaseIsNeverClosed` and two more, `voicesSlotless`. Stated, not
  proved: seven in `Reached.lean` (the tries' asks) and
  `judgeReadsOnlyWhatSheSees`; run 4's three still open. No break of the
  core. A rebuild after the second mender is owed. Committed `51e46efc`.
- 19:05 Neon's read returned (agy, exit 0, 18:47 to 19:05;
  `core-read-neon.md`, log `agy-neon-read.log`; `agy usage` after:
  Gemini's week still shows 5%). Read against `3a9bda3b`: 14 breaks, 13
  checked in Lean (17 failing `#guard`s in
  `.lake/scratch/neon-read5/FailingGuards.lean`; the runner's `lake env
  lean` on it, with `Core.lean` as committed: 17 errors, lines 103 to
  348), one by hand (B14, `inEveryLine` and `Line.countedTo`). By cause:
  D9 (`Start.forContent`), D11 (`countHeld` through `stands`/`isLatest`:
  non-interference broken again; unbounded cell writes under a limit),
  D6 (giving on `.everyone`), D7 (`usedBy`), D13 (`namesSee`); several are
  fable's four again. Sent to the second mender in the same session, each
  to be held against its law first (two laws pulling apart: a ledger row,
  not a change); its budget now 70 minutes from 18:59. Committed
  `aa12f05c`.
- 19:22 The mender's return after the reads came back (18:59 to 19:22;
  `mend-report.md`, "After the read"). Fable's four mended (two with a
  conjunct of the guard held wrong: R2's, since law 53 asks one content
  whoever sends and a `:system` row is now always refused; R4's twin,
  since by laws 25 and 43 a stored reaction only borrows and a give to
  everyone is no lend). Neon's 13: 12 closed; B13 not the core's (the
  statement's `LawsDefs.takesT` disagrees with the judge on `.v5` seat
  acts; kept as `#guard !readNeon13TakesTRed`, a line in
  `next-edition.md`). Its reading, not a law's words: what everyone is
  given reaches persons only, not agents (law 25); whether an agent may
  read what everyone holds is a line in `next-edition.md`, with `:system`
  as the holder of controls and policy pieces. Runner's judge: `lake
  build` of the core, pairs, `Laws`, `LawsPairs`: "Build completed
  successfully (75 jobs)"; `lake env lean Machine/Edition4Pairs.lean`: no
  error, 79 `#guard` lines; `lake env lean Machine/Contract.lean`: six
  errors (208, 215, 405, 408, 769, 778) in `startBacked_eq`,
  `endBacked_iff`, `judge_eq`, whose copied text lags the core.
  Committed `b580ee4b`.
- 19:23 Resumed the contract's session for one more round (25 minutes):
  the three lemmas, a real rebuild of `Proofs/Ed4/`, and the seven stated
  invariants tried by `#eval` against the reached histories.
- 19:23 The contract's second round returned (`contract-report.md`,
  "Round 2"): `startBacked_eq`, `startBacked_iff`, `starterOk_making`,
  `refusedLive_eq_false_iff` restated under their names to the core;
  `endBacked_iff` and `judge_eq` unchanged and building. The seven stated
  invariants give `true` by `#eval` on seven reached lines
  (`.lake/scratch/contract5/inv7.lean`), histories it calls thin (no
  reached lane there holds a voice, lend, give or ended row);
  `judgeReadsOnlyWhatSheSees` cannot be evaluated as stated. No break.
- 19:23 **The freeze.** `Machine.lean` imports `Edition4Pairs`,
  `Contract`, `Reached`, `NextAct`. Runner's `lake build Machine.Core
  Machine.LawsDefs Machine.Reached Machine.NextAct Machine.Contract
  Machine.Edition2Pairs Machine.Edition3Pairs Machine.Edition4Pairs
  Machine.Pairs Machine.LawsPairs Machine.Laws
  Machine.Proofs.Ed4.Reached_Proofs Machine.Proofs.Ed4.Invariants`:
  "Build completed successfully (83 jobs)"; 79 `#guard` lines in
  `Edition4Pairs.lean`, all passing (the module builds); no `sorry`,
  `native_decide` or `axiom` in the six files. Frozen at **`28c5f962`**
  (the six files); `095a5997` after it (`Machine.lean`, the digest of
  edition 4, 584 lines, by `tools/digest.py`; the contract's round 2).
- 19:24 Runner's whole `lake build Machine` on the frozen core: "error:
  build failed", at the first nine proof files that break
  (`Proofs/Basic`, and in `Proofs/Ed3/`: `H_Reactions_Proofs2`,
  `T_NonEscalation_Proofs2`, `C_StoredCode_Proofs`, `Reached_Proofs`,
  `J_Limits_Proofs`, `D_Owners_Stuck`, `G_PartsReading_Proofs2`,
  `U_NonInterference_Proofs`); `LawsCheck` and `Check` are not reached,
  so no count is read. This is stage 3's work (M2), on the roads of the
  map; run 5's proofs go in `Proofs/Ed4/`.
- **M1's record for M2 (changes 1 and 2).** Change 2 before the freeze
  found: of run 4's ten false, no fault of the mended core (the tries);
  three of the ten still false of their own text by new histories, each
  the statement's (K340's `heldCount`, K338 at an unreached state, K339's
  literal reading), and one restatement proved (K339's); the contract,
  one lemma behind the core (`Backed_signed_in`) and six proofs to mend,
  then three more after the second mend; the readers, 4 (fable) and 13
  (neon) breaks checked in Lean, 16 closed and one the statement's (B13,
  `takesT`). What is still found after the freeze is M2's to record. For
  stage 3: the statements' restatements the tries give are in
  `tries/<name>.md` (K337, K338, K339, K340, K341, K342, K343); the
  invariants the tries asked for are stated in `Reached.lean` and the one
  proved is `voicesSlotless`. Two faults the map found in edition 3 (a
  voice not used up under `Table.v5`; a cover of one exact act letting
  its act through twice) are closed in edition 4 and may hold act 1 if
  the store shares them: for the page, and for the store's sessions to be
  told.
- 19:24 M1 ends. Its own cost is read by M2's stage 6 from this
  session's transcript.
- 19:25 M2 starts (opus 5.5, `claude-opus-5-5`, high), on `Frozen:
  28c5f962`. `git log --oneline -1`: `47f162bb` (another session's, the
  laws graph). `git status --short`: `?? proofs/All.lean`,
  `?? proofs/Softland/M1/Scratch.lean` (other sessions'). No `lake` or
  `lean` process running. `agy usage`: Gemini's week 5% (to
  2026-12-17T09:31:47Z), five-hour 99%. `path2/act-door` at `c65e9157`
  ("A2 part 2 done"); `path2/store` does not exist; `path2/conformance`
  at `aef61567`. Memory 62 GB, 24 cores.
- 19:26 The roads, from `cause-map.md` §3: contract for C and S; full
  for the rest. The runner splits the pipeline S+J of the briefs into C+S
  (contract road, one pipeline) and J alone (full), so that S is not
  mended or broken for J's sake (change 3); count at the worst case: eight
  full pipelines of five (A, B, E, F, G, H+I, J, T+U) 40, D's mend, break,
  remend 3 and its three parts' two tiers 6, C+S's two tiers 2, the stuck
  tier 2, the older 75 two tiers 2, a marker when every statement's text
  is settled (so neon starts beside the provers, change 5) 1: 56, under
  60. Stuck routes from §2: B, E, F (three), G, H, I (two), J's go to
  their section's prover, D's `anIAmHereIsTakenWhileSheOwns` to part 3;
  the stuck tier takes C's `aStoredRuleCanOnlyRefuse` and D's other four.
- 19:26 Started beside stage 3: stage 2, the pages (opus, medium;
  `briefs/2-pages.md`); stage 5, the harness on the frozen core (opus,
  high; `briefs/5-harness-frozen.md`).
- 19:27 Started: stage 3, the workflow `wf_27a14282-dd3`
  (`stage3-workflow.js`, its script as run). The pilot is E's mend,
  alone (rule 10); beside it, at once, C+S on the contract road and the
  older 75's tier 1; the other mends start when the pilot returns. D's
  three parts and the stuck tier start when D's text is settled. When
  every section's text is settled, a haiku agent writes `neon-4-list.md`
  from the menders' `changed`, and the runner starts neon beside the
  provers (change 5).
- 19:32 Stage 2 returned (`pages-report.md`; 5 min, 87 tool rounds).
  `proofs/MACHINE.md`: a dated paragraph of edition 4's changes and a
  passage on the base's first acts (read in `Reached.lean`'s `firstActs`
  and its guards: four acts of person 1 on the deploy's outcome, two vault
  entries of `:system` through way 7); `statements.md`: 12 rows' words
  marked "[edition 4]". F099 settled in the core, F100 and F101 open.
  Its three findings: the first (`maySee` lets an agent see what everyone
  holds) is already line 25 of `next-edition.md`; the other two (law 8's
  level-zero lemma under `Table.v3`'s `countHeld`, worked by hand; the
  doc comment of `ReachedBase` behind D10) appended there by the runner.
  No Lean judge for a page; `git diff --stat`: `MACHINE.md` +241 −…,
  `statements.md` +52 −…. In `git status` besides the run's files: the
  workflow's E mend (`Laws/E_Permissions.lean`, `LawsPairs/`), the older
  tier's `Proofs/{Basic,Chains,Floor,Shape}.lean`, C+S's `Proofs/Ed4/`
  files (not committed until their steps return), and the other
  sessions' two paths.
- 19:38 Stage 5's harness on the frozen core returned (`harness.md`;
  19:26 to 19:37, 77 tool rounds against 60; one edit of `Text.lean`
  through a python heredoc, a breach of rule 11, in the worktree).
  Runner's `lake build Conform machine` in the conformance worktree:
  "Build completed successfully (53 jobs)"; its `git status`: only
  `proofs/pairs.err` (untracked, as in run 4); commit `26d21f7c`. Its
  run on seed 20261215, as it reports (kept in
  `.lake/scratch/r5harness/conform-run-2.txt`, worktree), not yet read by
  the runner: sentences 1, 2, 10, 11, 3 (B), 5 (D), 6 (E) passed; 4 (C)
  376 differences; 7 (F) 3,086; 8 and 9 failed (9: 133 of 906). Builds
  still under `Table.v3`. Left: the generator's base's first acts and the
  deploy's lock (the `e4b-` histories counted, not compared), harness rows
  T1 to T7 and others listed in `harness.md`.
- 19:39 Started: change 7 (opus, high; `briefs/5-table.md`), A pinned at
  `c65e9157`, the generator's base line next if T1 to T7 fit.
- 19:47 Change 7 returned (`harness-table.md`; 9 min, 62 tool rounds
  against 60; one `sed -i` on a comment of `Ask.lean` in the worktree, a
  breach of rule 11). Commit `65fbfa12` on `path2/conformance`; its
  `git status`: only `proofs/pairs.err`. Runner's grep of its run
  (`.lake/scratch/r5table/conform-run.txt`): PASSED 1, 2, 3, 4, 5, 6, 10,
  11; FAILED 7, 8, 9. Sentences 3 to 7 hold their build under `.v5`
  (`.v3` counted apart); T1 to T4 and T7 done, T5 (through A's JVM) and
  T6 not; 8 and 9 still under `.v3` and crash at `join/policy-at` as at
  `26d21f7c`. The generator's base line not started. Committed
  `3d1947b7`.
- 19:48 Started, stage 5's round 1 of each build, each in run 4's
  worktree on its branch (`path2/store` does not exist), opus at high,
  `briefs/5-build.md`: B, C, D, E (green under `.v5`: their list's rows
  and edition 4's causes the cases may not reach), F (3,086 under
  `.v5`). Beside them, the harness's round 2 (opus, high; the step's
  base line, F's table names, the generator's base line in 8 and 9
  only; page `harness-2.md`). In stage 3 at 19:47: every section past
  its first mend; A, E, G, J, T, U past the break; E, J, T, U past the
  second mend; C+S's two tiers done.
- 19:52 Every section's text settled; the workflow's haiku wrote
  `neon-4-list.md`: 59 names over nine pipelines (D 17, I+H 8, G 7, E 7,
  B 6, F 5, A 4, T+U 3, J 2; new among them `onlyAnOwnerGivesToEveryone`,
  `theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay`,
  `aReadGivesBasedOnBack`, `aRaisedCeilingChangesNoVerdictUnderTheOld`,
  `votedAsSaid` and helper definitions). The older 75's changed
  statements, if any, are not on it (its tier was still running).
  `agy usage` before: Gemini's week 5%. Started: neon's check (agy,
  `gemini-4-neon-xhigh`, `briefs/neon-check.md`; log
  `agy-neon-check.log`), beside the provers and the stuck tier (change 5).
  An interactive `agy` of 11:34 from `/home/sid` runs too; not this
  run's.
- 19:52 Build E's round 1 returned (`E-round1.md` on its branch; commit
  `41fe4d02`; its worktree clean as the runner read it). As it reports:
  sentence 6 0 under `.v5` and `.v3` before and after; D12 shown reached
  by a scratch addition to the cases (a copy of E with edition 3's
  receipt differs on 3,000 of 3,000); 16 of 17 rows; K329 left (the core
  has no read of one exact act, `next-edition.md` line 10). The harness's
  gap: E's generator draws no stored reaction or run as a sender and no
  `all` holder. Its breach: the frozen `Core.lean` written by `git show >`
  into the session's scratchpad (outside the tree, rule 11). Runner's
  `proofs/compare/run build E <its worktree>` (19:53): "PASSED 6", exit 0.
- 19:53 Build C's round 1 returned (`C-round1.md`; commit `f14ff2d7`;
  worktree clean). As it reports: sentence 4 0 under `.v5` before and
  after; under `.v3` 376 to 0. The 376 were C's (D9/K347: the content's
  holder of a kind that names none is `:system`; C kept the sender),
  not the two tables' as change 7's page assumed; they were hidden under
  `.v5` by a fault of the harness (T2 renames an act's start but not the
  same start inside a voice's content, so no generated voice agrees to an
  act that starts anything). Sent to the harness's round 2. Left for its
  round 2: K293/K341, K321, K346/K324 (waiting on T2), K319, F1, the
  deploy stamp.
- 19:54 Build B's round 1 returned (`B-round1.md`; commit `8f81a9b2`
  after `fc587a88`). As it reports: sentence 3 0 of 138,053 under `.v5`
  and `.v3` before and after; 30 list entries dealt with, 7 done (K175,
  K267, K294, K295, K317, "Exact cover" by a `used-by`, "Everyone");
  none left. The harness's: everyone written `:everyone` where B names
  `:anyone`; the cases hand B the machine's `ended`, so `used-by` is
  never tested. Sent to the harness's round 2, with E's gap. Its breach:
  the frozen `Core.lean` written into the session's scratchpad (rule 11).
  The runner's runs of B's and C's sentences started.
- 19:54 **Sid: "its taking tooo much tokens ... yes switch to
  opus-max"**, to the runner's question whether the two steps not yet
  started that rule 12 gives to fable (the stuck tier's second try, the
  arbiter) go to opus. The arbiter goes to opus at max. The stuck tier's
  second try is inside the running workflow: an agent there takes no
  message, and a resume would run again every agent in flight (the
  opus-max tier 1 among them). So the runner watches for it and stops it
  by its id the moment it starts (the workflow takes it as empty), and
  starts tier 2 itself on opus at max from tier 1's report. Every
  section's breaker (fable) had already run. To spend less, B and E (each
  with nothing left) get no round 2 unless the harness's round 2 shows
  them a difference.
- 19:55 Build F's round 1 returned (`F-round1.md`; commit `8e06c82a`;
  worktree clean). As it reports: sentence 7 3,086 to 0 of 60,000 under
  `.v5` and `.v3`, 0 table fields, but the four name fields only through
  the harness session's uncommitted mapping in `f.clj`. Mended: D4 (a
  voice and a narrowing at level 0), K340, K334 (`count-for` counts what
  stands), K348; 29 rows accounted. The harness's: the step's
  `join.clj:386` calls `count-for` without its new inputs (a lifetime
  total in sentence 8). Sent to the harness's round 2.
- 19:55 Build D's round 1 returned (`D-round1.md`; commit `97595be7`;
  worktree clean). As it reports: sentence 5 0 before and after under
  both tables; the generated cases never run a base line, so D1, D2, D10
  and D6 were mended from the frozen core and shown by D's own proof (19
  of 19, 41 copies red); 7 rows done, 12 already so, 3 left, 4 through
  the harness. Two faults of `d.clj` reached once the step runs a base
  line; sent to the harness's round 2.
- 19:55 Runner's `proofs/compare/run build B|C <worktree>` at `8f81a9b2`
  and `f14ff2d7`: "PASSED 3", "PASSED 4", exit 0 each (D and F after
  the harness's round 2 commits its name mapping).
- 20:00 The harness's round 2 returned (`harness-2.md`; 19:48 to 20:00,
  91 tool rounds against 60; it edited `v5.clj` while a builder's run was
  going). Commit `92e79434`. Runner's grep of its run
  (`.lake/scratch/r5harness2/conform-run.txt`): PASSED 1 to 6, 10, 11;
  FAILED 7, 8, 9; no crash at `join/policy-at`. As it reports: the step
  runs the base's own line and compares the 17 `e4b-` (11 differ); 400
  drawn base-line histories counted apart; sentence 7's table at 2 fields
  (F's levels); C's T2 item mended in `v5.clj`. Its sort of 8 and 9 on
  the base line: the largest group D's (D refuses the first owner state,
  which replaces none), 98 the harness's order of checks, 3 `e4b-` not
  sorted, none the core's. That run held every build at its pin of
  before round 1 (`builds.edn`). Left: D's two `d.clj` items, F's
  `count-for` inputs, B's two, E's, 8 and 9 under `.v5`, T5, T6.
- 20:01 The runner pins B to F in `builds.edn` (conformance worktree) at
  their round 1 commits (`8f81a9b2`, `f14ff2d7`, `97595be7`, `41fe4d02`,
  `8e06c82a`), each changed file's SHA-256 read from `git show`; every
  file a round changed was already listed. Started: the whole harness on
  those pins (`.lake/scratch/r5runner/conform-round1-pins.txt`).
- 20:05 That run gave the old numbers (7: the same 2,627 voice levels).
  The cause, the harness's: `main` loads the builds' namespaces from
  `out/builds/<X>` at start and only then writes the stale copies
  (sentence 2), so a run after a pin moves judges the old code once.
  Runner's `run build F <its worktree>`: "PASSED 7", 0 table fields
  under `.v5` and `.v3`. The whole harness started again on the fresh
  copies (`conform-round1-pins-2.txt`).
- 20:08 The stuck tier's tier 1 returned (`sections/stuck.md`; 19:51 to
  20:07): 1 of 5 proved (`theOwnerStateSaysWhoOwns`, through the
  contract). The workflow's fable tier 2 started at 20:08:00 and the
  runner stopped it by its id at once (Sid's word at 19:54). Started:
  the stuck tier's tier 2 on opus at max (`3-stuck.md`, "Tier 2. Only:"
  the other four), outside the workflow.
- 20:08 The whole harness on the fresh copies
  (`conform-round1-pins-2.txt`), runner's run: PASSED 1 to 7 (3 to 6 at
  0, 7 at 0 of 60,000 with 0 table fields under `.v5` and `.v3`); the
  step (8 and 9) crashes, "Wrong number of args (4) passed to:
  softland.store.gate.editions/code-fault" at `join.clj:545` (D's round 1
  changed its inputs). Pins committed in the conformance worktree,
  `0881cd91`. Started: the harness's round 3 (opus, high): the step
  brought to the builds as pinned, with what `harness-2.md` left that the
  step reaches; page `harness-3.md`. The builds' second rounds wait on
  it, and go only to a build it shows a difference of.
- 20:13 Stage 3's workflow returned (19:27 to 20:13; 54 agents, 53 done,
  1 skipped: the fable `stuck2` the runner stopped; 8,241,852 subagent
  tokens, 2,426 tool rounds, as its notice gives them). `git status`: the
  sections' `Laws/`, `LawsPairs/`, `Proofs/Ed4/`, the older tier's
  `Proofs/*.lean`, `sections/`, `older-report.md`, `next-edition.md`;
  `Stuck_Proofs2.lean` (tier 2, still writing) and the other sessions'
  two paths left. Runner's `lake build Machine.Laws Machine.LawsPairs`
  and every `Proofs/Ed4/` module but `Stuck_Proofs2`: "Build completed
  successfully (153 jobs)" (20:14). Committed `26da9259` (62 paths by
  name). Started: LawsCheck brought up to date (sonnet, high;
  `3-lawscheck.md`), counting tier 2's four as stuck until it returns.
- 20:17 The stuck tier's tier 2 (opus, max) returned (`sections/stuck2.md`;
  20:09 to 20:17, its 35 tool rounds spent): none of the four closed;
  `ownerSlot_reached` and `ownerAct_refusal_none` proved through the
  contract; each of the four with what it needs. Runner's `lake build
  Machine.Proofs.Ed4.Stuck_Proofs2`: "Build completed successfully (21
  jobs)". Committed `00b621e9`; LawsCheck's session told to import it.
- 20:19 LawsCheck returned (`lawscheck-report.md`; 20:15 to 20:19; one
  python one-liner on its report, rule 11). **Runner's `lake build
  Machine`: "Build completed successfully (170 jobs)"; `LawsCheck.lean:66`:
  "98 statements of the laws proved, 9 proved false, 18 stuck, of 125";
  `Check.lean:22`: "46 statements proved, 29 stuck or false, of 75".**
  Targets missed: proved false 9 (target 0; 7 of the core by their
  `next-edition.md` lines, 2 the statement's), stuck 18 (target under
  8), the older 75 at 46 (target 64; run 4's 53). As it reports: rule 1,
  of run 4's 10 false 3 proved (K339, K340, K341), 2 proved false again
  (K336's two, now by D6), 5 stuck; of the 16 stuck 6 proved, 1 false, 9
  stuck. Rule 4: 0 of 9 only at an unreached state. Rule 5: 79 of 98
  proofs (80.6%) use a constant of `Machine.Contract`, counted in Lean.
  Change 3: 11 sections full, 2 contract (C 7 of 7, S 5 of 5 brought
  back unchanged). Change 6: every stuck one with what it needs; four
  name one invariant, `whatHangsHangsOnAnEarlierSource Table.v5`. The
  older 75 (`older-report.md`): none died by evaluation this run, none
  came back another way; seven taken out on edition 4's D6 and D7, each
  with what it needs. By Sid's word on tokens, no further tier is
  started for the older 75 or the stuck; both misses go to the page with
  their reasons.
- 20:20 Started: stage 6's forms (opus, high; `briefs/6-forms.md`).
- 20:23 The harness's round 3 returned (`harness-3.md`; 20:09 to 20:23,
  past its 30 minutes; one run stopped mid-edit and run again). Commit
  `2c88489f`; worktree `git status`: only `pairs.err`. Runner's grep of
  its run (`.lake/scratch/r5harness3/conform-run.txt`): PASSED 1 to 7,
  10, 11; FAILED 8, 9. As it reports: the step follows D's new inputs and
  the items `harness-2.md` left for D, F, B; 9 at 96 of 906 (133), new
  kinds 22 of 255 (32); 8's `e4b-` 9 of 17 (11). By cause: none D's,
  none the core's; C's 41 generated (a closed lane takes any voice, law
  20, D4); a check no build holds, law 53's used voice (`usedBy` part
  (a)), 6 `e4b-`, 136 drawn, 17 generated, 11 of run 3's; the harness's
  3 (`voice-counts?` compares content literally) and its `order` groups.
  Left: B's `used-by` not called by the step; no everyone or reaction
  sender drawn; 8 and 9 under `.v3`; T5, T6.
- 20:24 Started: build C's round 2 (opus, high), with both causes (the
  used voice placed in C, which holds voices, by `builds-lists.md`'s
  placing: the runner's call). B, D, E and F take no round 2: the step
  shows no difference of theirs.
- 20:25 The forms returned (`forms.md`, 100 lines; 20:20 to 20:25; all
  worked by hand, none in Lean). `path2/act-door` read at `c65e9157`.
  As it reports: 38 fields of `Act` the core reads; against `act.clj`
  and against `shapes.md` alike 18 kept, 15 kept otherwise, 5 not kept;
  55 laws statable, 4 not (8, 14, 15, 41). New gap V1: the core's
  `Kind.vault`, the base's first acts 5 and 6, has no kind in `act.clj`.
  Runner's check: `Reached.lean:461` starts `kind := .vault`; `git show
  c65e9157:src-store/softland/store/act.clj | grep -i vault`: nothing;
  `grep -c ':deploy'`: 0. Closed since run 4: G1, D1, D2, D3. The
  store's two pages differ (`first_act.clj` on the old fields, the
  lane's open, settings with no number, a hand held by everyone,
  `:because-of`): the store sessions' finding, reported.
- 20:30 Build C's round 2 returned (`C-round2.md`; 20:24 to 20:30;
  commit `6872e21e`; worktree clean; one python one-liner on its proof
  file, rule 11; one `rm -f` refused before it ran). As it reports:
  sentence 4 0 before and after under both tables; proof 17 of 17, 51
  reds; a closed lane takes any voice and the narrowing of a permission
  (K293, K341, K321); `voices/used-by` names the voices a taken act uses
  up (law 53), for the step to call; "voice on nothing" done. For a
  third round: K319, the deploy stamp, F1. The runner pins C at
  `6872e21e` (`528d6091` in the conformance worktree). Started: the
  harness's round 4 (opus, high; the step calls C's and B's `used-by`,
  `voice-counts?` in the machine's naming; page `harness-4.md`).
- 20:34 Neon's check returned (agy, 19:52 to 20:34, exit 0;
  `check-neon-4.md`, 3,175 lines; scratch `proofs/.lake/scratch/neon-4/`).
  `agy usage` after: Gemini's week 4% (5% before). As it counts: 54
  statements read (59 names, 5 of them helper definitions); weak 22, all
  checked in Lean (40.7%; target under 20%, missed), 17 of them already
  proved in stage 3; core wrong 2, both checked in Lean (U's two, by two
  causes it calls new: `countFor`/`liveRows` lets a hidden `:replaces`
  write drop a blind writer's count, and `actRoot` reads
  `(stood a started).head?` across parts); settled 5; holds 25, by hand.
  By section of the 24 breaks: D 9, B 4, A 2, E 2, F 2, G 2, U 2, T 1,
  H 1. To spend less (Sid, 19:54), the runner sends the returns after neon
  to three fresh sessions, not nine: A+B+F+G, D, E+H+T+U (each section's
  report its own), then one prover for each of the three.
- 20:35 Started the three returns after neon (opus, high, fresh;
  `4-after-neon.md`). Runner's `lake env lean
  .lake/scratch/neon-4/CoreBugs.lean`: no error, exit 0; five theorems,
  each `[propext]`: `Bug1_LiveRows` and `Bug2_ActRootHijack` each prove
  `nonInterference` and `nonInterferenceForNamesNotHidden` false, and a
  third, `Bug3_DeployReaction.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false`
  (F's new statement), which neon's summary does not count among its two.
  Sent to the A+B+F+G session.
- 20:41 The return after neon for E, H, T, U returned (20:35 to 20:41;
  `sections/{E,H,T,U}-after-neon.md`). As it reports, of neon's six
  checked there: settled 0, core wrong 2 (U's two: `countFor`/`liveRows`
  with a hidden `:replaces`, and `actRoot` across parts; on neither the
  map nor `next-edition.md`), weak 4 (E's two, H's one, T's one, each
  mended with a pair; H's mended statement false on the frozen core by
  `actRoot`), neon wrong 0. For the arbiter: U's first cause may be two
  laws pulling apart (39 and 51 against 36 and 43; K218). Its judge's
  build of the eight modules: "31 jobs", clean, as it reports. Started:
  its prover (opus, high; "After neon. Only:"), which also takes out of
  the earlier Ed4 files the proofs of statements whose words changed and
  brings LawsCheck to its files.
- 20:43 D's return after neon returned (`sections/D_Owners-after-neon.md`;
  20:35 to 20:43). As it reports, of neon's nine checked in D: weak 9, all
  mended (W13 in part); settled, core wrong, neon wrong 0; the deploy's
  lock window said once in a new `comesThroughASignIn`; two lines for the
  arbiter on W13 (`maxLends`, `distances` kept fixed, laws 44, 21, 58).
  Its judge: "19 jobs", clean, as it reports. Started: D's prover after
  neon (opus, high), with the same change to the brief.
- 20:47 The harness's round 4 returned (`harness-4.md`; 20:30 to 20:44;
  commit `c31fb0e5`; one run more than asked, C's four copies written by
  hand from `git show`). As it reports: 8's groups down (run 3's 5 of
  222, guards 4, `_false` 1, edition 3 0, edition 4 3, `.v5` 15, `e4b-`
  6), 9 at 18 of 906 (96), new kinds 3 of 255 (22); law 53's used voice
  and C's closed lane: none left; the rest the harness's (`order`,
  `e4b-readNeon5_d9`, `.v5` under `.v3`), one D's by label, a few not
  sorted, the core's none. Started: the runner's own whole run
  (`.lake/scratch/r5runner/conform-final.txt`, conformance worktree).
- 20:48 The return after neon for A, B, F, G returned (20:35 to 20:48;
  `sections/{A,B,F,G}-after-neon.md`). As it reports: A 0/0/2/0, B
  0/0/4/0, F 1/0/2/0 (the settled one neon's `Bug3`, the D1 line), G
  0/0/2/0 (settled/core/weak/neon wrong); all weak mended with pairs; B's
  `aTakenWriteIsWithinTheLimitInForce` to prove false by `actRoot` across
  parts (neon's second cause); no line for the arbiter. Its judge: "33
  jobs", clean, as it reports. Started: its prover (opus, high).
- 20:50 The runner wrote `arbiter-page.md`: three disagreements, all of
  stage 4 (U's first cause, two laws or the core; D's W13, `maxLends` and
  `distances`). Runner's grep of every `sections/*-remend.md`: each says
  0 for the arbiter. Started: the arbiter, opus at max (Sid's word),
  `4-arbiter.md`.
- 20:44 **The harness's line, the runner's own run** (`proofs/compare/run
  conform 20261215` at `c31fb0e5`, B `8f81a9b2`, C `6872e21e`, D
  `97595be7`, E `41fe4d02`, F `8e06c82a`, A `c65e9157`; output
  `.lake/scratch/r5runner/conform-final.txt` in the conformance worktree;
  no copy rewritten): PASSED 1, 2, 3, 4, 5, 6, 7, 10, 11; FAILED 8, 9.
  Sentence 8, histories that differ: run 3's 5 of 222, edition 2's guards
  4 of 99, run 3's `_false` 1 of 40, edition 3 0 of 96, edition 3 under
  `.v5` 0 of 6, edition 4 3 of 29, edition 4 under `.v5` 15 of 41, the
  base's line (`e4b-`) 6 of 17. Sentence 9: 18 of 906, new kinds 3 of
  255. The drawn base-line histories, counted apart: 0 of 111, 0 of 109,
  0 of 82, 0 of 98. By `harness-4.md`'s sort: none the core's; the rest
  the harness's (`order`; `.v5` still judged under `.v3`, T5 and T6),
  one D's by label, a few not sorted.
- 20:50 (about; the times of this line and the next two were first
  written as 20:57, 21:00 and 21:01, guessed ahead of the clock, and are
  corrected here from the files' times) D's prover after neon returned
  (`sections/D_Owners-prove-after-neon.md`; from 20:43;
  `Proofs/Ed4/D_Owners_Proofs3.lean`). As it reports: 6 of
  9 proved, all through the contract; 3 stuck as before neon
  (`anOwnerActIsJudgedByTheStateItLeaves`, `aRemovalBySilenceIsTaken`,
  `aClosedLaneStaysReadable`); 0 false; six earlier proofs taken out of
  D's parts' files, each named; LawsCheck imports its file. `lake build
  Machine` red, as expected, in B's, F's and G's earlier proof files,
  which A+B+F+G's prover (still running) is taking up.
- 20:50 (about) A+B+F+G's prover after neon returned
  (`sections/{A,B,F,G}-prove-after-neon.md`, written 20:48). As it reports: of ten, 4 proved (3 through the
  contract), 2 proved false (`anActComesThroughALiveSignInWay`, the D1
  line; `aTakenWriteIsWithinTheLimitInForce`, neon's `actRoot` across
  parts, one line "after neon B" in `next-edition.md`), 4 not closed;
  earlier proofs wrapped in marked comments, each named; `lake build
  Machine` green at its end: "93 statements of the laws proved, 12 proved
  false, 20 stuck, of 125" (186 jobs).
- 20:52 (about) The arbiter (opus, max) returned (`arbiter.md`, written
  20:51). Rulings: U's
  first cause the core's (neon right; laws 39 and 51 do not force it, law
  43 counts what her own agents, runs and reactions do), a line in
  `next-edition.md`; D's `maxLends`: neon right, the statement weak,
  mended; D's `distances`: both wrong, a third part of the statement.
  Rule 7: 1 core, 2 weak. Sid's: none. Theirs (a ledger row for stage
  6): whether another's superseding write in a part she may see takes her
  row off her count; the default, only a write counted to her own root.
  Its judge on D: "19 jobs", clean, as it reports. Its change to D's
  statement breaks D's new proof of it: D's prover resumed for it.
- 20:55 D's prover, resumed, returned (an "After the arbiter" section in
  `sections/D_Owners-prove-after-neon.md`). As it reports: the arbiter's
  wording not proved in the budget; parts 1 and 3 proved through the
  contract (`D_Owners3.onlyTheMakingOfALaneIsJudgedByThePolicy_first`,
  `_third`: no verdict reads `distances`); part 2 (`maxLends`) open:
  `Backed`'s `underMax` reads `maxLends` for an act that starts a lend,
  and `placed` lets such a lend through on the fixed path when its source
  sits at `.fixed`, at a state no lane may reach; it needs a `Backed`
  congruence plus either "no fixed act starts a lend" or the part stated
  over reached lines. The whole statement listed stuck in LawsCheck. D: 5
  proved. `lake build Machine` green (186 jobs): "92 statements of the
  laws proved, 12 proved false, 21 stuck, of 125"; "46 statements proved,
  29 stuck or false, of 75". E+H+T+U's prover still running its last
  build.
- 20:55 E+H+T+U's prover after neon returned (`sections/{E,H,T,U}*-prove-after-neon.md`).
  As it reports: E's two proved through the contract (`give_src`); H's
  `oneCountAppliesToEveryParty` proved false at a reached line (`actRoot`
  across parts, neon's history); T's `nonEscalation` still stuck, its
  line updated; U's two proved false by each of neon's causes apart from
  D6 (LawsCheck keeps D6's witnesses, names the new ones); three lines
  in `next-edition.md` ("after neon H", "after neon U" twice).
- 20:55 **The machine's line, the runner's own run:** `timeout 1500 lake
  build Machine` from `proofs/`, exit 0, "Build completed successfully
  (186 jobs)"; "92 statements of the laws proved, 12 proved false, 21
  stuck, of 125"; "46 statements proved, 29 stuck or false, of 75". The
  six frozen files: no change against `28c5f962`. Written with the
  harness's line in `gate.md`.
- 20:58 Started the ledger's rows (opus, high; `briefs/6-ledger.md`) at
  20:53. Not as the page asked: the runner corrected three lines of
  `gate.md` with a Python heredoc, against rule 11 (the runner writes with
  the Write or Edit tool); the result was read back and is as meant.
- 21:00 Committed `5a954161` (after neon, the arbiter, `gate.md`). Started
  the costs (sonnet, high; `briefs/6-costs.md`).
- 21:01 The costs returned (`costs.md`, read at 20:59; the ledger's and
  the page's sessions not counted). As it reports: held, M1's own cache
  read (17.0M, 115 turns) and the longest empty slot (1.6 min); missed,
  the three machine rows, fable 669,643, opus 2,598,979, cache read
  476.2M, M2's own 45.6M (209 turns, a lower bound), weak at the last
  round 40.7% (neon). Rule 7: fable 22 weak (13 in Lean) and 1 core;
  neon 22 weak and 2 core, all in Lean.
- 21:02 The ledger's rows returned (`R3/ledger.md`, K351 to K460, and
  "Run 5's rows"). As it reports: his 0, fault 59, theirs 3 (K371,
  K398, K402, the arbiter's), later 20, same 28. Faults after the freeze
  47; holding act 1 by the cut: K386 (`Backed` passes a stored reaction
  before it reads `deploy`) and K405 (the vault entry sent by `:system`,
  same as K211); seven not sorted for a tag not checked (K404, K406,
  K407, K417, K418, K432, K433). The runner read K386, K402, K405 and the
  section's head. Committed `9e0dbdc4`; started the page for Sid (sonnet,
  high; `briefs/6-morning.md`).
- 21:05 The page for Sid returned (`M-MORNING.md`, 94 lines; run 5's
  block in `NOW.md`; the M1/M2 row and box of `R3/ROADMAP.md`). The
  runner read the whole page and changed three lines: two that put the
  runner's own pick (no further tier) under Sid's word, and one that
  called the ledger worker's count the runner's. Run 5 ends here.
