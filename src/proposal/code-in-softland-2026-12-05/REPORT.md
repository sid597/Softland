# Softland code in Softland: what the night found

Experiment Sheet 1, run 5 to 6 December 2026 in one cloud container. The
subject is the repository at commit `26937a0e`. Every act of the night went
into a store that ended with the container, which you allowed for tonight
because the container cannot reach your depot; the acts are kept as files
under [runs/log/](runs/log/). The branch `claude/lucid-brahmagupta-kw7ryp`
was pushed during the night, on your word; nothing was merged and no pull
request was made. The notebook, in the order things happened, is
[LOG.md](LOG.md); the procedure fixed before the first act is
[PROTOCOL.md](PROTOCOL.md); the page that shows one file as it sits in the
store is [page/index.html](page/index.html).

Three words are used in one way throughout. **Ran** means a program printed
it tonight. **Read** means it stands in the repository's source or docs.
**Judged** means it is a view of the session, or of a builder where named.

## The answer, short

**1. Softland's code can sit in Softland's store today, as text, and come
back as the same files. That was nearly certain before the first run.**
Ran: every text file of the repository (3,551) went in cut into parts
(59,752 parts, 315,118 facts, 1,239 acts, none refused) and came back with
git's own id for each file. The store's own source and proofs (135 files),
brought out of the store as a tree, passed five of the store's proofs with
the same counts as a clean checkout. Judged: a cut
that tiles a text gives the text back if the store returns each value as it
was given, so the run could hardly have failed. It is a check that the
store and the wire lose nothing over 116 MB of text. It is not a finding.

**2. What the runs showed that was not known beforehand** (each is one
repository, one run, and says so where it stands below):

- Over the 96 commits that change the kept source, **57% of the changed
  parts were changed in their prose alone** (the docstring), and docstrings
  are 35% of the source's bytes. One merge carries more than half of those
  changes; without the three largest commits it is still a third. **This
  is Softland's own way of writing:** in six other Clojure repositories the
  same count gives under 3% in four and about 14% in two.
