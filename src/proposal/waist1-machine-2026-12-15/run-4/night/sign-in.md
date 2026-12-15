# N2: the sign-in in the harness's whole step

Night of 16 December, one session (opus, high), no subagent. Brief:
`N2-sign-in-harness.md` beside this page. `R4` is
`src/proposal/waist1-machine-2026-12-15/run-4`. The harness's paths are in
the worktree `/mnt/data/projects/Softland-path2-conformance`, on branch
`path2/conformance`.

## The counts

| | Before (at `8302e449`) | After (at `66888705`) |
|---|---|---|
| Sentence 8 | FAILED: 2 of run 3's 222 histories, 0 of 99 guards, 0 of 40 `_false`, 1 of edition 3's 96, 0 of the 6 `.v5` guards; all 3 headed "sign-in" | **PASSED: 0 of 463** |
| Sentence 9 | FAILED: 235 of 906 histories, 52 of 255 with the new kinds; every group headed "sign-in" | FAILED: **1 of 906, 1 of 255** (h326 and its new-kinds twin n326); cause: build C |
| Acts compared in sentence 9 | 8,329 of 10,010 (2,429 of 2,787 new kinds) | 9,687 of 10,010 (2,706 of 2,787) |
| Uploads, not built and not compared | 294 + 72 | 319 + 77 |
| The other sentences | 1–6, 10, 11 PASSED; 7 FAILED on F's table alone (K217) | the same |

Every count comes from the same command, `proofs/compare/run conform
20261215`, run from the worktree's root:

- **Before:** `proofs/.lake/scratch/n2-before.txt`. It is the same as the
  kept `proofs/compare/conform-run.txt` at `8302e449` line for line, apart
  from the time it took and the name of a temp directory. So it prints what
  `R4/gate-2.md`, section 2, says, and the work went on.
- **After:** `proofs/compare/conform-run.txt` at `66888705` (a copy of
  `proofs/.lake/scratch/n2-after.txt`).

There are 290 histories that differed before. 288 of them are now the same
at every act compared. The other two hid a second cause behind the sign-in
(below). That answers gate 2's open point: "whether a history the sign-in
already marks hides another cause after its first difference".

## The check

`join/signed-in?` in `proofs/compare/src/softland/compare/conform/join.clj`
is a pure function of the base's policy and the act. The sender has to come
through a sign-in way that the policy holds. Under `Table.v3`, a stored
reaction is let through with no way. This is the frozen core's `Backed`
(`proofs/Machine/Core.lean` at `af839ec6`, line 1910):
`(t.causes && a.sender.who.isReaction) || si.ways.contains
a.sender.verifier`.

- **Which policy.** The policy is read at the act's judging point, the same
  `policy-at` point that D gives every edition. `Table.v3` has
  `signInAtJudging` on, so `judge` reads `base.at now.base`, and
  `BaseRecord.at` reads the newest policy for a later point. The brief says
  "at the act's base point". That is the core's reading when
  `signInAtJudging` is off, as in `Table.page`. Under `.v3` it is the
  judging point. `pairs/revoked-recW` tests the difference: the act is
  stamped at base point 3, way 8 was taken away at point 1, and both sides
  now refuse.
- **Where it is asked.** In `join/standing`, after what the judge's Live
  reads (`names-hers?` and `voice-counts?`), and before every other part of
  standing. So it also comes before the not-built making of a lane, the
  code's checks (`code-fault`) and F's refusers. In `Backed` the sign-in is
  the third conjunct, and all of `Backed`'s conjuncts give the same word,
  `backed`. Only `placed`, the first conjunct, gives `code`, and D asks
  `placed?` before the edition. A refusal here is therefore
  `[:refused :backed]`.
- **No pass for anyone else.** `:system` and agents get no way of their
  own: the core lets through only a reaction. The run's old label let
  `:system` through. No act of `:system` through a way the base does not
  hold differs in this run.
- **Red first** (`proofs/.lake/scratch/n2/red-before.txt`, then
  `red-after.txt`, from `n2/red.clj` run through `n2/step` on the
  smallest histories of the before-run):
  - Before the check, all 3 differ. `pairs/closed-mustTake~…` at act 2
    (machine `refused.backed`, step `taken`). `pairs/revoked-recW~…` at
    act 1 (the same). `pairs/e3-readFable1Red-3~…` at act 1 (machine
    `refused.backed`, step `refused.code`: an act that does nothing,
    refused by the code before the check existed).
  - After the check, all 3 are the same at every act.
