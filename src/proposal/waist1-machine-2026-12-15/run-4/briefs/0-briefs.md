# Stage 0: the briefs and the builds' lists (opus, high; 30 minutes)

Paths are from `/mnt/data/projects/Softland`. `R3` is
`src/proposal/waist1-machine-2026-12-15/run-3`, `R4` is
`src/proposal/waist1-machine-2026-12-15/run-4`.

Read `R4/OPENER.md` whole first: it is the spec of run 4, and where
anything below or in run 3's briefs differs from it, it stands. Then
`R3/briefs/` (`COMMON.md` first), `R3/costs.md`, and as much of
`R3/START.md` as shows how run 3's briefs were used. You write the briefs
of run 4 **from** run 3's, not from nothing: keep their parts (model and
effort, budget in minutes and tool rounds, what to read, what to write,
the judge, what is recorded, the reply), carry over what worked, and change
what run 4's rules change.

The rules of `R3/briefs/COMMON.md` hold for you too: never `rm`,
`git checkout`, `git restore`, `git reset`, `git clean`, `git push`,
`git merge`; never stage or commit (the runner commits); the shell is zsh;
never read `src/app/server/env.clj` or a `.env` file. Write files with the
Write tool, never through a shell heredoc.

## What to write

Everything under `R4/briefs/` and `R4/builds-lists.md`. Nothing else.
(`R4/briefs/0-tree.md` and this file are the runner's; leave them.)

1. **`COMMON.md`**: run 3's, brought to run 4. It carries the opener's
   rules 6, 7, 11 and 13 in full, rule 14's commit rule for builders and the
   list of the store track's paths (a worker who sees them in `git status`
   leaves them), and says: the frozen core's commit id is on the line
   "Frozen core:" at the top of `R4/START.md`; after the freeze nobody
   changes `Core.lean`, `LawsDefs.lean`, `Reached.lean` or
   `Edition3Pairs.lean`, and a change still needed is a line in
   `R4/next-edition.md` (the brief says how such a line is written, so that
   many workers can add lines without overwriting each other: append with
   the Edit tool, one line each, naming the worker). Keep it short: every
   worker reads it.

2. **One brief for each step of the opener**, each a file named by stage
   and step. At least:
   - stage 1: the cause map (fable, xhigh), red first
     (`Edition3Pairs.lean`), the mend (opus, max), the fable mend of an item
     that failed twice, a reached state (`Reached.lean`), the readers
     (one brief for fable, and `neon-read.md` for neon, which runs through
     agy and loads only the root `CLAUDE.md`: its brief is whole in itself,
     and it writes only its report), the mender's one return after a read;
   - stage 2: the pages;
   - stage 3: `3-sections.md` (below), `3-contract.md`,
     `3-section-mend.md`, `3-section-break.md`, `3-section-remend.md`,
     `3-prove.md` (tier 1 sonnet and tier 2 opus in one brief: the line
     "Tier 1." or "Tier 2. Only: …" given with it decides), D's six stuck
     (opus, max, then fable once), the older 75, and LawsCheck brought up
     to date after the workflow (sonnet, high);
   - stage 4: `neon-check.md` (agy, self-contained as above), the section's
     return after neon (one mend, one proof, fresh sessions), the arbiter;
   - stage 5: the harness now (K226, K218 if not made already; the guards
     and the `_false` histories as histories of sentence 8; the generated
     cases with the base's record of whose agent an agent is, draft lanes
     and narrowings, on both sides of the harness, counted on their own),
     the harness after the freeze (`git archive`, as `R3/harness.md` says),
     one build brief for B to F that takes the build's letter and its list
     from `R4/builds-lists.md`, and the act-door sentence if that branch
     holds brief A's build (read with `git show path2/act-door:<path>`,
     nothing changed there);
   - stage 6: the forms across the two tracks, `costs.md` (by
     `R3/tools/usage.py`), the ledger's new rows (`decision-sitting`'s tests
     and `design-pitfalls`' questions run over each row before its mark;
     the skills are in `.claude/skills/` or `.agents/skills/`), and
     `MORNING.md` (at most 100 lines).

   Every brief of stage 3 is read by an agent of a workflow whose reply is
   checked against this schema, so the brief ends by asking for it:
   `{done: string, left: string[], changed?: string[], checked?: string[]}`
   (`done` at most ten lines; `left` the statements not closed; `changed`
   the statements whose text changed; `checked` the breaks checked in Lean).
   The detail goes to `R4/sections/<X>-<step>.md`, as in run 3.

   A brief written before the freeze still names the frozen commit through
   `R4/START.md`, never an id of its own. Each brief says what its step
   records for the opener's rules 1 to 9, where a rule names one.

3. **`3-sections.md`**: the table of sections as run 3's
   `2-sections.md` holds it, read again against `proofs/LAWS.md` at its
   fifth pass (the fifth pass moved the line ranges): for each section its
   letter, its file under `proofs/Machine/Laws/` and its pair file, its
   proof files, the line ranges of `proofs/LAWS.md` it reads, its laws,
   its statements by name, which of them `Proofs/LawsCheck.lean` lists as
   proved false or stuck, and which of run 3's nine statement faults
   (K251, K257, K259 to K262, K266, K288, K308) and which fifth-pass
   changes (the ids in B, E and F; the one refusal in B and U) fall in it.
   The pairs of the workflow: S with J, H with I, T with U. D's owner
   statements in three parts, and D's six stuck by name with the reason
   each has in `R3/lawscheck-report.md`; G's two stuck by name. Check every
   line range by reading `proofs/LAWS.md` at that range.

4. **`R4/builds-lists.md`**: for each of B to F, and for the harness, the
   ledger rows (`R3/ledger.md`) it must follow, whatever the row's mark
   (rule 8): a fault it must mend, a default it must take, a point it must
   leave as it is. At least: K226 and K254 for the harness and E; K218,
   K228 and K258 for F; K222, K223, K284 and K285 for B. Read every row of
   run 3 (K250 to K315) and every earlier row that names a build, and say
   for each row put on a list the line of the ledger it comes from.

## Reply

At most ten lines: the files written, each with one line; anything of the
opener you could not make a brief for, and why.
