Model opus, effort xhigh. One session. Run by S2 (`run-4/track-s/S2-build-A.md`), whose launcher makes the worktree and starts it.

# A · `path2/act-door`: the act's form, its ids, its digests, and what the door does before the depot

## The goal

Bring the act and the door of the store in line with the laws of Waist 1
at their fifth pass and with Sid's answers on the stored forms. What you
change is kept for good: every act that the store keeps from its first
real act on has this form, and an id that another act cites can never be
changed. So you build what he answered, and nothing he has not.

`R4` is `src/proposal/waist1-machine-2026-12-15/run-4`, `R3` is `run-3`,
from `/mnt/data/projects/Softland`. Your form is `R4/shapes.md`: it is
this brief's other half, and where this brief and it differ, it wins and
you say so in your report.

You change existing files of the store: `act.clj`, `door.clj` and the
files under `door/`. You do not touch a gate, a table or the module.
Brief H wires what you build into them.

Seven things:

1. **The act's form**, edition 1 made again: its nine fields, its place of
   four kinds, what it stands on, a row of three states, what it ends.
2. **The kinds an act starts**: the payload of each kind of edition 1, as
   declared data; the kinds that wait are refused for their form.
3. **The ids**: an act's, a lane's, an agent's, an item's. A pure function
   makes each, and a pure check says whether an id is made from given
   inputs.
4. **The two digests**: of what was sent (law 54), and of what an act
   does (laws 29, 53).
5. **The door's five stamps.**
6. **The ceilings before the depot.** A thing over a ceiling of the code
   is turned away before anything costly reads it, and is not an act.
7. **The signature check**, as fixed code.

## What Sid has answered

Nothing waits. Each form below is his answer; `R4/shapes.md` gives the
form field by field.

| His answer | The form | `R4/shapes.md` |
|---|---|---|
| Q1 | An act names the ids it stands on: `:stands-on`, a list, in place of `:permission` | §1 |
| Q2 | One place field, four kinds: a part, the fixed path, and in the base the policy or one person's record | §1; F2 |
| Q5 turned, R1 | Whose agent an agent is: a fact of the base, set by her, under an agent id made from her and her pick | §§4, 6 |
| Q8 | Five stamps of the door: law 5's four and the sign-in outcome | §3 |
| Q9 | The act id: 16 bytes, one hash of sender, lane and pick; her pick beside it; the lane not inside it; the digest covers what she sent, without the stamps | §§1, 4, 5 |
| Q10 | The signature beside the act, says which key, signs Q9's digest; the scheme a value of the key; one scheme in the first edition | §2 |
| Q11 row 1 | A row's three states: a slot that says `hide` or `inherit` | §6 |
| Q11 row 2 | What a base point counts | §3 |
| Q11 row 3 | The owner state's form, with the three voice defaults and what stops a challenged owner's clock | §6 |
| Q11 rows 4, 5 | A permission: one value for what it covers; given from and lent from; a narrowing keeps the id | §6 |
| Q11 row 6 | The list of fields is number 1, made again: today's list is not read | §1 |
| Q16 line 5 | A lane's id: one hash of its maker and her pick | §4 |
| R2 | An item's id: one hash of the act's id and the item's index; "not yours" and "not there" read the same | §4 |

**A session's lines that you build, each his to stop** (`R4/shapes.md`,
the third list at the top): the kind of id goes into its hash; a row is
an item; `:facts` is the one order of what an act starts and `:ends` a
list of its own; two digests for two jobs, the content digest of 32 bytes;
law 54's digest leaves out the signature and its key; the making act's
pick makes the lane's id; the sign-in outcome names who signed in; a run's
id is made as an agent's; Ed25519; ids written as UUIDs; each kind's
field names. Build them as written. If one cannot be built as written,
build nothing in its place: say so in your report.

**Not yours** (`R4/shapes.md`, F1): how the base's first owner gets into
the base's line. Your form, ids and signature check hold either road. The
rule is the gate's and a wording of the laws. Do not build a rule for it.

## The branch you build on

