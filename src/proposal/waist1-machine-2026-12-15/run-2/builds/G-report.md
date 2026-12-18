# G · `path2/conformance`: the report

Written 15 December 2026 by the session that carried out brief G. Every line
is a session's. Nothing here is decided.

## Done or not

Done. The ten sentences ran, the red runs are shown, and every difference is
below with its smallest case.

- Sentences 1, 2 and 10 PASSED.
- Sentences 3 to 9 FAILED. Each fails on true differences between a build and
  the machine, sorted below by what they rest on. None of them was mine to
  turn green, and none comes from a fault in the harness that I know of. The
  places where the harness chose something are under "What I assumed".
- Each of 3 to 9 was shown red on a copy of a build with one rule taken out.
- Branch `path2/conformance`, worktree
  `/mnt/data/projects/Softland-path2-conformance`, made from `main` at
  `74459f92`, which holds `Table.v3`. The harness is commits `6beb786e` and
  `ffa144b5`. This report is committed after them, and the reply gives that
  commit's id. Nothing is pushed or merged.

To run it, from the worktree's root: `proofs/compare/run conform` (seed
20261215), or `proofs/compare/run conform SEED`. It builds `m0` and
`machine`, takes about two minutes, and exits 1 while any sentence fails.
The whole output of the run this report reads is
`proofs/compare/conform-run.txt` (2,509 lines). It holds every kind of
difference with its smallest case. Below there is one smallest case for each
cause.

## The files

All new unless marked.

- `proofs/Conform.lean` and `proofs/Conform/`, the Lean side. The one program
  is `machine`.
  - `Text.lean`: the text of a case, line by line. This is the only thing
    the two sides share.
  - `Ask.lean`: each question, answered by the machine's own function on
    `Table.v3`.
  - `Pairs.lean`: the 222 distinct histories of `Machine/Pairs.lean` that are
    stated for `Table.v3`.
  - `Main.lean`: `machine ask` (cases on standard input, answers on standard
    output), `machine table` (the entries of `Table.v3`), `machine pairs`
    (the histories as case text, each read back as itself).
- `proofs/lakefile.toml` (changed): one library `Conform` and one program
  `machine` added. Nothing else changed.
- `proofs/compare/builds.edn`: for each build its branch, the commit of its
  code, the commit of its report, and each copied file with its SHA-256.
- `proofs/compare/run` (changed): two modes added, `conform` and `copy`.
  `replay`, `sweep` and `fixture` run exactly as before.
- `proofs/compare/src/softland/compare/conform/`, the Clojure side:
  - `text.clj`: the case text;
  - `machine.clj`: the one place that runs the Lean program;
  - `gen.clj`: the generators;
  - `engine.clj`: the level-1 comparison, the bound on a case's size, and the
    shrinking;
  - `b.clj` to `f.clj`: each build's forms, questions, kinds and causes;
  - `join.clj`: the step of level 2;
  - `l2.clj`: the histories and their causes;
  - `main.clj`: the ten sentences and the red runs.
- `proofs/compare/conform-run.txt`: the output of the run.
- Not committed (under the ignored `out/`): the copies of the builds in
  `proofs/compare/out/builds/<X>/`, the copies with one rule taken out in
  `proofs/compare/out/mutants/`, and level 0's output in
  `proofs/compare/out/conform-level0.txt`.

## The five builds as compared

| Build | Branch | Code | Report | Files copied |
|---|---|---|---|---|
| B | `path2/stands` | `9c46e7d4` | `d7480be7` | `gate/stands.clj`, `stands_proof.clj` |
| C | `path2/voices` | `56bede8d` | `097a5609` | `gate/voices.clj`, `gate/silence.clj`, `gate/signing_keys.clj`, `voices_proof.clj` |
| D | `path2/line-editions` | `7e4859cb` | `02951cc2` | `record/judged.clj`, `gate/editions.clj`, `gate/live.clj`, `editions_proof.clj` |
| E | `path2/read-cover-fence` | `0663b086` | `d640bed7` | `read_path/cover.clj`, `read_path/fence.clj`, `cover_fence_proof.clj` |
| F | `path2/allowed-intents` | `7937ab08` | `f0103f1f` | `gate/kinds.clj`, `gate/allowed.clj`, `intents.clj`, `allowed_proof.clj`, `intents_proof.clj` |

That makes 18 files, taken with `git show <code commit>:<path>`. Each report
says that all its sentences pass. Their red runs cover B's sentences 1 to 12
of 14, all 14 of C's, D's 1 to 14 of 16, all 12 of E's, and all 17 of F's
but 13, which F's brief leaves without one. No build was unfinished, so each
is compared whole. I ran no merge, no cherry-pick and no
checkout of their branches, and wrote nothing into their worktrees.

## What I read

- `CLAUDE.md`, `src-store/CLAUDE.md`, `NOW.md`.
- Brief G whole, and briefs B to F for each build's inputs and forms.
- The five build reports, through `git show`.
- `run-2/mend-core-report.md` whole, section 6 among it.
- `proofs/LAWS.md` whole.
- `proofs/MACHINE.md`: sections 4 and 5 (the act; the verdict), section 10
  (reading) and the summary table; the rest only by search.
- `proofs/Machine/Core.lean` whole, `proofs/Machine/Pairs.lean` whole, and
  the head of `Statements.lean`.
- The harness of 10 and 11 December: `proofs/compare/run`, `main.clj`,
  `fixture.clj`, `text.clj`, and `proofs/Softland/M0/{Main,Text}.lean`.
