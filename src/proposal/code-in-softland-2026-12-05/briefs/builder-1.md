# Builder 1: the program's core, and passes A, B, cut C and C

Read [common.md](common.md) and [PROTOCOL.md](../PROTOCOL.md) first, whole.
You own the program's core and the passes that put the subject into the
store and bring it back. Builder 2 owns the Clojure cutter, the sort and the
loop, and builds on your core.

- Your runtime: port **8500**. Your `SOFTLAND_HOME` and scratch:
  `/tmp/claude-0/s/224808294213/scratchpad/b1/`.
- Your notes and report: `runs/builder-1-notes.md`,
  `runs/builder-1-report.md`.

## The contract with builder 2

**You are given** (builder 2 writes it first, expect it within 40 minutes):
`x1.cut.clojure/parts`, in `src/x1/cut/clojure.clj`. It takes the text of a
Clojure or EDN file and gives a vector of maps `{:kind keyword :name
string-or-nil :text string :row int}` whose `:text`s, joined in order, are
the file's text exactly; or nil when it cannot read the file. Until it is
there, cut Clojure files as "any other text" and go on with the rest; when
it lands, use it and run again what depends on it.

**You give**, as early as you can, and say so by writing the file
`src/CORE-READY.md`: how to call the core, with one example of each call
that builder 2 needs:

1. open the line as the agent, make a lane (with what it builds on and the
   keys that it marks), start a run, lend to the run in a lane;
2. bring a scope at a commit into a lane, under cut B (`import`);
3. send facts as a run into a lane, as acts within the store's limits, and
   get each answer (`send-facts!`), with `:replaces` where a place is
   changed;
4. read one entity, one place, what points at a thing, and a whole lane,
   through a list of lanes (`:lanes`, nearest first);
5. bring a tree out of the store through a list of lanes into a folder, from
   reads alone (`project`);
6. hold a folder against git's tree at a commit (`compare`).

Write `CORE-READY.md` only when 1 to 6 have run for the scope "kept".
Builder 2 runs its own runtime on port 8600, so the core takes the runtime's
address and the folder of the sign-in as arguments.

## The stored shape

Entity ids are UUIDs. Key names are as below, and provisional.

| Thing | Facts |
|---|---|
| a file | `:file/path` text · `:file/blob` text, git's id · `:file/bytes` integer · `:file/parts` integer (cut B) · `:file/text` text (cut A) |
| a part | `:part/of` the file's id · `:part/order` integer · `:part/kind` keyword · `:part/name` text, when it has one · `:part/text` text |
| a commit (pass C) | `:commit/sha` text · `:commit/subject` text · `:commit/parent` the parent commit's id. No author, no email: a person's data stays out |
| an edge (cut C) | `:ref/from` an id · `:ref/to` an id, or a text for a thing outside the subject · `:ref/as` keyword (`:uses`, `:requires`) |

- A part's kinds: for Clojure, what the cutter gives (`:ns`, `:def`,
  `:defn`, ... and `:gap`); for markdown `:preamble` and `:section` (its
  name is the heading's text, and it carries `:part/level`); for other text
  `:lines`; `:chunk` for a piece of a part that was over the limit.
- `:part/order`: at a file's first writing, part i (from 0) gets
  (i + 1) × 1024. A part put in later between two others gets the whole
  number halfway between them; when there is none, the file's parts are
  numbered anew, and that is counted.
- Lanes mark, at their making: cut A `:file/path`; cut B `:file/path`,
  `:part/of`, `:part/name`; cut C `:ref/from`, `:ref/to`; pass C as cut B,
  and `:commit/sha`.

**Ids.** Two ways, as the procedure's two arms:

- Arm N: made from the name each time, as
  `(java.util.UUID/nameUUIDFromBytes (.getBytes s "UTF-8"))` of: for a file
  `x1|file|<path>`; for a part `x1|part|<path>|<kind>|<name>|<n>`, where n
  counts from 0 the parts of that kind and name in the file; for a gap
  `x1|gap|<path>|before|<the id of the next part that is no gap>`, or
  `x1|gap|<path>|end`; for a part with no name (lines, chunks, a form that
  defines nothing) the kind and the SHA-256 of its text in the place of the
  name.
- Arm K: an id of its own, from `java.util.Random` with the seed 20261205,
  two longs for each id, drawn in one fixed order (files by path, then the
  parts of each in order) so that a second run draws the same.

Passes B and D use arm K. Pass C runs both.

## What to build, in this order

1. **The core.** Cutters for markdown and for other text (the Clojure one is
   given). Ids, order numbers, facts. Acts within the limits: at most 256
   facts, and a value over the limit alone in its act. The line: sign-in,
   lane, run, lend, `:send-all`, reads. The log of acts: one line for each
   act with its lane, its UUID, the count and bytes of its facts, the
   SHA-256 of its facts' one text, and the answer whole. `project` and
   `compare`. `project` is a separate command from the cutter: it is given
   the lanes and nothing else, and makes every file from what the reads
   give. `compare` computes git's id of each made file (`blob <n>\0` and the
   bytes, SHA-1) and holds it against `git ls-tree -r <commit>`.
2. **Pass A.** The census, made by the program: for every tracked file, text
   or not, its bytes, and the bytes of its text as the store counts a value
   (use `softland.store.door.text`); the counts by kind of file and by top
   folder. A script of the orchestrator's gave 3,283 of 3,868 files that fit
   as one value, 84.9% of files and 17.9% of bytes, and 330 not text: say
   where yours differs.
3. **Pass B.** As the procedure says: cut A over "all", cut B over "text",
   the two controls. Write `CORE-READY.md` as soon as "kept" has gone in and
   come back, before the wide scopes.
   - Keep the acts whole, gzipped, for `src-store` under cut B, as
     `runs/pass-b/acts-src-store-cut-b.edn.gz`.
   - For one file, `src-store/softland/store/gate/stamp.clj`, write
     `runs/pass-b/one-file.edn`: its text; under cut A and under cut B the
     facts that it became, and what a read of each of its things gave back,
     whole. The page is made from it.
4. **Cut C.** Builder 2 leaves `runs/relations/edges.edn`: for the Clojure
   of "kept", each use and each require, with where it is (path and row) and
   what it points at. Join each end to a part's id through the cutter's
   rows, make the lane (it builds on the lane of "kept" under cut B), send
   the edges, and answer by reads alone: who uses
   `softland.store.gate.stamp/next-stamp`; what
   `softland.store.door/send-acts` uses; which definitions of `src-store`
   are used by nothing in "kept". Hold each answer against the edges file,
   and time each read. If the edges file is not there when pass B is done,
   go on to pass C and come back.
5. **Pass C.** As the procedure says, both arms. The matcher's rungs are in
   the procedure; count the matches of each rung. Use
   `git diff-tree -M --name-status` for a file's move. Two commits to look
   at by name in the result: `085bca4a` (thirteen files moved into folders)
   and `c296a459` (a word renamed through the tree).

If time is short: pass B over "kept" and "text" and its controls come before
everything else; then cut C; then pass C, where one arm with a tree that
compares is worth more than two arms not checked.

## What must be true of a number before you write it

- "Comes back byte for byte" means: `project` made the file from reads, and
  git's id of it equals the id in `git ls-tree`. Nothing else counts.
- "Refused" means a gate's answer said so, and you give its reason word. A
  thing that the declaration's check turned away inside the program, with
  nothing sent, is counted apart and called that.
- A time is the time of one run on this machine, on an in-process cluster.
  Say so beside it.
