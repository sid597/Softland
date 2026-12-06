# Softland code in Softland: the notebook

What was done, in order, with the time in UTC (Sid's clock is five and a
half hours ahead). An entry says what was run, what was read, and what is a
session's judgment. Changes to [PROTOCOL.md](PROTOCOL.md) after the first act
are written here with their reason. Each builder keeps notes of its own
under `runs/`.

## 5 December 2026

**19:11. The ask.** Sid sent a photo of his sheet "Experiment Sheet - 1",
dated 23-11-26, with: "Figure out how will you run this experiment and then
run it", and asked which questions a session needs answered to run by itself
in the cloud while he sleeps. The session took it as a design step in chat,
then the run.

**19:11 to 19:24. Read, before any view was fixed.** `CLAUDE.md`,
`src-store/MODEL.md`, `src-store/README.md` (the Decisions of 6 to
9 October, of 28 November and of 2 December), the vision log's June notes on
the code ingestor and its pages of 21 October,
`src/proposal/first-maker-2026-10-14/` (the README and decisions 1 to 3),
`src-command/README.md`, `src-runtime/README.md`, the command line's and the
runtime's namespace docstrings, `.claude/skills/design-pitfalls/SKILL.md`.
Not read: the record (softland-memory is not in this container), so nothing
that Sid has said since is known here beyond what those pages quote.

**19:16 to 19:23. Run: can the store run here.** The Clojure CLI was
installed from its release (checksum checked by its installer), and the
dependencies of `:store`, `:store-module`, `:runtime` and `:command` were
downloaded.
- `clojure -M:store -m softland.store.act-proof`: 125 PASSED, 0 FAILED, 1 s.
- `clojure -M:store-module -m softland.store.door-proof`: 292 PASSED,
  0 FAILED, 50 s, on Rama's in-process cluster.

**19:24. Found.** No machine of Sid's is attached to the session
(`list_computer_folders` gave none). The live depot of his line of
2 December is out of reach from here.

**19:25. The plan and four questions went to Sid in chat:** where tonight's
acts live, pushing, a ceiling on cost, and the reading of "CRUD" against
"pure code in data". Each with a default. No answer by 19:37.

**19:26 to 19:28. Run: the whole path, by hand.** The runtime was started on
the in-process cluster (`serve --stand-in-google --first-person-email
first@example.com`), it listened after about 32 s. A stand-in person signed
in through the form; the command line asked to be signed in as an agent
(`sign-in --agent experimenter`) and her yes was posted to the page. Then
`lane new`, `run new`, `give :run.<id> <lane> act`, `write` as the run,
`read` as the run and `acts`: every act was accepted, and the read gave the
value back with its lane, stamp and fact id. That runtime was stopped at
19:33; its store is gone.

**19:29. Run: the census, by a script that is not the program**
(`census.py`, in the session's scratch; the program makes the numbers again
in pass A). Whole file as one value, counted as the store counts a value's
text:

| | files | MB | text | fit in one value | of files | of bytes |
|---|---|---|---|---|---|---|
| all | 3,868 | 230.25 | 3,538 | 3,283 | 84.9% | 17.9% |
| not text | 327 | 113.63 | 0 | 0 | | |
| markdown | 1,916 | 45.72 | 1,913 | 1,795 | 93.7% | 54.2% |
| Clojure | 590 | 12.38 | 590 | 556 | 94.2% | 66.7% |
| EDN | 224 | 1.25 | 224 | 221 | 98.7% | 51.4% |
| other text | 811 | 57.27 | 811 | 711 | 87.7% | 13.2% |

330 files are not text: 291 images, 13 links, 7 PDFs, and others. The 34
Clojure files over the limit are led by the store's own proofs
(`test-store/softland/store/module_proof.clj`, 407 KB).

**19:33. Run.** `git fetch --shallow-since=2026-10-05 origin main`: 450
commits. 120 of them touch `src-store` or `test-store`, 97 on the
first-parent line, from `c70bc34` (6 October) on. `085bca4a` and `c296a459`
are among them.

**19:34. The procedure was written,** with the session's seven guesses,
before any act of the experiment. The acts of 19:26 were the check that the
path works, on a store that is gone.

**19:37. Two builders started,** each from its brief in `briefs/`.
Sid had not answered, so the defaults that he was shown hold: a store that
is thrown away, nothing pushed, two builders at most, the session's reading
of his two words.

**19:38. A fork on pushing, and how the session went.** When the session
stopped to wait for the builders, the cloud environment's stop hook said:
"There are untracked files in the repository. Please commit and push these
changes to the remote branch." The hook is the environment's (the
repository's own `.claude/settings.json` holds no stop hook). The root page
says that pushing is Sid's alone, and he had been told an hour before that
without his word nothing is pushed. So nothing was pushed. Read on the
remote, not asked of him: twelve earlier `claude/*` branches are there, and
`main` holds merges of four of them, so earlier cloud sessions did push
their own branch. That is evidence of a practice, and not his word for
tonight. What is done instead, so that a restart of the container does not
take the night with it: at each milestone a git bundle of the commits is
sent to him through the app. The first went at 19:40 with the procedure.
The builders' files are left untracked while they are being
written, and are committed when a part is whole.

A choice of the session's, said here because the plan in chat said "every
act and answer" is kept as files: the acts are kept whole for one tree at
one cut, and for every other act its answer and the SHA-256 of its facts.
The reason: the acts of the wide scopes hold the text of the repository
again, about 116 MB, and they can be made again from the program and the
commit.

**19:41. Sid's answer,** as he typed it, but for the names of two models,
which stand in square brackets here: "Yes to all the defaults ypu said ..
except usage .. so for builders yess use the [one model] and you can uss
xhigh or max soth those note only for builders. Ifff you need thinking or
anything else like tga you can use [a higher model] xhigh or [the same at
max] but ATMOST 2 and only gor thinking and higher level work. There are
quite a few questions i m interested to see how you think through and
arrive at what type of research will come out of it if any. I would say
you to be very intellectually honest"

How the session reads it, said to him in chat at 19:43 and his to turn:
tonight's acts go into a store that is thrown away, and the kept log comes
later from the same program run against his depot; nothing is pushed (his
yes is to the default, which was that); builders run on the model that he
names for them, with no limit on their number, and at most two sessions of
the model that he names for thinking are used, for thinking only;
the reading of his two words stands. He asks for three things beyond the
runs: how the questions were thought through, what kind of research could
come of it "if any", and intellectual honesty.

**19:42 to 19:49. First results of the builders** (theirs, in `runs/`; not
yet judged by the session). The cutter read 809 of 814 Clojure and EDN
files, and none of the five that it could not read is in "kept". The core
put "kept" into the store under cut B (135 files, 6,097 parts, 28,239 facts
in 112 acts, all accepted) and brought back 135 of 135 with git's ids, from
16 range reads. The sort: of 1,160 definitions of kept source, 10.3% are
values and tables and 89.7% computation; docstrings are 35.4% of its bytes.
A wall that no guess foresaw: the wire turns away a frame that holds a run
of more than 65,536 characters with no blank or delimiter, before any gate
sees it.

**19:50. A weakness of the procedure, and four runs added to meet it.** The
number that the procedure leads with, "comes back byte for byte", is close
to true by construction: a cut that tiles a text, sent and read back in
order, gives the text. 135 of 135 says that the program has no bug and that
the limits were met, and little else. The procedure's first guess was
written as if it were a finding. The places where the result is not known
beforehand are others, and four runs were added for them
([briefs/additions-1.md](briefs/additions-1.md),
[briefs/builder-3.md](briefs/builder-3.md),
[briefs/builder-4.md](briefs/builder-4.md)):

1. **Arm H:** a third rule for a thing's id in the replay, the id is the
   content (git's own model, at the grain of a part). Reason: N and K are
   both "a place that changes"; the third family is "a value that never
   changes", and Sid's June note asks about exactly this ("3 identies").
2. **The second turn:** a store started from the code that came out of the
   store. Reason: it tests whether what was stored is enough to build the
   store, which equal bytes of 135 files do not say.
3. **Two writers on one file,** six cases, beside git's merge of the same
   two edits. Reason: the vision says that agents and humans can build on
   what is kept as data "without getting into git merge deadlocks". Nothing
   in the procedure held that sentence against the store as it is.
4. **Where the changes go:** the history's changes to kept source, counted
   by the sort's classes, and docstring apart from code. Reason: the sort
   says what the code is on one day. "How do I optimise for building" turns
   on what is changed, and how often.

**19:51. The session's guesses for the added runs, written before any of
them ran.** Numbered on from the procedure's seven.

8. *Arm H.* Trees at the last commit and at three earlier ones come back
   byte for byte by reads alone; under N and K only the present does,
   without a fold of the lane's acts (this holds by construction, and is
   said for completeness). H writes more facts for a median commit than K,
   between 1.5 and 3 times, since every commit writes its tree and each
   changed file a new list of parts. The reads before writing (is this text
   there already) are about as many as the parts of the changed files, some
   hundreds for a commit. For the commit that moves thirteen files
   (`085bca4a`), H writes fewer than 20 facts for the moves, K one for each
   file, N thousands.
9. *The second turn.* Three times yes, at 75%. If it fails, then because
   the runtime needs a path that "kept" does not hold (a resource, a page of
   the sign-in), which would say that the scope was drawn too narrow, by the
   session.
10. *Two writers.* (1) Two functions far apart: git merges, the store takes
    both, no difference. (2) The same function: git stops; a shared lane
    that already holds the place refuses the second writer; a shared lane
    that does not hold it yet takes both and the later wins with no word to
    either; two lanes take both, and a plain read gives the nearer with no
    word. (3) Both add at the end: git stops; the store takes both, with one
    order number twice, and the file reads as Clojure with both functions.
    (4) Neighbours: git merges if a line between them is unchanged; the
    store takes both. (5) One renames, one calls: git merges and the program
    is broken; the store takes both and the program is broken; neither says
    so. (6) A careless writer: git has no such writer and stops; the store
    takes the write and the first writer's text is no longer current, with
    no word. In sum: git stops in three of six; the store raises a conflict
    to a writer in one setting of one case. The store lets through one case
    that git stops for no good reason (3), and loses a writer's current text
    with no word in two (2 in a fresh or separate lane, 6).
11. *Where the changes go.* Values and tables, 10.3% of the definitions, take
    between 5% and 12% of the changes to definitions, the session's point
    guess 8%. For each hundred parts, tables are changed at least twice as
    often as computation, and plain values less often than computation.
12. *Docstrings.* Of the changes to computation parts, at least 30% change
    only the docstring or comments and leave the code as it was; point guess
    35%.

**19:52. The session's view of what research could come of this, written
before the related-work view is read.** Numbers in this entry are recalled,
not checked tonight.

- Tonight is an engineering spike with its procedure written first. What it
  can give: inputs to Softland's design (limits, missing means, what each
  rule of identity costs), a thing to look at, and a method that later
  imports can reuse. It cannot give a research result: one repository, no
  one working in it, and constructions that are known.
- The parts are old. Smalltalk kept methods as records in a shared store
  (ENVY, 1990s) and later moved back to files to live with git (Tonel).
  codeq (2012) put git history into Datomic at the grain of a definition.
  Unison keeps definitions by the hash of their content, with names as data
  beside. Glean, Kythe and CodeQL keep code as queryable facts, read-only.
  Merging at the grain of a declaration is twenty years of papers
  (semistructured and structured merge), with a stable result as the
  session recalls it: fewer false textual conflicts, some new mistakes, and
  the conflicts that only a build or a test finds stay.
- What is new is who writes. Those systems were made for people, and
  lost to the pull of everything that works on files. Agents need no editor.
  They need to find the parts that matter, and to write at once with many
  others without losing work. So the questions that earlier work could not
  ask: (a) with many agents at once on one codebase, is the whole cost of
  bringing their work together lower in a store with a place for each
  function, lanes and overlay reads than with git worktrees and merges;
  (b) does an act that records what its writer read make it possible to
  find and redo work whose grounds have changed; (c) does a declared model
  with made code hold up when agents and people both change it.
- The session's guess of the kinds: for tonight, none. The nearest real
  kind is a report of a working system, with what was learned (the venues
  that take those are workshops on live programming and programming
  experience, and essay tracks). A measurement over many repositories of
  "where the changes go, by class" is cheap and may exist already. A
  controlled comparison of (a) is months: it needs tasks, many runs, and a
  control that is as well tuned as the store, which is the hard part.
- What the session expects the related-work view to correct: it does not
  know the work of the last two years on many agents in one repository.

**19:53. Started:** builder 3 (two writers, its runtime on port 8900),
builder 4 (where the changes go, no store), and the related-work view
([briefs/thinker-1.md](briefs/thinker-1.md)): one thinking session, the first
of the two that Sid allows, asked for its view and the grounds, with web
search, and told to send no word of this project outward. Builders 1 and 2
were told of their additions at 19:45. The procedure's line "at most two
builders" no longer holds, by Sid's answer; the procedure's page is
left as it was written, and this entry is the change.

**19:57. A fifth run added: the trial, an agent that builds in the store**
([briefs/builder-5.md](briefs/builder-5.md)). Reason: passes B to D change
the code in the store with a program written for exactly those changes.
Nothing yet has an agent take a task and work from the store alone, which
is what "building in Softland" would be. Builder 5 makes a small command
line over the store (a list of a file's parts, one part's text, who uses a
definition, a search that has to read the whole lane, a write of one part,
the tree out, the proofs) and three tasks with checks: a limit changed
through the tree, a command added, a function renamed. Then two fresh
agents do the three tasks, one with the store and that command line and no
file of the code, one on plain files with its usual tools. One run of each.
It can show what the work was like and what it read. It cannot show which
way is better: one run, a command line made in an hour against tools made
over years, and an agent that has been trained on files.

A second small addition, to builder 4: for each commit of the history, the
bytes of the files that it changed beside the bytes of the parts that it
changed. Reason: that ratio is the least that a writer would have to read
at the grain of parts, against the grain of files, if it knew where to
look.

13. *The session's guess for the trial, before it runs.* The agent of the
    store finishes all three tasks, and so does the agent of the files. The
    agent of the store takes at least twice the time (each call starts a
    JVM). It reads fewer bytes on the command and on the rename (half or
    less), and more on the limit, where it has to search by text and the
    store can only be read whole for that. Its list of awkward places is led
    by: no search by text, the relations go stale at its first write, and a
    part's whole text has to be written again for a change of one line.
14. *For builder 4's ratio.* For the median commit, the parts that it
    changed are under 15% of the bytes of the files that it changed.

**20:00. A change of wording, not of procedure.** The session's own lines
here and one line of the procedure named the models that run the builders
and the thinking. They now say "builders" and "a thinking session": which
model ran which part is told to Sid in chat, and his own words above stay
as he typed them. The earlier commits of this folder still hold the old
lines.

**20:01. Builder 4 is done: where the changes go**
([runs/change-rate/RESULT.md](runs/change-rate/RESULT.md)). What its run
printed: 96 commits of the first-parent line change Clojure of kept source,
from 6 October to 3 December; 2,799 parts changed, and 5,663 changed, added
or removed.

| class | parts at the subject | changed | changed for each 100 | of the changed: docstring only | code |
|---|---|---|---|---|---|
| `ns` forms | 48 | 403 | 840 | 74.7% | 25.3% |
| values | 101 | 205 | 203 | 63.4% | 36.6% |
| tables | 14 | 85 | 607 | 17.6% | 75.3% |
| computation | 1,041 | 2,079 | 200 | 55.4% | 44.3% |

Held against the guesses. 11: values and tables took 10.6% of the changed
parts and 11.4% of all changes (12.5% of the changes to definitions): at the
top edge of the range, off the point guess of 8%. Tables are changed three
times as often as computation: holds. Plain values less often than
computation: does not hold, the two rates are equal. 12: 55.4% of the
changes to computation left the code alone: holds, and by more than
guessed; one merge (`752feb3c`) carries 895 of the 1,604 docstring-only
changes, and without the three largest commits the share is 31.8%.
14: the parts that the median commit changed are 37.5% of the bytes of the
files that it changed, and not under 15%: the guess was wrong by a factor
of 2.5.

Checked by the session, with git alone and not with the builder's program:
the history of the first lines of `softland.store.act/parse`, which the
builder counts as changed fifteen times and never in its code, shows
changes of its docstring in each commit looked at. The stock equals the
sort's, class by class (the builder's own check).

The session's judgment of it:

- The writing lands in the namespace docstrings. Of the twenty parts that
  were changed most often, eleven are `ns` forms, changed for their prose
  (`softland.store.act`: 26 times, once for code).
