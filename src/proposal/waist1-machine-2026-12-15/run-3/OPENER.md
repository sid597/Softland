Open this in a session on opus, not fable. The opened session only starts, checks, commits and records. If Sid's own message that starts the run asks for a workflow, the session loads the `workflow-authoring` skill and runs the stages below as one Workflow script; if not, it runs them itself by the rules under "The runner".

# RUN 3 of the Waist 1 work: mend to green

## The goal

Run 2 left a machine that builds green and three checks that came back
red: the machine breaks four laws, most of the new statements are too weak
or off their law, and the five built pieces of the store do not agree with
the machine. Run 3 mends all three against one frozen core, so that at its
end the Lean is green, the statements have survived a second break, the
harness is green, and the fusion has been proved again and read by a second
model.

It is also a test of a cheaper way of working. Run 2 used 1.72 million
tokens of fable output and took 7 h 48 min. The same kind of work is to be
done here mostly by lower models under a judge that is not a model, and the
run measures whether that held.

## What exists

All paths are from `/mnt/data/projects/Softland`. `R2` is
`src/proposal/waist1-machine-2026-12-15/run-2`, `R3` is
`src/proposal/waist1-machine-2026-12-15/run-3`.

- `R2/workflow.md`: how run 2 was run, each session's tokens, what went
  wrong and what to change. Read sections 5, 8 and 9 before anything else.
- `R2/START.md`, section "How the run ended": what is on disk.
- `proofs/LAWS.md`: the laws, the authority. It changes only on Sid's word.
- `proofs/Machine/`: the machine. `Core.lean` (edition 1 of the third
  pass), `Statements.lean` (75, all proved), `Laws.lean` with `LawsDefs.lean`
  and `LawsPairs.lean` (99: 93 proved, 6 false), `Proofs/`, and two build
  checks, `Proofs/Check.lean` and `Proofs/LawsCheck.lean`. `lake build
  Machine`, from `proofs/`, is green.
- `proofs/Fusion/`: carbon's fusion and replay, 16,322 lines, green on
  edition 1, read by nobody. `lake build Fusion`.
- What is wrong, each with its smallest case:
  - `R2/gate-1-report.md`, section 3: three statements the core breaks.
  - `R2/check-neon.md`: section 1 lists 95 broken statements, worst first;
    section 2 has a row for every statement; section 5 holds the Lean it
    ran, nine histories through holes in the core among them.
  - `R2/proofs-report-2-AD.md` and `-EZ.md`: the six false statements and
    whose fault each is held to be.
  - `R2/mend-core-report.md`, section 5; `R2/fusion-report.md`, section 7.
  - The harness: branch `path2/conformance`, worktree
    `/mnt/data/projects/Softland-path2-conformance`. Its report,
    `R2/builds/G-report.md` on that branch, has every difference between
    the five builds and the machine by cause, with its smallest case and
    the side the law backs.
- The five builds, each on its branch in its worktree
  `/mnt/data/projects/Softland-path2-<name>`: `stands` (B), `voices` (C),
  `line-editions` (D), `read-cover-fence` (E), `allowed-intents` (F).
- `R3/ledger.md` and `R3/sitting-2-answers.md`, if the sitting packet has
  been made and Sid has sat: every point of run 2 with a mark, and his
  answers. **Neither may exist.** Stage 0 says what to do then.
- `R3/tools/usage.py`: prints each session's tokens, turns, tool calls and
  long waits from its transcript.
- Other models: `agy -p "<prompt>" --model gemini-4-neon-xhigh` and
  `--model gemini-4-carbon-high`, run from the repository's root in the
  background with output to a log file under `R3/`. `--mode auto` is not
  available on this machine; they run in agy's default mode with no
  sandbox, so `git status` is read after each.

## The rules of this run

Each is a change from run 2, and each has a number the run records.

1. **One frozen core.** Stage 1 ends in one commit of `Core.lean`. Every
   later session is given that commit's id and reads the core at it.
   Nobody changes `Core.lean` after. A change that is still needed is
   written down for the next edition and not made. *Recorded: how many such
   notes there are at the end.*
2. **A red test before a mend.** Every fault is first a check that fails:
   a `#guard` for the core, a row of the harness for a build. The mend is
   done when the check passes and no other check went red. With that, the
   mend is work for opus at high effort and not for fable. *Recorded: how
   many items closed at each tier.*
3. **Break before prove.** No proof is tried on a statement until neon has
   tried to break it once after its mend. *Recorded: the share of
   statements neon breaks in the second round; run 2's first round was 69%.*
4. **Pipelines, not phases.** The statements are thirteen sections. Each
   flows mend, break, mend, prove on its own, and no section waits for
   another. *Recorded: the longest time a free slot stood empty while
   something could have started; run 2's was 3 h 56 min.*
5. **The cheapest model first, and the judge decides who is next.** Where
   Lean or the harness judges, the first try is the lower tier, with one
   attempt and a small budget. Only what the judge turns down goes up.
   - Proofs: sonnet at high, then opus at high, then carbon through agy,
     then listed as stuck.
   - Mends of the core and of a build: opus at high, then fable at xhigh
     for the items that failed twice, given only those items.
   - Statements: opus at high writes; neon breaks; where writer and breaker
     disagree in writing, fable at xhigh settles it from one page.
   *Recorded: the share closed at tier 1.*
