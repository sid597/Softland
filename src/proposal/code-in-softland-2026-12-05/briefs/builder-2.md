# Builder 2: the Clojure cutter, the sort, the relations, the loop, the three cases

Read [common.md](common.md) and [PROTOCOL.md](../PROTOCOL.md) first, whole.
You own the Clojure cutter, pass E and pass D. Builder 1 owns the program's
core (the line to the runtime, acts, reads, bringing a tree out of the
store) and passes A, B and C; it builds on your cutter, and you build on its
core.

- Your runtime, when you need one: port **8600**. Your `SOFTLAND_HOME` and
  scratch: `/tmp/claude-0/s/224808294213/scratchpad/b2/`.
- Shared scratch, which both builders read:
  `/tmp/claude-0/s/224808294213/scratchpad/shared/`.
- Your notes and report: `runs/builder-2-notes.md`,
  `runs/builder-2-report.md`.

## 1. The Clojure cutter, first: builder 1 waits for it

`src/x1/cut/clojure.clj`, the function `x1.cut.clojure/parts`. It takes the
text of a `.clj`, `.cljc`, `.cljs` or `.edn` file. It gives a vector of maps
`{:kind keyword :name string-or-nil :text string :row int}`, or nil when it
cannot read the file.

- The `:text`s, joined in order, are the input, character for character. The
  function checks this itself and gives nil when it does not hold.
- Use rewrite-clj's parser, which keeps blank space and comments as nodes.
  Each top-level form is one part. What lies between two forms (blank space,
  line comments, a discarded form) is one part of kind `:gap`.
- `:kind` of a form: the name of its first symbol as a keyword (`:ns`,
  `:def`, `:defn`, `:defn-`, `:defmacro`, `:defmulti`, `:defmethod`,
  `:deftest`, `:declare`, `:comment`, ...), with the namespace of a qualified
  symbol left off. For a top-level form that is no list, the kind of the
  form: `:map`, `:vector`, `:set`, `:token`, `:reader`. The keyword must be
  one that the store reads (`softland.store.act`, `readable-keyword?`); when
  the symbol's name would not make one, the kind is `:form`.
- `:name`: what the form defines, as text, with metadata passed over
  (`^:private x` is `x`). For `ns`, the namespace. For `defmethod`, the name,
  a space, and the text of the dispatch value. For `declare`, the names with
  a space between. Nil when it defines nothing.
- `:row`: the line, from 1, on which the part begins.
- It reads no code and runs none: it never calls `eval`, `read-string` with
  the reader's eval on, or `load`.

Check it on every Clojure and EDN file of the subject commit (read them with
`git show`), and write to `runs/cutter/RESULT.md`: files read, files given
back as nil and why, forms by kind, forms with no name, and the largest
single part in bytes as the store counts a value
(`softland.store.door.text`). Say in your notes the moment it is usable.

## 2. Pass E, the sort (no store)

For each part of "kept source" that is no gap, one class, by the rule in the
procedure. Decide on the nodes, not by reading the form into values.

- **wiring:** kind `:ns`.
- **a value:** `def` or `defonce` whose value holds only numbers, texts,
  keywords, booleans, nil, characters, and maps, vectors and sets of them.
  A quoted collection of such things counts. A regex is counted here and
  flagged `:no-store-form`, since the store has no value for it.
- **a computed value:** `def` whose value is arithmetic (`+ - * / inc dec`,
  bit shifts) over numbers, names and more arithmetic.
- **a table with code inside:** `def` whose value is a written-out map,
  vector or set that holds at least one symbol or call.
- **computation:** `defn`, `defn-`, `defmacro`, `defmulti`, `defmethod`,
  `deftype`, `defrecord`, `defprotocol`, a Rama module or topology, and
  every other `def`.
- **other:** a top-level form that defines nothing (`declare`, `comment`,
  `set!`, `alter-meta!`, ...).

For each form also the bytes of its docstring, when it has one. For each gap,
its bytes of comment and of blank space.

Leave `runs/pass-e/sort.edn` (one row for each form: path, name, kind, class,
bytes, docstring bytes, flags), a summary by tree and in all, by forms and by
bytes, and in `RESULT.md` the full list by name of every value, computed
value and table: those are what the third row of Sid's sheet is about, and he
will read the list.

## 3. The relations (no store)

Bring the "kept" trees out of git at the subject commit into your scratch
(`git archive`). Run clj-kondo's analysis over their Clojure as a library
(`clj-kondo/clj-kondo` 2025.06.05, added with `-Sdeps`): var definitions,
var usages, namespace usages. Leave, in the shared scratch, `edges.edn`: one
map for each distinct pair (the definition that uses, the thing used):

```clojure
{:as :uses
 :from {:path "src-store/…/door.clj" :row 212 :ns softland.store.door :var send-acts}
 :to   {:ns softland.store.gate.stamp :name next-stamp :path "…" :row 28}   ; :path and :row only when it is in "kept"
 :count 3}
{:as :requires
 :from {:path "…" :ns softland.store.door}
 :to   {:ns softland.store.act :path "…"}}                                   ; :path only when it is in "kept"
```