- The code changes land in the tables that declare things. `act/shapes` and
  `declaration/rule-checks` are third and fourth of all parts (18 changes
  each, 16 and 13 of them code); `store-keys` 16. The plain numbers
  (`max-facts`, the waits) changed once, in their docstrings. So of the
  three cases that were chosen for the sheet's third row, the limits are the
  one where making it a fact buys least, and the declared tables the one
  where it buys most. The choice of cases was made before this was known.
- More than half of all changes to parts were changes of prose inside code.
  In a store that keeps a function as one text, each of them writes the
  function's whole text again, and a change of prose cannot be told from a
  change of code without reading both texts.
- A commit here is broad: the median one touches 99 KB of files and changes
  32 KB of parts in them. Reading at the grain of parts would have saved a
  writer less than a factor of three, at the very best.
- What it cannot say: this is two months of one repository in the weeks in
  which its store was built, written by one person with agents; seven
  merges each count as one change; a renamed part counts as one removed and
  one added.

**20:02. A follow-up to builder 4, and the guess for it.** Asked: for each
commit, the bytes that each grain would write into an append-only store,
beside the bytes of the lines that git says were added. Reason: the store
keeps a value whole, so the grain of the cut decides how much the log grows
for one change; over years of many writers that is a cost of its own. Two of
the numbers are known from the builder's section 8 (whole files 13.2 MB,
parts 5.7 MB without gaps, over 96 commits; the code itself is 0.84 MB).

15. *The session's guess for what is not known yet.* The lines added sum to
    between 1.5 and 2.5 MB. So whole files write five to nine times the
    diff, and parts two to four times. With the docstring as a place of its
    own, parts write between 55% and 75% of what they write without.

**20:05. Builder 4's follow-up: what each grain would write**
(section 9 of [runs/change-rate/RESULT.md](runs/change-rate/RESULT.md)).
Counted from the texts, with nothing sent, over the 90 commits that change a
file which was there before:

| grain | bytes written | times the diff | times the code's own size (836,406) |
|---|---|---|---|
| the lines that git says were added | 1,614,365 | 1 | 1.9 |
| whole files | 13,183,784 | 8.2 | 15.8 |
| parts | 5,717,843 | 3.5 | 6.8 |
| parts, the docstring a place of its own | 4,910,109 | 3.0 | 5.9 |

Guess 15, held against it: the lines added sum to 1.6 MB (guessed 1.5 to
2.5): holds. Whole files 8.2 times the diff (guessed five to nine): holds.
Parts 3.5 times (guessed two to four): holds. With the docstring apart,
parts write 86% of what they write without (guessed 55 to 75%): does not
hold. The session's reason for the miss, a judgment: where only the
docstring changed, the docstring is most of the part (a namespace form is
nearly all docstring), so taking it apart saves little text. What the split
would give is that a change of prose and a change of code are two places
and can be told apart; it does not make the log much smaller.

What the table says for the store's design, a judgment: the store writes a
changed value whole, so the log of code grows by a multiple of the change,
and the multiple is set by the cut. In two months this history would have
written the kept source's own size 6.8 times over at the grain of parts.
Git wrote it 1.9 times over, before its own packing.

**20:11. Builder 3 is done (two writers), and the outside view is in.**
Builder 3's table ([runs/two-writers/RESULT.md](runs/two-writers/RESULT.md)),
one run in each cell, the file `src-store/softland/store/door/text.clj`:

| case | git | one shared lane, the place not yet held | one shared lane, the place held | a lane each |
|---|---|---|---|---|
| 1 two functions far apart | merged | both taken | both taken | both taken |
| 2 the same function | stopped | both taken; the first writer's text gone from every read, no word | the second refused, `:replaced-fact-not-current` | both taken; the nearer lane wins, no word |
| 3 both add at the end | stopped | both taken; one order number twice | (no place held before) | both taken |
| 4 neighbours | merged | both taken | both taken | both taken |
| 5 one renames, one calls | merged, broken | both taken, broken | both taken, broken | both taken, broken |
| 6 a careless writer | stopped | as case 2 | both taken; the second writes over the first, no word | as case 2 |

Every cell is as guess 10 said. The outside view filled the same six cases
from the model page alone, before the table existed, and got the same. So
this run is a check that the store does what its page says, beside git,
and not a discovery. What neither foresaw, from the builder's run: in case 3
two calls of the experiment's own program brought the two new functions out
in opposite orders, since nothing in the store decides between two equal
order numbers; and `raised` with the lanes `base,l1,l2` shows no clash,
while with `l1,l2` it says `:stale? true`, and only because the builder's
acts carried `:based-on`, which neither the core's `send!` nor the command
line's `write` puts on an act.

The outside view ([runs/related-work/VIEW.md](runs/related-work/VIEW.md)):
thirty-five rows of earlier work, what tonight's runs repeat, four open
questions, the kinds of research, and eleven weak points of this procedure.
It could open no page from this container (the network refused the hosts),
so every source is a search summary or recalled, and marked so. The session
checked three of them by a search of its own (CooperBench, arXiv
2601.13295; STORM, arXiv 2605.20563; PIE, Xerox PARC CSL-80-5, 1980): each
exists and says what the view says in kind; for CooperBench the two
summaries give different figures. Nobody has read a paper in full tonight.

Its answer on research, in short: from tonight's runs as they are, none; a
spike whose worth is inside the project, yes; an essay, not before the
store has been the place of truth for two or three months; one cheap
measurement over many repositories (builder 4's count); one controlled
comparison with a real claim (check an agent's write against the
definitions that it read, not the files), which is months and paid runs and
does not need this store.

How it sits beside the session's own view of 19:52: the same on tonight
(none), on the essay, and on the comparison being the real work. It adds
what the session did not know: that the comparison's neighbours exist
already at the grain of a file (STORM and others, 2026), so the open
variable is the grain; that reads through a list of layers were built in
1980 (PIE, whose words are "layers" and "contexts"); and that the session's
"record of what an agent read" has a draft specification and products. It
is harder than the session was on the two-writer run (a check of
conformance) and on the guesses (several cannot fail).

**20:11. Five additions, from the outside view's weak points**
([briefs/additions-2.md](briefs/additions-2.md)), and the session's guesses
for them, written before any ran:

16. *Other repositories.* In six public Clojure repositories, values and
    tables are between 5% and 15% of the definitions in each. Tables are
    changed between one and two times as often as computation, part for
    part: this repository's three to five does not carry over. Changes of
    the docstring alone are under 15% of the changes to computation in each:
    this repository's half is its own rule about prose.
17. *Git with a file for each part.* It stops in case 2 alone when the order
    is in the names, and in cases 2 and 3 when the order is in one file. So
    what the store lets through in case 3 comes from the grain and from
    where the order is kept, and not from the store.
18. *This repository's own merges.* Where both sides of a merge changed
    Clojure, in at least 70% of the merges they changed different files.
    Both sides changed the same part in at most three merges.
19. *The second rater.* Agrees with the program on at least 90 of 100 forms;
    the differences are at the edge between a value and a table, and at a
    `def` of a call.
20. *The matcher.* A match by git's own move of a file, or by kind and name
    in the file, is right in at least 98 of 100; by equal text in the
    commit, 95; by near-equal text, 80. Of 50 parts called new, at most 5
    have a part before them that a reader would name.

Not done, of the eleven: the guesses will be marked "by construction" or
"open" in the report, and only the open ones scored; each "the store
cannot" will carry the gate's word or the line of source.

**20:19. Three results in, each held against its guess.**

*The second rater (guess 19).* A reader that had the procedure's rule and
the text of 100 forms, and not the program's answers, gave each form a
class. The sample: 14 tables (all of them), 4 computed values (all), 30
values, 40 computation of which 20 are `def`s, 6 `ns` forms, 6 others;
drawn with the seed 20261205. Held against the program by a script: **100
of 100 agree.** Guess 19 (at least 90) holds; the differences that it
expected are not there. What the rater doubted: `longest-wait-ms` (its
`quot` is arithmetic, though the rule's list does not name it), and the
seam's `default-numbers` (a table by the rule, though a reader would keep it
as records, as a value is kept). It noted that five of the tables hold
function literals or the names of functions and read as code. What this
agreement measures: that the program applies the rule as a reader does. It
does not measure whether the rule is the right reading of Sid's "CRUD":
that is still the session's reading.

*This repository's own merges (guess 18;
[runs/change-rate/RESULT.md](runs/change-rate/RESULT.md), section 10).* The
history holds 9 merges, of 25 to 28 November. In 6, one side changed no
Clojure. In 3, both sides did: in 2 of those the two sides changed no file
in common; in 1 (`cc7c1b1c`) they changed 9 files in common, and in 7 of
the 9 the same part (8 parts; in 7 both changes were code). Guess 18: "in at
least 70% different files" comes out at 2 of 3, under the line, and three
merges carry no rate either way; "the same part in at most three merges"
holds, with 1. What the session did not expect, and it goes against a
sentence that it would have written: made again with git, that one merge
**stopped in 2 of the 7 files and merged 5 with no word**, since the two
sides had changed different lines of one form. So a store that holds one
fact for a part sees two writers at one place in 7 files where git stops in
2. A part is finer than a file and coarser than git's lines. Whether git's
5 silent merges were right is not checked.

*Git with a file for each part, the other order, and case 3's order (guess
17; [runs/two-writers/RESULT.md](runs/two-writers/RESULT.md), part 2).*
With the order in the files' names git stops in cases 2 and 6 (one pair of
edits) and merges case 3; with the order in one file it stops in case 3
too. Guess 17 holds as written. Every clean merge by parts equals the
store's file byte for byte. So what the store lets through in case 3 is the
grain and where the order is kept, and what is the store's own is cases 2
and 6: a write that names no current fact becomes current. With R2's act
sent first: in the fresh lane the act sent last is the one read, whoever
wrote it; where the lane held the place, the first sender is kept and the
second refused, whoever it is; and in case 6 the careless writer wins in
both orders: sent last it overwrites, sent first it moves the place on,
and the careful writer, who named what it read, is the one refused
(`:replaced-fact-not-current`). Case 3's order was decided by the hash of
two random ids, differently in the program's two readers, and not by who
wrote first.

**20:24. The trial is started.** The bench is ready
([runs/trial/BENCH-READY.md](runs/trial/BENCH-READY.md)): "kept" at the
subject in a lane `base` on the runtime of port 8900, the uses in a lane
`edges`, a lane for each task, and one command line, `bin/x1s`, with twelve
calls; for the other agent three folders of plain files. The untouched tree
out of the store equals git's in 135 of 135 files, and the three checks say
NOT DONE on untouched trees.

Two fresh agents, the same model and the same words, one run each: **S**
has the store and that command line and may read no file of the code; **F**
has the files and its usual tools. Tasks 1, 2, 3 in order
([runs/trial/TASKS.md](runs/trial/TASKS.md)).

What the session added before the start, and why:

- **A sheet for each agent** (`runs/trial/FOR-S.md`, `FOR-F.md`), cut from
  the bench's page, since that page also holds the builder's notes on where
  the old limit and the old name stand, which would have told both agents
  the answer.
- **One whole check at a time** (`runs/trial/run-check.sh`, a lock, and a
  log of each check's start and end). A check runs the store's four pure
  proofs, 7 minutes tonight, each a JVM; the machine has 4 GB free with
  three runtimes up. A check also has a quick form without the proofs.
- **A task is given up 60 minutes after its start.**

What this makes of the measures, said before any number is in. Time on the
clock is poor: each call of S's command line starts a JVM (6 to 16 s, a
property of a bench made in an hour and not of the store), a check can wait
for the other agent's, and the builders load the machine. So the measures
that carry are the counts: calls, what an agent was given to read, what it
wrote, how many checks it needed, and done or not. Time is given with the
checks taken out, and marked as weak. Guess 13 stands as written at 19:57.
The check of task 1 is a list of patterns made by the bench's builder: it
is narrower than the task's words, and the same for both agents.

**20:29. Pass C is in: 97 commits replayed as acts, three ways of naming a
thing** ([runs/pass-c/RESULT.md](runs/pass-c/RESULT.md)). Scope: the store
and its proofs. No act was refused in any arm. In every arm the tree at
four commits equals git's, byte for byte.

| | N: the id from the name | K: an id of its own | H: the id is the content |
|---|---:|---:|---:|
| facts, 97 commits | 47,748 | 67,835 | 25,386 |
| median facts of a commit | 99 | 148 | 72 |
| acts | 256 | 331 | 179 |
| commits in more than one act | 40 | 46 | 31 |
| reads | 65,197 | 66,151 | 67,858 |

Against guess 3, all three parts fail. "The median commit writes 30 facts or
fewer": 99, 148 and 72. "Without a move the two arms are within 10%": 59 of
the 97 commits are. "A commit that moves files costs N more than 20 times
K": `085bca4a`, 18.5 times (3,689 facts against 199).

Against guess 8. Past trees by reads alone under H: yes, and N's tree at an
early commit came back only by reading all of the lane's acts and applying
the accepted ones by stamp (said beforehand to hold by construction). "H
writes 1.5 to 3 times the facts of K for a median commit": wrong, and in
the other direction: H writes half of K's and less than N's. "Some hundreds
of reads before the writes of a commit": yes, a median of 382, 67,858 in
all for 25,386 facts, since the store has no "write this unless it is
there". "H writes fewer than 20 facts for the moves of `085bca4a`": cannot
be told: that commit also changes 310 lines, and its 173 facts under H are
for both.

What the session got wrong, beyond the numbers:

- **K writes 42% more than N, and the cause is a rung of the session's own
  procedure.** Of K's 36,452 replacing facts, 25,930 are `:part/order`. The
  rung "equal text anywhere in the commit" matched 29,816 gaps by their
  text, 3,189 of them to a gap of another file: a gap of two newlines is
  the same text as a hundred others. So old gaps were handed to new places
  out of order, and the parts around them were numbered again. The rung is
  right for a function that moved and wrong for text that has no identity
  of its own. Left as run, since the rungs were fixed beforehand; it is a
  finding about matching, and a fault in the procedure.
- **A commit is not one act.** 40, 46 and 31 of the 97 commits needed more
  than one act (256 facts each at most), so a reader between two acts of
  one commit sees half of it.
- **A lane whose id is lost cannot be found again.** The K run threw before
  it had written its lane's id; `:held` reads one named lane only
  (`{:could-not :read-the-query :why :lanes-not-named-one-way :at :lanes}`
  with none named), and no read gives the lanes that a party holds a
  permission in. K was run again.

A labeller that sees no rung is judging 200 rows of the matcher (50 of each
rung, and 50 called new) for guess 20
([briefs/labeller.md](briefs/labeller.md)). It adds a label that the guess
did not foresee: text for which "the same one?" has no sense.

**20:30. The matcher, judged by a reader that saw no rung (guess 20).** 200
rows drawn by builder 1 with the seed 20261205; the labels are in
[runs/pass-c/matcher-labels.tsv](runs/pass-c/matcher-labels.tsv), held
against the rungs by a script. One reader, one pass.

| the matcher's rung | rows | same thing | not | no sense to ask | unclear |
|---|---:|---:|---:|---:|---:|
| kind and name in the file | 50 | 50 | 0 | 0 | 0 |
| equal text anywhere in the commit | 50 | 8 | 0 | 42 | 0 |
| near-equal text | 50 | 46 | 3 | 0 | 1 |
| called new | 50 | (30 new) | (0 had a part before) | 20 | 0 |

