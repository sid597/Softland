# Two writers on one file: the result (builder 3)

Run on 5 December 2026, 19:58–20:07 UTC, on the runtime on port 8900 (Rama's
in-process cluster, thrown away at its end). Each case was run once. A small
pilot: it shows what happens in these six cases, not how often each happens.
"Ran" is what a run printed; "read" is source; "judged" is mine.

**The file:** `src-store/softland/store/door/text.clj` at `26937a0e`. Not
`gate/stamp.clj` (one function) nor `door/words.clj` (two): too few for cases
1, 4 and 5. `text.clj` has 15 functions and is exercised by the store's
pure-proof.

**The setting, as run.** `base`: `src-store`, `test-store` and `deps.edn` at
the subject, cut B, arm K (60 files, 64 acts, 64 accepted); `test-store` and
`deps.edn` are there so that a tree brought out of the store can run the
pure-proof (a departure from "base = src-store"). Three runs of one agent: R1,
R2 and a third writer (for S-held); the agent's own run reads. Every case and
setting has fresh lanes over the same `base`. Both writers read, then R1 sends,
then R2 sends. Each act carries `:based-on {fact-id stamp}` of what its writer
read, and `:replaces` the read fact when that fact is of the act's own lane
(never for R2 in case 6). Read: neither `x1.core/send!` nor the command line's
`write` puts `:based-on` on an act, so `x1.b3.two-writers/send-act!` makes the
acts.

## The table

| Case | git (merge r2 into r1) | S-fresh | S-held | L (l1,l2,base / l2,l1,base) |
|---|---|---|---|---|
| 1 two far functions | merged | both taken | both taken, each replaced the held fact | both taken; one file in both orders |
| 2 same function | **conflict** | both taken; **R1 lost, no word** (R2 last) | **R2 refused `:replaced-fact-not-current`**; R1 kept | both taken; **the nearer lane wins, no word**; the two orders give two files |
| 3 both add at the end | **conflict** | both taken; both functions in; **order not decided by any fact** (equal `:part/order` 39936) | n/a: no place is held before | both taken; both in, r1-added first in both orders |
| 4 neighbouring functions | merged | both taken | both taken | both taken; one file |
| 5 rename vs. call by old name | merged; **result does not compile** | both taken; **does not compile** | both taken; does not compile | both taken; does not compile, either order |
| 6 careless R2 (no `:replaces`) | **conflict** | as case 2: R1 lost, no word | both taken; **R2 covers R1, no word** | as case 2 |

Every tree brought out of the store read as Clojure (the cutter: `:clojure`,
no fallback, no nil part). The store's pure-proof
(`clojure -M:store -m softland.store.pure-proof` in each tree, `proofs.tsv`):
754 PASSED, 0 FAILED in the 19 trees of cases 1, 2, 3, 4, 6 and in `base`
alone; in all five trees of case 5 it does not run: "Syntax error compiling at
(softland/store/door/text.clj:115:15). Unable to resolve symbol: double-text in
this context", exit 1. In cases 1, 4 and 5 the store's file is byte-equal to
git's merged file (`:equals-git-merge?` true in every setting), so git's merge
gives the same proof results.

## Each case, shortened (all in `runs.edn`)

Stamps: in S the third write is stamp 5 when there is one; R1/R2 stamps follow.

1. hex (R1) and utf8-count (R2), parts 7168 and 37888. S-fresh: R1 accepted 4,
   R2 accepted 5, both read base's facts (stamp 8) and covered them. S-held:
   third write accepted 5; R1 accepted 6, R2 accepted 7, both with `:replaces`.
   L: both accepted 3 in their lanes. Git: "Merge made by the 'ort' strategy."