6. **Small contexts and few turns.** A session's cost is its turns times
   its context. Each brief names files with their sections or line ranges
   and nothing wider. A session that states or breaks reads the core's
   digest (stage 0) and looks up a definition when it needs one. A session
   writes a whole file and then builds, and does not edit and build line by
   line. Each brief gives a budget in minutes and in tool rounds, and the
   session replies with what it has when either is spent. *Recorded: cache
   read for each session; run 2's worst was 89 million for 260 turns.*
7. **Inside the tree.** Nothing is written outside the repository or a
   build's own worktree. A scratch copy goes under `proofs/.lake/scratch/`,
   which git ignores. A command that has not returned after ten minutes is
   taken as blocked: the session says so and goes on with something else.
8. **No fable in the runner, and no max anywhere.**
9. **One page for Sid, written once.** A return is one line in
   `R3/START.md`. New points go into `R3/ledger.md` with a mark. `R3/MORNING.md`
   is written at the end from the ledger, by one session, in at most 100
   lines.
10. **A pilot before the fan-out.** Stage 2 runs one section end to end
    first, records its time, its tokens and how far tier 1 got, and sets
    the budgets of the other twelve from it. If tier 1 closed under half of
    that section's proofs, tier 1 is dropped for the rest.

At most four Claude sessions at a time, and two agy runs beside them.

## The stages

**Stage 0. Make ready** (sonnet, high; 20 minutes; no judgment).

- Check the tree: `git status` clean apart from
  `proofs/Softland/M1/Scratch.lean`; `lake build Machine` and
  `lake build Fusion` green.
- `R3/core-digest.md`, by script: for every definition of `Core.lean` and
  `LawsDefs.lean`, its name, its signature and its comment, with the line
  it starts at.
- Split `Laws.lean` and `LawsPairs.lean` into one file for each of the
  thirteen sections, under `proofs/Machine/Laws/` and
  `proofs/Machine/LawsPairs/`, with the two old files importing them. No
  name changes. `lake build Machine` is green after it, with the same 99
  statements.
- The list of faults, `R3/faults.md`, one row each with an id, the law, the
  check that shows it and where its smallest case is. If `R3/ledger.md`
  exists, the rows are those it marks **fault**. If not, they are taken
  from the sections named under "What exists", and each row that rests on a
  question nobody has answered is marked **waits** with the question.
- If `R3/sitting-2-answers.md` holds an answer under a heading, the answer
  becomes rows of `R3/faults.md`. A question with no answer is not guessed.
- Start neon's reading of the fusion now, since it waits for nothing:
  break carbon's statements three ways (too weak, empty, off target), with
  `R2/check.md` as the pattern. Report `R3/check-fusion.md`.

**Stage 1. The core, edition 2.**

- *Red first* (opus, medium; 30 minutes). `proofs/Machine/Edition2Pairs.lean`:
  for each row of `R3/faults.md` that is the core's, a `#guard` that says
  what the law asks and fails on the core as it stands. The histories exist
  already, in `R2/check-neon.md` section 5 and in `LawsPairs.lean` under
  "the break". The reply lists each guard and that it was seen to fail.
- *The mend* (opus, high; 60 minutes). `Core.lean` is changed until every
  guard of `Edition2Pairs.lean` passes. The guards of `Pairs.lean` and
  `LawsPairs.lean` still pass, or a guard that the law now turns is changed
  and named in the report. The session does not touch statements or proofs.
  An item it could not close in two tries goes, alone with its guard, to
  fable at xhigh for 30 minutes; an item that is still open then is left
  out of this edition and written down.
- *Freeze.* The runner builds `Machine.Core` and the three pairs files,
  commits, and writes the commit's id at the top of `R3/START.md`.
- *The pages follow* (opus, medium; 30 minutes; beside stage 2).
  `proofs/MACHINE.md` and the words of
  `src/proposal/waist1-machine-2026-12-15/statements.md` are brought in
  line with the frozen core, from its diff.

**Stage 2. Everything else, against the frozen core.** These run side by
side as slots allow.

- *The 75 older statements* (the ladder of rule 5). The proofs that the
  new core broke are found again. `Check.lean` is green at the end, or
  lists what is stuck.
- *The thirteen sections of the laws,* the pilot first. For each section:
  1. *Mend the statements* (opus, high; 20 minutes). Given: the section's
     file, its laws, neon's rows for it (`R2/check-neon.md`, sections 2a
     and 3), gate 1's rows for it (`R2/gate-1-report.md`, section 2), the
     digest. Each statement neon broke is mended, or the session writes in
     one line why neon is wrong. Each has a pair, and a `#guard` that its
     hypotheses can hold together. A statement that rests on an unanswered
     question keeps its pending mark.
  2. *Break* (neon, through agy; 15 minutes). The section's file only. A
     claim is marked as checked in Lean or as worked by hand.
  3. *Mend once more* (the same opus session, sent a message; 10 minutes),
     only for breaks checked in Lean. A disagreement goes to the arbiter.
  4. *Prove* (the ladder). Proof files under `proofs/Machine/Proofs/Laws/`,
     one or more for the section, with the section's letter first in the
     name.
  When all thirteen are through, `LawsCheck.lean` is brought up to date:
  every statement proved, or listed with the reason.
