# Additions of 20:11 UTC, after the outside view

The outside view ([runs/related-work/VIEW.md](../runs/related-work/VIEW.md),
section 5) names eleven weak points of the procedure, each with a cheap
answer. Five of the answers are runs. Each is small; each keeps the rules of
[common.md](common.md).

## A (builder 3): git with a file for each part, and the other order

Why: the git control merges by lines within one file. Where the store
"lets through what git stops", a reader cannot tell whether that is the
store or only the finer grain. So one more column for the six cases: the
same file laid out in git as **a file for each part**, each writer's edit a
commit on a branch of its own, then `git merge`. Two layouts, since the
order of the parts has to be kept somewhere:

- **the order in the names:** each part is a file whose name begins with its
  order number (`0003072-defn-foo.clj`);
- **the order in one file:** each part is a file named by an id, and one
  file `ORDER` lists the ids, a line each.

For each case and layout: merged or stopped, git's own words, and whether
the merged tree, put back together into one file, equals the store's file
of setting S. Then say which cells of your table differ between git by
lines, git by parts, and the store: those last differences are the store's
own.

Also, for the cases where the two writers share a lane (S-fresh, S-held,
cases 2, 3 and 6): run each once more with the writers' acts sent in the
other order (R2 first), and say what changed.

And for case 3: say from the core's source what decided the order of the
two new functions in `project!` and in `project-file!`, and what a reader
of the store alone could use to decide it the same way every time.

Leave it as a second part of `runs/two-writers/RESULT.md`.

## B (builder 4): this repository's own merges

Why: the six cases are the orchestrator's, and nothing says how often each
happens. This history has real merges. For each merge commit in the fetched
history (all of them, not only the first-parent line) whose two sides both
changed a Clojure or EDN file since their merge base:

- the files that both sides changed, and in each the parts that each side
  changed, added or removed (your cutter and pairing);
- which of the cases it is, for each such file: different parts (case 1),
  the same part (case 2), both added a part between the same two neighbours
  or at the end (case 3), parts that follow one another (case 4);
- what git does when the merge is made again (`git merge-tree
  --write-tree <a> <b>`): clean, or stopped, and in which files.

Leave it as `runs/change-rate/merges.edn` and section 10 of your result:
the merges looked at, the counts by case, and for each merge in which both
sides changed one part, what the two changes were (docstring or code).
Leave authors out, as before.

## C (a second rater): the sort, checked by a reader who has not seen it

Why: the sort's classes are one program's reading of one rule. See
[rater.md](rater.md).

## D (builder 6): the count of changes in other repositories

Why: "tables are changed three to five times as often as computation" rests
on fourteen tables of one repository in the two months in which its store
was being settled. See [builder-6.md](builder-6.md).

## E (builder 1, then a labeller): the matcher of arm K, checked

Why: arm K's counts rest on a matcher that guesses, and nobody has checked
its guesses. At the end of pass C, write `runs/pass-c/matcher-sample.edn`:
for each rung of the matcher up to 50 matches, and 50 parts that it called
new, drawn with `java.util.Random` seed 20261205 from all the matches of the
replay; for each: the commit, the path before and after, the kind and name
before and after, the text before and after, and for a part called new the
parts of the same commit that were removed with no match (their path, name
and text). Put the rung in a separate file
(`runs/pass-c/matcher-sample-rungs.edn`, by row number), so that a labeller
can read the sample without knowing the rung. The orchestrator starts the
labeller.