- The **tables that hold code** (14 of 1,160 definitions, among them the
  act's shapes, the rule checks and the commands) **are changed three
  times as often as computation, part for part, and mostly as code.**
  The three other repositories with enough tables to count show the same
  direction, at 1.2 to 3.2 times.
- **A part is finer than a file and coarser than git's lines.** In the one
  real merge of this repository where both sides changed the same Clojure
  files, both changed the same part in 7 files; git stopped in 2 and merged
  5 with no word.
- **In a lane that two writers share, the careless writer wins in both
  orders of sending**, and the careful writer, who named the fact that it
  read, is the one refused.
- (PENDING: the trial, in one sentence.)

**3. The most useful thing the night leaves is a list of what the store
does not yet have for this use,** each met in a run and given below with
the store's own word or the line of source: a write that holds only if the
place is still empty; a read as of a stamp; a way to take a covering fact
away again; any check of what an act says it was based on; a read of "the
places that two lanes both hold"; a read of "what nothing points at"; a
find by text or by the start of a path; a way to find a lane again whose id
was not written down; a change of more than 256 facts taken whole; and a
rule for two parts with one order number.

**4. On "CRUD against pure code in data":** in the trees that were looked
at, a tenth of the definitions are data by their form, and nine tenths are
computation, which stays text. That tenth is mostly the store's
description of itself (its rules, shapes, keys, words and limits: 70 of
119 by their names), and it is where the change is. The code already keeps
a number in one of three places by who may change it: a limit of the floor
is a `def`; a number "with its default" can be given by whoever opens the
store; a lane's settings and every permission are facts. So what those who
use Softland may choose is CRUD already. The floor's own tables can be
made from facts at build, and cannot be read from the store at run, since
the store must know what a fact is before it reads one. Ran, three cases
made from facts: the six limits and the store's keys came back byte for
byte; the command line's table came back as the same forms and not the
same bytes, since a line break is no fact; and a new command was 7 facts
and one run of the maker, and then ran from the tree out of the store.

**5. On research: from tonight's runs as they are, none.** The claims that
held could not have failed. The numbers that could have are from one
repository, or from a first count over six others in which no row was
checked by hand. And nobody read a paper in full. What it is good for is
named in "What research could come of it".

**6. What is yours to decide** is collected at the end. Three of the
things the night ran into you have decided already, and the report says so
where they come up: an experiment's log is kept for good (2 December), the
store takes both of two writers and raises the conflict (27 November), and
time travel comes later (14 October). Most of the rest turned out not to
be rules of the store at all: what makes a piece of code the same thing
tomorrow, whether a gap is a thing, whether the docstring has a place of
its own, and the names of the keys are choices of the tool that writes
code in, and the store took all of them tonight unchanged. Yours there is
the default of Softland's own tools. Open and yours as the store's: when a
read as of a stamp comes, and where facts that can be computed live.

## How the sheet became runs, and where the session was wrong

Your sheet names a task and six lines under "why". The session read three
different things under the task, and kept them apart all night:

1. the code is **stored** in Softland (the store holds the text, and files
   are made from it);
2. the code is **understood** by Softland (one can ask who uses a thing,
   what changed, on what grounds);
3. Softland is **built from** inside Softland (a change in the medium
   becomes a change in the running system).

How much the medium knows about code is a scale: bytes, text, named parts,
relations, a declared model with code made from it, code that the medium
itself runs. Each step up needs something that knows the language. Tonight
went up to the fifth step for three chosen cases, with two outside tools
doing the knowing (a parser's cut, clj-kondo's uses).

A second frame is yours, from June: "we can play around with the idea of
situating and grouping functions in different ways and preserving their
edit, semantic, relational and ofcourse buildable as a cog in wheel
property as well." Four properties, and a run for each: **edit** (the
loop's changes, two writers, the trial), **semantic** (the cut's kinds and
names, the sort), **relational** (the uses as facts), **buildable** (the
tree out with git's ids, the proofs run in it, the second turn).

The first procedure had seven passes and seven guesses. At 19:50, with the
first results in, the session saw that its headline ("comes back byte for
byte") was true by construction, and added runs whose results it did not
know: the id as content, two writers on one file, the second turn, a count
of where changes go, and a trial of an agent that builds with the store
alone. An outside view, asked for with no sight of the session's own (its
page is [runs/related-work/VIEW.md](runs/related-work/VIEW.md)), then
showed that the two-writer run also follows from the store's model page: it
checks that the store does what its page says. Its eleven weak points led to
five more runs (git with a file for each part, the repository's own merges,
a second rater, other repositories, a check of the matcher).

Where the session's view was wrong or changed, in the order it happened:

- **"Byte for byte" is not a result.** See above.
- **A commit's changed parts are not a small share of its files.** Guessed
  under 15% of the changed files' bytes; ran 37.5%. Changes land in large
  parts: namespace docstrings, and functions such as the runtime checks'
  `run!` of 64,053 bytes.
- **Keeping the docstring apart saves few bytes.** Guessed that it would
  cut what parts write to 55 to 75%; ran 86%. Its worth, if any, is in
  telling a change of meaning from a change of words, not in bytes.
- **Plain values do not change less often than computation.** Guessed
  less; ran equal (203 against 200 changes per 100 parts).
- **"A finer grain means fewer conflicts" is wrong as the session would
  have written it.** A part is coarser than a line. A store that holds one
  fact for a function sees two writers at one place where git, merging by
  lines, sees none.
- **"The store lets both writers through" is not a good by itself.** Nothing
  stops, and nothing is destroyed (the log keeps both texts). What is lost
  is the knowledge that two writers disagreed, unless a read gives it.
- **Facts that a client writes and that could be computed are caches.** The
  uses, the code made from model facts and a proof's result are each true of
  one moment. The root page's stop on caching applies; the stack's own
  answer is state that a topology makes from the log.

## What was found, by the lines of your sheet

### "Curious what it would look like"

The page shows `src-store/softland/store/gate/stamp.clj` three ways: as git
holds it (1,511 bytes), as one value (a thing for the file with its path and
its text), and as parts (a thing for the file; four things for its parts: the
`ns` form, a gap, the `defn` of `next-stamp`, a gap; each with its kind, its
name, its order number, its text and a fact that points at the file).

Ran, in numbers. "Kept" is the store, the wire, the command line, the
runtime, Auth, their proofs and `deps.edn`: 135 files.

| what went in | files | parts | facts | acts | came back with git's id |
|---|---:|---:|---:|---:|---:|
| every file, each as one value | 3,868 | | 14,937 sent | 96 | 3,296 files, 17.9% of the bytes |
| every text file, as parts | 3,551 | 59,752 | 315,118 | 1,239 | 3,551 of 3,551 |
| "kept", as parts | 135 | 6,097 | 28,239 | 112 | 135 of 135 |
| the uses inside "kept", as things | | 30,653 things | 91,959 | 361 | (not files) |

([runs/pass-a/RESULT.md](runs/pass-a/RESULT.md),
[runs/pass-b/RESULT.md](runs/pass-b/RESULT.md),
[runs/cut-c/RESULT.md](runs/cut-c/RESULT.md).)

### "how storing in different way than files can work out"

Judged: a file does seven jobs at once. It is a name (the path), an order
(forms in sequence, and in Clojure the order has meaning), a unit of
loading (a namespace), a unit of saving and of conflict (git merges by
lines within a file), a unit of permission, a unit of reading (what one
opens) and a unit of history. In the store they come apart: an id, a fact
for the name, a fact for the order, a fact that points at the file, a place
as the unit of conflict, a lane as the unit of permission, acts as history,
a query as the unit of reading. Which of them must stay together is the
language's to say: in Clojure the namespace stays a real thing.

Ran, what came apart well:

- Every text file comes back from parts. A reader that is given only a
  lane's id finds every file by range reads.
- A change is one fact: `max-facts` from 256 to 300 was one act, answered
  in 282 ms; the tree out then differed from git in that one file, and the
  proof that checks the limits failed in 6 of its 754 checks, as it should.
- Who uses a thing is a read: the four users of `next-stamp` in 16 reads
  and 0.31 s.
- Two lanes over one base give two versions of the code at once, with no
  copy of what they share. For this one case that did what your June line
  describes: "the last commit is its base layer whatever i build on top is
  in the active layer". The two are not one thing. A lane is the store's
  unit of order and of permission; your layer is a group of acts of any
  size. They matched tonight because the program put each group in a lane
  of its own.

Ran, what did not come over, or only with a cost:

- **Bytes.** 317 files are not text, and the store has no value for bytes.
  They are half of the repository's bytes.
- **Large values.** A value holds at most 65,536 bytes. As whole files, 255
  text files are over it. As parts, two parts of "kept" are over it, both
  data files of one form each (125,682 and 379,123 bytes), cut further
  into chunks.
- **The largest function** of the kept trees is 1,483 bytes under the limit
  (`run!` in `test-runtime/softland/runtime/checks.clj`, 64,053 bytes).
- **Five of 814 Clojure and EDN files** could not be cut by the parser (four
  hold `byte/1`-like tokens of the rig, one an invalid keyword); they fell
  back to lines.
- **Order.** Two parts added at the end of one file by two writers got one
  order number. Which came first in the file was decided by the hash of two
  random ids, and the program's two readers disagreed.
- **A change larger than one act.** An act holds at most 256 facts and is
  the unit that is taken whole. Replayed as acts, 40 of the history's 97
  commits needed more than one act, so a reader between two of them sees
  half a commit.
- **The past.** A table holds the current fact at each place. To make the
  tree as it was at an early commit, the program read every act of the
  lane and applied the accepted ones in the order of their stamps.

### "How much can file → DB extraction can work?"

By the steps of the scale, each with what ran:

| step | what does the knowing | how far it went |
|---|---|---|
| bytes | nothing | not at all: no value for bytes |
| text | nothing | every text file under 65,536 bytes as one value; every text file as parts |
| named parts | a parser (rewrite-clj) | 809 of 814 Clojure and EDN files; 1,226 forms in kept source, each with a kind and a name |
| relations | clj-kondo | 30,133 uses and 567 requires; 79.2% of the uses point outside the kept trees (`clojure.core` 66.3%, Rama 12.1%) |
| a declared model | a maker written for each case | three cases (below) |
| code the medium runs | | not tried |

Judged: extraction is complete where it asks nothing about meaning (text,
parts), exact where a tool exists that knows the language (names, uses), and
is design work, case by case, where the meaning is the point (a declared
model). The step from text to parts is free for a language whose forms a
parser can cut; markdown was cut by sections and other text by runs of
lines, which are parts with no meaning.

Three identities came out, as you said in June ("it does come out with 3
identies .... what is the native one and what is derived"). Ran: the 97
commits that touch the store and its proofs, replayed as acts three times,
each time with another rule for what makes a thing the same thing
([runs/pass-c/RESULT.md](runs/pass-c/RESULT.md)). In each the tree at four
commits equals git's.

| | the id is made from the name | an id of its own, kept by a matcher | the id is the content |
|---|---:|---:|---:|
| facts for 97 commits | 47,748 | 67,835 | 25,386 |
| facts for the median commit | 99 | 148 | 72 |
| acts | 256 | 331 | 179 |
| a commit that moves 13 files | 3,689 facts, 15 acts | 199 facts, 1 act | 173 facts, 1 act |
| a word renamed through the tree | 371 facts | 780 facts | 502 facts |
| a past tree | by reading every act of the lane | (the same) | by reads alone |

The session guessed a median of 30 facts or fewer, and that the id of its
own would be the cheapest. Both wrong. The id of its own wrote the most, and
the cause is a fault in the session's own matcher: it matched gaps (blank
lines between forms) by equal text, 29,816 times, and a gap of two newlines
is the same text as a hundred others, so parts were numbered again all
around them. Text that has no identity of its own must not be matched by
its content. A reader that saw 200 of the matcher's rows and not its
reasons agreed with every match by kind and name (50 of 50) and with 46 of
50 by near-equal text; of the 50 matches by equal text, 42 were gaps, where
the reader said that "the same one?" has no sense
([runs/pass-c/matcher-labels.tsv](runs/pass-c/matcher-labels.tsv)).
Judged: the cut gave a gap a thing and an id as it gave a function one,
because the parts had to tile the file. A gap is what lies between two
things. In the kept source 1,232 of the 2,458 parts are gaps. A cut for
keeps would hang the blank lines and comments before a form on that form,
as a fact of its own, and have no thing for a gap.

Judged: which one is native depends on where the truth
lives. While git is the truth, the name is native: it is the only rule that
survives a trip through files with nothing kept on the side, and a rename
is a death and a birth. When the store is the truth, the thing's own id is
native and name and content are facts on it: the writer says which thing it
writes to, and no matcher has to guess. The id as content makes a function
a value and never a place, so none of the store's means that work on
places apply to it.

### "how smth I understand can be CRUD vs having pure code in data"

The session's reading of your two words, which you let stand: under "CRUD"
the store holds the fact and code is made from it; under "pure code in
data" the store holds the text.

Ran, the sort of the kept source's 1,160 definitions
([runs/pass-e/RESULT.md](runs/pass-e/RESULT.md)): 101 values, 4 computed
values, 14 tables with code inside, 1,041 computation. So **10.3% is data
by its form and 89.7% is computation.** By bytes computation with its
docstrings is 76.5% of the source and wiring (`ns` forms, mostly their
docstrings) 13.7%. A second reader, given the rule and 100 forms and not
the program's answers, agreed on 100 of 100; that shows the rule is applied
as a reader applies it, not that the rule is the right reading of "CRUD".

Ran, where the changes went over the 96 commits
([runs/change-rate/RESULT.md](runs/change-rate/RESULT.md)):

| class | parts at the subject | changes | per 100 parts | prose only | code |
|---|---:|---:|---:|---:|---:|
| `ns` forms | 48 | 403 | 840 | 74.7% | 25.3% |
| values | 101 | 205 | 203 | 63.4% | 36.6% |
| tables | 14 | 85 | 607 | 17.6% | 75.3% |
| computation | 1,041 | 2,079 | 200 | 55.4% | 44.3% |

The four most-changed parts: the `ns` form of `softland.store.act` (26
times, once as code), `act/shapes` (18, 16 as code), the declaration's
`rule-checks` (18, 13), `store-keys` (16, 10).

What the tenth is made of: the 119 definitions that are data by their
form, sorted by what their names say. This sorting is the session's, by
name, and not a reading of each one.

| what | definitions | bytes | for example |
|---|---:|---:|---|
| the model: rules, shapes, keys | 25, with 13 of the 14 tables | 25,737 | `act/shapes`, `store-keys`, `rule-checks` |
| the words the system says | 17 | 18,991 | `answers`, `could-nots`, `because` |
| limits | 28 | 6,069 | `max-facts`, `max-value-bytes` |
| named a default by the code itself | 7 | 6,636 | three maps called `default-numbers` |
| times: a wait, a cadence | 12 | 892 | `ping-ms`, `connect-ms` |
| names, patterns, ends of ranges | 30 | 3,812 | `cookie-name`, `token-pattern` |

Read: the code already keeps a number in one of three places. A limit of
the floor is a `def`, and a proof holds its number. A number "with its
default" stands in a map that the program which opens the store can
change: "An opener can give another at `open`" (the read path's nine
numbers, the runtime's fifteen). A lane's three settings (who may read
its acts whole, the lanes it builds on, the keys it marks) and every
permission are facts, written by acts (`src-store/MODEL.md`).

Judged, by who may change a thing and when the change takes effect:

1. **What the floor declares:** the model, the words, the limits: 70 of
   the 119 and four fifths of their bytes. Plain data in the code already,
   with code that reads it. It can be CRUD at build only, and these are the
   parts that change most.
2. **What whoever runs a store sets:** the numbers with a default, the
   times. They guard a machine (how many watches one person may hold, how
   many sign-ins one address may post), so they are mostly not for those
   who use Softland to raise for themselves.
3. **What those who use Softland choose:** a lane's settings, who may do
   what. Facts already.
4. **Computation.** Not CRUD. Text in the store.

So in these trees "what can be CRUD" is mostly answered by the code as it
stands, and little is left to move. The session chose these trees (the
store and what stands next to it), and they are the floor by that choice.
What those who use Softland may want different sits in the tools around
the store and in the product above it (one of the 25 is the command line's
table of commands), and tonight did not look there.

Ran, three cases in which the store holds the fact and the code is made
from it ([runs/pass-e/RESULT.md](runs/pass-e/RESULT.md), part 2). For
each: the facts in a lane `model` over `base`; a maker, which is code
written for the case, reads them and writes the definition's text into
`work`, naming every fact that it read; then the tree out and the proofs.

| case | facts | the made text against the original | a change, as facts | what then happened |
|---|---:|---|---|---|
| the six limits | 23 | the same bytes, 6 of 6 | `max-facts` to 300: one fact replaced | 6 of 754 checks fail, the same six as when the text was changed |
| the store's keys, `store-keys` | 43 | the same bytes | "written again" of one key to false: one fact | 2 of 754 fail: who may write a setting had changed |
| the command line's `commands` | 185 | the same forms, not the same bytes (6,100 against 6,188) | a new command `whoami`: 7 facts | it ran from the tree out of the store and printed what `who` prints |

What did not become a fact, and stayed in the maker as code: the form of
a definition (`(def name "doc" value)`); the order of the entries inside
a map, and their padding; where a line breaks inside an entry, which is
the 88 bytes; and every piece of code inside a table. The commands'
`(value "e")` and `(run-id "id")` stay Clojure text in a value: "the store
holds them and knows nothing of them", in the builder's words.

Judged: the three cases work, and they show what "CRUD" gives and what it
costs. It gives a change that is one fact with a meaning (this limit, this
key, this command), where the change of text is a whole definition
written again. It costs a maker for each table, which is code that has to
live somewhere and be kept true; and it gives up the bytes, unless layout
becomes facts too. The second case shows one thing more: such a fact is
not a description. One fact changed what the gate does. A fact of that
kind needs the care that code gets.

Judged, the way this goes wrong: the more is moved into data, the more the
data needs conditions and the names of functions, until it is a second
language inside the first, and a worse one. Five of the fourteen tables
already hold function literals or names. A row that keeps Clojure text in a
fact is code as text again, at a smaller grain. To make such a row plain
data is to design a vocabulary for it, table by table.

### "How do I optimise for building in softland"

Ran, the loop: the kept trees in a lane `base`, a lane `work` over it,
changes written in `work`, the tree brought out through both, the proofs
run in it ([runs/pass-d/RESULT.md](runs/pass-d/RESULT.md)).

- **The tree from the store builds.** 135 of 135 files with git's ids. The
  store's four pure proofs and the door's proof (Rama) give the same counts
  in it as in a clean checkout: 125, 754, 297, 75 and 292 passed, none
  failed.
- **Three changes, each one act, each seen by the proofs.** `max-facts`
  from 256 to 300: 6 of 754 checks fail, the ones that hold the limit's
  number. `next-stamp` made to give one more: 25 fail, and 2 of the
  permission proof's. A function added to `stamp.clj`: 1 fails, a check
  that counts that namespace's functions. Each was set back, and the tree
  was git's again.
- **A turn** (an act, the tree out, one proof), three times, with the
  machine's load at 26 on four cores: the act 47 to 93 ms; the whole tree
  5 to 10 s (16 reads, 28,239 places); one file alone 1.2 to 2.0 s (81
  reads); the smallest proof 7 to 14 s. So 13 to 24 s a turn. The act is
  under 1% of it, the proof and its JVM 50 to 60%, the reads the rest. The
  session guessed under 15 s with over 80% in JVM and proof: not held
  under this load, and not measured on a quiet machine.
  A second set of times on a quiet machine was not run.
- **A read kept live works.** A watch on one place and one on the whole
  lane each got the change 230 to 260 ms after the write. It pushes a
  place, not a file: to make one file again the program still reads the
  file's other parts.
- **Undo has no clean form.** Three ways to take a change of `work` back at
  one place: write the base's text again in `work` (it reads right, and
  the place is still `work`'s, so a later change of the base stays hidden
  behind it); retract in `work` (the place then holds nothing, the base's
  text does not come back, and the file could not be made:
  `:a-part-without-text`); read through `base` alone (drops every change
  of `work`, not one). The store has no fact that says "this lane holds
  nothing here, look below".
- **The second turn: three times yes.** A runtime was started from the
  tree that came out of the store, with that tree's own code on its
  classpath. Its store took the kept trees in (112 acts, all accepted,
  28,239 facts), and the tree that it gave back had git's ids, 135 of
  135. Since the first tree was already git's byte for byte, this could
  fail only in the starting (another folder, another classpath), and it
  did not. On its first run the program did not keep its lane's id and
  had to run again: the second time in the night that a lane could not be
  found again.

What was awkward in the loop, as the builder met it: a run is one sitting,
so each new program asks to be lent each lane again, and which lane is
`base` and which `work` is kept in a file outside the store; one file
needs one read and then one more for each of its parts; adding a function
needs an order number and a second fact (the file's count of parts) kept
true by hand; and the proofs are not partial, so one changed number takes
every proof, each in a fresh JVM. The cost of a turn is the build, as it
is with files.

(PENDING: the trial: an agent with the store alone against an agent with
files, three tasks, one run each.)

Ran, two writers on one file, six cases, beside git
([runs/two-writers/RESULT.md](runs/two-writers/RESULT.md)). "Shared" is one
lane that both write in; "a lane each" is read through both.

| case | git, by lines | git, a file for each part | shared, place empty | shared, place held | a lane each |
|---|---|---|---|---|---|
| 1 two functions far apart | merged | merged | both taken | both taken | both taken |
| 2 the same function | stops | stops | both taken; the first sent is lost, no word | the second sent is refused | both taken; the nearer lane is read, no word |
| 3 both add at the end | stops | merged (order in the names); stops (order in one file) | both taken; no fact decides the order | | both taken |
| 4 neighbours | merged | merged | both taken | both taken | both taken |
| 5 one renames, one calls the old name | merged, broken | merged, broken | broken | broken | broken |
| 6 the second names nothing | stops | stops | as 2 | both taken; the careless one is read in both orders | as 2 |

Judged from the cells: what the grain alone gives is case 3. What is the
store's own is cases 2 and 6: a write that names no current fact becomes
current. Git protects a writer who does nothing; the store protects only a
writer who names what it read, and only inside one lane, and only where
the lane already holds the place (a fact of the base can be covered, never
replaced: `:replaced-fact-not-current`). Case 5 is beyond any store of
text: the caller holds the old name as text.

Judged, an answer to your line as far as the night reaches. In the order
of what each would save:

1. **The build is the cost of a turn, and the store is not.** The act took
   under a tenth of a second, and the push of the change to a watcher a
   quarter of a second. Everything else in the 13 to 24 s was making a
   tree of files and starting a JVM to run every check on it. Not run,
   and the session's guess for the next sheet: a process that stays up,
   holds the code, takes a changed part from a watch and loads it, and
   runs only the checks that reach that part (who uses a thing is a read
   already). The two ends of that turn were measured tonight, at 0.05 to
   0.09 s and 0.23 to 0.26 s. What lies between was not built. Its known
   trap is a process that has drifted from the code, so the whole build
   from the tree stays as the check that counts, as it is with files.
2. **Reads that code asks for and the store lacks:** a find by text, by
   the start of a path, by two keys at once; one file in one read.
   (PENDING: what the trial's agent spent on them.)
3. **For more than one writer, build what you decided on 27 November:**
   the store takes both and raises the conflict. Until then a second
   agent in one lane is safe only if every writer names what it read.
4. **Keep git as the place of truth until 2 and 3 are there.** Over files,
   the store gave tonight: who uses a thing as a read, two versions with
   no copy, a change pushed live. It took away: a find by text, an undo,
   and git's merge of two changes that lie apart inside one function.

### "generalisation ... vs future work"

Judged: any import of anything answers six questions, and code is the easy
subject for two and the hard one for another.

1. **The cut:** what is one thing. (Code: a parser gives it exactly.)
2. **Identity over time:** what makes this thing the same thing tomorrow.
3. **Order:** where a thing stands among its neighbours, and who decides
   when two take one place.
4. **References:** what points at what, and whether that is said or
   computed.
5. **The way back out:** whether the old form can be made again. (Code: it
   can be checked by building, and it is not optional, since the tools
   want files.)
6. **Where the truth lives** while both forms exist.

Judged, what of the night carries over to things that are not code (an
outline, a paper, a graph of claims):

| what the night met with code | for anything else put into Softland |
|---|---|
| what lies between two things is no thing (the gaps) | the same for the blank between two paragraphs |
| three rules of identity, and a matcher that guesses | the same three, and worse: a paragraph has no name to match by. A thing that is born in the store never needs the matcher |
| order as a number failed with two writers | every list, outline and document has an order. The store has no rule for it, and the first two people who write in one outline will meet what the two writers met |
| what points at what is exact where a tool knows the language | for prose it is said by the writer (a link) or guessed; where facts that can be computed live is the same question |
| the way back out is required, and a build checks it | needed only while another tool holds the truth. Nothing checks it as a build does |
| a part is coarser than a line | for prose a paragraph is the natural part, and nothing finer exists to compare with |

The line on order is the most general thing the night found. It is not
about code. Seen from the store it is the same lack as in the two-writer
cases: nothing lets a writer say "only if this place is still as I saw
it" about a place that it does not hold yet.

Ran, to see what of the counts is this repository's own: the same count
over the most recent commits of six public Clojure repositories
([runs/other-repos/RESULT.md](runs/other-repos/RESULT.md)).

| repository | commits | values and tables, of definitions | tables to computation, changes per part | prose only, of changes to computation |
|---|---:|---:|---:|---:|
| Softland | 96 | 10.3% | 3.0 | 55.4% |
| ring | 45 | 5.6% | (too few tables) | 14.7% |
| next-jdbc | 37 | 7.0% | (too few) | 13.6% |
| sci | 262 | 4.4% | 1.2 | 0.7% |
| malli | 59 | 1.8% | (too few) | 2.8% |
| clj-kondo | 153 | 5.5% | 3.2 | 2.9% |
| penpot | 300 | 15.5% | 1.2 | 1.7% |

What is Softland's own: that half of the changes to a function are changes
of its prose, and that plain values change as often as computation
(elsewhere none to half as often). What is shared, as far as six
repositories can say: a small share of the definitions is data by its
form, and where a repository has tables that declare things, they change
faster than its computation. The limits are real: six repositories,
windows from seven weeks to twenty months, a rule that reads form and not
meaning, and no row checked by hand.

## What the store refused, and what it lacks for this use

Each line: what was met, in which run, and the store's own word or source.
None of these is a fault of the store against its own page. They are what
this use asks of it. Whether the store should have each is yours.

The store's own model page already says several of these plainly, under
"What cannot be got back" and "Not decided, and not built"
(`src-store/MODEL.md`): a fact that was replaced; every fact under one key
in one read; a computation over facts; keeping concurrent replacements of
one fact "to raise the conflict at read". The night met them in use.

**Refused, with the word:**

| what was sent | the answer | where |
|---|---|---|
| a value over 65,536 bytes (a whole file) | the gate: `:value-too-large`, 37 acts | pass B |
| a value with a run of over 65,536 characters and no blank | the wire, before any gate: `{:could-not :read-the-frame :why :a-token-too-long}` | a probe; no file of the subject met it |
| an act in a lane that names a fact of the lane's base in `:replaces` | the gate: `:replaced-fact-not-current` | two writers |
| a second write that names a fact which is no longer current | the gate: `:replaced-fact-not-current` | two writers |
| a read of what a party holds, with no lane named | the read path: `{:could-not :read-the-query :why :lanes-not-named-one-way :at :lanes}` | pass C |
| a range of more than 20,000 places | a word in place of an answer; the program cut the range in 16 | pass B |

**Not there, and what it cost tonight:**

| what this use wanted | what the store has today | what it cost | where |
|---|---|---|---|
| a value that is bytes | no value for bytes | 317 files, half of the repository's bytes, stayed outside | pass A |
| "write this unless the place holds something" | "A fact that names nothing to replace becomes current: the last in the lane's order wins" (the model page) | 67,858 reads before 25,386 facts when the id is the content; two parts with one order number; a covered fact lost with no word | pass C, two writers |
| to replace or take away a fact of the base from a lane above it | "a fact of the base can only be covered" (the model page) | a careful writer in a fresh lane is no better protected than a careless one | two writers |
| a check of what an act says it read | an act's `:based-on` "is what its maker says that it saw, and no gate checks it"; "no read gives `:based-on` back" | the one read that showed a clash (`raised` with `l1,l2`) showed it only because the builder's acts carried `:based-on`, which the command line's `write` does not put on an act | two writers |
| "the places that two lanes both hold" | `raised <thing> <key> --lanes a,b`, for one place that the asker already knows | a reader must know beforehand where to look | two writers |
| the tree as it was at a stamp | a table holds the current fact at each place | all 258 acts of a lane read in pages, and the 70 accepted applied in order, for one past tree | pass C |
| a change of more than 256 facts taken whole | an act is the unit taken whole, 256 facts at most | 40 to 46 of 97 commits were more than one act: a reader between two sees half a commit | pass C |
| "what nothing points at" | a read of what points at one thing | 1,043 reads and 18.4 s for the unused definitions of the kept trees | cut C |
| find by text, or by the start of a path | reads by place, thing, range, and what points at a thing | the bench's `scan` and `files` read all of the lanes each time: 16 reads, 28,239 places, 5.1 MB | the trial's bench |
| a read that asks two keys at once | one key for each read | "the part named `max-facts` of this file" cannot be asked; the loop made ids from names to get round it | the loop |
| to find a lane again | `:held` reads one named lane; no read gives the lanes that a party holds a permission in | a lane whose id the program lost was lost, twice in the night; each run was made again | pass C, the second turn |
| an order for two parts with one order number | no rule | the file came out in two orders from two readers | two writers |
| a value for a regex | none | four values of the kept source are regexes | the sort |
| to take a covering fact away, so that the lane below shows again | a retract, which holds the place as "nothing here" | after a retract in the upper lane the file could not be made (`:a-part-without-text`); the only way back is to write the lower lane's text again | the loop |

Judged: the first seven lines are one thing seen from several sides. The
store's unit of care is a place in one lane, guarded only when the writer
names what it read. Code asks for care across places (a rename), across
lanes (two agents), and across time (the tree as it was). The store's own
page has "conflict at read" as not decided; this use is a reason to decide
it.

## The guesses

The session wrote twenty guesses, each before its run (seven in the
procedure, thirteen in the notebook). The outside view pointed out that
several could not fail. So each is marked here: **fixed** when the result
follows from how the store or git is specified, and **open** when it could
have come out otherwise. Only the open ones say anything about the
session's judgment.

| | the guess, short | kind | what ran | |
|---:|---|---|---|---|
| 1 | at least 99% of text files come back from parts; at most five forms over the limit | fixed; open | 3,551 of 3,551; two parts over, both data | held |
| 2 | at least 98% of Clojure files are cut by the parser | open | 809 of 814, 99.4% | held |
| 3 | the median commit writes 30 facts or fewer; the two rules within 10% without a move; a move costs the name rule over 20 times | open | 99 and 148 facts; 59 of 97 commits; 18.5 times | not held, all three |
| 4 | the tree from the store passes the same proofs; a turn under 15 s, over 80% of it JVM and proof | fixed; open | the same counts in five proofs; 13 to 24 s at a load of 26, 50 to 60% JVM and proof | held; not held under load |
| 5 | 10 to 20% of definitions are values and tables; computation over 85% of the bytes | open | 10.3%; 76.5% of all bytes, 91.1% of the definitions' bytes | held at the edge; not held |
| 6 | 60% or more of the uses point outside | open | 79.2% from the kept source | held |
| 7 | 70% or more of the program's lines know no format | open | 77.6%, by the session's own sorting of files | held, weakly |
| 8 | past trees by reads alone under the id as content; it writes 1.5 to 3 times the facts of an id of its own; some hundreds of reads a commit | fixed; open; open | yes; half as many; a median of 382 | held; not held; held |
| 9 | the second turn: three times yes | fixed, nearly: the first tree was already git's | three times yes | held (says little) |
| 10 | the six two-writer cases, cell by cell | fixed | every cell as guessed | (says nothing) |
| 11 | values and tables take 5 to 12% of the changes; tables at least twice computation; values less | open | 10.6 to 12.5%; 3.0 times; equal | edge; held; not held |
| 12 | at least 30% of the changes to computation are prose only | open | 55.4%; 31.8% without the three largest commits | held |
| 13 | the trial: both finish; the store's agent takes at least twice the time; fewer bytes read on two tasks, more on one | open | (PENDING) | |
| 14 | a median commit's changed parts are under 15% of its files' bytes | open | 37.5% | not held |
| 15 | the diff 1.5 to 2.5 MB; whole files 5 to 9 times; parts 2 to 4 times; prose apart 55 to 75% of parts | open | 1.6 MB; 8.2; 3.5; 86% | three held; one not |
| 16 | other repositories: values and tables 5 to 15%; tables one to two times computation; prose only under 15% | open | three of six; two of three; six of six | partly; partly; held |
| 17 | git with a file for each part stops in case 2 alone, or in 2 and 3 with the order in one file | fixed | as guessed | (says nothing) |
| 18 | own merges: different files in at least 70%; the same part in at most three | open | 2 of 3 merges; 1 | not held; held; three merges are no rate |
| 19 | a second rater agrees on at least 90 of 100 | open | 100 of 100 | held |
| 20 | the matcher: 98, 95, 80 right of 100 by rung; at most 5 of 50 "new" had a part before | open | 50 of 50; (wrong question: 42 of 50 are gaps); 46 of 50; none | held; no answer; held; held |

Counted over the open parts that have run: the session was right about how
much of the code is data by its form, how far the tools reach, and the
size of the diff; and wrong about almost every cost: facts for a commit,
which rule of identity is cheapest, how much of a file a commit touches,
what keeping the prose apart saves, how often plain values change. Its
sense of the store's rules was sound, and its sense of the quantities was
not.

## What research could come of it

You asked to see how this is thought through, so here is the test the
session used, in plain words. A piece of research is three things: a
sentence that could have turned out false; a way of checking it that
someone else can repeat; and people outside the project who did not already
know the answer.

Tonight against that test:

- **Could it have turned out false?** The storage results could not. The
  two-writer table could not either: it follows from the store's model
  page. The counts could (where changes go, the prose, the merges, the
  trial), and several of the session's guesses about them did fail. But a
  count from one repository describes that repository.
- **Can someone repeat it?** Yes. The commit, the program and the commands
  are in this folder, and each result file begins with how to make it
  again. This part is in good order.
- **Did people outside already know?** For most of it, probably yes, and
  the session cannot say more than "probably". The outside view lists
  thirty-five earlier works: code kept in a database and not in files,
  history at the grain of a function, reads through an ordered list of
  layers (its oldest row is from 1980, and uses the words "layers" and
  "contexts"). It could open no page from this container, so every row is
  a search summary or recalled. The session checked three by a search of
  its own: they exist and say that in kind. **Nobody read a paper in full
  tonight, so nothing here may be called new.**

So, the kinds of thing that could come of it, with what each would take:

1. **Knowledge for building Softland. Yes, now, and it is the real yield.**
   The list of what the store lacks for this use; that a gap is no thing;
   that a part is coarser than a line; who may change which of the code's
   data. None of it is research. All of it changes what gets built.
2. **A measurement: where do changes go?** Sentence that could be false:
   "in a code base, the tables that declare its model are changed several
   times as often as its computation, and a large share of all changes to
   code are changes to its prose alone." It needs only git, no store, no
   money, days of work. Tonight's pilot on six other repositories says:
   the first half holds in direction in the three that have enough tables
   (1.2 to 3.2 times), and the second half is Softland's own (under 15%
   everywhere else). So the sentence that survives is about tables, and it
   stands on three repositories. The session recalls that how comments
   and code change together has been studied for years in the field that
   mines repositories; it has not checked tonight. Worth a week only if a
   reading of that field finds the count by class of definition missing.
3. **A controlled comparison. This is the one with a real claim.** Agents
   work at once on one code base. What differs between the arms is what a
   write is checked against: nothing; the file; git's lines; the
   definitions that the agent read. What is measured: work lost with no
   word, builds broken, and work refused that then has to be done again.
   Tonight gives the hypothesis its shape and a reason to doubt the easy
   answer: at the grain of a part the store would have stopped 7 files of
   the one real merge where git stopped 2. A finer check catches silent
   merges and also refuses more. Whether what it catches is worth what it
   refuses is not known, and it could come out against the store. The
   outside view sizes it at six to ten weeks and about 2,400 paid runs, on
   task pairs that exist; it says such comparisons exist at the grain of a
   file, so the open variable is the grain. Spending is yours to decide.
4. **An essay on a system that holds its own source.** Not before the
   store has been the place of truth for real work for two or three
   months. Tonight nobody worked in it.
5. **A benchmark. No.**
6. **The way of working itself:** a guess written before each run, and a
   view from outside that sorts the guesses into those that could fail
   and those that could not. Worth keeping for the next sheet. One night
   is no evidence for a method.

The session's position: do 1. Let 3 follow the product, not lead it: the
store's own page has conflict at read as not decided, this night is a
reason to decide it, and the comparison is then the test of that decision,
which Softland needs whether or not anyone writes it up. Keep the counting
program for 2; it runs on any Clojure repository.

**What would make the next sheet an experiment.** You asked what you should
help with. Tonight's sheet asks "what would it look like", and the honest
form of an answer to that is a description, which the page gives. For a
verdict, a sheet needs four more lines from you, written before the run:

- one sentence that you believe and that could turn out false;
- what you would do differently if it did;
- against what it is compared (files, git, another design of the store);
- your own guess of the number.

The procedure left a place for your guesses beside the session's. The
session's own were wrong often enough tonight to show what they are for.

## What tonight cannot show

- Whether working this way is better, for you or for agents. Nobody worked
  in it; the trial is one run of each agent on three small tasks.
- Anything about speed on a real cluster. Every time is from an in-process
  cluster on a four-core machine with up to six builders beside it.
- Whether the key names and shapes are right. They were made in an hour to
  get the runs going.
- How often each two-writer case happens in real work. The repository's
  own history gave one merge to look at.
- Whether an agent that learned on files does well in a store whose tools
  were made over years and not in an hour.

## What is yours to decide

The session gives its position and the grounds, for you to turn. Nothing
here was built or written into a page of decisions. Before this list was
fixed each position was held against the questions of the project's own
review page (`.claude/skills/design-pitfalls`): what do all the options
take as given, where does the leading one break on a hostile case, where
does its neighbour win, and whose choice is it. Four positions changed
under that (2, 5, 6 and 8), and the list says how. Three kinds of owner
come out: what is a rule of the store or a word of the product is yours;
what a tool that writes code may choose for itself is the tool's, with a
default that is yours only for Softland's own tools; and what was decided
already is named as decided.

1. **The experiment's log in the live depot: yes, as an experiment's log.**
   You decided on 2 December that experiments run in the live depot and
   their logs are kept: "the whole value of experiments is the log of
   experiments so it can be evaluated in future as well its a study in of
   itself". Tonight was the exception you allowed. The session first wrote
   "not yet" here, because a log keeps its first shapes for good and
   tonight's were made in an hour. That mixed two things. The log of an
   experiment is wanted whatever its shapes. The lane in which Softland's
   code lives from then on is another thing, and nobody has chosen it. So:
   run the program against your depot when you want the study kept there,
   and let no lane of it be called "the code". What is open below (2, 5,
   6, 8) is about that second thing. [RERUN.md](RERUN.md) says how to run
   it, what has to change in the program first, and what it would write.
2. **What makes a piece of code the same thing tomorrow: not a rule of
   the store.** The session first put this to you as a pick among three.
   It is not one. All three rules ran on the store as it is, and could
   stand side by side in one lane: the store takes an id as the writer
   gives it. So this is a choice of the tool that writes code in. What is
   yours is the default of Softland's own tools, and the word for it.
   The session's default: an id of its own, given at birth, with the name
   and the text as facts on it. It is the only rule under which a rename
   is one fact and the store's care for a place means care for a function.
   Where it breaks: two writers who each add a function of one name get
   two things and no clash, where ids made from names would meet at one
   place; and the store has no read for "two things of one name in one
   file", since a read asks one key. A writer that sends its "add" again
   after a wait ran out must send the same id again, or it adds twice.
   Where a neighbour wins: while git is the truth, which is today, the id
   from the name wins, since no other id survives a trip through files,
   and a rename is then a death and a birth. For code that never changes
   once written (a library at one version) the id as content wins: it
   wrote the fewest facts (25,386 against 47,748 and 67,835) and gives
   every past tree, and it gives up the place, so under it every writer
   meets every other at one head, as on a git branch.
3. **A read as of a stamp.** You said on 14 October: "time travel will do
   later". The night gives the "later" a first user. The one thing that
   only the id as content gave (a past tree by reads alone) would be given
   to every rule by a read that answers "what did this lane hold at stamp
   n". The log has the stamps. How it is built is the store's design, not
   tonight's.
4. **Two writers of one fact: decided, not built.** On 27 November you
   answered this (question 10 of the permissions page): "they should be
   raiesed and decisions lay on that group or lane or whatever but we are
   not conflating in the system and making decision for them ofc we can
   have a defult ones." It stands there as: the store takes both and
   raises the conflict. The store's model page lists the keeping of
   concurrent replacements as not built. The night shows what the store
   does today in place of what you decided: where the second writer named
   what it read, it is refused (`:replaced-fact-not-current`); where it
   named nothing, or the lane was fresh, both are taken and nothing is
   raised. So this is not a new question for you. It is a reason to build
   what you decided, and the night has three things for whoever builds it:
   - It can be drawn at read from what the log holds, with no new stored
     thing. Inside a lane, the lane's own order says which fact was
     current when each act was decided, so "this fact became current over
     one that it did not name" can be computed.
   - Across lanes it rests on what the writer says it read (`:based-on`),
     which no gate checks and no read gives back today, and which the
     command line's `write` does not put on an act. So a writer that says
     nothing, or says it wrongly, is not caught there: across lanes the
     raising can only miss, it cannot refuse.
   - A caution for the default: at the grain of a part it would have
     raised 7 files of the one real merge, where git raised 2. Which
     grain raises, and what is done about a raised one, is for those who
     use the lane, as you said.
5. **The prose as a place of its own: a setting of the cut, and a default
   for Softland's own code only.** The session first wrote a plain yes.
   The count from six other repositories turned it: there under 15% of the
   changes to a function are changes of its words, so for code in general
   the split buys little. Here it is 55%. What it gives here: a read can
   show "these words are older than this code" from the stamps of the two
   facts, with nothing new stored; and a change of words can be told from
   a change of code. What it costs: the way back out is no longer a
   joining of parts, since a docstring sits inside its form and the tool
   must know where to put it; and two writers, one on the code and one on
   the words, are both taken, at two places, which is case 5's "merged,
   broken" at a smaller grain. Not for the bytes: it saves 14%. Not run
   tonight as a tree brought back: the 14% is a count.
6. **Where facts that can be computed live.** The uses, code made from a
   model, a proof's result. The session first wrote this as an either/or.
   It is a range, by who computes and where the result stands:
   - the reader, at read, with a tool outside (clj-kondo over the tree
     out). Nothing is stored and nothing is stale; each asking costs the
     tree out, 5 to 10 s tonight;
   - a tool that writes them as facts in a lane of its own, each act
     saying which stamp of the code it was made from. A reader can then
     tell stale from current. This is what the trial's bench did, without
     the stamp. It is a cache by the root page's word, and the page's stop
     applies: a new session examines it before anyone builds on it;
   - a module beside the store that makes them from the log, as Rama makes
     any table. Current by how it is built. It puts a parser of one
     language next to a store that "computes nothing over what they say",
     so it stands beside the store and not in it.
   Position: the first, until the store is the place of truth for code;
   then the third for what many readers ask (who uses this), and never
   facts written by a client with no stamp. Which facts get which is a
   decision about what the store is, so yours.
7. **The names of the keys and the shape of a part.** `:file/path`,
   `:part/of`, `:part/order`, `:part/kind`, `:part/name`, `:part/text`
   were the session's, to get runs going. Order as a number between
   neighbours failed its first two-writer case.
8. **The floor's own tables, made from facts at build: possible, and not
   where to start.** The session first wrote that this is where "CRUD"
   pays first, because these are the most-changed parts. Held against the
   review page it does not stand. The floor is what must hold when each
   fact is wrong, so at run it cannot be facts. At build it can, and then
   two things follow. Building the store needs a store, so a first copy
   stays a file. And whoever may write in that lane changes the floor's
   rule at the next build, so the facts need the same review that code
   gets. What is gained is a read and a history at the grain of a row.
   The three cases of the night show both sides: two tables came back
   from facts byte for byte and the third as the same forms, and in the
   second a single fact changed who may write a setting. Where CRUD at
   run is wanted, the code has
   it already (a lane's settings, permissions), and what is left for those
   who use Softland to choose sits in the tools around the store and in
   the product above it. You raised one such case yourself, how the
   command line reads a bare word: "why is it being done in code and not
   code as data directly in softland?" (quoted on the review page, at its
   question 11). Position: start there, with one
   default of one tool kept as facts and read at run, and leave the floor
   as code until the store has been the place of truth for code for a
   while.

## Who did what, and where everything is

The session planned the runs, wrote every brief and every guess, judged
each result and wrote this report. Six builders wrote and ran the
programs, each from a brief that is in [briefs/](briefs/), and none of them
committed. One outside view, one second rater and one labeller of the
matcher each saw only what their brief names. Two agents ran the trial. An
examiner was asked to break this report before you read it; what it found,
and what was changed for it, is the last entry of the notebook.

What went wrong in the running, each in the notebook at its time: the
session guessed the clock several times in place of reading it; one
builder lost a lane's id; the kernel killed one runtime for lack of memory
at 20:32, which took the trial's store and one builder's lanes with it;
and the session's own wrapper for the trial's checks did not parse. No
result file was lost.

| what | where |
|---|---|
| the notebook, in order, with every guess before its run | [LOG.md](LOG.md) |
| the procedure, fixed before the first act | [PROTOCOL.md](PROTOCOL.md) |
| the page | [page/index.html](page/index.html), built by `page/build.py` |
| the program | `bin/x1`, `src/x1/`; how to call it: [src/CORE-READY.md](src/CORE-READY.md) |
| the census; in and back out | [runs/pass-a/](runs/pass-a/RESULT.md), [runs/pass-b/](runs/pass-b/RESULT.md) |
| the parser's cut; the sort and the three cases | [runs/cutter/](runs/cutter/RESULT.md), [runs/pass-e/](runs/pass-e/RESULT.md) |
| the uses; the uses as things in the store | [runs/relations/](runs/relations/RESULT.md), [runs/cut-c/](runs/cut-c/RESULT.md) |
| commits replayed three ways; the matcher judged blind | [runs/pass-c/](runs/pass-c/RESULT.md) |
| the loop | [runs/pass-d/](runs/pass-d/) |
| two writers | [runs/two-writers/](runs/two-writers/RESULT.md) |
| where the changes go; bytes by grain; the own merges | [runs/change-rate/](runs/change-rate/RESULT.md) |
| six other repositories | [runs/other-repos/](runs/other-repos/RESULT.md) |
| the trial | [runs/trial/](runs/trial/) |
| the outside view | [runs/related-work/VIEW.md](runs/related-work/VIEW.md) |
| the night's acts as files | [runs/log/](runs/log/) |
| a run against your depot | [RERUN.md](RERUN.md) |
