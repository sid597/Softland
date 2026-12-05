# The experiment's log in the live depot: how the same program would make it

Tonight's acts went into a store that ended with the container. You
decided on 2 December that experiments run in the live depot and that
their logs are kept for good: "the whole value of experiments is the log
of experiments so it can be evaluated in future as well its a study in of
itself" (`src-store/README.md`, decisions of 2 December, entry 1). Tonight
was an exception that you allowed, since this container cannot reach your
depot. This page says what a run against the live depot is, what has to
change in the program first, and what it would write.

## Before any kept run: what the first kept act holds back

The first form of this page said: run it when you want the study in your
depot. The examiner found what that left out
([runs/examiner/FINDINGS.md](runs/examiner/FINDINGS.md), finding 1), in
the Decisions of 2 December (`src-store/README.md`):

- Entry 6, a session's pick on a question that you handed over, and yours
  to turn: "No gate rule changes after the first kept act until the way to
  mark the rules' edition is built." It names what the freeze holds back,
  by the titles of the open page's entries, "both kept in one lane" among
  them.
- Under "Not built, and open": the review asks for your word on the end of
  a run "before the first kept act".
- Under "Real data": whether the experiments' log is the data that three
  machines, three copies and backups are meant for "was not checked".

This study asks for changes to what a gate accepts: a write that holds
only if the place is still empty, a check of what an act says it read, a
way to uncover a fact of the lane below, and both writers kept in one
lane. If no act has been kept yet, a kept run of this study would be the
first, and those four would then wait for the rules' edition. The session
cannot see your depot, so it does not know which holds. Its position, for
you to turn: the way to mark the rules' edition first, then the gate
rules, then a kept run.

And the keys. The procedure says of `:file/path`, `:part/of`,
`:part/order`, `:part/kind`, `:part/name`, `:part/text` and the keys of
the uses that they "harden only if these facts go to a store that is
kept". The store cannot forget, so in a kept run they stay as written.
The second form of this page said that they must therefore take a prefix,
and put their names among what is yours. The examiner's second read
([runs/examiner/FINDINGS-2.md](runs/examiner/FINDINGS-2.md), finding 1)
found that this goes against your decision of 28 November (entry 1): "A
fact's key is an id: a readable keyword or a UUID", and a lane may make a
key a thing of its own, so that two lanes' keys of one name do not clash
and a rename touches no fact. So the names are the choice of whoever
writes the lane. For this study's own lanes the session would make each
key a thing of the lane, with its name as a fact on it; a prefix on bare
keywords is the lesser means. Either is a change to the program before it
meets a real depot, in `x1.core`, where the facts are made.

## Two things that are not one

- **The experiment's log.** The acts of this experiment, kept so that it
  can be read and judged later. Wanted whatever its shapes are: a wrong
  shape in an experiment's log is part of the study.
- **The lane where Softland's code lives from then on.** A choice about
  the product. Nobody has made it, and tonight's shapes are not fit for
  it: a thing for each gap, where the matcher went wrong and a reader said
  that "the same one?" has no sense; an order number that failed its first
  two-writer case; key names made in an hour.

The session first wrote "not yet" on this page, because a log that only
appends keeps its first shapes for good. That holds for the second thing
and not for the first. So a kept run is wanted as the study's log, in the
order given above, and no lane of it is to be called "the code". A fact
on each lane that says it is this experiment's would keep a later reader
from taking it for more.

## What is kept of tonight's own log

The store is gone with the container. Kept as files under
[runs/log/](runs/log/), written by each builder from the read of its
lanes' acts before its runtime stopped: for a lane that a run changed code
in (the loop, the three cases, each writer of the two-writer cases, each
task of the trial), the acts whole and the store's answers, in the order
of the stamps; for a lane that holds a bulk import, one line for each act
(its stamp, its id, the answer, the count of its facts), since those facts
can be made again from the commit. Each folder's `LANES.md` says which lane
is which. One thing is not as that sentence has it: the three replays of
pass C were kept whole by their builder, 25 MB in fifteen files. The
repository holds an index of each, and the whole acts went to you through
the app as one archive ([runs/log/1/LANES.md](runs/log/1/LANES.md) says
which, with its checksum). A run against your depot would not be this log
again: its acts would be new acts, with new stamps and new ids.

## What the run is

The program is `bin/x1` in this folder; its source is `src/x1/`, and
[src/CORE-READY.md](src/CORE-READY.md) says how each call is made. It runs
from the repository's root with a classpath of its own and changes nothing
in `deps.edn`.

Three things in it are tonight's and have to change before it meets a real
depot: the keys (above), and these two:

1. **Who signs in.** `x1.core/open!` signs a stand-in person in through
   `softland.runtime.drive` (a helper of the proofs, in `test-runtime`),
   asks as an agent and says her yes itself. Against the live runtime it
   has to use your own sign-in, made with the command line in your
   `SOFTLAND_HOME`, and an agent that you said yes to. That is a change of
   code in `x1.line` and `x1.core/open!`, not a flag.
2. **The lane's id is written down before the first act.** One run lost
   its lane tonight: the id was only in the JVM, and no read gives the
   lanes that a party holds a permission in. Builder 1 fixed its own runs
   (the id is the first line of each run's file); the import calls should
   do the same.

Then, with the runtime's address in `X1_URL` (tonight's default is
`http://localhost:8500`) and a folder of your own in `X1_SCRATCH`:

```sh
bin=src/proposal/code-in-softland-2026-12-05/bin/x1
$bin census          # git only, writes nothing
$bin pass-b-kept     # the kept trees as parts, into a lane of its own
```

## What it would write

From tonight's runs at commit `26937a0e`. A later commit gives other
numbers.

| what | lanes | acts | facts | things | bytes of text in values |
|---|---:|---:|---:|---:|---:|
| the kept trees, as parts (135 files) | 1 | 112 | 28,239 | 6,232 | 4,586,458 |
| every text file of the repository, as parts (3,551 files) | 1 | 1,239 | 315,118 | 63,303 | 116,546,110 |
| the uses inside the kept trees | 1 | 361 | 91,959 | 30,653 | small |
| the history of the store and its proofs, 97 commits | 1 | 179 to 331 | 25,386 to 67,835 | by the rule of identity | |

Things are files and parts together. Not written, because the store has no
value for them: 317 files that are not text (113,709,133 bytes). Two parts
of the kept trees are over the limit on one value and are cut into chunks.

Every one of these stays in the depot for good, which for an experiment's
log is what you want. A second import after a change of shape does not
take the first away: it adds a second lane, and the first is still there
to be read by whoever holds its id.

## What is to be chosen before any lane is "the code"

In the order the session would take them: the gap (a thing, or a fact of
the form after it); the rule of identity; the prose as a place of its own;
the key names; whether the uses are written as facts at all, or made at
read. By the root page these are not yours: they belong to whoever
writes code into a lane, and Softland owes them a default kept as data.
One way of the last is yours: a module beside the store that makes the
uses from the log. Each is in the report, under "Theirs" and "Yours",
with the session's position for the default and its grounds.
