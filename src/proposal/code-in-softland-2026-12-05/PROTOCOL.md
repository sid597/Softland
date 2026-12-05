# Softland code in Softland: the procedure

Written on 5 December 2026 (6 December, 01:20, by Sid's clock), before the
first act of the experiment. A session wrote it. Sid has seen the plan in
chat and has not answered yet: every choice below is a session's, and his to
turn. A change to this page after the first act is written in `LOG.md`, with
its reason, and not made here in silence.

## Where this comes from

Sid's sheet, by hand, dated 23-11-26 (the photo is in the session's chat;
the transcription is a session's):

> Experiment Sheet - 1
>
> Task → Softland code in softland
>
> Why?
> Curious what it would look like
> Get understanding on how storing in different way than files can work out.
> How much can file → DB extraction can work?
> Having clarity on how smth I understand can be CRUD vs having pure code in
> data.
> How do I optimise for building in softland.
> There is generalisation to be derived from this work vs future work.

His message with it: "Figure out how will you run this experiment and then
run it."

A session's reading, not checked against the record (softland-memory is not
in this container): this sheet is the "Experiment 1" that
`src-store/README.md` names in the Decisions of 2 December 2026.

## What is asked, and what a run can show for it

| His why | What is run | What comes out |
|---|---|---|
| "Curious what it would look like" | One file of the store followed all the way | A page (pass G) |
| "How much can file → DB extraction can work?" | Every tracked file offered to the store at three cuts, read back, made again | Pass B, and cut C |
| "how smth I understand can be CRUD vs having pure code in data" | Every top-level form of the kept trees sorted; three declarations taken the whole way | Pass E |
| "How do I optimise for building in softland" | Code changed as acts in a lane over the lane of the last commit; the tree brought back out; Softland's own proofs run on it | Pass D |
| "generalisation ... vs future work" | The same cutter on markdown; each finding sorted | Pass F |

Beside these, pass C: the store's commits replayed as acts, to see what a
commit is in facts, under two answers to "is a function its name, or has it
an id of its own". The question was put to Sid in October
(`src/proposal/first-maker-2026-10-14/decision-3-same-thing-across-commits.md`)
and this page finds no answer to it in the tree. Here it is two arms that
are both run, not a pick.

## The two words of the third row

A session's reading, on `max-facts`, which is 256
(`src-store/softland/store/door/declaration.clj`):

- **CRUD:** the store holds the fact (max-facts, value, 256). The limit is
  changed by writing a fact. The code that needs it is made from the fact.
- **Pure code in data:** the store holds the text `(def max-facts 256)` in a
  value. Nothing in the store knows that it is a limit, and changing it is
  editing text.

If Sid means something else, pass E answers another question than his, and
its numbers are to be read with that in mind.

## Where it runs, and what is kept

- **The store:** the store of `main` at `26937a0e`, unchanged, through the
  runtime (`clojure -M:runtime -m softland.runtime.main serve
  --stand-in-google --first-person-email first@example.com`) on Rama's
  in-process cluster, in a cloud container. That store is thrown away when
  the runtime ends. Checked before this page: the door's proof passes here
  (292 PASSED, 0 FAILED), and a program signed in as an agent, made a lane,
  started a run, wrote a fact as the run and read it back.
- **The live depot is not reached.** His line of 2 December says the
  experiments run in the live depot and their logs are kept for good
  (`src-store/README.md`, entry 1 of that day). No act of tonight is in it.
  What is kept instead, as files: the program, the commit that it read, and
  for each act its answer and the SHA-256 of its facts. The acts whole are
  kept for one tree at one cut. A kept log comes from running the same
  program against the live depot: the same facts, under the ids that lanes,
  runs and permissions get there.
- **The program** speaks to the runtime over the wire, with the command
  line's library (`softland.command.client`), as an agent of a stand-in
  person. Each pass is a run of its own (`:run.<id>`), lent to by the agent,
  in lanes that the agent makes (`:make-lane`).
- **Nothing outside this folder changes.** No kept tree, no gate rule, no
  line of `deps.edn`. The program's classpath is given on the command, with
  `-Sdeps`. Large outputs and the trees brought out of the store stay
  outside the repository.

## The subject

Everything is read from git at `26937a0e45e2f46101955666d952ac00f79e4eb6`,
never from the working tree, so that this folder is no part of it.