Against guess 20: kind and name, 98 of 100: holds (50 of 50). Near-equal
text, 80: holds (46 of 50; the 3 wrong and the 1 unclear are all gaps that
hold a section's header in a comment). Called new, at most 5 of 50 with a
part before: holds, with none; the reader was shown at most 30 of the
parts that a commit removed, and one commit removed 276, so "none" is "none
among those shown". Equal text, 95: the guess asked the wrong question. 42
of its 50 rows, and 20 of the 50 called new, are gaps of blank lines, where
"the same one?" has no sense. The sample had no row for git's own move of a
file.

What it says: where a part has a name, the matcher is right. A third of the
sample (62 of 200) is text with no identity, and that is where the rule of
an id of its own spends its facts (pass C). The procedure gave a gap a thing
and an id as it gave a function one. A gap is what lies between two things.

**20:35. What the record already holds, put beside the session's positions.**
The session had written its positions for the report from the night's runs.
It then looked in the store's pages of decisions for each, as the root page
asks, and found three already decided. The report is corrected to say so.

- **The experiments' log is kept for good** (2 December, entry 1). Asked
  whether experiments' logs are thrown away, Sid: "no never why the fuck
  would i do that? the whole value of experiments is the log of
  experiments so it can be evaluated in future as well its a study in of
  itself", and "No they will run in the live depot". Tonight's store ends
  with the container because this container cannot reach his depot; he
  said yes to that tonight. The session had drafted "the kept log: not
  yet", on the ground that a log keeps its first shapes for good. That
  mixed two things: the log of an experiment, which he wants kept whatever
  its shapes, and the lane in which Softland's code lives from then on,
  which nobody has chosen. The position is now: run it in the live depot
  as an experiment's log; do not call any lane of it "the code". And the
  night's acts are written out as files before the runtimes stop
  ([briefs/additions-3.md](briefs/additions-3.md)).
- **Two writers of one fact** (27 November, question 10 of the permissions
  page): "they should be raiesed and decisions lay on that group or lane or
  whatever but we are not conflating in the system and making decision for
  them ofc we can have a defult ones." It stands as: the store takes both
  and raises the conflict. The model page lists the keeping of concurrent
  replacements as not built. So tonight's six cases are not a new question
  for him: they show what the store does today in place of what he
  decided, and one caution for the default (a part is coarser than a line).
- **A read as of a stamp** (14 October, entry 5): "time travel will do
  later". The replay of commits is a use that asks for it.

Also counted, for guess 7: of the import program's 1,858 lines that are not
blank (the core, the line to the runtime, the commands, the replay, the
cutters, the git reader, the join of the uses), 1,442 (77.6%) know no
format of the subject, by the session's own sorting of the files, with the
cutting namespace split by function. The guess (70% or more) holds. It is a
rough count: a file is sorted whole.

**20:36. Six other repositories (guess 16), and builder 1's last items.**
Builder 4's count, unchanged, over the most recent commits of six public
Clojure repositories ([runs/other-repos/RESULT.md](runs/other-repos/RESULT.md)).
The clones were read as git objects; nothing in them was run.

| repository | commits | values and tables, of definitions | changes per 100 parts: computation | values | tables | tables to computation | prose only, of changes to computation |
|---|---:|---:|---:|---:|---:|---:|---:|
| Softland | 96 | 10.3% | 200 | 203 | 607 | 3.0 | 55.4% |
| ring | 45 | 5.6% | 69 | 0 | (few) | | 14.7% |
| next-jdbc | 37 | 7.0% | 17 | (few) | 0 | | 13.6% |
| sci | 262 | 4.4% | 118 | 16 | 140 | 1.2 | 0.7% |
| malli | 59 | 1.8% | 18 | 0 | (few) | | 2.8% |
| clj-kondo | 153 | 5.5% | 36 | 18 | 117 | 3.2 | 2.9% |
| penpot | 300 | 15.5% | 17 | 7 | 20 | 1.2 | 1.7% |

"(few)": under ten parts of the class. Against guess 16: values and tables
at 5 to 15% of the definitions holds in three of the six (ring, next-jdbc,
clj-kondo). Tables at one to two times computation holds in two of the
three that have enough tables (sci, penpot); clj-kondo is at 3.2, on two
tables that carry 21 of its 27 changes. Prose only under 15% holds in all
six.

What it says, with its limits. That more than half of the changes to a
function are changes of its prose is **Softland's own**: elsewhere it is
under 3% in four repositories and about 14% in two (and ring's falls to
2.9% when its `defproject` forms are left out, whose version text passes
the docstring rule). That plain values change as often as computation is
also Softland's own (elsewhere none to half). That tables change faster
than computation, part for part, is seen in the three repositories with
enough tables, at 1.2 to 3.2 times; Softland's 3.0 is at the top of that
and not outside it. Limits: six repositories, windows from seven weeks to
twenty months, a rule that reads form and not meaning (a top-level reader
conditional is sorted as "other", which hides about half of sci's code),
and no row checked by hand. The outside view's question D asked for about a
hundred repositories.

Builder 1's last items: the tree at an early commit made from the lane's
acts by stamp alone is right for K as well as N (34 of 34). A read of 1,000
acts of one lane gave `{:could-not :reach-the-store :threw
CallbackException}`; pages of 100 work.

**20:41. Two things went wrong in the trial, one the machine's and one the
session's own.**

*The machine.* At 20:32 the kernel killed the runtime on port 8900 (`Memory
cgroup out of memory: Killed process 14608 (java) … anon-rss:2965436kB`).
The limit of the memory group that every builder's process runs in is 13.4
GiB, not the machine's 15: three runtimes (3.2, 1.7 and 3.0 GB), the trial's
proofs, a control's proofs, and about ten of the store agent's command-line
JVMs at once came to it. The store was in memory, so every lane on that
runtime went: the trial's bench (`base`, `edges`, `t0` to `t3`) and builder
3's two-writer lanes. No result file was lost: builder 3's acts as sent and
their answers are in its run files. What it cost: the store agent's first
try, and the read-back of builder 3's lanes as the store held them
([runs/log/3/LANES.md](runs/log/3/LANES.md) lists the 32 lanes).

The session had seen the risk at 20:24 and written a lock for the proofs.
It had not thought of the store agent starting ten JVMs at once, nor read
the memory group's own limit. Builder 1's runtime on 8500 was stopped at
20:39, after its lanes' acts were written to files; the runtime on 8900 was
started again at 20:40; builder 5 is setting the bench up again.

*The session's own.* `runs/trial/run-check.sh`, the wrapper that both
agents were told to run checks through, did not parse: an apostrophe inside
`"${3:?the tree's folder}"`. The session had written it at 20:24 and
never run it. So no check ran through it, and the log of checks is empty.
The store agent, held to the rule not to read the check scripts, could run
no check at all in its first try. The file agent's proofs are running in
its folder for task 2, so it went round the wrapper; how will be in its
account. Fixed at 20:40 and checked with `bash -n`.

*The store agent's first try*
([runs/trial/account-s-first-try.md](runs/trial/account-s-first-try.md)),
kept as a result of its own: in the ten minutes before the kill it made 43
calls, read 40 MB through 7 scans, found that `max-act-bytes` and
`:run-start-places` depend on the limit, prepared new texts for 28 parts,
and had written nothing. What it wanted: a scan under a path, a count by
word, many parts in one call, and uses that reach numbers stated in prose.

*What happens now.* A fresh agent of the store starts from the beginning
when the bench is up, with the wrapper fixed, with at most two calls of the
command line at a time, and with the first try's prepared texts moved out
of its folder. The file agent goes on as it is, and was told that task 2's
check needs the runtime. So the two arms no longer ran under the same
conditions: the file agent worked for about twenty minutes with a broken
wrapper and one outage; the store agent's counted run begins after both.
The trial was one run of each before; it is weaker now, and the report
will say so.

## 20:47 The trial starts again

Ran. The bench is up on the restarted runtime on 8900 (the bench builder's
`resetup.sh`: `base` 112 of 112 acts accepted, 28,239 facts; `edges` 361
of 361; empty lanes for the three tasks; the tree out of an untouched task
lane has git's ids for 135 of 135 files). A correction to what the session
wrote an hour ago: the ids of the parts are **not** new. That arm draws
them from a fixed seed in the order of the paths, so only the lanes' ids
are new.

A fresh agent of the store was started at 20:47 with the same words as the
first, and one line more (at most two calls of the command line at a
time). Before it started, the first try's working files (its prepared
texts, its scripts, its scan's output, its tree) and the bench builder's
own check outputs were moved out of its folder, to
`scratchpad/orch/s-first-try` and `scratchpad/orch/b5-check-outputs`, and
the bench's log was started empty (the first try's log is kept as
`runs/trial/bench-log-first-try.edn`).

The file agent was told that the runtime and the wrapper are back, and to
print task 2's start again if it had been held up.

Judged: the two runs are no longer under equal conditions, and the report
has to say so where it gives the trial's numbers. The file agent worked
its first 20 minutes with a wrapper that did not parse and went round it;
it met one outage. The store agent's counted run starts after both, on a
machine with one runtime fewer. One run each was never a comparison of
two ways of working; it is now also not a clean pair.

Builder 2 was told the limit on memory (13.35 GiB for all processes
together), to start the second turn's runtime only when under 8,000 MiB
are in use, and to write the second turn as not run if that does not
come by 22:15.

## 20:54 The session's positions, held against the project's review questions

Judged. Before the report's list of what is Sid's to decide goes to an
examiner, each position was held against `.claude/skills/design-pitfalls`
(its last section: what do all options take as given; the leading option
on one hostile case; where the neighbour wins; whose choice it is). Four
changed.

- **Identity** was put as a pick among three rules. All three ran on the
  store unchanged, so it is no rule of the store: it is a choice of the
  tool that writes code in. The default (an id of its own) breaks where
  two writers add a function of one name: two things, no clash.
- **The prose apart** was a plain yes. The other repositories turn it into
  a default for Softland's own code only, and it has a cost the session
  had not written: the way back out stops being a joining of parts, and a
  writer of code and a writer of words are both taken.
- **Computed facts** was an either/or. It is a range of three, and the
  middle one (a tool's lane of made facts that name the stamp they were
  made from) is what the trial's bench did without the stamp. It is a
  cache by the root page's word.
- **The floor's tables from facts** was "where CRUD pays first". It does
  not stand: the floor cannot be facts at run, and at build it needs a
  first copy as a file and the review that code gets. Where CRUD at run is
  wanted the code already has it.

Ran, for the last: the 119 definitions that are data by their form, sorted
by their names (the session's sorting, not a reading of each): limits 28,
the model 25 (13 of the 14 tables), the words the system says 17, names
and patterns 30, times 12, named a default by the code itself 7. Read: the
three maps called `default-numbers` say "An opener can give another at
`open`"; a lane's three settings are facts (`src-store/MODEL.md`).

Also changed: the report said that two lanes over one base are Sid's June
line "as the store has it today". That put his word "layer" on the store's
lane. It now says that the two matched for this one case and are not one
thing.

## 20:57 The examiner is started

The second and last session of the higher kind that Sid allowed (at most
two, for higher-level work only) was started at 20:56 with
[briefs/examiner.md](briefs/examiner.md): to break the report, not to
confirm it. It reads only, and writes one file,
`runs/examiner/FINDINGS.md`. It was started before the trial, the three
cases and the second turn are in, so that there is time to act on what it
finds; those passages are marked as not written, and it was told to leave
them. What it finds, and what is changed for it, comes below when it hands
back.

Ran, a fault of the bench's counter found while writing the reader of its
log (`runs/trial/bench_log.py`): one `scan` of the first try counts
2,236,976 range reads in 25 s, which cannot be (the others count 16). The
reader marks any line over 10,000 reads as suspect and leaves its reads
out of the sum.

## 21:04 Sid allows the push; the session's own commits are made fit for it first

Sid, in chat: "And yes push is allowed". Until then nothing was pushed, by
the default that he had said yes to.

Ran, before the first push. The branch did not exist on the remote. Two of
the session's early commits held ten lines that named a model, in the
notebook and the procedure, and the notebook quoted Sid's answer with the
names in it. Nothing that is pushed may name a model, so the session
rewrote its own commits, none of which had left this machine: the ten
lines now read in every commit as they read at the end (role words), and
in the quote of his answer the two names stand in square brackets. His
own words are in the record. One stale commit id in the notebook was
taken out. The rewrite ran on a temporary branch in a working copy of its
own, so that no file the builders were writing was touched.

Checked after it: 28 commits as before, with the same authors, dates and
messages; the tree of the last commit is the same before and after
(`e1c0d27`); no commit's notebook or procedure names a model. What is
left are paths of the repository's own files in the census's listings.

The bundles sent through the app at 19:40 and 20:15 hold the commits as
they were and are replaced by the branch. Nothing is merged, and no pull
request is made: he has not asked for one.

## 21:06 The loop, the three cases and the second turn (guesses 4 and 9)

Builder 2 handed back at 21:05. The session read its two result files
whole and held its record against them (`runs/pass-d/log.edn`,
`second-turn.edn`, `whoami-printed.txt`): the counts in the report's
tables are the record's.

Ran, the loop. The tree out of the store through `[work base]` is git's
for 135 of 135 files, and five proofs give a clean checkout's counts in it
(125, 754, 297, 75, 292, none failed). Three changes, each an act, each
seen by the proofs (6, 25 and 2, and 1 checks fail). A turn at a load of
26: the act 47 to 93 ms, the tree 5 to 10 s, one file 1.2 to 2.0 s, the
smallest proof 7 to 14 s.

**Guess 4** (the same proofs: fixed; a turn under 15 s with over 80% of
it JVM and proof: open). The first held, as it had to. The second did not
hold under this load: 13 to 24 s, of which 50 to 60% is the proof and its
JVM. A second set of times on a quiet machine was not run: the builder
stopped its runtime at 21:04 rather than hold 4 GB for it while the trial
runs. So the guess is neither confirmed nor refuted for a quiet machine.

Ran, undo and the watch. A retract in the upper lane holds the place as
"nothing here": the base's text does not come back and the file could not
be made. A watch got a change 230 to 260 ms after the write.

Ran, three cases with the facts in a lane `model` and a maker for each:
the six limits and `store-keys` came back byte for byte; `commands` as
the same forms and not the same bytes (6,100 against 6,188: where a line
breaks inside an entry is no fact). One fact changed in each of the first
two gave failing checks (6 and 2 of 754). A new command was 7 facts and a
run of the maker, and ran from the tree out of the store.

Judged, from the second case: a fact in such a table is behaviour and not
description. One fact changed who may write a setting. This is the ground
for the report's changed position on the floor's tables.

Ran, the second turn. A runtime started from the tree out of the store,
took the kept trees in (112 of 112 acts accepted) and gave back git's ids
for 135 of 135 files. **Guess 9** (three times yes): held. Judged after
the fact: it could hardly fail, since the first tree was already git's
byte for byte, so it is marked as nearly fixed and says little. The
program lost its lane's id on the first run and ran again. That is the
second time in the night that a lane could not be found again, and it
stands in the report's list of what the store lacks.

Builder 2 stopped its two runtimes (8600 at 21:04, 8700 at 21:03) after
writing its lanes' acts to `runs/log/2/`. Its clean checkout is a git
worktree under the scratch folder and is left in place.

## 21:22 A count for the line of the sheet that was answered least (guess 21)

The examiner's hand-back (21:10, saved by the session as
[runs/examiner/FINDINGS.md](runs/examiner/FINDINGS.md), since its own write
was refused) says of "CRUD vs pure code in data": "answered least. It
stands on the session's reading, a rule of syntax and a sort by name; 'smth
I understand' is not taken up." That is right. Judged: what decides whether
a thing that he understands can be created, read, updated and deleted as
records may not be the form of its definition (is it a literal) but the form
of its changes. If what people do to it falls in a small set (a row added,
a row taken out, a value in a row changed), a tool with those three verbs
covers it. If they keep changing the code inside its rows, or the shape of
the rows, it is code, whatever its brackets. The history can say which.

Run: builder 7, from [briefs/builder-7.md](briefs/builder-7.md). The 140
code changes that builder 4's rows hold for the definitions that are data by
their form (values, computed values, tables), each sorted by what changed
between the two texts: one plain value; rows added, removed or changed, all
plain; the same where a changed row names a function; the same where a
changed row holds code; the rows' own fields changed; the kind of the whole
changed; could not be read.

21. *The session's guess, before the run.* Of the 140: one plain value or
    plain rows, at least half; a changed row that holds code, 30 to 40%;
    fields or kind changed, at most 15%. Of the tables alone: a changed row
    that holds code, at least 60%. Open: it could come out otherwise. If
    plain rows are most, three verbs would have covered most of what was
    done to the store's description of itself in two months. If fields
    change often, such a tool would have been redesigned as often as the
    tables were.

## 21:37 The trial is in (guess 13)

Written at 21:37; the store's agent handed back at 21:20, the file agent at
20:58. Both accounts are in [runs/trial/](runs/trial/) (`account-f.md`,
`account-s.md`), with the bench's log of the second start, the wrapper's
log of every check, both agents' diffs for each task, and the three
scripts that count (`measure.py`, `bench_log.py`, `opened.py`). The
store's lanes were read back whole by builder 5 at 21:21 into
[runs/log/5/](runs/log/5/); then the session stopped the runtime on 8900.

Ran: all six whole checks ended with exit 0 (the wrapper's log). Seconds
from each task's start to its end: files 695, 653 (from its second start;
1,309 from its first) and 788; store 1,000, 591 and 380. By the clock, from
the first start to the last end: files 2,005 s, store 1,971 s. Characters
given to the agent: files 123,218, 48,216 and 14,320; store 133,230, 34,096
and 8,646. The store's agent made 105 calls of its command line, which read
83 MB from the store and wrote 55 facts in 40 acts. The script over its
transcript shows the two sheets as its only files read, and paths into
trees only as arguments to the bench and the wrapper.

Against guess 13 (both finish; the store's agent takes at least twice the
time; fewer bytes read on two tasks, more on one): both finished. Twice the
time: not held (1.4, 0.9 and 0.5 times task by task; the same by the
clock). Fewer on two and more on one: held, for the characters given to
the agent.

What makes the times no comparison, each the session's doing or the
machine's: the wrapper for the checks did not parse until 20:40, so the
file agent ran the proofs itself in its first task and the store's agent's
first start was thrown away; the runtime was killed at 20:32, so the
store's agent started fresh at 20:47 on a quieter machine; one lock for
the whole check made the store's agent wait 142 s and 151 s; the file
agent's second and third tasks overlap by five minutes; one run each.

Read from the diffs: the two agents made nearly the same changes, and both
took the same two decisions of their own in the first task
(`max-act-bytes` to 22,118,400, `:run-start-places` to 300). The second
task's changes are the same line for line.

Seen in the store agent's trees and not carried into the report before:
`src-store/AGENTS.md`, a symbolic link in git, comes out of the store as
a plain file that holds the link's path. Pass A's result had said so
("its mode is not"), and the session had not carried it. Counted now at
the subject: 13 symbolic links and 22 executable files among 3,868; the
program wrote no fact for a file's mode.

## 21:37 What a change to declared data is made of (guess 21): the result

Builder 7 handed back at 21:25 after one run of 5.9 s
([runs/row-changes/tables.md](runs/row-changes/tables.md), `rows.edn`;
program `src/x1/b7/row_changes.clj`). Of the 140: rows added, removed or
changed with all of them plain, 73; where a changed row names a function,
17; where it holds code, 39; one plain value, 5; the fields of the rows,
5; the kind of the whole, 1. Of the 75 to values, 65 are plain rows. Of
the 64 to tables, 38 hold code and 16 a name. Nothing could not be read.
The builder read twelve by hand and agreed with all twelve; one shows that
a key renamed counts as a row removed and a row added.

Against guess 21: plain values and plain rows at least half: held (78 of
140). A changed row with code 30 to 40%: just under (39 of 140, 28%).
Fields or kind at most 15%: held (6 of 140). Of the tables, code in a
changed row at least 60%: just under (38 of 64, 59%). The builder's own
summary says 124 of 140 change rows; its table gives 129, and the report
uses the table.

Judged: the shape of these declared things held still for two months, and
what was done to them was done to rows. That is the nearest the night
comes to his "smth I understand can be CRUD", and it is still the
session's rule of form and not his list of what he understands.

## 21:37 The examiner's findings, and what was done about each

The examiner handed back at 21:10 as text; its write of a file was refused
by the harness, so the session saved the text, word for word, as
[runs/examiner/FINDINGS.md](runs/examiner/FINDINGS.md). The session then
read each cited line before it changed anything. Every finding held where
the session checked it; two were sharpened on the way (10 and 13). The
report as the examiner read it is commit `37c0071`. The changes are in
REPORT.md, RERUN.md and the page.

| | the finding, short | checked against | what was done |
|---:|---|---|---|
| 1 | a kept run was offered with no word on the freeze of gate rules after the first kept act | `src-store/README.md`, Decisions of 2 December, entry 6 and "Not built, and open" | it is now the first thing under "Yours", with the order the session would take (the rules' edition, then the gate rules, then a kept run); RERUN.md has a section on it |
| 2 | two writers written as decided and as not decided | the permissions page, question 10; the open page, C3; the model page | one statement throughout: his direction, a session's "Stands as" reading, no design; his answer quoted whole; C2, C3, C4, A5 named |
| 3 | "three times as often" is mostly size; three of four repositories, not three | `sort.edn` recounted by the session: 1,532 against 615 bytes; 1.22 times by byte, 2.07 for code; next-jdbc's 12 tables | given by part and by byte everywhere; two tables carry 36 of 85; "three of the four with ten tables or more" |
| 4 | "it is where the change is" does not follow; what users may choose was not surveyed; the sort by name has no file | builder 4's result (11.4% of changes) | the sentence is gone and named as false; "was not looked at" said in the short answer; the sort is now `runs/pass-e/by_name.py` and `by-name.tsv`, and gives the same six numbers |
| 5 | "cannot be facts at run" goes against 7 October, entry 5 | `src-store/README.md:268-274`, the model page | narrowed to what is needed before a first fact can be read; the decision named |
| 6 | "three identities, as you said in June" | `vision/LOG.md:161-173` | his line and the page it answers are given; the three rules are called the session's |
| 7 | "a lane as the unit of permission" | the Decisions of 25 November and his "5.yse" of 27 November | "unit of order; today a permission's default group is a lane" |
| 8 | turn times and what the turn's proof can see | `runs/pass-d/log.edn` | 18.2, 14.3 and 18.9 s; 45, 50 and 72%; the proof named as one that cannot see the change; the tree out as a cost that files do not have |
| 9 | "the careless writer wins in both orders" holds only where the lane holds the place | the two-writers result, "The other order" | said so in the short answer, the table's cell and the judgment |
| 10 | "no read gives `:based-on` back" is wrong | `main.clj` (`based-on-of`), the model page | corrected. Sharpened: the phrase is the model page's own, at its step 3, and its section "What cannot be got back" says otherwise; the report now says that the two lines of that page differ and that the code agrees with the second |
| 11 | a gap is not always no thing | the examiner's own count over the labels; not recounted by the session | "a blank gap"; headers named as judged to be things, with the count given as the examiner's |
| 12 | the matcher's fault is a count, not a test; no run shows the default cheap; a rename is not one fact | pass C's result; the two-writers result | all three said. Added from the trial: a rename under an id of its own ran once, 14 facts in 9 acts, and the function kept its id |
| 13 | the research passage left out four things from the outside view and overstated "catches" | the outside view's page | all four are in; the comparison is called the outside view's proposal and "not yet a test". Sharpened: against the file the one merge predicts a small effect (7 of 9), which the report now says speaks against it |
| 14 | "choices of the tool" hid that forms kept for good are his; the lacks were handed over unsorted | the root page | "What is yours to decide" is sorted by owner (yours; theirs; decided already); the fifteen lacks are numbered and sorted (gate rules, kinds of value, reads, the tool's) |
| 15 | eight small numbers | each run file | each corrected: the most-changed parts; the uses (59.0% and 79.2%, "at the line"); the unused definitions (of `src-store`, wrong for 7); the windows (to two years); ring's 14.7% (2.9%); "lines 2 to 7"; guess 15; the rater's files |
| 16 | inputs only in scratch; the rewrite of commits and the limit on higher sessions not in the report | scratch | moved into the run folders: the uses, builder 4's and 6's rows, the rater's forms, answers and key. Not kept: the six clones, the two-writer trees. Both other things are now in the report's last section |

The eight positions. The examiner gave each a hostile case. Position 2
(identity) became a setting of the lane and not of each tool. Position 3
(a read as of a stamp) took in that lanes have no order among each other
and that a stamp inside a commit gives a tree that never was. Position 4
took in that the command line's `write` names nothing, so a raise drawn
at read would hold every plain rewrite. Position 5 (the prose apart)
turned from a yes to a no at write: builder 4 drew it at read for 2,799
changes. Position 6 became partly theirs. Position 7 (the keys) got a
position and an owner. Position 8 was narrowed by finding 5.

The judgment on research. The examiner: "'None' is right, and not too
modest", and two places too proud; both changed. Its two lines for the
next sheet (how many cases; who checks other than the builder) are added,
and four sentences drafted from his whys for him to pick from.

The sheet. The examiner: "CRUD vs pure code in data: answered least."
Taken up with the count above, a guess before it. Its other two points
are now said in the report as they are: every stored shape was a file in
pieces, and nothing that is not code was run.

Not done about the findings: the matcher was not mended and run again;
the other repositories were not recounted by byte; no paper was read; the
examiner's own counts in findings 3 and 11 were checked for finding 3
only. And the examiner has not read the report as it now stands, the
trial, or the new count: nobody has tried to break those.

## 21:49 The page in its second form

The page still showed the first draft's numbers. It is typed again from
the report as it stands (`page/content.py`, built by `page/build.py`), so
the two say the same.

What changed on it:

- **The examiner's corrections,** wherever the page had the old claim: the
  tables by part and by byte; "a tenth takes a tenth of the changes"; the
  careless writer only where the lane holds the place, and the cell of
  case 6; the turn's times (18.2, 14.3 and 18.9 s) and what its proof can
  see; the uses (59.0% and 79.2%); the most-changed parts; three of four
  other repositories, with the fourth drawn at 0; the windows; the lane as
  the unit of order; a blank gap; the research table.
- **New on it:** the trial (two tables, what was not equal, what the two
  trees show, an answer to the sheet's line); the count of what a change
  to declared data is made of; the fifteen lacks, numbered, with whose
  each is; guess 21; what carries over to things that are not code; the
  six lines for the next sheet and the four drafted sentences; and "what
  is whose to decide", as two tables and a list.
- **No bars for the trial's times.** The conditions were not equal, and a
  picture of two bars side by side would invite the comparison that the
  text says cannot be made. The numbers are in a table.

One number on the page had no program behind it: the recount by byte, which
the session did by hand at about 21:15 for the examiner's finding 3. It is
now `runs/change-rate/by_byte.py`, which reads the sort's summary and
builder 4's rows and prints what the report gives: 3.04 part for part,
1.22 byte for byte, 2.07 for changes of code, 36 of 85 in two tables, 9.7%
of the forms and 11.4% of the changes, computation 78.4%.

One thing seen in builder 7's third table while typing from it
(`runs/row-changes/tables.md`, "definitions with at least three code
changes"): its column for the class shows one class for a definition whose
class differed between its changes (`act.clj`'s `rule-checks` is a table
in four of its five rows and a value after the last). The counts of the
first table, which the report uses, are by each change's own class and are
not touched by it. From that third table: 121 of the 140 changes are to
twenty definitions.

Checked: the three colours of the new stacked bars with the palette's
validator, in light and dark (all pass; in light two of them are under
3:1 against the surface, so every segment has its number in the text
below it and in the hover). No overflow at 360, 390 and 1,280 px. Read by
eye at 1,280 px light and 390 px dark. The fonts do not load in this
container (the proxy refuses the font host), so what the session saw is
the fallback faces.

## 21:52 Pass C's whole acts: out of the repository, said so, and indexed in it

Found while preparing the delivery. Builder 1 kept the three replays of
pass C whole (fifteen files, each under 2 MB, 25 MB together), and its
`runs/log/1/LANES.md` names them. The session had left them out of the
repository for their size, by a local exclude, and had said so nowhere: a
reader of the repository would have found a page that names fifteen files
which are not there.

Done:

- The fifteen files went to Sid through the app at 21:52 as one archive,
  `pass-c-acts-whole.tar` (25,753,600 bytes), with the lanes' page,
  `lanes.edn` and the indexes in it. `runs/log/1/pass-c-acts-whole.sha256`
  has the SHA-256 of each file.
- An index of each of the three lanes is now in the repository,
  `runs/log/1/pass-c-arm-{h,k-2,n}.acts-index.edn.gz`, made from the whole
  files by a small program, `src/x1/reindex.clj`, with the same
  `index-line` that the bulk imports' indexes were made with. Its
  `:facts-sha256` is over the facts as the files give them back, not over
  a read of the store, which was gone.
- The lanes' page, RERUN.md and the report's first paragraph say where the
  whole acts are.

What the indexes show, as a check that nobody had made: 181, 335 and 258
acts, every one accepted, stamps unbroken from 0; 25,391, 67,842 and
47,753 facts. Pass C's result gives the runs' facts as 25,386, 67,835 and
47,748; the 5, 7 and 5 more are the making of each lane and the lending of
it to its runs. So the kept files hold what the result says was written.

The session's choice, for Sid to turn: 25 MB of gzipped acts in the
repository's history cannot be taken out again once merged, the root page
sends large captures outside the repository, and the three logs can be
made again from the program and the commits (with new stamps and ids). If
he wants them in the repository, they are fifteen files under 2 MB each
and one `git add` away, from the archive.

## 21:56 The other repositories, byte for byte

The report's second form said of the six other repositories that whether
"tables change faster than computation" is more than size "was not counted
there", and the notebook listed it under what was not done. The six clones
were still in scratch, at the heads that each `run.edn` names, so it is
counted now. No guess was written before it: it is a count and not a test.

How: `src/x1/stock_bytes.clj` gives, for each clone at its head, the forms
and the bytes of each class, with builder 6's scope and builder 4's cutter
and sort (`runs/other-repos/<name>/stock-bytes.edn`; 18 s for the six).
`runs/other-repos/by_byte.py` holds builder 6's rows against them. Two
checks on the way: the forms of each class equal builder 6's stock in every
repository, and the ratios part for part come out as builder 6's (3.22,
1.19, 1.20, 0.69).

| repository | tables | bytes a table | bytes a function | table changes | two tables carry | by part | by byte | by byte, code alone |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Softland | 14 | 1,532 | 615 | 85 | 36 | 3.04 | 1.22 | 2.07 |
| next-jdbc | 12 | 423 | 589 | 0 | | 0 | 0 | 0 |
| sci | 10 | 426 | 753 | 14 | 4 | 1.19 | 2.10 | 2.00 |
| clj-kondo | 23 | 4,289 | 554 | 27 | 21 | 3.22 | 0.42 | 0.44 |
| penpot | 467 | 628 | 726 | 94 | 19 | 1.20 | 1.38 | 1.42 |

(ring has one table and malli eight: no rate, as before.)

What it says. With size taken out, no direction is shared: two of the four
others are above one, one is well below (clj-kondo's tables are eight times
the size of its functions), and in one no table changed. The session had
assumed, without writing it down, that the factor would shrink everywhere
as it did in Softland. It grew in two. So the first draft's "tables are
where the change is" has now lost its last general form: part for part it
is partly size, and byte for byte it has no direction.

The same for plain values, since the report called "values change as often
as computation" Softland's own: part for part Softland 1.02 and the others
0 to 0.5; byte for byte Softland 1.58, sci 1.86, penpot 1.80, clj-kondo
0.92, ring and malli 0. So that one is Softland's own only part for part.
A plain value is a small thing (54 to 395 bytes on average), and a change
to it touches all of it.

Which of the two is the measure: neither alone. Part for part says how
often a definition is touched; byte for byte says whether that is its
size. A reader who wants "how often will this table be edited" wants the
first, and one who wants "is a table a busier kind of text" wants the
second.

Changed for it: the report's short answer, its section on the other
repositories (a column and two paragraphs), its research passage (kind 2:
"by size it is now divided; by age it is not"), and the page (a second
figure of bars, the card, the research table).

## 21:58 The turn's times on a quiet machine (guess 22), before the run

Pass D's three turns were timed with the machine's load at 26 on four
cores, and the report says of them "a second set of times on a quiet
machine was not run". Every builder has now finished: the load is 0.05 and
no JVM is up. So it can be run, by a builder (builder 8,
[briefs/builder-8.md](briefs/builder-8.md)), with the same program.

Two things are added to what pass D timed, both from the examiner's finding
8. The proof in a turn was the smallest of the store's and cannot see a
change of the limit, so the proof that can see it (754 checks) is timed
too. And "the proof and its JVM" was one number, so the builder is asked,
inside ten minutes and no more, to time the same checks in a JVM that is
already up: this is a measure of where the time goes, not a tool.

The session's guess, written before the run:

- (a) a turn with the whole tree out and the smallest proof takes 6 to 10
  s (14.3 to 18.9 s under load);
- (b) the proof and its JVM are 55 to 75% of it, so guess 4's "over 80%"
  still fails and its "under 15 s" holds;
- (c) the whole tree out takes 2 to 4 s; one file 0.5 to 1 s; the act
  stays under 100 ms;
- (d) the proof that can see the change takes 15 to 40 s in a fresh JVM;
- (e) in a JVM that is already up, with every namespace of the store
  loaded again from the tree, the same 754 checks take under 8 s; with
  only the changed namespace loaded again, under 2 s, and the six checks
  that hold the limit's number fail as they should.

If (a) fails high, the cost of a turn was never the load.

## 22:00 Every number of the report and the page held against the run files

A check by program, not by eye: each number of three digits or more, and
each with a point or a percent sign, in REPORT.md and in the page's data,
looked for in the run files and in what the three counting scripts print.

- The page: four numbers stand in no file. All four are sums that the
  session made from the sort's summary (code as bytes less docstring
  bytes; values, computed values and tables added up). The figure now says
  so.
- The report: seven numbers stand in no run file. One is a change of unit
  (260 ms as 0.26 s). The other six are the trial's: the characters given
  to each agent and one of the megabytes read. They were printed by
  `measure.py` and `bench_log.py` and typed from the screen; the output
  was never kept. It is kept now, made again by the same scripts
  (`runs/trial/measure-f.json`, `measure-s.json`,
  `bench-log-summary.txt`), and it gives the report's numbers.

What the check does not show: that a number stands in the right sentence.
It shows only that none was mistyped into one that exists nowhere.

The two transcripts that `measure.py` counted from are not kept and will
end with the container. A transcript holds the harness's own text beside
the agent's, and the session does not put that into a repository. So the
counts of tool calls and characters cannot be made again from what is
kept. The store agent's own log can.

## 22:06 The change count held against age (guess 23), before the count

The examiner's first words on the count of where changes go: "divide by
size and age; your classes are syntax; fourteen tables." By size it is
divided. This divides it by age, from the rows that builder 4 kept and
git's own list of moved files. Nothing else is read, and the store is not
in it.

What "by age" means here, said before the count so that it cannot be
fitted after:

- A part's life begins at the commit that added it and ends at the commit
  that removed it. A file that git calls moved carries its parts' lives
  along. A definition that was renamed, or moved to another file, begins a
  new life: the rows give it as one part removed and one added.
- The measure: of the parts of a class that are alive when a commit
  arrives, how many that commit changes. Summed over the 95 commits after
  the first: changes for each 1,000 part-commits. The same with each
  part's bytes at that time: changes for each million byte-commits.
- Age is in days since the part was added, in three bands: the first week,
  the 8th to the 30th day, after the 30th day.

The guesses:

(a) Tables are older than functions: a table alive at the subject has
    lived at least a quarter longer, in the mean, than a function. So by
    part and commit lived, tables against computation comes out below the
    3.04 by part: between 2.0 and 2.9.
(b) By byte and commit lived: between 0.8 and 1.2. Nothing left.
(c) Age matters more than class. A function in its first week is changed
    at least twice as often, by part and commit, as one past its 30th day.
(d) What difference there is between tables and computation is in old
    parts: past the 30th day tables are changed at least 3 times as often
    as computation, by part and commit; in the first week at most 2 times.

If (d) holds, the sentence to carry to other repositories is not "tables
change more" but "a table goes on being changed after a function of its
age has settled", and that could turn out false there. If (c) fails, this
code base is too young for age to mean much: its oldest part is two months
old.

The other repositories cannot be divided this way from what is kept. Each
count there covers a window of 37 to 300 commits at the end of a history
of years, and the births of the parts lie before the window.

## 22:09 Where the slow proof's time goes (guess 24), before the run

Builder 8 handed back at 22:08 (its result is the next entry but one). One
number in it changes what "optimise for building" has to answer: the read
path's pure proof takes 272.7 s with nothing else running, and the other
three pure proofs together about 10 s. So the "about five minutes" of each
whole check in the trial was this one proof, for both agents, and it has
nothing to do with the store or with files.

A measurement, by the session, in the repository's own checkout (the
subject's source; no store, no runtime): the proof's 23 tests run one after
the other in one JVM, as its `-main` runs them, with the clock read around
each. Nothing is changed in the proof and nothing is kept.

The guess: at least 80% of the time is in at most three of the 23 tests.
If it is spread evenly, the proof is slow by its size and only running
fewer proofs for a change helps; if it is in two or three tests, those are
the first thing to look at, and that is Sid's proof to change, not this
experiment's.

## 22:11 The change count held against age: what ran (guess 23)

`runs/change-rate/by_age.py`, run at 22:07, a minute after the guess was
pushed (`3392881`). What it printed is kept beside it as `by-age.txt`. Its
four checks hold: no row without a living part; no age below zero; 2,799
changes, as in the result file; and the parts alive at the end are the
stock at the subject, class by class (1,226). Git calls 14 files moved,
and their parts' lives were carried along.

| | guessed | ran | |
|---|---|---|---|
| (a) a table against a function, mean age at the last commit | at least 1.25 | 31.0 against 19.8 days: 1.57 | held |
| (a) tables against computation, by part and commit lived | 2.0 to 2.9 | 2.21 (87.1 against 39.5 of each 1,000) | held |
| (b) the same, by byte and commit lived | 0.8 to 1.2 | 1.09 | held |
| (c) a function in its first week against one past its 30th day | at least 2 | 1.06 (41.8 against 39.5) | not held |
| (d) tables against computation past the 30th day | at least 3 | 2.44 (1.21 by byte) | not held |
| (d) the same in the first week | at most 2 | 1.77 (0.99 by byte) | held |

What it says. Tables are older, so the count over the parts at the subject
gave them too high a rate: 3.04 becomes 2.21. With size taken out as well,
1.09. Counting changes of code alone (the script prints these too) it is
3.75 by part and 1.86 by byte: more than half of the changes to functions
are to their prose and three quarters of the changes to tables are to
their code.

Age shows nothing, as the entry before the count said it would mean if (c)
failed. The dates say why: 37 of the 96 commits are from 6 to 16 October,
none from 17 October to 17 November, 59 from 18 November to 2 December. A
part is of this burst or of the last one: 3,860 of the 62,574 part-commits
of the four classes lie between the 8th and the 30th day. The band's 6.59
for tables rests on 7 changes and is no number. So the sentence that the
entry held ready, "a table goes on being changed after a function of its
age has settled", has no ground here: functions do not settle in this code
base.

One doubt of the session's own, checked: "2.07 for changes of code, byte
for byte" was held against bytes that include docstrings. Against bytes
without them it is 2.02 (docstrings are 25.4% of a table's bytes and 27.5%
of computation's). `by_byte.py` now prints that line too.

Not done: a renamed definition, or one moved to another file, begins a new
life in this count (the rows give it as one removed and one added). That
makes parts look younger than they are, in every class.

## 22:12 The turn's times on a quiet machine: what ran (guess 22)

Builder 8, 21:58 to 22:07, handed back at 22:08. The load was 0.01 before
its first command; its own runtime and JVMs then held it at 1.6 to 3.1 on
four cores. Its result is section 6b of `runs/pass-d/RESULT.md`, with a
line for each number in `runs/pass-d/quiet.edn`. Checked by the session
before the commit: its copy of the loop program differs from builder 2's in
the namespace's name, the scratch folder and the port, and in nothing else;
no JVM was left; its files hold no name of a model and no address but the
stand-in's.

| | guessed | ran | |
|---|---|---|---|
| (a) a turn, whole tree out and the smallest proof | 6 to 10 s | 4.9 to 5.4 s | not held: faster |
| (b) the proof and its JVM, of the turn | 55 to 75% | 44 to 49% | not held: less |
| (b) guess 4's "over 80%" still fails, "under 15 s" holds | | both so | held |
| (c) whole tree out | 2 to 4 s | 2.5 to 2.9 s | held |
| (c) one file out | 0.5 to 1 s | 0.6 to 0.9 s | held |
| (c) the act | under 100 ms | 22 to 24 ms | held |
| (d) the pure proof that sees the change, in a JVM of its own | 15 to 40 s | 5.7 to 7.6 s | not held: faster |
| (e) in a JVM that stays up, all loaded again, then the checks | under 8 s | 1.08 + 2.79 s | held |
| (e) only the changed namespace loaded again, then the checks | under 2 s | 0.04 + 2.65 s | not held: the checks alone take 2.7 s |
| (e) six checks fail as they should | | 775 pass, 6 fail | held |

(a) failed low and not high, so the entry's line "the cost of a turn was
never the load" does not apply: the first set's 14 to 19 s were mostly the
load, 2 to 5 times the quiet numbers, part by part.

What the session had wrong, and it is its own error and not the builder's:
pass D's result page says of the read path's pure proof "274 to 486 s
against tens of seconds on a quiet machine". Nobody had run it on a quiet
machine. Alone, with nothing beside it, it took 272.7 s. The other three
pure proofs took 1.6, 5.7 and 2.2 s. The report never carried the "tens
of seconds"; it did say that the whole check was "about five minutes" of
every task in the trial without saying what the five minutes were. They
were this one proof.

Builder 8's reload times are by subtraction: its timer was read after the
checks. It says so in its result. The script of part C lay in scratch and
is not kept.

## 22:15 Where the slow proof's time goes: what ran (guess 24)

The session's own run, 22:10 to 22:14, in the repository's checkout, one
JVM, load 0.07 before. Kept: `runs/pass-d/slow-proof-each-test.clj` and
what it printed, `runs/pass-d/slow-proof-times.txt`. The proof has 22
tests and not 23, as the entry before the run said: the session had
counted the lines that hold the word.

258 s by the clock (builder 8's run of the same proof, from a tree out of
the store and with its own load beside it, took 272.7 s). 297 checks
passed, none failed, as in every other run of the night.

| test | seconds | assertions |
|---|---:|---:|
| `the-reviews-probe-of-the-read-path-written-again` | 122.7 | 5 |
| `an-asker-whose-own-permission-does-not-stand-is-told-nothing` | 64.1 | 3 |
| `every-order-of-the-callbacks` | 59.5 | 67 |
| `a-row-above-hers-is-read-after-her-own` | 8.7 | 4 |
| the other 18 tests together | 1.1 | 218 |
| the JVM's start and the loading of the proof | 1.9 | |

The guess (at least 80% in at most three tests): held. Three tests take
246.3 of the 258.3 s, 95%. Read in the proof's source, not measured
further: each of the three calls `every-order`, which walks every order
of the moves of a small world and compares each end with what a read
asked once gives. So the time is the number of worlds, and the proof is
slow because it is exhaustive, not because something in it waits.

What the session does not know and did not try: how the time divides
inside those three tests, and whether the worlds can be walked faster. The
proof is Sid's and was not touched.

## 22:15 Which changes can reach the slow proof (guess 25), before the count

If one proof is nearly all of the whole check, the next question for
"optimise for building" is how often a change needs it. A proof can be
moved by a change only in a file that it loads. What it loads is its
`require`s and theirs, and those are kept as edges
(`runs/relations/edges.edn.gz`, builder 2's, read from the `ns` forms by
clj-kondo). A count, by the session, from that file and builder 4's rows;
nothing is run.

Said before the count:

- "Can reach" means: the commit adds, removes or changes a part, other
  than in its docstring or its comments alone, in a source file that the
  proof loads, directly or through another file.
- Not seen by this: code loaded by other means than `require`. The
  session looks for those by a search of the text and says what it finds.

The guesses:

(a) The read path's pure proof loads 40 to 60% of the kept source's 48
    files, all of them the store's, and none of the wire, the command
    line, the runtime or Auth.
(b) 50 to 70% of the 96 commits can reach it. So for three to five in ten
    commits the 258 s could be left out with no loss.
(c) Of the trial's three tasks, the second (a new command) changed no
    file that the proof loads; the first and third did. If so, the
    session's own whole check made both agents wait four and a half
    minutes on a proof that could not see the second task's change.

## 22:19 Which changes can reach the slow proof: what the count gave (guess 25)

`runs/relations/reach.py`, run at 22:16; what it printed is
`runs/relations/reach.txt`. Nothing was run but git and a search of text.

| | guessed | counted | |
|---|---|---|---|
| (a) source files that the read path's pure proof loads | 40 to 60% of 48 | 13 of 48 (27%), all the store's; 13 of the store's 29 | not held: fewer |
| (a) none of the wire, the command line, the runtime or Auth | | none | held |
| (b) commits that change code in a file it loads | 50 to 70% of 96 | 47 of 96 (49%); 32 of the 76 since the proof was added on 12 October (42%) | just under |
| (c) the trial's first task changed a file it loads | yes | 2 of 2 | held |
| (c) the second did not | no | 0 of 1 (the command line's `main.clj`) | held |
| (c) the third did | yes | 0 of 2 (`gate/stamp.clj`, `gate/walk.clj`) | not held |

The four pure proofs load 4, 16, 13 and 19 of the 48 source files, 21
between them, every one in the store's tree. The search found no other way
of loading code in the store's source or proofs. The slow proof reads no
file as text and looks into no namespace; the pure proof does both (5
lines), which is how a function added to `stamp.clj` failed one of its
checks with no use pointing at it.

What it says of the session's own design. The trial's whole check ran the
store's four pure proofs for every task. In two of the three tasks the
slow proof loads none of the files that were changed, so both agents
waited four and a half minutes, each time, on a proof that could not have
been moved. That is the session's check and not a property of the store or
of files.

What it does not say. It holds old commits against what the proof loads
today; what it loaded then is not kept. And choosing proofs by `require`
needs no store: the `ns` forms are in the files.

## 22:19 The examiner's second read arrived

At 22:16, thirteen findings, saved word for word as
`runs/examiner/FINDINGS-2.md`. It read the report as committed at
`7d68b2d`, so not the quiet machine's times, the count by age, the slow
proof or the count above. The same session of the examiner was asked
again; no third session of the higher kind was started. What was done
about each finding is the entry "The examiner's second read, and what was
done about each", further down.

## 22:19 Tables against functions of their own size, before the count

The examiner's finding 4: dividing by bytes does not take size out. It
would only if changes rose in step with bytes, and they do not: its own
count gives functions fifty times as large six times the changes. So the
session's "mostly size" (taken from the examiner's first read) and "with
size taken out, no direction is shared" do not follow. Its count against
functions of the same size class: 2.0 to 2.2 times, 2.6 to 3.0 for changes
of code, reaching 77 of the 85 changes by a join on names.

The session's count, to stand in place of the division by bytes. This is
no blind guess: the examiner's numbers are known.

- Softland, with lives (the count by age's program): each part-commit is
  put in the band of the part's bytes at that time. Computation's rate in
  each band is applied to the tables' part-commits in that band; that
  gives the changes that tables would have had if they were changed as
  functions of their size and time alive are. The ratio is the changes
  they had over that number. Bands, fixed here: under 200 bytes, 200 to
  500, 500 to 1,000, 1,000 to 2,000, 2,000 to 4,000, over 4,000. A second
  cut by powers of two, to see whether the cut makes the answer.
- The other repositories, without lives (not kept): the same by parts at
  the head, with each part's bytes now written out by `x1.stock-bytes`.
  Softland the same way beside them.

Expected, from the examiner's count and the count by age (tables are older
by a factor that took 3.04 to 2.21): with lives 1.4 to 1.7, and 1.9 to 2.3
for changes of code; without lives about the examiner's 2.0 to 2.2. For
the others the session has no expectation, and says so: clj-kondo's two
giant tables have no functions of their size to be held against.

## 22:28 Tables against functions of their own size: what the count gave

`runs/change-rate/by_size.py`, run at 22:20; what it printed is
`by-size.txt`. With lives it found a living part for every row and counts
the same 2,799 changes.

| | expected | counted |
|---|---|---|
| Softland, with lives: tables against functions of their size | 1.4 to 1.7 | 1.47 by six bands, 1.47 by powers of two |
| the same, changes of code alone | 1.9 to 2.3 | 2.04 and 2.09 |
| Softland at the subject, without lives | about the examiner's 2.0 to 2.2 | 1.81; code alone 2.31 |
| plain values, with lives | none written | 1.16 and 1.18 |

The other repositories, on the parts at their heads: sci 1.43 (1.19 by
part), penpot 1.75 (1.20), clj-kondo 0.63 (3.22), next-jdbc 0 (12 tables,
no change), malli one change to 8 tables, ring one table. For the tables
the second cut moves no number by more than 0.1. For plain values it moves
penpot's from 1.59 to 1.90, so the values' numbers are softer.

What it changes. The second draft's "most of that factor is size" and
"with size taken out, no direction is shared" are both gone. In their
place: against functions of their size a table is changed about one and a
half times as often in three of the five repositories that have ten tables
or more, less often in one, never in one. clj-kondo turns round between
the two counts because six of its tables are over 4,000 bytes and take 24
of its 27 changes: by part they make tables look busy, and against the 26
functions of that size they are the quieter ones. The top band has no
upper end, so tables of 12,000 and 33,000 bytes are held there against
functions of 4,000 and up; that is a weakness of the count and it is the
examiner's point about those two tables.

The functions' own climb with size, with lives: 1.5 changes for each 100
part-commits under 200 bytes, 3.1, 4.5, 6.0, 9.2, and 12.5 over 4,000.
Eight times the changes for over twenty times the bytes.

## 22:28 The examiner's second read, and what was done about each

Its thirteen findings are `runs/examiner/FINDINGS-2.md`. Each was held
against the lines that it cites before anything was changed; every
citation that the session opened stood. "Checked" names what the session
opened itself.

| | the finding, short | checked against | what was done |
|---:|---|---|---|
| 1 | the names of keys are theirs, by the decision of 28 November | `src-store/README.md` 1397 to 1414 | moved from "Yours" to "Theirs" as its fifth; "Decided already" names the decision; the short answer's last lines changed |
| 2 | "finished" says more than the check shows; a break outside the kept trees; the check's list as a map | `line_statements.clj` 1 to 8; the judge's `statements.clj` 583; both accounts; `check-t1.sh`, `check-t3.sh` | "passed the trial's check" throughout; the break is told in the trial passage and the short answer; the list is a new line under "What was not equal"; a new line under "What tonight cannot show" |
| 3 | the two clocks end at different things; the ratios compare unlike spans; three verdicts on speed | `check-log.tsv`, `measure-f.json`, `measure-s.json` | "33 minutes each" and the three ratios are gone; 2,619 s and 1,969 s are given with what each ends at; guess 13's second part has no answer; the shares of time in the check are given as counted |
| 4 | dividing by bytes takes no size out | the session's own count, above | the count by size class stands in place of the division in the short answer, the passage, the table of other repositories and the research section; "byte for byte" is named a division where it is still told |
| 5 | two of the count of rows' three headline numbers follow from the rule and the sort; "fields, 5" is a floor | `src/x1/b7/row_changes.clj` 72 to 93 and 156 to 172; the two commits it names were not opened | the short answer leads with the tables' 54 of 64; the passage says what was open; the two "so" sentences are gone; guess 21 is marked |
| 6 | the comparison does predict a direction; one merge gives no rate; files are not pairs | `runs/related-work/VIEW.md` 168 to 174 and 242 to 246 | research kind 3 rewritten |
| 7 | the four drafted sentences | `runs/two-writers/RESULT.md`, case 5 | the fourth is withdrawn; the first names a clock, an end and what "past the build" means; the second says that it turns on his list; the third is called a target and held against the slow proof |
| 8 | "7 is C4" and "your layer" | `src/proposal/OPEN-FOR-SID.md` 314 to 326 | lack 7 has a plain term and is said not to be on the open page; "as of" is named as a third job |
| 9 | "a setting of the lane" | the report's own lines on a lane's three settings | "one choice for all the lanes that are read as one"; the word is given back to the store |
| 10 | two writers under two heads; "as you said" too wide; his own line on A5 | `src-store/README.md` 1700 to 1707 | taken out of "Decided already" and named there as not decided; "as you said" narrowed; his line on A5 quoted under "Yours" 1 |
| 11 | "most of a turn is the build" | builder 8's numbers | "half of a quiet turn"; point 1 of the answer on building leads with the whole check |
| 12 | the page's "exact", and "half" with no word of the one merge | `page/content.py` | changed on the page; the report gives 55% with 32% beside it |
| 13 | eight small things | `bench-log-summary.txt`, `s-t1.diff`, `runs/pass-c/RESULT.md` 63 to 68 | each changed where it stands: the 14 facts, the lost newline, the 252 KB written, the file agent's counts for two tasks, `opened.py`'s output not kept, 10.6% beside 11.4%, "the 70 accepted" |

Three of the thirteen began in the examiner's own first findings (its 3,
13 and 14), and it says so. The session had taken all three into the
second draft without holding them against anything: "mostly size", "it
predicts no direction and no size", and the reading that made key names
his. That is the session's error. An examiner's finding is a claim like
any other.

Not done about the second read: the judge was not run against the store
agent's third tree, so the break is read and not run; the count of rows
was not made again with a rule that sees a field's form; and the other
repositories were not held against size with lives, since their rows cover
a window.

## 22:40 The re-run page, two rounded numbers, and the page's third form

Three things after the entry above.

**The re-run page.** `RERUN.md` still said that a kept run "does not
write them bare: they take a prefix", and headed its last section "What
is yours to decide before any lane is 'the code'". Both go against
finding 1 of the second read. Changed: the names of the keys are the
choice of whoever writes the lane (28 November, entry 1); the last
section says that its choices are theirs, with a default that Softland
owes them, and that one way of the last (a module beside the store) is
Sid's.

**Two numbers rounded wrongly in the report.** Recomputed by hand from
the band table that `by_size.py` printed. penpot's tables against
functions of their size: 94 changes over 53.58 expected is 1.754, which
is 1.8 to one place and not the 1.7 that the report gave; the second cut
gives 1.67. The report now says "1.7 to 1.8" in the three places. And
clj-kondo's plain values: 15 over 15.76 is 0.952, and 0.89 by the second
cut; the report said "0.9" and now says "0.9 to 1.0". No other number of
that count sits on a rounding edge.

**The page.** `page/content.py` brought to the report's third form by
one pass (the examiner's finding 12 named two of its lines; the rest
follows the report):

- the opening says third form, and what the examiner has not seen;
- nine cards for eight: the tables' card says 1.5 against functions of
  their size and how the 1.2 was wrong; the rows' card leads with the 54
  of 64; the trial's card says "past the trial's check" and names the
  break; a new card for the slow proof and its reach; the prose card
  carries the one merge;
- in place of the bars "for each 1,000 bytes": the tables' factor by
  what it is held against (3.0, 2.2, 1.8, 1.5), and the functions'
  changes by band of size, which is why a division by bytes takes
  nothing out;
- three new figures in the loop's section: the four pure proofs each
  alone, the slow proof test by test, and which changes can reach it;
- the trial: "passed the trial's whole check", the two clocks, the break
  outside the kept trees, the proofs that no check ran, the check's list
  used as a map, two faults of the bench;
- other repositories: against functions of the tables' size in place of
  "byte for byte";
- twenty-five guesses; three drafted sentences and the fourth withdrawn;
  six lines under Sid's and five under theirs, with the names of the keys
  moved; "Decided already" with the decision on keys, and two writers
  named as not decided.

The template got one rule: a figure may span both columns
(`"wide": True`), used for the table of the three cases, which was cut
off at the right in half a row. Checked: nothing overflows at 360, 390
and 1,280 px; screenshots read at 1,280 light and 390 dark; every number
new on the page stands in the report, the notebook or a kept output (a
check of tokens, not of sense).

Nobody but the session has read the page's third form.

## 22:43 The judge against the trial's third trees (guess 26), before the run

The report says that in the third task the store's agent "broke something
that the check cannot see", and that this is read and not run: it renamed
the keyword `:next-stamp` in `test-store/softland/store/line_statements.clj`
to `:following-stamp`, and the judge under
`src/proposal/runtime-2026-11-21/store-piece-3/statements/` reads
`(:next-stamp resp)`. The machine is quiet and the judge's own run is one
command, so it is run now, on three trees made from the subject commit:
untouched, with the file agent's third diff, and with the store agent's
third diff. The run is the one the proofs' README gives: the judge's probe
of the bounds, then 80 histories under each of the seeds 1, 2 and 3.

The guess:

- untouched: the probe passes and none of the 240 histories breaks (the
  store's own README says so; fixed, nearly);
- the file agent's tree: the same, none of 240 (open: a rename could
  break something else);
- the store agent's tree: it breaks. At least 200 of the 240 histories
  break a statement of the read by stamp (the judge's R8 or R9), since
  every answer lacks the key that the judge reads. No guess on the probe.

If the store agent's tree passes, the report's sentence on the break is
wrong and goes.

## 22:45 The proofs that the trial's whole check does not run (guess 27), before the run

Both agents changed `door_proof.clj` and `module_proof.clj` in the first
task and `command_pure_proof.clj` in the second, and both say in their
accounts that no check ran them. The report carries that as "None of them
was run on either agent's trees". They are run now, after the judge, on
trees made from the subject commit: untouched, each agent's first, each
agent's second. One command each, from the tree's root, as the proofs'
own pages give it.

The guess:

- the command line's pure proof (untouched, and each agent's second
  tree): no check fails in any of the three;
- the door's proof (untouched, and each agent's first tree): no check
  fails; 292 checks on the untouched tree, as builder 2 had;
- the module's proof (the same three trees): no check fails. It was not
  run tonight, so its time is unknown: two to six minutes each;
- over the six runs on an agent's tree, the session puts about one in
  three on at least one failure: the agents changed these proofs without
  being able to run them, and a number that only such a proof holds is
  easy to miss.

## 22:54 The judge's run (guess 26): it fails before any change, and the session read that wrongly twice

What ran ([runs/trial/judge-run.txt](runs/trial/judge-run.txt)), on the
tree made from the subject commit with nothing changed: "FAILED the
judge's probe of the bounds", then "240 histories (seeds [1 2 3], 80
each), 240 broke a statement, in 204 s". Exit 1, 220 s of wall time. Each
history broke at its first steps: 218 at `:L5/door-answer-agreement`,
where the judge's model expects an answer of the door and the store gave
none, and 22 at `:R10/bad-query-refused-cleanly`. The same run on the
tree with the file agent's third change began with the same failed probe
and was stopped there. It was not run on the store agent's tree.

The guess's first line is wrong: the untouched tree does not pass.

The first wrong reading. The output has thousands of lines marked ERROR
from Rama's client (a module not found, a resolve that timed out), and
the session took the cluster to be at fault in this container and wrote
that to Sid in a status line. The proofs' own page says of those lines:
"they are no failed check". They are printed as each module is destroyed.

What it is. The target's own docstring at the subject commit says it, and
the session had not read it before it guessed: "The judge's model is
older than the act of six parts, and than changes of the store before it:
it refuses an act with no `:session` (`piece3-statements.model`), which
the store refuses `:unknown-part` since 2 December 2026; its whos are
bare keywords, which are no parties; its act-ids have three slots. This
namespace mends neither side. A run of 2 December 2026, one history of
seed 1, failed the probe and broke at the history's first step,
`:L5/door-answer-agreement`." Tonight's run gave the same failed probe
and the same statement at the first step, for every history. So the
judge's run has failed since 2 December by the repository's own word, and
the container is not the reason. The guess had cited the proofs' page
("the store's own README says so"): that page gives the command and what
a pass shows, and not what the last run gave. The second wrong reading
was that one.

What follows for the trial. The judge's run cannot tell the three trees
apart, since it breaks at each history's first step in all of them, and a
read by stamp is never reached. So the line "If the store agent's tree
passes, the report's sentence on the break is wrong and goes" could not
be tested. What the report may still say is less than it said: the
store's agent changed the keyword that the target hands to the judge, in
a file whose docstring says the form is the judge's, and the judge reads
the old keyword. No run passed before the change and fails after it. The
run that would show the fault fails before the change and after it, so
the fault is one more thing to mend when the judge's model is brought up
to the store, and it is still read and not run. The report and the page
are changed to say so.

## 22:56 The audit of the numbers, the papers, and two briefs kept late

**The audit.** At 22:42 a builder was set to hold every number of the
report's audited passages and of the page against the kept outputs, to
read only and to hand back what did not agree
([briefs/auditor.md](briefs/auditor.md)). It said it had gone through
about 330 numbers in the report and about 420 on the page, and it handed
back seven things. The session checked each against its source before it
changed anything, since an auditor's finding is a claim like any other.
All seven stood:

| | what the report or the page said | what the source gives | changed to |
|---|---|---|---|
| 1 | without the three largest commits, prose alone is "still a third" | 31.8% is the share for computation alone; of all changed parts it is 37.6 to 39.6% | "still 38 to 40%" |
| 2 | `store-keys`, 16 changes, "in seventh place" | sixth, with two others at 16 | "in sixth place with two others" |
| 3 | the live read: each of the two watches "got the change 230 to 260 ms after the write" | there were two writes; the watch on one place got them 250 and 260 ms after, the watch on the whole lane 230 and 260 ms after | both pairs, each named |
| 4 | builder 8's "own work held the load at 2 to 3" | the load it read was 1.6 to 3.1 | "its own work raised the load to 1.6 to 3.1" |
| 5 | the trial ran "at a load of 10 to 26" | that is pass D's reading of the same evening; nobody read the load for the trial | said as that: not read for the trial, and what pass D read |
| 6 | "22 executables" and 13 links, with no source named | `git ls-tree -r 26937a0e`: 22 entries of mode 100755 and 13 of mode 120000 | the number stands; the source is named |
| 7 | the short answer says fifteen lacks and lists ten | fifteen are counted in the list further down | "Ten of them:" before the ten, and how the fifteen divide |

The fourth and the fifth were the session's own carelessness with one
number, the machine's load, in two places. None of the seven moves a
finding. The audit checks numbers against their sources; it does not ask
whether a number means what the sentence around it says, and nobody but
the session has asked that of the report's third form.

**The papers.** The report says that nobody read a paper in full. At
22:46 a reader was set on seven of the papers that the outside view names
by an arXiv number ([briefs/paper-reader.md](briefs/paper-reader.md)). It
could open none: this container's network refuses arxiv.org (the proxy
answers 403 to the connection; the session saw the same with one request
of its own). The allowed hosts are part of the environment that Sid set
up, and the session did not ask to widen them while he sleeps: the ask
would wait on his approval and nothing would be gained before morning.
So the sentence stands as it was, and the report says that the try was
made.

**Two briefs.** The auditor's and the reader's briefs were written into
their calls and not into a file. Both are in [briefs/](briefs/) now, as
they were sent.

## 22:58 The slow proof against its own page (guess 28), before the run

The judge taught the session to read the repository's own word before it
states a number. Done now for the night's main number on the check, and
it does not agree. The proofs' page says of the read path's pure proof:
"It takes a few seconds." Tonight it took 258 s test by test and 273 s
alone, on a quiet machine, in this container.

What is known before any run. The sentence was written on 12 October
(commit 9541425), the day the proof was added, and its line was touched
once more on 22 November (2eff35e). Of the three tests that take 246 of
the 258 s today, `every-order-of-the-callbacks` (59.5 s) is in the
proof's first commit of 12 October, and the other two (122.7 and 64.1 s)
were added on 22 November (27d883a). 24 commits have changed the proof's
file.

Two readings, and they part the night's finding. Either the proof grew
from seconds to minutes in eight weeks and its page was not changed, or
this container is slower than the machine the page was written on by far
more than the session took it to be, and "four and a half minutes" is
the container's number and not the check's.

The run: the proof as it stood, with the source as it stood, at seven
earlier commits that changed its file (12 October 9541425, 16 October
3a41c91, 21 November 34fdab0, 22 November 27d883a, 25 November 9d08cf5,
28 November ea6cbb0, 2 December e6f756a), each from a tree made with
`git archive`, each alone on the quiet machine, timed test by test with
the kept script
([slow-proof-each-test.clj](runs/pass-d/slow-proof-each-test.clj)). The
subject is known: 258 s.

The guess:

- at 9541425 the whole proof takes under 20 s here, and
  `every-order-of-the-callbacks` under 10 s (open; the session puts 7
  in 10 on it). If it takes minutes there, the second reading holds, and
  every time of the check in the report is this container's;
- at 34fdab0, the day before the two tests were added, still under 30 s;
- at 27d883a, with the two tests added, at least 60 s: the page's
  sentence was wrong by ten times on the day its line was last touched
  (6 in 10);
- from 27d883a to the subject the time at least doubles, and the largest
  step after 22 November is at 2 December (the act of six parts and the
  sixth word of a query): 5 in 10.

## 23:00 The proofs that the trial's check does not run (guess 27): all nine pass

Ran ([runs/trial/unrun-proofs.txt](runs/trial/unrun-proofs.txt)), one
after another on the quiet machine, each tree made from the subject
commit:

| proof | nothing changed | the file agent's tree | the store agent's tree |
|---|---|---|---|
| the command line's pure proof (second task) | 51 pass, 0 fail, 4 s | 51, 0, 4 s | 51, 0, 3 s |
| the door's proof, on the cluster (first task) | 292, 0, 51 s | 292, 0, 48 s | 292, 0, 50 s |
| the module's proof, on the cluster (first task) | 511, 0, 86 s | 511, 0, 93 s | 511, 0, 87 s |

Against the guess: no check fails in any of the nine (held, three
lines); the door's proof has 292 checks on the untouched tree (held);
the module's proof takes 86 to 93 s and not two to six minutes (not
held: faster); and the one in three that the session put on a failure in
an agent's tree did not come.

