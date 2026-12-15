Start this run with its launcher, from anywhere: `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-4/launch`. It opens Claude Code on opus at high effort with the settings in `run-4/settings.json`, which apply to that session alone, and sends the line `Read and execute src/proposal/waist1-machine-2026-12-15/run-4/OPENER.md. Use a workflow for stage 3, up to 60 agents.` (`launch --print` shows the command and the line without starting anything.)

Why a launcher: run 3 was opened as plain `claude`, without its settings, and one approval then stood for about 40 minutes. The settings refuse a question nobody answers (`denyInsteadOfPrompting`) and count the six build worktrees as working directories. Sid's own settings are not changed.

# RUN 4 of the Waist 1 work: the core's third edition, to green

## The goal

Run 3 froze the core's second edition and found it wanting: 39 of the laws'
120 statements are proved false of it, 8 are stuck, and 34 faults of the
core are listed. Run 4 makes the third edition, so that at its end:

- no statement is proved false of the core;
- every statement is said of reached states, unless its law speaks of every
  state, and is proved or listed as stuck with its reason;
- the statements that changed have been through one break, counted in two
  kinds: the statement is weak, or the core is wrong;
- the five builds agree with the machine, also on the histories where the
  second edition was wrong.

It also tests the changes to the way of working that run 3's costs asked
for, and measures whether each held.

## What Sid decided for this run (15 December)

His words, to three questions put to him after run 3: "1. yes 2. hold 2nd
person 3. yes workflow up to 60 agents", and "I agree with what you
proposed".

1. Gate 2 is the line before act 1 is **kept**. It no longer stands before
   the store is built: the store is built beside this run, by other
   sessions (`R4/track-s/`). This run does not wait for them and does not
   touch their files.
2. The breaker's number (the share of statements a breaker finds weak)
   holds the **second person**, not act 1. It is still measured and
   reported.
3. Stage 3 runs as a workflow of at most 60 agents.

## What exists

All paths are from `/mnt/data/projects/Softland`. `R3` is
`src/proposal/waist1-machine-2026-12-15/run-3`, `R4` is
`src/proposal/waist1-machine-2026-12-15/run-4`.

- `proofs/LAWS.md`: the laws, the authority, at their **fifth pass** (15
  December). The fifth pass changed laws 3, 26, 54, 59 and 60 and added
  none; its last section says what, and `R3/replies-after-run-3.md` holds
  Sid's words. It changes only on Sid's word.
- `proofs/Machine/`: the machine, `lake build Machine` from `proofs/`,
  green.
  - `Core.lean` (2,410 lines) and `LawsDefs.lean`: edition 2, frozen at
    `d7a609cc`.
  - `Laws/` and `LawsPairs/`: the laws' statements, thirteen sections, 120
    statements. `Proofs/Laws/<X>_Proofs*.lean`: their proofs.
    `Proofs/LawsCheck.lean`: the build check; it lists the 39 proved false,
    each with its `_false` theorem, and the 8 stuck.
  - `Statements.lean`, `Pairs.lean`, `Proofs/Check.lean`: the older 75
    statements (64 proved, 11 stuck or false).
  - `Edition2Pairs.lean`: the 69 guards of edition 2, all passing.
- What is wrong, each with its smallest case:
  - `R3/next-edition.md`: 37 lines of changes the core still needs. Two
    carry Sid's answer of 15 December.
  - `R3/ledger.md`, "Run 3's rows" (K250 to K315): the same points with a
    mark each: 34 faults of the core, 9 of the statements, 5 of the fusion.
    Rows K218, K226, K228, K254 and K258 are defaults a build must follow.
  - `R3/lawscheck-report.md`: the 39 by name and section; the 8 stuck with
    the reason of each. `R3/older-report.md`: the older 11.
  - `R3/new-points.md`; `R3/arbiter-1.md`; `R3/check-neon-2.md`;
    `R3/sections/<X>-{mend,break,prove}.md`.
- `R3/costs.md`: what run 3 cost and why each target was missed. If
  `R3/workflow.md` exists, read it too; where it and this page differ, this
  page stands.
