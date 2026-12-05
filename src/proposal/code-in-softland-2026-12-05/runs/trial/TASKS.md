# The trial's three tasks

The same words for both agents. The tree is "kept" of Softland at commit
`26937a0e`: the store, the wire, the command line, the runtime, Auth, their
proofs, and `deps.edn`. "The four pure proofs" are the store's:
`softland.store.act-proof`, `softland.store.pure-proof`,
`softland.store.read-path-pure-proof` and `softland.store.permission-proof`,
each run from the tree's root with `clojure -M:store -m <proof>`; a proof
passes when it prints no line that begins `FAILED` and ends with 0.

How a task is checked: `runs/trial/check-t<n>.sh <folder>` on a folder that
holds the whole tree. It prints DONE, or NOT DONE with its reasons.

## Task 1: a limit

The most facts that one act may hold goes from 256 to 300. Make the change,
and make everything in the tree that states that number, or depends on it,
say the same, so that the tree is consistent with the new limit.

Done when: the limit is 300; the four pure proofs pass; and no sentence,
docstring or check in the tree still says that the limit is 256.

## Task 2: a command

The command line gets a new command, `whoami`, that does exactly what `who`
does. It is listed wherever the commands are listed.

Done when: run from the tree against the runtime on port 8900, in a folder
that is signed in, `whoami` prints what `who` prints; the command line's
help lists `whoami`; and the four pure proofs pass.

## Task 3: a rename

The function `softland.store.gate.stamp/next-stamp` is renamed
`following-stamp`, everywhere in the tree: its definition, every use of it,
and every sentence that names it.

Done when: the function's old name is nowhere in the tree; `following-stamp` is defined
in the namespace `softland.store.gate.stamp`; and the four pure proofs pass.