- **all:** every tracked file. 3,868 files, 230.25 MB.
- **text:** the 3,538 of them that are UTF-8 text with no NUL byte.
- **kept:** `src-store`, `src-auth`, `src-wire`, `src-runtime`,
  `src-command`, their checks (`test-store`, `test-auth`, `test-wire`,
  `test-runtime`), and `deps.edn`.
- **kept source:** the first five of those. 48 Clojure files, 836 KB.

## The three cuts

The names of keys are a session's and provisional: they harden only if these
facts go to a store that is kept.

**Cut A, the whole file.** One thing for each file: `:file/path`,
`:file/blob` (git's id of the file's bytes), `:file/bytes`, and
`:file/text`, the whole text as one value. A file that is not text has no
`:file/text`.

**Cut B, parts that tile the file.** One thing for the file (`:file/path`,
`:file/blob`, `:file/bytes`, `:file/parts`), and one thing for each part:
`:part/of` (the file), `:part/order` (an integer; the parts of a file in the
order of this number), `:part/kind`, `:part/name` when it has one,
`:part/text`. The texts of a file's parts, joined in order, are the file,
byte for byte. How a file is cut:

- Clojure and EDN (`.clj`, `.cljc`, `.cljs`, `.edn`): each top-level form is
  a part, and what lies between two forms (blank lines, comments) is a part
  of kind `:gap`. A form's kind is its first symbol (`:ns`, `:def`, `:defn`,
  ...), its name is what it defines; a method's name carries its dispatch
  value.
- Markdown: what is before the first heading, then one part for each heading
  with the text under it up to the next heading of any level. A heading is a
  line of one to six `#` and a space, outside a fenced block.
- Any other text: runs of whole lines.
- A part whose text would be over the store's limit on one value is cut
  further, into kind `:chunk`. A file that the cutter of its kind cannot
  read is cut as "any other text", and counted.

**Cut C, relations.** For the Clojure of the kept trees, in a lane of its
own that builds on the lane of cut B: one thing for each "uses" between two
parts, and for each "requires" between two namespaces: `:ref/from`,
`:ref/to`, `:ref/as`. The lane marks `:ref/from` and `:ref/to`, so that a
read of what points at a thing finds its users. An edge is a thing of its
own because one place holds one value and a read of what points at a value
matches the value whole (`src-store/MODEL.md`). `:ref/as` is the name of a
sketch in `src-store/README.md` (entry 3 of 2 December); no form of a
reference is built, and this shape is one try at it.

## The two arms of pass C

- **Arm N, the id is the name.** A thing's id is made from its path, kind
  and name each time.
- **Arm K, an id of its own, kept.** A thing gets an id when it is first
  seen. At each commit a matcher says which thing of before each part is:
  the file by git's rename detection; then a part by kind and name in its
  file; then by equal text anywhere in the commit; then, in one file, by
  near-equal text; else it is new. Each match says which rung made it.

## The passes

Each pass writes what it saw to `runs/<pass>/`, each number with the command
that makes it again.

**Pass A, the census (no store).** Every tracked file against the store's
limit on one value, counted as the store counts
(`softland.store.door.text`). Done before this page, with a script that is
not the program: 3,283 of 3,868 files fit as one value, 84.9% of the files
and 17.9% of the bytes; 330 files are not text. The program makes these
numbers again.

**Pass B, in and back out.** For cut A over "all", and cut B over "text":
make the acts, send them, keep each answer, read the lane back, make each
file again from the reads alone, and hold it against git's id of the file.
The reader and maker of files is a separate step from the cutter and takes
nothing from it but the lane's id.

- Counted, by kind of file: files and bytes offered; taken; refused, by
  reason; come back byte for byte.
- A value over the limit is put in an act of its own, so that its refusal
  takes nothing else with it. All Clojure files over the limit are sent, so
  that a gate refuses them. For the other files over the limit the
  declaration's own check (`softland.store.door.declaration`) is run in the
  program and nothing is sent; the count says which is which.
- Controls: the cutter run twice gives the same facts; and one byte changed
  on purpose in one part of a second lane must show as one file that does
  not come back.

**Pass C, commits as acts.** Scope: `src-store` and `test-store`, from the
store's first commit (`c70bc34`, 6 October) to `26937a0e`: the commits of
`main`'s first-parent line that touch them. For each commit, in order, in
each arm: cut the files that it changed (cut B), read what the lane holds
for them, and write the difference in as few acts as the store's limits
allow. A changed place names the fact that it replaces (`:replaces`); a part
that is gone is a retract at each of its places.

