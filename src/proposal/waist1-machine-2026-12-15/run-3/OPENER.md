Open this in a Claude Code session on opus at high effort: not max and not fable (rule 8). Start that session with the settings below, which apply to it alone, then type `Read and execute src/proposal/waist1-machine-2026-12-15/run-3/OPENER.md`:

```
claude --settings '{"permissions":{"defaultMode":"auto","denyInsteadOfPrompting":true,"additionalDirectories":["/mnt/data/projects/Softland-path2-stands","/mnt/data/projects/Softland-path2-voices","/mnt/data/projects/Softland-path2-line-editions","/mnt/data/projects/Softland-path2-read-cover-fence","/mnt/data/projects/Softland-path2-allowed-intents","/mnt/data/projects/Softland-path2-conformance"]}}'
```

Why: in run 2 three commands of one subagent waited 122, 69 and 22 minutes for an approval, though the session was in auto mode. Each held an `rm -f` of a scratch file, and Sid's settings ask before every `rm` in every mode; a background subagent's question waits in the main session until someone answers. `denyInsteadOfPrompting` turns such a question into a refusal, so the worker goes on (Claude Code 2.1.319 or later; 2.1.347 is installed). The six worktrees count as working directories, so a builder's edits there need no classifier. Sid's own settings are not changed. The opened session only starts, checks, commits and records. If Sid's own message that starts the run asks for a workflow, the session loads the `workflow-authoring` skill and runs the stages below as one Workflow script; if not, it runs them itself by the rules under "The runner".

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
- `proofs/LAWS.md`: the laws, the authority, at their fourth pass (15
  December, from Sid's answers at the second sitting). Laws 59 and 60 are
  new; its last section maps each answer to its laws and lists the lines
  that are forced. It changes only on Sid's word.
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
- `R3/ledger.md` and `R3/sitting-2-answers.md`: every point of run 2 with a
  mark, after a second read of every folded row (`R3/recheck-1-*.md` to
  `R3/recheck-4-*.md`), and Sid's answers to all fifteen questions of
  `R3/sitting-2.md`. Both exist. Three fault rows are run 4's (K180, K235,
  K247); their notes say so.
- `R3/tools/usage.py`: prints each session's tokens, turns, tool calls and
  long waits from its transcript.
- Other models, through the `agy` command line, run from the repository's
  root in the background with output to a log file under `R3/`:
  `agy -p "Read and execute <brief>" --model <model>`. `--mode auto` is not
  available on this machine; a run goes on in agy's default mode with no
  sandbox, so `git status` is read after each. `agy usage` prints what is
  left of each limit. As read on 15 December:
  - **Gemini: 8% of the week is left, until 17 December, 15:01 IST.** Neon
    and carbon draw on the same limit. In run 2 carbon ran against it for
    5 h 50 min and neon for 30 min; how much each took was not measured. **This run uses neon at xhigh (`gemini-4-neon-xhigh`) and
    never carbon** (Sid, 15 December), and it uses neon only where rule 3
    names it.
  - **Claude through agy: the whole week is left.** `claude-opus-5-5-high`
    and `claude-sonnet-5-5-high` (also medium and low) run under a limit of
    their own, apart from the one Claude Code draws on. A smoke test of
    sonnet through agy answered. This run does not use that route
    (rule 11).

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
3. **Break before prove, in two layers.** No proof is tried on a statement
   until a session whose only job is to break has tried it once after its
   mend. That breaker is fable at high, a model other than the opus
   writer, inside each section's pipeline. Neon is the second layer and is scarce:
   **one run, at xhigh, over every statement that came through,** before
   gate 2 is called. If `agy usage` shows under 3% of the Gemini week left,
   that run waits for the limit to return and gate 2 says so. *Recorded:
   the share the fable breaker broke; then how many more neon broke that
   fable had passed. Run 2's first round by neon was 69%. The second number
   says what a breaker from another vendor is worth.*
4. **Pipelines, not phases.** The statements are thirteen sections. Each
   flows mend, break, mend, prove on its own, and no section waits for
   another. *Recorded: the longest time a free slot stood empty while
   something could have started; run 2's was 3 h 56 min.*
