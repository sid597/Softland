# Wire — the forms that cross

[Parent: softland](../README.md) · [Wire source entry](../../README.md).

Everything here is pure, owns no state, and is required from both sides of the
line: by the runtime ([src-runtime](../../../src-runtime/README.md)) and by the
command line ([src-command](../../../src-command/README.md)).

| File | Responsibility |
|---|---|
| [words.clj](words.clj) | The words that a system can say over the line, declared as data, with their check; the bounds on a frame's bytes; and the runtime's own words for what it could not do. |
| [credential.clj](credential.clj) | A credential's text and its three parts, a secret and its hash, a code for a program's sign-in that is under way, and how a credential is read from a header and from a cookie. |
| [frame.clj](frame.clj) | One frame: a text that its own writer could have written, one EDN form, read once a scan has found no form that the writer does not make (of those that begin with `#`, only `#uuid` and `#{`, and no metadata), no token too long, no number too long, no ratio and no decimal that ends in too many zeros, and written on one line; and a file of forms, read under the same rules. |
| [acts.clj](acts.clj) | The acts a caller builds, in the store's list of fields: a lane's making act, rows of facts, a right given or lent. Each carries a pick; none carries an act id, which the door makes. |
| [watching.clj](watching.clj) | What waits for a reader who is slower than the changes, merged by place; and an answer after a change. |

`words.clj` requires `credential.clj`, for the form of a hash, the door's
ceilings, for the bound on a frame's bytes, and the store's
`softland.store.act`, whose engine reads its shapes. `frame.clj` requires one
number of the store's declaration, and the store's test of a string that UTF-8
carries; and the door's ceilings, so that a decimal is held to the door's
own number of zeros. `acts.clj` requires the store's ids, for a lane's id
made from its maker and pick. Nothing here requires the runtime, the command
line, Auth or Rama.

## Words a session made

"The line", "a word", "a frame", "a carrier", "a code", "an ask". `:could-not`
for what the runtime says in place of a result is carried from the server of
20 November. `:an-unpaired-surrogate`, why a text is no frame, is the standard
term, of 7 December 2026. Each is Sid's to change.
