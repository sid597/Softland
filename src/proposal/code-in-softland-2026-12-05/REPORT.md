# Softland code in Softland: what the night found

Experiment Sheet 1, run 5 to 6 December 2026 in one cloud container. The
subject is the repository at commit `26937a0e`. Every act of the night went
into a store that ended with the container, which you allowed for tonight
because the container cannot reach your depot; the acts are kept as files
under [runs/log/](runs/log/) (whole where a run changed code, one line for
each act where a lane holds a bulk import; the three replays' whole acts,
25 MB, went to you as an archive and have an index there). The branch
`claude/lucid-brahmagupta-kw7ryp` was pushed during the night, on your
word; nothing was merged and no pull request was made. The notebook, in the order things happened, is
[LOG.md](LOG.md); the procedure fixed before the first act is
[PROTOCOL.md](PROTOCOL.md); the page that shows one file as it sits in the
store is [page/index.html](page/index.html).

This is the report's second form. An examiner was set on the first, to
break it, and found sixteen things
([runs/examiner/FINDINGS.md](runs/examiner/FINDINGS.md)). Where this text
says "the first draft", it means what the examiner read. Nobody has tried
to break this one.

Three words are used in one way throughout. **Ran** means a program printed
it tonight. **Read** means it stands in the repository's source or docs.
**Judged** means it is a view of the session, or of a builder where named.

## The answer, short

**1. Softland's code can sit in Softland's store today, as text, and come
back with the same bytes. That was nearly certain before the first run.**
Ran: every text file of the repository (3,551) went in cut into parts
(59,752 parts, 315,118 facts, 1,239 acts, none refused) and came back with
git's own id for each file's content. The store's own source and proofs
(135 files), brought out of the store as a tree, passed five of the
store's proofs with the same counts as a clean checkout. Judged: a cut
that tiles a text gives the text back if the store returns each value as it
was given, so the run could hardly have failed. It is a check that the
store and the wire lose nothing over 116 MB of text. It is not a finding.
What did not come back is what was never written: a file's mode. Git's 13
symbolic links come out as plain files that hold the link's path.

**2. What the runs showed that was not known beforehand** (each is one
repository, one run, and says so where it stands below):

- Over the 96 commits that change the kept source, **57% of the changed
  parts were changed in their prose alone** (the docstring), and docstrings
  are 35% of the source's bytes. One merge carries more than half of those
  changes; without the three largest commits it is still a third. **This
  is Softland's own way of writing:** in six other Clojure repositories the
  same count gives under 3% in four, 13.6% in one, and 14.7% in one where
  it is the version text of the project files (2.9% without those).
