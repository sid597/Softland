# Builder 3: two writers on one file

Read [common.md](common.md) and [PROTOCOL.md](../PROTOCOL.md) first, whole,
then [additions-1.md](additions-1.md). You build on builder 1's core:
`src/CORE-READY.md` says how to call it. If that file is not there yet, read
the core's source under `src/x1/` and wait for it with a loop that polls.
Change no file of another builder's; your code goes under `src/x1/b3/`.

- Your runtime: port **8900**. Your `SOFTLAND_HOME` and scratch:
  `/tmp/claude-0/s/224808294213/scratchpad/b3/`.
- Your notes and report: `runs/builder-3-notes.md`,
  `runs/builder-3-report.md`. Your results: `runs/two-writers/`.
- Memory is tight: two other runtimes are up. Check `free -g` before you
  start yours, and run no Rama proof.

## What is asked

Sid's vision says of what is kept as data that agents and humans can build
on it "without getting into git merge deadlocks" (`README.md`, "How it is
built"). This pass holds that sentence against the store as it is today, on
one file, with two writers, case by case, beside what git does with the same
two edits. It is a small pilot: six cases, each run once. It shows what
happens in these cases, and it cannot show how often each happens in real
work.

## The setting

- Lane `base`: `src-store` at the subject commit, cut B, ids of their own
  (arm K), as the core's `import` makes it.
- Two runs of the one agent, R1 and R2, each a party of its own.
- **Setting S, one shared lane:** a lane `shared` that builds on `base`.
  Both runs are lent writing in it.
- **Setting L, a lane each:** lanes `l1` and `l2`, each building on `base`;
  R1 writes in `l1`, R2 in `l2`. The result is read through `l1, l2, base`
  and also through `l2, l1, base`.
- **Git, the control:** a scratch repository with the same file at the same
  commit; each writer's edit is a commit on a branch of its own from that
  commit; then `git merge` of the two. Record whether it merged cleanly or
  stopped with a conflict, and git's own words.

Each writer first reads what it will change, and then writes. In S and L, a
writer that changes a place names the fact that it read there (`:replaces`),
except in case 6. Both writers read before either writes: that is what makes
them two writers at once.

The file: `src-store/softland/store/gate/stamp.clj`, unless it has too few
functions for a case; then `src-store/softland/store/door/words.clj` or
another file of `src-store`, and say which.

## The six cases

1. **Two different functions,** far apart in the file: each writer changes
   the text of one.
2. **The same function:** both writers change the text of one function, in
   two different ways.
3. **Both add a function at the end of the file:** each writer adds one new
   part after the last part, with the order number that the core gives a
   part put there.
4. **Two neighbouring functions:** each writer changes one of two functions
   that follow one another with only a gap between.
5. **One renames, one calls:** R1 renames a function (its definition, and
   the part's name). R2 adds, in another function, a call of it by its old
   name.
6. **A careless writer:** as case 2, but R2 names nothing that it replaces.

For each case and each setting, write down: each act's answer, with the
gate's reason word when it was refused; what a read of the file's parts
gives afterwards; the file as brought out of the store; and whether that
file still reads as Clojure (the cutter gives parts and no nil) and whether
`clojure -M:store -m softland.store.pure-proof`, run in a tree brought out
of the store, still passes. For case 3 say in which order the two new
functions come out, and what decided it. For setting L say what the two
orders of lanes give, and whether anything in a read told the reader that
two lanes hold the same place.

## What to leave

`runs/two-writers/RESULT.md`: one table, the six cases by git, S and L, each
cell a few words (merged, conflict, both taken, second refused with its
word, the nearer lane wins with no word, ...), and under it for each case
the commands and what they printed, shortened. Then, as what the runs
showed and not as a view: in which cases the store raised a conflict to a
writer, in which it let two writers through where git stops, in which it
lost a writer's work with no word, and what in each case the writer had to
do for the store to protect it.

Keep apart what a run printed from what you read in source. Where a case
cannot be set up as written, say what stopped it and run the nearest case
that can.

## Added at 19:51 UTC, before you start

- **The core is ready:** `src/CORE-READY.md`, with a section of 19:45 on a
  second run, a lend, one file's parts, a replace of one part's text, a new
  part after the last, and one file brought out. Its launcher is `bin/x1`;
  take its classpath for your own main namespace and change nothing of it.
- **A place that the shared lane does not hold yet is another case than one
  that it holds.** Read in `src-store/MODEL.md` (the walk, step 7): "A
  replace works only on a fact of the act's own lane, so a fact of the base
  can only be covered. A fact that names nothing to replace becomes current:
  the last in the lane's order wins." So run setting S twice for cases 2, 4
  and 6, and say which is which in the table:
  - **S-fresh:** `shared` holds nothing at the place; both writers read the
    base's fact, and each covers it.
  - **S-held:** `shared` already holds a fact at the place (a third write
    put it there before the case); both writers read that fact and name it.
  Try also, once, an act in `shared` that names the **base's** fact in
  `:replaces`, and write the gate's answer and its reason word.
- **What a writer carries.** The model page says that a writer "names that
  fact id in `:replaces` and carries that stamp in `:based-on`". Each
  writer's act carries in `:based-on` what it read (look at how
  `softland.store.act` and the command line's `write` shape it). Say whether
  the core's `send!` does this, and if it does not, make the acts yourself.
- **The store's own means to see two lanes at one place:** the command
  line's `raised <e> <k> --lanes id,id` (`src-command/softland/command/main.clj`,
  `raised!`: what each lane holds at the place, and `:stale?`). In setting L,
  for each case, run it for the changed place with the lanes `base,l1,l2`,
  and with `l1,l2`, and with `l2,l1`, and keep what it printed. Say what a
  reader would have to know beforehand to ask it (which place, which lanes),
  and whether any read gives "the places that both `l1` and `l2` hold"
  without reading each lane whole.
- **Ten lanes for one sign-in in sixty seconds:** past that the runtime
  refuses with a word. Wait and call again; count nothing of it as a result.
- **The orchestrator's guesses** for the six cases were written into
  `LOG.md` before you ran anything. Do not read them before your table is
  written; then hold your table against them in your report.
