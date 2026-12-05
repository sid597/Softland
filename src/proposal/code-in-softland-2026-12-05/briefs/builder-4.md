# Builder 4: where the changes go (no store)

Read [common.md](common.md) and [PROTOCOL.md](../PROTOCOL.md) first, whole.
You start no runtime and send no act: this pass reads git and nothing else.
Your code goes under `src/x1/b4/`; change no file of another builder's.

- Your scratch: `/tmp/claude-0/s/224808294213/scratchpad/b4/`.
- Your notes and report: `runs/builder-4-notes.md`,
  `runs/builder-4-report.md`. Your results: `runs/change-rate/`.
- The machine is shared with three builders and their runtimes: one JVM of
  yours at a time, `-Xmx2g`.

## Why this pass

The sort (pass E, `runs/pass-e/RESULT.md`) says what the kept source **is**
on one day: 10.3% of its definitions are values and tables, 89.7% are
computation, and docstrings are 35.4% of its bytes. Sid's sheet asks how he
should optimise for building in Softland. For that the stock says little;
what counts is where the **changes** go. A class that is a tenth of the
definitions and takes a third of the changes is worth making easy to change;
one that takes a hundredth is not. This pass counts the changes by class
over the history. The result is not known beforehand.

## What is given

- `x1.cut.clojure/parts` (`src/x1/cut/clojure.clj`): the text of a Clojure
  file to a vector of `{:kind :name :text :row}` that tiles it, or nil.
- `x1.b2.sort/classify` (`src/x1/b2/sort.clj`): one form part to
  `{:class :doc-bytes :flags}`; `gap-measure` for a gap. Call them; do not
  copy them. If one throws on an old text, count that and go on.
- `x1.git` and `x1.b2.git`: reads of git (`first-parent-commits`,
  `changes`, `file-text`, ...). Read them before you write your own.
- The classpath of `bin/x1`. Make your own launcher in your scratch, as
  builder 2 did (`/tmp/claude-0/s/224808294213/scratchpad/b2/x1b2`).

## The scope

"Kept source": `src-store`, `src-auth`, `src-wire`, `src-runtime`,
`src-command`, files that end in `.clj`, `.cljc` or `.cljs`. The history:
the first-parent line that ends at the subject commit
`26937a0e45e2f46101955666d952ac00f79e4eb6`, as far back as the fetched
history goes (it was fetched with `--shallow-since=2026-10-05`; say how many
commits you found and the first one's date). Take each commit that changes a
file of the scope. Hold each commit against its first parent, with moves of
files found by git (`git diff-tree -M --name-status -r`).

## What to count

For each such commit and each changed file, cut the text before and the text
after. Pair the parts that are no gap by kind, name and their count among
parts of that kind and name in the file (the first `defn foo` with the first
`defn foo`). Then each part is one of:

- **the same:** paired, equal text. Not counted.
- **changed:** paired, the text differs.
- **added:** in the text after, with no pair. **Removed:** the reverse.
- A file that git says was moved: pair across the two paths. A file added
  or removed whole: its parts are added or removed, and counted apart as
  "with its file".

For each changed part, three more facts, decided on rewrite-clj's nodes and
never by reading the form into values:

- **only its docstring changed:** the form with its docstring taken out is
  the same before and after, as text;
- **only comments and blank space changed:** the form with comments, blank
  space and its docstring taken out is the same;
- **the code changed:** everything else.

And its class before and after (`classify`), so that a part that moved
between classes is seen.

For gaps (what lies between forms), only: bytes of comment before and after,
by file and commit.

## What to leave

`runs/change-rate/changes.edn`: one row for each changed, added or removed
part (commit, its date, path, kind, name, what happened, class before, class
after, which of the three, bytes before and after, docstring bytes before
and after). `runs/change-rate/RESULT.md`:

1. The commits and files taken, and what was left out and why (a file that
   the cutter gave nil for, at which commits).
2. **The stock against the flow, by class:** for each class its parts at the
   subject commit (take them from `runs/pass-e/sort.edn`, and say if your
   count differs), and over the history its parts changed, added and
   removed; the share of all changes; changes for each hundred parts of the
   stock.
3. **Of the changes to computation:** how many were only the docstring, how
   many only comments and blank space, how many the code. The same for the
   other classes.
4. **By tree and by month** (October, November, December), the same counts,
   short.
5. **The twenty parts changed most often,** by name, with their class.
6. Every value, computed value and table that was changed at least once, by
   name, with the count: Sid reads that list.
7. What a reader must know to trust or doubt these numbers: how a renamed
   function is counted (as one removed and one added, unless you match it:
   say which, and count how many pairs of removed and added in one commit
   have equal code), what one large commit does to the shares (give the
   shares with and without the three largest commits), and that this is two
   months of one repository.

Keep apart what a run printed from what you judge. The orchestrator's
guesses for this pass were written into `LOG.md` before you ran anything: do
not read them before your result is written; then hold your result against
them in your report.

If time is short: 1, 2 and 3 come first; then 6; then the rest.
