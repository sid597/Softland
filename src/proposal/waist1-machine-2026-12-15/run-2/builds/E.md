Model opus, effort high. Waits for nothing: it can start as soon as this file is on disk.

# E · `path2/read-cover-fence`: what a read gives, through layers, and what a live read is pushed

## The goal

Write, as new pure Clojure files, the two halves of reading from the store.

- **The cover.** A row is a value, a hide or an inherit. A read through a
  stack of layers gives, for each place, the topmost row that is not an
  inherit. A part is served only to whoever may see it. Two writes to one
  place are both kept, and the conflict is shown to the part's readers.
- **The fence.** A live read is kept true by pushes. When the reader's
  right to see a part ends, she is pushed the taking back of all she saw
  and nothing after it, with no moment in between in which she is told a
  row she may not see.

Write the proof beside both. You wire nothing into the read path and you
change no existing file.

The laws are `proofs/LAWS.md`, section G (laws 34 to 40). They are the
authority.

## What exists

Read these in the main tree, at these paths. Tonight's pages may not be in
your worktree, so read them here and write only there.

- `/mnt/data/projects/Softland/CLAUDE.md` and
  `/mnt/data/projects/Softland/src-store/CLAUDE.md`: how this repository
  and the store's tree are written. Code says what happens; a check with
  its sentence says what must hold; a short note only for a why, a trap or
  a limit; no README and no map of the tree.
- `/mnt/data/projects/Softland/proofs/LAWS.md`: laws 34 to 40, and law 46
  for who reads bytes.
- `/mnt/data/projects/Softland/proofs/MACHINE.md`, §7 (the rows of a cell)
  and §10 (reading).
- `/mnt/data/projects/Softland/proofs/Machine/Core.lean`: `RowVal`,
  `liveRows` (the rows of a cell since its last replacing write), `maySee`,
  `Seen` and `Line.seenBy`. Another session is changing this file tonight.
  If
  `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md`
  is not on disk, the file is mid-change: take the rules from the laws and
  from this brief, and say so in your report.
- `/mnt/data/projects/Softland/proofs/sketch-2026-12-13/Math.lean`, lines
  395 to 420: `gated_change`, the two-term push, and
  `new_in_front_with_third_term_is_wrong`, a three-term form that looks
  right and is not. Both are proved there over the integers.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/shapes.md`,
  sections 1b, 6a and 6c. How a hide and an inherit are spelled in an act
  is open and is Sid's. You fix none.
- Today's read path, as what exists and not as a base:
  `/mnt/data/projects/Softland/src-store/softland/store/read_path.clj` and
  the files under `read_path/`. Today a fact is a value or a retract, a
  lane has no parts, and the pushes of facts and of rights are apart, so a
  live reader can be told a fact that was written after her permission
  ended (`/mnt/data/projects/Softland/src/proposal/OPEN-FOR-SID.md`, A4).

## Where you work

- From `/mnt/data/projects/Softland` run
  `git worktree add -b path2/read-cover-fence /mnt/data/projects/Softland-path2-read-cover-fence main`.
  If the branch or the folder is already there, delete nothing: report it
  and stop.
- Write and commit in that worktree and nowhere else. No push, no merge, no
  rebase onto another branch. No attribution line of any kind in a commit
  message.
- The shell is zsh: an unquoted variable is not split into words.
- Never read `src/app/server/env.clj` or a `.env` file. Name an environment
  symbol; never its value.
- You write no Rama. If you read or explain Rama code, load the `rama`
  skill first. If you ever run a check on a cluster, it runs behind `flock`
  on
  `/mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
  Nothing in this brief needs a cluster.
- Run the proof from the worktree's root:
  `clojure -M:store -m softland.store.cover-fence-proof`.

## The files you own

All new. You touch no other file.

- `src-store/softland/store/read_path/cover.clj`
- `src-store/softland/store/read_path/fence.clj`
- `test-store/softland/store/cover_fence_proof.clj`
- `src/proposal/waist1-machine-2026-12-15/run-2/builds/E-report.md` (make
  the folder if it is not there)

## The forms your functions take

Forms in memory, for your functions and your proof. They are not stored
forms: brief H maps whatever is stored onto them.

```clojure
;; a row, as a part holds it
{:id       [<act id> <index>]
 :part     <id>  :e <id>  :k <id>
 :state    :value | :hide | :inherit
 :v        <the value, when :state is :value>
 :replaces <the id of a row of the same cell, or nil>
 :at       41                        ; its position in its part
 :who      <party>
 :based-on <anything>}               ; given back by a read that asks; never read

;; a cell: the rows at one [part e k], in the part's order

;; a layer: one part of one lane, as a read meets it
{:lane <id> :part <id> :cells {[<e> <k>] [<row> …]}}

;; a stack: the layers a read goes through, the topmost first
[<layer> …]

;; a view, for the fence: a set of rows, written as a map from a row to +1
;; a push: a map from a row to +1 (now shown) or -1 (taken back)
```

## The rules, from the laws

1. **Three states** (law 38). A row is a value, a hide or an inherit.
2. **A stack** (law 37; `MACHINE.md` §10). Layers are put together at read.
   For one place the read gives the topmost row that is not an inherit. A
   hide shows nothing and stops the read there: what lies beneath does not
   show. An inherit lets the read fall through to the layer beneath.
3. **Who is served** (laws 35, 37). A part is read whole: whoever may see
   it reads all it ever said, and readers with the same clearance see the
   same thing. The store serves a part only to those who may see it, at
   every hop of a read through layers and at any past point. A read of a
   past point needs see now.