`fix/store-confirmed-bugs` (`e2aec3b8`, not merged). It changes four of
your source files (`act.clj`, `door/declaration.clj`, `door/text.clj`,
`door/weight.clj`) and both of your proofs, and `main` has no commit under
`src-store/` or `test-store/` since the branch left it. Its first mend
bounds the bits of a number, which is part of your item 6: keep it, do
not build it again.

Its three rules (entries 1 to 3 of "Mends of 13 December 2026" in its
`src-store/README.md`) are a session's and still Sid's to turn. S4
reviews the branch; S2 does not start you before S4's verdict, and stops
before any commit if a break S4 names sits in a file you change.

## What exists

Read these in the main tree, at these paths.

- `/mnt/data/projects/Softland/CLAUDE.md` and
  `/mnt/data/projects/Softland/src-store/CLAUDE.md`: how this repository
  and the store's tree are written. In the store's tree the code says what
  happens, a check with its sentence says what must hold, and a note that
  your change makes false is changed in the same commit.
- `/mnt/data/projects/Softland/proofs/LAWS.md`, fifth pass: laws 1, 2, 5,
  6, 23, 26, 29, 30, 31, 32, 33, 34, 38, 39, 42, 46, 49, 53, 54, 55, 56,
  57, 59, 60, and section L. They are the authority.
- `R4/shapes.md`, whole: your form.
- `R3/sitting-2-answers.md` and `R3/replies-after-run-3.md`: his answers,
  with his words.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/audit-act-door.md`:
  how an act is identified and stamped on `main` at `6c953f86`, with file
  and line. It does not cover the branch. Read it whole before you read
  the code.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/audit-module-rama.md`,
  section 3, items 12 and 14: nothing bounds a thing before the depot; one
  refused act took 32 seconds to refuse; a refused thing 600 sets deep is
  kept and Rama's serializer cannot write it.
- `/mnt/data/projects/Softland/src-store/README.md`, on the branch, the
  "Decisions of …" sections of 6 October (entries 2, 5, 6, 9, 11, 12),
  12 October (entry 7: the door checks no standing), 13 October (entry 1),
  14 October, 20 and 21 November (entry 5), 26 to 28 November, 28 November
  ("the form of an act") and 2 December; and "Mends of 13 December 2026".
- `/mnt/data/projects/Softland/proofs/Machine/Core.lean`, lines 30 to 450:
  the core's `Act`, `ActId`, `Place`, `Covers`, `OwnerState`, `Kind`. Read
  it; change nothing under `proofs/`.
- `R3/ledger.md`, rows K019 (L21: the ceilings also bound what it costs to
  refuse), K023 (a refused act uses its id), K030 (an edition every gate
  holds), K053 (the maker sends the making act).
- `R3/next-edition.md`: four lines where your wording must be exact: the
  digest's type, what the content digest covers (`:based-on`), a resend
  signed with another key, the lane inside a picked id.
- The files you change, as the branch has them:
  `src-store/softland/store/act.clj`, `door.clj`, and under `door/`:
  `additions.clj`, `declaration.clj`, `digest.clj`, `text.clj`,
  `wait.clj`, `weight.clj`, `words.clj`, `README.md`.

## Where you work

- Your worktree is `/mnt/data/projects/Softland-path2-act-door`, on the
  branch `path2/act-door` made from `fix/store-confirmed-bugs`. S2's
  launcher makes it; you do not. If it is not there, stop and say so.
- Write and commit in that worktree and nowhere else. No push, no merge,
  no rebase onto another branch. No attribution line of any kind in a
  commit message.
- The shell is zsh: an unquoted variable is not split into words.
- Never read `src/app/server/env.clj` or a `.env` file. Name an
  environment symbol; never its value.
- Load the `rama` skill before you read or explain any Rama code. You
  write none: the door's appends and reads are in your files only as calls
  that are already there.
