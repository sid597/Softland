# E · report: the cover and the fence of a read

Branch `path2/read-cover-fence`, worktree
`/mnt/data/projects/Softland-path2-read-cover-fence`. The code and the proof
are commit `0663b086`; this report is the commit after it. Nothing is pushed or
merged. Nothing is wired into the read path, and no existing file changed.

## Done

All twelve sentences print `PASSED`, and each printed `RED` once: 12 of 12
passed, 12 of 12 shown red, exit 0.

```
clojure -M:store -m softland.store.cover-fence-proof
```

About 3 seconds of wall time. Each check draws its cases from a
`java.util.Random` with a seed of its own (101, 202, … 1212), so a check and its
red run meet the same cases. A probe outside the proof counted 4,866 ends of a
right in sentence 12's runs that took back a non-empty view.

## The files

- `src-store/softland/store/read_path/cover.clj`: `live-rows`, `conflict`,
  `shown`, `settle`, `over`, `cover`, `as-of`, `reached-layers`, `read-stack`,
  `view`, `read-part`, `read-bytes`, `told-to-writer`, `read-refused`.
- `src-store/softland/store/read_path/fence.clj`: `push` (the two-term form),
  `observe` (c and v read from one value, so at one point), `read-held`,
  `start`, `move` (a stack fenced at each layer).
- `test-store/softland/store/cover_fence_proof.clj`: the twelve checks and the
  twelve copies. Each copy is put in place of the function under check by
  `with-redefs-fn`.

A layer's place-by-place result is a map, and `over` is `merge` with the upper
layer winning. A place whose row is an inherit, or that has no row, is left
out of a layer's map. That makes grouping, the layer of inherits and the repeat
hold by the form of `over`, and sentence 2 checks them anyway.

| Sentence | The copy on which it was shown red |
|---|---|
| 1 | a hide falls through like an inherit |
| 2 | an inherit stops the read like a hide |
| 3 | see is asked at the top layer of a stack only |
| 4 | under `:stop`, the read stops only at places where the hidden layer holds a row |
| 5 | a replacing write supersedes only the row it names |
| 6 | the conflict is raised to every reader, seeing or not |
| 7 | she is told every rule of the part |
| 8 | the part's readers read a refused act too |
| 9 | the push without its second term |
| 10 | the old right in front, `c·(v′ − v) + (c′ − c)·v`. It fails on an end written in the same act as a write: it pushes the new row, which is today's A4 |
| 11 | the two-term form, which passes sentence 9 where the three-term form fails |
| 12 | only the topmost layer of a stack is fenced |

## What I read

`CLAUDE.md`, `src-store/CLAUDE.md`, `proofs/LAWS.md` sections E to I (laws 24
to 40 and 46), `proofs/MACHINE.md` §1 to §10, `proofs/Machine/Core.lean` (`RowVal`,
`liveRows`, `maySee`, `viewOf`, `Seen`, `Line.seenBy`, `World.read`),
`proofs/sketch-2026-12-13/Math.lean` lines 370 to 425, `shapes.md` 1b and 6,
`proofs/PASS-3.md` "Not for this pass", `OPEN-FOR-SID.md` A4, and the head of
`test-store/softland/store/read_path_pure_proof.clj` for the style of a proof.
I listed today's read path files but did not read them: the brief makes them
what exists and not a base, and nothing here needed them.

**Core.lean was mid-change.** `run-2/mend-core-report.md` was not on disk when
I started, so I took the rules from the laws and the brief. I read Core.lean
as it stood and noted one difference from it (the third assumption below).

## Each input, not decided

| Input | Default taken | Where it is open |
|---|---|---|
| `:newest`, a function of a conflict's rows | `peek`: the last in the part's order | law 39 |
| `:at-a-layer-she-may-not-see` | `:go-past`. Both values are built and checked (sentences 2, 3, 4, 12) | `PASS-3.md` |
| `:may-see?`, of a reader, a lane and a part | none: it must be given | brief B |
| `:owner?`, of a party and a lane | none: it must be given | brief C |
| How a hide and an inherit are spelled | none needed: a row carries `:state` | `shapes.md` 1b |
| `:reads-the-part?`, of a rule (**missing shape**, see below) | every rule reads the part, so a writer who cannot see is told no rule | not in the brief |

