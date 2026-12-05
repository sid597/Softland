# Builder 3's report: two writers on one file

Done, 19:52–20:10 UTC. File: `src-store/softland/store/door/text.clj` (stamp.clj
has one function, words.clj two). Lanes over one `base` (src-store, test-store,
deps.edn, cut B, arm K: 64 acts, 64 accepted). Each case once. Acts made by my
code with `:based-on`; read: neither `x1.core/send!` nor the command line's
`write` puts `:based-on` on an act.

| Case | git | S-fresh | S-held | L |
|---|---|---|---|---|
| 1 far apart | merged | both taken | both taken | both taken |
| 2 same fn | conflict | both taken, R1 lost, no word | R2 refused `:replaced-fact-not-current` | both taken; nearer lane wins, no word |
| 3 both add at end | conflict | both taken; equal `:part/order`, order decided by no fact | n/a | both taken, both in |
| 4 neighbours | merged | both taken | both taken | both taken |
| 5 rename vs. old-name call | merged, broken | both taken, broken | both taken, broken | both taken, broken |
| 6 careless R2 | conflict | as 2: R1 lost, no word | both taken; R2 overwrites R1, no word | as 2 |

Ran: pure-proof 754 PASSED / 0 FAILED in 19 trees and in base alone; case 5's
5 trees: "Unable to resolve symbol: double-text", exit 1. Every tree read as
Clojure. In 1, 4, 5 the store's file is byte-equal to git's merge. Once: an act
in `shared` naming the base's fact in `:replaces`: refused
`:replaced-fact-not-current`.

Case 3: `x1.core/project!` and `x1.core/project-file!` on the same lanes at the
same moment put the two new functions in opposite orders (read: each sorts by
`:part/order` with no tie-break, over a hash map or a `:points-at` answer).

L: a read through `l1,l2,base` gives one place and no word of l2. `raised` with
`base,l1,l2` says `:stale? false` for both (collision hidden); with `l1,l2` or
`l2,l1`, `:stale? true`, only because the acts carry `:based-on`. The reader
must know the place, the lanes, and put a writer's lane first. No ask of the
read path (read: `:place :entity :range :points-at :acts :held`) gives the
places two lanes both hold, short of reading each lane whole.

What the runs support: the store raised a conflict to a writer in one cell
(case 2, S-held), and only because the writer named the held fact; a first
write over the base cannot name it. In 2, 3, 6 it lets both writers through
where git stops, and in 2 and 6 (S-fresh, 6 S-held) one writer's text is lost
from every read with no word. In 5 both git and the store let a broken program
through. "No merge deadlock" holds here as "no stop": what git stops on, the
store decides by stamp or lane order, silently.

Against LOG.md guess 10 (read after the table): all six match; not foreseen,
that in case 3 the order is undecided and two readers of the core disagree, and
that `raised` against the base hides the collision.

Files: `runs/two-writers/RESULT.md`, `runs.edn`, `git.edn`, `proofs.tsv`;
`runs/builder-3-notes.md`; `src/x1/b3/two_writers.clj`, `src/x1/b3/driver/*`.
Trees, git repos, proof logs: `/tmp/claude-0/s/224808294213/scratchpad/b3/`.
Runtime on 8900 left running. Not done: other send order (R2 first); repeats.

## The night's acts as files

None could be kept. At 20:36 UTC the runtime on 8900 was gone: `{:could-not
:reach-the-runtime, :threw "java.net.ConnectException"}`. The kernel's OOM
killer had killed a 3 GB java at about 20:32 ("Memory cgroup out of memory:
Killed process 14608 (java)"). That it was the 8900 runtime is my reading: it
is the one runtime missing. Its in-memory store went with it, builder 5's
lanes too. `runs/log/3/LANES.md` lists my 32 lanes (two `base`, 30 writer
lanes) with ids and the answers my program got. What survives of their acts:
the writers' acts as sent and answered, in `runs/two-writers/runs.edn` and
`runs-r2-first.edn`. The makings, lends and import acts are not kept anywhere.
