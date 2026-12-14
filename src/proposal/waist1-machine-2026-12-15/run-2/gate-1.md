Model fable, effort max. Waits for the reply of mend-core (`proofs/Machine/Core.lean` at v3 and `mend-core-report.md`). Runs beside the reprove, so the core is read-only.

# Gate 1: a statement and a test pair for every law of LAWS.md v3 (run 2)

## The goal

The machine of `proofs/MACHINE.md` is computable Lean
(`proofs/Machine/Core.lean`), with 57 statements about it. They cover what
the first run chose to state, not the laws one by one. Give every law of
`proofs/LAWS.md` as it is now ("v3", commit `a1bb6a51`) that has no
statement yet a statement on the machine and a test pair, with
non-escalation and non-interference among them, so that the proof loop has
the laws themselves to prove. You state and you test. You do not prove.

A proof of the wrong sentence is worth nothing, so the work is in the
sentences: each has to say what its law says, no less, and of the thing the
law is about.

## What exists

All paths are from `/mnt/data/projects/Softland`.

- `proofs/LAWS.md`: the laws, 1 to 58 without 10. The tag on each says what
  stands behind it. Section L says what is open.
- `proofs/MACHINE.md`: the machine page. §12 sorts the laws into those that
  hold by shape, those that need a proof, and those that are a parameter;
  §15 is the measure a statement has to meet (must-take laws, frame laws,
  commutation laws, a bite pair for each); its last section is the machine
  in symbols.
- `proofs/Machine/Core.lean`: the machine, with `Table.v3` for the laws as
  they are and `Table.page` for the laws before the third pass.
  `proofs/Machine/Statements.lean`: the 57, held against v3 by the mending
  session. `proofs/Machine/Pairs.lean`: their pairs. All three are
  read-only for you: another session is finding their proofs again while
  you work.
- `src/proposal/waist1-machine-2026-12-15/statements.md`: every statement in
  plain words, with the laws each covers and whether it stands.
- `src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md`: what
  the mend changed and what it could not do.
- `src/proposal/waist1-machine-2026-12-15/run-2/sort.md`: where each finding
  of the first run went. Its table "Finding m" names the math that comes to
  you: the dual game; laws 11 and 12 over any set of operations with a cost
  bound; non-interference; law 4 with the base and the runner moving;
  non-escalation; the small theorems of silence; the laws of the row
  monoid.
- `src/proposal/waist1-machine-2026-12-15/run-2/math-sources.md`: the source
  passages for that math, word for word, by section. Section 3 holds
  non-interference with its six obligations (Paper D) and the blind
  writer's channel that breaks its blanket form (Paper C). Section 5 holds
  non-escalation. Three passages are marked "copied as written": other
  sources call them wrong, and they are not grounds.
- `src/proposal/waist1-machine-2026-12-15/run-2/check-laws-v3.md`: **laws
  21, 52, 55, 57 and 58 fail** against the record of what was put to Sid.
  The first section says how each fails.
- `proofs/PASS-3.md`, last section: P15, P16 and L20 to L26, not answered.
- The build: Lean 4.36.0, from `proofs/`. The shell is zsh.

## The files you write

- `proofs/Machine/Laws.lean`: the new statements, each a named `Prop` in the
  namespace `Machine.Laws`, with a comment above it that gives the law's
  number and the sentence of the law it states.
- `proofs/Machine/LawsDefs.lean`: any definition a statement needs and the
  core lacks. None may change what the judge does.
- `proofs/Machine/LawsPairs.lean`: the test pairs, as `#guard` lines.
- `src/proposal/waist1-machine-2026-12-15/statements.md`: a new section at
  its end, one row for each new statement in plain words, marked
  **[new, unread]**.
- `src/proposal/waist1-machine-2026-12-15/run-2/gate-1-report.md`.

Build with `lake build Machine.Laws Machine.LawsPairs`. Do not add your
files to `proofs/Machine.lean`: the proof loop does that after the reprove.

## What done is

