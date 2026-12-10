# RUN 1 — the brief

The whole brief of the first run. Read [WORK.md](WORK.md) before it: the parts,
the ids and the rules for what crosses between parts are there and are not
said again here.

## Goal

Packet A on disk: the one page that Sid needs in order to set parts 1 to 3,
with the first histories from the store as built beside it. Nothing in this
run needs his word. It stops when the packet is whole.

## What done is

1. `pages/1-machinery.md`, `pages/2-walks.md` and `pages/3-statements.md`
   exist as drafts. Every line of Sid's in them is verbatim, with its record
   id and date. Every other line names who worded it.
2. The contradictions among the draft statements, and the empty cells, are
   written as findings.
3. M0, the store as built, is a Lean model that compiles and can be run; and
   it gives the gate's own verdict and refusal word on the same acts.
4. Each draft statement that can be put in a form has a provisional form and
   a Lean sentence, and was either broken against M0 in a small world (the
   history is a finding) or left standing.
5. Each provisional form was read back blind; each mismatch is a finding.
6. A script reports every form and theorem that names an id or a version
   which the statements page no longer holds.
7. `pages/packets/A.md` exists.
8. `lake build` ends without an error, everything is committed on `main`, the
   table "Where each part stands" in WORK.md is up to date, and the report is
   given.

## The order

```
  a  gather Sid's words ----> b  draft 1 MACHINERY
                         \--> c  draft 2 WALKS <----> d  draft 3 STATEMENTS
                                                       |
                                                       +--> e  contradictions, empty cells
  f  M0 in Lean ----> g  M0 held to the gate
  d ----> h  provisional FORMS and Lean sentences ----> i  break against M0   (needs f)
                                                  \---> j  read back blind
  k  the stale script                                    (any time)
  a..k ----> l  PACKET A
```

`a` to `e` and `f` to `g` do not depend on each other and can run side by side.

## The tasks

**a. Gather Sid's words.** From the record (softland-memory: `search`, `line`,
`around`, `who`). His lines of 10 December in the session `1d56ef98`:
‹b8efca83› (held as a paste: its first paragraph is a session's text of
9 December, «bf00dcdc», which he adopts in the next sentence; check each run
of words with `who`), ‹253a8749›, ‹ab658e05› (held as a paste), ‹6d8469d2›,
‹6b504219›, ‹d047b0f6›. His two handwritten pages are in
`pages/sids-notes-2026-12-10.md`; a page 1 was probably not sent. The thread
of 9 December (session `96e7a18d`) is where the wall was found. Lines of
earlier months are illustration unless he says otherwise: they do not enter
as statements. Output: `pages/sources.md`.

**b. Draft the machinery.** One paragraph, and beneath it what is inside this
work and what is outside it. His words beside the wording.

**c. Draft the walks.** His example is the codebase, then the base, then
"sid", then N users like him; and one walk, the import of a PDF, with its
three endings (it exists; build it inside, on top of this; it needs new
Clojure). Write that walk step by step in his words. Then propose the further
walks that the machinery needs in order to be whole (a shared thing is
changed; a person's thing is adopted; a shared change is undone; a maintainer
is added and leaves; an agent acts for its person; a new user arrives; one
user builds on another; the codebase ships a change and it comes back up).
Mark each step as his, with its id, or as a session's.

**d. Draft the statements.** One table: id, his words, a wording, source,
proposed weight, proposed status, the walks it comes from. The candidates that
the session of 10 December held are in `pages/seeds-2026-12-10.md`, each with
the source and weight it was given there; take them as candidates and check
each against the record. A rule of the store as built enters only with the
weight "design on trial".

**e. Contradictions and empty cells.** Set each statement against each other
and against the store as built; six contradictions were already in sight
(seeds page). For the empty cells: kinds of thing, what is done to them (add,
change, retire, adopt, try, undo, use, read), each party; a cell with no
statement is a question for the packet.

