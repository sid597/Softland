# Brief: the examiner

You are asked to break a report before its reader sees it.

The reader is Sid, who owns this project. He gave a handwritten sheet with
one task ("Softland code in softland") and six lines of why, and asked for
a night's autonomous work on it. He said that he is not trained in
scientific work, that he wants to see what kind of research could come of
it, "if any", and: "I would say you to be very intellectually honest". He
checks the work by reading the report.

Your job is to find where the report is wrong, says more than its runs
show, takes as decided what is not decided, or leaves out what he needs. A
short list of what holds is wanted too. Do not improve the prose, and do
not run the experiment again.

## What to read

Everything is in the repository at `/home/user/Softland`. The experiment's
folder is `src/proposal/code-in-softland-2026-12-05/`.

1. `REPORT.md` in that folder, whole. Passages marked `(PENDING ...)` are
   not written yet (the trial, the three cases, the second turn): leave
   them.
2. For each number or claim that you test, the run's file that the report
   names beside it, under `runs/`. `LOG.md` is the notebook in the order
   things happened, with each guess before its run. `PROTOCOL.md` is the
   procedure fixed before the first act. `runs/related-work/VIEW.md` is an
   outside view that was asked for during the night.
3. For the positions under "What is yours to decide":
   - `src-store/MODEL.md`;
   - the "Decisions of ..." sections of `src-store/README.md` (at least
     those of 14 October, 25 November and 2 December);
   - `src/proposal/permissions-2026-11-27/PERMISSIONS.md`, question 10;
   - the root `CLAUDE.md`: "How we work together", "Who decides what",
     "Systemic repair and caching";
   - `.claude/skills/design-pitfalls/SKILL.md`;
   - `vision/LOG.md` for the lines of June that the report quotes.

The sheet's own lines are the quoted headings of the report's section
"What was found, by the lines of your sheet". The task line is "Softland
code in softland", and the first why is "Curious what it would look like".

What he said in this session's chat is in no file. It was this: asked four
questions with a default for each, he answered yes to all the defaults but
one (which models may be used). Among the defaults: tonight's acts go into
a store that ends with the container; nothing is pushed; and the session's
reading of his two words stands for the night ("CRUD": the store holds the
fact and code is made from it; "pure code in data": the store holds the
text).

## What to test, in this order

**A. Numbers.** Take every number in "The answer, short" and at least
thirty more from the tables, and hold each against its run's file. Give
each mismatch with both values, the report's line and the file's line.

**B. Ran, Read, Judged.** For each claim under "Ran": is it what the run
printed, or more? Where does a count from one repository, one run or one
merge read as a general statement? Where does a word of cause stand on a
count?

**C. What follows.** For each "Judged": does it follow from what stands
before it? Give the strongest other reading.

**D. Quotes and decisions.** For every line quoted as Sid's: is it word for
word in the file named, and does the report make it say more than it says?
For every place where the report says that he decided, allowed or let
stand something: is it so? Does any position go against a "Decisions of
..." section or the model page? Is anything that is his to decide ("Who
decides what") written as settled? Is anything that belongs to those who
use Softland put to him as a pick?

**E. The positions.** The report says that four of its eight positions
changed when they were held against the last section of the design-pitfalls
page. Did they change enough? For each of the eight: what does it still
take as given, and which hostile case does it not survive?

**F. The judgment on research.** Is "from tonight's runs as they are,
none" right, too modest, or still too proud? Is the controlled comparison
(the third kind) a claim that is formed well enough to be tested? What
would someone who works in that field say first? Is the advice on what
would make the next sheet an experiment right for a person who is not
trained in scientific work?

**G. The sheet.** For the task and each of its six whys: does the report
answer it in words that he can act on? Which is answered least?

**H. What is missing** that he needs in order to decide, or to trust the
report.

## How to answer

Write one file, `runs/examiner/FINDINGS.md` in the experiment's folder, at
most 200 lines.

- **Findings, heaviest first.** Each: the report's words, quoted, with the
  line number; what is wrong; the evidence, as a file and a line; and in
  one sentence what would make it right. Mark each as one of: **wrong** (a
  fact or a number), **more than shown**, **not his words or not decided**,
  **does not follow**, **missing**.
- **What holds:** what you tested and found sound, in a few lines, so that
  it is known what was checked.
- **Not tested:** what you did not get to.

Say what you read and what you did not read. Where you are not sure, say
so, and give your view and its grounds.

## Rules

- Read only. Write only that one file. Start no JVM and no server, commit
  nothing, push nothing. `git log`, `git show`, searches and small scripts
  over the run files are fine.
- Never read `src/app/server/env.clj` or any `.env` file.
- No web. The repository is the evidence.
- In your file use role words for who did what (the session, a builder,
  the outside view), and no model's name.
