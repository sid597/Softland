# Pass A: the census (no store) — done

Run 5 December 2026, 19:42 UTC, by the program, 12 s on this machine (the
JVM's start included). Made again from the repository root with:

```sh
src/proposal/code-in-softland-2026-12-05/bin/x1 census
```

Read from git at `26937a0e` (`git ls-tree -r`, `git cat-file --batch`),
never from the working tree. A file's bytes as a value are counted as the
store counts them: the UTF-8 bytes of the value's one text
(`softland.store.door.text/text`, `utf8-count`), held against
`max-value-bytes` = 65,536. Text = UTF-8 that decodes with no error and has
no NUL byte. Numbers in `census.edn`; one row per file in `files.tsv`.

## What the run printed

| | files | bytes | fit as one value | % of files | % of bytes |
|---|---:|---:|---:|---:|---:|
| all | 3,868 | 230,255,243 | 3,296 | 85.2% | 17.9% |
| Clojure (.clj .cljc .cljs) | 590 | 12,384,412 | 556 | 94.2% | 66.7% |
| EDN | 224 | 1,248,425 | 221 | 98.7% | 51.4% |
| markdown | 1,918 | 45,644,317 | 1,800 | 93.8% | 54.3% |
| other text | 819 | 57,268,956 | 719 | 87.8% | 13.2% |
| not text | 317 | 113,709,133 | 0 | — | — |

Text files: 3,551. Clojure and EDN files over the limit as one value: 37
(the list, largest first, in `census.edn`, `:clojure-over-limit`). Of
"kept", 16 files do not fit as one value: 13 Clojure and EDN files
(`src-auth/softland/auth/schema.clj` the one of "kept source"; the rest
proofs and fixtures of `test-store`, `test-auth`, `test-runtime`, the
largest `module_proof.clj` at 415,711 bytes as a value) and three READMEs
(`src-store/README.md`, `src-store/softland/store/README.md`,
`test-store/softland/store/README.md`). No gitlinks.

## Where it differs from the orchestrator's script, and why (read, then judged)

The script gave 3,283 that fit and 330 not text; the program gives 3,296 and
317. The 13 between are git's 13 symbolic links (mode 120000, e.g.
`.claude/skills/design-pitfalls`). Git keeps a link as a blob whose bytes are
the target's path, which is short UTF-8 text; the script read the working
tree and counted each link as not text. So "text" here is 3,551 files, not
the procedure's 3,538, and pass B's "text" scope holds the 13 links too. A
link made again from the store is a plain file holding its target's path:
git's id of it is the link's id, but its mode is not (the compare holds ids
only).

The bytes agree: 17.9% of bytes fit in both.
