# Builder 2's lanes, kept as files

Each file was read from the store with the read of a lane's acts (`:acts`
from stamp 0, pages of 1,000, in the order of the stamps), by
`src/x1/b2/logs.clj` (`-m x1.b2.logs base work model`) and, for port 8700,
by `src/x1/b2/second.clj`. Gzipped EDN, one map a line. The numbers per
lane are in `summary-*.edn` beside this page and in
`runs/pass-d/second-turn.edn`.

All writers are one sign-in: the agent `:agent.c3797f2b-…` ("experimenter",
signed in by the stand-in person `first@example.com`) on 8600, and
`:agent.6e419b5a-…` on 8700. Each program run (one JVM) is a run
`:run.<id>` of that agent, which the agent lends to in each lane it uses
(so the agent's acts in a lane are those lends). `:system` wrote each
lane's making act.

| name | id | port | builds on | marks | acts | refused | file |
|---|---|---|---|---|---|---|---|
| base | `8897c2ee-d669-8ca9-b6f2-9ab14c2d290d` | 8600 | nothing | `:file/path :part/of :part/name` | 133 (system 1, agent 20, one run 112) | 0 | `base.acts-index.edn.gz` (index: stamp, act-id, answer, fact count, SHA-256 of the facts' one text) |
| work | `b854bf73-eaec-8beb-88fc-691f896b3826` | 8600 | base | `:file/path :part/of :part/name` | 62 (system 1, agent 18, 15 runs 43) | 0 | `work.acts.edn.gz` (whole) |
| model | `bbb779db-f7a4-8f64-8df6-4005e0511152` | 8600 | base | `:model/makes :store-key/of :command/of :limit/name` | 14 (system 1, agent 5, 3 runs 8) | 0 | `model.acts.edn.gz` (whole) |
| second turn | `e52f7f08-87cc-8d9a-bfd0-fc39c104be25` | 8700 | nothing | `:file/path :part/of :part/name` | 114 (system 1, agent 1, one run 112) | 0 | `second-turn-8700.acts-index.edn.gz` (index) |

base and the second-turn lane hold bulk imports of "kept" at `26937a0e`
(cut B, arm N): their facts can be made again from the commit with
`x1.core/import!`; their order and answers are in the index.

Not read back: the lane of the first run of the second turn on 8700 (its
id was not kept by the program; the read needs the id). No read of a lane
gave a word in place of acts.

What was looked at before writing: the acts carry `:who`, `:lane`,
`:permission` (a permission's UUID, public in the record), `:facts`; no
credential or token. The words "credential", "secret" and "token" occur
only inside source text that the facts hold (the command line's
`commands`). Nothing was left out.