- Pure checks: `clojure -M:store -m softland.store.act-proof` and
  `clojure -M:store -m softland.store.door-proof`. A check that needs a
  cluster runs with `-M:store-module`, behind `flock` on
  `/mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
  Edit no source while a sequence of proofs still has one to start.
- Commit a part only when every proof you own passes. The other proofs of
  the store (`pure_proof`, `module_proof`, `run_again_proof`,
  `mends_proof`, `permission_proof` and the rest) are brief H's and will
  fail on your branch once the form changes: say in your report which fail
  and why, and do not change them.

## The files you own

- `src-store/softland/store/act.clj`, `src-store/softland/store/door.clj`,
  and every file under `src-store/softland/store/door/`. New files under
  `door/` are yours too.
- `test-store/softland/store/act_proof.clj` and `door_proof.clj`.
- `R4/builds/A-report.md`, committed on your branch.

## What to build

**Step 0.** Hold `audit-act-door.md` against the code as the branch has
it on the day you start. Say what the branch changed of it, and what else
has changed since 15 December.

**1. The act's form** (laws 5, 34, 38, 39, 42, 57, 59; `R4/shapes.md` §1).

- Nine fields: `:version`, `:who`, `:lane`, `:pick`, `:place`,
  `:stands-on`, `:based-on`, `:facts`, `:ends`. `:based-on` and `:ends`
  may be left out; every other is required. Any other field is refused
  for its form, `:permission` and a cause among them.
- `:version` is 1: today's list of six is not read. An act in today's form
  is refused for its form, with a word that says so.
- `:place` is one of four kinds, as `R4/shapes.md` §1 writes them. The
  policy and a person's record are valid only in the base. Whether the
  place fits what the act starts is the gate's.
- `:stands-on` is a list of ids, each at most once. Its form only: whether
  each is hers is the gate's.
- `:based-on` is on the record as it was sent. No check of its form, its
  count or an id in it gets an act refused; only a ceiling of the code
  bounds it (law 49).
- A row is a value, a hide or an inherit. Each goes in and comes out. A
  row with neither a value nor the slot, or with both, is refused for its
  form. `:replaces` names a row by its 16-byte id.

**2. The kinds an act starts** (`R4/shapes.md` §6).

- Each kind of edition 1 is a store key with its payload declared as data,
  as `door/declaration.clj` declares today's six keys. Each goes in and
  comes out.
- A stored rule, a global rule, a release, a hold on bytes and a row that
  names bytes are refused for their form in edition 1.
- Today's keys: the depot, builds-on and marked keys become settings by
  name; who-may-read-acts is carried only as a setting, which brief H
  holds to law 40.

**3. The ids** (laws 54, 55, 60; R1, R2; `R4/shapes.md` §4).

- One pure function makes each kind of id from its inputs and the word for
  its kind: an act's (sender, lane, pick), a lane's (maker, the making
  act's pick), an agent's (person, pick), an item's (act id, index in
  `:facts`). One pure function says whether an id is made from given
  inputs; the gate calls it.
- 16 bytes, the first of SHA-256, written as a UUID with its version and
  variant bits set. Opaque: an id shows no sender and no position.
- The base's id is one id of the code, made by the lane function from
  `:system` and a fixed pick (F1). Write it beside the function, with a
  note that it is a session's line and Sid's to stop.

**4. The two digests** (laws 29, 53, 54; `R4/shapes.md` §5).

- Law 54's: of every field she sent, in the one text the store already has
  for a thing; not the signature, not its key, not a stamp. 32 bytes. The
  door takes it and it is kept beside the id; the record of ids is brief
  H's.
- The content digest: of `:version`, `:place`, `:facts` and `:ends`; not
  `:who`, `:pick`, `:lane`, `:stands-on` or `:based-on`. 32 bytes. It is
  what a voice's `:agrees-to` and a cover of one exact act hold. It
  replaces today's digest for a yes (`hex-for-a-yes`).

**5. The stamps** (laws 5, 31; Q8; `R4/shapes.md` §3).

- The door adds `:act-id`, `:door-time`, `:rules-edition`, `:base-point`
  and `:signed-in`, and nothing else, and changes nothing she sent. The
  act id is made from her `:who`, `:lane` and `:pick`. The door no longer
  makes a random UUID for an act. A series still has all its ids before
  its first act is sent (6 October, entry 5): her tool makes each from
  its pick, with the same pure function.
- The base point is one that the lane's own task holds. The door gets it
  from a function it is opened with; brief H gives the real one. For your
  proof, a function you control.
- The sign-in is the runtime's and Auth's. The door takes the outcome from
  its caller and stamps it: who signed in, the id of the sign-in way, the
  base point. No token and no email is on any record: the form has no
  field that could hold one.

**6. The ceilings** (law 49; K019).

- Before the depot, and before any walk whose cost grows with what is in
  the thing, the door checks: the bytes of the thing, how deep its
  collections go, how many entries `:facts`, `:stands-on`, `:ends` and
  `:based-on` hold, the length of each id, and the bits of each number
  (the branch's bound). The cheapest check comes first.
- A thing over a ceiling is turned away. Nothing is appended, no digest is
  taken, and it is not an act (law 49).
- The door checks no standing: an act from a sender who may not act is
  written to the depot and refused by a gate (12 October, entry 7).
- Give the same checks as one pure function that a gate can call first,
  for a thing that reached a depot without a door.
- The numbers stay today's unless the form needs a new one. The depth
  ceiling is one at which Rama's serializer writes any thing that passes
  it on a task's thread of 1 MiB (`act.clj`, `max-depth`, says what was
  measured).

**7. The signature** (laws 32, 33; Q10).

- One pure function checks a signature over law 54's digest against a
  public key and its scheme, which its caller gives it. The scheme is read
  from the key's value; edition 1 knows Ed25519, and a key of another
  scheme is refused.
- The door does not call it. The gate does, with the key the base holds
  at the point the act is judged at, "never on a door's word".

**Also in your files, small:** a pure function for the door's pacing
(laws 55, 58): given what a person has sent in a window and the pace, it
always leaves her room for an act that only takes away and for an "I am
here"; the making of lanes is paced by a number that comes from the base's
policy. The runtime's own pacing is outside this brief.

## What done is

Your proofs are your judge. Each prints each of its sentences after
`PASSED` or `FAILED`, and ends with a non-zero exit when one failed. Check
and sentence change in the same commit. The harness's sentence for A (the
id's check, what was sent, a resend) is added by run 4 when it finds your
branch; you do not touch the conformance worktree.

Each sentence is **shown red once**: break its rule in the code, run the
proof, keep the `FAILED` line for your report, and restore the rule before
you commit.

1. For each kind of id, the same inputs give the same id, and another
   input gives another.
2. An id of one kind is never equal to an id of another kind made from
   the same inputs (a lane's and an agent's from one person and one pick).
3. The check of an id says yes for the inputs it was made from and no for
   any other sender, lane, pick, person, act id or index.
4. An item's id is made from its act's id and its index in `:facts`, the
   same act gives the same item ids, and no id is the pair written side by
   side.
5. An act with no place, or with a place of none of the four kinds, or
   with the policy or a person's record outside the base, is refused for
   its form; each of the four goes in and comes out.
6. `:stands-on` is a list of ids: one that is not a list of ids, or that
   names an id twice, is refused for its form. An act that carries
   `:permission` is refused for its form.
7. A row that is a value, a hide or an inherit goes in and comes out as it
   was; a row with neither a value nor the slot, or with both, is refused.
8. An act in today's list of fields is refused for its form, with its
   word.
9. `:based-on` is on the depot's record as it was sent, and no form, count
   or id in it gets an act refused below the code's ceiling.
10. An act that carries a cause is refused for its form.
11. Each kind of edition 1 goes in and comes out; a stored rule, a global
    rule, a release, a hold and a row that names bytes are refused for
    their form.
12. Law 54's digest is of what she sent: the same act through two doors,
    at two times, at two base points, and signed by two of her keys, has
    one digest; a changed field or a changed pick has another.
13. The content digest is the same for two acts that differ only in
    `:who`, `:pick`, `:lane`, `:stands-on` or `:based-on`, and differs
    when `:version`, `:place`, `:facts` or `:ends` differs. It is 32 bytes.
14. The door adds the five stamps and nothing else; what she sent, her
    pick and her signature with it, is on the record unchanged.
15. The act id the door stamps is the one made from her `:who`, `:lane`
    and `:pick`.
16. The base point the door stamps is never ahead of the one its function
    gave it.
17. No record holds a token or an email: the form refuses every field
    that is not declared.
18. A thing over a ceiling (bytes, depth, entries of `:facts`,
    `:stands-on`, `:ends` or `:based-on`, id length, bits of a number) is
    turned away with nothing appended and no digest taken.
19. The door turns away the heaviest thing that fits in a frame in less
    than the time bound that the proof prints: an act of 800 decimals of
    10,000 zeros, which took 32 seconds to refuse on 15 December, and a
    value 600 sets deep.
20. The door asks nothing about standing: an act from a sender with no
    permission, within the ceilings, is appended.
21. A signature over law 54's digest by a key is accepted for that key and
    that digest and refused for any other key or digest; a key of a scheme
    edition 1 does not know is refused.
22. The pacing leaves room for an act that only takes away and for an "I am
    here" at every pace, and paces the making of lanes by the number it is
    given.

Done is: all twenty-two print `PASSED`, each has its red line in the
report, the changed files and the report are committed on
`path2/act-door`, the notes and READMEs in your files say what the code
now does, and the report says what you read, what you ran, what you
assumed, which of brief H's proofs now fail and why, what the callers
outside the store (`src-runtime/`, `src-wire/`, `src-command/`,
`src-auth/`) would need, and the last commit's id.

## The judge

`proofs/LAWS.md`, fifth pass, for what must hold. `R4/shapes.md` and his
answers (`R3/sitting-2-answers.md`, `R3/replies-after-run-3.md`) for the
form. His rulings in `src-store/README.md`. `src-store/CLAUDE.md` for how
the code and its proofs are written. A session does not judge its own
build: a fresh session reviews your diff.

## What comes to Sid

From your work: any ceiling whose number you had to change, and why; any
field of today's record that the laws do not name and that you kept or
dropped; each of the session's lines above that could not be built as
written; anything in his answers that could not be built as it was said.

## What not to touch

- The gates, the tables, the module and the read path: every file under
  `src-store/softland/store/gate/`, `record/`, `module/`, `read_path/`,
  and `module.clj` and `read_path.clj`. Every proof but your two.
- No "Decisions of …" section of `src-store/README.md`. A decision of his
  is written there on his word, by the session he says it to.
- `src-runtime/`, `src-wire/`, `src-command/`, `src-auth/`: the callers of
  the door. They will not compile against the new form until they are
  changed, which is not this brief. List what breaks.
- `proofs/`, `NOW.md`, `R3/ROADMAP.md`, and every page under
  `src/proposal/` but your report.
- The main tree, the conformance worktree, every other worktree, and the
  other unmerged branches.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`,
  `git clean`, `git branch -d` or `-D`, `git stash drop` or `clear`. A
  scratch file is left or written over.

