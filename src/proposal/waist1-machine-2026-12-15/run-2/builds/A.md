Model opus, effort max. Waits for Sid: his answers to sections 1, 2, 3 and 14 of `run-2/shapes.md`, and his word on the branch `fix/store-confirmed-bugs`. It is not run in run 2.

# A · `path2/act-door`: the act's form, its id, and what the door does before the depot

## The goal

Bring the act and the door of the store in line with the laws of Waist 1.
What you change is kept for good: every act that the store keeps from its
first real act on has this form, and an id that another act cites can
never be changed. So you build what Sid answered, and nothing he has not.

You change existing files of the store: `act.clj`, `door.clj` and the files
under `door/`. You do not touch a gate, a table or the module. Brief H
wires what you build into them.

Six things:

1. **The act's form.** An act names its one place. A row has three states.
2. **The act's id.** Made from the sender and a value she picks. A pure
   function makes it, and a pure check says whether an id is made from a
   given sender.
3. **The digest of what was sent,** kept beside the id, and the same
   through any door.
4. **The door's stamps:** the act id, the time, the rules edition, a base
   point that exists, and the outcome of the sign-in.
5. **The ceilings before the depot.** A thing over a ceiling of the code is
   turned away before anything costly reads it, and is not an act.
6. **The signature check,** as fixed code, for the acts that the laws ask a
   signature of.

## What Sid has to have answered

The session that starts you gives you his answers. If it gives none, do
step 0 only and stop.

| His answer to | In `shapes.md` | This brief is written for |
|---|---|---|
| The place of an act | 1a | form A: a seventh field that every act carries |
| The three states of a row | 1b | form A: a fifth slot |
| Where a signature rides, and the scheme | 1d | form A: beside the act; Ed25519 |
| Whose agent an agent is | 2a | form A: a lend in the base; the door stamps no person for an agent |
| What the core stamps as a cause | 3 | form C: the act, its place, the length of the chain |
| The bytes of an act id | 14 | a hash of sender, lane and pick; 16 bytes in the shape of a UUID; the lane not inside the id |
| Whether the new list of fields is edition 2, or edition 1 made again | 1e | 2, with edition 1 still read |
| The branch `fix/store-confirmed-bugs` | — | merged into `main` before you start |

Where his answer is another form, build his answer, and say in your report
which sentences of "What done is" changed with it.

**The branch.** `fix/store-confirmed-bugs` (`e2aec3b8`, not merged) changes
four of your source files (`act.clj`, `door/declaration.clj`,
`door/text.clj`, `door/weight.clj`) and both of your proofs. Its first mend
bounds the bits of a number, which is part of your item 5. If it is not on
`main` when you start, stop and report it: building beside it would redo
that mend and leave two branches that cannot both be merged.

## What exists

Read these in the main tree, at these paths.

- `/mnt/data/projects/Softland/CLAUDE.md` and
  `/mnt/data/projects/Softland/src-store/CLAUDE.md`: how this repository
  and the store's tree are written. In the store's tree the code says what
  happens, a check with its sentence says what must hold, and a note that
  your change makes false is changed in the same commit.
- `/mnt/data/projects/Softland/proofs/LAWS.md`: laws 1, 2, 5, 6, 23, 31, 32,
  38, 39, 42, 46, 49, 54, 55, 57, 58, and section L. They are the
  authority.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/shapes.md`,
  sections 1 to 4, 12 and 14, with Sid's answers.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/audit-act-door.md`:
  how an act is identified and stamped on `main` today, with file and line.
  It is your step 0, done on 15 December. Read it whole before you read the
  code.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/audit-module-rama.md`,
  section 3, items 12 and 14: nothing bounds a thing before the depot; one
  refused act took 32 seconds to refuse; a refused thing 600 sets deep is
  kept and Rama's serializer cannot write it.
- `/mnt/data/projects/Softland/src-store/README.md`, the "Decisions of …"
  sections of 6 October (entries 2, 5, 6, 11, 12), 12 October (entry 7:
  the door checks no standing), 13 October (entry 1), 14 October, 28
  November and 2 December. They are Sid's rulings on the form.
- The files you change: `src-store/softland/store/act.clj`, `door.clj`,
  and under `door/`: `additions.clj`, `declaration.clj`, `digest.clj`,
  `text.clj`, `wait.clj`, `weight.clj`, `words.clj`, `README.md`.
- `/mnt/data/projects/Softland/proofs/PASS-3.md`, "After the third pass":
  L21 (the ceilings also bound what it costs to refuse), not answered.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/check-laws-v3.md`:
  laws 57 and 58 failed the check against what was put to Sid. Law 57's
  "or the fixed path" is in your item 1. Of law 58 you build no check.

