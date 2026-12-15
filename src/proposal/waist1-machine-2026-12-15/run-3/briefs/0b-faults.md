# Stage 0b: the list of faults (sonnet, high)

Read `R3/briefs/COMMON.md` first. This is copying and sorting, not judging:
where a row does not say a thing, write "not said" and do not decide it.

## Goal

`R3/faults.md`: every fault run 3 is to mend, one row each, sorted by whose
it is, so that each later session takes only its own rows.

## What exists

- `R3/ledger.md`: 248 rows, columns: id, source, law(s), the point, mark,
  note. 79 rows are marked `fault`. Three of them are run 4's (K180, K235,
  K247), as their notes say.
- `R3/sitting-2-answers.md`: Sid's answers, Q1 to Q16 (headings at lines
  38-182).
- `proofs/LAWS.md`, section "The fourth pass, 15 December" (line 772 to the
  end): which laws each answer changed or added.
- The smallest cases the rows point at: `R2/gate-1-report.md` section 3,
  `R2/check-neon.md` sections 1, 2 and 5, `R2/proofs-report-2-AD.md` and
  `-EZ.md` section 4, `R2/mend-core-report.md` section 5,
  `R2/fusion-report.md` section 7, and on branch `path2/conformance`
  `R2/builds/G-report.md` (read it with `git show
  path2/conformance:src/proposal/waist1-machine-2026-12-15/run-2/builds/G-report.md`).
  Look one up only to give its place (`path:line` or section); do not copy
  it.

## The rows

Ids `F001` and on. Columns: id; ledger id (or `Qn` for a row from an
answer); whose; law(s) of the fourth pass; what the law asks, in one line;
the check that shows the fault (a statement or guard by its Lean name, a
harness row, or "none yet"); where its smallest case is; the answer it
rests on (`Qn`, or `-`).

"Whose" is one of: **core** (`Core.lean` must change), **statement** (a
statement of `proofs/Machine/Laws.lean` is wrong or weak; give its section
letter A-J or S, T, U for the dual game, non-escalation, non-interference),
**build** (give B, C, D, E or F), **harness**, **fusion**, **page**. A row
that is two of these is two rows. Take "whose" from the row's note and its
source; where neither says, write "not said".

1. Every ledger row marked `fault`, apart from K180, K235 and K247. A row
   whose note says it rests on an answer names that answer.
2. Each answer of `sitting-2-answers.md` that changes what the core, a
   statement or a build must do becomes rows, against the law of the
   fourth pass that holds it (LAWS.md's last section maps each answer to
   its laws). Where a ledger row already holds the same point, add the
   answer to that row and make no new one.

## The file

`R3/faults.md`: a heading for each "whose" (core first, then statements by
section, then builds B to F, harness, fusion, page, not said), a table under
each, then a heading **Run 4's, not mended in this run** with K180, K235,
K247. At the top, the count under each heading.

## Files you may write

`R3/faults.md` only.

## Budget

25 minutes, 35 tool rounds.