- The store's `act.clj` (party kinds) and `deps.edn`.
- Every copied file of the five builds.

## What I ran

- `git worktree add -b path2/conformance /mnt/data/projects/Softland-path2-conformance main`.
  `Core.lean` there holds `Table.v3`.
- In `proofs/`: `lake build m0 Machine.Core Machine.Statements Machine.Pairs`
  was green, and so was `lake build Conform machine`. `lake build Machine` is
  red on `main` while another session finds the proofs again. I built only
  the modules I read from.
- Level 0 by hand first: `proofs/compare/run replay` on each history,
  `proofs/compare/run sweep small 1`, and the same sweep from `s1`.
- `proofs/compare/run conform`, six times while I finished the harness. The
  last run is the one recorded. Each run with the same seed gives the same
  output, apart from the name of a temporary folder.
- Inside the run, for sentence 10: `strace` on `machine ask`, run with an
  empty environment in an empty folder.

## The ten sentences

From `proofs/compare/conform-run.txt`, seed 20261215.

| # | Result | Numbers |
|---|---|---|
| 1 | PASSED | 24 of 24 histories replay the same on both sides. `sweep small 1`: 99 states, 244,887 pairs, 0 differences. The same sweep from `s1`: 91 states, 235,083 pairs, 0 differences. |
| 2 | PASSED | 18 files, each equal to the file at its commit and to its SHA-256 in `builds.edn`. |
| 3 | FAILED | B: 10,000 cases (the small ones of the first 12,467 drawn), 138,218 questions, 369 differ. |
| 4 | FAILED | C: 10,000 cases (of 10,077 drawn), 67,425 questions, 1,549 differ. |
| 5 | FAILED | D: 10,000 cases (of 10,516), 60,000 questions, 268 differ. |
| 6 | FAILED | E: 10,000 cases (of 10,000), 51,629 questions, 652 differ. |
| 7 | FAILED | F: its table has 23 entries, and 8 fields differ from `Table.v3`. 10,000 cases (of 10,295), 60,000 questions, 765 differ. |
| 8 | FAILED | Pairs: 222 histories, 734 acts. 715 compared, of which 679 are the same and 36 histories differ. 7 acts come after a difference and 12 are not built. |
| 9 | FAILED | Generated: 906 histories, 10,010 acts. 6,448 compared, of which 5,902 are the same and 546 histories differ. 3,325 acts come after a difference. Not built: 237 uploads. |
| 10 | PASSED | `machine ask` opens only system libraries, `/proc`, `/sys`, `/dev/urandom` and the locale. It gives the same answers in an empty folder with an empty environment. The Clojure side read 29 files, none of them Lean. Its classpath holds no Lean. |

Sentence 1: `s1-her-lane-and-a-yes.txt` names a yes of the world
(`exact:#1`) and holds no `yes` line, so it cannot be replayed. It is a start
for a sweep, and it is swept from, as on 11 December. The other 24 histories
are replayed, `s2` among them.

## What I assumed

### The case and each build's forms

- I made the text of a case (`Conform/Text.lean`, `text.clj`). A case holds
  the items started, each with its place and stamp; the ids ended; the
  clocks; the line's record; the base's policies by base point; the acts;
  and the questions. Each build's namespace turns the same data into that
  build's forms. Neither side loads the other's code.
- **B.** The machine's right has one bit for the right to give, and B's
  `:give` is a set. A right with that bit is `#{:see :write :give}` for B,
  and one without it is `#{}`. B's form has no part inside a right; the
  place of the act or item stands for it.
- **C.** C keeps an ownership as a seat of the owner state and not as an
  item. A challenge names the ownership of the person it is against, in the
  owner state that was current when it was taken.
- **D.** D keeps no time on a part's clock. Law 7 names a base point and an
  edition for a part, so a judging point in a part is compared on those two.
  In these cases, 12,441 judging points in a part have a time other than 0
  on the machine's side, and that time is not compared.
- **E.** The rows `seenBy` gives are compared as a set. The receipts of
  refused acts are compared in the record's order. E has no function for the
  receipt of a taken act, so those are not compared.
- **F.** `allowed` is asked only of an act that `Live` and `Backed` take, as
  the machine's `judge` asks it. An act is also left out when it is turned
  away by a check of the code that D or C holds (an act that does nothing,
  two items in one slot, an unlawful owner state, the owner checks). Of
  30,000 questions, 18,854 were asked. The rest: `skip.backed` 9,518,
  `code.empty` 919, `skip.live` 536, `code.owner` 173.

### Inputs set to `Table.v3`, and inputs with no field in the Lean