- The **tables that hold code** (14 of 1,160 definitions, among them the
  act's shapes, the rule checks and the commands) **are changed three
  times as often as computation, part for part, and mostly as code.** Most
  of that factor is size: a table is two and a half times as large as a
  function, and byte for byte the factor is 1.2 (2 for changes of code).
  Two of the fourteen carry 36 of the 85 changes. Of four other
  repositories with ten tables or more, three show the same direction
  part for part (1.2 to 3.2 times), and in one no table changed. Byte for
  byte the four give 2.1, 1.4, 0.4 and none: with size taken out, no
  direction is shared.
- **What is done to the code's declared data is done to its rows.** Of the
  140 changes of code to the definitions that are data by their form, 129
  added, removed or changed rows; 5 changed one plain value; 6 changed
  the fields of the rows or the kind of the whole. In the plain values
  the changed rows are plain data (65 of 75). In the tables they hold
  code or the name of a function (54 of 64).
- **A part is finer than a file and coarser than git's lines.** In the one
  real merge of this repository where both sides changed the same Clojure
  files (9 files), both changed the same part in 7; git stopped in 2 and
  merged 5 with no word.
- **In a lane that two writers share and that already holds the place,
  the careless writer wins in both orders of sending.** Sent last, it
  covers the careful writer's text. Sent first, it makes the careful
  writer, who named the fact that it read, the one refused. Where the lane
  does not hold the place yet, whoever is sent last is read and the other
  is lost with no word.
- **An agent that had the store alone, and no file, finished the same three
  small changes as an agent with files,** all six by the same whole check,
  and by the clock in the same time: 33 minutes each for the three (task
  by task 1.4, 0.9 and 0.5 times the file agent's). The conditions were
  not equal, by the session's own faults, so this says that it can be done
  and nothing about which is faster. Both spent most of their time in the
  same place: the build's check, about five minutes each time.

**3. The most useful thing the night leaves is a list of what the store
does not yet have for this use,** each met in a run and given below with
the store's own word or the line of source: a write that holds only if the
place is still empty; a read as of a stamp; a way to take a covering fact
away again; any check of what an act says it was based on; a read of "the
places that two lanes both hold"; a read of "what nothing points at"; a
find by text or by the start of a path; a way to find a lane again whose id
was not written down; a change of more than 256 facts taken whole; and a
rule for two parts with one order number. They are not all yours: five are
rules of a gate, two are kinds of value, six are reads that a session may
build, and two belong to the tool that writes code in. The section sorts
them.

**4. On "CRUD against pure code in data":** this is the line of your sheet
that the night answered least, and the examiner said so. The session read
your two words its own way (under "CRUD" the store holds the fact and code
is made from it; under "pure code in data" the store holds the text) and
sorted the code by a rule of form. By that rule a tenth of the definitions
in the trees that were looked at are data, and nine tenths are
computation, which stays text. That tenth takes a tenth of the changes:
the first draft's "it is where the change is" was false. By their names,
70 of its 119 are the store's description of itself (rules, shapes, keys,
words, limits). What is done to them is done to rows, so three verbs on
rows would have covered nine in ten of two months' changes to them; in
the plain values the rows are plain, and in the tables what stands in a
changed row is code. The code already keeps a number in one of three
places by who may change it: a limit of the floor is a `def`; a number
"with its default" can be given by whoever opens the store; a lane's
settings and every permission are facts. So what those who use Softland
may choose about the store itself is CRUD already. What they may want to
choose in the tools around it was not looked at, and the one case of
yours that this report quotes is such a choice that sits in code. Ran,
three cases made from facts: the six limits and the store's keys came
back byte for byte; the command line's table came back as the same forms
and not the same bytes, since a line break is no fact; and a new command
was 7 facts and one run of the maker, and then ran from the tree out of
the store. Your line begins "smth I understand". The nearest the night
comes to it: a thing you understand can be CRUD when what is done to it
is done to its rows and the rows are plain. Which things those are for
you, nobody asked; it is the first question of the next sheet.

**5. On research: from tonight's runs as they are, none.** The claims that
held could not have failed. The numbers that could have are from one
repository, or from a first count over six others in which no row was
checked by hand. And nobody read a paper in full. The examiner, asked to
break this judgment too, found it right, "and not too modest", and found
two places in the first draft that were still too proud; both are
changed. What the night is good for is named in "What research could come
of it".

**6. What is yours to decide** is collected at the end, sorted by whose
each thing is. Two things that the night ran into you have decided: an
experiment's log is kept for good (2 December), and time travel comes
later (14 October). A third you have given a direction for, and nobody
has designed it: of two writers of one thing you said on 27 November that
such cases "should be raiesed and decisions lay on that group or lane";
how both are kept is an open entry of the open page (C3), and the store's
model page has it under "Not decided, and not built". One thing the first
draft missed comes first now. By a pick that a session made on 2 December,
and that is yours to turn, no rule of a gate changes after the first kept
act until the rules' edition can be marked. So a kept run of this study
and the gate rules that this study asks for stand in an order, and the
order is yours. Several other things are not rules of the store at all
and belong to whoever writes code into a lane: what makes a piece of code
the same thing tomorrow, whether a gap is a thing, whether the docstring
has a place of its own. Their forms become yours at the moment they would
go into a log that is kept for good.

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

Where the examiner then found the first draft wrong, after the session's
own review had passed it. The heaviest of sixteen:

- **A kept run was offered with no word on what it freezes.** By a pick of
  2 December no rule of a gate changes after the first kept act until the
  rules' edition can be marked. A kept run of this study would freeze the
  gate rules that this study asks for.
- **Two writers was written as decided in one place and as not decided in
  another.** Your words give a direction; "the store takes both" is a
  session's reading of them; the design is an open entry of the open
  page, which the first draft cited nowhere.
- **"Tables are changed three times as often" was mostly size.** A table
  is two and a half times as large as a function. Byte for byte it is 1.2
  times.
- **"It is where the change is" was false.** The tenth of the code that is
  data by its form takes a tenth of the changes.
- **"At run the floor cannot be facts" was too wide,** and against your
  decision of 7 October that a gate reads each key's grammar from its own
  lane.
- **"Three identities came out, as you said in June" put the session's
  three on your line.** Your line answered a page that named three others.
- **"A lane as the unit of permission"** brought back what you cut from
  the lane's sentence on 27 November.
- **The research passage called a comparison "the one with a real claim"**
  when, by the report's own test, it has no sentence that could turn out
  false; and it left out that the study "does not need this store", and
  what it would cost.
- **The sheet's line on CRUD was answered least.** One count was added for
  it after the examiner, with a guess before it.
- Eight small numbers were wrong or said more than their run, and several
  results stood on files that lay only in scratch.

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
as the unit of conflict, permissions as facts of their own (today a
permission's default group is a lane), acts as history, a query as the
unit of reading. Which of them must stay together is the language's to
say: in Clojure the namespace stays a real thing.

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
  unit of order ("What one gate puts in order is a lane", in the sentence
  you approved); your layer is a group of acts of any size. They matched
  tonight because the program put each group in a lane of its own.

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
- **A file's mode.** The program wrote no fact for it, and the compare held
  content ids only. Git's 13 symbolic links come out as plain files that
  hold the link's path (one is in the kept trees, `src-store/AGENTS.md`,
  and the trial's trees show it), and 22 files would lose their executable
  bit.

Not tried, and the examiner is right to say so: every shape that was
stored tonight is a file in pieces. Each part hangs on its file, the
file's order is the only order, and every read made files again. Your
June line asks for more than that: "situating and grouping functions in
different ways". No run kept a grouping other than the file as a stored
thing. The nearest was the trial: its agent never saw a file. It read and
changed parts that a search or a name had found, across files, and files
were made only for the build.

### "How much can file → DB extraction can work?"

By the steps of the scale, each with what ran:

| step | what does the knowing | how far it went |
|---|---|---|
| bytes | nothing | not at all: no value for bytes |
| text | nothing | every text file under 65,536 bytes as one value; every text file as parts |
| named parts | a parser (rewrite-clj) | 809 of 814 Clojure and EDN files; 1,226 forms in kept source, each with a kind and a name |
| relations | clj-kondo | 70,109 uses on 30,133 distinct edges, and 567 requires. From the kept source alone, 79.2% of 16,056 uses point outside it (`clojure.core` 66.3%, Rama 12.1%); from all of "kept", proofs included, 59.0% |
| a declared model | a maker written for each case | three cases (below) |
| code the medium runs | | not tried |

Judged: extraction is complete where it asks nothing about meaning (text,
parts), as good as the tool where a tool exists that knows the language
(names, uses), and is design work, case by case, where the meaning is the
point (a declared model). "As good as the tool" has a hole that ran: for 7
functions written with a `declare` before them, the uses joined the
`declare` and not the function, so the store's answer to "which
definitions of `src-store` does nothing use" was 20 where the tool's own
file says 13. The step from text to parts is free for a language whose
forms a parser can cut; markdown was cut by sections and other text by
runs of lines, which are parts with no meaning.

Your June line on code says: "it does come out with 3 identies .... what
is the native one and what is derived". It answers a page that named three
structures which code arrives with: git, names, and the reference graph.
The session ran three rules of its own for what makes a thing the same
thing, and they are not those three: an id made from the name, an id of
its own, and the content as the id. An id of its own is not among yours,
and the reference graph is not among the session's. What the runs were
held against is your question: which is native, and which derived. Ran:
the 97 commits that touch the store and its proofs, replayed as acts
three times, each time with another rule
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
own would be the cheapest. Both wrong. The id of its own wrote the most.
The session's reading of why is a fault in its own matcher: it matched
gaps (blank lines between forms) by equal text, 29,816 times, and a gap of
two newlines is the same text as a hundred others, so parts were numbered
again all around them (25,930 of its 36,452 replacing facts are order
numbers). That is a count. The matcher was not mended and run again, so
no run shows this rule cheap. Text that has no identity of its own must
not be matched by its content. A reader that saw 200 of the matcher's rows
and not its reasons agreed with every match by kind and name (50 of 50)
and with 46 of 50 by near-equal text; of the 50 matches by equal text, 42
were gaps, where the reader said that "the same one?" has no sense
([runs/pass-c/matcher-labels.tsv](runs/pass-c/matcher-labels.tsv)).
Judged: the cut gave a gap a thing and an id as it gave a function one,
because the parts had to tile the file. A blank gap is what lies between
two things, and has no identity. Not every gap is blank: by the examiner's
count over the reader's notes, the gaps that hold a section's or a file's
header in a comment were judged as things (7 of the 8 "same" by equal
text, 22 of the 46 by near-equal text). In the kept source 1,232 of the
2,458 parts are gaps. A cut for keeps would have no thing for a blank
gap, and would have to say where a header belongs: hung on the form after
it, it goes where that form goes.

Judged: which one is native depends on where the truth
lives. While git is the truth, the name is native: it is the only rule that
survives a trip through files with nothing kept on the side, and a rename
is a death and a birth. When the store is the truth, the thing's own id is
native and name and content are facts on it: the writer says which thing it
writes to, and no matcher has to guess. That ran once, in the trial: the
agent wrote to parts by their ids, and in its rename the function kept its
id. It was not one fact: 14 facts in 9 acts, the function's text and name
and the text of each part that used the old name. The id as content makes
a function a value and never a place, so none of the store's means that
work on places apply to it.

### "how smth I understand can be CRUD vs having pure code in data"

The session's reading of your two words: under "CRUD" the store holds the
fact and code is made from it; under "pure code in data" the store holds
the text. You let it stand by a yes to a list of defaults, so it is the
session's reading and no more. Your line begins "smth I understand", and
the session did not ask which things those are. This is the line of the
sheet that the night answered least.

Ran, the sort of the kept source's 1,160 definitions
([runs/pass-e/RESULT.md](runs/pass-e/RESULT.md)): 101 values, 4 computed
values, 14 tables with code inside, 1,041 computation. So **10.3% is data
by its form and 89.7% is computation.** By bytes computation with its
docstrings is 76.5% of the source and wiring (`ns` forms, mostly their
docstrings) 13.7%. The rule reads form and not meaning: written-out data
with no symbol and no call is a value, and written-out data that holds
function literals or the names of functions is a table. A second reader,
given the rule and 100 forms (all 14 tables among them) and not the
program's answers, agreed on 100 of 100 ([runs/rater/](runs/rater/));
that shows the rule is applied as a reader applies it, not that the rule
is the right reading of "CRUD".

Ran, where the changes went over the 96 commits
([runs/change-rate/RESULT.md](runs/change-rate/RESULT.md)):

| class | parts at the subject | changes | per 100 parts | prose only | code |
|---|---:|---:|---:|---:|---:|
| `ns` forms | 48 | 403 | 840 | 74.7% | 25.3% |
| values | 101 | 205 | 203 | 63.4% | 36.6% |
| tables | 14 | 85 | 607 | 17.6% | 75.3% |
| computation | 1,041 | 2,079 | 200 | 55.4% | 44.3% |

The most-changed parts: the `ns` form of `softland.store.act` (26 times,
once as code), the `ns` form of `record.rows` (21, 3 as code), `act/shapes`
(18, 16) and the declaration's `rule-checks` (18, 13). `store-keys` has 16
(10 as code), in seventh place with two others.

Part for part a table is changed three times as often as a function
([runs/change-rate/by_byte.py](runs/change-rate/by_byte.py) prints what
follows from the two result files). A table is also the larger thing:
1,532 bytes on average against 615. For
each 1,000 bytes at the subject, tables were changed 4.0 times,
computation 3.3, values 5.1 and `ns` forms 3.5; for changes of code alone,
tables 3.0 and computation 1.4. So byte for byte the factor is 1.2, and 2
for code. Two of the fourteen tables, `act/shapes` and `rule-checks`,
carry 36 of the 85 changes. And the data by form all together (values,
computed values, tables) is 9.7% of the forms and takes 11.4% of the
changes: about its share. Computation takes 78%.

What the tenth is made of: the 119 definitions that are data by their
form, sorted by what their names say
([runs/pass-e/by-name.tsv](runs/pass-e/by-name.tsv), one row for each).
This sorting is the session's, by name, and not a reading of each one. It
has weak rows: `version`, `everyone` and `system` stand under "names" and
read like words of the model.

| what | definitions | bytes | for example |
|---|---:|---:|---|
| the model: rules, shapes, keys | 25, with 13 of the 14 tables | 25,737 | `act/shapes`, `store-keys`, `rule-checks` |
| the words the system says | 17 | 18,991 | `answers`, `could-nots`, `because` |
| limits | 28 | 6,069 | `max-facts`, `max-value-bytes` |
| named a default by the code itself | 7 | 6,636 | three maps called `default-numbers` |
| times: a wait, a cadence | 12 | 892 | `ping-ms`, `connect-ms` |
| names, patterns, ends of ranges | 30 | 3,812 | `cookie-name`, `token-pattern` |

Ran, what a change to these definitions is made of
([runs/row-changes/tables.md](runs/row-changes/tables.md)). This count was
added at 21:22, after the examiner found this line answered least, with a
guess written before it. The 140 changes of code to the definitions that
are data by their form, each sorted by what differs between the text
before and the text after. A row is one entry of a map, or one item of a
vector or a set.

| what changed | all 140 | the 75 to values | the 64 to tables |
|---|---:|---:|---:|
| rows added, removed or changed, all of them plain data | 73 | 65 | 8 |
| the same, where a changed row names a function | 17 | 1 | 16 |
| the same, where a changed row holds code | 39 | 1 | 38 |
| one plain value that is no collection | 5 | 4 | 0 |
| the fields inside the rows | 5 | 3 | 2 |
| the kind of the whole | 1 | 1 | 0 |

(One of the 140 is to a computed value.) The session's guess, before the
run: plain values and plain rows at least half (78 of 140: held); a
changed row with code 30 to 40% (39 of 140, 28%: just under); fields or
kind at most 15% (6 of 140: held); of the tables alone, a changed row with
code at least 60% (38 of 64, 59%: just under). The builder read twelve of
the 140 by hand and agreed with all twelve. One of them shows the rule's
weak side: a key that is renamed counts as a row removed and a row added.
Without the three largest commits the shares hardly move.

Read: the code already keeps a number in one of three places. A limit of
the floor is a `def`, and a proof holds its number. A number "with its
default" stands in a map that the program which opens the store can
change: "An opener can give another at `open`" (the read path's nine
numbers, the runtime's fifteen). A lane's three settings (who may read
its acts whole, the lanes it builds on, the keys it marks) and every
permission are facts, written by acts (`src-store/MODEL.md`).

Judged, by who may change a thing and when the change takes effect:

1. **What the store declares about itself:** the model, the words, the
   limits: 70 of the 119 and four fifths of their bytes. Plain data in the
   code already, with code that reads it. Any of it could be made from
   facts at build. What of it could be read as facts at run is narrower
   than the first draft said, and is taken up under "What is yours to
   decide". Part for part the tables among them change most; the plain
   numbers among them changed only in their docstrings, once.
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

Judged, on "smth I understand". Your line is about a thing that you
understand, and the session's rule was about brackets. What the count of
rows adds is the form of the changes, and that is nearer to your line. A
thing can be created, read, updated and deleted as records when what
people do to it is done to its rows, and when what stands in a row is
plain. For the store's keys, words, reasons and limits that is so: 69 of
75 changes. For the tables it is half so: rows come and go as rows, and
what is in a changed row is a function or its name 54 of 64 times, so a
record for such a row holds code as text, or points at code. And the
fields of the rows changed 5 times in two months, so a tool made for
these rows would have lasted. What the count cannot say: which of these
things you understand, and whether you would want to change them through
anything but the code. It is 140 changes, most of them to twenty
definitions, in one repository.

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
  reads); the smallest proof 7 to 14 s. The three turns took 18.2, 14.3
  and 18.9 s. The act is under 1% of each; the proof and its JVM 45, 50
  and 72%; bringing the tree out of the store is the rest. Two things
  these turns do not show. The proof in them is the smallest of the
  store's proofs and cannot see this change: it gives 125 and 0 at 256
  and at 300. The proof that can see it is one of four that took minutes
  each under that load. And bringing the tree out is a cost that files do
  not have. The session guessed under 15 s with over 80% in JVM and
  proof: not held under this load. A second set of times on a quiet
  machine was not run.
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
every proof, each in a fresh JVM. Most of a turn is the build, as it is
with files; the rest is making the files, which a store adds.

Ran, the trial: one agent with the store alone and one with files, the
same three tasks in the same words, one run each
([runs/trial/](runs/trial/); the tasks are
[TASKS.md](runs/trial/TASKS.md)). The store's agent had no file of the
code. It had a command line over the store, made by a builder that
evening: find the parts whose text matches, read a part, write a part,
bring the tree out, check it. A script over its transcript confirms that
it opened no file of the code. A task counts as done when the trial's
whole check passes on the agent's tree: a check for the task and the
store's four pure proofs.

| | the limit, 256 to 300 | a new command, `whoami` | a function renamed |
|---|---:|---:|---:|
| done, by the whole check | both | both | both |
| seconds from start to end: files | 695 | 653 | 788 |
| the same: store | 1,000 | 591 | 380 |
| of those, in the whole check or waiting for it: files | none (it ran the proofs itself, twice) | 333 | 317 |
| the same: store | 465 (142 waiting) | 448 (151 waiting) | 289 |
| tool calls: files, store | 54, 32 | 22, 14 | 17, 8 |
| characters given to the agent: files, store | 123,218; 133,230 | 48,216; 34,096 | 14,320; 8,646 |
| the store's agent: calls of its command line | 65 | 19 | 21 |
| its reads of the store, and the bytes they gave | 685; 31.6 MB | 149; 40.9 MB | 76; 10.3 MB |
| parts it read by id; facts it wrote, in acts | 30; 37 in 27 | 6; 4 in 4 | 9; 14 in 9 |
| files that differ from the start: files, store | 9, 9 | 2, 2 | 5, 6 |

By the clock, from its first start to its last end, the file agent took
2,005 s for the three tasks and the store's agent 1,971 s. The file
agent's second and third tasks overlap by five minutes: it took up the
second again while the third's check ran.

The measures as the scripts printed them are kept
([measure-f.json](runs/trial/measure-f.json),
[measure-s.json](runs/trial/measure-s.json),
[bench-log-summary.txt](runs/trial/bench-log-summary.txt)). The two
transcripts that the first two were counted from are not kept: a transcript
holds the harness's own text beside the agent's, and that is not the
experiment's to put into a repository. So those two counts cannot be made
again from what is kept; the store agent's own log
([bench-log.edn](runs/trial/bench-log.edn)) can.

Read from the two trees ([runs/trial/diffs/](runs/trial/diffs/)): the two
agents made nearly the same changes. In the first task both raised
`max-act-bytes` to 22,118,400 and `:run-start-places` to 300 by their own
judgment, since the code's own words derive both from the limit. The
second task's changes are the same, line for line. In the third the
store's agent also renamed a keyword that the file agent left alone.

What was not equal, so the times are no comparison of two ways of working:

- The session's wrapper for the checks did not parse until 20:40. The file
  agent could run no check in its first task, ran the four proofs itself
  (twice, after a slip of its own), and printed its end on that; the whole
  check ran later and passed. The store's agent's first start could run no
  check at all and was thrown away
  ([its account](runs/trial/account-s-first-try.md)).
- The runtime was killed for lack of memory at 20:32. The store's agent
  started again from nothing at 20:47, with a wrapper that worked and most
  builders finished. The file agent had worked since 20:24 at a load of 10
  to 26, left its second task while the runtime was down, did the third
  meanwhile, and came back; its 653 s count from its second start.
- One lock for the whole check: the store's agent waited 142 s and 151 s
  behind the file agent's checks.
- Each call of the store's command line is a new JVM of 6 to 16 s.
- One run each. A second run of either could differ by more than the two
  differ from each other.

What the trial shows, with that said. An agent can make small changes to
this code with no file in front of it, and the build accepts them: it
found what to change by a search of text over the store and by name, read
30, 6 and 9 parts by id, and wrote each back by id. It was not twice as
slow, as the session had guessed. What it paid for the reads that the
store lacks: each search of text read the whole lane, and over the three
tasks its command line read 83 MB from the store to change a few
kilobytes, in 105 calls that spent 193 s inside the store's answers, not
counting each call's JVM. What it asked for at the end
([its account](runs/trial/account-s.md)): a search narrowed by path or by
a pattern to leave out, a write to many parts in one call (the rename was
9 calls, the limit 27), and a way to run one proof. What both agents
spent most on was the same thing: the whole check, about five minutes
each time. One fault of the bench showed: writing a markdown section back
turned its kind into plain lines with no name. And the store's trees show
what pass A's result had noted and the first draft had not carried: a
symbolic link comes out of the store as a plain file that holds the
link's path.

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
| 6 the second names nothing | stops | stops | as 2 | the careless one is read in both orders: sent last, both are taken and it covers; sent first, the careful one is refused | as 2 |

Judged from the cells: what the grain alone gives is case 3. What is the
store's own is cases 2 and 6: a write that names no current fact becomes
current. Git protects a writer who does nothing; the store protects only a
writer who names what it read, and only inside one lane, and only where
the lane already holds the place (a fact of the base can be covered, never
replaced: `:replaced-fact-not-current`). In a fresh lane over a base both
writers said what they had read, in `:based-on`, and the first was still
lost with no word. Case 5 is beyond any store of text: the caller holds
the old name as text. Each case is one file and one run; cases 2, 3 and 6
also ran in the other order of sending.

Judged, an answer to your line as far as the night reaches. In the order
of what each would save:

1. **Most of a turn is the build, and the store adds the making of the
   files.** Of a turn of 14 to 19 s the act took under a tenth of a
   second, and the push of the change to a watcher a quarter of a second.
   The rest was bringing the tree out of the store (5 to 10 s, which
   files do not cost) and starting a JVM to run one small check on it (7
   to 14 s). In the trial the whole check was about five minutes of every
   task, for both agents. Not run, and the session's guess for the next
   sheet: a process that stays up, holds the code, takes a changed part
   from a watch and loads it, and runs only the checks that reach that
   part (who uses a thing is a read already). The two ends of that turn
   were measured tonight, at 0.05 to 0.09 s and 0.23 to 0.26 s. What lies
   between was not built. Its known trap is a process that has drifted
   from the code, so the whole build from the tree stays as the check that
   counts, as it is with files.
2. **Reads that code asks for and the store lacks:** a find by text, by
   the start of a path, by two keys at once; one file in one read. The
   trial's agent paid for the first: each find by text read the whole
   lane, and it read 83 MB from the store over three tasks to change a
   few kilobytes.
3. **For more than one writer:** design how both are kept and how the
   conflict is raised. You gave the direction on 27 November; it is C3 on
   the open page, and not designed. Until then a second writer in one
   lane is protected only where the lane already holds the place and the
   writer names the fact that it read; in a fresh lane over a base two
   writers are not told of each other at all. The first step is small and
   in Softland's own tools: the command line's `write` names nothing.
4. **Keep git as the place of truth until 2 and 3 are there.** Over files,
   the store gave tonight: who uses a thing as a read, two versions with
   no copy, a change pushed live, and work on parts with no file in front
   of the worker. It took away: a find by text, an undo, a file's mode,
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
| a blank between two things is no thing (the blank gaps); a header in a comment is one | the same for the blank between two paragraphs, and for a heading |
| three rules of identity, and a matcher that guesses | the same three, and worse: a paragraph has no name to match by. A thing that is born in the store never needs the matcher |
| order as a number failed with two writers | every list, outline and document has an order. The store has no rule for it, and the first two people who write in one outline will meet what the two writers met |
| what points at what is as good as the tool, where a tool knows the language | for prose it is said by the writer (a link) or guessed; where facts that can be computed live is the same question |
| the way back out is required, and a build checks it | needed only while another tool holds the truth. Nothing checks it as a build does |
| a part is coarser than a line | for prose a paragraph is the natural part, and nothing finer exists to compare with |

The line on order is the most general thing the night found. It is not
about code. Seen from the store it is the same lack as in the two-writer
cases: nothing lets a writer say "only if this place is still as I saw
it" about a place that it does not hold yet.

For code there may be a way round that prose does not have. In Clojure
the order of the forms in a file matters mostly where a definition must
stand before its use, so a file's order could be made from the uses and
not stored at all. Judged, not run; and a file made that way no longer
has git's bytes.

All of this section is judged. Nothing that is not code was run tonight,
beyond markdown going in by its sections and coming back.

Ran, to see what of the counts is this repository's own: the same count
over the most recent commits of six public Clojure repositories
([runs/other-repos/RESULT.md](runs/other-repos/RESULT.md)).

| repository | commits | values and tables, of definitions | tables to computation, changes per part | the same, byte for byte | prose only, of changes to computation |
|---|---:|---:|---:|---:|---:|
| Softland | 96 | 10.3% | 3.0 (14 tables) | 1.2 | 55.4% |
| ring | 45 | 5.6% | (1 table) | | 14.7%; 2.9% without the version text of its project files |
| next-jdbc | 37 | 7.0% | 0 (12 tables, none changed) | 0 | 13.6% |
| sci | 262 | 4.4% | 1.2 (10 tables) | 2.1 | 0.7% |
| malli | 59 | 1.8% | (8 tables) | | 2.8% |
| clj-kondo | 153 | 5.5% | 3.2 (23 tables; two of them carry 21 of the 27 changes) | 0.4 | 2.9% |
| penpot | 300 | 15.5% | 1.2 (467 tables) | 1.4 | 1.7% |

The column "byte for byte" was counted at 21:55, after this report's
second form, and with no guess before it
([runs/other-repos/by_byte.py](runs/other-repos/by_byte.py); the bytes of
each class at each repository's head are in its `stock-bytes.edn`). In
clj-kondo a table is eight times the size of a function (4,289 bytes
against 554), so its 3.2 part for part is 0.4 byte for byte. In sci and
penpot a table is the smaller thing, and their 1.2 becomes 2.1 and 1.4.

What is Softland's own: that half of the changes to a function are changes
of its prose. Part for part, also that plain values change as often as
computation (elsewhere none to half as often); byte for byte that is not
Softland's own (Softland 1.6 times computation, sci 1.9, penpot 1.8,
clj-kondo 0.9), since a plain value is a small thing and any change to it
touches all of it. What is shared, as far as six repositories can say: a
small share of the definitions is data by its form. That tables change
faster than computation is not shared once size is taken out: part for
part three of the four others with ten tables or more show it, and byte
for byte two do, one shows the reverse, and in one no table changed. The
limits are real: six repositories, windows from seven weeks to two years,
a rule that reads form and not meaning (it sees a little over half of
sci's code), and no row checked by hand.

## What the store refused, and what it lacks for this use

Each line: what was met, in which run, and the store's own word or source.
None of these is a fault of the store against its own page. They are what
this use asks of it. The first draft handed them to you unsorted. They are
not all yours, and after the second table they are sorted by whose each
is.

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

| | what this use wanted | what the store has today | what it cost | where |
|---:|---|---|---|---|
| 1 | a value that is bytes | no value for bytes | 317 files, half of the repository's bytes, stayed outside | pass A |
| 2 | "write this unless the place holds something" | "A fact that names nothing to replace becomes current: the last in the lane's order wins" (the model page) | 67,858 reads before 25,386 facts when the id is the content; two parts with one order number; a covered fact lost with no word | pass C, two writers |
| 3 | to replace or take away a fact of the base from a lane above it | "a fact of the base can only be covered" (the model page) | a careful writer in a fresh lane is no better protected than a careless one | two writers |
| 4 | a check of what an act says it read | an act's `:based-on` "is what its maker says that it saw, and no gate checks it". A place's answer does not carry it; a second read, of the act at the fact's stamp, gives it to whoever may read the act whole | the one read that showed a clash (`raised` with `l1,l2`) showed it only because the builder's acts carried `:based-on`, which the command line's `write` does not put on an act | two writers |
| 5 | "the places that two lanes both hold" | `raised <thing> <key> --lanes a,b`, for one place that the asker already knows | a reader must know beforehand where to look | two writers |
| 6 | the tree as it was at a stamp | a table holds the current fact at each place | all 258 acts of a lane read in pages, and the 70 accepted applied in order, for one past tree | pass C |
| 7 | a change of more than 256 facts taken whole | an act is the unit taken whole, 256 facts at most | 40 to 46 of 97 commits were more than one act: a reader between two sees half a commit | pass C |
| 8 | "what nothing points at" | a read of what points at one thing | 1,043 reads and 18.4 s for the unused definitions of `src-store` (531 definitions); and the answer was wrong for 7 functions written with a `declare`, where the uses had joined the `declare` | cut C |
| 9 | find by text, or by the start of a path | reads by place, thing, range, and what points at a thing | the bench's `scan` and `files` read all of the lanes each time (16 reads, 28,239 places, 5.1 MB); the trial's agent did 11 such finds and read 83 MB from the store over its three tasks | the trial |
| 10 | a read that asks two keys at once | one key for each read | "the part named `max-facts` of this file" cannot be asked; the loop made ids from names to get round it | the loop |
| 11 | to find a lane again | `:held` reads one named lane; no read gives the lanes that a party holds a permission in | a lane whose id the program lost was lost, twice in the night; each run was made again | pass C, the second turn |
| 12 | an order for two parts with one order number | no rule | the file came out in two orders from two readers | two writers |
| 13 | a value for a regex | none | four values of the kept source are regexes | the sort |
| 14 | to take a covering fact away, so that the lane below shows again | a retract, which holds the place as "nothing here" | after a retract in the upper lane the file could not be made (`:a-part-without-text`); the only way back is to write the lower lane's text again | the loop |
| 15 | a file's mode | nothing: the session's program wrote no fact for it | git's 13 symbolic links come out as plain files that hold the link's path, and 22 files would lose their executable bit | pass A, the trial's trees |

By whose each is:

- **Rules of a gate, yours:** 2, 3, 4, 7 and 14. Each changes what a gate
  accepts or what a table holds, so the freeze named under "What is yours
  to decide" holds them once a first act is kept. 2, 3, 4 and 14 belong to
  one design with C3 of the open page (two writers); 7 is C4 (a group of
  acts taken whole).
- **Kinds of value, yours:** 1 and 13. The form of a stored record.
- **Reads:** 5, 6, 8, 9, 10 and 11. A session may build a read; where one
  needs a new table, that table's form is the store's design. 6 is the
  read as of a stamp, which you put off on 14 October.
- **The writing tool's:** 12 and 15. The session's program chose an order
  number and wrote no mode; another cut could do otherwise on the store
  as it is. 12 is also 2 seen from the tool: no writer can say "only if
  this place is still empty".

Judged: lines 2 to 7 are one thing seen from several sides. The store's
unit of care is a place in one lane, guarded only when the writer names
what it read. Code asks for care across places (a rename), across lanes
(two agents), and across time (the tree as it was). The model page has
the keeping of concurrent replacements, "to raise the conflict at read",
under "Not decided, and not built", and the open page has it as C3, with
your direction of 27 November and no design. This use is a reason to
design it.

One thing about the model page itself. Its step 3 says that "no read gives
`:based-on` back", and its section "What cannot be got back" says that the
read of a lane's acts gives the act whole to whoever may read it whole.
The code agrees with the second: the command line's `raised` reads
`:based-on` that way. The first draft of this report quoted the first.

## The guesses

The session wrote twenty-one guesses, each before its run (seven in the
procedure, fourteen in the notebook). The outside view pointed out that
several could not fail. So each is marked here: **fixed** when the result
follows from how the store or git is specified, and **open** when it could
have come out otherwise. Only the open ones say anything about the
session's judgment.

| | the guess, short | kind | what ran | |
|---:|---|---|---|---|
| 1 | at least 99% of text files come back from parts; at most five forms over the limit | fixed; open | 3,551 of 3,551; two parts over, both data | held |
| 2 | at least 98% of Clojure files are cut by the parser | open | 809 of 814, 99.4% | held |
| 3 | the median commit writes 30 facts or fewer; the two rules within 10% without a move; a move costs the name rule over 20 times | open | 99 and 148 facts; 59 of 97 commits; 18.5 times | not held, all three |
| 4 | the tree from the store passes the same proofs; a turn under 15 s, over 80% of it JVM and proof | fixed; open | the same counts in five proofs; turns of 18.2, 14.3 and 18.9 s at a load of 26, 45 to 72% of them JVM and proof | held; not held under load |
| 5 | 10 to 20% of definitions are values and tables; computation over 85% of the bytes | open | 10.3%; 76.5% of all bytes, 91.1% of the definitions' bytes | held at the edge; not held |
| 6 | 60% or more of the uses point outside | open | 59.0% from all of "kept" (60.4% with Java classes); 79.2% from the kept source alone | at the line |
| 7 | 70% or more of the program's lines know no format | open | 77.6%, by the session's own sorting of files | held, weakly |
| 8 | past trees by reads alone under the id as content; it writes 1.5 to 3 times the facts of an id of its own; some hundreds of reads a commit | fixed; open; open | yes; half as many; a median of 382 | held; not held; held |
| 9 | the second turn: three times yes | fixed, nearly: the first tree was already git's | three times yes | held (says little) |
| 10 | the six two-writer cases, cell by cell | fixed | every cell as guessed | (says nothing) |
| 11 | values and tables take 5 to 12% of the changes; tables at least twice computation; values less | open | 10.6 to 12.5%; 3.0 times; equal | edge; held; not held |
| 12 | at least 30% of the changes to computation are prose only | open | 55.4%; 31.8% without the three largest commits | held |
| 13 | the trial: both finish; the store's agent takes at least twice the time; fewer bytes read on two tasks, more on one | open | both finished all three; 1,971 s against 2,005 s for the three, task by task 1.4, 0.9 and 0.5 times, under unequal conditions; characters given to the agent: more on the first task, fewer on the other two | held; not held; held |
| 14 | a median commit's changed parts are under 15% of its files' bytes | open | 37.5% | not held |
| 15 | the diff 1.5 to 2.5 MB; whole files 5 to 9 times; parts 2 to 4 times; prose apart 55 to 75% of parts | open | 1.6 MB; 8.2; 3.5; 86% | one held, and the two ratios follow from it (their other halves were known); one not |
| 16 | other repositories: values and tables 5 to 15%; tables one to two times computation; prose only under 15% | open | three of six; two of the four with ten tables or more; six of six | partly; partly; held |
| 17 | git with a file for each part stops in case 2 alone, or in 2 and 3 with the order in one file | fixed | as guessed | (says nothing) |
| 18 | own merges: different files in at least 70%; the same part in at most three | open | 2 of 3 merges; 1 | not held; held; three merges are no rate |
| 19 | a second rater agrees on at least 90 of 100 | open | 100 of 100 | held |
| 20 | the matcher: 98, 95, 80 right of 100 by rung; at most 5 of 50 "new" had a part before | open | 50 of 50; (wrong question: 42 of 50 are gaps); 46 of 50; none | held; no answer; held; held |
| 21 | what a change to declared data is made of: plain values and plain rows at least half; code in a changed row 30 to 40%; fields or kind at most 15%; of the tables, code in a changed row at least 60% | open | 78 of 140; 39 of 140 (28%); 6 of 140; 38 of 64 (59%) | held; just under; held; just under |

Counted over the open parts that have run: the session was right about how
much of the code is data by its form, how far the tools reach, and the
size of the diff; and wrong about almost every cost: facts for a commit,
which rule of identity is cheapest, how much of a file a commit touches,
what keeping the prose apart saves, how often plain values change, and how
much slower an agent is with the store alone. Its sense of how the store
behaves was sound, and its sense of the quantities was not. Its knowledge
of what you had decided was not complete either: the examiner found two
entries of the store's Decisions sections that the first draft went
against.

## What research could come of it

You asked to see how this is thought through, so here is the test the
session used, in plain words. A piece of research is three things: a
sentence that could have turned out false; a way of checking it that
someone else can repeat; and people outside the project who did not already
know the answer.

Tonight against that test:

- **Could it have turned out false?** The storage results could not. The
  two-writer table could not either: it follows from the store's model
  page. The counts could (where changes go, the prose, what a change is
  made of, the merges, the trial), and several of the session's guesses
  about them did fail. But a count from one repository describes that
  repository.
- **Can someone repeat it?** Mostly. The commit, the program and the
  commands are in this folder, and each result file begins with how to
  make it again. Several results read inputs that lay in scratch; what was
  small was moved into the run folders at 21:20 (the uses, the builders'
  rows, the second rater's forms and answers). Not kept: the six clones of
  the other repositories (public, at the commits that each `run.edn`
  names), the two-writer trees, and the store itself.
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
   The list of what the store lacks for this use, sorted by whose each is;
   the order of a kept run against the gate rules; that a blank gap is no
   thing; that a part is coarser than a line; that what is done to the
   store's declared data is done to rows; who may change which of the
   code's data. None of it is research. All of it changes what gets built.
2. **A measurement: where do changes go, and what are they made of?** It
   needs only git, no store, no money, days of work. What the pilot leaves
   of the first draft's sentence is weak. "Tables are changed several
   times as often as computation": part for part, in three of the four
   other repositories that have ten tables or more (1.2 to 3.2 times; in
   the fourth no table changed in 37 commits), and in Softland most of the
   factor is size (1.2 times byte for byte). Byte for byte the three
   others give 2.1, 1.4 and 0.4, so with size taken out the sentence has
   no direction left. "A large share of changes are to prose alone":
   Softland's own (under 15% everywhere else). The new count (nine in ten
   changes to declared data are changes of rows, and the rows' fields
   change rarely) is from one repository and 140 changes. What someone in
   that field would say first, in the examiner's words: "divide by size
   and age; your classes are syntax; fourteen tables." By size it is now
   divided; by age it is not. The session recalls that how comments and
   code change together has been studied for years in the field that
   mines repositories; it has not checked tonight. Worth a week only if a
   reading of that field finds the count by class of definition missing.
3. **A controlled comparison: the outside view's proposal, and not yet a
   test.** Agents work at once on one code base. What differs between the
   arms is what a write is checked against: nothing; the file; git's
   lines; the definitions that the agent read. The first draft called this
   "the one with a real claim". Held against the report's own test it has
   no sentence yet that could turn out false: it predicts no direction and
   no size; its arms mix a check at write, against what was read, with a
   merge after the fact (git's lines); and it has to say how a needless
   stop is told from a catch (the outside view's answer: tests that both
   changes must pass together). Four things from the outside view's own
   page that the first draft left out. "This study does not need this
   store. It tests an idea that the store happens to hold, and a reviewer
   will ask why Rama is in it." Its guess of the paid runs, "a few
   thousand to low tens of thousands of dollars", on top of six to ten
   weeks of building. Its threats: the tool surface changes with the arm,
   the tasks were made to conflict, the models change under the study, and
   the field publishes monthly. And three papers and one tool that it saw
   by title or abstract only, any of which "may already answer" the
   question in part. What tonight adds is one count, and it speaks
   against a large effect. In the one real merge both sides changed 9
   files in common, and the same part in 7 of them. A check by file would
   stop 9, a check by part 7, git's lines stopped 2. So against the file,
   which is the grain of the existing work, a part refuses less, by two
   files in nine; against lines it refuses more. Whether the five that
   git merged with no word were wrong was not checked. Spending is yours
   alone, and the session does not ask for it.
4. **An essay on a system that holds its own source.** Not before the
   store has been the place of truth for real work for two or three
   months. Tonight one agent worked in it for half an hour.
5. **A benchmark. No.**
6. **The way of working itself:** a guess written before each run, a view
   from outside that sorts the guesses into those that could fail and
   those that could not, and an examiner set on the report. Worth keeping
   for the next sheet: the examiner found sixteen things after the
   session's own review had passed the report. One night is no evidence
   for a method.

The session's position: do 1. Keep the two counting programs for 2; they
run on any Clojure repository. Let 3 follow the product, not lead it: how
two writers of one thing are kept and raised is not designed (C3 on the
open page), this night is a reason to design it, and a comparison of
grains is then the test of that design, which Softland needs whether or
not anyone writes it up. The examiner's judgment on "none": "'None' is
right, and not too modest."

**What would make the next sheet an experiment.** You asked what you should
help with. Tonight's sheet asks "what would it look like", and the honest
form of an answer to that is a description. A description was the right
product for this sheet. For a verdict, a sheet needs six more lines from
you, written before the run:

- one sentence that you believe and that could turn out false;
- what you would do differently if it did;
- against what it is compared (files, git, another design of the store);
- your own guess of the number;
- how many cases: one of anything gives no rate (tonight: one merge, one
  run of each agent, one repository);
- who checks the result, other than whoever built it.

You need not draft the sentences. Here are four, made from the whys of
your sheet, to pick from, change or throw out. Each could turn out false.
The numbers in them are the session's guesses and not findings.

1. "An agent with the store alone finishes small changes to Softland's
   code as often as an agent with files, in at most one and a half times
   the time." Against: files. Cases: twenty tasks, three runs each, both
   agents under one load, with checks that neither wrote. Tonight: 3 of 3
   for both, and 1.4, 0.9 and 0.5 times under unequal conditions.
2. "Of the changes made in a month to the things I would call understood
   (you list them first: limits, keys, commands, whatever they are), at
   least 80% are a row added, removed or changed, with plain data in it."
   Against: the same count for functions. Tonight, by the session's rule
   of form and not by your list: 78 of 140.
3. "With a process that stays up and takes a changed part from a watch, a
   change to one definition is checked in under 2 seconds, nine times in
   ten." Against: tonight's 14 to 19 s, with the files made and a JVM
   started each time.
4. "When two agents change one code base at once, a check by part of what
   each read stops at most half of the pairs that a check by file stops,
   and lets through no broken build that the file check would have
   stopped." Against: the file. Tonight's one merge says 7 of 9 would
   still stop, so the session's guess is that this sentence is false as
   written.

The procedure left a place for your guesses beside the session's. The
session's own were wrong often enough tonight to show what they are for.

## What tonight cannot show

- Whether working this way is better, for you or for agents. One agent did
  three small tasks in it, once, under conditions that were not equal.
- Anything about speed on a real cluster. Every time is from an in-process
  cluster on a four-core machine with up to six builders beside it.
- Whether the key names and shapes are right. They were made in an hour to
  get the runs going.
- How often each two-writer case happens in real work, and whether what git
  merged with no word in the one real merge was wrong. The repository's own
  history gave one merge to look at.
- Whether an agent that learned on files does well in a store whose tools
  were made over years and not in an hour.
- Anything about what is not code. Nothing but code and markdown went in,
  and every stored shape was a file in pieces.
- Which things you understand and would want to change as records. Nobody
  asked you.

## What is yours to decide

The session gives its position and the grounds, for you to turn. Nothing
here was built or written into a page of decisions. Each position was held
twice against the questions of the project's own review page
(`.claude/skills/design-pitfalls`): what do all the options take as given,
where does the leading one break on a hostile case, where does its
neighbour win, and whose choice is it. The session did that before the
examiner and changed four positions. The examiner did it again and found
six still standing on something not shown; its hostile case is given with
each. They are sorted by whose each is, as the root page asks: yours (a
rule of the store, a form that is kept for good, spending); theirs
(whoever writes code into a lane, with a default that Softland owes them
as data they can change); and what you have decided already.

### Yours

1. **An order of three things: a kept run of this study, the gate rules
   that this study asks for, and the rules' edition.** You decided on 2
   December that experiments run in the live depot and that their logs
   are kept: "the whole value of experiments is the log of experiments so
   it can be evaluated in future as well its a study in of itself".
   Tonight was the exception you allowed. The first draft of this report
   said: run the program against your depot when you want the study kept
   there. It left out what the same day's Decisions hold, and the examiner
   found it. Entry 6, a session's pick on a question that you handed over,
   and yours to turn: "No gate rule changes after the first kept act until
   the way to mark the rules' edition is built." It names what the freeze
   holds back, "both kept in one lane" among them. The same section asks
   for your word on the end of a run "before the first kept act", and says
   of the machines, copies and backups for real data that whether the
   experiments' log is that data "was not checked". The session cannot see
   your depot. If no act has been kept yet, a kept run of this study would
   be the first, and it would freeze what this study asks of the gates: a
   write that holds only if the place is still empty, a check of what an
   act says it read, a way to uncover, and both kept in one lane. If acts
   are kept already, those four wait for the rules' edition as it is.
   Either way the rules' edition (A5 on the open page) comes before any of
   them. Position: build the way to mark the rules' edition first; then
   the gate rules; and keep this study's log when it can be kept without
   freezing what it asks for. A study that asks for changes to the gates
   is a poor first kept act of a store whose gates then may not change.
   [RERUN.md](RERUN.md) says what a kept run would write and what has to
   change in the program first.
2. **The forms, from the moment they would be kept.** `:file/path`,
   `:part/of`, `:part/order`, `:part/kind`, `:part/name`, `:part/text`,
   and `:ref/from`, `:ref/to`, `:ref/as` for the uses, were made in an
   hour to get runs going. The procedure says of them that they "harden
   only if these facts go to a store that is kept". In a store that is
   thrown away they are names inside the experiment's code, and the
   session's. In a log that is kept for good they are the form of a stored
   record, which the root page keeps for you, and the store cannot forget.
   The first draft gave no position here and did not say whose they are.
   Position: no kept run writes them bare. They take a prefix that says
   they are this experiment's, so that the plain names stay free for
   whatever the product later wants. And order as a number between
   neighbours, which failed its first two-writer case, goes in as this
   experiment's shape and not as "the order".
3. **Two writers of one thing: your direction, and no design.** On 27
   November (question 10 of the permissions page) a session proposed:
   "every act that replaces another names the act it was written from;
   the store takes both, nothing is refused and nothing is lost; which
   one shows as newest is worked out at read". Your answer, whole: "10.
   yeah its a question of permission conflict or permission leading to
   conflict these cases will be there and then i think they should be
   raiesed and decisions lay on that group or lane or whatever but we are
   not conflating in the system and making decision for them ofc we can
   have a defult ones." "The store takes both and raises the conflict" is
   that page's "Stands as" line, a session's reading. How both are kept is
   not designed: the open page has it as C3, "a design not made yet", with
   the form of a reference (C2), groups smaller than a lane (C4) and the
   rules' edition (A5) beside it, and the store's model page lists it
   under "Not decided, and not built". The first draft called it "decided,
   not built" in one place and "not decided" in another, and cited the
   open page nowhere. What the night gives whoever designs it:
   - What the store does today in its place. Where the second writer
     named what it read, it is refused (`:replaced-fact-not-current`).
     Where it named nothing, or the lane did not hold the place yet, both
     are taken and nothing is raised.
   - Inside a lane the log's own order says which fact was current when
     each act was decided, so "this fact became current over one that its
     act did not name" can be listed at read, with nothing new stored.
     That list is not yet a list of conflicts: the command line's `write`
     names nothing, so it would hold every plain rewrite by one writer.
     The first step is in Softland's own tools: a writer says what it
     read.
   - Across lanes it rests on what a writer says it read (`:based-on`).
     No gate checks that. A place's answer does not carry it; a second
     read, of the act at the fact's stamp, gives it to whoever may read
     the act whole. And `write` does not put it on an act. So across
     lanes a raise can only miss, it cannot refuse.
   - A raise at a place sees one place. Two of the six cases are not one
     place: both writers add at the end (case 3), and one renames what
     the other calls (case 5).
   - The grain. At the grain of a part the one real merge would have
     raised 7 of the 9 files that both sides changed; git raised 2; a
     check by file would raise 9. Which grain raises, and what is done
     about a raised one, is theirs, as you said.
   - Your own frame in that answer is permission. The night looked at two
     writes at one place and did not take the permission side up.
4. **A read as of a stamp.** You said on 14 October: "time travel will do
   later". The night gives the "later" a first user: under two of the
   three rules of identity a past tree took every act of the lane, read
   and applied in order. Position: when it comes, three things that the
   night met belong to its design, and the examiner's hostile case showed
   the first two. A lane has an order and lanes have none among each other
   (the model page), and on 14 October you gave up one number for "as of"
   in every lane; so a tree that is read through `work` and `base` has no
   single "as of", it needs a stamp for each lane. A stamp inside a commit
   of several acts gives a tree that never was (40 to 46 of 97 commits
   were more than one act); so "as of" wants a group of acts that is taken
   whole, which is your layer, and C4 on the open page. And what it reads
   from is the store's design, not tonight's.
5. **The floor's own tables, made from facts: possible at build, and not
   where to start.** The session first wrote that this is where "CRUD"
   pays first, because these are the most-changed parts. Neither half
   stands: the tenth takes a tenth of the changes, and the floor is what
   must hold when each fact is wrong. The first draft then said that at
   run the floor cannot be facts. That was too wide, and it went against
   your decision of 7 October (entry 5): "Each layer holds a copy of each
   grammar it uses; a gate reads on its own task". By that decision a
   key's grammar is a fact that a gate reads at run; the check is not
   built. What cannot be read from the store at run is narrower, in the
   root page's words: "what is needed before a first fact can be read".
   Which of the 70 definitions that the session's sort by name calls the
   store's description of itself are of that kind was not read, one by
   one. At build any of them can be made from facts, and then two things
   follow. Building the store needs a store, so a first copy stays a
   file. And whoever may write in that lane changes the floor's rule at
   the next build, so the facts need the review that code gets: in the
   second case of the night one fact changed who may write a setting.
   What is gained is a read and a history at the grain of a row, and the
   night's count says that rows are what changes. Position: do not start
   at the floor. Start where you pointed yourself, with a choice of those
   who use Softland that sits in code today, how the command line reads a
   bare word: "why is it being done in code and not code as data directly
   in softland?" (quoted on the review page, at its question 11). One
   default of one tool, kept as facts and read at run.
6. **A module of ours beside the store that makes facts from the log.**
   It is the third way under "theirs", 3 below, and the only one of the
   three that changes what stands beside the store. So it is yours.
7. **Spending on a comparison.** See "What research could come of it".
   The session does not ask for it.

### Theirs, with a default that Softland owes them

These are not rules of a gate: the store took every one of them tonight
unchanged. By the root page they belong to whoever uses the lane, and what
Softland owes is the means to choose and one default, kept as data in the
lane and not fixed in a tool's code. The positions are the session's for
that default, in Softland's own lanes.

1. **What makes a piece of code the same thing tomorrow.** The session
   first put this to you as a pick among three, then called it the choice
   of each tool. The examiner's hostile case breaks that too: two tools
   with two rules in one lane do not meet, since the uses that one writes
   point at ids that the other never made. So it is a setting of the lane,
   shared by its writers and readers, and chosen by whoever owns the lane.
   The session's default where the store is the truth: an id of its own,
   given at birth, with the name and the text as facts on it. Its ground:
   it is the only rule under which a renamed function is still the same
   thing. That ran once, in the trial's third task: the function kept its
   id, and the rename was 14 facts in 9 acts, its text, its name, and the
   text of each part that used the old name. No run shows this rule cheap.
   The replay with a matcher wrote the most facts of the three, by a
   fault that was counted and not mended; and a replay with ids given at
   birth cannot be made from git at all, since git does not say which
   thing a writer meant. Where it breaks: two writers who each add a
   function of one name get two things and no clash, where ids made from
   names would meet at one place; the store has no read for "two things of
   one name in one file"; a writer that sends its "add" again after a wait
   ran out must send the same id again, or it adds twice; and a writer
   that sends whole text and no id (an editor that saves a file, or delete
   and retype) brings the matcher back. Where a neighbour wins: while git
   is the truth, which is today, the id from the name wins, since no other
   id survives a trip through files, and a rename is then a death and a
   birth. For code that never changes once written (a library at one
   version) the id as content wins: it wrote the fewest facts (25,386
   against 47,748 and 67,835) and gives every past tree, and it gives up
   the place, so under it every writer meets every other at one head, as
   on a git branch.
2. **The prose apart: no, not at write.** The first draft said yes. The
   session's own review made it a setting of the cut, with a yes for
   Softland's own code. The examiner's hostile case turns it again:
   builder 4 told a change of prose from a change of code for all 2,799
   changes, from the two texts alone and with no split stored. That is
   the review page's question 5, a thing decided at write that can be
   drawn at read. Position now: no split at write; a reader with a parser
   draws it. What a stored split would add is one thing: "these words are
   older than this code", from the stamps of two current facts and with no
   reading of the history. It costs the way back out (the tool must know
   where a docstring sits in its form) and a second place where two
   writers are both taken, which is case 5's "merged, broken" at a smaller
   grain. It saves 14% of the bytes, as a count; no tree was brought back
   that way. The numbers under the yes were also softer than the first
   draft had them: 55% of the changes to computation are prose only over
   the whole window, 32% without three commits, and 24% of all changes in
   December; and the rule that finds a docstring took the version text of
   another repository's project files for prose.
3. **Where facts that can be computed live** (the uses, code made from a
   model, a proof's result). The session first wrote an either/or. It is
   a range, by who computes and where the result stands:
   - the reader, at read, with a tool outside (clj-kondo over the tree
     out). Nothing is stored and nothing is stale; each asking costs the
     tree out, 5 to 10 s tonight;
   - a tool that writes them as facts in a lane of its own, each act
     saying what it was made from. The three cases did this: each made
     text names every fact that it read, so a reader can tell stale from
     current by a second read. The trial's bench did it for the uses and
     said nothing of what they were made from. By the root page's word
     this is a cache, and the page's stop applies to Softland's own
     tools: a new session examines it before anyone builds on it;
   - a module beside the store that makes them from the log, as Rama
     makes any table. Current by how it is built. It puts a parser of one
     language next to a store that "computes nothing over what they say".
   Whose: someone who brings a language of their own has only the first
   two, so between those the choice is theirs, for each lane and each
   relation. The third is yours (6 above). Position for Softland's own
   code: the first, until the store is the place of truth for code; then
   the third for what many readers ask (who uses this); and never facts
   with no word on what they were made from.
4. **A blank between two things, and a header.** A blank gap gets no
   thing. A header in a comment is a thing, or hangs on the form after it
   and moves when that form moves: the cut's choice.

### Decided already

Named so that nothing above reads as a new question.

- An experiment's log is kept for good (2 December, entry 1).
- "time travel will do later" (14 October).
- "What one gate puts in order is a lane"; "layer" stays your word, for a
  group of acts of any size (25 and 27 November).
- Each lane holds a copy of each grammar that it uses, and a gate reads it
  on its own task (7 October, entry 5). Not built.
- Two writers of one thing are raised, and the group or lane decides, with
  a default (27 November). Not designed.

## Who did what, and where everything is

The session planned the runs, wrote every brief and every guess, judged
each result and wrote this report. Seven builders wrote and ran the
programs, each from a brief that is in [briefs/](briefs/), and none of them
committed. One outside view, one second rater and one labeller of the
matcher each saw only what their brief names. Two agents ran the trial. An
examiner was asked to break this report. Its sixteen findings are
[runs/examiner/FINDINGS.md](runs/examiner/FINDINGS.md), saved by the session
from its hand-back, word for word, since its own write was refused; the
notebook's entry "The examiner's findings, and what was done about each"
goes through them one by one. The examiner did not see the trial, the count
of what a change is made of, the count of the other repositories by byte,
the page, or this report as it stands now: nobody has tried to break those. Your limit on sessions of the higher kind
(at most two, for higher-level work only) was kept: the outside view and
the examiner.

What went wrong in the running, each in the notebook at its time: the
session guessed the clock several times in place of reading it; one
builder lost a lane's id; the kernel killed one runtime for lack of memory
at 20:32, which took the trial's store and one builder's lanes with it;
the session's own wrapper for the trial's checks did not parse until
20:40; and the first draft of this report went against two entries of the
store's Decisions sections, which the examiner found. No result file was
lost. Before the first push the session rewrote its own unpushed commits
once, to take the names of models out of two files (the notebook, 21:02).
The last tree is the same; the two bundles sent before that hold the old
ids.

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
| the night's acts as files | [runs/log/](runs/log/); the three replays' acts whole are an archive outside the repository, named in [runs/log/1/LANES.md](runs/log/1/LANES.md) |
| a run against your depot | [RERUN.md](RERUN.md) |
| what a change to declared data is made of | [runs/row-changes/](runs/row-changes/tables.md) |
| the second rater's forms and answers; the sort by name | [runs/rater/](runs/rater/), [runs/pass-e/by-name.tsv](runs/pass-e/by-name.tsv) |
| the examiner's findings | [runs/examiner/FINDINGS.md](runs/examiner/FINDINGS.md) |