- `R3/briefs/`: the briefs of run 3, `COMMON.md` first. Run 4's briefs are
  made from them (stage 0), not from nothing.
- `R3/tools/`: `usage.py` (tokens, turns and waits of a session from its
  transcript), `digest.py` (the core's digest), `ret.py`. `ret.py` is run
  3's return routine as it was: it holds run 3's paths and commits with a
  bare `git commit`. This run's routine is the runner's own (rule 14); it
  may start from `ret.py`, not use it as it is.
- The harness: branch `path2/conformance`, worktree
  `/mnt/data/projects/Softland-path2-conformance`; `R3/harness.md` says how
  it is run and what its last run gave. The five builds, each on its
  branch in its worktree `/mnt/data/projects/Softland-path2-<name>`:
  `stands` (B), `voices` (C), `line-editions` (D), `read-cover-fence` (E),
  `allowed-intents` (F).
- Neon, the breaker from another vendor, through `agy`, run from the
  repository's root in the background with its output to a log under `R4/`:
  `agy -p "Read and execute <brief>" --model gemini-4-neon-xhigh`.
  `agy usage` prints what is left. As read on 15 December: 7% of Gemini's
  week is left, until 17 December, 15:01 IST; run 3's one neon run took one
  point. This run uses neon twice and never carbon.

## The rules of this run

Rules 1 to 9 and 13 are changes from run 3. Each of the first nine names
what the run records.

1. **Mend by cause, not by section.** In run 3 one fault of the core was
   found five times over: a hand lent to a person's own agent turned up in
   E, F, T, D and H, and a draft lane that counts an ended right as
   standing in E, I, D, B and G. Stage 1 starts with one page that sorts
   every known fault by its cause, and the core is mended cause by cause.
   *Recorded: how many causes; how many of the 39 each one closed.*
2. **One frozen core, and more is frozen with it.** Stage 1 ends in one
   commit of `Core.lean`, `LawsDefs.lean`, `Reached.lean` (the definition
   of a reached state) and `Edition3Pairs.lean`. Every later session is
   given that commit's id. Nobody changes those files after. A change that
   is still needed goes to `R4/next-edition.md` and is not made. *Recorded:
   how many such lines there are at the end.*
3. **Read before the freeze.** The mended core is read by two sessions
   that did not write it, fable and neon, before it is frozen. A fault
   found there costs one fix; found after, it costs a loop in every section
   that touches it. *Recorded: what each reader found, and what was found
   after the freeze that a reader could have seen.*
4. **A reached state is defined once.** Run 3's sessions made five
   (`reachedLane`, `ReachedState`, `placedStart`, `BaseStart`,
   `run … {} h`), and six sections paid a second loop for statements
   claimed of every state. `proofs/Machine/Reached.lean` holds the one
   definition and the invariants proved of it. A statement is said of
   reached states unless its law speaks of every state. *Recorded: how many
   statements failed only at an unreached state.*
5. **The judge's contract, before any prover starts.** In run 3 each of
   thirteen provers rebuilt the same lemmas for unfolding the judge.
   `proofs/Machine/Contract.lean` holds, for `liveWith`, `Backed`,
   `startBacked`, `endBacked`, `refuser`, `levelAt` and `judge`, lemmas
   that say when each answers what, under names that stay. A proof goes
   through them where it can, so that the next edition proves the contract
   again and not every statement. *Recorded: the share of proofs that use
   it.*
6. **What is known goes to every breaker and prover.** `R4/cause-map.md`
   and LawsCheck's list are inputs to each: a break whose cause is on the
   map is already settled and is not a break. Neon gets both.
7. **Breaks are counted in two kinds.** "The statement is weak": it says
   less than its law, is empty, or is off its law. "The core is wrong": the
   statement says what the law says and the core breaks it. A breaker reads
   only statements whose text changed in this run or that are new. Its
   effort is not lowered to save tokens: the breaker is the only check that
   a statement says what its law says. *Recorded: both counts, for fable
   and for neon, each with how many were checked in Lean.*
8. **A default the ledger gives is on the build's list.** Run 3's list of
   faults took only rows marked "fault", so E and F never saw the defaults
   that rows marked "theirs" give them. Every ledger row whose default a
   build must follow goes on that build's list, whatever its mark.
9. **The runner stays small.** Run 3's runner read 114 million cached
   tokens over 330 turns. Stage 3 runs as a workflow, and the runner wakes
   at the end of a stage. It writes a file with the Write tool, never
   through a shell heredoc. After a second round, a mend goes to a fresh
   session and not to a resumed one with a long context. Sonnet gets more
   tool rounds and fewer minutes. *Recorded: the runner's own cache read
   and turns.*
10. **A red test before a mend; the cheapest model first where a judge
    decides; small contexts; a pilot before the fan-out.** As run 3's
    rules 2, 5, 6 and 10.
11. **Inside the tree.** Nothing is written outside the repository or a
    build's own worktree. No worker runs `rm`, `rmdir`, `unlink`,
    `git checkout`, `git restore`, `git reset`, `git clean`, `git push`,
    `git merge`, `git branch -d` or `-D`, `git stash drop` or `clear`. A
    scratch file is left or written over. Scratch Lean goes under
    `proofs/.lake/scratch/`. A command that has not returned after ten
    minutes is taken as blocked.
12. **Fable where it is named and nowhere else:** the cause map, the read
    before the freeze, the section breakers, the arbiter, and the two
    places where a mend or a proof failed twice. **Max only for the core's
    mend and the stuck owner statements.** The runner is opus at high.
13. **A claim reaches Sid's page only beside what shows it:** the output of
    a command the runner ran, or a ledger row. Run 3's page said two sets
    of differences waited on him; the ledger had settled both.
14. **Every Claude worker is a subagent in Claude Code; agy is for neon
    only. A worktree for each build worker, and `git status` after every
    return.** As run 3's rules 11 and 12. Other sessions commit on `main`
    while this run goes (the store's track). Before each commit, read
    `git log --oneline -3`, and put the paths in the commit itself:
    `git add -- <paths> && git commit -m "…" -- <paths>`. A bare
    `git commit` after `git add` takes whatever another session staged a
    moment before; the paths after `--` keep it out. In `git status`, a
    path of the store's track (the list under "What not to touch") is
    theirs: it is not a worker's breach, and it is never staged.

## The stages

**Stage 0. Make ready** (the runner, then sonnet at high and opus at high;
25 minutes).

- *The launch, first.* The runner checks that it is opus at high, that the
  six worktrees are among its working directories, and that a question is
  refused and not asked: it runs `rm proofs/.lake/scratch/run4-launch-check`
  (no such file). If the command is refused, the setting is on. If it is
  asked, or runs, the launch is wrong: the runner says so and stops.
- *The tree* (sonnet). `git status` is clean apart from
  `proofs/Softland/M1/Scratch.lean` and the store track's paths (rule 14),
  which other sessions may be writing; `lake build Machine` is green with
  run 3's counts. `R4/core-digest.md`, by `R3/tools/digest.py`.
- *The briefs* (opus, high; one session). `R4/briefs/`, one file each,
  made from `R3/briefs/` and this page: `COMMON.md` with rules 6, 7, 11 and
  13; one brief for each step below; `3-sections.md` with the line ranges
  of `proofs/LAWS.md` read again (the fifth pass moved them). Every brief
  has the same parts as in run 3. The runner reads `COMMON.md` and the
  table of sections, and passes the others by path.
- *The builds' lists* (the same session). `R4/builds-lists.md`: for each of
  B to F, the ledger rows it must follow, defaults among them (rule 8):
  K226 and K254 for the harness and E; K218, K228 and K258 for F; K222,
  K223, K284 and K285 for B.

**Stage 1. The core, edition 3.**

- *The cause map* (fable, xhigh; one session; 45 minutes; it writes one
  page). `R4/cause-map.md`. From `R3/next-edition.md`, the ledger's fault
  rows of run 3 that are the core's, the 39 `_false` theorems and their
  histories, the fifth pass, and K256 (a person holds one seat in a lane,
  law 18). For each cause:
  - what is wrong, in which definition, at which line of `Core.lean` or
    `LawsDefs.lean`;
  - the change, as the text of the new definition or a rule exact enough
    to write it from;
  - the laws it rests on, and what it must not open (the two causes named
    in rule 1 are read against every change that touches a lend, a draft
    lane or a hand);
  - which `_false` theorems it must turn, and which guards exist for it.

  For each of the 39: a cause of the core, or "the statement", with the
  restatement in one line. The order of mending. What is left out of this
  edition and why (the interpreters: K274, K278). A place where two laws
  pull apart is a row for the ledger, not a choice of the map's.
  - *The fifth pass in the model.* An act's id is already its makers' data
    (`ActId`, `.picked` and `.caused`, `Act.idOk`), with no hash in the
    model. An agent's id and an item's id are modelled the same way: an id
    that is what it was made from, so that two ids made from different
    things are never equal. The map says, for an item's id, whether `Id`
    stays as it is with a maker the judge checks, or becomes a structure:
    the one that turns fewer proofs. The bytes are brief A's. An act that
    names an item not hers and one that names an item not there get the
    same answer (law 59).
- *Red first* (opus, high; 30 minutes; beside the map).
  `proofs/Machine/Edition3Pairs.lean`: a `#guard` for each fault, saying
  what the law asks and failing on edition 2. The histories exist: in each
  `_false` theorem, in `LawsPairs/`, in `R3/check-neon-2.md`. Three guards
  for the fifth pass: a second person's record of an agent is refused; an
  item's id is made from its act and index; the two refusals are one. The
  reply lists each guard and that it was seen to fail.
- *The mend* (opus, max; 90 minutes). `Core.lean` and, where the map says
  so, `LawsDefs.lean`, cause by cause in the map's order, until every guard
  of `Edition3Pairs.lean` passes. The guards of `Edition2Pairs.lean`,
  `Pairs.lean` and `LawsPairs/` still pass, or a guard that a law now turns
  is changed and named. It touches no statement and no proof. Its report,
  `R4/mend-report.md`, lists each cause as closed or not, and **what the
  judge now reads that it did not**: every new field of `State`, `Item`,
  `Policy` and `Act`. An item it could not close in two tries goes, alone
  with its guard, to fable at xhigh for 30 minutes; one still open then is
  left out and written to `R4/next-edition.md`.
- *A reached state* (opus, high; 30 minutes; beside the readers).
  `proofs/Machine/Reached.lean`: the one definition, drawn from run 3's
  five, and the statements of its invariants (`NoOwnPart`,
  `shaped_reached`, the base's invariant, one seat for a person). Their
  proofs may come in stage 3.
- *The readers* (fable at high, 30 minutes; and neon at xhigh, one run;
  side by side; neither writes a file of the machine). Each is given the
  diff of `Core.lean` and `LawsDefs.lean` against `d7a609cc`, the cause
  map and the laws, and asks of each change: does it do what its law asks;
  does it open a road that was closed; is a cause on the map left
  standing. A break is checked in Lean in scratch, or marked as worked by
  hand. Reports `R4/core-read-fable.md` and `R4/core-read-neon.md`. A break
  checked in Lean goes back to the mender once, with a guard.
- *Freeze.* The runner builds `Machine.Core`, `Reached` and the pairs
  files, commits the four files of rule 2, and writes the commit's id at
  the top of `R4/START.md`.

**Stage 2. The pages follow** (opus, medium; 30 minutes; beside stage 3).
`proofs/MACHINE.md` and the words of
`src/proposal/waist1-machine-2026-12-15/statements.md` are brought in line
with the frozen core, from its diff.

**Stage 3. The statements, as one workflow** (at most 60 agents; at most
16 run at a time). The runner loads the `workflow-authoring` skill and
writes the script. Ten pipelines: the small sections go in pairs (S with J,
H with I, T with U). The pilot is the first step (the mend) of one
section, started alone, as in run 3 (E's mend, 5 minutes); the budgets of
the rest are set from it. Before the workflow starts, the runner counts
its agents at the worst case: every step of every pipeline, the contract
and D's parts. If that passes 60, D's six stuck statements and the older
75 run as subagents beside the workflow, not in it.

- *The contract* (opus, high; 60 minutes; started when the workflow
  starts). `proofs/Machine/Contract.lean` (rule 5), and the proofs of the
  invariants of `Reached.lean`. No prover starts before it is in.
- For each section:
  1. *Mend the statements* (opus, high; 25 minutes). Each statement is
     said of reached states unless its law speaks of every state. For each
     of the section's statements that LawsCheck lists as proved false: if
     the map says the core, the statement keeps its words; if it says the
     statement, it is said again as the map gives it. The fifth pass (the
     ids in B, E and F; the one refusal in B and U). The nine statement
     faults of run 3 (K251, K257, K259 to K262, K266, K288, K308). Each
     statement has a pair, and a `#guard` that its hypotheses can hold
     together. The reply names every statement whose text changed.
  2. *Break* (fable, high; 20 minutes). Only the statements step 1 named,
     and new ones. For each: it holds, the statement is weak, or the core
     is wrong, and whether that was checked in Lean. A break whose cause is
     on the map is not counted.
  3. *Mend once more* (a fresh opus session, high; 10 minutes), only for
     breaks checked in Lean. A disagreement in writing goes on the
     arbiter's list.
  4. *Prove* (sonnet at high first, 15 minutes and 80 tool rounds; then
     opus at high, 30 minutes, for what is left). Through `Contract.lean`
     where it can. A statement that is false of the frozen core gets its
     `_false` theorem and a line in `R4/next-edition.md` that names its
     cause, on the map or new. What is not closed is listed with where it
     stuck.
- *D's owner statements, in three parts,* and with them the six that
  run 3 left stuck (opus at max for those six, 45 minutes, given their
  reasons from `R3/lawscheck-report.md`; then fable at high once for what
  is still open). G's two stuck go to G's prover.
- *The older 75* (the ladder of step 4). The three voice statements are
  said of reached states.

  A sketch of the script, the runner's to change. `sections` comes in as
  `args`; the briefs carry everything else.

  ```js
  export const meta = {
    name: 'run4-statements',
    description: 'Run 4, stage 3: each section through mend, break, mend, prove',
    phases: [{ title: 'Contract' }, { title: 'Mend' }, { title: 'Break' },
             { title: 'Mend again' }, { title: 'Prove 1' }, { title: 'Prove 2' }],
  }
  const B = 'src/proposal/waist1-machine-2026-12-15/run-4/briefs'
  const brief = (f, s, more = '') => `Your whole brief is ${B}/${f}. Section: ${s}. ${more}`
  const R = { type: 'object', required: ['done', 'left'], properties: {
    done: { type: 'string' }, left: { type: 'array', items: { type: 'string' } },
    changed: { type: 'array', items: { type: 'string' } },
    checked: { type: 'array', items: { type: 'string' } } } }
  const contract = agent(`Your whole brief is ${B}/3-contract.md.`,
    { label: 'contract', phase: 'Contract', model: 'opus', effort: 'high' })
  return await pipeline(args.sections,
    s => agent(brief('3-section-mend.md', s),
      { label: `mend:${s}`, phase: 'Mend', model: 'opus', effort: 'high', schema: R }),
    (m, s) => (m?.changed || []).length
      ? agent(brief('3-section-break.md', s, `Read only: ${m.changed.join(', ')}.`),
          { label: `break:${s}`, phase: 'Break', model: 'fable', effort: 'high', schema: R })
      : { done: 'nothing changed', left: [], checked: [] },
    (b, s) => (b?.checked || []).length
      ? agent(brief('3-section-remend.md', s, `Breaks checked in Lean: ${b.checked.join(', ')}.`),
          { label: `remend:${s}`, phase: 'Mend again', model: 'opus', effort: 'high', schema: R })
      : b,
    async (_, s) => { await contract; return agent(brief('3-prove.md', s, 'Tier 1.'),
      { label: `prove1:${s}`, phase: 'Prove 1', model: 'sonnet', effort: 'high', schema: R }) },
    (p, s) => (p?.left || []).length
      ? agent(brief('3-prove.md', s, `Tier 2. Only: ${p.left.join(', ')}.`),
          { label: `prove2:${s}`, phase: 'Prove 2', model: 'opus', effort: 'high', schema: R })
      : p)
  ```

  No worker in the main tree stages or commits. When the workflow returns,
  the runner runs `lake build Machine` itself, has `LawsCheck.lean` brought
  up to date (sonnet, high), and commits each section's files by name.

**Stage 4. Neon once, and the arbiter.**

- *Neon* (xhigh, through agy; one run) over every section's file, with the
  cause map and LawsCheck's list (rule 6). Report `R4/check-neon-3.md`, a
  row for each statement in the two kinds of rule 7. If `agy usage` shows
  under 3% of Gemini's week, this run waits for the limit and the page says
  so.
- A break it checked in Lean goes back to its section for one mend and one
  proof, each in a fresh session. A disagreement in writing goes to the
  arbiter (fable, xhigh; one session; from one page), with those of
  stage 3.

**Stage 5. The harness and the builds** (opus, high; each in its own
worktree; beside stages 1 to 3 where a step does not need the frozen core).

- *Now, on edition 2's harness:* a cell's rows are compared as a set
  (K226), and F counts items started (K218). If the branches show that
  another session has made either, it is not made again.
- *Now:* every guard of `Edition2Pairs.lean`, and after the freeze of
  `Edition3Pairs.lean`, and the history of each `_false` theorem, become
  histories of the harness's sentence 8.
- *Now, and required:* the generated cases gain the base's record of whose
  agent an agent is (law 60), draft lanes and narrowings. Today the
  generator's policy (`pol0` in `proofs/compare/src/softland/compare/conform/gen.clj`,
  conformance worktree) holds no such record, no draft lane is ever made,
  and an agent appears only as a bare name (`:agent.9`, `:agent.10`); yet
  14 of the 37 lines of `R3/next-edition.md` name an agent or a draft
  lane. Both sides of the harness take the change: the case, and the
  machine's reading of it. Each build's sentence draws such cases, and
  their count is reported on its own.
- *After the freeze:* the harness is refreshed to the frozen core (by
  `git archive`, as in run 3), and each of B to F mends to it from its list
  (`R4/builds-lists.md`), done when its own sentence is green, which it
  runs itself. Then the whole step, sentences 8 and 9, run by the runner.
- If the branch `path2/act-door` holds brief A's build when this stage
  starts, the harness gains a sentence for it (the id's check, what was
  sent, a resend). If not, the page says that A's sentence is still to
  come. Nothing on that branch is changed. Its worktree is not among this
  run's working directories: read the branch from the main tree, with
  `git show path2/act-door:<path>`.

**Stage 6. Gate 2, and the page for Sid** (the runner; sonnet at high for
the page; 20 minutes).

- The runner runs `lake build Machine` and the harness, and reads the
  counts.
- *The forms, across the two tracks* (opus, high; read-only on the store
  track's page). Every field of `Act` that the frozen core reads, the new
  ones as `R4/mend-report.md` lists them, is held against the act form in
  `R4/shapes.md`. A field the stored act does not keep is a gap in gate
  line 3: by law 4 a second run of the gates judges from what the depot
  holds. If `R4/shapes.md` is not on `main` yet, the page says that this
  check waits for it.
- `R4/costs.md`, by `R3/tools/usage.py`, beside run 3's figures and the
  targets below.
- New points go into `R3/ledger.md` under "Run 4's rows", each with a
  mark, set only after `decision-sitting`'s tests and `design-pitfalls`'
  questions are run over the row.
- `R4/MORNING.md`, in at most 100 lines. `NOW.md` and `R3/ROADMAP.md` are
  brought up to date in place.

## What done is

Gate 2 is the line before act 1 is kept. This run reports its first three
lines, each from a command the runner ran itself.

1. **The machine.** `lake build Machine` is green on the frozen core, with
   both checks, and every guard of `Edition2Pairs.lean` and
   `Edition3Pairs.lean` passes. No statement is proved false of the core.
   Each stuck statement has its reason.
2. **The harness.** B to F: no difference from the machine, on the
   generated cases (those with agents, draft lanes or narrowings counted
   on their own) and on the histories of stage 5. The whole step differs
   only where a check is not built yet (the sign-in, a key's signature,
   the making of a lane), and those are counted.
3. **The forms.** A list, law by law: stated on the forms the core holds,
   or not statable, with the field that is missing; and every field of
   `Act` that the frozen core reads and the act form in `R4/shapes.md` does
   not keep (stage 6). Sid's yes on the forms reads this list.

Reported beside the gate, and not a line of it:

- The breakers' counts, in the two kinds of rule 7. "The statement is
  weak" at the last round is the number that holds the second person; its
  target is under 20%.
- Every fault of the core found after the freeze, each with the smallest
  history that shows it and whether one person and her agents can reach
  it. Whether such a fault holds act 1 is not settled; it is Sid's, and the
  page puts the list to him.

The fusion is not in this run. It is proved once, on the edition the store
is built from.

The run is measured against these, in `R4/costs.md`:

| | Run 3 | Target for run 4 |
|---|---:|---:|
| Fable output | 776,173 | under 500,000 (the map, the reader, the breakers, the arbiter) |
| Opus output | 2,164,810 | under 2,500,000 |
| Cache read, all Claude sessions | 357 million | under 200 million |
| The runner's own cache read | 114 million | under 30 million |
| Longest single worker session | 61 min | under 60 min, but for the core's mend (90) |
| Longest time a slot stood empty with work ready | 29 min | under 15 min |
| Clock, start to end | 2 h 57 min | under 5 h 30 min (the core's work is serial and comes first) |
| Statements found weak at the breaker's last round | 68%, both kinds mixed | under 20% |
| Statements proved false of the core | 39 | 0 |
| Gemini's week used | 1 point | two neon runs, read from `agy usage` before and after each |

The targets are a session's. A target that is missed is reported with the
reason, and is not a reason to cut a check.

## The runner

- It starts every worker of stages 0, 1, 2, 4, 5 and 6 as a subagent, with
  the model and effort its step names; stage 3 is the workflow; neon alone
  goes through agy.
- A brief is a file under `R4/briefs/`, and a session is started with one
  sentence that names it.
- At a return it does five things and no more: reads `git status` as
  rule 14 says, runs the judge itself, commits the files by name as rule
  14 says, appends a line to `R4/START.md`, starts whatever can now start.
- When a slot is free and something could start on what is on disk, it
  starts it.
- A session that has run one and a half times its budget is looked at; if
  it is waiting, it is told to stop and reply.
- It reads a report only to decide something, and then only the section it
  needs. It passes on no claim of a worker's as its own (rule 13).
- It writes to Sid only at the end, or when something stops the run.

## What comes to Sid

`R4/MORNING.md`, once, at the end: gate 2's three lines; the breakers'
counts in two kinds; the faults found after the freeze; the costs against
the targets; what is left for the next edition; and the points that are
his, by ledger id.

## What not to touch

- `proofs/LAWS.md` and `proofs/PASS-3.md`. This run writes no law and
  answers no question.
- `proofs/Fusion/`.
- Anything under `src-store/` on `main`; briefs A and H; the branches
  `path2/act-door` and `path2/module-probes` and their worktrees; the
  files under `R4/track-s/`, `R4/shapes.md`, `R4/builds/`,
  `R4/H-design.md` and `R4/review-fix-branches.md`. Other sessions write
  these while this run goes.
- The branches `fix/auth-before-first-act`, `fix/auth-and-deploy-readiness`
  and `fix/store-confirmed-bugs`.
- The older trees under `proofs/` that this page does not name.
- No merge into `main`, no `git merge` between build branches, no push. A
  worker in the main tree neither stages nor commits; the runner commits,
  files by name with the paths in the commit (rule 14), never `git add -A`
  and never `git add proofs/`. A builder commits only in its own worktree.
  No attribution line in a commit.
- Never read `src/app/server/env.clj` or a `.env` file. The shell is zsh.

## The judge

Lean, for the core, the statements and the contract. The harness, for the
builds. The readers and the breakers, for whether the core or a statement
says what its law says, and only where a claim is checked in Lean.
`proofs/LAWS.md`, for what a law says.
