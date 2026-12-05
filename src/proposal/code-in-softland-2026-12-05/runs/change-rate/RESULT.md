# Where the changes go: the change rate by class (builder 4, no store)

Made again with, from the repository root (one JVM, `-Xmx2g`; it reads git
only, never the working tree, and starts no store):

```sh
clojure -Sdeps '{:aliases {:x1 {:replace-paths ["src-store" "src-wire" "src-command" "test-runtime" "src/proposal/code-in-softland-2026-12-05/src"] :replace-deps {org.clojure/clojure {:mvn/version "1.12.4"} rewrite-clj/rewrite-clj {:mvn/version "1.1.47"}} :jvm-opts ["-Xmx2g"]}}}' -M:x1 -m x1.b4.change-rate
python3 -I src/proposal/code-in-softland-2026-12-05/src/x1/b4/summarize.py   # the tables below
```

The first writes `changes.edn` (one row per changed, added or removed part),
`gaps.edn` (comment bytes in gaps, per file and commit, and the file's bytes
before and after), `run.edn` (commits taken, files left out, rename pairs,
stock at the subject); and, in scratch
(`/tmp/claude-0/s/224808294213/scratchpad/b4/`), `changes.tsv` and
`files.tsv`, the same rows as TSV, which the second reads. Every table in
sections 2 to 8 is printed by `summarize.py`, pasted here unchanged.
Control: the program run twice gave `changes.edn` with the same MD5
(`d99d7138…`).

Code: `src/x1/b4/change_rate.clj`, `src/x1/b4/summarize.py`. It calls
`x1.cut.clojure/parts`, `x1.b2.sort/classify` and `gap-measure`, and
`x1.git/sh`, `changes`.

## What was run, and how a part is counted (read in my source)

