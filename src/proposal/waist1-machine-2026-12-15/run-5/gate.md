# Run 5: the machine's line and the harness's, each from a command the runner ran

M2, 16 December 2026, on the frozen core `28c5f962` (`Frozen:` on the
first line of `START.md`). The six frozen files have no change against
that commit (`git diff 28c5f962 --stat` on them: empty, at 20:56).

## 1. The machine: does not hold

Command: `timeout 1500 lake build Machine`, from `proofs/`, at 20:55, after
the last prover and the arbiter's change (log kept at the runner's
scratchpad, `final-machine.log`). Exit 0.

- `Build completed successfully (186 jobs).`
- `Machine/Proofs/LawsCheck.lean:74:0: 92 statements of the laws proved, 12 proved false, 21 stuck, of 125`
- `Machine/Proofs/Check.lean:22:0: 46 statements proved, 29 stuck or false, of 75`

Every guard of `Edition2Pairs.lean`, `Edition3Pairs.lean` and
`Edition4Pairs.lean` builds in it (they are imported by `Machine.lean`);
the two `sorry` the log prints are inside `#check_failure` lines of
`Edition3Pairs.lean` (K270, K271b, red guards of fields still to come),
and no line of the log says a declaration uses `sorry`. No `sorry`, no
`native_decide` and no `axiom` in a proof file of run 5 (grep over
`Proofs/Ed4/`, `Laws/`, `LawsPairs/`, `LawsCheck.lean`: only comments
that say so).

Against "What done is" (`M-edition-4.md`):

| | Run 4 | Target | Run 5 | Held? |
|---|---:|---:|---:|---|
| Statements proved false | 10 | 0 | 12 | no |
| Stuck, of the laws' statements | 16 | under 8 | 21 | no |
| The older 75, proved | 53 | 64 or more | 46 | no |

Of the 12 proved false, by LawsCheck's own reason lines: 10 name the
core (D6 five times: E's three and U's two; D1 twice; law 49's fold once; `actRoot`
across parts twice, after neon: H's `oneCountAppliesToEveryParty` and B's
`aTakenWriteIsWithinTheLimitInForce`), and 2 say the core is right and
the statement is the one to change (E's use set apart from an end, D7;
E's `it.holder = a.sender.who` on a right held by everyone, D6). Each is
a reached lane or line. Run 4's count was of 121 statements; run 5's is of 125
(`lawscheck-report.md`).

Before neon the same command gave 98 proved, 9 false, 18 stuck (20:19,
`START.md`): neon's check and the arbiter took six proofs back and
showed three more false (`check-neon-4.md`, `arbiter.md`).

## 2. The harness: does not hold

Command: `proofs/compare/run conform`, in the worktree of
`path2/conformance` at `c31fb0e5`, at 20:44 (`conform-final.txt` under
that worktree's `.lake/scratch/r5runner/`), run a second time so that no
build's copy was stale (the first run loads the copies before it
rewrites them; `START.md`, 20:05).

- Sentences PASSED: 1, 2, 3, 4, 5, 6, 7, 10, 11. FAILED: 8, 9.
- B to F (sentences 3 to 7): no difference from the machine on their
  own cases, the generated ones with agents, draft lanes or narrowings
  among them; each build green on its own sentence after round 1, C after
  its round 2 (`6872e21e`).
- Sentence 8, histories that differ, by group: run 3's 5 of 222; guards 4
  of 99; `_false` 1 of 40; edition 3 0 of 96; edition 3 under `.v5` 0 of
  6; edition 4 3 of 29; edition 4 under `.v5` 15 of 41; `e4b-` 6 of 17.
  The drawn base-line groups: 0 of 111, 0 of 109, 0 of 82, 0 of 98.
- Sentence 9 (the whole step): 18 of 906 differ; of the new kinds 3 of
  255.
- Sorted by `harness-4.md`: none of the differences is the core's; the
  rest is the harness's own (`order`; the `.v5` histories still judged
  under `.v3`, its T5 and T6 not done), one D's by label, a few not
  sorted.
- Sentence 11 (A's door) passes on `path2/act-door` as found.

## 3. The forms (`forms.md`, opus, read by hand, not in Lean)

Against `act.clj` at `path2/act-door` `c65e9157`: of the 38 fields of
`Act` the frozen core reads, 18 kept, 15 kept otherwise, 5 not kept; the
same against `shapes.md`. Laws stated on the forms 55, not statable 4
(8, 14, 15, 41). One gap neither store lists: V1, the vault entry (the
core's first acts 5 and 6; law 48).
