# Gate — how an act is judged, as pure code

[Parent: store](../README.md) · [Store source entry](../../../README.md).

Nothing here reads a table, a clock or a random source, and all of it loads with
Clojure alone. The topologies that read and write for it are in
[module/](../module/README.md).

Start with [seam.clj](seam.clj): its docstring gives the order in which an
arrival is handled. The rest hangs from it.

| File | What it holds |
|---|---|
| [seam.clj](seam.clj) | One arrival from its first read to its last write, the same for every rules edition: the lane, the form, the record of ids, the point it is judged at, the verdict, the rows, the index. And the ceilings on what one act may read |
| [rules.clj](rules.clj) | The table of rules editions. A gap in it stops the deploy |
| [join.clj](join.clj) | Rules edition 1: which keys it reads, and the order in which the builds below are asked |
| [join_forms.clj](join_forms.clj) | An act in the form of the Lean's core, and from there in each build's |
| [sight.clj](sight.clj) | What a reader may see, by the same code that judges a write |
| [stands.clj](stands.clj) | Whether a permission stands, and who may give, lend, narrow and end one (laws 24 to 29) |
| [voices.clj](voices.clj), [silence.clj](silence.clj), [signing_keys.clj](signing_keys.clj) | What owners do together: the owner act, voices, the close, removal by silence, keys (laws 16 to 21, 32, 33, 52, 53, 56) |
| [live.clj](live.clj) | Whether what an act names is there and current (law 59) |
| [allowed.clj](allowed.clj), [kinds.clj](kinds.clj) | Limits, the closed lane, who may make a lane; and the table of the kinds of item |
| [editions.clj](editions.clj) | The frame as build D wrote it over a line in memory. The seam has its own frame; this one is held to the Lean by its proof |

A verdict is `:taken` or `[:refused word]`. The words of a refusal are three
levels deep: `:live` (something it names is not there, or not hers), `:backed`
(what she stands on does not cover what she does) and the refusers' (a limit, a
closed lane, a form that the code does not take).

**A new rule is a new edition.** Once an act has been kept for good, the entry
that judged it is never changed. `pins_proof` goes red when edition 1 judges
any of its fixture's acts otherwise.
