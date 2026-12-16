# Stage 0: the briefs and the builds' lists (opus, high; 35 minutes)

Paths are from `/mnt/data/projects/Softland`. `R3`, `R4`, `R5` are
`src/proposal/waist1-machine-2026-12-15/run-3`, `run-4`, `run-5`.

Read first, whole: `R5/M-edition-4.md` (the spec of run 5) and
`R4/OPENER.md` (run 4's spec, which holds for run 5 with `R5` for `R4`,
edition 4 for edition 3, `Edition4Pairs.lean` for `Edition3Pairs.lean`
and `af839ec6` for `d7a609cc`; where `M-edition-4.md` differs, it stands).
Then `R4/briefs/` (`COMMON.md` first), `R4/costs.md` ("Why each missed
target was missed" and "What the rules recorded"), `R4/MORNING.md`, and as
much of `R4/START.md` as shows how run 4's briefs were used and where a
brief fell short. You write the briefs of run 5 **from** run 4's, not from
nothing: keep their parts (model and effort, budget in minutes and tool
rounds, what to read, what to write, the judge, what is recorded, the
reply), carry over what worked, and change what `M-edition-4.md` changes.

The rules of `R4/briefs/COMMON.md` hold for you too: never `rm`, `rmdir`,
`unlink`, `git checkout`, `git restore`, `git reset`, `git clean`,
`git push`, `git merge`, `git branch -d`/`-D`, `git stash drop`; never
stage or commit (the runner commits); the shell is zsh; never read
`src/app/server/env.clj` or a `.env` file. Write files with the Write tool,
never through a shell heredoc.

## What to write

Everything under `R5/briefs/` and `R5/builds-lists.md`. Nothing else.
(`R5/briefs/0-tree.md` and this file are the runner's; leave them.)

1. **`COMMON.md`**: run 4's, brought to run 5. It carries run 4's rules 6,
   7, 11 and 13 in full, rule 14's commit rule for builders, and
   `M-edition-4.md`'s "What not to touch" (the store sessions' branches
   `path2/act-door`, `path2/module`, `path2/callers` and `path2/store` and
   their worktrees; `proofs/LAWS.md`, `proofs/PASS-3.md`; every "Decisions
   of …" section of `src-store/README.md`; other sessions' files; the
   forbidden commands; the cluster lock; never a `raw-` file under a
   `runs/` folder). It says: the frozen core's commit id is the first line
   of `R5/START.md`, `Frozen: <id>`; after the freeze nobody changes
   `Core.lean`, `LawsDefs.lean`, `Reached.lean`, `Contract.lean`,
   `NextAct.lean` or `Edition4Pairs.lean`, and a change still needed is a
   line in `R5/next-edition.md` (append with the Edit tool, one line each,
   naming the worker). Change 6 belongs here too: a proof that ran out of
   memory or time by evaluation (`decide +kernel`, `native_decide`, exit
   137) is not tried the same way again; it goes through the contract or an
   invariant, or is listed with what it needs. Keep it short: every worker
   reads it.

2. **One brief for each step**, each a file named by stage and step. At
   least:
   - stage 1: the cause map (fable, xhigh, 30 minutes; what
     `M-edition-4.md` asks of it, the base's first acts with who sends each
     and which law lets her, the table's two kinds from K217, a sort of
     every section into "the full road" (the map names it, or its
     statements' text changes) and "the contract road" (its proofs only
     stopped building), and a reason or a route for each of the 16 stuck);
     red first (`Edition4Pairs.lean`, opus, high: a guard for each cause,
     seen to fail on edition 3, with guards for road (b) at deploy: the
     first key unsigned then seat and owner state signed with it; the
     deploy's outcome refused outside the base, from anyone but the first
     owner, and forever once the base's policy has ever held a sign-in way;
     `:system` sends nothing); the mend (opus, max, 60 minutes; it may
     change `Reached.lean` and `NextAct.lean` where the base's first acts
     make it, and `Contract.lean` only where a definition it unfolds
     changed); the fable mend of an item that failed twice; the readers
     (fable at high, and `neon-read.md` for neon, which runs through agy
     and loads only the root `CLAUDE.md`: its brief is whole in itself, and
     it writes only its report); change 2 (the contract and the invariants
     of `Reached.lean` proved again on the mended core, opus, high; and
     one brief for trying each of run 4's ten `_false` statements against
     the mended core, sonnet, high, 15 minutes each, with the statement's
     restatement where the map says the mend is the statement's); the
     mender's one return after the reads and change 2.
   - stage 2: the pages.
   - stage 3: `3-sections.md` (below), `3-section-mend.md`,
     `3-section-break.md`, `3-section-remend.md`, `3-prove.md` (tier 1
     sonnet and tier 2 opus in one brief: "Tier 1." or "Tier 2. Only: …"
     decides), `3-reprove.md` for a section on the contract road (proofs
     brought back through `Contract.lean`, no mend, no breaker), the stuck
     tier (opus, max, then fable once; it runs beside neon's check, change
     5), the older 75 (target 64 or more), and LawsCheck brought up to
     date (sonnet, high). K337, K339, K342 and K343 are said again as the
     map gives them. Every stage 3 brief ends by asking for the workflow's
     schema `{done: string, left: string[], changed?: string[], checked?:
     string[]}`; detail goes to `R5/sections/<X>-<step>.md`.
   - stage 4: `neon-check.md` (agy, whole in itself), the section's return
     after neon, the arbiter.
   - stage 5: the harness brought to the frozen core (`git archive`, as
     `R3/harness.md` and run 4's brief say); change 7 (the builds held
     under the table the statements are proved of, through A's door:
     `R4/night/sign-in.md` says what that takes; A's branch is read with
     `git show path2/act-door:<path>` and never changed); one build brief
     for B to F that takes the build's letter, its round (1 or 2) and its
     list from `R5/builds-lists.md`, and says that a third round's mend is
     a line on the page, not a round.
   - stage 6: the forms (change 8: the core's `Act` held against
     `act.clj` on `path2/act-door`, read with `git show`, and against
     `R4/shapes.md`); `R5/costs.md` (by `R3/tools/usage.py`, against the
     table in `M-edition-4.md`, with what changes 1 to 8 each record, each
     runner's own cache read and turns); the ledger's rows under "Run 5's
     rows" (`decision-sitting`'s tests and `design-pitfalls`' questions run
     over each row before its mark; the skills are under `.claude/skills/`
     or `.agents/skills/`); `R5/M-MORNING.md` (at most 100 lines, what
     "What comes to Sid" lists, with every fault found after the freeze
     sorted by the cut of 16 December).

   A brief written before the freeze names the frozen commit through
   `R5/START.md`, never an id of its own. Each brief says what its step
   records for `M-edition-4.md`'s changes 1 to 8 and run 4's rules 1 to 9,
   where one names a record.

3. **`3-sections.md`**: run 4's table of sections read again against
   `proofs/LAWS.md` at its sixth pass (the sixth pass changed laws 16, 20,
   23, 24, 31, 39, 47, 49, 53, 56, 57 and sections K and L, so ranges may
   have moved): for each section its letter, its files under
   `proofs/Machine/Laws/`, `LawsPairs/` and `Proofs/`, the line ranges of
   `proofs/LAWS.md` it reads, its laws, its statements by name, which of
   them `Proofs/LawsCheck.lean` lists as proved false or stuck (with the
   reason from `R4/lawscheck-report.md`), and which sixth-pass laws fall
   in it. Leave a column for the cause map's road (full or contract): the
   map fills the sort, and the runner reads it from the map. Check every
   line range by reading `proofs/LAWS.md` at that range.

4. **`R5/builds-lists.md`**: run 4's `R4/builds-lists.md` brought to run
   5: for each of B to F, and for the harness, the ledger rows
   (`R3/ledger.md`) it must follow whatever the row's mark, now with run
   4's rows (K316 to K350), K217, and what `R5/faults-before-act-1.md` and
   `R5/sitting-3-answers.md` ("For the core's fourth edition") give a
   build. Say for each row put on a list the line of the ledger it comes
   from. Say which builds `path2/store` already holds merged (read with
   `git merge-base --is-ancestor <branch> path2/store`, if that branch
   exists), since a round of a build is made on its own branch in its own
   worktree.

## Reply

At most twelve lines: the files written, each with one line; anything of
`M-edition-4.md` or the opener you could not make a brief for, and why;
any point the runner must settle before stage 1 starts.
