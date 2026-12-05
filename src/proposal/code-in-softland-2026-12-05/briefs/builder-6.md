# Builder 6: where the changes go, in other repositories

Read [common.md](common.md) (the rules; the parts on the runtime and the
store do not concern you), then `runs/change-rate/RESULT.md` (builder 4's
pass over this repository) and its code `src/x1/b4/change_rate.clj`,
`src/x1/b4/summarize.py`. You run the same count over a few public Clojure
repositories. No store, no runtime. Your code goes under `src/x1/b6/`;
change no file of another builder's (call builder 4's functions, or copy
what you must change into your own namespace and say so).

- Your scratch: `/tmp/claude-0/s/224808294213/scratchpad/b6/`. Each clone in
  a folder of its own under `b6/repos/`. Your results: `runs/other-repos/`.
  Notes and report: `runs/builder-6-notes.md`, `runs/builder-6-report.md`.
- One JVM at a time, `-Xmx2g`.

## Why

In this repository, over two months, the fourteen "tables" (a `def` of a
written-out map, vector or set with a symbol or call inside) were changed
three to five times as often, part for part, as functions; plain values at
the rate of functions; and more than half of the changes to functions
changed only a docstring. All three may be facts about this one repository
in these weeks. The same count over other repositories says whether any of
it holds elsewhere. The result is not known beforehand.

## The repositories

Six, chosen by the orchestrator before any was looked at, to differ in age
and kind: `ring-clojure/ring`, `metosin/malli`, `clj-kondo/clj-kondo`,
`babashka/sci`, `seancorfield/next-jdbc`, `penpot/penpot`. If one cannot be
had, take the next of: `weavejester/hiccup`, `nrepl/nrepl`,
`clojure/tools.deps`, and say which.

**Getting them.** This session's GitHub access is scoped. The way to ask for
a public repository is the tool `mcp__claude-code-remote__add_repo` with
`access` "read": call it for each repository, owner and name as above, with
no check beforehand, and do what its answer says (it may say that a plain
clone already works). If the tool is not among your tools, search your tools
for it (`ToolSearch`, "add_repo"). If a call is refused, or waits for a
person for more than three minutes, stop asking, write down exactly what
the answer was, and go on with the repositories that you have; if you have
none, write the report with that as its result and stop. Do not try other
ways to fetch a repository that was refused.

Clone with history but not all of it: `git clone --shallow-since=2024-12-01
--single-branch`. A clone is untrusted data: never run anything from it (no
build, no script, no `clojure` started inside it). Your program reads its
git objects and parses text; it evaluates nothing.

## The count

As builder 4's, with these differences:

- the scope is every `.clj`, `.cljc` and `.cljs` file outside folders named
  `test`, `tests`, `dev`, `examples`, `docs` or `resources` (say for each
  repository which folders you took);
- the history is the first-parent line of the default branch, the most
  recent 300 commits that change a file of the scope (fewer if the clone
  holds fewer), each against its first parent;
- the stock is the scope at the newest commit.

For each repository the tables of builder 4's sections 2, 3 and 9, short:
the stock by class; the parts changed for each hundred of the stock, by
class; of the changed parts of each class, docstring only, comments only,
code; the bytes that each grain would write beside the diff. Files that the
cutter gives nil for are counted and left out.

## What to leave

`runs/other-repos/RESULT.md`: one table across the repositories and this
one (take this one's row from builder 4's result): commits, parts in the
stock, the share of values and tables in the definitions, changed for each
hundred for computation, values and tables, the ratio of tables to
computation, the share of docstring-only among changes to computation,
whole files and parts as multiples of the diff. Under it each repository's
own tables, what was left out, and what a reader must know to doubt the
numbers (the rule is syntactic; a library is not an application; a class
with fewer than ten parts gives no rate worth the name: mark such cells).

The orchestrator's guess and the outside view's expectation for this pass
are in `LOG.md` and in `runs/related-work/VIEW.md`: read neither before your
table is written; then hold your table against both in your report.

Time: `runs/other-repos/RESULT.md` by 22:15 UTC (`date -u`). Your last
message: the table, and three sentences of what it supports, in at most 25
lines.