- The first-parent line ending at `26937a0e` (2026-12-03), as fetched:
  **370 commits**, the first `c70bc34` (2026-10-06, "The act: one form,
  whatever made it, and the check of the form"), which is the shallow
  boundary: its parent is not in the repository. It is held against the
  empty tree (its two Clojure files of the scope, `act.clj` and `door.clj`,
  count as added with their file). The protocol calls it the store's first
  commit; that the scope was empty before it is assumed, not checked.
- **96 commits** change a `.clj`/`.cljc`/`.cljs` file of kept source
  (`git rev-list --first-parent` gives 124 that touch the five trees at all;
  the other 28 change only Markdown or other files). 650 file changes: 536
  modified, 74 added, 26 deleted, 14 moved (git's `-M`).
- **Left out: nothing.** The cutter gave nil for no file at any commit;
  `classify` threw on no part.
- Each commit is held against its **first parent**. Seven of the 96 are
  merges (`752feb3c`, `b0050076`, `fa9b7256`, `06a4fb66`, `b6c3f5de`,
  `c49e28a0`, `e2409d97`): each counts the whole of its branch as one
  commit, and a part changed several times on the branch counts once.
- Pairing: parts that are no gap, by kind, name and their count among parts
  of that kind and name in the file; a moved file pairs across its two
  paths. Paired with equal text: not counted. Paired, text differs:
  **changed**. No pair: **added** / **removed**; "with file" when git says
  the whole file was added or deleted.
- Which change, on rewrite-clj's nodes (no form read into values):
  **docstring only** when the form's text, with the docstring node and the
  blank space right after it taken out, is equal before and after (so adding
  or removing a docstring is docstring only); **comments and blank only**
  when the forms are equal as trees of node tags and leaf texts with
  comments, `#_` discarded forms, blank space and the docstring taken out;
  else **code**. The docstring is found by the rule of `x1.b2.sort` (for
  `def`, a text before the value; for any other named form, a text right
  after the name with more after it). `#_` is counted with comments: a
  judgment, and a discarded form is code that was turned off.
- A part's class in the tables is its class after the change, or before
  for a removed part. Seven changes moved a part between classes (listed in
  section 6).

## 1. Stock at the subject

My run's stock at `26937a0e` (same cutter and sort, `run.edn`):
wiring 48, value 101, computed value 4, table 14, computation 1,041, other 18:
1,226 forms. **Equal** to `runs/pass-e/sort.edn`, class by class.

### 2. Stock against flow, by class (all commits)

#### Every change: a part changed, added or removed

| class | stock | changed | added (with file) | removed (with file) | all changes | share | per 100 of stock |
|---|---|---|---|---|---|---|---|
| wiring | 48 | 403 | 88 (74) | 40 (26) | 531 | 9.4% | 1106 |
| value | 101 | 205 | 193 (135) | 91 (61) | 489 | 8.6% | 484 |
| computed-value | 4 | 7 | 10 (8) | 6 (3) | 23 | 0.4% | 575 |
| table | 14 | 85 | 33 (25) | 17 (16) | 135 | 2.4% | 964 |
| computation | 1041 | 2079 | 1698 (1147) | 660 (445) | 4437 | 78.4% | 426 |
| other | 18 | 20 | 23 (15) | 5 (3) | 48 | 0.8% | 267 |
| **all** | 1226 | 2799 | 2045 | 819 | 5663 | | |

#### Changed parts only (a part that was there before and after)

| class | stock | share of stock | changed | share of changed | changed per 100 of stock |
|---|---|---|---|---|---|
| wiring | 48 | 3.9% | 403 | 14.4% | 840 |
| value | 101 | 8.2% | 205 | 7.3% | 203 |
| computed-value | 4 | 0.3% | 7 | 0.3% | 175 |
| table | 14 | 1.1% | 85 | 3.0% | 607 |
| computation | 1041 | 84.9% | 2079 | 74.3% | 200 |
| other | 18 | 1.5% | 20 | 0.7% | 111 |
| **all** | 1226 | | 2799 | | |

#### Leaving out the parts added or removed with their file

| class | stock | changed | added (with file) | removed (with file) | all changes | share | per 100 of stock |
|---|---|---|---|---|---|---|---|
| wiring | 48 | 403 | 14 (0) | 14 (0) | 431 | 11.6% | 898 |
| value | 101 | 205 | 58 (0) | 30 (0) | 293 | 7.9% | 290 |
| computed-value | 4 | 7 | 2 (0) | 3 (0) | 12 | 0.3% | 300 |
| table | 14 | 85 | 8 (0) | 1 (0) | 94 | 2.5% | 671 |
| computation | 1041 | 2079 | 551 (0) | 215 (0) | 2845 | 76.8% | 273 |
| other | 18 | 20 | 8 (0) | 2 (0) | 30 | 0.8% | 167 |
| **all** | 1226 | 2799 | 641 | 265 | 3705 | | |

### 3. What the changes were, by class (changed parts only)

| class | changed | docstring only | comments and blank only | code |
|---|---|---|---|---|
| wiring | 403 | 301 (74.7%) | 0 (0.0%) | 102 (25.3%) |
| value | 205 | 130 (63.4%) | 0 (0.0%) | 75 (36.6%) |
| computed-value | 7 | 6 (85.7%) | 0 (0.0%) | 1 (14.3%) |
| table | 85 | 15 (17.6%) | 6 (7.1%) | 64 (75.3%) |
| computation | 2079 | 1152 (55.4%) | 7 (0.3%) | 920 (44.3%) |
| other | 20 | 0 (0.0%) | 0 (0.0%) | 20 (100.0%) |
| all | 2799 | 1604 (57.3%) | 13 (0.5%) | 1182 (42.2%) |

### 4. By tree and by month

| tree | commits | changed | of which code | added | removed | values+computed+tables changed/added/removed | computation changed/added/removed |
|---|---|---|---|---|---|---|---|
| src-auth | 15 | 357 | 125 | 328 | 31 | 25 / 26 / 0 | 316 / 298 / 31 |
| src-command | 20 | 152 | 87 | 105 | 7 | 10 / 6 / 1 | 125 / 96 / 6 |
| src-runtime | 24 | 353 | 155 | 586 | 372 | 16 / 75 / 61 | 288 / 478 / 293 |
| src-store | 60 | 1858 | 794 | 972 | 408 | 222 / 116 / 52 | 1308 / 789 / 329 |
| src-wire | 15 | 79 | 21 | 54 | 1 | 24 / 13 / 0 | 42 / 37 / 1 |

| month | commits | changed | of which code | added | removed | values+computed+tables changed/added/removed | computation changed/added/removed |
|---|---|---|---|---|---|---|---|
| 2026-10 | 37 | 632 | 323 | 1061 | 698 | 59 / 150 / 101 | 406 / 839 / 557 |
| 2026-11 | 54 | 2048 | 769 | 942 | 114 | 222 / 84 / 12 | 1587 / 820 / 98 |
| 2026-12 | 5 | 119 | 90 | 42 | 7 | 16 / 2 / 1 | 86 / 39 / 5 |

### 5. The twenty parts changed most often (changed only, by path, kind and name)

| times changed | of which code | path | kind | name | class (now) |
|---|---|---|---|---|---|
| 26 | 1 | `src-store/softland/store/act.clj` | ns | `softland.store.act` | wiring |
| 21 | 3 | `src-store/softland/store/record/rows.clj` | ns | `softland.store.record.rows` | wiring |
| 18 | 16 | `src-store/softland/store/act.clj` | def | `shapes` | table |
| 18 | 13 | `src-store/softland/store/door/declaration.clj` | def | `rule-checks` | table |
| 17 | 8 | `src-store/softland/store/gate/decision.clj` | ns | `softland.store.gate.decision` | wiring |
| 16 | 4 | `src-store/softland/store/module.clj` | ns | `softland.store.module` | wiring |
| 16 | 10 | `src-store/softland/store/door/declaration.clj` | def | `store-keys` | value |
| 16 | 15 | `src-store/softland/store/door/declaration.clj` | def | `shapes` | computation |
| 15 | 0 | `src-store/softland/store/act.clj` | defn | `parse` | computation |
| 15 | 3 | `src-store/softland/store/door/declaration.clj` | ns | `softland.store.door.declaration` | wiring |
| 15 | 13 | `src-store/softland/store/gate/decision.clj` | defn | `standing` | computation |
| 15 | 3 | `src-store/softland/store/record/tables.clj` | ns | `softland.store.record.tables` | wiring |
| 15 | 1 | `src-store/softland/store/door.clj` | ns | `softland.store.door` | wiring |
| 15 | 2 | `src-store/softland/store/module/walk.clj` | ns | `softland.store.module.walk` | wiring |
| 14 | 13 | `src-store/softland/store/gate/first_act.clj` | ns | `softland.store.gate.first-act` | wiring |
| 14 | 13 | `src-store/softland/store/door/declaration.clj` | def | `rules` | computation |
| 14 | 3 | `src-store/softland/store/read_path.clj` | defn | `read-live` | computation |
| 14 | 3 | `src-command/softland/command/main.clj` | ns | `softland.command.main` | wiring |
| 13 | 2 | `src-store/softland/store/module/microbatch_gate.clj` | ns | `softland.store.module.microbatch-gate` | wiring |
| 12 | 1 | `src-store/softland/store/module/door_reads.clj` | ns | `softland.store.module.door-reads` | wiring |

### 6. Every value, computed value and table changed at least once

Counted on parts that were paired (changed). Class is the part's class after the change; a part that moved between classes is marked.

| times changed | docstring only | comments only | code | path | name | class | moved class |
|---|---|---|---|---|---|---|---|
| 18 | 0 | 2 | 16 | `src-store/softland/store/act.clj` | `shapes` | table |  |
| 18 | 1 | 4 | 13 | `src-store/softland/store/door/declaration.clj` | `rule-checks` | table |  |
| 16 | 6 | 0 | 10 | `src-store/softland/store/door/declaration.clj` | `store-keys` | value |  |
| 9 | 4 | 0 | 5 | `src-store/softland/store/read_path.clj` | `max-rounds` | value |  |
| 8 | 8 | 0 | 0 | `src-store/softland/store/gate/first_act.clj` | `system` | value |  |
| 8 | 1 | 0 | 7 | `src-wire/softland/wire/words.clj` | `words` | value |  |
| 7 | 1 | 0 | 6 | `src-store/softland/store/act.clj` | `leaves` | table |  |
| 7 | 1 | 0 | 6 | `src-store/softland/store/read_path/query.clj` | `rule-checks` | table |  |
| 7 | 1 | 0 | 6 | `src-store/softland/store/read_path/query.clj` | `rules` | value |  |
| 6 | 0 | 0 | 6 | `src-command/softland/command/main.clj` | `commands` | table |  |
| 6 | 1 | 0 | 5 | `src-store/softland/store/act.clj` | `rule-checks` | value | table->value |
| 6 | 1 | 0 | 5 | `src-store/softland/store/act.clj` | `rules` | value |  |
| 6 | 6 | 0 | 0 | `src-store/softland/store/door/declaration.clj` | `max-act-bytes` | value |  |
| 6 | 1 | 0 | 5 | `src-store/softland/store/door/words.clj` | `words` | value |  |
| 6 | 2 | 0 | 4 | `src-store/softland/store/read_path/query.clj` | `words` | value |  |
| 6 | 1 | 0 | 5 | `src-store/softland/store/read_path/words.clj` | `words` | value |  |
| 6 | 1 | 0 | 5 | `src-wire/softland/wire/words.clj` | `could-nots` | value |  |
| 5 | 1 | 0 | 4 | `src-runtime/softland/runtime/seam.clj` | `default-numbers` | table |  |
| 5 | 3 | 0 | 2 | `src-store/softland/store/read_path/query.clj` | `default-numbers` | value |  |
| 5 | 1 | 0 | 4 | `src-store/softland/store/read_path/words.clj` | `carried` | value |  |
| 4 | 2 | 0 | 2 | `src-store/softland/store/act.clj` | `nesting` | value | table->value |
| 4 | 4 | 0 | 0 | `src-store/softland/store/act.clj` | `version` | value |  |
| 4 | 2 | 0 | 2 | `src-store/softland/store/door/additions.clj` | `parts-read` | value |  |
| 4 | 2 | 0 | 2 | `src-store/softland/store/door/declaration.clj` | `store-namespace` | value | computation->value, value->computation |
| 4 | 4 | 0 | 0 | `src-store/softland/store/door/declaration.clj` | `time-part` | value |  |
| 4 | 4 | 0 | 0 | `src-store/softland/store/door/words.clj` | `acks` | value |  |
| 4 | 1 | 0 | 3 | `src-store/softland/store/door/words.clj` | `carried` | value |  |
| 4 | 1 | 0 | 3 | `src-store/softland/store/read_path/sources.clj` | `of-word` | table |  |
| 4 | 1 | 0 | 3 | `src-store/softland/store/read_path/words.clj` | `because` | value |  |
| 3 | 1 | 0 | 2 | `src-auth/softland/auth/fit.clj` | `write-forms` | table |  |
| 3 | 3 | 0 | 0 | `src-store/softland/store/act.clj` | `max-depth` | value |  |
| 3 | 1 | 0 | 2 | `src-store/softland/store/door/declaration.clj` | `stray-reasons` | value |  |
| 3 | 2 | 0 | 1 | `src-store/softland/store/door/digest.clj` | `no-part-of-the-act-a-yes-names` | table |  |
| 3 | 2 | 0 | 1 | `src-store/softland/store/read_path/answer.clj` | `of-word` | table |  |
| 2 | 2 | 0 | 0 | `src-auth/softland/auth/client.clj` | `default-timeout-ms` | value |  |
| 2 | 2 | 0 | 0 | `src-runtime/softland/runtime/sign_in.clj` | `name-key` | value |  |
| 2 | 1 | 0 | 1 | `src-store/softland/store/door/additions.clj` | `parts-added` | table |  |
| 2 | 2 | 0 | 0 | `src-store/softland/store/door/declaration.clj` | `max-builds-on` | value |  |
| 2 | 1 | 0 | 1 | `src-store/softland/store/door/declaration.clj` | `max-time` | computed-value |  |
| 2 | 2 | 0 | 0 | `src-store/softland/store/door/declaration.clj` | `permission-keys` | value |  |
| 2 | 2 | 0 | 0 | `src-store/softland/store/door/wait.clj` | `default-numbers` | value |  |
| 2 | 2 | 0 | 0 | `src-store/softland/store/gate/decision.clj` | `max-kept-weight-with-no-standing` | value |  |
| 2 | 2 | 0 | 0 | `src-store/softland/store/gate/first_act.clj` | `base` | value |  |
| 2 | 2 | 0 | 0 | `src-store/softland/store/gate/stamp.clj` | `max-ahead-millis` | value |  |
| 2 | 1 | 0 | 1 | `src-store/softland/store/read_path/query.clj` | `rules-before-the-shape` | value |  |
| 2 | 1 | 0 | 1 | `src-store/softland/store/read_path/words.clj` | `left-out-words` | value |  |
| 2 | 2 | 0 | 0 | `src-store/softland/store/record/rows.clj` | `stamp-zeros` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/client.clj` | `fallback-probe-timeout-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/client.clj` | `not-reached-sentinel` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/client.clj` | `ping-cadence-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/client.clj` | `ping-timeout-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/client.clj` | `proxy-open-timeout-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/client.clj` | `topology-name` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/fit.clj` | `longest-said` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/fit.clj` | `longest-text` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/fit.clj` | `most-said` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/fit.clj` | `time-keys` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/fit.clj` | `write-optionals` | table |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/module.clj` | `source-opts` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/schema.clj` | `does-not-fit` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/schema.clj` | `live-hi` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/schema.clj` | `live-lo` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/schema.clj` | `live-session-hi` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/schema.clj` | `live-session-lo` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/schema.clj` | `live-signin-hi` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/schema.clj` | `live-signin-lo` | value |  |
| 1 | 1 | 0 | 0 | `src-auth/softland/auth/schema.clj` | `max-actor-depth` | value |  |
| 1 | 1 | 0 | 0 | `src-command/softland/command/client.clj` | `connect-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-command/softland/command/main.clj` | `default-url` | value |  |
| 1 | 1 | 0 | 0 | `src-command/softland/command/main.clj` | `paced-wait-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-command/softland/command/main.clj` | `replace-under-ms` | computed-value |  |
| 1 | 1 | 0 | 0 | `src-runtime/softland/runtime/http.clj` | `max-form-bytes` | value |  |
| 1 | 1 | 0 | 0 | `src-runtime/softland/runtime/http.clj` | `referrer-policy` | value |  |
| 1 | 1 | 0 | 0 | `src-runtime/softland/runtime/jetty.clj` | `idle-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-runtime/softland/runtime/jetty.clj` | `ping-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-runtime/softland/runtime/jetty.clj` | `send-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-runtime/softland/runtime/line.clj` | `max-waiting` | value |  |
| 1 | 1 | 0 | 0 | `src-runtime/softland/runtime/seam.clj` | `max-paced-keys` | value |  |
| 1 | 1 | 0 | 0 | `src-runtime/softland/runtime/sign_in.clj` | `ask-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-runtime/softland/runtime/standing.clj` | `not-reached` | value |  |
| 1 | 0 | 0 | 1 | `src-store/softland/store/act.clj` | `act-parts` | computation | value->computation |
| 1 | 0 | 0 | 1 | `src-store/softland/store/act.clj` | `fact-parts` | computation | value->computation |
| 1 | 1 | 0 | 0 | `src-store/softland/store/act.clj` | `max-carried-stamp` | computed-value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/act.clj` | `max-subjects` | value |  |
| 1 | 0 | 0 | 1 | `src-store/softland/store/act.clj` | `reasons` | computation | value->computation |
| 1 | 1 | 0 | 0 | `src-store/softland/store/door/declaration.clj` | `max-based-on` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/door/declaration.clj` | `max-facts` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/door/declaration.clj` | `max-id-text` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/door/declaration.clj` | `max-marked-keys` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/door/declaration.clj` | `max-value-bytes` | value |  |
| 1 | 0 | 0 | 1 | `src-store/softland/store/door/declaration.clj` | `owner-allows` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/door/digest.clj` | `shortest-holder` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/door/text.clj` | `hex-digits` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/door/text.clj` | `max-depth` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/door/wait.clj` | `longest-wait-ms` | computed-value |  |
| 1 | 0 | 0 | 1 | `src-store/softland/store/door/words.clj` | `answers` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/gate/decision.clj` | `max-kept-weight` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/gate/decision.clj` | `owners-key` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/read_path/lanes.clj` | `max-holder-permissions` | value |  |
| 1 | 1 | 0 | 0 | `src-store/softland/store/read_path/query.clj` | `max-lanes-of-one-read` | computed-value |  |
| 1 | 1 | 0 | 0 | `src-wire/softland/wire/credential.clj` | `code-alphabet` | value |  |
| 1 | 1 | 0 | 0 | `src-wire/softland/wire/credential.clj` | `cookie-name` | value |  |
| 1 | 1 | 0 | 0 | `src-wire/softland/wire/credential.clj` | `credential-pattern` | value |  |
| 1 | 1 | 0 | 0 | `src-wire/softland/wire/credential.clj` | `secret-pattern` | value |  |
| 1 | 1 | 0 | 0 | `src-wire/softland/wire/words.clj` | `default-wait-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-wire/softland/wire/words.clj` | `longest-wait-ms` | value |  |
| 1 | 1 | 0 | 0 | `src-wire/softland/wire/words.clj` | `max-acts-of-one-word` | value |  |
| 1 | 1 | 0 | 0 | `src-wire/softland/wire/words.clj` | `max-frame-bytes` | computed-value |  |
| 1 | 1 | 0 | 0 | `src-wire/softland/wire/words.clj` | `max-visitor-frame-bytes` | value |  |
| 1 | 1 | 0 | 0 | `src-wire/softland/wire/words.clj` | `wait-part` | value |  |

Parts that changed class at some change: `act-parts` value->computation (c83eacd3), `fact-parts` value->computation (c83eacd3), `nesting` table->value (fa9b7256), `reasons` value->computation (c83eacd3), `rule-checks` table->value (fa9b7256), `store-namespace` computation->value (3a41c91d), `store-namespace` value->computation (12621884)

### 7. Large commits

The three commits with the most rows: 752feb3c (916 rows), 3a41c91d (437 rows), 7f35472c (365 rows)

#### Every change, without those three commits

| class | stock | changed | added (with file) | removed (with file) | all changes | share | per 100 of stock |
|---|---|---|---|---|---|---|---|
| wiring | 48 | 348 | 73 (59) | 24 (10) | 445 | 11.3% | 927 |
| value | 101 | 120 | 151 (93) | 45 (19) | 316 | 8.0% | 313 |
| computed-value | 4 | 3 | 9 (7) | 5 (2) | 17 | 0.4% | 425 |
| table | 14 | 70 | 17 (9) | 1 (0) | 88 | 2.2% | 629 |
| computation | 1041 | 1290 | 1409 (858) | 344 (151) | 3043 | 77.1% | 292 |
| other | 18 | 12 | 21 (13) | 3 (1) | 36 | 0.9% | 200 |
| **all** | 1226 | 1843 | 1680 | 422 | 3945 | | |

Without those three, changed parts only, what the change was:

| class | changed | docstring only | comments and blank only | code |
|---|---|---|---|---|
| wiring | 348 | 255 (73.3%) | 0 (0.0%) | 93 (26.7%) |
| value | 120 | 48 (40.0%) | 0 (0.0%) | 72 (60.0%) |
| computed-value | 3 | 2 (66.7%) | 0 (0.0%) | 1 (33.3%) |
| table | 70 | 4 (5.7%) | 4 (5.7%) | 62 (88.6%) |
| computation | 1290 | 384 (29.8%) | 2 (0.2%) | 904 (70.1%) |
| other | 12 | 0 (0.0%) | 0 (0.0%) | 12 (100.0%) |
| all | 1843 | 693 (37.6%) | 6 (0.3%) | 1144 (62.1%) |

The three commits with the most changed parts: 752feb3c (916), 9d08cf53 (277), b6c3f5de (95)

#### Changed parts only, without those three commits

| class | stock | share of stock | changed | share of changed | changed per 100 of stock |
|---|---|---|---|---|---|
| wiring | 48 | 3.9% | 319 | 21.1% | 665 |
| value | 101 | 8.2% | 97 | 6.4% | 96 |
| computed-value | 4 | 0.3% | 3 | 0.2% | 75 |
| table | 14 | 1.1% | 63 | 4.2% | 450 |
| computation | 1041 | 84.9% | 1019 | 67.4% | 98 |
| other | 18 | 1.5% | 10 | 0.7% | 56 |
| **all** | 1226 | | 1511 | | |

| class | changed | docstring only | comments and blank only | code |
|---|---|---|---|---|
| wiring | 319 | 233 (73.0%) | 0 (0.0%) | 86 (27.0%) |
| value | 97 | 36 (37.1%) | 0 (0.0%) | 61 (62.9%) |
| computed-value | 3 | 2 (66.7%) | 0 (0.0%) | 1 (33.3%) |
| table | 63 | 3 (4.8%) | 4 (6.3%) | 56 (88.9%) |
| computation | 1019 | 324 (31.8%) | 1 (0.1%) | 694 (68.1%) |
| other | 10 | 0 (0.0%) | 0 (0.0%) | 10 (100.0%) |
| all | 1511 | 598 (39.6%) | 5 (0.3%) | 908 (60.1%) |

Pairs of one removed and one added part in one commit with the same kind and name (a form moved between files, or a file's form removed and added again): 3.

### 8. Bytes a commit touches: files against parts

For each commit taken: the bytes of the scope's files that it changed, each file's text after the commit whole (a file deleted counts 0), and the bytes of the parts (no gap) that it changed or added, their text after. Files added whole are counted apart, with the parts in them. The ratio is parts over files, for the commits that changed at least one file that was there before (ratio 0 when only gaps or removals). It is the least that a writer working at the grain of parts would read against the grain of files **if it knew where to look**, and no more than that lower bound: a writer also reads around what it changes (callers, the namespace, the tests), and that is not counted here.

#### All 96 commits taken

| measure | commits | lower quartile | median | upper quartile | largest |
|---|---|---|---|---|---|
| bytes of files changed (not added) | 90 | 35,984 | 98,694 | 225,770 | 909,908 |
| bytes of parts changed or added in them | 90 | 11,491 | 31,611 | 76,461 | 687,060 |
| ratio, parts over files | 90 | 0.244 | 0.375 | 0.481 | 0.962 |
| bytes of files added whole (commits that add one) | 19 | 10,826 | 38,212 | 83,826 | 296,730 |

Summed over these commits: files 13,183,784 bytes, parts 5,696,156 bytes, ratio of the sums 0.432.

#### Leaving out the three commits with the most bytes of files changed (9d08cf53, 752feb3c, 9a46f81a)

| measure | commits | lower quartile | median | upper quartile | largest |
|---|---|---|---|---|---|
| bytes of files changed (not added) | 87 | 35,004 | 95,066 | 204,636 | 378,117 |
| bytes of parts changed or added in them | 87 | 11,038 | 30,965 | 73,752 | 207,637 |
| ratio, parts over files | 87 | 0.229 | 0.364 | 0.471 | 0.945 |
| bytes of files added whole (commits that add one) | 18 | 9,523 | 39,480 | 88,893 | 296,730 |

Summed over these commits: files 11,170,853 bytes, parts 4,315,770 bytes, ratio of the sums 0.386.

Per commit (files changed in place or moved; files added whole apart):

| commit | date | files | bytes of files | bytes of parts changed or added | ratio | files added | bytes of files added |
|---|---|---|---|---|---|---|---|
| c70bc340 | 2026-10-06 | 0 | 0 | 0 | - | 2 | 62613 |
| c83eacd3 | 2026-10-06 | 1 | 29691 | 25853 | 0.871 | 0 | 0 |
| a2d691df | 2026-10-06 | 2 | 29626 | 2878 | 0.097 | 0 | 0 |
| 616e82fd | 2026-10-06 | 1 | 19890 | 15529 | 0.781 | 0 | 0 |
| 1436bde8 | 2026-10-06 | 1 | 19897 | 3055 | 0.154 | 0 | 0 |
| b0fb4423 | 2026-10-06 | 1 | 19899 | 3057 | 0.154 | 0 | 0 |
| 5a286f8e | 2026-10-06 | 1 | 19988 | 1859 | 0.093 | 0 | 0 |
| 963ca8d0 | 2026-10-07 | 1 | 20290 | 8549 | 0.421 | 0 | 0 |
| 62344619 | 2026-10-07 | 1 | 20403 | 3730 | 0.183 | 0 | 0 |
| ee138e28 | 2026-10-08 | 1 | 22178 | 10498 | 0.473 | 0 | 0 |
| 66f22ca3 | 2026-10-08 | 0 | 0 | 0 | - | 12 | 106289 |
| 3420abcf | 2026-10-08 | 6 | 72680 | 40658 | 0.559 | 2 | 60216 |
| b6646187 | 2026-10-08 | 3 | 48100 | 8119 | 0.169 | 0 | 0 |
| 085bca4a | 2026-10-08 | 15 | 202949 | 70886 | 0.349 | 0 | 0 |
| 741dc21b | 2026-10-09 | 3 | 34441 | 8717 | 0.253 | 0 | 0 |
| 456245f9 | 2026-10-09 | 1 | 23446 | 1750 | 0.075 | 0 | 0 |
| c296a459 | 2026-10-09 | 11 | 183537 | 127139 | 0.693 | 0 | 0 |
| f33177cb | 2026-10-10 | 6 | 84666 | 24150 | 0.285 | 4 | 93960 |
| 30f9859f | 2026-10-10 | 4 | 99739 | 41991 | 0.421 | 0 | 0 |
| 371c6d2f | 2026-10-12 | 14 | 278773 | 186884 | 0.670 | 0 | 0 |
| fd92e6e9 | 2026-10-12 | 9 | 206323 | 78497 | 0.380 | 1 | 5303 |
| 16ced230 | 2026-10-12 | 1 | 49047 | 7509 | 0.153 | 6 | 168133 |
| 96f7034d | 2026-10-12 | 9 | 281767 | 114957 | 0.408 | 0 | 0 |
| 9541425f | 2026-10-12 | 6 | 196286 | 47596 | 0.242 | 0 | 0 |
| 0d9ed0a6 | 2026-10-13 | 18 | 340859 | 207637 | 0.609 | 1 | 2697 |
| f83a4e93 | 2026-10-13 | 4 | 131025 | 76124 | 0.581 | 3 | 40749 |
| 8fb2b682 | 2026-10-13 | 12 | 302358 | 97950 | 0.324 | 0 | 0 |
| c7aa8fc9 | 2026-10-14 | 1 | 10049 | 9500 | 0.945 | 0 | 0 |
| 0d76f1c9 | 2026-10-14 | 19 | 347136 | 163031 | 0.470 | 0 | 0 |
| 9a46f81a | 2026-10-14 | 20 | 388693 | 179586 | 0.462 | 1 | 21766 |
| 0d24b03e | 2026-10-14 | 9 | 164441 | 67919 | 0.413 | 0 | 0 |
| d3c50994 | 2026-10-14 | 2 | 53818 | 16062 | 0.298 | 0 | 0 |
| 0e6182b9 | 2026-10-14 | 11 | 247931 | 90188 | 0.364 | 0 | 0 |
| 12621884 | 2026-10-15 | 10 | 342367 | 170563 | 0.498 | 1 | 6047 |
| 2af6e6d6 | 2026-10-15 | 6 | 216325 | 71529 | 0.331 | 0 | 0 |
| 7f35472c | 2026-10-15 | 0 | 0 | 0 | - | 15 | 296730 |
| 3a41c91d | 2026-10-16 | 26 | 300636 | 128963 | 0.429 | 0 | 0 |
| 8ba0da10 | 2026-11-18 | 4 | 117269 | 58278 | 0.497 | 2 | 18716 |
| 3873f78b | 2026-11-19 | 6 | 100265 | 41298 | 0.412 | 0 | 0 |
| c4f03d4b | 2026-11-19 | 3 | 74737 | 12383 | 0.166 | 0 | 0 |
| 629e70b3 | 2026-11-19 | 3 | 73235 | 10881 | 0.149 | 0 | 0 |
| d03a03cb | 2026-11-21 | 0 | 0 | 0 | - | 4 | 38212 |
| 2882b55b | 2026-11-21 | 8 | 286031 | 110656 | 0.387 | 1 | 6087 |
| 34fdab0e | 2026-11-21 | 10 | 254246 | 130760 | 0.514 | 0 | 0 |
| 3544d026 | 2026-11-21 | 6 | 237038 | 50904 | 0.215 | 0 | 0 |
| f2ff04ca | 2026-11-22 | 0 | 0 | 0 | - | 11 | 183309 |
| d8ee975c | 2026-11-22 | 2 | 63515 | 19843 | 0.312 | 0 | 0 |
| 35aef211 | 2026-11-22 | 5 | 126430 | 44352 | 0.351 | 0 | 0 |
| 755b7b6e | 2026-11-22 | 4 | 129723 | 35122 | 0.271 | 0 | 0 |
| f7163f93 | 2026-11-22 | 5 | 134561 | 24180 | 0.180 | 0 | 0 |
| 374468ee | 2026-11-22 | 0 | 0 | 0 | - | 4 | 73691 |
| 25d3b5be | 2026-11-22 | 3 | 85319 | 37178 | 0.436 | 0 | 0 |
| 23eb936d | 2026-11-22 | 3 | 97650 | 32192 | 0.330 | 0 | 0 |
| 79f63722 | 2026-11-22 | 1 | 31488 | 23631 | 0.750 | 0 | 0 |
| 27d883a3 | 2026-11-22 | 4 | 172704 | 74689 | 0.432 | 0 | 0 |
| d3290f37 | 2026-11-22 | 8 | 228919 | 110609 | 0.483 | 0 | 0 |
| 7f1242f3 | 2026-11-22 | 11 | 246250 | 136431 | 0.554 | 1 | 8220 |
| 2eff35ef | 2026-11-22 | 6 | 168428 | 72781 | 0.432 | 1 | 26294 |
| 5e9eca8d | 2026-11-22 | 8 | 304991 | 76573 | 0.251 | 0 | 0 |
| 42e4e786 | 2026-11-23 | 3 | 117659 | 50247 | 0.427 | 0 | 0 |
| 444e391c | 2026-11-23 | 1 | 33138 | 11194 | 0.338 | 0 | 0 |
| ce2b1447 | 2026-11-23 | 1 | 28275 | 21635 | 0.765 | 0 | 0 |
| 9d3a9678 | 2026-11-23 | 3 | 77561 | 31030 | 0.400 | 0 | 0 |
| 736ad947 | 2026-11-23 | 4 | 129331 | 70277 | 0.543 | 0 | 0 |
| c1b5554f | 2026-11-23 | 2 | 92690 | 30965 | 0.334 | 0 | 0 |
| bea366f8 | 2026-11-23 | 1 | 41052 | 1324 | 0.032 | 0 | 0 |
| a3941d66 | 2026-11-23 | 1 | 9303 | 1899 | 0.204 | 0 | 0 |
| 68ba4e07 | 2026-11-23 | 2 | 94243 | 9105 | 0.097 | 0 | 0 |
| dc9142ff | 2026-11-23 | 2 | 95066 | 4061 | 0.043 | 0 | 0 |
| 9d08cf53 | 2026-11-25 | 36 | 909908 | 513740 | 0.565 | 0 | 0 |
| 752feb3c | 2026-11-25 | 46 | 714330 | 687060 | 0.962 | 0 | 0 |
| b0050076 | 2026-11-25 | 18 | 301815 | 57282 | 0.190 | 0 | 0 |
| ca33cd09 | 2026-11-27 | 2 | 38644 | 14281 | 0.370 | 0 | 0 |
| fa9b7256 | 2026-11-27 | 8 | 150898 | 99022 | 0.656 | 2 | 13432 |
| 7f75eee5 | 2026-11-28 | 16 | 281634 | 140972 | 0.501 | 0 | 0 |
| 06a4fb66 | 2026-11-28 | 6 | 120442 | 42685 | 0.354 | 0 | 0 |
| e7f1f6c9 | 2026-11-28 | 3 | 90846 | 28977 | 0.319 | 0 | 0 |
| d03bd09c | 2026-11-28 | 2 | 35487 | 6822 | 0.192 | 0 | 0 |
| 90cea545 | 2026-11-28 | 1 | 46497 | 5331 | 0.115 | 0 | 0 |
| 27ae8327 | 2026-11-28 | 1 | 16549 | 5319 | 0.321 | 0 | 0 |
| d1e90878 | 2026-11-28 | 4 | 68097 | 16842 | 0.247 | 0 | 0 |
| d7357045 | 2026-11-28 | 3 | 77732 | 13491 | 0.174 | 0 | 0 |
| e74375e0 | 2026-11-28 | 1 | 13134 | 5624 | 0.428 | 0 | 0 |
| b07443f1 | 2026-11-28 | 2 | 33466 | 13007 | 0.389 | 0 | 0 |
| 67244602 | 2026-11-28 | 1 | 31371 | 18584 | 0.592 | 0 | 0 |
| 3ea0316f | 2026-11-28 | 1 | 34520 | 14869 | 0.431 | 0 | 0 |
| b6c3f5de | 2026-11-28 | 13 | 338934 | 177770 | 0.524 | 0 | 0 |
| c49e28a0 | 2026-11-28 | 7 | 251616 | 47952 | 0.191 | 0 | 0 |
| e2409d97 | 2026-11-28 | 18 | 378117 | 80782 | 0.214 | 0 | 0 |
| 9d556d90 | 2026-11-29 | 1 | 37477 | 15945 | 0.425 | 0 | 0 |
| a9bd858b | 2026-11-29 | 1 | 15247 | 9132 | 0.599 | 0 | 0 |
| e6f756ae | 2026-12-02 | 5 | 108652 | 30778 | 0.283 | 0 | 0 |
| a0040f4f | 2026-12-02 | 4 | 109723 | 30711 | 0.280 | 0 | 0 |
| 4f4c5fc6 | 2026-12-02 | 1 | 46967 | 20582 | 0.438 | 0 | 0 |
| 8c9cf57d | 2026-12-02 | 15 | 316038 | 78389 | 0.248 | 0 | 0 |
| 71881418 | 2026-12-02 | 4 | 155272 | 72816 | 0.469 | 0 | 0 |

Gaps (between forms): over all 650 file changes, comment bytes in gaps summed before 199,415, after 214,453; 108 file changes moved the comment bytes in their gaps. Per file and commit in `gaps.edn`.

## What a reader must know to doubt these numbers (judgment)

- **One merge commit decides the docstring share.** `752feb3c`
  (2026-11-25, "Merge pull request #38") holds 916 changed parts, 895 of them
  docstring only: 56% of all docstring-only changes in the history. With it,
  57.3% of changed parts are docstring only; without the three largest
  commits, 37.6–39.6%, and code is 60–62%. Read the "without" tables as the
  everyday rate, and the merge as one sweep of prose across the store.
- **Merges flatten branches.** Seven merges are held against their first
  parent, so a part changed on a branch five times counts once. Counts of
  "changed" are a floor of the edits made, not the edits.
- **Renames are not matched.** A renamed part is one removed and one added.
  In one commit, pairs of removed and added of one kind with equal code (name,
  docstring, comments, blank taken out): **13** (4 `ns` forms in `085bca4a`,
  where files moved without git finding the move; 9 defs and records, among
  them `max-value-bytes`, `longest-wait-ms`, `max-kept`, `max-paced-keys`,
  `max-lanes-of-one-read`). Pairs of same kind and name removed in one file
  and added in another in one commit: **3**. So renames move few counts;
  a rename with a changed body is not found at all.
- **A part is counted once per commit, whatever its size.** A one-character
  change to a 6 KB table and a rewrite of a function weigh the same. The
  `ns` form holds the namespace's docstring, so "wiring" changes are mostly
  prose (74.7% docstring only).
- **Small classes are small numbers.** Computed values are 4 in the stock
  and 23 changes; tables 14 and 135. "Per 100 of stock" divides history by
  the stock of one day: a class that grew or shrank (many values were added
  and removed with files in October) is not measured against what it was.
- **Two months of one repository,** mostly one writer's sessions with agents,
  in a period of building a store from nothing (October adds and removes
  whole files; November changes in place). It says nothing about a mature
  code base, nor about other people's.
- The class rule is pass E's, and inherits its judgments (a regex is a
  value; `words` of the wire is a value, not a table).

## What I judge it says (judgment, not printed by a run)

- Against the stock, **tables change at three to five times the rate of
  computation** per part (changed parts per 100 of stock: 607 against 200;
  without the three largest commits, 450 against 98), and **their changes are
  code** (75–89%), not prose. `act/shapes` and `declaration/rule-checks`
  are the third and fourth most-changed parts of the whole history (18
  each, 16 and 13 of them code).
- **Values change at about the rate of computation** per part (203 vs 200;
  96 vs 98 without the three largest), and most of their changes after the
  sweep are code (the value itself), concentrated in a few: `store-keys`
  (16), `max-rounds` (9), the `words` maps, the query's `rules`. The plain
  numbers (`max-facts`, the timeouts) changed only their docstrings, once.
- Values, computed values and tables together are 9.7% of the stock of
  forms (119 of 1,226, wiring and other in the count) and **11.4% of all
  changes** (10.6% of changed parts): about their share. Computation takes 78% of all
  changes and 74% of changed parts; with three commits out, 77% and 67%.
- **`ns` forms change most per part** (840 per 100), mostly their prose:
  the namespace docstring is where the writing lands.

## 9. What each grain would write into an append-only store (asked after the result)

Made again with (from the repository root, same classpath, `-Xmx2g`):
`clojure -Sdeps '<as above>' -M:x1 -m x1.b4.written`. It writes
`written.edn` (one row per commit, and the sums below).

This is the text that each grain would write into an append-only store that
keeps a value whole, for this history. It is counted from the texts and
nothing was sent. Keys, ids and the parts of the acts themselves are not in
it. For each commit, over the Clojure files of the scope that it changed in
place or moved (files added whole are counted apart, below), the grains are:

- **diff:** the bytes of the lines git adds (`git diff -U0 --no-color -M`,
  lines that begin with `+` and not `+++`, without the sign, each counted
  with its newline);
- **whole files** (cut A): each changed file's text after, whole (a deleted
  file counts 0);
- **parts** (cut B): the text after of each part changed or added, gaps too.
  A gap is paired by the key of the form before it (or the file's start);
- **parts, docstring apart:** for a changed form, the docstring's bytes if
  the docstring's text differs, plus the rest of the form's bytes if the rest
  differs (the section-3 test). An added form counts whole. Gaps are counted
  as in "parts".

A grain of one line per place would write exactly what the diff writes: its
ratio is 1 by definition, so it is left out of the table.

### What the run printed

"Largest three" means the three commits with the most diff bytes: `371c6d2f`,
`752feb3c` and `9d08cf53`. Medians and median ratios are over the commits
with at least one added line: 90 of the 90 commits that changed a file that
was there before.

| grain | sum, bytes | ratio of sums to diff | median per commit | median of per-commit ratios | sum without largest three | ratio of sums, without | median ratio, without |
|---|---|---|---|---|---|---|---|
| diff | 1,614,365 | 1.00 | 8,734 | 1.00 | 1,214,750 | 1.00 | 1.00 |
| whole files | 13,183,784 | 8.17 | 98,695 | 10.41 | 11,280,773 | 9.29 | 10.45 |
| parts (with gaps) | 5,717,843 | 3.54 | 31,977 | 4.11 | 4,327,574 | 3.56 | 4.14 |
| parts, docstring apart | 4,910,109 | 3.04 | 29,970 | 3.65 | 3,965,194 | 3.26 | 3.66 |

**Files added whole**, counted apart: 74 files in 19 commits, 1,232,464
bytes. Their diff equals their whole text byte for byte, so every grain
writes the same for them. This also checks the diff count.

**Against the size of the scope at the subject** (the Clojure of kept
source at `26937a0e`: 836,406 bytes), this is arithmetic and was not printed
by a run. Over the history, each grain wrote this many times the scope's own
size:

| grain | without added files | with added files |
|---|---|---|
| diff | 1.93× | 3.40× |
| whole files | 15.76× | 17.24× |
| parts | 6.84× | 8.31× |
| parts, docstring apart | 5.87× | 7.34× |

Read in my source, and judged: parts (with gaps) sum to 5,717,843 bytes,
against 5,696,156 for forms alone in section 8. So changed gaps add only
about 22 KB. Taking the docstring apart saves 14% of the parts' bytes over
the history, and 7% at the median commit. The merge `752feb3c` is one of the
largest three, and that is where most of the docstring-only changes are.
None of this counts the growth that an index or the store's own facts would
add.

## 10. This repository's own merges (asked after the result; git alone)

Made again with: `clojure -Sdeps '<as above>' -M:x1 -m x1.b4.merges`, which
writes `merges.edn`. The code is `src/x1/b4/merges.clj`. It pairs parts with
the same cutter and pairing as sections 2 to 7. The merge is made again with
`git merge-tree --write-tree --name-only <first parent> <second parent>`.
The trees it writes go into an object directory in my scratch, with the
repository's objects read as alternates, so nothing is written to the
repository. Scope: every `.clj`, `.cljc`, `.cljs` and `.edn` file of the
repository.

### What the run printed

- **Merges in the fetched history:** 9 in all (`git rev-list --merges --all`),
  every one with two parents. All are dated 25 to 28 November. 8 are on the
  first-parent line of the subject. The ninth, `cc7c1b1c`, is a merge made
  on a branch before that branch came in.
- **Both sides changed a Clojure/EDN file since the merge base:** 1 of the 9.
  It is `cc7c1b1c` (2026-11-28, "Merge program-sign-in-2026-11-28 into
  act-form-2026-11-28"; base `de68997d`). Side a changed 44 such files and
  side b changed 39; **9 files** were changed on both sides. In 6 of the
  other 8 merges, one side changed no Clojure. In `fa9b7256` (20 and 22
  files) and `06a4fb66` (24 and 9), the two sides changed no file in common.

The 9 files, each with its case:

| file | case | also | parts both changed: what a / what b |
|---|---|---|---|
| `src-command/softland/command/main.clj` | 1 different parts | | — |
| `src-runtime/softland/runtime/seam.clj` | 1 different parts | | — |
| `src-runtime/softland/runtime/sign_in.clj` | 2 same part | 4 | `setup!`: code / code |
| `src-wire/softland/wire/words.clj` | 2 same part | | `ns` form: docstring only / docstring only |
| `test-runtime/softland/runtime/checks.clj` | 2 same part | | `run!`: code / code |
| `test-runtime/softland/runtime/command_pure_proof.clj` | 2 same part | | `ns` form: code / code |
| `test-runtime/softland/runtime/pure_proof.clj` | 2 same part | 3, 4 | `-main`: code / code; `ns` form: code / code |
| `test-runtime/softland/runtime/two_lines_proof.clj` | 2 same part | 4 | `run-checks!`: code / code |
| `test-wire/softland/wire/pure_proof.clj` | 2 same part | | `words-checks`: code / code |

- **Counts by case** (each file under its first case, in the order 2, 3, 4,
  1): case 1 in 2 files, case 2 in 7, case 3 in 0, case 4 in 0. Counted as
  flags, a file can carry several: case 2 in 7 files, case 3 in 1, case 4
  in 3, and both sides touched forms in all 9.
- **Parts that both sides changed:** 8. In 7 of them both changes were code;
  in 1 (the wire's `ns` form) both were docstring only. No part was removed
  on one side and changed on the other.
- **git, merging again:** it **stopped** (exit 1), with content conflicts
  in 3 files. Two are Clojure, `test-runtime/softland/runtime/command_pure_proof.clj`
  and `test-runtime/softland/runtime/pure_proof.clj`; the third is
  `test-runtime/softland/runtime/README.md`. It **merged the other 7
  Clojure files cleanly**: both files of case 1, and 5 of the 7 files of
  case 2 (`sign_in.clj`, `words.clj`, `checks.clj`, `two_lines_proof.clj`,
  the wire's `pure_proof.clj`), where the two sides changed different lines
  of the same form.

### How the cases are decided (my rule, judgment)

The rule is applied per file, against the base's forms in their order:

- **case 2:** a base form that both sides changed or removed, or a form of
  one kind and name that both sides added;
- **case 3:** both sides added a form after the same base form, or both
  added one at the start;
- **case 4:** the two sides touched base forms next to each other, or one
  side added a form right next to a base form that the other side changed;
- **case 1:** both sides touched forms and none of the above holds.

Gaps are left out of the cases (whether a side changed them is in
`merges.edn`). The case-3 and case-4 tests look at forms only.

### What I judge it says

There is only one merge with Clojure changed on both sides, so this is an
example and not a rate. In it, a store that pairs by part would have found
the same part written by both sides in 7 of 9 files: 8 parts, 7 of them
code. git, working by lines, merged 5 of those 7 files with no word. It
stopped on 2, the files where both sides changed the `ns` form's requires
or `-main`. At the grain of parts, two writers of one form are a conflict
more often than at the grain of lines. Whether the line merges that git made
without a word were right is not checked here.
