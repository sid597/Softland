# Stage 6: run 4's new points into the ledger (opus, high; 30 minutes, 35 tool rounds)

Read `R4/briefs/COMMON.md` first.

## Goal

Every point run 4 found is a row of `R3/ledger.md` with a mark, so that
`R4/MORNING.md` can be written from the ledger and the runner's files
alone. A mark is set only after the tests below are run over the row.

## What exists

- `R3/ledger.md`: rows K001 to K315 in one table (row K*n* at line
  41 + *n*), then "Run 3's rows" (line 358) and "Tokens of the packet".
  Its marks: **his** (a choice that is Sid's), **fault** (forced by a law;
  the machine, a statement or a build must change), **theirs** (a choice
  for those who use Softland, kept as data, with its default), **later**,
  **same as another row**. Read the head of the file for how the marks are
  meant, and three or four rows of each as examples (K253, K259, K226,
  K274, K284).
- The new points:
  - `R4/next-edition.md`: changes the frozen core still needs, each with
    its law, its cause, and its two tags (in the readers' diff; one person
    and her agents reach it);
  - `R4/cause-map.md`, "For the ledger": places where two laws pull apart;
  - `R4/arbiter.md`: rulings "the law does not settle it";
  - `R4/forms.md`: fields the core reads that the stored act does not keep;
  - the build reports' differences left with the law's words
    (`run-4/build-reports/<X>-report.md` on each build's branch, read with
    `git show <branch>:<path>`), and `R4/harness.md`'s rows left.
- The tests: `.agents/skills/decision-sitting/SKILL.md`, section "The
  tests" (lines 81-145), by their numbers; and
  `.agents/skills/design-pitfalls/SKILL.md`, section "The questions" (lines
  51-108), the spectrum ones first. Read those two sections, not the whole
  skills.
- `proofs/LAWS.md` at its fifth pass; `R3/sitting-2-answers.md` and
  `R3/replies-after-run-3.md`, for what a law or an answer already settles.

## The work

1. One row per point, K316 on, appended after K315 in the table: source
   (file and line or section), law(s), the point in one or two sentences,
   mark, note. A point that is the same as an earlier row is marked so and
   names it; do not drop it.
2. Before setting each mark, run the tests over the row and write in the
   note, in one line, the ones that decided it. A point a law or an answer
   already settles is not **his**: say which.
3. After "Run 3's rows", a section "Run 4's rows": the count under each
   mark; the **his** rows in the order Sid should take them, each in one
   plain sentence; and **the faults of the core found after the freeze**,
   each with its smallest history and whether one person and her agents
   can reach it (from `next-edition.md`'s tags). Whether such a fault holds
   act 1 is his; the list says so and settles nothing.

## Files you may write

`R3/ledger.md` only.

## Done

Every point of the lists has a row; the section "Run 4's rows" is under
"Run 3's rows".

## Reply

At most ten lines: rows added and the count by mark, the his rows by id,
the faults found after the freeze by id.
