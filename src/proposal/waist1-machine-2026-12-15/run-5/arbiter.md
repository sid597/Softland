# The arbiter, run 5 (stage 4)

Opus at max in place of fable (Sid, 19:54). Frozen core `28c5f962`. The page:
`R5/arbiter-page.md`, three disagreements, all from stage 4.

Read: `proofs/LAWS.md` at its sixth pass, laws 9, 19, 21, 35 to 40, 43, 44,
49 to 51, 55, 58; neon's Bug 1 and W13 in `R5/check-neon-4.md`; the writers'
`R5/sections/U_NonInterference-after-neon.md` and `D_Owners-after-neon.md`;
ledger rows K017, K218, K334 (`R3/ledger.md`); in `Core.lean`, `liveRows`
(856), `countFor` (2389), `startBacked`'s `underMax` (1932), the kinds' tables
(2960 to 2982, 3084 to 3112) and `Policy` (2116 to 2134); the two statements.

## 1. U, `nonInterference` and `nonInterferenceForNamesNotHidden`: `countFor` with `liveRows` (neon's Bug 1)

**The breaker is right: the core is wrong.** The writer's handling stands
(words kept, marked false); its flag of a pull between laws does not hold.

- Law 43: "What a person's agents, runs and stored reactions do counts against
  her, per part". Owner 1's `:replaces` is owner 1's act, not hers; law 39 says
  what it does to its cell ("supersedes every earlier row of that cell"), not
  to the count of whoever wrote the row.
- Law 51, "The code holds no lifetime total for a lane" (K334: "what stands
  now"), is met by a count her row leaves when she, or a party counted to her,
  supersedes it. It does not ask that another's act lower her count, and a
  superseded row is still kept (law 35: whoever may see a part "reads all it
  ever said").
- Law 36: "What judges a writer is hers to learn, whether she sees the part or
  not"; law 43: "A lender learns nothing of a borrower's writes in a part she
  cannot see". The core's own comment at `countFor` aims there ("another's
  write into the cell does not move her count (laws 36, 43)") and covers only
  writes without `:replaces`.
- K218 leaves them the grain of a count (items started or acts), not whose
  acts move her count.

So the four laws are met together, and U says what laws 36 and 43 ask. The
statements are unchanged; the prover after neon proves their `_false` by
Bug 1. A line in `R5/next-edition.md` ("arbiter · stage 4, U_NonInterference").

**Open, and theirs** (a ledger row in stage 6): in a part she *may* see,
whether another's superseding write also takes her row off her count leaks
nothing, and no law fixes it (what a limit counts: K218, section L's "finer
counts"). Default: it does not; her row leaves her count only by a write
counted to her own root, one rule for every part. U pins neither side: its
hiding (`State.hiddenUnder`) covers only parts she may not see.

## 2. D, `onlyTheMakingOfALaneIsJudgedByThePolicy`: `maxLends` (neon's W13)

**The breaker is right: the statement was weak.**

- Law 19: "The making of a lane is judged by the base's policy (law 55);
  nothing else on a fixed path is." Law 9 puts "the longest chain of lends
  (law 44)" in that policy.
- Law 44 caps "a chain of lends", and no act on the fixed path starts a lend
  (law 55: the making act "lends nothing"). In the core the only kinds a lend
  starts, `.lent` and `.release`, sit on a part (`Core.lean` 2960, 2962, 3084),
  so `underMax` never reads `si.maxLends` for a fixed act.
- So law 44 asks nothing of a fixed-path verdict, and law 19's "nothing else"
  reaches `maxLends`. The writer's ground ("for every lend wherever it sits")
  is true of lends, and none sits there.

## 3. D, the same statement: `distances` (neon's W13)

**Both are wrong.** What the law asks: on the fixed path, the distances are
read by a removal by silence and by nothing else but a lane's making.

- Law 21: "Her time runs out only when the set time, plus the two distances by
  which law 58 lets a door's time stand behind and ahead, has passed"; law 58:
  "The distances are data"; law 9 puts them in the policy. A removal by silence
  reads them, so varying them there would contradict law 21 (the writer).
- Law 21 reads them for "her time runs out" alone (a challenge starts at "the
  later of that clock and its own door stamp", no distance), and law 19 says
  "nothing else on a fixed path is" judged by the policy. A judge that reads
  them on an "I am here", a voice, a challenge or an owner act whose voices
  win breaks law 19 and must be caught (the breaker).
- The exception is `isRemovalBySilence` at the act's judging point
  (`LawsDefs.lean` 163 to 176: `removesBySilence`, with `timedOut` of the set
  time alone; it reads no base record). A distance only delays her time, so
  every act whose verdict law 21 lets move with the distances is inside it.

## The statement changed (a prover takes it)

`proofs/Machine/Laws/D_Owners.lean`, `onlyTheMakingOfALaneIsJudgedByThePolicy`:

- second conjunct: `maxLends := m` varied with the caps, global rules, who may
  make lanes and the pace;
- a third conjunct: two base records that differ only in `distances` judge
  alike every act on the fixed path that is neither a lane's making nor
  `isRemovalBySilence s (judgingPoint Table.v5 s a) a`;
- the docstring says so and names this page.

On the frozen core no verdict reads `distances` (`Policy`'s field: "No verdict
reads them yet"; K017's line in `next-edition.md`), so the third conjunct is
expected to hold by the same road as `lanesPace`; the second needs that no
fixed act reaches `underMax` (the kinds' tables). Not proved here: the prover
after neon on `Proofs/Ed4/D_Owners_Proofs3.lean` takes both, and its proof of
the old statement no longer matches.

Pairs, `proofs/Machine/LawsPairs/D_Owners.lean` at W13's place: `here1` taken
under `maxLends := some 0` and under `distances := some (1000, 1000, 1000)`;
`lendFixedW13`, a lend sent on the fixed path, judged alike under the base
record and under `maxLends := some 0`.

## The judge

From `proofs/`: `timeout 900 lake build Machine.Laws.D_Owners
Machine.LawsPairs.D_Owners`: "Build completed successfully (19 jobs)", exit
0, no warning from the two files. The first try failed on a line break inside
the structure instance (`D_Owners.lean:373:85`, "expected '}'"), mended. U: no
statement changed, no build.

## Recorded (rule 7)

Rulings by the kind of break: **core 1** (U, Bug 1: the breaker right),
**weak 2** (D's W13: `maxLends`, the breaker right; `distances`, both wrong).
The writer right: 0. The law does not settle it: 0 whole, one open part inside
ruling 1, theirs.

Sid's: none. Theirs: one, in a part she may see, whether another's superseding
write frees her count (default: no).

What shows each claim:

- Bug 1's history: neon's `proofs/.lake/scratch/neon-4/CoreBugs.lean`
  (`[propext]`, in `R5/check-neon-4.md`); not run again here.
- No lend on the fixed path: `Core.lean` 2960, 2962, 3084 (grep of
  `startedBy := .lend`: the only three); the pair's `#guard` (built).
- No verdict reads `distances`: `Core.lean` 2131 to 2133 and a grep of
  `distances` in `Core.lean` (the kind, the payload check, the field, the
  policy's reading at 2734 and `Door`; nothing in `judge`).
- Worked by hand, not checked: that every act whose verdict a core following
  law 21 lets move with the distances is a removal by silence by the set time
  alone (the third ruling's last line).