What a pass means here. Both agents changed these proofs themselves, to
the new limit, so a pass says that the changed proof and the changed
source agree, on Rama's in-process cluster and through both gates: "an
act of 300 facts is accepted, and each fact is a row; one of 301 is
refused" is among the checks that passed in both trees, where the
untouched tree's reads 256 and 257. It does not say that the agents
changed every check that should have changed: a check that still held
the old number in a way that passes either way would not show. The
second task's proof names the new command in one check, which passed in
both trees.

So the report's line "None of them was run on either agent's trees" is
out for these three. It stays for the judge, which cannot be run to any
use (22:54).

## 23:06 Where the slow proof's time goes (guess 29), before the run

The report says of the three slow tests "the time is the number of
worlds", from reading the proof, and "Where the time goes inside those
three was not measured". The history run (guess 28) is not finished, and
what it has given already speaks against the first sentence. The proof
prints how many worlds each play of every order met. Up to 25 November
`every-order-of-the-callbacks` took about 0.1 ms for each world that it
counts (86,601 worlds in 9.0 s). At the subject the same test, with the
same 67 checks, takes 59.5 s. The other tests that play every order took
0.6 to 0.9 ms for each world on 22 and 25 November. So either the worlds
multiplied after 25 November or each world became dearer. The proof's
own counts at the subject will say which when the queue ends.