**f. M0 in Lean.** The store's rules on standing, permission facts and setting
facts as one machine under `proofs/Softland/`, from
`pages/gate-standing-rules.md` and from the gate's code itself
(`src-store/softland/store/gate/`, `door/declaration.clj`, `act.clj`,
`record/rows.clj`): the builder reads the code for what its model rests on.
Parties, permission values, give, change in place, end, the four who may end,
the keep-an-owner rule, the making act, the system's limits act, the yes for
one act, settings. It must be computable, so that it can be run on acts. Name
the commit of the store that it models.

**g. Hold M0 to the gate.** A harness under `proofs/compare/` that puts the
same acts and rows through the gate's pure functions (Clojure alone, on the
`:store` classpath, no cluster) and through M0, and compares verdict and
refusal word: generated acts, and each walk that M0 can express. It keeps its
own `deps.edn` under `proofs/compare/`; no file outside `proofs/` changes.
Where a function it needs is private to the store, say so as a finding and do
not change the store. Each difference is a finding against M0 or against the
gathered rules.

**h. Provisional forms.** For each draft statement, a form in a few fixed
words (the seeds page proposes never, can, can always, the same again, cannot
tell) and a Lean sentence over the machine of `Softland/Machine.lean`. Mark
each provisional: no statement is agreed yet.

**i. Break against M0.** Small worlds: a few parties (two people, one agent,
the system), the base and one more lane, every history up to a length that
still runs in minutes. For each sentence, the shortest history that breaks it
on M0, written as a short story of acts, or "stands up to that size". Two
findings read from the code on 10 December are in the seeds page and are to
be shown by a run, or dropped.

**j. Read back blind.** A fresh session is given only a form, or only a Lean
sentence, and writes it in plain words. Another compares that with the prose.

**k. The stale script.** Under `proofs/scripts/`. It reads the ids and
versions that forms and Lean docstrings name, and reports those that the
statements page no longer holds.

**l. Packet A.** `pages/packets/A.md`, one page. It opens with what is asked
of Sid and why. Then: the paragraph of the machinery; the walks; the
statements by walk, each with his words, the wording, the proposed weight and
three boxes (yes, no, turn); the foundations F1 to F5; the contradictions,
each with both sides and a position; the histories, each with "is this
wrong?" and the statement it would become; the empty cells as questions.

## What stops the run before the packet

What WORK.md lists. In this run that is most likely to be: something that is
Sid's alone (a rule of the store, a stored form, money, a deletion), or a
first-principles wall in holding M0 to the gate. Say what was found, what was
tried and where it stopped, with a position; carry on with the tasks that do
not depend on it.

## What this run does not touch

- No file outside `proofs/`. The rest of the repository is read.
- No rule of the store, no stored form, no `CLAUDE.md`, no memory note.
- Never `src/app/server/env.clj` or a `.env` file.
- No push and no merge. No attribution line in a commit.
- No Rama cluster: the gate's pure functions are enough for this run.

## Cost

Sid has set no budget. Say the estimate by model in the first reply, and the
cost of each builder before it starts. His words of 28 November 2026 on cost,
as a session read them: the stronger model for thinking and judging, Opus for
building and for proof runs, one run of all proofs at the end and not one in
each subagent.

## Facts of the machine

- `lake`, `lean` and `elan` are on the path, from Homebrew
  (`/home/linuxbrew/.linuxbrew/bin`). `proofs/lean-toolchain` pins Lean
  v4.36.0. From `proofs/`, `lake build` builds everything.
- The Lean uses no library today. Mathlib is several GB under `.lake` and
  needs a matching Lean version; add it when a part needs it, and say so.
- The shell is zsh: an unquoted variable is not split.
- Other sessions commit in this working tree. Before each commit read
  `git log --oneline -3` and `git status --short`, and stage paths by name.
- A subagent loads the root `CLAUDE.md` and no memory, so its brief carries
  the rules that apply to it. A subagent's report is its last message and can
  be the only copy: save a report that matters as it arrives.

## The report

What was built, listed from `git diff --stat`; which ids each part rested on
and which it found wanting; what a run showed and what was only read; what
the packet asks of Sid, in a few lines.
