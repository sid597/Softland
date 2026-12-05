# Builder 7: what a change to a declared thing is made of

You are a builder in an experiment that asks how Softland's code can sit in
Softland's store. Folder: `src/proposal/code-in-softland-2026-12-05/` in the
repository at `/home/user/Softland`. This is a count over git history. No
store and no runtime is used.

## The question

The kept source's 1,160 definitions were sorted by form: 101 values, 4
computed values and 14 tables are data by their form (`runs/pass-e/sort.edn`,
made by `x1.b2.sort`). Builder 4 found every change to every part over the
96 commits that change the kept source (`runs/change-rate/changes.edn`, made
by `src/x1/b4/change_rate.clj`; its rows hold `:what :changed`, `:which`
(`:code`, `:docstring-only`, `:comments-only`), `:class-after`, `:path`,
`:kind`, `:name`, `:commit`). 140 of its rows are `:what :changed`, `:which
:code` with `:class-after` one of `:value`, `:computed-value`, `:table`.

For each of those 140: what, between the text before and the text after, was
changed? Sort each into exactly one class, the first that fits:

1. `unread`: the value before or after could not be found or parsed.
2. `kind`: the definition's form changed around the value (the value was a
   literal and is now a call, or the reverse), or the kind of the top-level
   value changed (map, vector, set, list, scalar).
3. `fields`: the top-level value is a collection whose rows are maps (a map
   whose values are maps, or a vector or set of maps), and a key that is
   used inside the rows is new to the table (in no row before, in a row
   after) or gone from it.
4. `rows-code`: rows were added, removed or changed, and at least one of
   those rows holds code after or before: a list form `( … )` or a function
   literal `#( … )` anywhere inside it.
5. `rows-names`: as 4, with no code in those rows, and at least one of them
   holds a symbol (the name of a function or of another definition).
6. `rows-plain`: rows were added, removed or changed, and each of those
   rows is plain data: keywords, strings, numbers, booleans, nil, regexes,
   and collections of these.
7. `value`: the top-level value is not a collection, and it changed.

A row is one entry of a top-level map (its key and its value), or one item
of a top-level vector or set. In a map a row is "changed" when its key is on
both sides and its value differs. In a vector or set, pair a removed item
with an added one when both are maps that share the value of their first
key, or when both are vectors with the same first item; else count them as
one removed and one added. Compare as text of rewrite-clj nodes with
comments left out and white space collapsed: read no form into values, since
a function literal read twice gives two different forms.

For each row of the 140 also keep: rows added, rows removed, rows changed
(counts), and for class 3 the field names that came or went.

## How

- Write `src/x1/b7/row_changes.clj` (namespace `x1.b7.row-changes`). Use
  builder 4's own functions where they fit (how it reads a commit's and its
  first parent's text of a file from git, cuts it with `x1.cut.clojure/parts`
  and pairs the parts): do not pair in a new way. Run it with `bin/x1`'s
  classpath (copy the `clojure -Sdeps … -M:x1` line of `bin/x1`, with `-m
  x1.b7.row-changes`), from the repository root. One run is well under a
  minute of work after the JVM is up.
- The program writes, under `runs/row-changes/`: `rows.edn` (one map a line
  for each of the 140: path, name, commit, class-after, the class above, the
  three counts, the fields), and `tables.md`, printed by the program: (a)
  the classes counted over all 140, over the values, over the tables; (b)
  the same with the three commits of the most changed parts left out
  (`752feb3c`, `9d08cf53`, `b6c3f5de`); (c) each definition with at least
  three code changes, with its counts by class; (d) for class `fields`, each
  row with the field names.
- A control, by hand: take the first 12 of the 140 in the order of a
  shuffle with `java.util.Random` seeded 20261205, read each one's diff
  (`git show <commit> -- <path>`), and say for each whether the program's
  class is the one you would give. Do not change the rules after you see
  the counts; if a rule is plainly wrong for a case, say so and leave the
  count as the rules give it.

## Rules

- At most 30 minutes. If it does not fit, hand back what ran.
- Never read `src/app/server/env.clj` or any `.env` file. Git is read, never
  the working tree; nothing of the subject is run.
- Do not commit, and do not touch git's index or branches. The session
  commits.
- No model's name in any file: say "builder 7". No cache.
- Write no file but the program and its two outputs. Hand back as text, at
  most 40 lines: table (a) and (b) as printed; the five definitions with
  the most code changes and their classes; the control's twelve, each with
  yes or no and a few words; what could not be read and why; and what you
  judge the counts say and do not say, marked as your judgment.