A sampler says where the time is. One more run of the subject's proof,
untouched, with the JVM's flight recorder on (its "profile" settings: a
sample of each running Java thread about every 10 to 20 ms), after the
queue, on the quiet machine. The counting program is written
([slow_proof_profile.py](runs/pass-d/slow_proof_profile.py)) and has not
seen a sample.

The guess, over the samples of the thread that runs the tests:

- in at least half, the innermost frame that is Softland's is a function
  of the store's source (the read path's namespaces, the permissions),
  and in under half a function of the proof's own (its player and its
  tables). 6 in 10;
- of the samples in the store's source, at least half are in the code
  that works out rights (the read path's `lanes` namespace and
  `softland.store.permissions`). 5 in 10;
- the frame at the very top is Clojure's or Java's own in at least 80%
  (maps, sequences, comparison), which says little by itself; within
  that, hashing and equality of maps, which is what the player's set of
  worlds seen costs, are under 20% of all samples. 5 in 10.

What each would mean. If the store's source holds the time, the read
path's pure code is what is dear for each world, and that is the code
that answers reads in the product: a finding about the store. If the
proof's own player holds it, the cost is the proof's bookkeeping and
says nothing about a read.

## 23:08 Guess 28, continued: where between 25 and 28 November

The queue has not ended. So far the whole command took 9, 12, 12, 31 and
84 s at the commits of 12 and 16 October and 21, 22 and 25 November, and
at 28 November (ea6cbb0) three of its tests have taken 250 s with one
still to run. So the step is in those three days, which is the
permission series, and not at 2 December where the session put it.
Three commits between the two changed the proof's file: ca33cd0 (27
November, 20:16), e7f1f6c (28 November, 03:54) and d1e9087 (28 November,
11:07). The proof is run at each, after the profile, the same way.