1. **Every law has a row** in the report: the statements that cover it, old
   and new, by name; or "outside a judge", with the reason (the door's own
   work, the interpreter's inside, a read that no verdict takes); or "cannot
   be stated", with what the core would need. No law is left without a row,
   and a law in several sentences has each sentence accounted for.
2. **Each new statement has a pair**: a short history in which the guarded
   act is taken and one in which it is refused, both run by the machine. For
   a statement with hypotheses, one `#guard` shows a history that meets all
   of them, so the statement is not empty.
3. **The pairs bite.** For each new statement, break the core in a scratch
   copy outside the repository in the way the statement forbids, and see a
   pair fail. Where none fails, add the pair that does.
4. **These are among them**, each stated as strongly as the law allows:
   - **Non-escalation.** No set of owners whose voices do not win, with any
     agents, runs or reactions they lend to, gets an act that takes T
     taken, changes another person's key, or puts off a removal by silence.
     For every history, not for chosen ones.
   - **Non-interference.** One theorem: two histories that agree on what a
     reader may see give her the same reads and the same verdicts on her
     own acts. Paper D's six obligations are its parts (law 7's clock per
     part; law 13; law 39's `:replaces` needing see; laws 36, 40 and 43 on
     numbers per part; law 45; law 46). The blanket form is false: a writer
     who cannot see learns the part's clock from her receipt, and law 36 now
     says that this is hers to learn. State what is true, with that named as
     the one thing let through, and law 13 as answer 13 left it.
   - **Law 4** with lanes, the base and the core's runner interleaved in
     every order that keeps each line's own order.
   - **Law 54** (an id is used once in a line; a repeat is answered and not
     judged again; another thing under it changes nothing), and laws 42, 44
     and 45 on the cause.
   - **Laws 53, 55, 56 and 57**, and law 20's closed lane.
   - **Laws 11 and 12** over any set of operations each with a bounded cost:
     a run within its budget ends, costs no more than the budget, and gives
     the same value every time. Nothing is claimed of the exact operations,
     which section L leaves open.
   - **Laws 37 and 38**: the three states of a row, and layers put together
     at read, as the laws of `(M, ▷, inherit)`.
   - **The dual game and silence**: who can block; vetoes are kept by a
     removal; removing two sets one after the other is removing their
     union; no set of owners gains by a shorter timer.
5. **Pending is marked, and only for these reasons:** section L of
   `LAWS.md` lists the matter as open; the last section of `PASS-3.md` asks
   it; step 0 failed the law. A pending statement is still written, for the
   law as it stands, and its row names the reason.
6. **Each statement says what it is claimed for:** every table, or
   `Table.v3` alone.
7. `lake build Machine.Laws Machine.LawsPairs` is green, with no `sorry`, no
   `axiom`, no `partial`, no `opaque` and no `native_decide`.

Before you call a statement done, try to break it three ways, as the next
session will: is it too weak (true of a machine that breaks the law), empty
(its hypotheses never hold, or its conclusion holds of anything), or off
target (a true sentence about something else than the law names)?

## What comes to Sid

Every new statement, through its row in `statements.md`. Any law that
cannot be stated on the machine, any two laws that clash, any question the
laws do not answer: through your report. You settle none of them.

## What not to touch

- `proofs/Machine/Core.lean`, `Statements.lean`, `Pairs.lean`,
  `proofs/Machine/Proofs/`, `proofs/Machine.lean`, `proofs/lakefile.toml`.
- `proofs/LAWS.md`, `proofs/PASS-3.md`, `proofs/MACHINE.md`, and everything
  else under `proofs/`.
- The rows of `statements.md` that are already there.
- No `git add`, no commit, no push: the main session commits. Other sessions
  work in this tree, so leave every file outside your own alone.
- Never read `src/app/server/env.clj` or a `.env` file.

## The judge

`proofs/LAWS.md` for what a statement should say. The machine, by running
the pairs, for whether it bites. Lean for whether it is well formed.

## Your last reply

At most 15 lines: done or not, the files you wrote, how many statements are
new and how many of them are pending, the laws that could not be stated, and
what stopped you if anything did. Everything else goes in the report.