- **The cause label** (`l2.clj`, its own commit). "sign-in" was named ahead
  of `order` because the step never asked it. It is no longer named ahead,
  and its text now says that a difference fitting it is one of the point
  the policy is read at. Nothing in the after-run fits it.

Commits on `path2/conformance`:
- `889ffb2c`: the check.
- `3f47f50e`: the label.
- `66888705`: the run.

`proofs/pairs.err` is still untracked and is not mine.

## What is left, by Round 3's causes

- **(a) The frozen core: 0.** No line goes to the form of
  `R4/next-edition.md`.
- **(b) A build's own: 1 + 1, build C.** These are h326 and n326, act 7 in
  each. Smallest: `h326~0.0~…~9.0`, shown with its case text in
  `conform-run.txt`.
  - The act: p3 sends an "I am here" on the fixed path and stands on
    nothing. In the whole history she holds the live ownership 101, which
    has a seat in the owner state.
  - The machine refuses it `backed`. `.here` is started by `herself`, which
    is `ownsNow`: the act stands on an ownership she holds (Core 991, 1844;
    law 59, standing only from the ids the act names).
  - The step takes it. C's `silence/here-checks` `:not-an-owner` reads her
    seat in the current owner state (`seat-of-person`, law 21's "while she
    is an owner"), not an ownership among `:stands`. This is C at
    `e4b58322` on `path2/voices`.
  - C's challenge has the same check, `challenge-checks` `:not-an-owner`.
    The machine starts a challenge by `oneOwner`, which is also `ownsNow`.
    No difference shows it in this run.
  - Traced (`n2/h326.clj`, output `n2/h326-out.txt`). With the check
    stubbed out, h326 first differs at act 4: way 9, machine
    `refused.backed`, step `refused.limit`. With the check built, acts 1 to
    6 are the same and act 7 is the first difference.
  - Not checked: why sentence 4's 10,000 cases of C do not show this.
    Probably C's generator always cites her ownership. I did not read it.
  - This is a line for C's branch, not a change to it.
- **(c) A check not built:**
  - The sign-in: 0.
  - A key's signature: 0.
  - The making of a lane and an upload's hold are still counted as not
    built and not compared: uploads 319 + 77 in sentence 9; in sentence 8,
    the making of a lane 25 + 7 + 4 + 12, uploads 12 + 2 + 2, and one
    change of the policy by its hand (`conform-run.txt`, lines 128 to 132).
- **(d) The harness's own: 0.**

## Who carries the check when the store is built

Brief H, the store's gate. The check here is a stand-in for it.

- `R4/H-design.md` §14 ("The sender"): "the gate checks the id's half,
  holds `:who` equal to the party of the door's sign-in outcome, and reads
  in the copy that the sign-in way is live at the point (law 30)".
- Brief A's door does not decide it. The door stamps the outcome
  (`:signed-in {:who :verifier :at}`, `R4/shapes.md`, F3 and its table) and
  holds `:signed-in-is-the-sender` (sentence 11). Whether that way is
  live at the judging point is read from the base's policy, which the gate
  holds a copy of.
- When H is built, its step replaces `join/signed-in?`. The harness should
  then ask H's check and drop its own.

## Task 5: `Table.v3` against `Table.v5` (counted, not built)

The builds are held under `.v3`. The run logs every case where the
machine's verdicts differ between the two tables (`MACHINE_V5`, Conform's
`v5Differs`). Counted from the before-run's log
(`proofs/.lake/scratch/n2/v5-before.txt`, 11,560 lines, 5,712 distinct
cases), matched against the cases each sentence draws (`n2/v5sort.clj`,
output `n2/v5sort-out.txt`):