## Your last reply

At most 15 lines: done or not; the files you changed and the last commit's
id; how many sentences passed and how many were shown red; what stopped
you, if anything did. Everything else goes in the report.

## Against run 2's brief A

What changed, for whoever reads both.

- **Answers.** Run 2's table waited on eight answers; this one waits on
  none. Five of its rows were out of date: whose agent an agent is (a
  fact under an id made from her, not a lend); the list of fields (1 made
  again, not 2 with 1 read); the ids of a lane, an agent and an item;
  what an act stands on (a list, not one `:permission`); the door's fifth
  stamp. Its cause (form C) waits for the interpreters and is refused in
  edition 1.
- **The form.** Three new fields (`:pick`, `:place`, `:ends`) and one
  turned (`:permission` to `:stands-on`). The place has four kinds, not
  two. Today's list is refused, not read.
- **New work:** the kinds an act starts, as declared data (item 2); an
  agent's and an item's id, and the kind word in every hash; the content
  digest beside law 54's; the scheme read from the key.
- **The branch.** It builds on `fix/store-confirmed-bugs`, not merged,
  where run 2's brief asked for it merged first. The worktree is made from
  that branch by S2's launcher.
- **Model** opus at xhigh (it was max); one session.
- **The judge.** A's own sentences, now twenty-two. The harness's sentence
  for A is run 4's to add.