- Counted, for each commit and arm: facts written (new, replacing, retract),
  acts, things born, ended, changed, moved; beside git's own count of lines
  and files. And the commits that did not fit one act: a reader between two
  acts sees half a commit.
- Checked at the last commit and at three others: the tree made from the
  lane equals git's tree at that commit, byte for byte.
- Tried once: the tree at an earlier commit made from the lane's acts by
  stamp alone, since no read gives a past state.

**Pass D, the loop.** A lane `base` holds "kept" at `26937a0e` (cut B). A
lane `work` builds on it.

1. Bring the tree out of the store through `work` and `base`. Run the
   store's four pure proofs and the door's proof on that tree. The control
   is the same proofs on a clean checkout: the counts must be equal.
2. Three changes, each as acts in `work`: a value changed (a limit), a
   function's text changed, a function added. After each: bring the tree
   out, run the proofs, write down what passed and failed, and how long each
   step took.
3. Undo one change, and say what "undo" is in a lane that covers another.
4. Try once: a read kept live (`:watch`) on `work`, to bring out only what
   changed.

Each place where the loop is awkward is written down as it is met.

**Pass E, the sort (no store, then the store).** Every top-level form of
"kept source" is put in one class by a rule that code applies:

- **wiring:** an `ns` form.
- **a value:** a `def` whose value is written out: numbers, texts, keywords
  and collections of them, with no symbol and no call.
- **a computed value:** a `def` whose value is arithmetic over numbers and
  other values.
- **a table with code inside:** a `def` whose value is a written-out
  collection that names functions or holds calls.
- **computation:** `defn`, `defmacro`, `defmethod`, a type, a protocol, a
  Rama module, and any other `def`.
- **other:** a top-level form that defines nothing.
- **prose:** a gap; and, counted apart, the docstrings inside the forms.

Counted by forms and by bytes, for each tree. Then three cases are taken the
whole way, in pass D's lanes: a value (the store's limits), a table with
code inside (the command line's `commands` or the wire's `words`), and a
declared model (the store's own keys, or the act's shapes). For each: the
facts that say it; the code made again from the facts, and whether it equals
the original as bytes and as forms; one fact changed, and what the proofs
say; and what stayed code. The choice of the three and the facts for each
are a session's judgment, and marked so.

**Pass F, what carries over.** The lines of the program that know one format
against the lines that know none. Each finding of A to E sorted: about code,
about any material that arrives as files, or about the store.

**Pass G, the page.** One file followed through cuts A, B and C, and the
numbers of the passes, made from the runs' files.

## A session's guesses, before the first act

1. Cut B: at least 99% of the 3,538 text files come back byte for byte. A
   miss comes from the cutter, or from text that the store changes on the
   way. At most five single top-level forms in all Clojure files are over
   the limit on one value.
2. At least 98% of the Clojure files are read by the lossless reader.
3. Pass C: the median commit writes 30 facts or fewer. Without a move or a
   rename the two arms are within 10% of each other; a commit that moves
   files costs arm N more than 20 times what it costs arm K.
4. Pass D: the tree from the store passes the same proofs with the same
   counts. One turn (a fact written, the tree out, a pure proof's result)
   takes under 15 seconds, and more than 80% of that is the JVM and the
   proof, not the store.
5. Pass E: by count, 10 to 20% of the definitions of "kept source" are
   values and tables, and 70% or more are computation. By bytes, computation
   with its docstrings is over 85%. So most of Softland's code, moved as it
   is, is pure code in data.
6. Cut C: 60% or more of the "uses" of kept-tree code point outside the
   subject: `clojure.core`, Rama, Java.
7. Pass F: 70% or more of the program's lines know no format.

Sid's guesses, if he gives them, are written here with their time.

## The rules of the run

- Where the store refuses a thing or cannot say it, that is a result:
  written down, counted, and not built around. No kept tree is changed to
  let a pass through.
- No cache is added anywhere (`CLAUDE.md`, "Systemic repair and caching").
  Where the program would want one, that is a finding.
- What was run, what was read, and what is a session's judgment are kept
  apart in every file that reports.
- Nothing is pushed without Sid's word.
- The run ends when the passes are done, or at 07:00 by Sid's clock on
  6 December. If the night is short, F goes first, then C, then G.
- Building is done by at most two builders, each from a brief in
  `briefs/`. This session holds the design and judges what comes back.
