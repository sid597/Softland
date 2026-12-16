Model fable, effort xhigh: a fresh session of another model than the one that made the changes (opus). Start it with its launcher: `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-5/launch RA2` (`launch RA2 --print` shows the command and starts nothing; `launch RA2 --wait` waits in its terminal until it can start). The launcher starts Claude Code in auto mode, with the act door's and the harness's worktrees among its working directories and with settings for this session alone that refuse a question nobody answers (`denyInsteadOfPrompting`), and sends the line `Read and execute src/proposal/waist1-machine-2026-12-15/run-5/RA2-read-act-door-diff.md`. It waits on one thing: a commit on `path2/act-door` whose message begins `A2 part 2 done:`.

# RA2 · Break A2's changes before Sid merges the act and its door

## The goal

`path2/act-door` holds the act's form, its ids and digests, and the
door, with the changes a review asked for (A2, in two parts). What the
branch accepts is kept for good from the first kept act on. Sid merges
it onto `path2/store` next, and brief H and the callers build on it. No
session has read A2's changes but the one that made them.

Break the diff, so that he merges it, or has it changed first, with a
review in hand. A review's job is to break the change, not to confirm
it (`.claude/skills/staff-product-architect.md` gives the perspective).

One page comes out: `R5/A2-read.md`. Paths are from
`/mnt/data/projects/Softland`; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent.

## What exists

- The diff: `git diff 945f0dda..path2/act-door`, in the worktree
  `/mnt/data/projects/Softland-path2-act-door`. `945f0dda` is brief A's
  build as the first review read it; the tip is the commit `A2 part 2
  done:`.
- The report of the session that made it: `R5/A2-report.md`, on that
  branch only. For each change it gives a red line and a commit; it
  lists every change beyond its brief, what it left out, and the
  numbers it owes Sid.
- What it was to build: `R5/A2-act-door-changes.md`, and
  `R5/sitting-3-answers.md`, "For A2, part 2", which stands where the
  two differ. Read that page's lines 2, 3, 4, 6 and 7 and its answer B
  with it: they are Sid's words on what the changes are for.
- The review that named the changes: `R4/night/act-door-review.md`.
  Its breaks are B1 to B9, its named changes N1 to N8, and "The runs"
  at its end holds the scripts b1 to b6 and what each printed.
- The forms: `R4/shapes.md`, as changed on 16 December. The authority:
  `proofs/LAWS.md` at its sixth pass (laws 20, 23, 24, 31, 39, 49, 53,
  54 and 58).
- The judge the act must feed: `git show
  af839ec6:proofs/Machine/Core.lean` (`Id.inAct`, `contentOf`, `Act`).
- `src-store/CLAUDE.md`, to read before you read that tree.
- The proofs, run in the worktree, both pure: `clojure -M:store -m
  softland.store.act-proof` and `… softland.store.door-proof`.

## The work

For each change: the review's own script for its break, run again at
the tip; an input that the new sentence does not cover; a sentence that
passes for the wrong reason; a rule that can be walked round.

- **The content digest (N1).** One content from two senders and from
  two picks, for an act that names an item of its own: an owner act
  that seats a new owner, and a lend from a permission the same act
  starts. Two acts that do different things with one content. An act
  that names an id that is nearly its own: an index past its last
  item, an item of another act of hers. Held against the core's
  `Id.inAct`.
- **`:based-on` (N2).** It takes a map from a 16-byte id to a whole
  number from 0 up to 2^62 − 1, at most 4,096 entries, and nothing
  else. Try every other shape you can make: a list of pairs, a keyword
  for an id, a negative number, a number past the bound, a ratio, a
  double, a nil, a nested value, 4,097 entries. For each: does the
  door append nothing, and does the gate's check say what the door
  said?
- **The ceilings (N3).** For each of the ceilings, changed or not: the
  heaviest thing just under it, and the door's whole step on it. The
  bound is about 100 ms, and the same for turning away a thing over a
  ceiling. The session that set the numbers measured them while other
  sessions loaded this machine: give the machine's load beside each of
  your measures, and measure again when it is quiet if you can. Check
  that the bytes of one thing, of one act and of one value, and the
  count of facts, were not lowered.
- **The bytes kept for good (N4).** In a scratch copy change one byte
  of an id's word, of the hash and of the text, as the first review
  did, and see both proofs fail. A double's text: the pinned vectors,
  2e23 among them, and what the page says of the JDK. Read what the
  store does on an older JDK: does anything stop it, or does it sign
  another text?
- **The kinds that pacing lets through (N6).** A thing that claims to
  be one of the two and is large, or carries something else. A flood of
  small ones up to their own number.
- **The deploy stamp.** The form takes `:deploy` as a verifier. Does it
  take any other word there? Whether `:deploy` is good is the gate's
  rule and not this branch's: say what the branch lets through.
- **What the diff widened.** Every input that the branch takes now and
  refused at `945f0dda`. What is taken is kept for good, so list each.
  The answers call for one: `:deploy`.
- **What is fixed for good with no answer behind it.** Hold the
  report's own list against the diff, and add what it missed.
- **The harness's sentence for the act door.** It no longer loads
  against this branch (the report, "The harness"). On a scratch copy of
  `path2/conformance` make the one change the report names, point it at
  the tip, run it, and give what it printed. Change nothing on that
  branch.

Each break is marked **[run]** (a run printed it; give the command) or
**[read]** (read in the code, not run). A break is tried on a scratch
copy of the tree, made with `git archive <the tip> src-store test-store
deps.edn | tar -x`, never by a change in the worktree.

## What done is

- `R5/A2-read.md`, committed on `main` by its path.
  - At its top, what comes to Sid:
    - the verdict, in one of three words: merge; merge after the named
      changes; do not merge;
    - each number A2 set (the three ceilings, the pacing of the two
      kinds), with what you measured, and with one thing a person could
      rightly want to send that the number now refuses;
    - any question that is his, each answerable in a line, with your
      position.
  - Then the breaks, worst first; the named changes, if any; what was
    run, what was checked and what was assumed.
- Nothing on the branch is changed. A fix is proposed, not made.
- Your last reply: the verdict, the three worst breaks and the
  numbers, in at most ten lines.

## What not to touch

- `path2/act-door` and its worktree, but for running its proofs there.
  No commit on it. `path2/conformance` and its worktree: read only.
- `proofs/LAWS.md` and `proofs/PASS-3.md`: no session writes a law or
  answers a question. No "Decisions of …" section of
  `src-store/README.md`.
- `NOW.md`, `R3/ROADMAP.md`, `R4/shapes.md`, the other files under
  `R4/` and `R5/`, and every other branch and worktree. A change that
  another session's file needs is reported, not made.
- Other sessions commit on `main` while you work. Before your commit
  read `git log --oneline -3` and `git status --short`, and put your
  path in the commit itself: `git add -- <path> && git commit -m "…" --
  <path>`. No push, no merge, no attribution line of any kind.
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
