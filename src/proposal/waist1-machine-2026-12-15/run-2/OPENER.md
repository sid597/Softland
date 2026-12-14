Open RUN 2 of the Waist 1 work.

Goal
Turn the first run's reports and Sid's third pass into the unattended
second run: check the new laws against his words, sort every finding, bring
the machine page and the Lean in line with LAWS.md v3, write the briefs,
and run the chain.

State at the start
Verify with git log and git status. Stop if the tree holds uncommitted
tracked edits from another session.
- proofs/LAWS.md v3, commit a1bb6a51 or later: Sid's third pass of 15
  December, fifteen answers. All 13 choices of PASS-3.md, its list and the
  four Path-2 calls are answered, and law 58 bounds a door's time on both
  sides. What is still open is in LAWS.md section L, under "Open after the
  third pass". Only those items are open.
- proofs/MACHINE.md and proofs/Machine/ (Core.lean, Statements.lean,
  Pairs.lean, Proofs/): 57 statements proved against the laws as they stood
  before the third pass, and three holes mended (d579cdd4, 5839604f).
- Reports in src/proposal/waist1-machine-2026-12-15/: core-report.md,
  statements.md, proofs-report.md, audit-act-door.md, audit-module-rama.md.
  A check-*.md from neon or carbon may exist: read it if it does, do not
  wait for it.
- proofs/PATH2-BUILD-SPEC.md and briefs A to H still say a digest id, one
  task and one depot. Sid's answers 8 to 11 say otherwise.
- Branch fix/auth-before-first-act: the auth mends.
- The memory notes on subagents and on parallel sessions sharing the tree.

Models
Claude subagents run through the Agent tool. Its values are model fable,
opus or sonnet, and effort low, medium, high, xhigh or max. Every brief
names both on its first line.

Neon and carbon run through the local agy command line, already signed in:
gemini-4-neon-xhigh for neon, gemini-4-carbon-high for carbon. First run a
smoke test from /mnt/data/projects/Softland:
  agy -p "reply with OK" --model gemini-4-neon-xhigh --mode auto
If that prints OK, start the two briefs once step 3 has written them and
gate-1 has landed its statements, redirecting output to log files:
  agy -p "Read and execute src/proposal/waist1-machine-2026-12-15/run-2/check.md" --model gemini-4-neon-xhigh --mode auto > src/proposal/waist1-machine-2026-12-15/run-2/agy-neon.log 2>&1
  agy -p "Read and execute src/proposal/waist1-machine-2026-12-15/run-2/fusion.md" --model gemini-4-carbon-high --mode auto > src/proposal/waist1-machine-2026-12-15/run-2/agy-carbon.log 2>&1
Run each in the background and read its report file when it exits (not the
log). Record in START.md whether they ran. If the smoke test fails, leave
both briefs on disk for Sid.

Keep the main thread small
- First act: write this whole prompt, word for word, to
  src/proposal/waist1-machine-2026-12-15/run-2/OPENER.md, and make the
  first line of START.md say: "After a compaction, read OPENER.md, then
  this file, then MORNING.md, and go on from there."
- The main thread sorts, decides and writes briefs. It does not prove and
  it does not build.
- Step 2 is done by two subagents, not here. First mend-core (fable,
  xhigh): it changes Core.lean, Statements.lean, Pairs.lean, statements.md
  and MACHINE.md from the list step 1 wrote. Then reprove (opus, high): it
  gets `lake build Machine` green under the rules of the proofs brief.
- Every subagent ends with a reply of at most 15 lines: done or not, the
  files it wrote, what stopped it. Everything else goes in its report file.
- Read a report file only to decide something from it, and then only the
  section needed.
- Output of agy goes to a log file. Read the report it wrote, not the log.
- START.md is the state. Update it after each step and each reply.

Step 0. Check LAWS.md v3 against Sid's words
A subagent on another model (opus, xhigh), from its own brief,
run-2/check-laws.md. It reads
  git diff 4f2c7972 a1bb6a51 -- proofs/LAWS.md
and the section "The third pass". For each changed or added law it says:
which answer or stated line licenses it; whether the wording says more or
less than that answer; whether each quoted line of Sid's matches the record
(the softland-memory tools: search, line, around). It writes
check-laws-v3.md, one row per law: follows, says more, says less, or no
licence. It changes nothing. A law that fails goes into MORNING.md, its
rows are pending in gate 1, and the reconcile brief names it. LAWS.md
changes only on Sid's word.

Step 1. Sort every finding into one of four
- The machine page is wrong: mend MACHINE.md, and list what Core.lean,
  Statements.lean and Pairs.lean must change to follow.
- LAWS.md v3 already answers it: name the law.
- The laws page has a new question: add it to PASS-3.md under a new
  heading, "After the third pass", as a choice (trace, options, costs,
  recommendation) or a list line. Mark [shape] where it changes what an act
  or a stored record carries.