## Missing shape

Law 36 tells a writer who cannot see "its rules that look only at the act".
No shape says which rules those are, and the brief's forms carry no rule or
limit. I did not stop on it. I took it as one more input, `:reads-the-part?`,
with the default that tells the least. I took a part's controls as the form
`{:lane :part :limits :rules}`, and anything else in that map is not told.
Sentence 7 is checked with an input that marks rules by `:reads`, and with
the default.

## What I assumed beyond the table

1. A place with no row in a layer falls through, as an inherit does.
2. `:newest` picks among all the live rows of a conflict: values, hides and
   inherits alike. If it picks an inherit, the place falls through, and a read
   through a stack does not give that cell's conflict. `read-part` gives it.
3. **Order of the live rows.** I keep them in the part's order, the replacing
   write first. `liveRows` in Core.lean puts the replacing row last. Under
   "newest is the last", the two give different rows for a cell that has a
   replacing write followed by plain writes. Core.lean's order makes the
   replacing row the newest, even over rows written after it. The brief says
   "the last in the part's order", so I followed that. The mend of Core.lean
   should look at this.
4. At read, a replacing write supersedes every earlier row, whichever row it
   names. Whether it was stale is the gate's question (law 39), not the read's.
5. Under `:stop`, a read says the position in her stack at which it stopped
   (`:stopped-at`). That depends only on her own rights.
6. A stack keeps its layers and their order across the points of a live read.
   A reader knows her own `c` for each layer. `read-held` needs it to stop
   under `:stop`.
7. The "sender" of a refused act is its `:who`. A receipt holds `:act
   :verdict :word :place :judged-at :who`, and never the position in the line.
8. A reader of a part is told every rule of it, by `told-to-writer`.
9. Reading bytes (law 46) is checked inside sentence 3. Rows carry no digest
   in the brief's form, so `read-bytes` takes a map from a row's id to its
   bytes.

## For Sid

- **What "go past" and "stop" give a reader, before she chooses.** Say an owner
  puts a layer that she may not see over one that she may see, and the upper
  layer hides a row of the lower one. Under "go past" she still reads the row
  that the hide was put there to withhold: going past ignores the hide.
  Under "stop" she reads nothing from that layer down, including layers she
  may see. A layer she may not see that holds only inherits stops her too,
  because a stop that looked at what the layer holds would tell her
  something about it (sentence 4's copy is that leak). Neither value tells
  her a row or a count of the hidden layer. They differ in what she loses
  ("stop") or what she wrongly keeps ("go past").
- **Should she be told that a read stopped?** Without `:stopped-at`, "nothing
  beneath" and "a layer you may not see" look the same to her. I return it.
  It is a choice.
- **Her own count.** The brief and law 36 do not give a writer who cannot
  see her count in the part. `MACHINE.md` §5 and `viewOf` in Core.lean put
  "the count of her root person there" in her view. I gave no count. The
  law and the machine page differ on this.
- **Who reads a refused act.** Law 40 says "its sender". `Line.seenBy` in
  Core.lean gives receipts to the root person of the act. Whether a person
  reads the refusals of her agents' acts is not settled by the law's words.
- **A repeated layer.** "A stack with a layer repeated reads the same" holds
  only when the copy sits below the layer it repeats. A copy put above moves
  that layer over the layers between, and the stack then reads differently.
  The proof checks the law as it holds. The first run of the proof failed
  because it also put copies above.
- **The word "layer".** `src-store/CLAUDE.md` says the store tree does not use
  "layer" for its unit. The brief's forms use it for "one part of one lane as
  a read meets it", and so do these files. The namespace says so. If the
  word should stay Sid's alone, these names change.
- **The laws as worded.** I could write every rule of laws 34 to 40 as it is
  worded, except the one marked "missing shape" above. The parts of law 39
  that belong to the gate are not here: `:replaces` needing see, and stale
  refusal. Neither are law 37's "a verdict never reads through them" and law
  40's "she can raise it".