| Build | Set to `Table.v3` | No field in the Lean (value used) |
|---|---|---|
| B | `:chain-ceiling` is `maxChain` (8). `:max-chain` is the policy's `maxLends`. `:one-owner-may {:give true :end-ordinary true}` follows `ownerGive`. | `:covered-by?` (equality). `:own-agent?` (always her own): the machine keeps no record of whose an agent is. |
| C | `:wins?` is the weights against T. `:answers :here-or-voice`. `:voice-dies-with-its-state?` on. `:voice-can-be-taken-back?` on. `:voice-can-be-lent?` off. `:first-key-means :first-ever`. `:close-takes` at its default, which is what `closedTakesSilence` lets through. `:signed-in?` and `:holds-a-key?` are read from the case's policy. `:takes-T?` at its default, law 52's list. | `:margin` (0), `:may-send?` (anyone), `:borrows-from?` (never), `:base?` (a lane). |
| D | `:max-causes` is `maxCauses` (8). `:refuse-an-act-that-does-nothing?` is `refuseEmpty` (on). `:a-refused-act-uses-its-id?` is on (`Line.step`). `:stale-in-live?` off. `:kinds` is each entry's `sits` and `naming`, from `machine table` at level 1 and from F's table at level 2. `:made-by?` is the machine's `Act.idOk`. `:reaction?` is its party kind. | `:base?` (off: these are lanes). |
| E | `:may-see?` and `:owner?` belong to other builds. Here they are the machine's answers for the case. | `:newest` and `:at-a-layer-she-may-not-see`. Neither is read by the two questions. |
| F | `:ceilings :facts` is `maxAct` (16). `:stale` is the table's `stale` (latest). `:who-may-make-a-lane` and `:holds-the-right?` are the policy's `lanesByRight` and `makers`. `:close-takes` at its default. | `:ceilings` `:based-on`, `:value-bytes` and `:act-bytes` (F's numbers kept; the machine has only `maxAct`). |

### Level 1

- **A function of another build is the machine's answer.** It comes in as
  the machine's answer to an input question of the case (a tag that starts
  with `x`): for D, `stands?`, `released?` and the verdict of the rules
  edition; for E, `may-see?` and `owner?`; for F, its view. So each build is
  held to the machine on its own rules only.
- **The bound on a case.** At most four parties, three parts and twelve
  items. `:system` is not counted, since law 23 makes it only the name the
  software writes under, and the base's policy is not counted either. The
  generators draw a little wider, and a case over the bound is left out
  (`engine/small?`). Each line of the run says how many cases were drawn.
- **Sound states.** Every item a case starts from has its source, and a lane
  has an owner state. The questions on T (`wins`, `silence`, `page`) use
  owner states whose seats are distinct persons. The question on lawful
  states also draws states that break the laws: a person twice, a weight of
  0, a T of 0.
- **Shrinking.** It takes out one item, ended id, clock, record entry or
  cited id at a time, while the same kind of difference stays at the same
  question. It keeps the state sound: an item that something names stays,
  and so does the latest owner state.
- **Kinds and causes.** A kind is the question with both answers and a few
  facts of the case. A cause is the harness's reading of what a kind rests
  on. Every difference of every build fits a cause; none is "other".

### Level 2: the step put together

This join is the harness's own, not brief H's. It is in `join.clj`.

- **D first.** D's `arrive` holds the record of ids, the act's form and
  cause, Live, where the act sits and its slots, and the clocks. Its
  `:stands?` is B's `stands?`, and its `:released?` is B's `released?`.
- **Then standing, by F's table.** A give, a lend or a release is B's
  `may-start`. A row is B's `holds` (write on the part). The end of a
  permission is B's `may-end`. The owner act, the close, a voice, a
  challenge, an "I am here", the taking back of a voice, a key, the end of a
  hold or a vault entry, and a change of the policy by T are C's `judge`. A
  one-owner start (rule, limit, setting) asks C whether the sender holds a
  seat. An end of a kind nobody may end is refused.
- **Then F's refusers.** C says whether the lane is closed and whether an
  act rests on silence. B says may-see and the root person. D's slots give
  the latest limit and rules. F's own `count-for` runs over the acts the
  step took, seeded from the first state. The policy is the one at D's
  judging point.
- **Sign-in and signature.** No build of B to F checks a sign-in way or a
  key signature. The step takes `:signed?` for C from the policy's keys and
  asks nothing about the way.
- **Not built.** An act whose rule no build wrote is "not built". It is
  counted and not compared, and the line takes it exactly when the machine
  took it, so that later acts can still be compared.
- **First difference.** A history is compared up to its first difference.
  The acts after it are counted, not compared.
- **Which Pairs histories.** "Stated for `Table.v3`" is read as every
  history that `Pairs.lean` runs on `Table.v3` itself: 224 named, 222
  distinct. Left out: variants of the table, `Table.page`, and the base's
  own line.
- **Generated histories.** Each has 5 to 9 items before its first act, and
  8 to 14 acts.
  - About 15% of acts carry a flaw: a foreign id, a reused id, an end of an
    id never started, an extra cited id, a duplicate start, or a random
    place.
  - About 5% of acts come through a sign-in way the base does not hold.
  - These histories are not held to level 1's bound: they reach 6 parties
    and 3 parts.
- **Causes.** A cause of level 2 is the first in `l2/causes` that fits.
  Where both sides refuse under other names, the cause is `order`, with one
  exception: when one side refuses in Backed and the other only in a
  refuser after it, the cause is the rule of Backed that one side holds and
  the other does not. The making of a lane and a person's record are named
  first.

### Sentence 10

- **The Lean side.** `strace` lists every file that `machine ask` opens.
- **The Clojure side.** `slurp`, `io/reader` and `io/input-stream` are
  wrapped to record each path read, and the classpath is printed.

## Every difference, with its smallest case

Each cause gives its count, what each side says, the law that speaks to it,
and which side follows that law. "For Sid" marks a cause where the laws do
not say. Each block is a smallest case as the run prints it, with the input
questions left out. In the text:

- an item is `id kind holder payload slot source hangs replaces place stamp`;
- a right is `right/<part>/<s|-><w|-><g|->`;
- an owner state is `owners/<T>/<timer>/<signatures>/<ownership:person:weight,…>`.

