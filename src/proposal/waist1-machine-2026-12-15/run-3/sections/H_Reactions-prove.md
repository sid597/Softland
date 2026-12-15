# H_Reactions: the statements proved (stage 2, first try)

Against the frozen core `d7a609cc`. File: `proofs/Machine/Proofs/Laws/H_Reactions_Proofs.lean`
(namespace `Machine.Proofs.H`). Judge: `timeout 900 lake build Machine.Proofs.Laws.H_Reactions_Proofs`
from `proofs/`: builds (37 jobs), no `sorry`, no `native_decide`, no new `axiom`; concrete facts
by `decide +kernel`. Only linter warnings (unused simp arguments).

## Proved

- `aPersonIsNeverHeldBack` (laws 42, 45): the two tables part only where `causes` is read
  (`Line.answer`, `Backed`); each table-taking function on the path is shown alike (`openChallengesBy`
  by induction, then `timedOut`, `bySilence`, `tBacked`, `endBacked`, `startBacked`, `levelAt`).
- `storedCodeWritesOnlyWhereItsCauseSat` (laws 42, 45): by `answer_taken_parts` the line holds the
  cause, taken, in the place the stamp says; `caused` gives the reaction sender and "same place or
  `released`"; `released` gives the release, which stands (`liveWith`, with no draft ids for a
  reaction sender), is held by the sender, and is from a see on the part. That it hangs and a
  person gave it: an invariant over `run` (`RelOk`): a taken act's release start hangs
  (`startBacked_parts`, `lasts = whileSource`) and its sender is a person (`payloadOk`); the starting
  state's releases are the statement's hypothesis.

## Proved false (negations)

- `aChainOfLendsHasAMaximum_false`: person 1 lends her hand of the cap to her agent 9 (the base says
  it is hers) with the ceiling at 0: taken (`judge (v3WithMaxChain 0) bAg sHand actL = .taken`),
  and the statement asks `chainLength + 1 ≤ 0`. Pair from `H_Reactions-break.md` (the `.piece` arm of
  `startBacked` meets no `lendMax`).
- `oneCountAppliesToEveryParty_false`: history `[limit2, install 330 7 5, release 332 (me 1) 101 7 5]`,
  then `install 331 8 5`: taken, limit 2 in force, `heldCount` is 2 (lent and release both counted
  by `countedKind`), so the first conjunct asks `2 + 1 ≤ 2`. This is the release pair (the core's
  `countFor` counts no release). The `hDrain` pair (`actRoot`) was not needed.

## Not closed

None.

## For edition 3

As `H_Reactions-mend.md` says: `countFor` / `Line.countedTo` count no release; `actRoot` takes the
first thing stood on; a lend of a piece meets no `lendMax`.

## After neon (two statements changed by the remend, `ea0229a4`)

Same file, the two theorems edited in place; judge builds (37 jobs), no `sorry`, no `native_decide`,
no new `axiom`.

- `oneCountAppliesToEveryParty_false`: still false, same pair (`relHist`, then `install 331 8 5`);
  the new part clause is met (`install` sits in part 5), one more `decide +kernel` argument.
- `storedCodeWritesOnlyWhereItsCauseSat`: now **proved false**, `storedCodeWritesOnlyWhereItsCauseSat_false`,
  from `hExfil` / `exfilAct` with `b0`, `lane3`. The hypothesis on the starting state holds (`lane3`
  starts no release); the act is taken; its cause sits in part 0, the act in part 1; every release
  in the line's state was given by a person who may not see part 0 (one `decide +kernel` over the
  state), so the `maySee` conjunct fails. The earlier proof's helpers (`RelOk`, `release_new`,
  `relOk_run`, `outside_nil`) are kept in the file, unused.
