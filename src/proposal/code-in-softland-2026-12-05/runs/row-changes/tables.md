# Row changes (builder 7)

Made by `x1.b7.row-changes` from `runs/change-rate/changes.edn`: the 140 changes of code to parts sorted :value, :computed-value or :table.

### (a) classes over all, over values, computed values and tables

| class | all | value | computed-value | table |
|---|---|---|---|---|
| kind | 1 | 1 | 0 | 0 |
| fields | 5 | 3 | 0 | 2 |
| rows-code | 39 | 1 | 0 | 38 |
| rows-names | 17 | 1 | 0 | 16 |
| rows-plain | 73 | 65 | 0 | 8 |
| value | 5 | 4 | 1 | 0 |
| total | 140 | 75 | 1 | 64 |

### (b) the same without commits 752feb3c, 9d08cf53, b6c3f5de

| class | all | value | computed-value | table |
|---|---|---|---|---|
| kind | 1 | 1 | 0 | 0 |
| fields | 3 | 3 | 0 | 0 |
| rows-code | 34 | 1 | 0 | 33 |
| rows-names | 16 | 1 | 0 | 15 |
| rows-plain | 59 | 51 | 0 | 8 |
| value | 5 | 4 | 1 | 0 |
| total | 118 | 61 | 1 | 56 |

### (c) definitions with at least three code changes

| path | name | class-after | changes | by class |
|---|---|---|---|---|
| src-store/softland/store/act.clj | shapes | table | 16 | rows-code 1, rows-names 12, rows-plain 3 |
| src-store/softland/store/door/declaration.clj | rule-checks | table | 13 | rows-code 13 |
| src-store/softland/store/door/declaration.clj | store-keys | value | 10 | fields 1, rows-plain 9 |
| src-wire/softland/wire/words.clj | words | value | 7 | fields 2, rows-plain 5 |
| src-store/softland/store/read_path/query.clj | rules | value | 6 | rows-plain 6 |
| src-store/softland/store/read_path/query.clj | rule-checks | table | 6 | rows-code 6 |
| src-store/softland/store/act.clj | leaves | table | 6 | rows-code 6 |
| src-command/softland/command/main.clj | commands | table | 6 | rows-code 6 |
| src-store/softland/store/read_path/words.clj | words | value | 5 | rows-plain 5 |
| src-store/softland/store/door/words.clj | words | value | 5 | rows-plain 5 |
| src-store/softland/store/read_path.clj | max-rounds | value | 5 | kind 1, rows-plain 1, value 3 |
| src-store/softland/store/act.clj | rule-checks | value | 5 | rows-code 3, rows-names 2 |
| src-store/softland/store/act.clj | rules | value | 5 | rows-plain 5 |
| src-wire/softland/wire/words.clj | could-nots | value | 5 | rows-plain 5 |
| src-runtime/softland/runtime/seam.clj | default-numbers | table | 4 | rows-code 1, rows-plain 3 |
| src-store/softland/store/read_path/words.clj | carried | value | 4 | rows-plain 4 |
| src-store/softland/store/read_path/query.clj | words | value | 4 | rows-plain 4 |
| src-store/softland/store/read_path/sources.clj | of-word | table | 3 | rows-code 3 |
| src-store/softland/store/door/words.clj | carried | value | 3 | rows-plain 3 |
| src-store/softland/store/read_path/words.clj | because | value | 3 | rows-plain 3 |

### (d) class fields

| commit | path | name | came | went |
|---|---|---|---|---|
| 371c6d2f | src-store/softland/store/door/declaration.clj | store-keys | :written-again |  |
| 9d08cf53 | src-auth/softland/auth/fit.clj | write-forms | :own-lane | :own-layer |
| d7357045 | src-wire/softland/wire/words.clj | words | :in-a-session |  |
| b07443f1 | src-wire/softland/wire/words.clj | words | :can-end-its-connection |  |
| b6c3f5de | src-auth/softland/auth/fit.clj | write-forms | :asking-hash :email-hash :invite :link :op-id | :email |

