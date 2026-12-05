# Cut C: relations — done

Run 5 December 2026, 20:00 UTC (second run; the first, 19:57, is in the
notes), on this machine, an in-process cluster, port 8500. Made again
(repository root, runtime up, builder 2's edges at
`/tmp/claude-0/s/224808294213/scratchpad/shared/edges.edn`):

```sh
src/proposal/code-in-softland-2026-12-05/bin/x1 cut-c     # -> runs/cut-c/cut-c.edn
```

What it does: brings "kept" into a lane under cut B (arm K), joins each end
of builder 2's edges to a part's id through the cutter's rows, makes a lane
that builds on the "kept" lane and marks `:ref/from` and `:ref/to`, sends one
thing per edge (`:ref/from`, `:ref/to`, `:ref/as`; its id made from the
three), and answers three questions by reads alone through `[edges kept]`,
each held against the edges file read directly.

## What the run printed

- Edges in the file: 30,700 (567 `:requires`, 30,133 `:uses`). All 30,700
  joined. `:ref/from` is a part for 29,440 (the definition's row), the
  file's thing for 693 (uses at the top level, no definition), the `ns` part
  for 567 requires. `:ref/to` is a part of "kept" for 11,516, a text (e.g.
  `"clojure.core/defn"`) for 19,184.
- 30,653 things (47 pairs of ends met twice: two edges of the file that join
  to one pair of parts). 91,959 facts, 361 acts, all accepted. Import and
  join 27 s, send 25 s.

| question | by reads | reads | time | against the edges file |
|---|---|---:|---:|---|
| who uses `softland.store.gate.stamp/next-stamp` | 4: `gate/walk.clj#finish`, `pure_proof.clj#stamp-cases`, `#the-decision`, `#the-stamp` | 16 | 0.31 s | the same 4 |
| what `softland.store.door/send-acts` uses | 29: 25 of `clojure.core`, `door.clj#Door`, `#depot-of`, `#send-one`, `door/words.clj#word` | 41 | 0.68 s | the same 29 |
| which definitions of `src-store` nothing in "kept" uses | 20 of 531 | 1,043 | 18.4 s | 13; not the same (below) |

The reads of q1: `:points-at :file/path`, `:points-at :part/name`, an entity
read per candidate, `:points-at :ref/to`, then one entity read per edge and
per end to name it. Q3 is one whole read of the "kept" lane (16 ranges) for
the definitions and then one `:points-at :ref/to` and an entity read per
pointing edge, per definition: no read asks "what has nothing pointing at
it".

## Q3: where the store's answer and the file's differ (read, then judged)

The store's 20 hold 7 that the file says are used: `act.clj#conform`,
`door/declaration.clj#usable-id?`, `door/text.clj#feed*`,
`gate/walk.clj#step`, `read_path.clj#on-callback`, `#on-arrival`,
`#on-rights`, `record/rows.clj#id-of-text`. Each has a `(declare …)` form
before it (read in git). clj-kondo gives the definition's row as the
`declare`'s row, so every use joined to the `declare` part, and the `defn`
part, the code itself, has nothing pointing at it. The file's 13 hold
`read_path.clj#on-arrival on-rights`, the `declare` part itself, named by
the cutter with both names. So the difference is the join, not the store:
a function written in two top-level forms is two things under cut B, and a
row says which one an edge meets. The store answered what it was given
exactly; what it was given is wrong for 7 functions.

## Judged

- An edge is a thing of its own, as the procedure says, because a place
  holds one value and `:points-at` matches the value whole. It costs three
  facts and one entity read per edge on every question; q3 costs about two
  reads per definition, since the store can say what points at a value but
  not what nothing points at.
- 62% of the edges point outside "kept" (19,184 of 30,653 things), as a
  text: no read can go further from them.
