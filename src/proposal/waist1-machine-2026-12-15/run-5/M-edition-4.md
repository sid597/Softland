Written on 16 December 2026, and made ready the same day after sitting 3 (`R5/sitting-3-answers.md`); not started. Since the cut of 16 December (`R3/ROADMAP.md`, "16 December: the gate cut in two") this run holds nothing on act 1's road: its targets are the line before the second person.

Runner: opus, high. Workers: the model and effort each step names. Two runners, each started by the launcher: `launch M1`, then `launch M2 --wait`. M1's line: `Read and execute src/proposal/waist1-machine-2026-12-15/run-5/M-edition-4.md, stages 0 and 1.` M2's line: `Read and execute …/run-5/M-edition-4.md, stages 2 to 6. Use a workflow for stage 3, up to 60 agents.` Waits on: Sid's answers on the base's first owner and on K318, written into `proofs/LAWS.md` (its sixth pass). Runs beside run 5's store sessions.

# The core's fourth edition

## The goal

Run 4 froze edition 3 at `af839ec6`. Of the laws' 121 statements, 95
are proved, 10 are proved false and 16 are stuck; of the older 75, 53
are proved. This run makes edition 4, so that at its end:

- no statement is proved false of the core;
- the base's first acts are judged: the core no longer starts the base
  from a state that is given (`State.base3`);
- every stuck statement is proved, or has a reason other than "ran out
  of memory or time";
- the older 75 are back to 64 proved or more;
- builds B to F and the act door agree with the machine, under the
  table the statements are proved of.

## How this page is read

This run is run 4 again, one edition on. Read `R4/OPENER.md` whole. Its
rules 1 to 14, its stages 0 to 6, "The runner", "What not to touch" and
"The judge" hold here, with `R5` for `R4`, edition 4 for edition 3,
`Edition4Pairs.lean` for `Edition3Pairs.lean`, and `af839ec6` for
`d7a609cc`. Where this page differs, this page stands. `R3`, `R4`,
`R5` are `src/proposal/waist1-machine-2026-12-15/run-3`, `run-4`,
`run-5`, from `/mnt/data/projects/Softland`.

## What Sid decided for this run

All of 16 December, sitting 3 (`R5/sitting-3-answers.md`; the laws'
sixth pass):

- **The base's first owner: road (b)** (laws 16, 23, 31, 56). She sends
  the base's first acts herself, at deploy: her first key, unsigned,
  then her seat and the base's first owner state, signed with that key.
  Until the base's policy holds a sign-in way, her acts in the base
  carry a sign-in outcome that names the deploy in place of a sign-in
  way. It is a lock that closes once: taken only in the base, only
  from the first owner, and only until the policy has ever held a
  sign-in way. `:system` sends nothing.
- **K318: the person whose agent it is** is the writer of bytes that an
  agent uploads (law 47). A run's bytes stay with the person at the
  root of its lend.
- **A voice in a closed lane is taken** (law 20). A voice by itself
  changes nothing; the act it is for is what is judged. K341's
  statement is said again, and the core no longer sorts a voice by what
  it is for. A closed lane also takes the narrowing of a permission
  (K321).
- **`:based-on`** is per act, outside the content, and a map from an id
  to a whole number (law 39; K348).
- **Giving to everyone** is apart from the right to give: until a
  permission can carry it, only an owner gives to everyone (law 24).
  The core has no party that is everyone; the cause map says how it
  gains one.
- **A session's lines, each for the cause map:** a cover of one exact
  act is used up by the act it lets through (26 to 28 November,
  entry 1); the runner's three picks of run 4 (`R4/MORNING.md`,
  section 8) stand.
- 16 December: a fault found after the freeze holds act 1 only if one
  person and her agents reach it and it wrongly takes an act or touches
  a stored form (`R3/ROADMAP.md`, the cut).

His words are in the last section of `proofs/LAWS.md`. If it holds no
answer for the first two, stop at stage 0 and say so.

## What exists, beyond run 4's list

- `R5/sitting-3-answers.md`, "For the core's fourth edition", and
  `R5/faults-before-act-1.md`: which of run 4's faults hold act 1 and
  where each mend goes. None of them waits on this run.
- `R4/next-edition.md`: the 27 lines of changes the frozen core needs.
- `R3/ledger.md`, "Run 4's rows" (K316 to K350), each with its mark.
- `R4/lawscheck-report.md`: the 10 proved false, and each stuck
  statement with its reason. `R4/older-report.md`: the older 22.
  `R4/arbiter.md`: K349.
- `R4/cause-map.md` and `R4/mend-report.md`: edition 3's causes, and
  what its judge reads.