## Where you work

- From `/mnt/data/projects/Softland` run
  `git worktree add -b path2/act-door /mnt/data/projects/Softland-path2-act-door main`.
  If the branch or the folder is already there, delete nothing: report it
  and stop.
- Write and commit in that worktree and nowhere else. No push, no merge, no
  rebase onto another branch. No attribution line of any kind in a commit
  message.
- The shell is zsh: an unquoted variable is not split into words.
- Never read `src/app/server/env.clj` or a `.env` file. Name an environment
  symbol; never its value.
- Load the `rama` skill before you read or explain any Rama code. You write
  none: the door's appends and reads are in files you own only as calls
  that are already there.
- Pure checks: `clojure -M:store -m softland.store.act-proof` and
  `clojure -M:store -m softland.store.door-proof`. A check that needs a
  cluster runs with `-M:store-module`, behind `flock` on
  `/mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
- Commit a part only when every proof you own passes. The proofs of the
  gates and of the module (`pure_proof`, `module_proof`, `run_again_proof`
  and the others) are brief H's and will fail on your branch once the form
  changes: say in your report which fail and why, and do not change them.

## The files you own

- `src-store/softland/store/act.clj`, `src-store/softland/store/door.clj`,
  and every file under `src-store/softland/store/door/`. New files under
  `door/` are yours too.
- `test-store/softland/store/act_proof.clj` and `door_proof.clj`.
- `src/proposal/waist1-machine-2026-12-15/run-2/builds/A-report.md`.

## What to build

**Step 0.** Hold `audit-act-door.md` against the code as it is on the day
you start. Say what has changed since 15 December.

**1. The form** (laws 5, 34, 38, 39, 42, 57).

- An act carries its place: the id of one part of its lane, or the one word
  for the fixed path. An act with none, or with a place of another form, is
  refused for its form. Whether the place is the right one for what the act
  does is the gate's to say, not the form's.
- A fact is a value, a hide or an inherit. Each goes in and comes out. A
  fact that is none of the three is refused for its form.
- `:replaces` stays as it is. `:based-on` is kept on the record as it was
  sent. No check of its form, its count or the length of an id in it gets
  an act refused; only a ceiling of the code bounds it (law 49).
- A person's, an agent's or a run's act that carries a cause is refused for
  its form. Only the door that the core's runner sends through stamps one.
- `:version` names the list of fields and nothing else. An act of the
  earlier list is still read.

**2. The id** (laws 54, 55).

- One pure function makes an act's id from its sender, its lane and her
  pick. One pure function says whether a given id is made from a given
  sender, lane and pick: the gate calls it.
- The same function family makes a lane's id from its maker and her pick,
  and a stored reaction's act id from the reaction, the lane and its cause.
- The id shows no sender and no position in the lane.

**3. The digest** (law 54). Of what the sender sent: her fields and her
pick, in the one text the store already has for a thing. Nothing the door
adds is in it. It is kept beside the id on the record.

**4. The stamps** (laws 5, 31).

- The door adds the act id, its time, the rules edition, a base point, and
  the outcome of the sign-in: the person, which verifier, the base point.
  It adds nothing else and changes nothing the sender sent. The pick is
  hers: she sends it with the act, and it is on the record beside the id.
- The base point is one that the lane's own task holds. The door gets it
  from a function it is opened with; brief H gives the real one, which
  reads it on the lane's task in the read the door already makes there.
  For your proof, a function you control.
- The sign-in itself is the runtime's and Auth's today, and a stored
  sign-in way run at the door (laws 12, 30) waits for the interpreter. The
  door takes the outcome from its caller and stamps it. No token and no
  email is on any record: the form has no field that could hold one.

**5. The ceilings** (law 49; L21).

- Before the depot, and before any walk whose cost grows with what is in
  the thing, the door checks: the bytes of the thing, how deep its
  collections go, how many facts and how many entries of `:based-on` it
  holds, the length of each id, and the bits of each number. The cheapest
  check comes first.
- A thing over a ceiling is turned away. Nothing is appended, no digest is
  taken, and it is not an act (law 49).
- The door checks no standing: an act from a sender who may not act is
  written to the depot and refused by a gate (12 October, entry 7).
- Give the same checks as one pure function that a gate can call first, for
  a thing that reached a depot without a door.
- The numbers stay today's unless his answers change one. The depth
  ceiling has to be one at which Rama's serializer writes any thing that
  passes it on a task's thread of 1 MiB (`act.clj`, `max-depth`, says what
  was measured).

**6. The signature** (law 32). One pure function checks a signature over
the digest against a public key that its caller gives it. The door does
not call it: the gate does, with the key the base holds at the point the
act is judged at, "never on a door's word".

**Also in your files, small:**

- A pure function for the door's pacing (laws 55, 58): given what a person
  has sent in a window and the pace, it always leaves her room for an act
  that only takes away and for an "I am here"; the making of lanes is paced
  by a number that comes from the base's policy. The runtime's own pacing
  is outside this brief.

## What done is

Each proof prints each of its sentences after `PASSED` or `FAILED`, and
ends with a non-zero exit when one failed. Check and sentence change in the
same commit.

Each sentence is **shown red once**: break its rule in the code, run the
proof, keep the `FAILED` line for your report, and restore the rule before
you commit.

1. The same sender, lane and pick give the same act id, and another sender,
   lane or pick gives another.
2. The check of an id says yes for the sender, lane and pick it was made
   from and no for any other sender.
3. A lane's id is made from its maker and her pick, and a stored reaction's
   act id from its cause, by the same function.
4. An act with no place, or with a place that is neither a part's id nor
   the word for the fixed path, is refused for its form.
5. A fact that is a value, a hide or an inherit goes in and comes out as it
   was; a fact that is none of them is refused.
6. An act of the earlier list of fields is still read, with the reason word
   it had.
7. `:based-on` is on the depot's record as it was sent, and no form, count
   or id in it gets an act refused below the code's ceiling.
8. A person's act that carries a cause is refused for its form.
9. The digest is of what the sender sent: the same act through two doors,
   at two times and two base points, has one digest; a changed field or a
   changed pick has another.
10. The door adds the act id, the time, the rules edition, a base point and
    the sign-in outcome, and nothing else; what the sender sent, her pick
    with it, is on the record unchanged.
11. The base point the door stamps is never ahead of the one its function
    gave it.
12. No record holds a token or an email: the form refuses every field that
    is not declared.
13. A thing over a ceiling (bytes, depth, facts, entries of `:based-on`, id
    length, bits of a number) is turned away with nothing appended and no
    digest taken.
14. The door turns away the heaviest thing that fits in a frame in less
    than the time bound that the proof prints: an act of 800 decimals of
    10,000 zeros, which took 32 seconds to refuse on 15 December, and a
    value 600 sets deep.
15. The door asks nothing about standing: an act from a sender with no
    permission, within the ceilings, is appended.
16. A signature over the digest by a key is accepted for that key and that
    digest and refused for any other key or digest.
17. The pacing leaves room for an act that only takes away and for an "I am
    here" at every pace, and paces the making of lanes by the number it is
    given.

Done is: all seventeen print `PASSED`, each has its red line in the report,
the changed files and the report are committed on `path2/act-door`, the
notes and READMEs in your files say what the code now does, and the report
says what you read, what you ran, what you assumed, which of brief H's
proofs now fail and why, and the last commit's id.

## What comes to Sid

Before you start: the eight answers above. From your work: any ceiling
whose number you had to change, and why; any field of today's record that
the laws do not name and that you kept or dropped; anything in his answers
that could not be built as it was said.

## What not to touch

- The gates, the tables, the module and the read path: every file under
  `src-store/softland/store/gate/`, `record/`, `module/`, `read_path/`, and
  `module.clj` and `read_path.clj`. Every proof but your two.
- No "Decisions of …" section of `src-store/README.md`. A decision of his
  is written there on his word, by the session he says it to.
- `src-runtime/`, `src-wire/`, `src-command/`, `src-auth/`: the callers of
  the door. They will not compile against the new form until they are
  changed, which is not this brief. List what breaks.
- `proofs/`, `NOW.md`, and every page under `src/proposal/` but your
  report.
- The main tree, every other worktree, and the three unmerged branches.

## The judge

`proofs/LAWS.md` for what must hold. Sid's rulings in `src-store/README.md`
and his answers on `shapes.md` for the form. `src-store/CLAUDE.md` for how
the code and its proofs are written.

## Your last reply

At most 15 lines: done or not; the files you changed and the last commit's
id; how many sentences passed and how many were shown red; what stopped
you, if anything did. Everything else goes in the report.
