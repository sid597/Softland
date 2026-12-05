# Pass E: the sort, and the three cases

## Part 1: the sort (no store) — done

Every top-level form of "kept source" (`src-store`, `src-auth`, `src-wire`,
`src-runtime`, `src-command` at `26937a0e`, read with `git show`), cut by
`x1.cut.clojure/parts`, put in one class by `x1.b2.sort` on rewrite-clj's
nodes (no form is read into values). Made again with (from the repository
root; classpath of `bin/x1` plus clj-kondo):

```sh
clojure -Sdeps '{:aliases {:x1 {:replace-paths ["src-store" "src-wire" "src-command" "test-runtime" "src/proposal/code-in-softland-2026-12-05/src"] :replace-deps {org.clojure/clojure {:mvn/version "1.12.4"} rewrite-clj/rewrite-clj {:mvn/version "1.1.47"}} :jvm-opts ["-Xmx3g"]}}}' -M:x1 -m x1.b2.sort
```

Files: `sort.edn` (one row per form: path, name, kind, class, bytes,
docstring bytes, flags, row), `summary.edn` (by tree and in all, with the
gaps' comment and blank bytes), `data-forms.edn` (the values, computed
values and tables). Bytes are UTF-8 bytes of the part's text.

### What the run printed

Each cell of a class is forms / bytes. "prose" is the gaps between forms;
"comment" the bytes of `;` comments inside them; "docstrings" the bytes of
the docstrings of forms (counted inside the forms' bytes too).

| tree | files | forms | bytes | wiring | value | computed value | table | computation | other | prose | comment | docstrings |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| src-auth | 4 | 297 | 138,897 | 4 / 7,678 | 24 / 1,550 | 0 / 0 | 2 / 1,559 | 267 / 122,439 | 0 / 0 | 5,671 | 5,095 | 22,851 |
| src-command | 2 | 98 | 65,643 | 2 / 8,660 | 3 / 113 | 1 / 54 | 1 / 6,188 | 90 / 49,759 | 1 / 24 | 845 | 643 | 19,394 |
| src-runtime | 9 | 214 | 178,667 | 9 / 25,777 | 13 / 2,067 | 0 / 0 | 1 / 2,588 | 185 / 145,032 | 6 / 1,342 | 1,861 | 1,424 | 54,882 |
| src-store | 29 | 564 | 418,572 | 29 / 64,727 | 49 / 27,602 | 2 / 342 | 10 / 11,114 | 463 / 305,151 | 11 / 899 | 8,737 | 7,567 | 186,897 |
| src-wire | 4 | 53 | 34,627 | 4 / 7,887 | 12 / 8,549 | 1 / 411 | 0 / 0 | 36 / 17,365 | 0 / 0 | 415 | 309 | 12,126 |
| **all** | **48** | **1,226** | **836,406** | 48 / 114,729 | 101 / 39,881 | 4 / 807 | 14 / 21,449 | 1,041 / 639,746 | 18 / 2,265 | 17,529 | 15,038 | 296,150 |

Shares, worked from that table (arithmetic, not a run):

- Of the 1,160 definitions (forms that define something, `ns` and "other"
  left out): values 101 (8.7%), computed values 4 (0.3%), tables 14 (1.2%):
  **10.3% values and tables**; computation 1,041 (**89.7%**).
- By bytes, of all 836,406: computation with its docstrings 76.5%; wiring
  13.7% (its `ns` docstrings alone are 94,361 bytes); values, computed values
  and tables 7.3%; prose between forms 2.1%. Of the bytes of definitions
  only: computation 91.1%.
- Docstrings are 296,150 bytes, **35.4% of all the bytes** of kept source;
  inside computation they are 175,706 of 639,746 (27.5%). Computation
  without its docstrings is 464,040 bytes, 55.5% of the whole.
- Guess 5 (10-20% values and tables by count, 70%+ computation; computation
  with docstrings over 85% by bytes): the count holds at the low edge
  (10.3%, 89.7%); the bytes do not hold over the whole (76.5%) because
  wiring is 13.7%; over definitions alone it holds (91.1%).

Flags: `:no-store-form` on four values that are regexes (`act/party-pattern`,
`act/token-pattern`, `credential/credential-pattern`,
`credential/secret-pattern`): the store has no value for a regex.

### Read in source, and judged

- The rule as applied (judgment where the brief left room): `def` and
  `defonce` only are looked at for value/table; the value node is the last
  child when there are two after the name (the first a text, the docstring);
  metadata is passed over; a quoted collection of plain things is a value; a
  quoted collection holding symbols would be a table flagged
  `:quoted-symbols` (none occurred); `(def x)` with no value is computation,
  flagged `:no-value` (none occurred). A form whose head begins `def`
  other than these, or any named form, is computation; a form with no name,
  and `declare`, is other (the 18 are `declare` and `alter-meta!`).
- Docstrings counted: the text right after the name of `ns`, `defn`-likes,
  `defmulti`, `defprotocol`; for `def`, the text before the value. Docstrings
  of protocol methods and `^{:doc}` metadata are not counted.
- The wire's `words` (`src-wire/softland/wire/words.clj`) sorts as a
  **value**, not a table: written-out data with no symbol and no call. The
  tables with code are the command line's `commands`, both `rule-checks`,
  `act/shapes` and `act/leaves`, the read path's `of-word` pair, `auth/fit`'s
  `write-forms`, the runtime's `default-numbers`, and five small ones.

### The full list of values, computed values and tables (119)

### computed-value

| file | name | bytes | flags |
|---|---|---|---|
| `src-command/softland/command/main.clj` | `replace-under-ms` | 54 |  |
| `src-store/softland/store/door/wait.clj` | `longest-wait-ms` | 216 |  |
| `src-store/softland/store/read_path/query.clj` | `max-lanes-of-one-read` | 126 |  |
| `src-wire/softland/wire/words.clj` | `max-frame-bytes` | 411 |  |

### table

| file | name | bytes | flags |
|---|---|---|---|
| `src-auth/softland/auth/fit.clj` | `write-forms` | 1486 |  |
| `src-auth/softland/auth/fit.clj` | `write-optionals` | 73 |  |
| `src-command/softland/command/main.clj` | `commands` | 6188 |  |
| `src-runtime/softland/runtime/seam.clj` | `default-numbers` | 2588 |  |
| `src-store/softland/store/act.clj` | `leaves` | 654 |  |
| `src-store/softland/store/act.clj` | `shapes` | 2554 |  |
| `src-store/softland/store/door/additions.clj` | `parts-added` | 116 |  |
| `src-store/softland/store/door/declaration.clj` | `rule-checks` | 2711 |  |
| `src-store/softland/store/door/digest.clj` | `no-part-of-the-act-a-yes-names` | 239 |  |
| `src-store/softland/store/door/weight.clj` | `primitive-widths` | 294 |  |
| `src-store/softland/store/read_path/answer.clj` | `of-word` | 800 |  |
| `src-store/softland/store/read_path/query.clj` | `rule-checks` | 2528 |  |
| `src-store/softland/store/read_path/sources.clj` | `of-word` | 1066 |  |
| `src-store/softland/store/record/in_memory.clj` | `empty-record` | 152 |  |

### value

| file | name | bytes | flags |
|---|---|---|---|
| `src-auth/softland/auth/client.clj` | `default-timeout-ms` | 42 |  |
| `src-auth/softland/auth/client.clj` | `fallback-probe-timeout-ms` | 72 |  |
| `src-auth/softland/auth/client.clj` | `not-reached-sentinel` | 72 |  |
| `src-auth/softland/auth/client.clj` | `ping-cadence-ms` | 38 |  |
| `src-auth/softland/auth/client.clj` | `ping-timeout-ms` | 62 |  |
| `src-auth/softland/auth/client.clj` | `proxy-open-timeout-ms` | 44 |  |
| `src-auth/softland/auth/client.clj` | `topology-name` | 100 |  |
| `src-auth/softland/auth/fit.clj` | `longest-said` | 87 |  |
| `src-auth/softland/auth/fit.clj` | `longest-text` | 95 |  |
| `src-auth/softland/auth/fit.clj` | `most-said` | 60 |  |
| `src-auth/softland/auth/fit.clj` | `time-keys` | 62 |  |
| `src-auth/softland/auth/module.clj` | `source-opts` | 77 |  |
| `src-auth/softland/auth/schema.clj` | `does-not-fit` | 49 |  |
| `src-auth/softland/auth/schema.clj` | `live-hi` | 96 |  |
| `src-auth/softland/auth/schema.clj` | `live-lo` | 18 |  |
| `src-auth/softland/auth/schema.clj` | `live-session-hi` | 28 |  |
| `src-auth/softland/auth/schema.clj` | `live-session-lo` | 28 |  |
| `src-auth/softland/auth/schema.clj` | `live-signin-hi` | 27 |  |
| `src-auth/softland/auth/schema.clj` | `live-signin-lo` | 27 |  |
| `src-auth/softland/auth/schema.clj` | `live-things-hi` | 27 |  |
| `src-auth/softland/auth/schema.clj` | `live-things-lo` | 104 |  |
| `src-auth/softland/auth/schema.clj` | `lk-ends` | 88 |  |
| `src-auth/softland/auth/schema.clj` | `max-actor-depth` | 102 |  |
| `src-auth/softland/auth/schema.clj` | `no-live` | 145 |  |
| `src-command/softland/command/client.clj` | `connect-ms` | 34 |  |
| `src-command/softland/command/main.clj` | `default-url` | 43 |  |
| `src-command/softland/command/main.clj` | `paced-wait-ms` | 36 |  |
| `src-runtime/softland/runtime/google.clj` | `issuers` | 139 |  |
| `src-runtime/softland/runtime/google.clj` | `keys-url` | 122 |  |
| `src-runtime/softland/runtime/http.clj` | `max-form-bytes` | 151 |  |
| `src-runtime/softland/runtime/http.clj` | `referrer-policy` | 426 |  |
| `src-runtime/softland/runtime/jetty.clj` | `idle-ms` | 118 |  |
| `src-runtime/softland/runtime/jetty.clj` | `ping-ms` | 86 |  |
| `src-runtime/softland/runtime/jetty.clj` | `send-ms` | 151 |  |
| `src-runtime/softland/runtime/line.clj` | `max-waiting` | 70 |  |
| `src-runtime/softland/runtime/seam.clj` | `max-paced-keys` | 304 |  |
| `src-runtime/softland/runtime/sign_in.clj` | `answer-wait-ms` | 103 |  |
| `src-runtime/softland/runtime/sign_in.clj` | `ask-ms` | 94 |  |
| `src-runtime/softland/runtime/sign_in.clj` | `name-key` | 125 |  |
| `src-runtime/softland/runtime/standing.clj` | `not-reached` | 178 |  |
| `src-store/softland/store/act.clj` | `everyone` | 168 |  |
| `src-store/softland/store/act.clj` | `max-depth` | 68 |  |
| `src-store/softland/store/act.clj` | `nesting` | 236 |  |
| `src-store/softland/store/act.clj` | `party-pattern` | 148 | #{:no-store-form} |
| `src-store/softland/store/act.clj` | `rule-checks` | 128 |  |
| `src-store/softland/store/act.clj` | `rules` | 294 |  |
| `src-store/softland/store/act.clj` | `token-pattern` | 184 | #{:no-store-form} |
| `src-store/softland/store/act.clj` | `version` | 94 |  |
| `src-store/softland/store/door/additions.clj` | `parts-read` | 163 |  |
| `src-store/softland/store/door/declaration.clj` | `max-act-bytes` | 1024 |  |
| `src-store/softland/store/door/declaration.clj` | `max-based-on` | 25 |  |
| `src-store/softland/store/door/declaration.clj` | `max-builds-on` | 128 |  |
| `src-store/softland/store/door/declaration.clj` | `max-facts` | 67 |  |
| `src-store/softland/store/door/declaration.clj` | `max-id-text` | 259 |  |
| `src-store/softland/store/door/declaration.clj` | `max-marked-keys` | 249 |  |
| `src-store/softland/store/door/declaration.clj` | `max-value-bytes` | 254 |  |
| `src-store/softland/store/door/declaration.clj` | `owner-allows` | 353 |  |
| `src-store/softland/store/door/declaration.clj` | `permission-key` | 49 |  |
| `src-store/softland/store/door/declaration.clj` | `store-keys` | 3272 |  |
| `src-store/softland/store/door/declaration.clj` | `store-namespace` | 309 |  |
| `src-store/softland/store/door/declaration.clj` | `stray-reasons` | 306 |  |
| `src-store/softland/store/door/declaration.clj` | `time-part` | 560 |  |
| `src-store/softland/store/door/text.clj` | `hex-digits` | 47 |  |
| `src-store/softland/store/door/text.clj` | `max-depth` | 279 |  |
| `src-store/softland/store/door/wait.clj` | `default-numbers` | 514 |  |
| `src-store/softland/store/door/words.clj` | `acks` | 594 |  |
| `src-store/softland/store/door/words.clj` | `answers` | 806 |  |
| `src-store/softland/store/door/words.clj` | `carried` | 679 |  |
| `src-store/softland/store/door/words.clj` | `words` | 1933 |  |
| `src-store/softland/store/gate/chain.clj` | `max-lent-depth` | 364 |  |
| `src-store/softland/store/gate/decision.clj` | `max-kept-weight` | 388 |  |
| `src-store/softland/store/gate/decision.clj` | `max-kept-weight-with-no-standing` | 292 |  |
| `src-store/softland/store/gate/decision.clj` | `owners-key` | 386 |  |
| `src-store/softland/store/gate/first_act.clj` | `base` | 64 |  |
| `src-store/softland/store/gate/first_act.clj` | `lend-rights` | 196 |  |
| `src-store/softland/store/gate/first_act.clj` | `settings-at-making` | 232 |  |
| `src-store/softland/store/gate/first_act.clj` | `system` | 207 |  |
| `src-store/softland/store/read_path.clj` | `max-rounds` | 161 |  |
| `src-store/softland/store/read_path/answer.clj` | `no-fact-given` | 625 |  |
| `src-store/softland/store/read_path/lanes.clj` | `max-holder-permissions` | 309 |  |
| `src-store/softland/store/read_path/query.clj` | `default-numbers` | 3115 |  |
| `src-store/softland/store/read_path/query.clj` | `rules` | 1317 |  |
| `src-store/softland/store/read_path/query.clj` | `rules-before-the-shape` | 199 |  |
| `src-store/softland/store/read_path/query.clj` | `words` | 1290 |  |
| `src-store/softland/store/read_path/words.clj` | `because` | 1181 |  |
| `src-store/softland/store/read_path/words.clj` | `carried` | 973 |  |
| `src-store/softland/store/read_path/words.clj` | `left-out-words` | 232 |  |
| `src-store/softland/store/read_path/words.clj` | `words` | 2504 |  |
| `src-store/softland/store/record/rows.clj` | `stamp-zeros` | 377 |  |
| `src-wire/softland/wire/credential.clj` | `code-alphabet` | 65 |  |
| `src-wire/softland/wire/credential.clj` | `cookie-name` | 38 |  |
| `src-wire/softland/wire/credential.clj` | `credential-pattern` | 191 | #{:no-store-form} |
| `src-wire/softland/wire/credential.clj` | `secret-pattern` | 53 | #{:no-store-form} |
| `src-wire/softland/wire/words.clj` | `could-nots` | 2936 |  |
| `src-wire/softland/wire/words.clj` | `default-wait-ms` | 102 |  |
| `src-wire/softland/wire/words.clj` | `longest-wait-ms` | 160 |  |
| `src-wire/softland/wire/words.clj` | `max-acts-of-one-word` | 78 |  |
| `src-wire/softland/wire/words.clj` | `max-text` | 163 |  |
| `src-wire/softland/wire/words.clj` | `max-visitor-frame-bytes` | 179 |  |
| `src-wire/softland/wire/words.clj` | `wait-part` | 96 |  |
| `src-wire/softland/wire/words.clj` | `words` | 4488 |  |

## Part 2: the three cases (the store) — done

Run 20:29-20:59 UTC on the runtime of port 8600, in pass D's lanes: facts
in a lane `model` (`bbb779db-…`, builds on `base`, marks `:model/makes
:store-key/of :command/of :limit/name`); the made text written into `work`
as an act naming in `:based-on` every fact the maker read (fact id and
stamp, as the read gave them); then the tree through `[work base]`, and the
four pure proofs. Program `src/x1/b2/cases.clj`; each case is
`clojure -Sdeps '<the x1 alias above>' -M:x1 -m x1.b2.cases 1|2|3` after
`x1.b2.loop setup` and `x1.b2.cases model`. Records: `runs/pass-d/log.edn`
(steps `:e1-limits`, `:e2-store-keys`, `:e3-commands`). Load average 8 to
30 during these runs. The choice of the three cases and their facts are the
orchestrator's judgment; the shapes taken below are those of the brief
unless said.

| | facts in `model` | made text = original: bytes / forms | tree, made | proofs, made (act, pure, read-path, permission) | the change | proofs after the change |
|---|---|---|---|---|---|---|
| 1. the six limits | 23 (6 things; `max-based-on` has no doc) | **6 of 6 / 6 of 6** | 135 = git | 125/0, 754/0, 297/0, 75/0 | `:limit/value` of max-facts → 300, replacing the model's fact | pure **748/6** (the same six sentences as pass D's c1); others pass |
| 2. `store-keys` | 43 (table + 5 keys × 8) | **yes / yes** | 135 = git | 125/0, 754/0, 297/0, 75/0 | `:store-key/written-again` of `:softland.store/marked-keys` → false | pure **752/2**: "the five store keys, the shape of the value of each, … which setting is written again …" and "the three settings by a member who is no owner are refused …" |
| 3. `commands` | 185 (table + 23 commands) | **no (6,100 against 6,188 bytes) / yes** | 134 = git; `main.clj` differs (bytes only) | 125/0, 754/0, 297/0, 75/0 | a new thing, `whoami`, order between `who` and `held`, does `who!` | not run (the store's proofs do not load the command line); the command was run instead |

Each made act was accepted; `:based-on` counted 3-4 facts for a limit, 43
for `store-keys`, 185 for `commands` (192 after the change). Each case set
back (cases 1, 2) gave 135 of 135 equal to git again. Case 3 was left in
`work` with `whoami` in.

**`whoami` from the tree brought out of the store** (run 20:59, the tree
`scratch/b2/trees/e3-changed`, `clojure -M:command -m softland.command.main
whoami`, signed in with the experiment's agent credential written as the
command line's `sign-in.edn` in scratch): it ran and printed the same hello
as `who` (`runs/pass-d/whoami-printed.txt`): `{:who :agent.c3797f2b-…
:kind :program :own-lane #uuid "6d9110ea-…" …}`.

### What did not fit, with its bytes (run, and read in source)

- **A line break inside an entry is no fact.** `commands` made again is
  equal as forms and not as bytes: 6,100 against 6,188. The original
  breaks the `write` entry before `:flags` and the `read` entry before
  `:does`; every other entry has one layout, which the maker writes for
  all. The difference is layout only (a net 88 bytes of spaces and line ends; the forms read equal).
  To come back byte for byte, layout would need facts of its own.
- **Docstrings are written as source writes them.** `pr-str` writes a line
  end inside a text as `\n`; the first maker failed on every multi-line
  docstring until it escaped only `"` and `\` (offline check, 19:49).
- **The order of a map's entries is a fact the maker holds as code.**
  `store-keys` is a map; its keys' written order is `:store-key/order`, but
  the order of the five entries inside each key (`:why :value :sits-on
  :setting :written-again`) and the padding to column 15 are in the maker.
- **`:command/one-of-code` holds no code** (`[:lane :lanes]`, keywords
  only); kept as text as the brief says. `:command/args-code` and
  `:command/flags-code` hold calls (`(value "e")`, `(run-id "id")`) and stay
  Clojure text in a value: the store holds them and knows nothing of them.
- `:command/does-part` found its part for 23 of 23 (`who!`, `write!`, …
  are each a part of `main.clj` in `base`).

### What stayed code (judgment)

- Case 1: the form `(def <name> "<doc>" <value>)` is in the maker. Every
  use of a limit stays code (not traced use by use); so do the proofs'
  own expectations, which is why one fact changed fails six checks of
  pure-proof: the proofs pin the number.
- Case 2: the rules that read `store-keys` (`setting-keys`,
  `second-write-settings`, the gate's decision) stay code. Changing one
  fact changed what the gate does (two checks of who may write a setting
  fail): the fact is behaviour, not description.
- Case 3: every `:does` function, `value`, `text`, `run-id`, `typed` and
  how a line is read stay code; the table's ordering, names, sayings and
  notes became facts. Adding a command was one act of 7 facts plus a
  maker's run, and the command then ran from the tree out of the store.