- *The harness and the builds.*
  1. *Refresh the harness* (opus, high; 40 minutes), in the conformance
     worktree: the machine's program is built from the frozen core, taken
     by `git checkout <commit> -- proofs/Machine proofs/Machine.lean`, and
     the run of run 2 is made again. It also writes one command by which a
     builder runs the harness's sentence for its own build from its own
     worktree, and puts it in `R3/harness.md`. No `git merge`.
  2. *Each of B to F* (opus, high; 20 minutes; its own worktree and
     branch). Given: its section of `G-report.md`, the command, the frozen
     commit. It mends each difference where the law backs the machine, and
     is done when its own sentence of the harness is green, which it runs
     itself. A difference that waits on a question (the causes named under
     "What an act stands on" in `G-report.md`, until P18 is answered) is
     left, and the harness reports it apart.
  3. *The whole step* (the harness's sentences 8 and 9), run by the runner
     when the five are in.
- *The fusion* (carbon, through agy; a limit of three hours). Its
  statements are mended for what neon found in stage 0, and
  `lake build Fusion` is made green on the frozen core.

**Stage 3. Gate 2, and the page for Sid** (the runner, then sonnet at high
for the page; 20 minutes).

- The runner runs `lake build Machine`, `lake build Fusion` and the
  harness, and reads the counts.
- `R3/costs.md`: `R3/tools/usage.py` over the task folder and the runner's
  own transcript, beside run 2's figures and the targets below.
- `R3/MORNING.md`, from the ledger, the faults list and the counts.
- `NOW.md` is brought up to date in place.

## What done is

Gate 2 has four parts, and the page for Sid says of each whether it holds:

1. `lake build Machine` is green, with both checks, on the frozen core, and
   every guard of `Edition2Pairs.lean` passes.
2. No statement has a break that neon checked in Lean and that is not
   mended. The share neon broke in the second round is on the page.
3. The harness is green function by function for B to F, apart from the
   differences that wait on a question, which are counted.
4. `lake build Fusion` is green on the frozen core, and `check-fusion.md`
   exists.

And the run is measured against these, in `R3/costs.md`:

| | Run 2 | Target for run 3 |
|---|---:|---:|
| Fable output | 1,722,877 | under 200,000 |
| Opus output | 1,636,565 | under 2,000,000 |
| Cache read, all Claude sessions | 373 million | under 250 million |
| Longest single session | 5 h 31 min | under 60 min |
| Longest time a slot stood empty with work ready | 3 h 56 min | under 15 min |
| Clock, start to end | 7 h 48 min | under 4 h 30 min |
| Statements broken at the breaker's last round | 69% | under 20% |

The targets are a session's, from run 2's measured rates. A target that is
missed is reported with the reason, and is not a reason to cut a check.

## The runner

- It starts a session with one sentence that names its brief, and writes
  each brief as a file under `R3/briefs/` before it starts the session.
  Every brief has the same parts: the goal; what exists, with paths and
  line ranges; what done is; the judge; what not to touch; the budget; a
  last reply of at most ten lines.
- At a return it does four things and no more: runs the judge itself,
  commits the files by name, appends a line to `R3/START.md`, starts
  whatever can now start.
- When a slot is free and something could start on what is on disk, it
  starts it. It does not wait for a reply that the work does not need.
- A session that has run one and a half times its budget is looked at: the
  dates of its files, and the gap since its last action in its transcript.
  If it is waiting, it is told to stop and reply.
- It reads a report only to decide something, and then only the section it
  needs.
- It writes to Sid only at the end, or when something stops the run.

## What comes to Sid

`R3/MORNING.md`, once, at the end: whether gate 2 holds, part by part; the
costs against the targets; what is left for the next edition of the core;
and the points that are his, by ledger id.

## What not to touch

- `proofs/LAWS.md` and `proofs/PASS-3.md`. This run writes no law and
  answers no question.
- Briefs A and H, and anything under `src-store/` on `main`. They are run 4.
- The branches `fix/auth-before-first-act`, `fix/auth-and-deploy-readiness`
  and `fix/store-confirmed-bugs`.
- The older trees under `proofs/` that this page does not name.
- No merge into `main`, no `git merge` between build branches, no push. A
  worker in the main tree neither stages nor commits; the runner commits,
  files by name, never `git add -A` and never `git add proofs/`. A builder
  commits only in its own worktree. No attribution line in a commit.
- Never read `src/app/server/env.clj` or a `.env` file. The shell is zsh.

## The judge

Lean, for the core, the statements and the fusion. The harness, for the
builds. Neon, for whether a statement says what its law says, and only
where its claim is checked in Lean. `proofs/LAWS.md`, for what a law says.
