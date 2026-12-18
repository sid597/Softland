# The store before Waist 1: files that the new module took the place of

Moved here by session H3 on 17 December 2026, on branch `path2/module`, not deleted.
Nothing requires them, and they do not load against the tree as it is: all but
`stamp.clj` had stopped loading when the act's form was made again (brief A).

| Moved | What holds its subject now |
|---|---|
| `src-store/gate/{chain,decision,first_act,stamp,walk}.clj` | `gate/{seam,join,stands,voices,live,allowed}.clj` |
| `src-store/read_path/{acts,sources}.clj` | `read_path/lanes.clj`, `module/lane_reads.clj` |
| `test-store/{module,run_again,pure,permission,mends}_proof.clj`, `permissions.clj`, `run_again_fixture/` | `gates_proof`, `second_run_proof`, `seam_proof`, `stands_proof`, `pins_proof`; the report of brief H says what of them no proof holds now |
| `test-store/{gate,read}_measures.clj`, `line_statements.clj` | `weight_proof` for the heaviest acts. The other measures have no successor |

The pages that described that store (`src-store/MODEL.md`, the READMEs of
`src-store/softland/store/` and `test-store/`) were written again in place. Their old
text is in git at `1ddb670f`.
