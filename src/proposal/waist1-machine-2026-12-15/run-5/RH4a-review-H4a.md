Written on 17 December 2026, after `H4a done:` (`1546126a` on `path2/module`). A review of `H4a` by a session of another model, started while `H4b` builds, so that what it finds can still go into the store's mend.

Run on a model other than `opus`, in one session, with no subagent. Work only in a scratch copy under `/mnt/data/projects/research/softland/reviews/rh4a/`. Change nothing in `/mnt/data/projects/Softland` or in any worktree.

# RH4a · Break H4a (`b19682b1..1546126a`)

## The goal

`H4a` did three things to the store's judge: it made the harness against
the Lean draw the shapes it had left out, it mended the breaks of the
first review (`RH1`) that were still open, and it added two rules that
the Lean does not have. Try to break each. A review's job is to break
the change, not to confirm it
(`.claude/skills/staff-product-architect.md`).

The two new rules decide what the base takes for good, so they come
first. For each, two kinds of break count the same: a road around the
rule, and a lawful act that the rule now refuses.

Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

## What exists

- The diff: `git diff b19682b1..1546126a`, 14 files. In the store:
  `gate/{join,join_forms,seam,stands,voices}.clj`. In the proofs:
  `step_conform.clj`, `step_draw.clj`, `seam_proof.clj`,
  `stands_proof.clj`, `voices_proof.clj`, `read_path_pure_proof.clj`,
  the pinned fixture `editions/edition_1.edn`. One file of the comparer
  outside the store, `conform/text.clj`.
- `H4a`'s own account: `R4/builds/H-report.md` at `1546126a`, the
  section "H4a". Its prompt: `R5/H4a-store-mend-judge.md` on `main`.
  Its kept output: `/mnt/data/projects/research/softland/path2-module/h4a/`.
- What Sid said: `R5/H-design-note.md` on `main`, the addenda of
  17 December. The laws: `proofs/LAWS.md`, laws 16 to 18, 21, 23 to 29,
  32, 53 to 56. The Lean: `proofs/Machine/Core.lean`.
- The first review's scripts, and what they print at each commit since:
  `/mnt/data/projects/research/softland/reviews/rh1/rh1_attack.clj` and
  `rh1_attack2.clj`; outputs under `reviews/rh1-at-h2/`,
  `rh1-at-h3/` and `rh1-at-h4a/`.
- The harness against the Lean needs the Lean's program, which git does
  not hold. One is built at
  `/mnt/data/projects/Softland-path2-module/proofs/.lake/build/bin/machine`.
  Copy it into your scratch copy; do not run anything inside that
  worktree, where `H4b` is writing.

## Already known (do not spend time finding these again)

- What the two other reviews found, which `H4b` and `H4c` mend:
  `/mnt/data/projects/research/softland/reviews/rh2-b19682b1/RH2-report.md`
  and `reviews/rh3/RH3-report.md`. If `H4a` made one of them worse,
  that is a finding.
- A thing of a wrong form holds no act id (`RH1` 9): accepted for
  act 1.
- Between the base's first key and its first seat, that key can still
  be ended. `H4a` reported it and `H4b` closes it.
- A policy that sets the longest chain of lends above 16 is taken and
  16 is in force.
- An agent cannot speak with a voice lent to it: the store refuses
  where the Lean takes.

## Setup

```bash
mkdir -p /mnt/data/projects/research/softland/reviews/rh4a
git -C /mnt/data/projects/Softland archive 1546126a | tar -x -C /mnt/data/projects/research/softland/reviews/rh4a
```

## Where to look first

These are leads, not the boundary of the review.

1. **The rule that keeps the base signed** (`:keep-base-signed-T?`):
   an act of the base is refused when the owners left with a live key
   weigh less than T.
   - Another road to a base that nobody can act in: a removal by
     silence; an owner state that raises T or changes how voices are
     counted; a key ended by the owners by T and not by its person; two
     acts that each pass and together do not; the order of facts in one
     act.
   - A lawful act now refused: a key replaced by adding one and ending
     the other, in one act and in two; an owner who leaves; a base
     where signatures were never on.
   - What the rule costs in reads on a base with many owners.
2. **The rule for who has signed in**
   (`:live-way-counts-as-signed-in?`): the sender of an act that came
   through a live sign-in way counts as signed in.
   - Does it reach anyone it should not: an agent, a run, `:system`; a
     person named in the act who is not its sender; a way that ended
     between the door's stamp and the judging point; an act of the
     deploy after the lock has closed?
   - The mark the first owner gets at deploy: can anyone else get it?
3. **Both rules are off in the comparison with the Lean.** `H4a` ran
   each alone beside the machine's inputs and reports that every
   difference is at an act the rule is about. Is `triggers` in
   `step_conform.clj` a fair reading of "about", or does it take in too
   much?
4. **What the harness now leaves out.** `H4a` names three kinds of
   history that it counts as not expressible, and asks that they be
   read first: `row-beside-another-right?`, `lane-of-another-maker?`
   and `:refused-at-the-door`. Can a real difference hide in one? Was
   any difference made to vanish by the change in `conform/text.clj`?
5. **The mended breaks.** Narrowings folded in their order and by the
   Lean's `Right.meet`: more than two in one act; a narrowing and its
   permission's end in one act; a narrowing of a lend whose lender is
   narrowed later; one exact act named by two permissions. The removal
   by silence that starts one item. The voice that outlives its owner
   state: "the store fills that only with an ownership of the sender's
   own that the act names" is narrower than the Lean's rule; find a
   history where the two differ.
6. **The proofs.** A sentence that passes whatever the code does; a red
   that was red for another reason than the one it names. The pinned
   fixture changed by two lines: what moved.

## Rules and what to give back

- Mark each break `[run]`, with the command, the script's path under
  `reviews/rh4a/` and what it printed, or `[read]`, with file and line.
  Keep every script, so that the mend can be checked by running them
  again.
- A run that starts a cluster goes behind the one lock:
  `flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock …`
- Change nothing in `/mnt/data/projects/Softland` or in a worktree.
  Never read `src/app/server/env.clj` or a `.env` file.
- Your last reply, and a copy of it at
  `/mnt/data/projects/research/softland/reviews/rh4a/RH4a-report.md`:
  1. the verdict: merge, merge after named changes, or do not merge;
  2. the breaks, worst first, each with its mark, file and line, how it
     works and how to see it;
  3. what held;
  4. the lines to add to the store's mend;
  5. what you ran, what you read, and what you did not check.
