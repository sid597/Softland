# Pass D: the loop

Builder 2, 5 December 2026. Runtime of `main` at the subject commit on port
8600 (Rama's in-process cluster, thrown away at its end), a program signed
in as an agent of the stand-in person, each step a run of its own lent to
by the agent. Program: `src/x1/b2/loop.clj` (calls builder 1's `x1.core`);
proofs by `src/x1/b2/proofs.sh`. Every step's record, as printed, is one
line of `log.edn` here (with `:loadavg`, the first three numbers of
`/proc/loadavg`, from 20:09 on).

Each step is made again with (repository root; the launcher is `bin/x1`'s
classpath plus clj-kondo):

```sh
clojure -Sdeps '{:aliases {:x1 {:replace-paths ["src-store" "src-wire" "src-command" "test-runtime" "src/proposal/code-in-softland-2026-12-05/src"] :replace-deps {org.clojure/clojure {:mvn/version "1.12.4"} rewrite-clj/rewrite-clj {:mvn/version "1.1.47"}} :jvm-opts ["-Xmx3g"]}}}' -M:x1 -m x1.b2.loop <step>
# steps, in order: setup tree-0 proofs-0 control c1 c1-back c2 c2-back c3 c3-back undo watch turns
```

**Every time below is an upper bound taken under load**: six agents shared
four cores; the load average was 10 to 15 for most of the pass and 26 at
the turns. Read-path-pure-proof alone took 274 to 486 s against tens of
seconds on a quiet machine.

## 1. The lanes (run)

- `base` (`8897c2ee-…`): "kept" at `26937a0e`, cut B, arm N ids (made from
  path, kind and name): 135 files, 112 acts, **112 accepted**, 28,239 facts,
  18.5 s (cut and pack 7.5 s, send 10.3 s). Marks `:file/path :part/of
  :part/name`.
- `work` (`b854bf73-…`): builds on `base`, the same marks. The pass's runs
  write only in `work`.

## 2. The tree from the store (run)

Through `[work base]`: 16 range reads, 28,239 places, 4.7 s; **135 of 135
files equal to git's ids** (`compare`), none missing, none extra.

The proofs, PASSED / FAILED:

| proof | tree from the store | clean checkout (control) |
|---|---|---|
| act-proof | 125 / 0 | 125 / 0 |
| pure-proof | 754 / 0 | 754 / 0 |
| read-path-pure-proof | 297 / 0 | 297 / 0 |
| permission-proof | 75 / 0 | 75 / 0 |
| door-proof (Rama) | 292 / 0 | 292 / 0 |

Equal, all five (guess 4's first half holds).

## 3. Three changes, each as acts in `work` (run)

| | act | tree out | act-proof | pure-proof | read-path-pure | permission | load |
|---|---|---|---|---|---|---|---|
| c1 `max-facts` 256 → 300 | accepted, 282 ms | 8.3 s; 134 same, `declaration.clj` differs | 125/0 | **748/6** | 297/0 | 75/0 | ~13 |
| c2 `next-stamp` gives one more | accepted, 171 ms | 4.9 s; `stamp.clj` differs | 125/0 | **729/25** | 297/0 | **73/2** | 10.4 |
| c3 a `defn` added after `next-stamp` | accepted, 211 ms (6 facts) | 6.2 s; `stamp.clj` differs; 28,244 places | 125/0 | **753/1** | 297/0 | 75/0 | 11.0 |

The sentences of what failed (first of each; all in `log.edn`):

- c1: "the seven limits: facts, entries of based-on, …", "257 facts", "no
  act: 257 facts, each with a value: the thing goes in, and a gate has the
  word", and three more: the proofs hold the limit's number itself.
- c2: "a decision after a last stamp: that stamp plus one…", "1,000
  decisions in a row in one lane: the stamps are 0, 1, 2 … with no gap",
  and 23 more in pure-proof; in permission-proof "a give puts the
  permission in the order by holder … with the decision's stamp" and
  "lane-rights snapshots …".
- c3: "the stamp's namespace gives one function, and it takes the lane's
  last stamp alone": adding any function to `stamp.clj` breaks a proof
  that counts the namespace's functions. A function added is not neutral.

How each change was said: c1 and c2 wrote `:part/text` on the part's arm-N
id in `work`. Where `work` held nothing there, the act names no
`:replaces`: a fact of `base` can only be covered, never replaced from
`work` (MODEL.md, step 7). Setting back wrote the original text again,
replacing `work`'s own fact by its fact id. c3 wrote a new part: five
facts (`:part/of`, `:part/order` 3584, between `next-stamp`'s 3072 and the
gap's 4096, `:part/kind`, `:part/name`, `:part/text`) and the file's
`:file/parts` (now 1 more) in one act. Set back by a retract of each of
the five, each replacing `work`'s fact, and `:file/parts` written again
with the base's count. After each set back: 135 of 135 equal to git.

## 4. Undo, on `max-facts` (run)

What a read through `[work base]` gave:

| | holds | the lane that won | text equals base's |
|---|---|---|---|
| after the change (300) | a value | work | no |
| 1. base's text written again in work | a value | **work** | yes |
| 2. a retract in work | **nothing here** | work | no |
| 3. a read through base alone | a value | base | yes |

After 2, the tree through `[work base]` has 134 files: `declaration.clj`
is **not made** (`:a-part-without-text`): the retract does not bring the
base's text back, it hides it. Through `base` alone: 135 of 135 equal.

So, in a lane that covers another (what the run showed): there is no
"undo" that lets the lower lane show through again at one place. Way 1 is
a new fact equal in text, still `work`'s (a later change of `base` at that
place stays hidden behind it); way 2 hides the place; way 3 drops every
change of `work`, not one. A fact with no value is "nothing here", and the
store has no fact for "no fact of this lane here".

## 5. A read kept live (run)

Two `:watch`es through `softland.command.client/watch`, on the place
`[max-facts :part/text]` through `[work base]` and on the whole UUID range
of `work` alone. Both opened (numbers 0 and 1). Each first gave the answer
whole (`:anew`) at ~130 ms. A fact written at 3.0 s arrived as one
`:changed` on each, at 3.23 s (range) and 3.25 s (place); the write back at
8.0 s arrived at 8.26 s on both. Nothing was refused. What the live read
cannot do for this loop (judgment from what it gave): a change pushes a
place, not a file; to rebuild one file the program still reads the file's
other parts.

## 6. The time of a turn (run, load 26 at the end)

One change of `max-facts`, three times: the act; the whole tree out; one
file alone (points-at `:part/of` the file, then each part's entity); one
pure proof (act-proof, a fresh JVM in the tree).

| turn | act | tree whole (16 reads) | one file (81 reads) | act-proof |
|---|---|---|---|---|
| 0 (300) | 93 ms | 9.97 s | 1.81 s | 8.1 s |
| 1 (256) | 55 ms | 7.11 s | 1.15 s | 7.1 s |
| 2 (300) | 47 ms | 5.20 s | 2.01 s | 13.7 s |

One file made alone equals git when the value is 256 (turn 1). A turn is
13 to 24 s with the whole tree, 8 to 16 s with one file. Where the time
goes: the act is under 1%; the proof's JVM and the proof are 50-60%; the
tree's reads the rest. Guess 4's second half (under 15 s, more than 80% the
JVM and proof) does not hold under this load; whether it holds on a quiet
machine is not known (see the second set, below, if it was run).

## Where the loop is awkward (as met)

1. **A run is one sitting.** A lane lent to the run of one program is not
   the next program's: each new JVM asks the agent to lend each lane again.
   Which lane is "base" and which "work" is kept outside the store (a file
   in scratch).
2. **Finding a part by name** needed ids made from names (arm N). With ids
   of their own it needs a read of `:part/name`, which is marked, but a
   name is not unique across files and no read asks two keys at once.
3. **No replace across lanes.** A change in `work` to a place that `base`
   holds names nothing in `:replaces`, so nothing checks that the base's
   fact is still the one the change was made against: the act's
   `:based-on` can say it, and no gate checks it.
4. **Undo** (section 4): no way back to "the lower lane shows through".
5. **One file needs 1 + (number of parts) reads** (81 for
   `declaration.clj`): points-at gives the parts' `:part/of` places, not
   their texts and orders; each part's entity is read again. The whole tree
   is 16 range reads because the tree is read whole every time. Rebuilding
   only what changed needs the place a watch pushed plus the rest of its
   file: what is read again and again is the file's unchanged parts (no
   cache added; this is the finding).
6. **Adding a function** needs an order number between two others (here
   the mean of 3072 and 4096) and a second fact, `:file/parts`, that the
   change must keep true by hand; nothing in the store ties them.
7. **The proofs are not partial.** A change of one value takes the four
   pure proofs, each a fresh JVM; read-path-pure-proof alone was 5 to 8
   minutes under this load.
8. My own: `(System/exit 0)` in a `finally` swallowed a throw once, after an
   act was sent; the chain went on with a change still in `work`. The
   store held the truth (a read showed it); the program's idea of where it
   was did not. Re-running a step re-sent its act, replacing by fact id.

## 7. The second turn (Addition 2) — new section, run 21:01-21:02 UTC

A runtime started on port 8700 with the tree brought out of the store
(`scratch/b2/trees/t0`, which `compare` had found equal to git, 135 of 135)
as its working folder: `clojure -M:runtime -m softland.runtime.main serve
--stand-in-google --first-person-email first@example.com --port 8700`
(memory used was 5.3 GB of 16 when it started). The program ran from the
same folder with that tree's `src-store`, `src-wire`, `src-command` and
`test-runtime` on its classpath and the experiment's source by its full
path (launcher `scratch/b2/x1second`; the classpath's resources confirm
`client.clj`, `frame.clj`, `declaration.clj`, `drive.clj` were loaded from
the tree). Program `src/x1/b2/second.clj`; record `second-turn.edn`.

- **Did the runtime start from the tree? Yes.** It made its base and
  listened on 8700 after about 40 s.
- **Did the second store take "kept"? Yes.** 112 acts, 112 accepted,
  28,239 facts (12.5 s; load 6.1).
- **Did the second tree equal git's, byte for byte? Yes.** 135 of 135 the
  same, none missing, none extra (out and compare 3.6 s).

It was run twice: the first run (21:02) gave the same three answers but did
not keep its lane's id, so its acts could not be read back for
`runs/log/2/`; the second run (21:02) kept the id and wrote its lane's acts
index. The first run's lane is in that store, unread. The runtime on 8700
was stopped at 21:03, after the index was written.

## 8. The lanes' acts kept as files (Addition 3) — new section

`runs/log/2/`, described in `runs/log/2/LANES.md`.

## Not done here

- The four pure proofs after case 3 of pass E were run, but the store's
  proofs do not load the command line, so they say nothing of `commands`.

## 6b. The time of a turn, second set (quiet machine)

Builder 8, 21:58-22:07 UTC. No other builder running: the 1-minute load was
0.01 before the first command; the builder's own runtime and JVMs raised it
to 1.6-3.1 (four cores). Runtime of `main` at the subject commit on port
8800 (in-process cluster, thrown away at its end), scratch
`/tmp/claude-0/s/224808294213/scratchpad/b8/`. Program: pass D's, copied to
`src/x1/b8/loop.clj` with only the scratch folder and default port changed
(`B` is fixed to builder 2's folder in `x1.b2.loop`). Every number has a
line in `quiet.edn` beside this page.

```sh
B=/tmp/claude-0/s/224808294213/scratchpad/b8
X1_URL=http://localhost:8800 X1_STATE=$B/state.edn <bin/x1's classpath> -M:x1 -m x1.b8.loop setup|tree-0|turns
```

**Run.** setup: 135 files, 112 acts, 112 accepted, 28,239 facts, 10.5 s.
tree-0: 16 reads, 28,239 places, 3.5 s; 135 of 135 equal to git.

| turn | act | tree whole (16 reads) | one file (81 reads) | act-proof (fresh JVM) | load (1 min) |
|---|---|---|---|---|---|
| 0 (300) | 22 ms | 2.89 s | 0.90 s | 2.3 s (125/0) | 2.41 before, 2.69 after |
| 1 (256) | 24 ms | 2.77 s | 0.83 s | 2.6 s (125/0) | " |
| 2 (300) | 22 ms | 2.46 s | 0.62 s | 2.4 s (125/0) | " |

The program reads the load once, at the end of `turns` (2.69); the 2.41
before is from `/proc/loadavg` just before the command. One file equals git
at 256 (turn 1), as in pass D. Set back: accepted.

Judged from those: a turn is 4.9-5.4 s with the whole tree (act-proof
44-49% of it) and 3.0-3.5 s with one file (act-proof 71-79%). Guess 4's
second half: under 15 s holds; "more than 80% the JVM and proof" does not
hold for either form, though one file comes near it.

**B. Proofs alone (run, fresh JVM each, `src/x1/b2/proofs.sh`).**

| proof | tree | passed/failed | seconds | load |
|---|---|---|---|---|
| pure-proof | out of the store at 300 (`trees/turn`, after turn 2) | 748/6 | 7.0 | 2.72 |
| pure-proof | out of the store at 256 (`trees/t0`) | 754/0 | 7.6 | 2.90 |
| act-proof | t0 | 125/0 | 1.6 | 2.83 |
| pure-proof | t0 | 754/0 | 5.7 | 2.83 |
| read-path-pure-proof | t0 | 297/0 | 272.7 | 2.85 at start, 1.56 at end |
| permission-proof | t0 | 75/0 | 2.2 | 1.56 |

**C. Where pure-proof's time goes (run; one JVM, `clojure -M:store
$B/c.clj` in a copy of t0, `$B/trees/c`; script in scratch, not kept).**
Timers are `System/nanoTime`; the checks are `clojure.test/run-tests` on
`softland.store.pure-proof` (what its `-main` calls before `System/exit`).
`run-tests` counts assertions (781), not `PASSED` lines (754).

| step | seconds | result | load |
|---|---|---|---|
| JVM start to everything loaded | 2.71 | | 2.14 |
| of which `require` of pure-proof | 1.98 | | 2.14 |
| checks, first time | 3.38 | 781/0 | 2.37 |
| checks, second time, same JVM | 2.72 | 781/0 | 2.42 |
| max-facts 256 -> 300 in the file; `require` of the declaration's namespace `:reload` | 0.04 | | 2.42 |
| checks after it | 2.65 | 775/6: they see the change | 2.42 |
| `require` of pure-proof `:reload-all` | 1.08 | | 2.31 |
| checks after it | 2.79 | 775/6 | 2.31 |
| the whole JVM, wall from bash | 15.5 | | 2.31 |

The script printed the reload seconds with the checks inside them (its timer
was read after the checks: 2.69 and 3.87); the reload alone above is that
minus the checks, by subtraction. Judged: of pure-proof's 5.7-7.6 s in a
fresh JVM, about 2.7 s is the JVM and loading, about 2.7-3.4 s the checks;
in a JVM kept warm, a change of one value is seen by reloading one
namespace (0.04 s) and the checks (2.6 s). Nothing was kept up, nothing
cached between runs.

**What this set shows of the first set.** Run: read-path-pure-proof took
272.7 s on the quiet machine, so the line at the top of this page ("274 to
486 s against tens of seconds on a quiet machine") is wrong in its second
half: it is about 270 s with no other load. The first set's act (47-93 ms),
tree (5-10 s), one file (1.2-2.0 s) and act-proof (7-14 s) were 2-5 times
the quiet numbers; the share split in section 6 ("the proof's JVM and the
proof are 50-60%") is 44-49% here for a turn with the whole tree.