4. **A conflict** (law 39). `:replaces` is optional. A write that replaces
   supersedes every earlier row of its cell. Without `:replaces` both
   writes are kept, and the conflict is the rows of the cell since its last
   replacing write, when there is more than one. It is shown to the part's
   readers only. Which row shows as newest is worked out at read, as a
   default that can change.
5. **What a writer who cannot see learns** (laws 36, 40). What judges her
   is hers to learn, whether she sees the part or not: its limits, its
   rules that look only at the act, and the point she was judged at. She
   learns no row and no count of the part. A refused act is read by its
   sender and the lane's owners and by nobody else, and her receipt shows
   no hidden count.
6. **Bytes** (law 46). Reading bytes that a row names needs see on that
   row.
7. **The fence.** A live read of a part is a pair: `c`, whether the reader
   may see the part now (0 or 1), and `v`, the rows of her view. When both
   move, from `c`, `v` to `c′`, `v′`, the push is

   `c′·(v′ − v) + (c′ − c)·v`

   over rows with weights +1 and −1. A new right to see pushes the whole
   view. An end of it pushes the taking back of the whole old view. While
   `c′` is 0 nothing is pushed. `c′` and `v′` are read at the same point of
   the line. The form with a third term, `(c′ − c)·(v′ − v)`, is wrong. A
   read through a stack is fenced at every layer of it.

## What is open, and the input you take for it

Nothing below may stop you. Each is an input of your functions with the
default given, and your report lists each as "an input, not decided".

| Matter | Where it is open | Input, and its default |
|---|---|---|
| How a hide and an inherit are spelled in an act | `shapes.md` 1b | None is needed: your rows carry `:state` |
| Which row of a conflict shows as newest | law 39: "a default that can change" | `:newest`, a function of the rows of a conflict. Default: the last in the part's order |
| What a read does at a layer the reader may not see: go past it, or stop | `proofs/PASS-3.md`, "Not for this pass" | `:at-a-layer-she-may-not-see`, one of `:go-past` (the default: today's read leaves such a lane out) and `:stop`. Build and check both. In neither is she told a row or a count of that layer |
| Whether she may see a part, now | brief B | `:may-see?`, a function of a reader, a lane and a part |
| Who the owners of a lane are | brief C | `:owner?`, a function of a party and a lane |

If you find that a rule cannot be written without a shape or a rule that
this brief does not give, stop that part, write "missing shape" with what
is missing in your report, and go on with the rest.

## What done is

The proof prints each sentence below after `PASSED` or `FAILED`, and ends
with a non-zero exit when one failed.

Each sentence is also **shown red once**. For each, the proof holds a copy
of the function under check with that one rule taken out, runs the same
check on the copy, and prints `RED` and the sentence when the check fails
on it, as it must. A copy on which the check still passes is a failure of
the proof.

1. Through a stack, a place shows the topmost row that is not an inherit: a
   value shows, a hide shows nothing and lets nothing beneath show, and an
   inherit falls through.
2. Putting layers together does not depend on how they are grouped, a layer
   of inherits alone changes no read, and a stack with a layer repeated
   reads the same.
3. A part is served only to a reader who may see it now, at every layer of
   a stack and at any past point, and two readers who may see the same
   parts get the same rows.
4. A reader who may not see a layer is told no row and no count of it,
   under both values of the input.
5. A write that replaces supersedes every earlier row of its cell, and a
   write that does not is kept beside the others.
6. The conflict of a cell is its rows since the last write that replaced,
   when they are more than one; it is given to the part's readers and to
   nobody else; the row that shows as newest is the one the given function
   picks.
7. A writer who cannot see a part is told its limits, its rules that look
   only at the act and the point she was judged at, and no row, no count
   and no rule that reads the part.
8. A refused act is read by its sender and the lane's owners and by nobody
   else.
9. Over 10,000 random runs of writes, new rights to see and ends of them,
   the pushes of a live read add up to exactly what the reader may see at
   the end.
10. While her right to see does not stand no push carries a row; an end
    pushes exactly the old view, taken back; a new right pushes the whole
    view.
11. The three-term form fails the check of sentence 9.
12. A read of a stack is fenced at each layer: when her right to see one
    layer ends, the pushes take back every row that came from that layer,
    and after them her view is exactly what a fresh read without that right
    gives, under each value of the input.

Done is: all twelve print `PASSED`, each has printed `RED` once (for
sentence 11 the red run is the two-term form passing where the three-term
form fails), the files and the report are committed on
`path2/read-cover-fence`, and the report says what you read, what you ran,
what you assumed, each input you took, and the last commit's id.

## What comes to Sid

Nothing is decided here. Put in your report, under "For Sid": any rule of
laws 34 to 40 that you could not write as it is worded; a case in which
"go past" and "stop" give a reader something a person would want to know
of before she chooses; anything you had to assume that is not in the table
of inputs.

## What not to touch

- Every file but the four you own. No existing file of `src-store/` or
  `test-store/`, no README, and never a "Decisions of …" section.
- `proofs/`, `NOW.md`, and every page under `src/proposal/` but your
  report.
- The main tree, every other worktree, and the branches
  `fix/store-confirmed-bugs`, `fix/auth-before-first-act` and
  `fix/auth-and-deploy-readiness`. You need none of them.

## The judge

`proofs/LAWS.md` for what must hold. The two theorems of `Math.lean` for
the fence. `src-store/CLAUDE.md` for how the code and its proof are
written.

## Your last reply

At most 15 lines: done or not; the files you wrote and the last commit's
id; how many sentences passed and how many were shown red; what stopped
you, if anything did. Everything else goes in the report.
