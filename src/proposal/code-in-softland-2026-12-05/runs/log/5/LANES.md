# Builder 5's lanes on the runtime of port 8900, kept as files

Read on 5 December 2026 at 21:21 UTC, before the runtime was stopped. Each
lane's acts were read in pages by stamp, from stamp 0 (`x1.core/read-acts`).
I ran this with `bin/x1s bench-keep runs/log/5`, the code in
`src/x1/b5/bench.clj`.
These are the lanes that `resetup.sh` made at 20:41-20:42, after the first
runtime on 8900 was killed for lack of memory at about 20:32. The lanes made
before then, and what the first start of the trial wrote in them, went with
it and could not be kept.

Who wrote:
- the sign-in: the agent "bench" of the stand-in first person
  (`:agent.2d62b33c-…`). It made every lane and wrote the lend acts.
- `:system`: each lane's first act.
- the setup's run (`:run.77316e2a-…`): the imports into `base` and `edges`.
- the trial's agent of the store (its second start, 20:47 to 21:20 UTC):
  one run for each task, `:run.d558a414-…` (t1), `:run.69e2dc8b-…` (t2) and
  `:run.1f141cad-…` (t3). The run of t0 (`:run.2c58a60f-…`) wrote nothing.

The whole ids are in each act. Every lane marks
`[:file/path :part/of :part/name]`, except `edges`, which marks
`[:ref/from :ref/to]`.

| name | lane id | builds on | acts | refused | file (bytes) |
|---|---|---|---|---|---|
| base | `3f81e593-6ea7-8122-a8c7-ef771a975b7c` | none | 118 (system 1, agent 5, setup run 112) | 0 | `base.acts-index.edn.gz` (9,151) |
| edges | `0237eaeb-f22f-8d25-bd53-e22a63a94a02` | base | 367 (system 1, agent 5, setup run 361) | 0 | `edges.acts-index.edn.gz` (28,091) |
| t0 | `1fca582b-ce90-859c-8289-9c953b71e42c` | base | 3 (system 1, agent 2) | 0 | `t0.acts-index.edn.gz` (374) |
| t1 | `997b5066-51f0-8690-b85d-56f1e6296f33` | base | 30 (system 1, agent 2, run 27) | 0 | `t1.acts.edn.gz` (59,664) |
| t2 | `003a7b78-63fe-8606-ad4e-2850697ba537` | base | 7 (system 1, agent 2, run 4) | 0 | `t2.acts.edn.gz` (7,375) |
| t3 | `66a49d37-77cd-8cbb-b91b-5624805938ca` | base | 12 (system 1, agent 2, run 9) | 0 | `t3.acts.edn.gz` (13,840) |

- **Index files** (`base`, `edges`, `t0`): one line for each act, holding
  `:stamp`, `:act-id`, the `:answer` whole and the count of its `:facts`.
  The bench does not keep the SHA-256 of the facts; the answer's `:digest`
  is the store's own. The facts of `base` and `edges` can be made again from
  commit `26937a0e`, `edges.edn` and `x1.cutc`, with the same ids (arm K's
  fixed seed). `t0` is in an index only because it holds lend acts alone.
- **Whole files** (t1, t2, t3): one EDN map for each act, as the read gave
  it: `:stamp`, `:act-id`, `:answer`, and `:thing` with the facts.
- **Every read worked:** no lane gave a word in place of its acts, and no
  act was refused.
- **Before writing, I looked at every file:** none holds an e-mail address.
  The words "credential", "secret" and "token" appear only inside source
  text that an act wrote (the command line's own code, in t2). No act's
  envelope holds a credential, so nothing was left out.
- `summary.edn` beside this page holds the same counts as data.
