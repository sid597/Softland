# Builder 5: the bench for a trial, an agent that builds in the store

Read [common.md](common.md) and [PROTOCOL.md](../PROTOCOL.md) first, whole,
then `src/CORE-READY.md`. You build on builder 1's core and builder 2's
cutter. Your code goes under `src/x1/b5/`; change no file of another
builder's.

- **No runtime of your own:** memory is short. You sign in to builder 3's
  runtime on port **8900**, with a `SOFTLAND_HOME` of your own
  (`/tmp/claude-0/s/224808294213/scratchpad/b5/home`), and you make lanes of
  your own. Read and write none of builder 3's lanes. Do not stop that
  runtime. If it is not listening yet, wait for it with a loop that polls.
- Your scratch: `/tmp/claude-0/s/224808294213/scratchpad/b5/`. The trial's
  folders: `/tmp/claude-0/s/224808294213/scratchpad/trial/`.
- Your notes and report: `runs/builder-5-notes.md`,
  `runs/builder-5-report.md`. What you leave for the trial:
  `runs/trial/BENCH-READY.md`.

## What this is for

Passes B to D put Softland's code into the store and change it with a
program that was written for exactly those changes. The trial asks what the
work is like for an agent that is given a task and only the store: it reads
the code from the store, changes it there, brings a tree out and runs the
proofs. A second agent does the same tasks on plain files, with its usual
tools. One run of each: the trial shows what the work was like and what it
cost in reads, and it cannot show which way is better.

You build the bench that the first agent works with, the folders that the
second works in, and the checks that say whether a task is done. You do not
do the tasks, and you do not run the trial: the orchestrator starts the two
agents when `BENCH-READY.md` is there.

The bench is an instrument of this experiment. It is not a design for
Softland's tools.

## The store's side

On the runtime of port 8900, under your own sign-in:

- lane `base`: "kept" at the subject commit, cut B, ids of their own (the
  core's `import!`);
- lane `edges`, building on `base`: the relations of cut C, from
  `/tmp/claude-0/s/224808294213/scratchpad/shared/edges.edn` (builder 2's
  `runs/relations/RESULT.md` says what it holds). Builder 1 is building cut
  C too: if its code for the edges is in the core when you get there, call
  it; if not, write the least that the two reads below need (each edge a
  thing with `:ref/from`, `:ref/to`, `:ref/as`, both ends marked; an end
  inside "kept" is the part's id, an end outside is a text), and say so;
- for each task a lane of its own that builds on `base`: `t1`, `t2`, `t3`.

## The bench: one command line, `bin/x1s`

A launcher beside `bin/x1` with its classpath, and one main namespace. Each
call does one thing, prints plain text or EDN, and appends one line to
`/tmp/claude-0/s/224808294213/scratchpad/trial/s/bench-log.edn`: the time,
the command and its arguments, the reads that it made, the places and the
bytes of text that the store's answers held, the facts and bytes that it
wrote, the gate's answers, the milliseconds. The task's lane comes from the
environment (`X1S_TASK=t1`); reads go through that lane and then `base`.

| call | gives |
|---|---|
| `files [prefix]` | the paths under a prefix, each with its count of parts and its bytes |
| `parts <path>` | the parts of one file in order: number, kind, name, bytes, id; gaps as one short line each |
| `part <id>` or `part <path> <name> [n]` | the text of one part |
| `named <name>` | the parts that have this name, in every file (the store's read by a marked key) |
| `uses <ns>/<name>` | what that definition uses inside "kept" (cut C) |
| `used-by <ns>/<name>` | the definitions that use it (cut C) |
| `scan <regex> [prefix]` | every part whose text matches, with the lines that match. The store has no read that finds by text, so this reads the whole lane and filters in the program: say so in what it prints, with the bytes that it read |
| `set-part <id> <file>` | the part's text becomes the file's content. The tool reads what is current first, and names it in `:replaces` when the task's lane holds it, or covers the base's |
| `add-part <path> after <id> <file>` | a new part after that one, with the blank space that a form needs before it; its kind and name from the cutter |
| `drop-part <id>` | the part is taken out in the task's lane |
| `out <dir>` | the tree through the task's lane then `base`, into a folder |
| `check <dir>` | the store's four pure proofs in that folder: PASSED and FAILED of each, and the sentences that failed |

`uses` and `used-by` answer from the edges of the base as it was at the
subject commit: nothing makes them again when a part changes. The tool says
so each time. Write no cache: each call reads the store.

Check the bench yourself on a lane `t0`, with a change that you then leave
there: every call once, and `out` followed by the core's `compare!` on a
lane with no change (135 of 135).

## The files' side

`/tmp/claude-0/s/224808294213/scratchpad/trial/f/t1`, `t2`, `t3`: three
copies of "kept" at the subject commit, made with `git archive`, each with
`git init` and one commit so that a diff shows what the agent changed (no
remote; the commit's author is a placeholder, never a person's name).

## The three tasks and their checks

Write `runs/trial/TASKS.md`, the same words for both agents, and for each
task a script `runs/trial/check-t<n>.sh <tree>` that says DONE or NOT DONE
with its reasons and works on any folder that holds the tree:

1. **A limit.** The most facts that one act may hold becomes 300 in place of
   256, and everything in the tree that states the number or depends on it
   says the same. Done when: `max-facts` is 300; the four pure proofs pass
   with no FAILED; no sentence, docstring or check in the tree still says
   that the limit is 256. Before you fix the check, find out what the tree
   holds: run the proofs on a copy with only the def changed, and read where
   256 stands for this limit (the number has other uses). Put what you found
   in your notes and not in `TASKS.md`.
2. **A command.** The command line gets a command `whoami` that does what
   `who` does, and is listed where the commands are listed. Done when: run
   from the tree against the runtime on port 8900 with a signed-in folder,
   `whoami` prints what `who` prints; the four pure proofs pass.
3. **A rename.** `softland.store.gate.stamp/next-stamp` becomes
   `following-stamp` everywhere in the tree: its definition, every use, and
   every sentence that names it. Done when: the old name is nowhere in the
   tree; the new one is defined in `gate/stamp.clj`; the four pure proofs
   pass.

`TASKS.md` gives each task in two or three plain sentences, as a person
would give it to a colleague, and says how "done" is checked. It gives no
hint of where the things are.

## What to leave in `BENCH-READY.md`

For the agent of the store: how to call the bench (one example of each
call), how to choose the task's lane, where the tasks are, how to run its
check on a tree that it brought out. For the agent of the files: its three
folders, the tasks, the checks. For the orchestrator: what you ran to check
the bench, what the three checks say on an untouched tree (NOT DONE, with
which reasons), and what you found about task 1.

Time: have `BENCH-READY.md` written by 21:00 UTC (`date -u`). If the edges
are not in by then, leave `uses` and `used-by` out, say so, and go on: the
trial runs without them rather than late.
