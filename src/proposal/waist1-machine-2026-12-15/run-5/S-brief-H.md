Written on 16 December 2026, and made ready the same day after sitting 3 (`R5/sitting-3-answers.md`); not started.

Three sessions, one after the other, each fresh, each started by the launcher (`launch H1`, `launch H2 --wait`, `launch H3 --wait`): H1 opus at xhigh; H2 opus at xhigh (switched from fable on Sid's word of 16 December), with the `rama` and `rama-pitfalls` skills loaded before any Rama is read or written; H3 opus at xhigh. Each is sent `Read and execute src/proposal/waist1-machine-2026-12-15/run-5/S-brief-H.md, part H<n>`. Waits on: Sid's yes to `R4/H-design.md` with its note of 16 December; his number of tasks; builds A to G merged; A2's two parts done on `path2/act-door`. H2 and H3 each wait on the part before: the launcher starts one when the last commit on `path2/module` begins `H<n> done:`.

# Run 5 · The store's module on Rama

## The goal

Build what `R4/builds/H.md` says. It is your brief, whole: its goal,
its table of what Sid answered, the files you own, its seven steps, its
twenty-one sentences, what comes to Sid, what not to touch, the judge.
This page says only what has changed since it was written, and how the
build is cut into three parts. Paths are from
`/mnt/data/projects/Softland`; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent.

## What Sid decided

All of 16 December, sitting 3 (`R5/sitting-3-answers.md`; the laws'
sixth pass):

- **Yes to the design**, with `R5/H-design-note.md`, which stands
  where it and `R4/H-design.md` differ. Read it whole before step 0.
- **32 tasks**, as a setting of the launch and its default. The number
  is written nowhere in the module's code.
- **Readers of the base: road A.** The first build copies to every
  task only what a gate reads. The readers' copy is later
  (`R5/later.md`).
- **The base's first owner: road (b).** She sends the base's first
  acts herself, at deploy: her first key, unsigned, then her seat and
  the base's first owner state, signed. Until the base's policy holds a
  sign-in way, her acts in the base carry `:signed-in` with `:deploy`
  as its verifier. It is a lock that closes once: the gate takes it
  only in the base, only from the first owner, and only until the
  policy has ever held a sign-in way (laws 16, 23, 31, 56).
- **The lend rule of `fix/store-confirmed-bugs` is left out** (S4's
  named change N2). S4's N1 is carried.
- **A closed lane takes any voice** (law 20). **Only an owner gives to
  everyone**, under the caps of 26 to 28 November, entry 7 (law 24).
- **Builds A to G and the two fix branches are merged onto
  `path2/store`**, not onto `main`. Your worktree is made from it.

If one has no answer when you start, do the brief's step 0 and stop.

## What has changed since the brief was written

- **Where you work.** The worktree is made from the branch above, not
  always from `main`. The launcher makes it before H1 starts; if it is
  not among your working directories, stop and say so.
- **Brief A is built and changed.** `R4/builds/A-report.md` and
  `R5/A2-report.md` on `path2/act-door`. "Brief H's proofs that now
  fail, and why" lists every name your files use that is gone.
  `door/open` takes a function from a lane to the base point its task
  holds; the answer by act id takes the lane and the act id. The door's
  Rama calls are held by no proof: yours hold them, through `door.clj`.
- **The review's list for H.** `R4/night/act-door-review.md`, "For
  brief H and for the core": the stray test before the record of ids; a
  gate that takes the digest again pays what the door paid; the
  ceilings as numbers of the rules edition; whether an exact cover is
  used up; a voice act stands on one ownership; the base holds several
  sign-in ways, each ended by name; the caps on what everyone holds.
- **The store mends.** `R4/review-fix-branches.md`, "Which brief
  carries each mend": mends 2 to 4 are in files you write again, and
  must not be lost. S4's named change N1 (refuse a change in place of a
  permission that does not stand) is built here, with its check.
- **The sign-in.** `R4/night/sign-in.md`: its check is a stand-in in
  the harness, and the module's step takes its place (sentence 8). The
  sign-in way is read at the act's judging point, as the frozen core
  reads it, not at its base point.
- **The memory outside the heap.** `R4/night/two-nodes.md`: with 13
  tables, 32 tasks need `worker.max.direct.memory.size` raised, given
  with `--configOverrides` at the launch and again at every update,
  since an update does not inherit it. It cannot be raised through
  `worker.child.opts`. The same page answers open question 11.
- **Four sentences more**, from `R5/faults-before-act-1.md`: a red
  case under sentence 6, an act whose id was made for another lane; a
  making act whose lane id is not the hash of its maker and its pick is
  refused; a cover of one exact act is used up by the act it lets
  through; a voice that names no ownership of hers is refused
  (`R5/V-report.md`, its third check). Each is shown red once, as the
  others.
- **Where a build of B to F differs from these answers** (build C on a
  voice in a closed lane, if it sorts a voice by what it is for), the
  join holds the answer and the difference is a line for that build's
  file, in your report.
- **The machine.** Edition 4 may be frozen while you build. Your join
  takes B, C and F as they are on your branch; it follows no edition
  of its own.

## The three parts

- **H1** (opus, xhigh): the brief's step 0 and step 2, the seam and
  the join, pure. Its judge runs: brief G's harness on your step
  (sentence 15). It also runs the harness's sentence for the act door
  at A's last commit, after the one change `R5/A2-report.md` names
  ("The harness": `a_door.clj` reads a var that A2 removed), made in
  your own worktree.
- **H2** (opus, xhigh): steps 3, 4, 5 and 7: the tables, the two
  gates, the door's read, the second run. Sentences 1 to 8, 11 to 14,
  16 to 21.
- **H3** (opus, xhigh): step 6, the read path (sentences 9 and 10),
  the READMEs and `src-store/MODEL.md`, and every proof of the store
  passing.

Each part starts by reading the report of the part before and running
its proofs again; if one fails, it stops and says so. Each ends with
its section of `R4/builds/H-report.md` committed on the branch, in a
commit whose message begins `H<n> done:`.

## What done is

- For each part: its sentences `PASSED`, each shown red once; its
  section of the report, with every change beyond the brief and every
  choice it makes for someone who uses Softland.
- A session does not judge its own build. Each part is read, before
  act 1, by a fresh session of another model (`R3/ROADMAP.md`, the cut
  of 16 December); each last reply says so.
- Your last reply, in at most 15 lines, as the brief says.

## What not to touch

- `path2/act-door`, `path2/callers` and the worktrees of builds B to G:
  a change one of them needs is a line of your report. `proofs/Machine`
  and the core: the machine's run works there.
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
