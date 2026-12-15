Model opus, effort high. Start it with its launcher: `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-4/track-s/launch S1` (`launch S1 --print` shows the command and starts nothing). The launcher starts Claude Code in auto mode, with settings for this session alone that refuse a question nobody answers (`denyInsteadOfPrompting`), and sends the line `Read and execute src/proposal/waist1-machine-2026-12-15/run-4/track-s/S1-shapes-and-brief-A.md`. It waits on nothing. It runs beside run 4 and beside S3 and S4. S2 waits on it.

# S1 · The stored forms as fixed, and brief A written again

## The goal

Two pages, so that the act and its door can be built (S2):

1. `R4/shapes.md`: every stored form of the store, as it now stands on
   Sid's answers, on one page.
2. `R4/builds/A.md`: brief A, written again from that page and from the
   laws at their fifth pass.

Paths are from `/mnt/data/projects/Softland`. `R2`, `R3` and `R4` are
`src/proposal/waist1-machine-2026-12-15/run-2`, `run-3` and `run-4`.

## Why now

`R2/shapes.md` was written on 15 December at 03:45, before Sid's second
sitting. It lists eleven forms as open and holds none of his answers.
Since then he answered every stored form that is on the road to the first
kept act. Sid decided on 15 December that the store is built beside the
machine's mend and not after it; what holds the first kept act is gate 2
(`R3/ROADMAP.md`). Brief A changes forms that are kept for good, so it
builds only what he answered.

## What exists

- `R2/shapes.md` (899 lines): every stored shape in sixteen sections;
  section 16 lists what was open.
- His answers:
  - `R3/sitting-2-answers.md`: Q1 (an act names the ids it stands on), Q2
    (four kinds of place, one field), Q5 (whose agent an agent is: a fact
    of the base, not a lend), Q9 (the act id's bytes; what the digest
    covers), Q10 (the signature), Q11 (six stored forms, rows 3, 4 and 5
    turned), Q16 line 5 (a lane's id).
  - `R3/replies-after-run-3.md`: R1 (an agent's id), R2 (an item's id; the
    one refusal), and a session's note for brief A on the kind of id
    inside the hash.
  - `proofs/LAWS.md`, fifth pass, whole. It is the authority. Its last
    three sections map each answer to its laws and say which lines are a
    session's.
- `R3/ledger.md`, rows K034 to K056, K161 and K216: each open form of
  `R2/shapes.md` with its mark and the answer that closed it.
- `R2/builds/A.md` (291 lines): brief A as written for the third pass. Its
  table "What Sid has to have answered" is out of date in at least five
  rows: whose agent an agent is; the edition of the list of fields (Q11
  row 6: number 1, made again); the ids of a lane, an agent and an item;
  what an act stands on; the fifth stamp of the door (law 5).
- `src/proposal/waist1-machine-2026-12-15/audit-act-door.md`: what
  `act.clj` and the door do today.
- `proofs/Machine/Core.lean`, edition 2, frozen at `d7a609cc`: the core's
  `Act` and its ids, for the table of fields below. Read it; change
  nothing under `proofs/`.
- `R3/next-edition.md`: the lines that bear on a form (the digest's type;
  what the digest covers, `:based-on` among it; a resend signed with
  another key; the lane inside a picked id). They are the core's to mend;
  here they say where a form's wording must be exact.
- The store's own pages: `src-store/CLAUDE.md`, `src-store/README.md`.

## The work

**`R4/shapes.md`.** For each stored form:

- the form itself, field by field, as far as it is fixed;
- the law or laws that hold it;
- the answer that fixed it, by its id (answer n, Q n, R n), not retold;
- which brief builds it (A or H);
- for the act: which field of the core's `Act` each stored field carries;
- every law that speaks of the form, and whether that law can be stated on
  the form as written. A law that cannot is a finding, listed at the top.

At the top, four short lists:

- **Forms with no answer that the first kept act needs.** None is
  expected. If there is one, stop after this page and bring it to Sid with
  the roads and your position. Do not pick for him.
- **Forms that wait by their nature:** what the core stamps as a cause
  (with the interpreters), where bytes beside the line are stored (no
  upload before act 1), the number of tasks (brief H measures it and Sid
  is shown one number).
- **A session's lines inside a form,** each his to stop: for one, that
  the hash of an id takes the kind of id as an input, so that an id of one
  kind is never an id of another (a lane's and an agent's take the same
  two inputs).
- **Fields the judge reads that the stored act does not keep:** each field
  of the core's `Act` (edition 2) that no stored field carries. None is
  expected. Run 4 holds edition 3's new fields against the same table (its
  stage 6): by law 4 a second run of the gates judges from what the depot
  holds.

Leave `R2/shapes.md` as it is but for one line at its top that points to
the new page.

**`R4/builds/A.md`.** Brief A again, in the parts `R2/builds/A.md` has: the
goal, what Sid has answered (now a table of answers, with nothing
waiting), what exists, the work, what done is, the judge, what not to
touch. Changes to carry:

- It builds on the branch `fix/store-confirmed-bugs` (`e2aec3b8`), which
  is not merged: that branch changes four of A's source files and both of
  its proofs, and `main` has no commit under `src-store/` or `test-store/`
  since the branch left it. The worktree is made from that branch (S2 says
  how). The branch's three session rules are still Sid's to turn; S4
  reviews it.
- Model opus, effort xhigh (it was max). One session.
- A's own sentences are its judge. The harness's sentence for A is added
  by run 4 when it finds the branch; A does not touch the conformance
  worktree.

## What done is

- `R4/shapes.md` and `R4/builds/A.md` exist and are committed on `main`,
  each by its path, with the one line added to `R2/shapes.md`.
- Your last reply: whether any form on the road to act 1 has no answer;
  the laws that cannot be stated on a form, if any; the fields of the
  core's `Act` that the stored act does not keep, if any; what changed in
  brief A against run 2's.

## What not to touch

- `proofs/LAWS.md`; anything under `src-store/`; the Lean under `proofs/`.
- `NOW.md` and `R3/ROADMAP.md`: other sessions write those. Your reply
  carries your result.
- The files of run 4's runner under `R4/` (`START.md`, `briefs/`,
  `sections/`, `cause-map.md` and the like).
- Other sessions commit on `main` while you work. Before each commit read
  `git log --oneline -3` and `git status --short`, and put your paths in
  the commit itself: `git add -- <paths> && git commit -m "…" -- <paths>`.
  A bare `git commit` after `git add` takes whatever another session
  staged a moment before. No push, no merge, no attribution line.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`,
  `git clean`, `git branch -d` or `-D`, `git stash drop` or `clear`. Sid's
  settings ask about each, and this session refuses what they would ask,
  so such a command stops your step. A scratch file is left or written
  over.
- Never read `src/app/server/env.clj` or a `.env` file.