- A matter for the store build: one line in reconcile-inputs.md.
Findings already known, to be placed and not lost:
 a. MACHINE.md section 14's test fired: Backed needs the judging point,
    Allowed needs the act's level, and "an act id is used once" needs a
    fourth thing, the line's act ids.
 b. The act of section 4 carries no cause, though law 42 gives it one.
    Laws 44 and 45 could not be stated.
 c. An act that starts and ends nothing is taken from anyone signed in, and
    moves its part's clock.
 d. The capture by a time stamp ahead rides on an act that only takes away,
    and a second capture works with a stamp behind. Law 58 now bounds both
    sides: say what is left for the machine to hold.
 e. The core is 1,195 lines against an estimate of 330. The weight is in
    Backed.
 f. Today's act has no base point, no rules edition and no sign-in outcome.
    Its id is a UUID the sender picks. Two kinds of act arrive with no
    permission. :based-on can get an act refused for its form.
 g. Two kinds of refused act could stall a gate (nesting depth; time to
    refuse). Ceilings must bound the cost of refusing.
 h. Reading a person from the base breaks what makes the second run give
    the same tables today. Answer 11 puts people's standing and keys on
    each task, by base point.
 i. Deploy now needs a secret, SOFTLAND_EMAIL_KEY.
 j. proofs-report.md holds seven clashes between the old laws, each with a
    checked history. Say which law of v3 closes each.
 k. Three holes in the core were mended by the proofs session: a place for
    each kind, one item per slot, every started item checked. Check that
    mend against MACHINE.md. Where an erase by T sits is open in law 17;
    the Lean puts it on the part of the bytes.
 l. Four statements proved less than their plain words. Read every
    statement's words against its Lean.
 m. Math from neon, carbon and papers C and D that is not on the page: the
    dual game; the metered evaluator with its four roles; non-interference
    as one theorem with six obligations; replay under every interleaving,
    fusion to bounded tables, and footprints; non-escalation as a global
    invariant; vetoes kept, removals in any order, no gain from shortening
    the timer; the laws of the row monoid; their seeds. Place each one: a
    gate-1 statement, a step of the run, the seeds page, or dropped with
    the reason.
 n. Law 56: a further key must be signed by a key she already has, and the
    base's owners may revoke a key by T. Once her last key is revoked, by
    her or by them, no key is left to sign the next one. The law gives her
    first key by signing in, and does not say whether that way opens again.
    Place it: a question for Sid, or a line of the default.

Step 2. Bring MACHINE.md and proofs/Machine in line with LAWS.md v3
Run via the two subagents mend-core (fable, xhigh) then reprove (opus,
high) as under "Keep the main thread small":
- Add the table value for LAWS.md v3 beside the page-as-written value,
  which stays as the record of the old laws and their checked clashes.
- Make the changes Sid's answers force, among them: stale as a rule of the
  part with a default (P5); removal by silence in a closed lane (P6); who
  may make a lane as data (P12); keys (P7); the act id of answer 8; the
  door's assumptions of law 58.
- Hold each of the 57 statements against v3 and say in statements.md:
  stands, restated or retired. Mark each new or changed statement "new,
  unread".
- MACHINE.md gains a last section, "In symbols": the machine on one page of
  notation, each line naming the Core.lean definition it mirrors.
- `lake build Machine` green, no sorry, no axioms beyond Lean's own.

Step 3. Write the briefs of the second run
In src/proposal/waist1-machine-2026-12-15/run-2/, one file each. Every
brief is plain: the goal, what exists with paths, what done is, what comes
to Sid, what not to touch, the judge. Its first line gives the model, the
effort and what it waits for.
- reconcile.md (fable, xhigh, rama skill): PATH2-BUILD-SPEC and briefs A to
  H against LAWS.md v3, the mended MACHINE.md, reconcile-inputs.md and
  answers 8 to 11. It rewrites briefs A to H, and writes shapes.md: every
  stored shape and what an act carries, for Sid to read once.
- gate-1.md (fable, max): a statement and a test pair for every law of
  LAWS.md v3 not yet in Statements.lean, with non-escalation and
  non-interference among them. Pending only where section L lists the
  matter as open, or step 0 failed the law.
- proofs.md (opus, high): the proof loop. Statements and pairs read-only;
  no sorry; no axioms; `decide` yes, `native_decide` no; three attempts,
  then record and move on.
- check.md (for neon): break the new statements, three ways: too weak,
  empty, off target. Claims marked as checked in Lean or worked by hand. A
  hand-worked claim is not marked certain. Its report is check-neon.md,
  and it changes no other file.
- fusion.md (for carbon): the fold machine equals a store with bounded
  tables, and replay under every interleaving of lanes, base and runner.
  Lean is the judge. It works in its own directory under proofs/ and
  changes nothing in proofs/Machine/.
- seeds-in-symbols.md: the seeds of finding m, each marked forming or seed.
- START.md: the order, which brief waits for which file, and what ran.
The briefs for builds B to F and for the harness G come out of
reconcile.md.

Step 4. Run the chain
At most four at a time.
- reconcile and gate-1 side by side.
- proofs after gate-1.
- neon's check after gate-1, and carbon's fusion once its brief is written,
  both through agy as under "Models".
- builds B to F after reconcile, one worktree each (opus, high).
- the harness after the builds (opus, max).
Each subagent's brief is its file. Record in START.md what ran, what is
still running and what stopped. When a loop returns with a clash or a
missing shape, write it into MORNING.md, stop that branch and let the
others go on.

Done
- Steps 0 to 3 committed on main, files added by name. Step 4's state
  written in START.md.
- run-2/MORNING.md for Sid: what to read (check-laws-v3.md, statements.md,
  shapes.md), what is new in PASS-3.md, and anything a loop returned.

Comes to Sid
Every law that step 0 failed; new questions in PASS-3.md; every change to a
statement; shapes.md; any clash between two laws. This session writes no
law.

Not to touch
LAWS.md, the auth branch, src-store outside the build worktrees, and the
older trees and pages under proofs/ that this run does not name. Never
git add proofs/ or git add -A. No merge of a build branch into main:
merging is Sid's. No push.
