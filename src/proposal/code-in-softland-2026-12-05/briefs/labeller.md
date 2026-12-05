# The labeller: is the matcher right?

You judge 200 rows by reading them. You have no other task, and you need
no knowledge of the experiment around them. Read nothing of this folder but
this page: not `LOG.md`, not `REPORT.md`, nothing under `runs/` (the answer
key is there), no notes.

## What a row is

A program walked the history of a Clojure code base, commit by commit. For
each commit it cut every changed file into **parts**: a top-level form
(`defn`, `def`, `ns`, ...), or a **gap** (the blank lines and comments
between two forms). For each part of the file after the commit it decided
either "this is the same thing as that part before the commit" (a match) or
"this is new". It can be wrong both ways.

- A row of kind **matched** shows the part before and the part after that
  the program held to be one thing.
- A row of kind **called new** shows a part that the program called new,
  and up to 30 of the parts that the same commit removed and that the
  program matched to nothing (the commit may have removed more than are
  shown: the row says how many).

## Your window

```sh
V=/tmp/claude-0/s/224808294213/scratchpad/labeller/view.py
python3 -I $V rows 0 20      # rows 0 to 19, compact: paths, kinds, names, a diff
python3 -I $V full 17        # row 17's two texts, whole
python3 -I $V cand 5 3       # for row 5, called new: the text of candidate 3
```

Rows are numbered 0 to 199. Read them in batches of 20, and write your
labels for a batch before you read the next.

## The labels

For a **matched** row, one of:

- `same`: a person who knows the code would say that the part after is
  that part before, changed or moved or not. A function that was renamed,
  or moved to another file, and is still that function, is `same`.
- `not`: a person would say that these are two different things that the
  program put together.
- `no-identity`: the text is one that many places hold and that nobody
  would call "the same one" or "another one": a gap of blank lines, a
  comment rule. Say this only when asking "is it the same one?" has no
  sense for this text.
- `unclear`: you cannot tell from what is shown, also after `full`.

For a row **called new**, one of:

- `new`: among the candidates shown, none is a part that a person would
  name as what this part was before.
- `has-before <i>`: candidate `<i>` is what this part was before (renamed,
  moved, or rewritten but still that thing). Look at a candidate's text
  with `cand` before you say this.
- `no-identity`: as above.
- `unclear`.

Judge each row by itself. Do not try to guess how the program decided.

## What to leave

One file, `/tmp/claude-0/s/224808294213/scratchpad/labeller/labels.tsv`,
one line for each row, tab-separated: the row's number, the label (for
`has-before` the label, a space and the number), and a few words of why.
All 200 rows, each once.

Then a report of at most ten lines: the count of each label for matched
rows and for rows called new, and the kinds of rows that were hard to
judge. Say plainly if you did not finish.
