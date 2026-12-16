Model opus, effort xhigh. Two parts, each a fresh session started by its launcher: `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-5/launch A2a` (part 1, waits on nothing) and `launch A2b` (part 2; `launch A2b --wait` waits in its terminal, with no session open, until it can start). `--print` after either shows the command and starts nothing. The launcher starts Claude Code in auto mode, with the act door's worktree among its working directories and with settings for this session alone that refuse a question nobody answers (`denyInsteadOfPrompting`), and sends the line `Read and execute src/proposal/waist1-machine-2026-12-15/run-5/A2-act-door-changes.md, part 1` (or `part 2`). Part 2 waits on two things: `R5/sitting-3-answers.md` committed on `main`, and a last commit on `path2/act-door` whose message begins `A2 part 1 done:`.

# A2 · The review's changes to the act and its door

## The goal

`path2/act-door` holds brief A's build: the act's form, its ids and
digests, and the door. A review broke it in eight places
(`R4/night/act-door-review.md`: "ready for H to build on after the named
changes"). Make those changes, so that brief H can build on the branch
and Sid can merge it. What the branch accepts is kept for good from the
first kept act on, so each change is shown red before it is made, and
part 2 builds Sid's answers and nothing he has not answered.

Paths are from `/mnt/data/projects/Softland`; `R3`, `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-3`, `run-4` and `run-5`.

Work in this one session. Start no subagent.

## What exists

- The review: `R4/night/act-door-review.md`. "The verdict" holds the
  table of named changes N1 to N8. Each break (B1 to B9) says what
  happens, the run that shows it and the proposed fix. "The runs", at
  the end, holds the scripts and what each printed.
- The build: the worktree `/mnt/data/projects/Softland-path2-act-door`,
  branch `path2/act-door`. Its brief, `R4/builds/A.md`; its own report,
  `R4/builds/A-report.md`, on that branch.
- The forms it builds: `R4/shapes.md`. The authority: `proofs/LAWS.md`.
  Sid's words: `R3/sitting-2-answers.md`, `R3/replies-after-run-3.md`
  and, for part 2, `R5/sitting-3-answers.md`.
- `src-store/CLAUDE.md`, to read before you change that tree.
- The proofs: `clojure -M:store -m softland.store.act-proof` and
  `… softland.store.door-proof`, run in the worktree. Both are pure.

## Part 1: what waits on no answer

1. **N5.** `declaration/stray-reason` tests the sign-in's party against
   `:who` first: a thing whose sign-in names another party than its
   `:who` is a stray, answered under no id (B5).
2. **N7.** A key of small order is no key (B7).
3. **N8.** The door appends no keyword that does not read back (B8).
4. From B9: a row with `:v nil` and the slot is refused, as sentence 7
   says; an id inside a setting's value is held to the id's length; the
   note in `declaration/time-part` that law 21 makes false.

Part 1 ends with a commit whose message begins `A2 part 1 done:`.

## Part 2: what follows from Sid's answers

Read `R5/sitting-3-answers.md` first, whole. Its section "For A2, part
2" names every change to brief A's files that his answers call for, and
stands where it and the list below differ: it can drop a line of the
list or add one. If that section is not there, stop and say so. A change
whose answer is not there is left out and named in your report; it is
not built on a guess.

1. **N1** (his answer on the review's question 2). `act/content` writes
   an item of the act's own by its place in the act (B1).
2. **N2** (question 1). The form of `:based-on`, and a ceiling on its
   bytes (B2).
3. **N3** (question 5). The ceilings bound what the door pays for what
   passes (B3). Measure, just under each ceiling, what one thing costs
   the door, before and after. The numbers you change come to Sid as
   numbers.
4. **N6.** The two kinds that pacing always lets through have a number
   of their own, and a thing is one of them only when it is small and
   holds nothing else (B6). The numbers are yours; they come to Sid.
5. **The place for "everyone"** in a permission (question 3), and **the
   sign-in stamp of the base's first acts** (question 6), as his answers
   have them.
6. **Only if his answers say so:** a lane's size numbers as a piece of
   the policy in this list of fields (question 4), and a field on a
   voice that says what it is for (a voice in a closed lane: law 20,
   ledger row K341, the review's "What the judge reads", last rows).
   Each as the answers page gives its form.
7. **N4, last.** Both proofs hold literals: the base's id, one id of
   each kind, law 54's digest and the content digest of one fixed act
   that holds a value of each class, and one signature. The store
   writes a double's text itself, or its page names the JVMs (B4).
   Last, because every change above can move a byte the literals pin.

## How each change is made

- Red first. Run the review's script for the break on a scratch copy of
  the tree, or write the proof's sentence first, and see it fail.
- Then the change, and its sentence in a proof, in the same commit.
- A change that the review proposes and that you find wrong is not
  made: say why in the report.

## What done is

- Commits on `path2/act-door`, in its worktree, by concern. Nothing
  merged, nothing pushed.
- Both proofs print `PASSED` for the 22 sentences as they now read and
  for each new one, and each new one was shown red once.
- `R5/A2-report.md`, committed on that branch, a section for each part:
  each change with its red line and its commit; every change beyond
  this page, from `git diff --stat`; what was left out and why; what
  comes to Sid (the numbers of N3 and N6; anything that fixes bytes and
  that no answer of his covers).
- The harness's sentence for the act door reads this branch at a commit
  named on `path2/conformance`. You do not move it. Say in the report
  that it is to be run again at your last commit.
- A session does not judge its own build. Your last reply says that a
  fresh session should read the diff.
- Your last reply: the changes made and left out, the proofs' counts and
  the last commit's id, in at most ten lines.

## What not to touch

- The gates, the tables and the module: brief H's. The files of builds
  B to F. Every other branch and worktree.
- `proofs/`, `NOW.md`, `R3/ROADMAP.md`, `R4/shapes.md`, the review and
  the other files under `R4/` and `R5/`. A form that has to change on
  `R4/shapes.md` is named in your report.
- No "Decisions of …" section of `src-store/README.md`.
- No push, no merge, no attribution line of any kind in a commit.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git
  reset`, `git clean`, `git branch -d` or `-D`, `git stash drop` or
  `clear`. Sid's settings ask about each, and this session refuses what
  they would ask, so such a command stops your step. A scratch file is
  left or written over. Nothing you want kept goes under `/tmp`.
- The shell is zsh: an unquoted variable is not split into words. Edit
  no source while a sequence of proofs still has one to start. Never
  open a file under a `runs/` folder whose name begins `raw-`. Never
  read `src/app/server/env.clj` or a `.env` file; name an environment
  symbol, never its value.
