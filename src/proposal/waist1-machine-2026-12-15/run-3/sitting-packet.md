Open this in a session on opus. It starts two subagents: a collector (opus, medium) and one writer (fable, high) that reads only what the collector made. Waits for nothing.

# The packet for the second sitting

## The goal

Run 2 of the Waist 1 work left about 120 points "for Sid", in twelve files,
written by twelve sessions that did not read each other. Many are the same
question seen from another side, many are faults that need no word of his,
and nothing says which to take first. Make one page that he can sit with:
each real question once, in the order to take them. His time at that
sitting is the narrowest part of the whole road, so the measure of this
work is how little he has to read to decide well.

This writes no law and decides nothing. It sorts.

## What exists

All paths are from `/mnt/data/projects/Softland`. `R2` is
`src/proposal/waist1-machine-2026-12-15/run-2`.

The twelve sources, each with the section that holds its points:

| File | Section |
|---|---|
| `R2/check-laws-v3.md` | "Laws that fail", "Other findings" |
| `proofs/PASS-3.md` | "After the third pass": P15 to P18, L20 to L33 |
| `R2/shapes.md` | section 16, and the section each line of it names |
| `R2/mend-core-report.md` | section 5, A to V |
| `R2/gate-1-report.md` | sections 3 and 4 |
| `R2/reprove-report.md` | section 5 |
| `R2/proofs-report-2-AD.md`, `R2/proofs-report-2-EZ.md` | the false statements, and whose fault each is held to be |
| `R2/check-neon.md` | section 1, tiers 1 to 3 |
| `R2/fusion-report.md` | section 7 |
| `R2/reconcile-report.md` | "What comes to Sid" |
| The six build reports, each on its own branch: `git show path2/<name>:R2/builds/<letter>-report.md` for `stands` B, `voices` C, `line-editions` D, `read-cover-fence` E, `allowed-intents` F, `conformance` G | the section "For Sid" and "Missing shape" |
| `R2/MORNING.md` | an index of all of the above, written as they returned |

Beside them:

- `proofs/LAWS.md`: the laws. Its last two sections hold Sid's words for
  each answer he has given. Section L says what is open.
- `.agents/skills/decision-sitting/SKILL.md`: the tests that a question is
  held against before it is put to him. Read it as a page. The sitting
  itself is his to start.
- `CLAUDE.md`, "Who decides what": some choices are neither his nor a
  session's. How Softland is used is decided by those who use it, as data
  with a default. Such a choice does not go to him as a pick.
- `R2/workflow.md`, section 8, point 10: why this page is needed.

## What to do

**1. Collect (the collector, opus, medium).** One file,
`src/proposal/waist1-machine-2026-12-15/run-3/ledger.md`: a table with one
row for every point in the sources. Each row: an id (`K001` onward), the
source file and section, the laws it names, and the point in at most two
sentences, in the source's own words where they are short. Nothing is
merged, judged or left out at this step. Its reply says how many rows.

**2. Sort (the writer, fable, high).** It reads the ledger, `LAWS.md` and
the two pages above, and opens a source only where a row is not clear. It
gives every row one of five marks, in a new column of the ledger:

- **his**: a decision that is Sid's. A law's wording against his words; a
  clash between two laws, or a law and a ruling of his; the form of a
  stored record; a door that opens one way.
- **fault**: the machine, a statement or a build breaks a law that is
  clear. It needs a mend and no word of his. It goes to run 3.
- **theirs**: a choice of those who use Softland. It becomes data with a
  default; the row says the default.
- **later**: real, and nothing on the road to the first kept act waits for
  it.
- **same as K…**: the same question as another row.

**3. Write the page (the writer).**
`src/proposal/waist1-machine-2026-12-15/run-3/sitting-2.md`:

- At the top: how many points there were, how many are his, and how long
  the page should take.
- The questions that are **his**, each once, in the order to take them:
  first what a later question depends on, then what blocks the most work,
  then the doors that open one way. For each:
  - the question, in his words for things and in one or two sentences;
  - a trace: the smallest history in which it matters, with what happens
    each way. Say whether the trace was run, and where;
  - the options, and what each costs someone who uses Softland;
  - a recommendation, with its ground;
  - what waits on the answer, and what run 3 does until there is one;
  - the ledger ids it gathers, so that the grounds can be opened.
- Each question is held against the tests of the decision-sitting page
  before it is written, and a question that fails a test is mended or
  moved, with a line saying which test.
- At the end, three short lists with ids only: the faults that go to run 3,
  the choices that became data, and what is left for later.

**4. Leave room for his answers.** A second file,
`src/proposal/waist1-machine-2026-12-15/run-3/sitting-2-answers.md`, with
one heading for each question and nothing under it. Run 3 reads this file.

## What done is

- Every row of the ledger has a mark, and every row marked **his** is under
  exactly one question of the page.
- The page asks at most fifteen questions. If more are truly his, the page
  says so at the top and puts the rest after a line.
- A reader who has not opened any report can answer each question from the
  page alone.
- Nothing on the page is written as decided.

## What comes to Sid

`sitting-2.md`. Nothing else.

## What not to touch

- `proofs/LAWS.md`, `proofs/PASS-3.md`, `proofs/MACHINE.md`, everything
  under `proofs/Machine/` and `proofs/Fusion/`, every source tree, every
  report of run 2, the six build branches.
- No commit by a subagent. The session that was opened commits the three
  new files by name at the end. No push.
- Nothing is written outside the repository.
- Never read `src/app/server/env.clj` or a `.env` file.

## The judge

The sources, for whether a point was carried truly. Sid, for whether the
page asks the right things.

## Budgets

The collector: 30 minutes. The writer: 45 minutes. Each replies with what
it has when its time is spent, in at most 15 lines. When both have
replied, the opened session runs
`python3 src/proposal/waist1-machine-2026-12-15/run-3/tools/usage.py <its task folder>`
and puts the table at the end of `ledger.md`.