### B, sentence 3: 369 differences in 7 causes

`stands`, `chain` and `root` agree on every question. Every difference is in
"may she start" or "may she end".

**lend-to-system, 98.** A lend to `:system`. The machine takes it; B refuses
it (`:cannot-hold`). Law 23 says "`:system` owns nothing and holds nothing",
so **B** follows it.

```
item id=101 kind=ownership holder=p2 ...
item id=100 kind=ownerstate holder=sys pay=owners/4/1/0/101:2:1,102:4:3 ...
item id=302 kind=ownerstate holder=p1 pay=owners/5/1/0/101:2:1,102:4:3,301:1:1 ... replaces=100
act 1 who=p2 place=part6 stands=101
astart 1 id=600 kind=lent holder=sys pay=right/6/--g src=101 hangs=1
start 1: machine "yes", B "no" (:cannot-hold)
```

**uncited-ownership, 88.** An owner ends a permission without standing on her
ownership. B lets her end it as an owner (law 28). The machine reads her
standing only from what the act stands on (`MACHINE.md` section 5), so it
does not know her as an owner. No law says that an act names what it stands
on. **For Sid.**

```
item id=101 kind=ownership holder=p4 ...    item id=102 kind=ownership holder=p2 ...
item id=100 kind=ownerstate holder=sys pay=owners/4/-/0/101:4:3,102:2:3 ...
item id=302 kind=given holder=p1 pay=right/5/s-- src=101 place=part5
act 2 who=p2 place=part5 stands=- ends=302
end 2: machine "no", B "yes" (:owner)
```