| Where | Cases that differ |
|---|---|
| Sentence 3, B | 188 of 10,000 |
| Sentence 4, C | 880 of 10,000 |
| Sentence 5, D | 1,734 of 10,000 |
| Sentence 6, E | 13 of 10,000 |
| Sentence 7, F | 1,904 of 10,000 |
| Sentence 8 | 92 of 463 (run 3's 41, guards 23, `_false` 6, edition 3's 18, `.v5` guards 4), as in `R4/harness.md` |
| Sentence 9 | 200 of 906; 59 of 255 new kinds |
| Sentence 11 (A's `gen-` cases) | 200 of 906 (the same histories with an act drawn in) |

The log also holds the shrink candidates, 167 + 101; they are not counted.

**What the differences rest on.** I read four by hand: c23, d5, f22, h11.

1. **An item id used twice.** Under `.v3`, a start whose id is already
   started is refused `live`. Under `.v5` the id is made from the act, so
   no reuse can happen. Example: h11, act 4 starts 620, which act 2 already
   started (`refused.live` against `taken`). In sentence 9, 90 of the 200
   first differ as `refused.live` → `taken`.
2. **A name for an id the act chose.** Examples: the voice in c23 names the
   act's content with start id 900, and `.v5` asks for the content with
   the made id; the owner state in f22 seats ownership 11, which the same
   act starts. Under `.v5` these name nothing. Level 1 judges `.v5` with
   no ids carried (`Conform/Main.lean`, `v5Differs`, its `else` branch).
   For whole histories, `toV5` carries `src`, `replaces`, stands, ends and
   a voice's `.names` payload. A good part of level 1's count is therefore
   the harness asking `.v5` the `.v3` case, not a difference of the two
   tables' rules. I did not count how much.
3. **An agent's start sent by someone other than the agent's person**
   (Core 1676). The generator's agents are made from no person (`aN`).

A rough sort by script: an act that names its own start's id; a start held
by an agent; neither. B 16 / 39 / 133, D 1,110 / 104 / 520, F 942 / 177 /
785, sentence 9 117 / 6 / 77, sentence 8 3 / 29 / 60. It does not see
payloads (seats, a voice's content), so "neither" holds some of kind 2.

**What holding B to F under `.v5` through A's door would take:**
- **The ids.** Each act's starts are given the door's ids. A makes an
  item's id from the act's id and its index (`door/ids.clj:122`, a hash).
  The machine names the same pair `<act id>#<index>`, which both case
  texts already read and write (`Text.lean`; `text.clj` keeps it as an
  opaque string). The harness maps one to the other by the pair, as
  sentence 11 does for act ids.
- **The names.** Every later name of a made item is carried in the Clojure
  generator, as `toV5` does on the Lean side: `src`, `replaces`, stands,
  ends, an owner state's seats, a voice's content. The generator draws
  `:fresh` numbers and names them later, so it would draw act ids and name
  `<act>#<i>` instead. Level 1 needs the act's own names carried too.
- **The agents.** Agents are made from a person (`a<p>_<n>`, law 60). The
  generator's `aN` goes, and the `.v3` cases of an agent's start sent by
  another stop being drawn as lawful.
- **The machine's side.** `Ask.lean` and `run` switch from `.v3` to `.v5`.
  Then the `.v5`/`.v3` count is no longer needed.
- **Two processes.** A's `act.clj` is the new form, and B to F load
  today's, so A runs in a JVM of its own (`a.clj`). Either the cases go
  through A's JVM first and come back with the made ids, which B to F then
  read, or B to F move onto A's form. The second is their builders' work,
  not the harness's.
- **Not checked:** whether B to F take a string id everywhere they take a
  number today (sorting or arithmetic on ids). I did not read the builds
  for it.

## What was checked and what was assumed

**Checked:**
- The before-run against gate 2, section 2: line for line, as above.
- The red: 3 histories before the check and after it.
- The after-run: all ten sentences.
- h326's two first differences, with and without the check.
- C's `here-checks` against Core's `herself`/`ownsNow`.
- A's id function.
- The `.v5` counts, from the run's log.

**Assumed, not checked:**
- That D asks `placed?` before the edition on every act, so a refusal
  from the sign-in is never one the machine would call `code`. I read it
  in D's `verdict` (`editions.clj` at `b980d645`) and did not test it.
- That the sign-in is the only check of `Backed` the step was missing on
  these histories. The run shows 0 differences left of that kind, but it
  draws only ways 7 and 9 (`gen.clj:323`: way 9 one time in twenty).
- Why level 1 of C does not show h326's cause.
- What share of level 1's `.v5` count is the harness's own (kind 2 above).

No source was edited while a run had a step to start: the before-run ended
before the first edit, and the after-run started after the last. Every
edit went through the Edit tool. Scratch files are under
`proofs/.lake/scratch/n2/` in the worktree.