5. **The cheapest model first, and the judge decides who is next.** Where
   Lean or the harness judges, the first try is the lower tier, with one
   attempt and a small budget. Only what the judge turns down goes up.
   - Proofs: sonnet at high, then opus at high, then listed as stuck.
   - Mends of the core and of a build: opus at high, then fable at xhigh
     for the items that failed twice, given only those items.
   - The guards of stage 1, which decide what "mended" means for the whole
     run: fable at high writes them from the laws; opus at high breaks them
     before the mend.
   - Statements: opus at high writes; fable at high breaks; where writer
     and breaker disagree in writing, a fresh fable session at xhigh
     settles it from one page.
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
   build's own worktree. No worker runs a command that Sid's settings ask
   about: `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`,
   `git clean`, `git push`, `git branch -d` or `-D`, `git stash drop` or
   `clear`. In this run such a command is refused, not asked. A scratch file
   is left where it is or written over, never removed. A scratch copy goes
   under `proofs/.lake/scratch/`,
   which git ignores. A command that has not returned after ten minutes is
   taken as blocked: the session says so and goes on with something else.
8. **No fable in the runner, and no max anywhere.**
9. **One page for Sid, written once.** A return is one line in
   `R3/START.md`. New points go into `R3/ledger.md` with a mark, set only after
   `decision-sitting`'s tests and `design-pitfalls`' questions are run over
   the row, the spectrum ones first (`.agents/skills/decision-sitting/SKILL.md`,
   "Every row, before the sort"). `R3/MORNING.md`
   is written at the end from the ledger, by one session, in at most 100
   lines.
10. **A pilot before the fan-out.** Stage 2 runs one section end to end
    first, records its time, its tokens and how far tier 1 got, and sets
    the budgets of the other twelve from it. If tier 1 closed under half of
    that section's proofs, tier 1 is dropped for the rest.

11. **Every Claude worker is a subagent in Claude Code; agy is for neon
    only.** Sid, 15 December: "we have claude code and i can use that there
    is pleenty of opus and sonnet tokens to be used in my claude code
    subscription" (‹12295bff›), and his yes to this change the same day. A
    subagent runs in Claude Code's sandbox, and `R3/tools/usage.py` reads its
    tokens; an agy run has neither. Neon, the one breaker from another
    vendor, still runs through agy (rule 3), and the runner reads
    `agy usage` before and after it into `R3/costs.md`.
12. **A worktree for each build worker, and `git status` after every
    run.** The fence is where a worker works and what the runner reads
    when it ends.
    - A build worker (each of B to F, and the refresh of the harness) works
      only in its own worktree, `/mnt/data/projects/Softland-path2-<name>`:
      its brief gives that path, each of its commands starts with `cd` to
      it, and it writes nowhere else. It reads the laws, the frozen core and
      its brief in the main tree. One worker to a worktree at a time, and no
      two builds share one.
    - A worker in the main tree (a proof session, a breaker) has in its
      brief the exact files it may write.
    - After every run, through agy or not, the runner reads `git status` in
      the main tree, and for a build also in that build's worktree, and
      holds every changed path against the brief's list. For a build it
      also reads `git log` there: the new commits are on that build's
      branch only.
    - A path outside the list is not committed. The runner writes it into
      `R3/START.md` with the worker's name, starts nothing more on that
      line of work, and lets the others go on.

At most six workers at a time, however they are started.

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
  check that shows it and where its smallest case is: the rows that
  `R3/ledger.md` marks **fault**, apart from the three whose note says they
  are run 4's (K180, K235, K247), which go under a heading of their own and
  are not mended in this run. A row whose note says it rests on an answer
  names that answer.
- Each answer in `R3/sitting-2-answers.md` that changes what the core, a
  statement or a build must do becomes rows of `R3/faults.md`, against the
  law of the fourth pass that holds it (the last section of
  `proofs/LAWS.md` maps each answer to its laws).
- Start a reading of the fusion now, since it waits for nothing: an opus
  session at high, a subagent, breaks carbon's statements three ways (too
  weak, empty, off target), with `R2/check.md` as the pattern. Report
  `R3/check-fusion.md`. Neon reads it only if Gemini's week is above 3%
  after neon's one run over the statements.

**Stage 1. The core, edition 2.**

- *Red first* (fable, high; 40 minutes). `proofs/Machine/Edition2Pairs.lean`:
  for each row of `R3/faults.md` that is the core's, a `#guard` that says
  what the law asks, read from `proofs/LAWS.md` at its fourth pass and from
  `R3/sitting-2-answers.md`, and fails on the core as it stands. The
  histories exist already, in `R2/check-neon.md` section 5 and in
  `LawsPairs.lean` under "the break". The reply lists each guard and that
  it was seen to fail. These guards decide what "mended" means for the
  whole run, since the core is frozen once they pass.