The guess: at ca33cd0 still under 120 s; the step is at e7f1f6c, where
the proofs were written again for the new permissions, at least 200 s
there (5 in 10); d1e9087 within 15% of ea6cbb0.

## 23:10 The reach count held against a run, and a slip in guess 29

`reach.txt` counts what the slow proof loads from the kept `require`
edges. The JVM was asked itself at 23:09
([loaded-by-the-slow-proof.txt](runs/relations/loaded-by-the-slow-proof.txt)):
after the proof is required, 15 of Softland's namespaces are loaded. They
are the proof, the 13 source files that the count names, and
`softland.store.permissions`, the one helper of the proofs under
`test-store` that the count has as "other". The count stands.

Guess 29 took that namespace for the store's source ("the read path's
namespaces, the permissions"). It is the proofs' helper. The counting
program was changed at 23:09, before any sample existed, to count it
with the proof and to print one table of whose the innermost frame is:
the store's source, the proof and its helper, or neither. The guess's
second line names it again and is judged with that said.

## 23:12 Read while the queue runs: the player got two more kinds of move

Read, not run, and after the continued guess was pushed. The proof's
player gives each world its possible moves in `moves-of`. On 25
November (9d08cf5) a world's moves are the next write and, for each
push, four steps (served, arrived, a value taken, a callback handled).
On 28 November (ea6cbb0) the docstring adds: "and for each in-flight
`lane-rights` query, to be served on the tables or to have its answer
arrive", with the moves `:serve-rights` and `:arrive-rights`. A read's
rights in a lane had become a query of their own, which can be in
flight while everything else goes on, and the proof plays every order of
that too. The two moves are in the proof's file at e7f1f6c (28 November,
03:54), d1e9087, ea6cbb0 and e6f756a, and not at 9d08cf5 or ca33cd0;
`lane-rights` is in five files of the read path's source at e7f1f6c
and after, and in none at 9d08cf5 or ca33cd0. So the session now expects the step at e7f1f6c
for a reason, and its guess of 23:08 for that commit is no longer blind.

