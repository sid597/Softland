Written on 17 December 2026, after `C1b done:` (`216d9454` on `path2/callers`). A review of `C1b` by a session of another model, started now so that what it finds goes into `C2`'s prompt before `C2` starts.

Run on a model other than `opus`, in one session, with no subagent. Work only in a scratch copy under `/mnt/data/projects/research/softland/reviews/rc1b/`. Change nothing in `/mnt/data/projects/Softland` or in any worktree.

# RC1b · Break C1b (`39c24bbb..216d9454`)

## The goal

`C1b` mended what the first review (`RC1`) broke in the callers, where
the mend needed nothing from the store's module: the wire's scan of a
frame, the command line's retract and its journal, two sends of the
runtime, and one test of Auth. Try to break the mend. A review's job is
to break the change, not to confirm it
(`.claude/skills/staff-product-architect.md`).

Two kinds of break count the same: something hostile that still gets
through, and something lawful that is now refused. The second kind is
the likelier one in a mend that added refusals.

Paths are from `/mnt/data/projects/Softland`; `R5` is
`src/proposal/waist1-machine-2026-12-15/run-5`.

## What exists

- The diff: `git diff 39c24bbb..216d9454`, 14 files, in four commits by
  concern (`42245f1f` the wire, `3cd70f23` the command line, `3564eb22`
  the runtime, `75591e3b` Auth).
- `C1b`'s own account: `R5/callers-report.md` at `216d9454`, the
  section "C1b: mend of H3-independent RC1 breaks". Its prompt:
  `R5/C1b-callers-mend.md` on `main`.
- `RC1`'s scratch copy and scripts, at C1's commit:
  `/mnt/data/projects/research/softland/reviews/rc1/`.
- `proofs/LAWS.md`, laws 38, 49 and 54. The door's ceilings:
  `src-store/softland/store/door/ceilings.clj`.

## Already known (do not spend time finding these again)

- **A set or a map whose members share one hash** costs the reader time
  that grows with the square of their count. `C1b` found it, measured
  it and left it open in its report. If you see where a bound on it
  belongs, say so in one paragraph.
- **The count of small tokens has no bound.** A frame of many short
  numbers costs time in proportion to its bytes. Sid left it so on
  17 December.
- **Left for `C2`**, by `C1b`'s prompt: `based-on-of`, the reading of
  `:held` in the command line and `http.clj`, `--part` on reads,
  `give!`, `sign-in/born?`, what `:signed-in` is given, the pick that
  Auth keeps, agents' ids (law 60), `setup` and `serve`, `run end`, and
  the runtime's cluster proofs.
- `src-server` does not compile on this branch.

## Setup

```bash
mkdir -p /mnt/data/projects/research/softland/reviews/rc1b
git -C /mnt/data/projects/Softland archive 216d9454 | tar -x -C /mnt/data/projects/research/softland/reviews/rc1b
```

The runtime's pure proof needs the store's module. Take it from a
scratch copy of `b19682b1`, never from
`/mnt/data/projects/Softland-path2-module`: a session is editing that
folder now, and a JVM would load half-written source.

```bash
mkdir -p /mnt/data/projects/research/softland/reviews/rc1b-store
git -C /mnt/data/projects/Softland archive b19682b1 src-store | tar -x -C /mnt/data/projects/research/softland/reviews/rc1b-store
```

`R5/C-callers.md` on `main` shows the `-Sdeps` that puts another
`src-store` on the `:runtime` alias; point it at the copy above.

## Where to look first

These are leads, not the boundary of the review.

1. **The scan against the reader** (`src-wire/softland/wire/frame.clj`,
   written again, 351 lines changed). The scan must end each token
   where `clojure.edn`'s reader does.
   - A text the scan passes and the reader then spends more than its
     bytes' worth of time on.
   - A text the store's form allows and the scan now refuses: an id or
     a keyword that holds digits, `#` or `/`; a number the door takes
     (256 bits, any radix it allows, a decimal with an exponent) whose
     text is over 300 characters or looks like a ratio; tagged values;
     characters; `##Inf`; comments and discards, nested.
   - The proof holds the scan to the reader on 3,000 random texts. What
     can its generator not make?
   - What the scan itself costs on the largest frame.
2. **The journal of `send`** (`src-command/softland/command/main.clj`).
   An act sent again after a crash must be the same act: the same pick
   and the same content.
   - A value that prints to a text which reads back as another value,
     or does not read back. `C1b` found one such class (a number of 296
     hex digits) and closed it by reading the journal's text back. Is
     any left?
   - A stop of the program at each point between the write, the force,
     the move and the force of the directory: what is on disk, and what
     the next run does with it.
   - A lawful journal or file that is now refused.
3. **The two sends** (`src-runtime/softland/runtime/seam.clj`).
   - `send-her-making` takes only the exact act that `acts/making`
     builds. Can a different act be made equal to it, or the right act
     be refused (a UUID in another case, another type of the same
     value)?
   - `send-all-now`: a series that is empty, that repeats an act, or
     whose act the door refuses in the middle. What is appended, and
     does the answer say so truly?
4. **The retract** and `words/check`. `write e k nil` now sends
   `{:is :hide}`: what of `false`, an empty text, the text `"nil"`? Does
   `words/check` now refuse a lawful `:send-all`?
5. **The proofs.** A test that passes whatever the code does; a "red"
   that was red for another reason than the one it names.

## Rules and what to give back

- Mark each break `[run]`, with the command, the script's path under
  `reviews/rc1b/` and what it printed, or `[read]`, with file and line.
  Keep every script, so that the mend can be checked by running them
  again.
- A run that starts a cluster goes behind the one lock:
  `flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock …`
- Change nothing in `/mnt/data/projects/Softland` or in a worktree.
  Never read `src/app/server/env.clj` or a `.env` file.
- Your last reply, and a copy of it at
  `/mnt/data/projects/research/softland/reviews/rc1b/RC1b-report.md`:
  1. the verdict: merge, merge after named changes, or do not merge;
  2. the breaks, worst first, each with its mark, file and line, how it
     works and how to see it;
  3. what held;
  4. the lines to add to `C2`'s prompt;
  5. what you ran, what you read, and what you did not check.