2. double-text, two docstrings. Git: "CONFLICT (content): Merge conflict in
   src-store/softland/store/door/text.clj". S-fresh: R1 accepted 4, R2
   accepted 5; the read gives R2's text; R1's text is in no read (only in the
   lane's acts). S-held: R1 accepted 6 replacing the third write's fact; R2
   refused 7, `:replaced-fact-not-current`. L: through l1,l2,base the file has
   R1's text, through l2,l1,base R2's.
3. r1-added and r2-added. Both writers read the last part (order 38912) and
   wrote order 39936. Git: conflict (both appended at one place). S-fresh:
   `x1.core/project!` put r2-added first (offset 9724); `x1.core/project-file!`
   on the same lanes at the same moment put r1-added first. L: `project!` put
   r1-added first through both orders. Read: `project!` sorts the parts by
   `:part/order` over a hash map of entities, `file-parts` over the order of a
   `:points-at` answer; neither breaks a tie, so the order is where two random
   UUIDs fall. No fact in the store says which comes first.
4. written-whole? (R1, its last line) and none (R2, its first line), one gap
   part between. Git merged (one unchanged blank line between the hunks). The
   store: three different places, all settings both taken.
5. R1 in one act: double-text's text renamed to double-as-text, the part's
   `:part/name`, and scalar-text's call. R2: `none` now calls `double-text`.
   Git merged with no word. Every setting: both taken; the file no longer
   compiles.
6. As 2. S-held: R1 accepted 6 replacing the held fact; R2, naming nothing,
   accepted 7 and became current: R2's text is read, R1's is not.

Once, in a fresh `shared`: an act naming the **base's** fact in `:replaces`:
refused, `:replaced-fact-not-current`, stamp 3 (`{:ack :gate-ran :answer
{:answer :refused :reason :replaced-fact-not-current :stamp 3}}`).

## Setting L: what a reader is told

A read of the place through `l1, l2, base` (case 2) gave one place: `{:holds
:value :lane l1 :stamp 3 :fact [[l1 ..] 0] :value ..}` and `:left-out []`.
Nothing in it says that `l2` holds the same place.

The command line's `raised <e> <k> --lanes` (its `raised!`, called in this JVM
as the reader run):

- `base,l1,l2`: base's fact; l1 and l2 each with `:based-on [[base 116 8]]`,
  `:stale? false` both. Held against the base, neither is stale: the
  collision does not show.
- `l1,l2`: l2 `:stale? true` (its `:based-on` holds base's fact, not l1's).
  `l2,l1`: l1 `:stale? true`. Cases 2 and 6 only; in 1, 3, 4, 5 the other lane
  gives `:holds :no-fact-given` and there is no `:stale?`.
- Case 3: the two new parts are two entities, so `raised` at a place never
  meets both; their clash is an equal value under `:part/order`, which no
  place-wise read sees.

What the reader had to know beforehand (judged from the runs): the place
`[e k]` and the two lanes, and to put one writer's lane first, not the base.
Read in source (`read_path/query.clj`, `asks`): the six asks are `:place`,
`:entity`, `:range`, `:points-at`, `:acts`, `:held`; none gives "the places
that both l1 and l2 hold". A reader finds them by reading each lane whole (a
range read per lane, or its acts) and intersecting. `:stale?` rests on
`:based-on`, which no gate checks (read: `raised!`'s docstring): an act with
none reads as stale.

## What the runs showed

- **The store raised a conflict to a writer** in one cell: case 2 S-held, R2
  refused `:replaced-fact-not-current`. Also the once-act that named a fact
  of the base. Nowhere else.
- **It let two writers through where git stops:** cases 2, 3, 6 in S-fresh,
  S-held (case 6) and L. In 3 both functions are kept (in an order no fact
  decides); in 2 and 6 one text is kept.
- **It lost a writer's work with no word to anyone:** case 2 S-fresh, case 6
  S-fresh and S-held (the later act covers or overwrites; R1's text stays only
  in the lane's acts). In L nothing is lost from the store, but each read
  shows one lane's text and says nothing of the other, unless the reader asks
  `raised` with the right place and lanes.
- **Both the store and git let a broken result through:** case 5, in every
  setting; git with "Merge made by the 'ort' strategy.", the store with two
  accepts. The proof catches it after.
- **What the writer had to do to be protected:** be in a lane that already
  holds its own fact at the place (S-held), read that fact, and name it in
  `:replaces`; R2 in case 6 did all but the last and was let through over R1.
  A first write over the base can name nothing (a replace of the base's fact
  is refused), so in S-fresh two writers are not told of each other. In L,
  carrying `:based-on` is what lets `raised` say `:stale?` later.

## Files

- `runs.edn` (one record per case and setting, the acts, answers, reads,
  parts, and `raised`), `git.edn`, `proofs.tsv`.
- Program: `src/x1/b3/two_writers.clj`; the forms sent to it and the proof
  runner: `src/x1/b3/driver/` (`repl.py` sends a file of forms to a socket
  REPL on 5593 started with `bin/x1`'s classpath; `g.clj` git, `s.clj` setup,
  `all.clj` the cases, `proofs.sh` the proofs).
- Trees and git repositories: `/tmp/claude-0/s/224808294213/scratchpad/b3/`
  (`trees/`, `git/`, `proof-logs/`); not kept.

Not done: each case once only; no setting where the two writers act in the
other order (R2 first); the git control for case 3 was not run with
`merge=union`.