A use at the top level, outside any definition, has no `:var`. In
`runs/relations/RESULT.md`: the counts, the share of uses that point inside
"kept" against outside (`clojure.core`, Rama, Java, others), and the twenty
definitions of "kept source" that the most definitions use. Tell builder 1
through your notes when the file is there; it sends the edges.

## 4. Pass D, the loop (the store)

Start when `src/CORE-READY.md` exists; it says how to call the core. Until
then do 2 and 3. Start your own runtime on port 8600 and sign a program in,
as [common.md](common.md) shows.

1. Lane `base`: "kept" at the subject commit, cut B. Lane `work`: builds on
   `base`. The run of this pass writes in `work`, never in `base`.
2. **The tree from the store.** Bring it out through `work` then `base`, into
   scratch. It must equal git's tree for "kept", byte for byte (`compare`).
   In that folder run the store's four pure proofs (`act-proof`,
   `pure-proof`, `read-path-pure-proof`, `permission-proof`, each
   `clojure -M:store -m softland.store.<name>`) and the door's proof
   (`clojure -M:store-module -m softland.store.door-proof`, about 50
   seconds, one at a time). The control: the same five on a clean checkout
   of the subject commit in scratch (`git worktree add --detach`). Write the
   PASSED and FAILED counts of each, side by side.
3. **Three changes, each as acts in `work`,** each naming the fact that it
   replaces where it changes a place. After each: bring the tree out, run
   the four pure proofs, write the counts, the sentences of the checks that
   failed, and the time of each step (the act and its answer; the tree out;
   each proof).
   - A value: `max-facts` in
     `src-store/softland/store/door/declaration.clj`, from 256 to 300.
   - A function's text: `next-stamp` in
     `src-store/softland/store/gate/stamp.clj`, made to give one more than
     it should.
   - A function added: a new `defn` in `stamp.clj`, after `next-stamp`, as a
     new part with an order number between its neighbours.
   Set each back before the next.
4. **Undo.** Try the three ways to take a change of `work` back, on one
   part, and write what a read through `work` and `base` gives after each:
   the base's text written again in `work`; a retract in `work`; a read
   through `base` alone.
5. **A read kept live.** Open a `:watch` through the library on one changed
   place, and then on the whole range of `work`. Write a fact. Say what
   arrived and when, or the word with which the runtime refused.
6. **The time of a turn.** For one change: the fact written, the tree out
   (whole, and the one file alone if the core can), one pure proof. Three
   times; the numbers and where the time goes.

Write down each place where the loop is awkward as you meet it: a thing that
you had to know from outside the store, a read that is missing, a step that
has to read everything again. That list is what Sid's fourth row asks for.

## 5. Pass E, the three cases (the store)

In lanes of pass D. For each case: the facts that say the thing, written
into a lane `model` that builds on `base`; a maker in the program that makes
the part's text from those facts, and writes it into `work` as an act that
names in `:based-on` the facts that it read; whether the made text equals
the original as bytes, and as forms when read; one fact changed, the text
made again, the tree out, the proofs; and what stayed code. Ids of these
things are made from their names, as arm N makes ids.

- **A value: the store's limits,** the six defs `max-facts`, `max-based-on`,
  `max-value-bytes`, `max-id-text`, `max-builds-on`, `max-marked-keys` in
  `door/declaration.clj`. For each a thing: `:limit/name` text,
  `:limit/value` integer, `:limit/doc` text when there is one,
  `:model/makes` the id of the part. Change: `max-facts` to 300.
- **A declared model: the store's own keys,** `store-keys` in the same file.
  A thing for the table (`:model/makes`, `:model/doc`) and one for each key:
  `:store-key/name` keyword, `:store-key/order` integer, and each of its
  entries as a fact (`:store-key/why`, `:store-key/value`,
  `:store-key/sits-on`, `:store-key/setting`, `:store-key/written-again`).
  Change: `:written-again` of `:softland.store/marked-keys` to false.
- **A table with code inside: the command line's commands,** `commands` in
  `src-command/softland/command/main.clj`. A thing for each command:
  `:command/typed`, `:command/order`, `:command/says`, `:command/note` when
  there is one, `:command/does` (the function's name as text, and
  `:command/does-part`, the id of the part that defines it, when it is in
  the lane), and the spots that hold calls kept as Clojure text
  (`:command/args-code`, `:command/flags-code`, `:command/one-of-code`).
  Change: a new thing, the command `whoami`, that does what `who` does. Then
  run that command from the tree brought out of the store, against your
  runtime, and keep what it printed.

The choice of the three cases and these shapes are the orchestrator's
judgment. Where a shape does not fit what the code holds, say what does not
fit and take the nearest shape that does; do not drop the case.

If time is short: 1, 2 and the first three steps of 4 come before everything
else; then the first case of 5; then the rest of 4; then the other cases.