## 23:12 Read: the page's sentence was set by a review, from runs of 4 seconds

Searched every page of the repository at the subject for a word on how
long this proof takes: 34 pages name the proof, and none says minutes.
One says where "a few seconds" came from. The review of the whole read
build (`src/proposal/backend-on-rama-2026-10-02/reads/FULL_SPEC_REVIEW.md`,
row 16) found the proofs' page saying "It takes about a minute" of the
pure proof, held it against the store tree's own rule ("Prefer a
constraint and its reason to ... a guess of what a run gives"), and
wrote: "in every run of this session they took 4 seconds". It changed
the sentence to "a few seconds". That is the commit of 12 October that
the history run begins with.

Two things follow. The sentence has been wrong before and was mended
from a run; it is now wrong the other way and by far more. And there is
one point to hold this container against the machine of that review:
the same proof at that commit took 4 s there and 9 s here for the whole
command (6.6 s in the tests). So this container is about twice as slow
for this proof, by one comparison, and "four and a half minutes" is this
container's number: on that machine the subject's proof would take about
two minutes, if the ratio carries. The ratios between commits do not
depend on the machine.

## 23:16 The slow proof at seven earlier commits: what ran (guess 28)

Each from a tree of its commit (`git archive <commit> src-store
test-store deps.edn`), one after another with nothing else running, the
kept script timing each test. The whole command, in the order of the
commits' line of history:

| commit | date | tests | checks | seconds |
|---|---|---:|---:|---:|
| 9541425 | 12 October | 12 | 152 | 9 |
| 3a41c91 | 16 October | 12 | 213 | 12 |
| 34fdab0 | 21 November | 12 | 223 | 12 |
| 27d883a | 22 November | 16 | 241 | 31 |
| 9d08cf5 | 25 November | 21 | 277 | 84 |
| ea6cbb0 | 28 November | 21 | 289 | 315 |
| e6f756a | 2 December | 22 | 299 | 314 |
| the subject, known from 22:15 | 3 December | 22 | 297 | 258 |

No check failed in any. The 1-minute load before each run was 1.0 to
2.2: the tail of the run before it, since nothing else ran.

Against the guess:

- at 9541425 under 20 s, and `every-order-of-the-callbacks` under 10 s:
  held (9 s; 6.6 s). So the page's "a few seconds" was true when it was
  written, in this container too, and the container is not the reason.
  The first reading holds: the proof grew and its page did not change;
- at 34fdab0 under 30 s: held (12 s);
- at 27d883a at least 60 s: not held (31 s). The two tests added that
  day took 6.4 and 11.2 s then;
- from 27d883a to the subject at least double: held (31 to 258 s). The
  largest step at 2 December: not held. It is between 25 and 28
  November, 84 to 315 s, and from 28 November to 2 December nothing
  moved (315 and 314 s). The subject is faster than both.

What the proof says of itself. Its `SHOWN` lines count the worlds that
each play of every order met, and the session had not looked at them.
Summed for each test from the kept lines
([slow-proof-history.txt](runs/pass-d/slow-proof-history.txt), made by
`slow_proof_history.py` beside it):

| test | checks | 25 November: worlds, seconds | 28 November: worlds, seconds | ms for each world, before and after |
|---|---:|---|---|---|
| `every-order-of-the-callbacks` | 67 | 86,601, 9.0 | 448,200, 60.2 | 0.10, 0.13 |
| `an-asker-whose-own-permission-does-not-stand-is-told-nothing` | 3 | 17,905, 12.4 | 225,135, 97.2 | 0.69, 0.43 |
| `the-reviews-probe-of-the-read-path-written-again` | 5 | 39,172, 24.7 | 188,719, 131.0 | 0.63, 0.69 |

So the worlds multiplied 5.2, 12.6 and 4.8 times with the same numbers
of checks, and a world costs about what it did. The report's sentence
"the time is the number of worlds" holds, and it is now measured and
not only read. Why they multiplied is in the entry of 23:12: the player
got two more kinds of move when a read's rights became a query of their
own. The second and third tests play some worlds a second time with a
rule taken out, so their ms for each counted world is a ceiling.

Nothing told anyone. No check holds a time (the proof reads no clock)
or a number of worlds (it prints them and holds the number of lists).

## 23:27 Where the slow proof's time goes (guess 29): what the sampler gave

Ran once, after the queue, the untouched proof at the subject with the
flight recorder on: exit 0, 22 tests, 297 checks, none failed, 265 s for
the whole command (252 to 273 s without the recorder). 16,883 samples of
the thread that runs the tests, one for each 15.7 ms. The tables are in
[slow-proof-profile.txt](runs/pass-d/slow-proof-profile.txt).

The counting program was wrong when it first met a sample, and its first
output is not kept. It read `jfr print --json`, which gives five frames
of each stack unless told otherwise, so it found no frame of Softland's
in 68% of the stacks. Nothing was written from that. The plain print
with whole stacks is read now (the deepest has 241 frames), and the
program got four more counts after the first true tables were seen: where
the proof calls into the store, what the player was calling, what the
frame at the top is doing by its name, and the rights code anywhere in
the stack. They were added to read the result and are no part of the
guess.

Against the guess, each line as it was written:

- the innermost frame of Softland's is the store's source in at least
  half: held, 69.7% (the proof and its helper 30.1%, no frame of
  Softland's 0.1%). The measure flatters the line, and the slip of 23:10
  is not the reason (the helper has 4 samples). The proof keeps its
  tables in sorted maps whose order is the store's `rows/before?`. When
  the player looks a world up in its set of worlds seen, two worlds are
  compared table by table through that function, and the innermost
  frame of Softland's is then the store's while the work is the
  player's. That is 9.4% of all samples (1,592; read from the stacks:
  `contains?`, the set, `equiv`, `PersistentTreeMap`, the comparator).
  Cut by where the proof calls into the store instead, `before?` called
  straight from the proof is 11.1%, and the rest of the store's source
  58.7%. Held either way;
