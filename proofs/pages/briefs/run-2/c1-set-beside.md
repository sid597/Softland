# Brief — set two blind read-backs beside what they were read from

Your whole brief is this file. Paths are from the repository root,
`/mnt/data/projects/Softland`. You collect differences. You do not decide
which side is right, and you propose no fix: a session that knows the product
judges each difference afterwards.

## Where this sits

Statements about a product (`proofs/pages/3-statements.md`) were put into
fixed forms (`proofs/pages/4-forms.md`), and each form into a Lean sentence
(`proofs/Softland/Theory.lean`). Wherever meaning changes its form, a fresh
reader who had not seen the earlier text wrote the later one back in plain
words:

- `proofs/pages/read-back/run-2/forms.md`: a reader who saw only the forms
  page, entry by entry (`S24@1`).
- `proofs/pages/read-back/run-2/lean.md`: a reader who saw only the Lean with
  its comments removed, definition by definition (`OnlyWithStanding`).

## What to make

One file, `proofs/pages/read-back/run-2/differences.md`, in two parts.

**Part 1, prose to forms.** For each statement of `3-statements.md` whose
weight is "must hold" and each foundation, set its wording (the sentence
under the heading, not the notes) beside what the first reader wrote for the
same id. Also the ten walks of `proofs/pages/2-walks.md` beside the reader's
story of each. List every difference in what must be so:

- the read-back says more than the statement (a condition, a party, a "only
  while"), or less (a half is missing, an "always" became a "can");
- it says something else (another party, another thing, the other direction);
- the reader could not tell what the entry meant, or gave two readings.

Leave out differences of wording alone. Where the statement page itself
explains a narrowing (a line "Adds" or "Changed"), or the forms page names a
finding for it (`X106`), say so in the entry: it is then a known difference,
and still listed.

**Part 2, forms to Lean.** For each name in backticks on the forms page, set
what the forms page says for it (and the docstring in `Theory.lean`) beside
what the second reader wrote for that definition. List every difference in
the same three kinds, and every line the reader put under "looks
unintended".

Each entry:

```
### S44@2 — <a few words>
- Statement: "<its wording>"
- Read back: "<the reader's words>"
- Difference: <what one says that the other does not>
- Known: <the finding or line that explains it, or "no">
```

At the top: how many entries were compared in each part and how many differ.
At the end: the entries the readers were least sure of.

## Rules

- Read only: `proofs/pages/3-statements.md`, `2-walks.md`, `4-forms.md`,
  `proofs/Softland/Theory.lean`, the two read-back pages, and
  `proofs/pages/findings/run-2.md` to see whether a difference is known.
- Write that one file only. No git command that changes anything. No
  subagents.
- Never read `src/app/server/env.clj` or any `.env` file.
- Run nothing in the background, and do not end your turn until the file is
  written.
- List generously: a difference you leave out is one nobody judges.

## Your last message

At most 15 lines: the path; how many compared and how many differ in each
part; the ten differences that most change what must be so, one line each.