**self-lend, 62.** A lend to its own sender. B refuses it (`:to-herself`);
the machine takes it. The machine refuses a give to herself and not a lend
(`MACHINE.md` section 5; the mend's late change says "nobody gives to
herself"). Law 24 says "Nobody raises her own standing", and a lend to
herself hangs on its source and raises nothing. No law forbids it. **For
Sid.**

```
item id=103 kind=ownership holder=p3 ...
item id=100 kind=ownerstate holder=sys pay=owners/5/-/0/101:4:2,102:2:3,103:3:1 ...
act 1 who=p3 place=part6 stands=103
astart 1 id=600 kind=lent holder=p3 pay=right/6/swg src=103 hangs=1
start 1: machine "yes", B "no" (:to-herself)
```

**foreign-cite, 59.** The act stands on a right that its sender does not
hold. The machine refuses it ("She holds each right she stands on",
`MACHINE.md` section 5). B decides from what she holds and reads nothing
else the act cites. No law speaks of what an act names as standing on.
**For Sid.**

```
item id=101 kind=ownership holder=p2 ...
item id=100 kind=ownerstate holder=sys pay=owners/1/-/0/101:2:2 ...
item id=301 kind=lent holder=p2 pay=right/6/s-g src=101 hangs=1 place=part6
item id=305 kind=lent holder=p1 pay=right/5/sw- src=101 hangs=1 place=part5
act 2 who=p1 place=part5 stands=301 ends=305
end 2: machine "no", B "yes" (:holder)
```

**uncited-source, 25.** The source of a give, lend or release is not among
what the act stands on. The machine refuses it, because it reads standing
only from what the act stands on. B reads the source that the started item
names. This is the same question as the two above. **For Sid.**

```
item id=102 kind=ownership holder=p3 ...
item id=100 kind=ownerstate holder=sys pay=owners/4/9/0/101:4:2,102:3:3 ...
act 1 who=p3 place=part5 stands=-
astart 1 id=600 kind=lent holder=p4 pay=right/5/-wg src=102 hangs=1
start 1: machine "no", B "yes"
```

**empty-right, 20.** A give or lend of an empty right to another person, by
one who may not give. B takes it, since nothing passes. The machine refuses
it, since giving to a person needs the right to give. Law 24 says "Passing a
right to another person needs the right to give it"; whether passing nothing
is passing, the laws do not say. **For Sid.**

```
item id=101 kind=ownership holder=p3 ...
item id=100 kind=ownerstate holder=sys pay=owners/3/-/0/101:3:2,102:2:1 ...
item id=304 kind=given holder=p4 pay=right/5/s-- src=101 place=part5
item id=305 kind=given holder=p2 pay=right/5/s-- src=304 place=part5
act 1 who=p2 place=part5 stands=305
astart 1 id=600 kind=given holder=p4 pay=right/5/--- src=305
start 1: machine "no", B "yes"
```

**release-to-agent, 17.** A release to an agent. B takes it; the machine
refuses it. Law 45 and section 6 of the mend report make a release a
person's, to a stored reaction. B's comment says the same, but its check
`borrower?` takes any party that is not a person. Its report names this as a
missing shape: no page writes a stored reaction as a party. The **machine**
follows law 45.

```
item id=101 kind=ownership holder=p1 ...
item id=100 kind=ownerstate holder=sys pay=owners/1/7/0/101:1:1 ...
item id=305 kind=ownerstate holder=p1 pay=owners/1/7/0/101:1:1 ... replaces=100
act 1 who=p1 place=part6 stands=101
astart 1 id=600 kind=release holder=a10 pay=right/6/s-- src=101 hangs=1
start 1: machine "no", B "yes"
```

### C, sentence 4: 1,549 differences in 4 causes

`lawful`, `wins`, `silence` and `page` agree on every question. Every
difference is in "is this T-act backed" or "has her time run out".

**cited-voice-not-for-it, 1,205.** The act cites a voice that does not agree
to it under the current owner state: a dead voice, or one for another act.
The machine refuses the act. C counts the live voices that name it, and
takes the act if they reach T. Law 53 says "It is taken only if the live
voices that name it reach T", so **C** follows it.

```
content c1 place=fixed ends=99                 (the close)
item id=101 kind=ownership holder=p1 ...       item id=99 kind=lane holder=sys ...
item id=100 kind=ownerstate holder=sys pay=owners/1/-/0/101:1:3 ...
item id=301 kind=voice holder=p1 pay=names/c1/100 src=101     (given under 100, now dead)
item id=303 kind=ownerstate holder=p1 pay=owners/2/-/0/101:1:3 ... replaces=100
item id=304 kind=voice holder=p1 pay=names/c1/303 src=101     (live)
act 1 who=p1 place=fixed stamp=0.0.25 stands=301,304 ends=99
tbacked 1: machine "false", C "true"
```

**uncited-voices, 179.** A live voice that agrees to the act is not among
what the act cites. C counts it; the machine counts only the voices the act
cites. Law 53 says "the live voices that name it", so **C** follows it.

```
content c1 place=fixed ends=99
item id=101 kind=ownership holder=p3 ...       item id=99 kind=lane holder=sys ...
item id=100 kind=ownerstate holder=sys pay=owners/1/-/0/101:3:3 ...
item id=303 kind=voice holder=p3 pay=names/c1/100 src=101
act 1 who=p3 place=fixed stamp=0.0.21 stands=100 ends=99
tbacked 1: machine "false", C "true"
```

**owner-act-off-state, 148.** An owner act names the current owner state by
`:replaces` and does not stand on it. The machine refuses it: "An owner act
stands on the current owner state and names it" (`MACHINE.md` section 5).
C asks only that it names it. Law 17 says "names". Whether an act must also
stand on what it names is the "stands on" question again. **For Sid.**

```
content c1 place=fixed ends=-
cstart c1 id=900 kind=ownerstate holder=p1 pay=owners/1/4/0/101:4:1 replaces=100
item id=101 kind=ownership holder=p4 ...
item id=100 kind=ownerstate holder=sys pay=owners/1/4/0/101:4:1 ...
item id=307 kind=voice holder=p4 pay=names/c1/100 src=101
act 1 who=p4 place=fixed stamp=0.0.14 stands=-
astart 1 id=900 kind=ownerstate holder=p1 pay=owners/1/4/0/101:4:1 replaces=100
tbacked 1: machine "false", C "true"
```

**reseated, 17.** A challenge against a person who was then removed and
seated again under a new ownership. The machine holds the challenge against
the person, so her time has run out. C holds it against the ownership she
held when it was taken, so her time has not. Law 21 speaks of challenging an
owner. Law 26 makes a new permission new ("Ended is ended"). The laws do not
say whether a challenge outlives a seat. **For Sid.**

```
item id=100 kind=ownerstate holder=sys pay=owners/6/6/0/101:3:3,102:4:3 ...
item id=301 kind=challenge holder=p3 pay=person/4 stamp=0.0.2
item id=306 kind=ownerstate holder=p1 pay=owners/2/6/0/101:3:3 ... replaces=100      (p4 removed)
item id=307 kind=ownership holder=p4 ... stamp=0.0.11
item id=308 kind=ownerstate holder=p1 pay=owners/4/6/0/101:3:3,307:4:2 ... replaces=306   (p4 seated again)
timedout 307 0.0.27: machine "true", C "false"
```

### D, sentence 5: 268 differences in 2 causes

`live` and the judging point agree on every question, with a part's time
left out as said above. Every difference is in what the line says to an
act.

**order, 244.** Both sides refuse, under different names. D asks first
whether the act does nothing, then its cause, then Live, then where it sits
and its slots, then the rules edition. The machine asks first the record
(the act's id, a cause true to the record), then Live, then Backed, where a
misplaced act is refused in the code's name. After those come its
refusers, where the code's own checks are (an empty act, two items in a
slot, a lawful state). The laws do not order the functions;
`MACHINE.md` section 5 does. A receipt shows the name. **For Sid.**

```
item id=100 kind=ownerstate holder=sys pay=owners/3/-/0/101:2:2,102:4:1 ...
act 1 id=P.r7.901 who=r7 place=part6 stands=- ends=- cause=-     (a stored reaction, no cause, nothing done)
answer 1: machine "judged.refused.backed", D "judged.refused.code" (:does-nothing)
```

**cause-chain, 24.** A stored reaction's act whose cause states a chain
that is not one longer than its cause's. The machine refuses it in the
code's name; D does not check it. D's report says its record keeps no chain,
a missing shape. Law 44 says "A chain of causes has a maximum length", and a
chain the gate does not check can be stated short. The **machine** follows
law 44.

```
item id=101 kind=ownership holder=p1 ...
item id=100 kind=ownerstate holder=sys pay=owners/5/-/0/101:1:3,102:3:3 ...
item id=301 kind=release holder=r7 pay=right/6/s-- src=101 place=part6
act 102 id=P.p1.802 who=p1 place=fixed stands=100,303
astart 102 id=900 kind=ownerstate holder=p1 pay=owners/6/-/0/101:1:3,102:3:3 replaces=100
judged 102 taken 0.0.4 p1
act 2 id=C.r7.P.p1.802 who=r7 place=fixed ends=999 cause=2@fixed@P.p1.802   (its cause has no chain: this is 1, not 2)
answer 2: machine "judged.refused.code", D "judged.refused.live"
```

### E, sentence 6: 652 differences in 2 causes

**row-order, 563.** The same rows in another order. The machine's
`liveRows` appends the replacing write after the rows written later in the
line; E keeps the line's order. As sets they are equal in every case. Law 39
and `MACHINE.md` section 10 leave which row shows as newest to the read. I
read the machine's order as a by-product of how `liveRows` is written.
**For Sid**, as a small matter.

```
item id=303 kind=row holder=p1 pay=row/v9 slot=1.1 place=part6
item id=304 kind=row holder=p1 pay=row/v8 slot=1.1 replaces=303 place=part6
item id=305 kind=row holder=p1 pay=row/v9 slot=1.1 place=part6
liverows part6 1.1: machine "305,304", E "304,305"
```

**agent-receipt, 89.** The receipt of an agent's refused act. The machine
shows it to the person at the root of the agent's lend; E shows it only to
the act's sender and the lane's owners. Law 40 says "by its sender and the
lane's owners and by nobody else". `MACHINE.md` section 10 says that the
machine's reading is wider than the law's word and was the first session's
choice. **E** follows law 40.

```
item id=100 kind=ownerstate holder=sys pay=owners/4/3/0/101:2:3,102:4:1 ...
act 102 id=P.a9.802 who=a9 place=part5 ends=307
judged 102 refused.rule 0.0.0 p3
seen 3: machine "rows=- receipts=P.a9.802~refused.rule", E "rows=- receipts=-"
```

### F, sentence 7: the table, and 765 differences in 3 causes

**The table.** F has the same 23 kinds as `Table.v3`. Eight fields differ,
all of them the end level of a kind nobody may end: cap, global rule,
lanes-by, lend max, limit, owner state, rule and setting. The machine has 0
and F has 1. No verdict reads these fields, because an end of such a kind is
refused in Backed before any level is asked. Levels are `MACHINE.md`
section 6's, and no law speaks of them. **For Sid**, as a small matter.

**silent-voice-level, 521.** A voice for an owner act that has the shape of
a removal by silence. The machine puts it at level 0. F puts it at the level
of the act it names (1) and lets it through a closed lane by name
(`:voice-for-removal-by-silence`). The verdict is the same in every case.
**For Sid**, as a small matter.

```
content c1 place=fixed ends=102
cstart c1 id=900 kind=ownerstate holder=p1 pay=owners/3/-/0/101:1:3 replaces=100
item id=101 kind=ownership holder=p1 ...
item id=100 kind=ownerstate holder=sys pay=owners/4/-/0/101:1:3,102:3:1 ...
act 1 who=p1 place=fixed stands=101
astart 1 id=610 kind=voice holder=p1 pay=names/c1/100 src=101 hangs=1
level 1: machine "0", F "1"
```

**making-seat, 164.** The making of a lane whose one owner is someone other
than its maker, other than the person the base holds at the root of the
agent that made it, or someone who has not signed in. The machine's policy
refuses it. F's policy refuser reads only who may make a lane. Laws 55 ("A
lane is born with one owner: the person who made it, or the person whose
agent made it") and 16 decide it: the **machine** follows them.

```
policy ... signedin=1,2,3,4 lanesbyright=0 makers=-
act 1 id=P.p2.901 who=p2 place=fixed
astart 1 id=10 kind=lane holder=p4    astart 1 id=11 kind=ownership holder=p4
astart 1 id=12 kind=ownerstate holder=p2 pay=owners/1/-/0/11:4:1
allowed 1: machine "policy", F "none"
```

**count, 80.** A limit.

- The machine holds it against the rows, gives and lends that acts of the
  same root person started in the part, plus every item the act itself
  starts. That includes a hold, and it is `n < count + starts`.
- F counts acts.

Section L lists "what a limit may count (law 43)" as open. **For Sid.**

```
item id=103 kind=ownership holder=p2 ...
item id=100 kind=ownerstate holder=sys pay=owners/5/-/0/101:4:1,102:1:2,103:2:3 ...
policy ... cap=1 lanesbyright=1
act 1 who=p2 place=part6 stands=103
astart 1 id=610 kind=row holder=p2 pay=row/v1/77 slot=1.1 src=103
astart 1 id=611 kind=hold holder=p2 src=610
allowed 1: machine "limit", F "none"
```

### Level 2, sentence 8: the histories of `Pairs.lean`, 36 first differences

**making, 22.** D refuses the first owner state of a new lane, because it
names no state that it replaces (D's `naming-kept?`, with the owner state's
`:must`). The machine takes the making, or refuses it for its own reasons
(policy 7, Backed 5). Law 55 makes a lane born with one owner, so the making
starts the lane's first owner state, which has nothing to replace. The
**machine** follows law 55. Because D refuses the making, nothing after it
in these 22 histories is compared.

```
case pairs/make-and-write
act 1 id=P.p4.10 who=p4 place=fixed
astart 1 id=10 kind=lane holder=p4   astart 1 id=11 kind=ownership holder=p4
astart 1 id=12 kind=ownerstate holder=p4 pay=owners/1/-/0/11:4:1 slot=0.0 replaces=-
at act 1: machine "judged.taken", step "judged.refused.code"
```

**order, 5.** As in D. For example `pairs/from-afar-unstarted-release`: a
stored reaction's act stands on ids never started. The machine refuses it in
Live; the step refuses it in Backed, because D asks the cause before Live.
In `pairs/shut-here-stops`, C answers "closed" before it asks whether the
act is backed. **For Sid.**

**persons-record, 3.** D's `:kinds` gives one place for each kind, so a kind
that sits in its holder's record (a key) has no place D admits. D refuses it
in the code's name; the machine refuses `pairs/key-in-unmade-lane` in
Backed. Law 56 makes keys kinds of their own, and the **machine** follows it.
D lacks the form.

**sign-in, 2.** An act through a way the base does not hold at the judging
point. The machine refuses it in Backed; the step takes it, because no build
of B to F checks a sign-in. Laws 16 and 30 decide it: the **machine** follows
them. In `pairs/closed-mustTake`, act 2 is sent by p4 through way 9, and the
policy holds ways 7 and 8.

**self-lend, 1** (`pairs/self-lend`). The machine takes it and the step
refuses it, as in B. **For Sid.**

**replaces-blind, 1.** A row with `:replaces` from a sender who holds write
without see. The machine refuses it in Backed. The step takes it, because no
build checks that `:replaces` needs see. Only F's rule on a stale write reads
the part, and under the meaning "never" it reads nothing. Law 39 says
"`:replaces` … needs see", and the **machine** follows it.

```
case pairs/replaces-needs-see
act 1 who=p3 place=part5 stands=103      astart 1 id=510 kind=rule pay=rule/stale.never
act 2 who=p1 place=part5 stands=101      astart 2 id=372 kind=given holder=p4 pay=right/5/-w-
act 3 who=p1 place=part5 stands=101      astart 3 id=501 kind=row slot=1.1
act 4 who=p4 place=part5 stands=372      astart 4 id=505 kind=row slot=1.1 replaces=501
at act 4: machine "judged.refused.backed", step "judged.taken"
```

**cause-chain, 1** (`pairs/chain-said-shorter`). r8's act states a chain of
1 on a cause whose own chain is 1. The machine refuses it in the code's name;
the step takes it. The **machine** follows law 44, as in D above.

**release-to-agent, 1** (`pairs/release-to-agent`). p4 releases to agent a9.
The machine refuses it; the step takes it, as in B. The **machine** follows
law 45.

### Level 2, sentence 9: generated histories, 546 first differences

| Cause | Histories | Law; who follows it |
|---|---|---|
| sign-in | 172 | laws 16, 30: the machine |
| self-lend | 157 | no law: For Sid |
| order | 117 | no law: For Sid |
| voices-cited | 30 | law 53: C |
| foreign-cite | 26 | no law: For Sid |
| two-of-a-mark | 20 | two voices (13 histories): law 53, C; two "I am here"s (6) or two challenges (1): no law, For Sid |
| count | 11 | section L, open: For Sid |
| part-mismatch | 7 | law 57: the machine; B's form cannot write it |
| uncited-ownership | 6 | no law: For Sid |

Causes that level 1 has already shown are not repeated here. The new ones:

**two-of-a-mark.** One act starts two voices, two "I am here"s or two
challenges. C refuses it; the machine takes it. Law 53 says "A voice is an
act of its own, by one owner", so for two voices **C** follows the law. For
the others the laws do not say.

```
case h146
content c1 place=fixed ends=99
item id=102 kind=ownership holder=p3 ...
item id=100 kind=ownerstate holder=sys pay=owners/4/-/0/101:1:1,102:3:3 ...
act 1 who=p3 key=13 place=fixed stands=102
astart 1 id=620 kind=voice holder=p3 pay=names/c1/100 src=102
astart 1 id=670 kind=voice holder=p3 pay=names/c1/100 src=102
at act 1: machine "judged.taken", step "judged.refused.backed"
```

**part-mismatch.** A right for part 6 is started by an act that sits in
part 77. The machine refuses it in Backed, because the act does not sit
where what it starts sits. B's form has no part inside a right, so the case
reaches B as a right on part 77. Law 57 says "An act has one place". The
**machine** follows it; B's form cannot write this case.

```
case h41
item id=101 kind=ownership holder=p2 ...
item id=100 kind=ownerstate holder=sys pay=owners/4/7/0/101:2:1,102:1:3 ...
act 1 who=p2 place=part77 stands=101
astart 1 id=620 kind=release holder=r7 pay=right/6/s-- src=101 hangs=1
at act 1: machine "judged.refused.backed", step "judged.taken"
```

**voices-cited.** The C causes above, in a whole run. For example, an owner
act stands on the state and cites no voice, while p1's live voice names it.
The machine refuses it; C takes it. **C** follows law 53.

```
case h91
content c1 place=fixed ends=-
cstart c1 id=900 kind=ownerstate holder=p1 pay=owners/2/-/0/101:1:3 replaces=100
item id=101 kind=ownership holder=p1 ...
item id=100 kind=ownerstate holder=sys pay=owners/3/-/0/101:1:3 ...
item id=303 kind=voice holder=p1 pay=names/c1/100 src=101
act 1 who=p1 key=11 place=fixed stands=100
astart 1 id=900 kind=ownerstate holder=p1 pay=owners/2/-/0/101:1:3 replaces=100
at act 1: machine "judged.refused.backed", step "judged.taken"
```

**count.** F counts a release as a giving of a permission. The machine
counts only rows, gives and lends. In `h65`, p3 releases to r7 and then
writes a row under a cap of 1. F refuses the row by its limit; the machine
takes it. **For Sid**; section L leaves it open.

## The red runs

Each run compares the same cases twice: once with the build, and once with a
copy that has one rule taken out. The copy is written to
`proofs/compare/out/mutants/` and loaded in place of the build's own file.
The run shows the smallest case that fails only on the copy. All seven went
red.

| # | Build, file | Rule taken out | Run on | Failing only without it | Smallest case |
|---|---|---|---|---|---|
| 3 | B, `gate/stands.clj` | `falls-with-source?`: what is lent falls with what it was lent from | 2,000 cases | 5,413 questions | `chain 305` of a release from an ownership: machine 1, copy 0 |
| 4 | C, `gate/voices.clj` | `:one-owner-reaches-T-alone` (law 18) | 2,000 cases | 61 | `lawful owners/3/-/1/101:2:1,102:4:3,103:3:1`: machine false, copy true |
| 5 | D, `gate/live.clj` | each id an act ends is started and not ended | 2,000 cases | 181 | an act that ends 999, never started: `live` machine false, copy true |
| 6 | E, `read_path/cover.clj` | a replacing write supersedes every earlier row of its cell | 2,000 cases | 650 | `liverows part5 1.2`: machine "304", copy "301,304" |
| 7 | F, `gate/allowed.clj` | limits reach level 2, the giving of permissions | 2,000 cases | 88 | a lend under a cap of 1: machine `limit`, copy `none` |
| 8 | B, `gate/stands.clj` | `:wider-than-its-source` | the Pairs histories | 2 histories | `pairs/lend-wider`, act 3, a9 lends `swg` from its `-wg`: machine refused.backed, step taken |
| 9 | F, `gate/allowed.clj` | the close refuser (`[:close close-objects]`) | the generated histories | 80 histories | `h30`, a row in a closed lane: machine refused.close, step taken |

Each smallest case is printed whole in `conform-run.txt`, under "Red runs".

## For Sid

### Differences where the laws do not say which side is right

1. **What an act stands on.**
   - B: uncited-ownership 88, foreign-cite 59, uncited-source 25.
   - C: owner-act-off-state 148.
   - Level 2: foreign-cite 26, uncited-ownership 6.

   The machine (`MACHINE.md` sections 4 and 5) reads a sender's standing
   only from the ids the act names as standing on, and refuses an act that
   names a right she does not hold. B and C read standing from the line: the
   source a started item names, her seat in the owner state, and the state
   an owner act names. No law says that an act names what it stands on, or
   must. Brief H's join meets this first: does the act carry that list, and
   is it the only thing a verdict reads?
2. **A lend to herself.** B refuses it; the machine takes it (B 62; level 2:
   1 Pairs and 157 generated histories). Law 24 forbids raising one's own standing, and a lend that
   hangs raises nothing.
3. **An empty right passed to another person** by one who may not give. B
   takes it; the machine refuses it (20). Law 24 does not say whether passing
   nothing is passing.
4. **A challenge against a person who is removed and seated again** (C 17).
   Does the challenge reach her new seat? Law 21 speaks of the owner, and
   law 26 makes the new ownership new.
5. **The order of the checks.** Both sides refuse, and they differ in whose
   name the refusal goes under: D 244, level 2 122. The receipt shows that
   name. `MACHINE.md` section 5 orders the functions; the laws do not.
6. **The order of a cell's rows** (E 563). The rows are the same and the
   order differs. Law 39 leaves which row shows as newest to the read.
7. **Levels.** F gives an end level of 1, the machine 0, for the eight kinds
   that nobody may end. F gives level 1, the machine 0, to a voice for a
   removal by silence (521). No verdict changes in these cases.
8. **What a limit counts** (F 80; level 2: 11). Does it count items or acts?
   Does it count the act's own starts, releases and holds? Section L keeps
   this open.
9. **Two "I am here"s or two challenges in one act.** C refuses it; the
   machine takes it. Two voices in one act are settled by law 53, for C.

### Kinds of act the whole run could not judge

- **An upload (a hold on bytes).** No build wrote its rule. It was not
  built: 12 acts in the Pairs histories and 237 in the generated ones,
  counted and not compared.
- **The making of a lane.** No build wrote the rule that judges its shape:
  one "open", one ownership, and one owner state of one seat. F wrote the
  policy's part of it. D refuses the making first (cause `making`), so the
  run never reached "not built" for it, and nothing after a making was
  compared.
- **Not met in these histories.** These would be "not built" if they came:
  a vault entry, a change of the base's policy by its hand, and the end of a
  hand or of a right to make lanes.
- **The base's own acts.** None of them is in any history of either kind: a
  sign-in way, a cap, a global rule, the longest chain of lends, who may
  make lanes, a hand, a right to make lanes. The Pairs histories hold the
  base as a record of policies, not as acts.
- **Two checks that no build of B to F wrote.**
  - The sign-in way at the judging point (laws 16 and 30). Brief A's door
    stamps the outcome, and A is not run in run 2.
  - A key signature (law 32). C's brief gives that check to brief A.

  The step takes `:signed?` from the policy's keys and asks nothing about
  the way. That is why every act through a way the base does not hold is a
  difference (`sign-in`).

### What the harness does not compare

- The time of a judging point in a part (D).
- The receipt of a taken act (E).
- `allowed` for an act that Live or Backed refuses, or that a check of D or C
  turns away (F): 11,146 of 30,000 questions.
- Any act after a history's first difference: 7 in the Pairs histories and
  3,325 in the generated ones.
