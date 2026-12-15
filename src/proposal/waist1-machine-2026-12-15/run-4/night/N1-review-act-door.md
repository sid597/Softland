Model fable, effort xhigh. Start it with its launcher: `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-4/night/launch N1` (`launch N1 --print` shows the command and starts nothing). The launcher starts Claude Code in auto mode, with the act door's worktree among its working directories and with settings for this session alone that refuse a question nobody answers (`denyInsteadOfPrompting`), and sends the line `Read and execute src/proposal/waist1-machine-2026-12-15/run-4/night/N1-review-act-door.md`. It waits on nothing. It runs beside N2 and N3.

# N1 · Break brief A's build before brief H stands on it

## The goal

`path2/act-door` holds the act's new form, its ids and digests, and the
door. What it accepts is kept for good from the first kept act on. No
session has read it but the one that built it. Break it, so that Sid can
merge it or turn it with a review in hand, and so that brief H does not
build on a form that has to change. A review's job is to break the
change, not to confirm it (`.claude/skills/staff-product-architect.md`
gives the perspective).

One page comes out: `R4/night/act-door-review.md`. Paths are from
`/mnt/data/projects/Softland`; `R3` and `R4` are
`src/proposal/waist1-machine-2026-12-15/run-3` and `run-4`.

Work in this one session. Start no subagent.

## What exists

- The build: `git diff e2aec3b8..945f0dda`, in the worktree
  `/mnt/data/projects/Softland-path2-act-door` (14 files of the build,
  and its own report: `R4/builds/A-report.md`, on that branch only).
- Its brief, `R4/builds/A.md`, and the forms it builds, `R4/shapes.md`.
- The authority: `proofs/LAWS.md`, fifth pass. Sid's own words:
  `R3/sitting-2-answers.md`, `R3/replies-after-run-3.md`.
- The judge it must feed: the frozen core, `git show
  af839ec6:proofs/Machine/Core.lean`, `structure Act` and what reads it.
- `R4/forms.md`: a session's table, made by hand and checked in nothing,
  of the fields the core reads against what the store keeps. It claims
  one gap (a voice's whole content) and three differences (D1 to D3).
  Each is a claim to test, not a finding.
- `R4/review-fix-branches.md` (S4): the shape of a review page, and its
  S-1 (a decimal in a set or a map, read before the door).
- `src-store/CLAUDE.md` and `src-store/README.md`, for the store's own
  rules and Sid's "Decisions of …" sections.

## The work

- The 22 sentences of the brief's "What done is". For each: an input its
  proof does not cover, a proof that passes for the wrong reason, a rule
  that can be walked around. Run both proofs again in the worktree
  (`clojure -M:store -m softland.store.act-proof`, `… door-proof`) and
  give what each printed.
- The ids. Two inputs with one id, across kinds and inside a kind
  (through how the inputs are joined before the hash). One input with
  two ids.
- The two digests. Two acts that do different things with one content
  digest. One act with two digests through two ways of writing it.
- The ceilings. For each of the ten: the heaviest thing just under it,
  and how long the door takes over it.
- What is kept for good. Every choice that fixes bytes a later edition
  cannot change while edition 1 is still read (law 6), in one list, each
  with who could rightly want it otherwise.
- What the judge reads. Field by field of the core's `Act`: can a second
  run of the gates get it from what the depot holds (law 4)? Where it
  cannot: is the mend the form's or the core's, and does it change bytes
  kept for good?
- What the build dropped (the lane's size limits; `:give` to everyone;
  `:owner` in a permission). For each: the law or the ruling of Sid's it
  rests on, found and quoted, or "none found".

Each break is marked **[run]** (a run printed it; give the command) or
**[read]** (read in the code, not run). A break is tried on a scratch
copy of the tree, never by a change in the worktree.

## What done is

- `R4/night/act-door-review.md`, committed on `main` by its path. A
  verdict (ready for H to build on; ready after the named changes; not
  ready), the breaks worst first, what was run, what was checked and
  what was assumed. At its top: what comes to Sid, as questions he can
  answer in a line each.
- Nothing on the branch is changed. A fix is proposed, not made.
- Your last reply: the verdict and the three worst breaks, in at most
  ten lines.

## What not to touch

- `path2/act-door` and its worktree, but for running its proofs there.
  No commit on it.
- `proofs/`, `NOW.md`, `R3/ROADMAP.md`, the other files under `R4/`, and
  every other branch and worktree.
- Other sessions commit on `main` while you work. Before your commit
  read `git log --oneline -3` and `git status --short`, and put your
  path in the commit itself: `git add -- <path> && git commit -m "…" --
  <path>`. A bare `git commit` after `git add` takes whatever another
  session staged a moment before. No push, no merge, no attribution
  line.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git
  reset`, `git clean`, `git branch -d` or `-D`, `git stash drop` or
  `clear`. Sid's settings ask about each, and this session refuses what
  they would ask, so such a command stops your step. A scratch file is
  left or written over. Nothing you want kept goes under `/tmp`.
- The shell is zsh: an unquoted variable is not split into words. Never
  open a file under a `runs/` folder whose name begins `raw-`. Never
  read `src/app/server/env.clj` or a `.env` file; name an environment
  symbol, never its value.