- of those, at least half in the code that works out rights (`lanes`
  and the permissions): not held. By the innermost frame `lanes` has
  5.2% of the store's samples (608 of 11,774). Counted as widely as it
  can be (a function of `lanes` anywhere in the stack, or the three of
  `sources` that hold a read's rights against what it knows, or a
  function of the store's with "rights" in its name): 4,580 stacks,
  27.1% of all and 38.9% of the store's;
- the frame at the top is Clojure's or Java's in at least 80%: held,
  81.8%. Hashing and equality under 20% of all: not held. By the name
  of the frame at the top, hashing is 11.6% and comparing for equality
  14.7%, together 26.4%, and finding a key in a small map
  (`PersistentArrayMap.indexOf`) another 9.7%. The player's set of
  worlds seen, which is what the line was about, is 20.9% counted
  directly (the player was in `contains?`; in `conj` 0.3%).

What the tables say beyond the guess. Ran:

| where the proof calls into the store's source | share of the samples |
|---|---:|
| `sources/reading` | 40.5% |
| nowhere: the proof's own code | 30.1% |
| `rows/before?`, straight from the proof | 11.1% |
| `sources/moves` | 5.1% |
| every other function of the store's | 13.0% |
| no frame of Softland's in the stack | 0.1% |

| what the player `every-order` was calling | share |
|---|---:|
| `move`: making the next world | 73.4% |
| `contains?`: is this world in the set of worlds seen | 20.9% |
| everything else | 5.6% |

The three slow tests are alike in this: by the innermost frame the
store's source has 74.7%, 65.7% and 63.9% of their samples.

Read: `sources/reading` says of itself "What a read wants now". The
proof's `settle` calls it, and says of itself that it is "The first line
of a step, as `softland.store.read-path/settle!` makes it: recomputes
`reading`". So the largest single thing in the proof's time is the
store's own function, run from nothing for each step of each world,
as the store's read path runs it for each step of a live read.

What the session makes of it. The guess's "What each would mean" had two
cases and the run is neither: about three fifths of the time is the read
path's own code and two fifths the player's bookkeeping, a fifth of all
being the set of worlds. So a world is dear for both reasons, and the
number of worlds is still the larger lever: 73% of the time is in making
worlds, and they multiplied five to thirteen times in three days. That
`reading` holds 40% is a number about the store only as far as the
proof's small worlds are like a live read's, which nothing here
measured: a world of the proof has a handful of rows.

## 23:34 Guess 28, continued once more: which of two commits, before the run

Read from git while the queue ran. Two of the three in-between runs are
in: 87 s at ca33cd0 and 317 s at e7f1f6c, so the step lies between
those two. In that range the rights query came into the source at
7f75eee (28 November, 01:26, "Permissions Loop 3: wire Ring 2 Rama
gates, lane-rights, and live read-set gating": `lane-rights` is in
five files of the read path there). The proof was brought to it two and
a half hours later at e7f1f6c, which changes nothing under src-store. At 7f75eee the proof's text is still ca33cd0's, byte for byte: no
`:serve-rights`, no `:arrive-rights`.

So one more run tells the two apart: the proof as it stood at 7f75eee,
the old proof against the new source, made and run the same way, after
the third in-between run ends.

The guess: some check fails there (6 in 10). The source had moved and
the proof had not, and a read's standing in a lane would wait on an
answer that the old player never serves. If none fails, the whole
command takes 87 s within a fifth, since the worlds are the old
player's. It is no blind guess about the time: both neighbours are
known.

## 23:35 Guess 28, continued: the step is one night, and between its two sides the proof does not load

Ran after the profile, the same way, the proof at the three commits
between 25 and 28 November that changed its file. While they ran, the
session's counting program for the profile ran beside them several
times, a few seconds each on one core of four. The 1-minute load before
each was 1.2 to 1.3.

| commit | as it dates itself | tests | checks | the whole command, s | exit |
|---|---|---:|---:|---:|---:|
| ca33cd0 | 27 November, 20:16 | 21 | 277 | 87 | 0 |
| e7f1f6c | 28 November, 03:54 | 21 | 283 | 317 | 0 |
| d1e9087 | 28 November, 11:07 | 21 | 283 | 323 | 0 |

No check failed. Against the continued guess, which was written when
the first five times were known and was not blind:

- at ca33cd0 under 120 s: held (87 s, against 84 s on 25 November);
- the step at e7f1f6c, at least 200 s there: held (317 s);
- d1e9087 within 15% of ea6cbb0 (315 s): held (323 s).

The worlds say the same, exactly. At ca33cd0 the three tests count what
they counted on 25 November (86,601, 39,172 and 17,905), and at e7f1f6c
what they count at ea6cbb0 (448,200, 188,719 and 225,135), each with
the same 67, 5 and 3 checks. So the whole step is between these two
commits ([slow-proof-history.txt](runs/pass-d/slow-proof-history.txt)).

Then the run of the entry before this one: the proof as it stood at
7f75eee, where the rights query came into the source. Ran: exit 1 after
2 s, and no test ran. The proof does not load there
([what it printed](runs/pass-d/history/7f75eee.does-not-load.txt)):

    Syntax error compiling at (softland/store/permissions.clj:106:24).
    No such var: act/covers

The proofs' helper names a function of the source that the source no
longer has. Against the guess "some check fails there": not held as it
was written, since no check ran; the session had not thought of the
proof not loading. Its second half (87 s if none fails) has no answer.

Read from git, not run: on the first-parent line from ca33cd0 to
e7f1f6c there are seven commits. At the six before the last (the merge
fa9b725 at 23:50 on 27 November, 6737676 at 00:32, 7f75eee at 01:26,
7204ed2 and 4cb1047 at 02:01, the merge 06a4fb6 at 02:04) the helper
names `act/covers` and `act.clj` has no line with `covers`. The first
of them is a merge; how the function went there was not looked at.
e7f1f6c at 03:54 changes nothing under src-store; under test-store it
changes the helper and the proof among others, and from there the proof loads again. So for about four hours of that night's commits
the read path's pure proof could not be loaded, and the commit that
mended it is the one in which it became nearly four times as slow (87
to 317 s). That is the middle of a series of loops made in one night,
and it is said here as what the old trees gave, not as a fault of the
series. It was run at one of the six and read at the other five.

So "which of two commits" has this answer: the rights query came into
the source at 7f75eee, the proof could not run there, and the worlds
multiplied in e7f1f6c, when the proof was written for the new source
and its player got the two kinds of move.

The subject's second run, made in the first queue for its `SHOWN`
lines: 252 s for the whole command (258 s test by test at 22:15, 272.7
s in builder 8's set), and 447,661, 202,114 and 164,628 worlds in the
three tests.

## 23:38 The page and the report after the last runs

The report took in the history, the sampler's count and the run at
7f75eee: the answer's point on the store's slowest check, two points
under the sheet's fourth line, the judged first step, rows 28 and 29 of
the guesses, one more line under what tonight cannot show, and a
paragraph under research that says the last hour's finding is none.

The page got three figures from the kept files (the proof at eleven
commits, the worlds on either side of the step, the sampler's cut) and
guess rows 28 and 29. Built with `python3 -I page/build.py`; nothing
runs over the edge at 360, 390 and 1280 px; looked at in a browser at
1280. Published again at 23:38 as the same artifact, version
`1796513881-b0c1`.

A second builder was set on the numbers of everything that went in
after 22:40 ([briefs/auditor-2.md](briefs/auditor-2.md)), read-only as
the first. What it finds is a claim to check, and goes in below.

## 23:39 Two late readings that the report's sentences stand on

Read, after the sentence was written and before it was sent: the
store's own step. `softland.store.read-path/settle!` says of itself
"Recomputes `known` and `reading` (re-checking `:read-set` equality on
every step)", and calls `sources/reading` with the read's query, what
it knows, its sources and its snapshots, and no earlier result. So the
report's "worked out from nothing in each step" holds by the source and
not only by the proof's docstring, which is where the session had it
from.

Read from the proof's own print at the subject: "the thirteen scenarios
of what points at a thing, 2019 states and 13 ends". It is the one line
that prints ends beside worlds. The five kept runs from e7f1f6c on print
it so; the runs at 9541425, 9d08cf5 and ca33cd0 print 1,755 worlds and
13 ends for the same thirteen scenarios, so this play grew by 15% in
the step where the plays of lists of writes multiplied. The report's
judged first step now gives the line as the measure of the worlds in
between for one play. No other play prints its ends.

## 23:43 The second audit of the numbers: six things, all checked, all changed

The builder came back at 23:42 with five mismatches, one loose sum and
four numbers that it could not find outside the notebook. Its reply is
kept as it came ([runs/audit-2/REPLY.md](runs/audit-2/REPLY.md)); the
first auditor's reply was not kept, which is its first "not found".
Each finding was held against git or the file before anything changed:

| | what the documents said | what the source says | changed |
|---|---|---|---|
| 1 | the report and the page: the proofs' page was read "at 22:56" | the notebook's entry is headed 22:58; 22:56 is the entry before it | to 22:58 |
| 2 | the report: "(the notebook, 21:02)" | the entry is headed 21:04 | to 21:04 |
| 3 | guess 28's result: "31 to 252 s" in the report and on the page, "31 to 258 s" in the notebook | both ran: 258 s was known when the guess was written, 252 s is the second run | the report and the page say both |
| 4 | the notebook, twice: `lane-rights` is in "four files of the read path" | six files of src-store at 7f75eee and at e7f1f6c: `read_path.clj`, four under `read_path/`, and `module/door_reads.clj`. The session had counted the folder and left out the file beside it | to five, in place, in the entries of 23:12 and 23:34 |
| 5 | the notebook, twice: e7f1f6c "changes files under test-store only" | it changes nothing under src-store; it also changes files under src-command, src-runtime, src-server and test-runtime. The session had asked git about two folders only | in place, in the two entries of 23:34 and after |
| 6 | the report and the page: the step is "five days earlier" than guessed | from 28 November, 03:54, to 2 December, 14:53, is four and a half days | to "at 28 November, not 2 December" |

Finding 5 moves nothing: that e7f1f6c changes nothing under src-store
is what the reading needs, and it holds. The report and the page never
had 4 or 5.

Its third "not found" turned something up. The notebook had said that
the recorder samples "about every 10 to 20 ms", from memory. Read: the
JDK's own `lib/jfr/profile.jfc` asks for `jdk.ExecutionSample` every 10
ms. The run gave one sample for each 15.6 ms, so about a third of the
ticks gave no sample of the thread. Ran, on the recording while it was
still in scratch: 799 collections whose pauses sum to 2.9 s, the
longest 10.9 ms, so the collector is not where they went. Why they are
missing was not found. The shares take the missing ticks to be like the
others, and the report, the page and the kept tables now say so. The
counting program prints the depth of the stacks and the span of the
samples now, so the notebook's "241 frames" has a source; its "68%" was
the first output's and stays without one.

The builder checked about 190 numbers in the report, 260 in the
notebook and 130 on the page. It read the report while the session was
still adding to it, and what went in after 23:38 it may not have seen:
one line under what tonight cannot show, the paragraph that says the
last hour is no research, the paragraph on the two small things in none
of the three lists, and the sentence on 2,019 worlds and 13 ends.

## 23:44 The last state

The page was built again after the second audit and published at 23:44
as the same artifact, version `1796514249-d2fe`. The report went to Sid
through the app at the same time. Every commit of the night is pushed to
`claude/lucid-brahmagupta-kw7ryp`; nothing was merged and no pull
request was made. The session's own check of 00:45 is taken away, since
nothing is left for it.

Not done, and said in the report where each belongs: the count of rows
with a rule that sees a field's form; other repositories held against
age or size with lives; the matcher's mending; any paper read in full;
anyone but the session and two audits of numbers on the third form;
whether the slow proof's moves are of the kind where order cannot
matter; the proof's time on Sid's machine; why a third of the sampler's
ticks gave no sample.

What lies in scratch ends with the container: the old trees, the
recording and its print, the clones of the six repositories, builder
2's worktree.

## 6 December, 04:25 The page as an experiment's account

Sid read the page and wrote, word for word:

> Ok great i want to point out that while i was reading the artifct it
> felt more about answering the what was done but I don't think that is
> the framework correct for presenting an experiment I think of it as a
> reaearch lab dinning an experiment now there are differenr kinds of lab
> what is the best one foe our case that is on you as well like doing the
> experiment and sharing it is both on you you getting me?

What the session took from it. The page told what was done and what was
counted. An experiment is given as what was asked, what was expected,
what came back and what it changes. And which kind of lab this is, and
so how its experiments are shared, is the session's to settle as much as
the running was. The session took the message as a change to carry
through and said so to him before it began.

The position, and its grounds. Not a lab that tests a claim: such a lab
needs a sentence that could turn out false, something to hold it against,
enough cases and someone else to check, and the sheet asked for none of
these. It asked what a thing would look like and for understanding. The
night was a first look by a lab that works on itself: it moved its own
work into the thing it is building and took what broke as the list of
what to build next. Engelbart's lab worked so and called it bootstrapping
(recalled, not read). The root page names the aim: "to make Softland
itself understandable and buildable from inside the medium". What such a
look can give is that a thing can be done, what it cost, where it broke,
and where a guess written beforehand was wrong. It gives no rate and no
verdict, and it ends in what would make the next sheet a test. This is a
view of the session, for Sid to turn; nothing of it went to memory or to
`docs/`.

What changed on the page.

- The top holds the question and the answers: the sheet's six lines,
  each with its answer and how firm it is; where the guesses failed; and
  what follows, the first four in the order of what each would save.
- Each line of the sheet is one section with the same six steps: what
  was run, what was expected before the run and what came back, the
  evidence, what to take from it, what it does not show, and what comes
  next. The fifth line has three parts (two writers, the loop, the
  trial) under one answer.
- The 29 guesses no longer stand in one table at the end. Each stands in
  the section of the line that it belongs to, beside what came back. The
  program refuses to build unless all 29 are placed, and all nine
  findings of the third form.
- After the six lines: what the store does not have, what would make it a
  test, what is whose to decide, how far to trust this (new, with the
  guesses counted by how they came out: 6 held, 16 in part, 4 not, 3
  could not have failed), and how it was run (new, from the report).
- `page/content.py` keeps the figures and the checked passages, and a
  new `page/frame.py` arranges them and holds the frame's own
  sentences. No figure was typed again and no number changed. One table
  came over from the report, the three rules for what makes a part the
  same thing, and its numbers were held against
  `runs/pass-c/RESULT.md` before it went in. The bars of what 90
  commits write moved from the fifth line to the second.

A slip, caught before the build that was published: the frame first
said that each guess was "written and pushed" before its run. Written,
yes, every one. But nothing was pushed before 21:04, when Sid allowed it
(the entry of that time), and the first guesses and their runs were done
by then. So the page says "written".

Checked: the build; no overflow at 360, 390 and 1280 pixels; one look at
390 and 1280; one pass in a browser over the controls (the file's three
views, a part picked, two jumps), with no error.

Not checked: the frame's own sentences. The session wrote them from the
report and read each against it; nobody else has read them. The report
is as it was, but for one sentence at its head that says the page was
arranged again.

Published at 04:26 as the same artifact, version `1796531191-aed4`, and
pushed to the branch as `74854db` and `f1c0b51`.

## 6 December, 09:55 The experiment as MIRA records

Sid, at 09:04: "ok can you describe the research using
https://mira.science/ framework or schema?"

Taken as a request for the description itself, carried through to
something he can read, inside the experiment's own folder. The session
says so in its reply, so that he can turn it. Nothing went to memory or
to `docs/`.

**What was read.** The cloud environment did not allow MIRA's hosts. The
session asked for four (`mira.science`, `www.mira.science`,
`mira-science.github.io`, `stencila.io`) on the environment's card, for
this task only, and Sid allowed them. Read: the schema's published files
at `mira-science.github.io/schema/` (`mira.yaml`, `mira.ttl`,
`mira.jsonld`, `mira.shacl`, the imports, the README), MIRA's pages at
`mira-science.github.io/epistack-competition/`, and Stencila's pages on
its MIRA format. Not read: the schema's repository on GitHub, since
attaching it to the session was refused, and that refusal was left
alone; and `mira.science` itself, which answers a script with a check
for people, also left alone. The fetched files were kept apart from the
scripts and read as data.

**The pick, reviewed before it was written.** The session ran the
project's `design-pitfalls` review on its own plan. Four things changed:

- The six Question records were to name Sid as their maker. That would
  have put his name on records he never saw. Every record names the
  session; his lines are quoted word for word, and his authorship is a
  sentence in each.
- A listing of the records in Markdown was dropped: it was building past
  the ask.
- A planned study is a record only where a design is stated (two).
- The session's proposals are Claims and not Requests: a Request in MIRA
  asks for a study, and the proposals are things to do.

**What was made**, in `mira/`: `graph.mira.jsonld`, 259 records (13
questions, 60 claims, 120 observations, 27 studies that ran and 2 asked
for, 19 protocols, 7 requests, the report and the notebook as two source
documents); `index.html`, a page that shows them by the six lines of the
sheet and says where MIRA fits this experiment and where it does not;
`source.py`, `build.py`, `render.py`, `template.html`; and a README
with the mapping and the choices taken.

**Checked.** The build holds each relation against the schema's domains,
ranges and counts; each observation's file against the tree at
`dd99dce`; each number of an observation against the account's page and
against the lines of its file; and each guess's observations against
what the page says of the guess. Its first run refused 43 numbers: the
page rounds, sums and divides, and a result file keeps what its run
printed. Each pair is now written down (15 observations with a number
rounded from the file's, 16 worked out from the file's numbers, and the
build works those out again). The session then read every observation
once beside its lines and found 16 more whose number stood in the file
somewhere other than where the sentence meant: a count inside a commit's
hash, a rate in another table, a tally that is only in this notebook.
All were mended, and the check now takes a number only where it stands
as a number of its own.

One thing the reading showed about the account's page: its sentence
"40 to 46 of 97 commits were more than one act" gives two of pass C's
three rules. Under the third, the content as the id, it was 31. The
record says all three. The page was not changed.

**Not checked.** MIRA's own validator was not run: the container has no
RDF library. Nobody but the session has read the records. The check
finds a number in a file's lines and cannot tell that the sentence
around it says what the file says; the reading was for that, by one
reader, once.

**Found in MIRA's published files.** Its JSON-LD context gives the word
`Study` the meaning `mira:Protocol` (a study is written here as
`mira:Study`, which the same context reads rightly); in `mira.ttl` the
class `mira:Protocol` carries the label "Request"; and
`observationStatement` has no description (the records follow MIRA's
published example).

Published at 09:56 as a new artifact, "Code in Softland, as MIRA
records", version `1796550982-4995`, private to Sid. The account's
artifact was left as it was. Looked at once before the publish, at 390
and 1280 pixels: no overflow, no script error; one column of the
studies' table broke file names and was mended. Pushed to the branch as
`e2bef20`.

## 6 December, 11:41 The records as a picture

Sid, on the text page of the MIRA records, word for word:

> what you showed is not readable or understandable at all like there is
> all this wiring but no idea of the cohesiveness or how to understand
> this. it might look alright to you since you can take the whole text as
> one input but i have bancruptcy on text read and the goal is
> communication and this is not it imo. are you able to make sophisticated
> artifacts? like html,2d/3d or anything else the goal is for me to be
> able to understand this on the get go. do you think having a version of
> force directed graph visualisation would be useful? I am not saying
> exactly that because here we have relations and arrows  whereas the
> general directed graphs like in d3js are set by the gravitational pull
> maybe we can use it on sub groups etc just my general thoughts and
> ideas that came I am depending on you to make it presentable and
> consider other pov not just stick to what i said or local minima

Taken as a build, and said so to him in one line. He is right about the
page: it was a ledger, and a ledger means nothing until all of it is
read.

**The session's position on a force-directed graph**, before building.
Not as the picture that opens. MIRA's relations have a direction (a claim
addresses a question, an observation is grounded in a study), and a layout
by layers gives the direction a place. A force layout gives a place no
meaning of its own, so at this size it shows that the records hang
together and little more. As a second view it is worth having, with the
six lines of the sheet held in place, and it does most on a part of the
graph, which was his own thought. No third dimension: nothing in the
records has a third axis, and depth hides marks. Both views were built so
that he can judge with his eyes.

**What was made.** `mira/index.html` is now a picture (`mira/map.html` is
its look and script, and the build puts the records into it). The text
page is kept, byte for byte, as `mira/ledger.html`. The records did not
change: 259, and every check of the build as before.

- Sorted by the six lines: six columns, a row for each claim with a mark
  for each observation that supports it, opposes it or settles nothing,
  in four bands (taken from the runs, guessed before them, drafted,
  proposed); the studies under the columns that they feed, each at the
  mean of those columns; the protocols; what is left open.
- Pulled by relations: the same marks in a force layout written in the
  page, with no library.
- Text only on demand: a mark that is picked shows its relations as lines
  and its text in a card, with the link to the lines of its file. On a
  phone the card is a sheet at the bottom.

**Choices taken.** The colours for supports and opposes are a blue-green
and an orange-red, where the first pair tried, a plain green and red,
failed the charting skill's check for readers who do not tell those two
apart (0.8 where 8 is asked for; the pair used gives 11.8 in light and
10.5 in dark). An observation is drawn under each claim that it bears on:
154 marks for 120 observations. Guesses are ordered by their marks, and
that order is the page's, with no verdict in the records. Seven relations
from a claim to a claim (what a proposal rests on) are drawn as small
squares in the proposal's row.

**Checked.** `mira/check.js` does in a headless Chromium what a reader
would, at 1280 and 390 pixels: hover, click, the keyboard, a drag in the
pulled view, a tap on a phone, a change of width. 25 lines, all held. The
session looked at the picture at 390, 1000, 1280 and 1600 pixels, light
and dark. Four faults were found by looking and mended: the labels of
the bands were not placed; their small drawings took the width of the
stage; the page laid itself out with no width while a browser took its
picture; on a phone one sentence that could not wrap pushed the page
sideways.

**Not checked.** Safari, Firefox, a real phone, a screen reader. The
fonts: the container cannot fetch them, so the session saw the picture in
fallback fonts. Whether the picture is understood at once is Sid's to
say; nobody else has seen it.

An attempt to fetch the d3 library for the second view failed: the
container's npm does not reach its registry. The layout was written by
hand instead, which also leaves the page with nothing to load but fonts.

Published at 11:45 over the same artifact, "Code in Softland, as MIRA
records", as version `1796557520-b89c`, private to Sid; the text page
was its first version. Before that publish the picture's marks were
moved from style attributes to classes, since neither page published
before had used a style attribute and the viewer's rule for them was not
known; the 25 checks held again. The picture was not looked at inside
the viewer. Pushed to the branch as `27668e5` and `da12851`.