- *Break the guards* (opus, high; 20 minutes; not the session that wrote
  them). For each guard: does it say what its law asks, could a core that
  breaks the law still pass it, is it off its law. A guard it breaks goes
  back to the writer once; a disagreement in writing goes to the arbiter
  (rule 5).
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
  2. *Break* (fable at high, a subagent; 15 minutes). The section's file
     only. A claim is marked as checked in Lean
     or as worked by hand.
  3. *Mend once more* (the same opus session, sent a message; 10 minutes),
     only for breaks checked in Lean. A disagreement goes to the arbiter.
  4. *Prove* (the ladder). Proof files under `proofs/Machine/Proofs/Laws/`,
     one or more for the section, with the section's letter first in the
     name.
  When all thirteen are through, `LawsCheck.lean` is brought up to date:
  every statement proved, or listed with the reason. Then neon's one run
  (rule 3): every section's file, `R2/check.md` as its brief with the paths
  changed, report `R3/check-neon-2.md`. A break it checks in Lean goes back
  to its section for one more mend and proof.
- *The harness and the builds.*
  1. *Refresh the harness* (opus, high; 40 minutes), in the conformance
     worktree: the machine's program is built from the frozen core, taken
     by `git archive <commit> proofs/Machine proofs/Machine.lean | tar -x`, run in
     the worktree (not `git checkout`, which Sid's settings ask about), and
     the run of run 2 is made again. It also writes one command by which a
     builder runs the harness's sentence for its own build from its own
     worktree, and puts it in `R3/harness.md`. No `git merge`.
  2. *Each of B to F* (opus, high; 20 minutes; working only in its own
     worktree, on its own branch, as rule 12 says). Given: its section of
     `G-report.md`, the command, the frozen commit, and the laws of the
     fourth pass. It mends each difference where the law backs the machine,
     and is done when its own sentence of the harness is green, which it
     runs itself. P18 is answered (Q1 of the second sitting, law 59): an
     act names the ids it stands on, and a verdict reads only those, so B
     and C mend the differences of that cause to it. A difference that
     waits on a question no answer has reached is left, and the harness
     reports it apart.
  3. *The whole step* (the harness's sentences 8 and 9), run by the runner
     when the five are in.
- *The fusion, without carbon.* After the freeze the runner runs
  `lake build Fusion` and counts what broke. If the errors are in at most
  two of its eight files, one opus session at high gets 45 minutes to make
  it green on the frozen core. If not, it is left red on this edition, the
  count is written down, and the work waits for the Gemini limit to
  return. Either way its theorems stay proved of the core of run 2, at
  commit `c6c7deb5`.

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
2. No statement has a break that fable or neon checked in Lean and that
   is not mended. The share each broke is on the page.
3. The harness is green function by function for B to F, apart from the
   differences that wait on a question, which are counted.
4. The fusion has been read by a second session (`check-fusion.md`), and
   the page says which holds: `lake build Fusion` is green on the frozen
   core, or it is proved of run 2's core only and by how much it broke.

And the run is measured against these, in `R3/costs.md`:

| | Run 2 | Target for run 3 |
|---|---:|---:|
| Fable output | 1,722,877 | under 300,000 (the guards, the breakers, the arbiter) |
| Opus output | 1,636,565 | under 2,000,000 |
| Cache read, all Claude sessions | 373 million | under 250 million |
| Longest single session | 5 h 31 min | under 60 min |
| Longest time a slot stood empty with work ready | 3 h 56 min | under 15 min |
| Clock, start to end | 7 h 48 min | under 4 h 30 min |
| Statements broken at the breaker's last round | 69% | under 20% |
| Gemini's week used | not measured (carbon 5 h 50 min, neon 30 min) | one neon run, read from `agy usage` before and after |

The targets are a session's, from run 2's measured rates. A target that is
missed is reported with the reason, and is not a reason to cut a check.

## The runner

- It starts every Claude worker as a subagent, with the model and effort
  its stage names (rule 11); neon alone goes through agy.
- It starts a session with one sentence that names its brief, and writes
  each brief as a file under `R3/briefs/` before it starts the session.
  Every brief has the same parts: the goal; what exists, with paths and
  line ranges; what done is; the judge; what not to touch; the budget; a
  last reply of at most ten lines.
- At a return it does five things and no more: reads `git status` as
  rule 12 says, runs the judge itself, commits the files by name, appends
  a line to `R3/START.md`, starts whatever can now start.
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
builds. The breakers (opus for the guards; fable and then neon for the
statements), for whether a guard or a statement says what its law says, and only where a claim is checked in Lean. `proofs/LAWS.md`,
for what a law says.
