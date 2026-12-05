# Builder 8's lanes, kept as files

Read from the store with the read of a lane's acts (`:acts` from stamp 0,
pages of 1,000, in stamp order) by `src/x1/b8/logs.clj` (`-m x1.b8.logs base
work`, a copy of builder 2's `x1.b2.logs` pointed at `x1.b8.loop` and this
folder), at 22:06 UTC, before the runtime on 8800 was stopped. Gzipped EDN,
one map a line. Per-lane numbers in `summary-base-work.edn`.

One sign-in: the agent `:agent.edac7705-…` ("experimenter", signed in by the
stand-in person `first@example.com`) on 8800. Each JVM is a run of that
agent, lent to in each lane it uses. `:system` wrote each lane's making act.

| name | id | builds on | marks | acts | refused | file |
|---|---|---|---|---|---|---|
| base | `dfb11d2c-8140-8def-92ae-38a72247cb8b` | nothing | `:file/path :part/of :part/name` | 117 (system 1, agent 4, one run 112) | 0 | `base.acts-index.edn.gz` (index: stamp, act-id, answer, fact count, SHA-256 of the facts' one text) |
| work | `35fa3ebc-d9ca-8668-9682-223a36ab0c86` | base | `:file/path :part/of :part/name` | 9 (system 1, agent 4, one run 4: three turns and the set-back) | 0 | `work.acts.edn.gz` (whole) |

base holds the bulk import of "kept" at `26937a0e` (cut B, arm N); its facts
are made again from the commit with `x1.core/import!`. Looked at before
writing: no "credential", "secret" or "token" in work's acts; the acts carry
permission UUIDs, which are public in the record.