- `proofs/Machine/Contract.lean`, `Reached.lean`, `NextAct.lean`.
- `R4/forms.md` and `R4/night/act-door-review.md` ("What the judge
  reads"; "For brief H and for the core"): what the core reads that the
  stored act does not keep, and three lines for this edition.
- `R4/night/sign-in.md`: the sign-in check in the harness, and what
  holding the builds under `Table.v5` takes.
- `R4/costs.md`, "Why each missed target was missed".
- `R4/briefs/`: this run's briefs are made from them. `R4/tools/`,
  `R3/tools/usage.py`.
- Neon: read `agy usage` first. Gemini's week began again on
  17 December, 15:01 IST.

## What changes from run 4's way

Each is from `R4/costs.md`. Each names what the run records.

1. **Two runners.** Run 4's runner was one session of 282 minutes whose
   context only grew: 92.6 million cached tokens against a target of
   30. M1 does stages 0 and 1 and ends at the freeze. M2 is a fresh
   session: the launcher starts it when the freeze's commit id stands
   at the top of `R5/START.md`, and it works from that file. *Recorded:
   each runner's cache read and turns.*
2. **The contract before the freeze.** The ten statements proved false
   in run 4 were found by provers after the freeze. Before this freeze,
   `Contract.lean` and the invariants of `Reached.lean` are proved
   again on the mended core, and the ten are tried against it (sonnet,
   high, 15 minutes each). What fails goes back to the mender once.
   *Recorded: what this found, and what was still found after.*
3. **Only what changed.** A section goes through mend, break, mend and
   prove only if the map names it or its statements' text changes. A
   section whose proofs only stopped building is proved again through
   the contract and is not read by a breaker. *Recorded: how many
   sections took each road.*
4. **Two rounds for a build.** Run 4's stage 5 took 29 sessions and
   seven harness rounds. Each of B to F gets two rounds against the
   frozen core. What a third would mend is a line on the page.
   *Recorded: rounds for each build.*
5. **No empty slot while neon runs.** The stuck statements' tier runs
   beside neon's check, not after it.
6. **A proof that ran out of memory is not tried the same way.** Eleven
   of the older proofs and one `_false` theorem died by evaluation
   (`decide +kernel`, exit 137). Such a statement is proved through the
   contract or an invariant, or is listed with what it needs.
7. **One table.** The statements are said of `Table.v5` and the builds
   were held under `Table.v3`. After the freeze the builds are held
   under the table the statements are proved of, through A's door.
8. **The forms against the act as built.** Stage 6 holds the core's
   `Act` against `path2/act-door`'s `act.clj`, not only against
   `R4/shapes.md`.

## The stages, where they differ

**Stage 1 (M1).**
- *The cause map* (fable, xhigh; one session; 30 minutes):
  `R5/cause-map.md`, from the 27 lines, run 4's rows, the 10 `_false`
  theorems, his answers above, and the forms' gap and differences. For
  the base's first acts: the acts, who sends each, and which law lets
  her. The table gains the two kinds F holds and the machine lacks
  (K217).
- *Red first* (opus, high): `Edition4Pairs.lean`, a guard for each
  cause, seen to fail on edition 3.
- *The mend* (opus, max; 60 minutes), then *the readers* (fable at
  high; neon at xhigh, one run), then change 2.
- *Freeze*: one commit of `Core.lean`, `LawsDefs.lean`, `Reached.lean`,
  `Contract.lean`, `NextAct.lean` and `Edition4Pairs.lean`. M1 then
  commits `R5/START.md` on `main` with `Frozen: <that commit's id>` as
  its first line: the launcher starts M2 on that line.

**Stage 3 (M2).** As run 4, by change 3. The four statements whose
mend is the statement's (K337, K339, K342, K343) are said again as the
map gives them.

**Stage 5 (M2).** The harness is brought to the frozen core. Then
change 7, then each build's two rounds, then the whole step.

**Stage 6 (M2).** The machine's line and the harness's, each from a
command the runner ran. `R5/costs.md`. New points into `R3/ledger.md`
under "Run 5's rows". `R5/M-MORNING.md` in at most 100 lines. `NOW.md`
and `R3/ROADMAP.md` brought up to date in place.

## What done is

As run 4's lines of the machine and the harness, on edition 4, and
measured against:

| | Run 4 | Target |
|---|---:|---:|
| Statements proved false of the core | 10 | 0 |
| Stuck, of the laws' statements | 16 | under 8 |
| The older 75, proved | 53 | 64 or more |
| Fable output | 1,086,468 | under 600,000 |
| Opus output | 3,439,759 | under 2,500,000 |
| Cache read, all Claude sessions | 540 million | under 350 million |
| Each runner's own cache read | 92.6 million | under 40 million |
| Longest empty slot with work ready | 35 min | under 15 min |
| Weak at the breaker's last round | 18% | under 20% |

The targets are a session's. A target that is missed is reported with
its reason, and is not a reason to cut a check.

## What comes to Sid

`R5/M-MORNING.md`, once, at the end: the two lines; the breakers'
counts in two kinds; every fault found after the freeze with whether
one person and her agents reach it and whether it wrongly takes an act
or touches a stored form; the costs; what is left for an edition 5; and
the points that are his, by ledger id.

## What not to touch

- `path2/act-door`, `path2/module` and `path2/callers`, and their
  worktrees: run 5's store sessions work there. The builds B to F are
  touched only in their two rounds, each in its own worktree.
- `proofs/LAWS.md` and `proofs/PASS-3.md`: no session writes a law or
  answers a question. No "Decisions of …" section of
  `src-store/README.md`.
- The files, branches and worktrees of every other session. A change
  that another session's file needs is reported, not made.
- Other sessions commit on `main` while you work. Before a commit
  there read `git log --oneline -3` and `git status --short`, and put
  your path in the commit itself: `git add -- <path> && git commit -m
  "…" -- <path>`. No push, no merge, no attribution line of any kind.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git
  reset`, `git clean`, `git branch -d` or `-D`, `git stash drop` or
  `clear`. Sid's settings ask about each, and this session refuses what
  they would ask, so such a command stops your step. A scratch file is
  left or written over. Nothing you want kept goes under `/tmp`.
- The shell is zsh: an unquoted variable is not split into words. A
  proof that needs a cluster runs behind the one lock, with `flock`:
  `src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
  Edit no source while a sequence of proofs still has one to start.
  Never open a file under a `runs/` folder whose name begins `raw-`.
  Never read `src/app/server/env.clj` or a `.env` file; name an
  environment symbol, never its value.
