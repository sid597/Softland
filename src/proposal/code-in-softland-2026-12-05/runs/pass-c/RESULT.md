# Pass C: commits as acts — done, three arms

Run 5 December 2026: arm K 19:51–20:03 UTC (and again 20:23–20:33, the
same facts and acts for each of the 97 commits), arm N 20:04–20:11, arm H
20:12–20:19, on this machine, an in-process cluster (port 8500), each arm a
lane of its own, other builders' JVMs running beside. Made again (repository
root, runtime up):

```sh
bin=src/proposal/code-in-softland-2026-12-05/bin/x1
$bin pass-c k ; $bin pass-c n ; $bin pass-c h   # arm-<a>-commits.edn, arm-<a>-summary.edn
$bin pass-c-report                              # summary.edn, commits.tsv
$bin matcher-sample                             # matcher-sample*.edn, arm-k-replaced-by-key.edn (no store)
```

Scope: `src-store` and `test-store`; the 97 commits of `main`'s first-parent
line that touch them, from `c70bc34` (diffed against the empty tree: the
clone is shallow there) to `26937a0e`. Each commit, in each arm: the files
that `git diff-tree -M` names, cut B; what the lane holds for them read
back; the difference written (a changed place names the fact it replaces, a
gone place is a retract naming its fact), packed into as few acts as the
limits allow, with the commit's own thing (`:commit/sha`,
`:commit/subject`, `:commit/parent`) in the first act. No act was refused in
any arm.

## The numbers (`summary.edn`; per commit in `commits.tsv`)

| | arm N (id = name) | arm K (id kept) | arm H (id = content) |
|---|---:|---:|---:|
| facts, all 97 commits | 47,748 | 67,835 | 25,386 |
| median facts of a commit | 99 | 148 | 72 |
| acts | 256 | 331 | 179 |
| commits in more than one act | 40 | 46 | 31 |
| reads | 65,197 | 66,151 | 67,858 |
| new / replacing / retract | 27,063 / 9,389 / 11,006 | 23,575 / 36,452 / 7,518 | all new but `:head/commit` |
| things born / ended | 5,985 / 2,447 | 5,176 / 1,638 | — |
| parts renumbered (no whole number between) | 7 files | 22 files | — |
| time, read + cut + send, all commits | 420 s | 568 s (first run 622 s) | 409 s |

A commit in more than one act: a reader between two of its acts sees half
a commit (N and K); under H it sees new parts and manifests that nothing
points at yet, since the head moves in the last act.

Arm K's rungs, over all commits: kind and name in its file 31,677; equal
text 29,880; near-equal text 111; new 5,100. Arm H: 8,098 parts written,
58,554 met again (read, found, not written), 116 met twice in one commit;
972 manifests written, 41 met again; no manifest over the limit, so none cut.

## The two commits named in the brief

| | git | N | K | H |
|---|---|---:|---:|---:|
| `085bca4a` (13 files moved into folders) | 24 files, +310 −183 | 3,689 facts, 15 acts (1,789 retracts, 414 born, 399 ended) | 199 facts, 1 act (13 files kept their things; 102 replacing) | 173 facts, 1 act (854 parts met again) |
| `c296a459` (a word renamed through the tree) | 20 files, +930 −746 | 371 facts, 2 acts | 780 facts, 4 acts (681 replacing) | 502 facts, 3 acts |

## The checks

- Every arm, at `f33177cb`, `6dae07ce`, `7f1242f3` and `26937a0e`: the tree
  made from the lane equals git's tree in the scope byte for byte (34, 50,
  53, 59 files; 0 differ, 0 missing, 0 extra). For N and K this is the
  lane as it stood just after that commit (projected then: no read gives a
  past state). For H it is made at the end, after all 97 commits, by reads
  alone: the commit by `:points-at :commit/sha`, its `:commit/tree`, each
  manifest, each part's text (1,208 to 3,540 reads a tree).
- Tried, arm N and arm K: the tree at `f33177cb` made from the lane's acts
  by stamp alone (all acts read in pages, the accepted acts up to the last
  stamp of that commit applied in order). N: 258 acts read, 70 applied, 34
  of 34 the same as git (`arm-n-summary.edn`). K: 335 read, 59 applied, 34
  of 34 (`fold-k.edn`, `bin/x1 fold k <lane> f33177cb… 58`).
- What the store refused here: a read of a lane's acts asking for 1,000 at
  once (the read path's own bound, `:max-acts-of-one-read`) gave, for the K
  lane, `{:could-not :reach-the-store :threw
  "rpl.rama.distributed.exceptions.CallbackException" :said "Callback
  failure"}`, at the first run (19:51) and again at the second; the same
  read for the N lane did not. Pages of 100 and of 10 from stamp 0, and
  each act alone up to 334, were given (scratch `b1/probe/p7.clj`). The
  program now reads 100 at a time. Not traced further; the first K run
  also lost its lane's id, and no read names the lanes that a party holds
  (`:held` reads one named lane only; tried, notes 20:06).

## What arm K's extra cost is (run with no store, then judged)

K writes 42% more facts than N, the opposite of what the procedure
expected. The matcher run again with nothing sent (its fact count equals
the store replay's for 97 of 97 commits) says where: 25,930 of K's 36,452
replacing facts are `:part/order`, and 2,979 `:part/of`
(`arm-k-replaced-by-key.edn`). The cause is the rung "equal text anywhere
in the commit" on gaps: 29,816 gaps were matched by equal text, 3,189 of
them to a gap of another file. A gap of two newlines is the same text as a
hundred others, so the matcher gives each new gap the first unclaimed old
gap of that text: the order of the old orders is broken, the kept-order
rule keeps few, and the rest take new order numbers; a gap taken from
another file moves there. Judged: the rung is right for a moved function
and wrong for text that has no identity of its own. Not changed and run
again: the rungs are the procedure's.

## Arm H, as the run showed it

In 97 commits the only place ever replaced was `[scope :head/commit]` (96
times); no fact of a part or a manifest was replaced or retracted, and every
past tree came back by reads alone. So under H a function is a value and
never a place, and the store's own means that work on a place have nothing
to hold (read in the code of the arm, and in the counts):

- a replace refused when the place moved on: a part is never replaced, so
  two writers who change one function both write new parts, new manifests
  and a new tree; only the single head place refuses the second, for the
  whole scope at once;
- a watch on one function: the id of "next-stamp" changes with each edit,
  so a watch on its place never sees a change; a watch on the head sees
  every commit of the scope;
- a nearer lane that covers one function: a nearer lane can only cover a
  content id, which no other text has; to change one function there it
  writes a part, a manifest, a tree and a head of its own.

The cost of the read before each write: H made 67,858 reads for 25,386
facts (median 382 reads a commit), because the store has no "write this
unless it is there".

## The procedure's guesses (3), against the run

- Median commit writes 30 facts or fewer: no (N 99, K 148, H 72).
- Without a move the two arms are within 10%: 59 of 97 commits.
- A commit that moves files costs N more than 20 times K: `085bca4a`, 18.5
  times (3,689 against 199).

## Matcher sample (addition E)

`matcher-sample.edn` (200 rows: 50 of each rung and 50 called new, drawn
with `java.util.Random` 20261205, then shuffled; before and after, and for a
part called new up to 30 parts of its commit that were removed with no
match; texts cut at 4,000 characters) and `matcher-sample-rungs.edn` (the
rung by row). Drawn from the matcher run again with nothing sent, since the
replay kept counts and not matches.
