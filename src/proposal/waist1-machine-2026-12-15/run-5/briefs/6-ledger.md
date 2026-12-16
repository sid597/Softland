# Stage 6: run 5's new points into the ledger (opus, high; 30 minutes, 35 tool rounds)

Read `R5/briefs/COMMON.md` first.

## Goal

Every point run 5 found is a row of `R3/ledger.md` with a mark, so that
`R5/M-MORNING.md` can be written from the ledger and the runner's files
alone. A mark is set only after the tests below are run over the row.

## What exists

- `R3/ledger.md`: rows K001 to K350 in one table (row K*n* at line
  41 + *n*), then "Run 3's rows", "Run 4's rows" (line 412) and "Tokens of
  the packet". Its marks: **his** (a choice that is Sid's), **fault**
  (forced by a law; the machine, a statement or a build must change),
  **theirs** (a choice for those who use Softland, kept as data, with its
  default), **later**, **same as another row**. Read the head of the file
  for how the marks are meant, and three or four rows of each as examples
  (K226, K259, K274, K318, K350).
- The new points:
  - `R5/next-edition.md`: changes the frozen core still needs, each with
    its law, its cause, and its tags (in the readers' diff; one person and
    her agents reach it; wrongly takes an act or touches a stored form);
  - `R5/cause-map.md`, "For the ledger": places where two laws pull apart;
  - `R5/arbiter.md`: rulings "the law does not settle it", each named
    Sid's or theirs;
  - `R5/forms.md`: fields the core reads that the stored act does not
    keep, and where `act.clj` and `shapes.md` differ;
  - the build reports' differences left with the law's words, and their
    "For a third round" (`run-5/build-reports/<X>-round<N>.md` on each
    round's branch, read with `git show <branch>:<path>`), and the
    harness's pages' rows left (`R5/harness.md`, `R5/harness-table.md`).
- The tests: `.agents/skills/decision-sitting/SKILL.md`, section "The
  tests" (lines 81-145), by their numbers; and
  `.agents/skills/design-pitfalls/SKILL.md`, section "The questions" (lines
  51-108), the spectrum ones first. Read those two sections, not the whole
  skills.
- `proofs/LAWS.md` at its sixth pass; `R5/sitting-3-answers.md`,
  `R3/sitting-2-answers.md`, `R3/replies-after-run-3.md`: what a law or an
  answer already settles.

## The work

1. One row per point, K351 on, appended after K350 in the table: source
   (file and line or section), law(s), the point in one or two sentences,
   mark, note. A point that is the same as an earlier row is marked so and
   names it; do not drop it.
2. Before setting each mark, run the tests over the row and write in the
   note, in one line, the ones that decided it. A point a law or an answer
   already settles is not **his**: say which. A choice where those who use
   Softland could rightly want different answers is **theirs**, with its
   default, not his.
3. After "Run 4's rows", a section "Run 5's rows": the count under each
   mark; the **his** rows in the order Sid should take them, each in one
   plain sentence; and **every fault found after the freeze**, each with
   its smallest history, whether one person and her agents reach it, and
   whether it wrongly takes an act or touches a stored form, sorted by the
   cut of 16 December (`R3/ROADMAP.md`): holds act 1 if both are yes,
   else stands before the second person. Where a tag says "not checked",
   the row says so and does not sort it as holding or not.

## Files you may write

`R3/ledger.md` only.

## Done

Every point of the lists has a row; the section "Run 5's rows" is under
"Run 4's rows".

## Recorded

Rule 8 and change 4: the builds' "For a third round" lines, each a row.

## Reply

At most ten lines: rows added and the count by mark, the his rows by id,
the faults found after the freeze by id, those that hold act 1 by the cut.
