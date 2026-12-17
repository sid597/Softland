Written on 17 December 2026, after `C2a done, cluster proofs owed:` (`ca21bf99` on `cloud/c2a-callers-act-1`). It is the one review of the callers' second part that the cut for act 1 names (`R5/ACT-1-CUT.md`, "Where the reviews end"). It runs beside `C2b`, which puts the same callers on a cluster on Sid's machine.

Run on a model other than `opus`, in one session, with no subagent. Started by `launch RC2a` on Sid's machine, which opens it in pi on a Gemini model, or by hand in a session of any model but opus. Work only in a scratch copy under `/mnt/data/projects/research/softland/reviews/rc2a/`. Change nothing in `/mnt/data/projects/Softland` or in any worktree. In a cloud clone, read `R5/CLOUD.md` first: its table gives each path of this page there, and where the two differ it stands.

# RC2a · Break C2a (`216d9454..ca21bf99`)

## The goal

`C2a` built the callers' road to act 1 as far as Clojure alone goes:
`setup` and the base's five first acts, `serve` and who it lets in, the
sign-in's stamp on each send, Auth's new write, the wire that takes
only what its writer makes, the command line's journal, `give` and
`run end`. Try to break it. A review's job is to break the change, not
to confirm it (`.claude/skills/staff-product-architect.md`).

Two kinds of break count the same: something that gets through and
should not, and something lawful that is now refused. The second kind
is the likelier one where a build added refusals (the wire, the
journal, `serve`).

This is the last review of the callers before act 1. Mark each finding
with the test of `R5/ACT-1-CUT.md` that it meets (1 to 5), or "later".
Read that page's five tests and "What does not count" before you sort:
one person signs in at act 1, and a finding that needs a second party
is "later".

Paths are from `/mnt/data/projects/Softland`; `R5` is
`src/proposal/waist1-machine-2026-12-15/run-5`.

## What exists

- The diff: `git diff 216d9454..ca21bf99`, 27 files, in five commits by
  concern (`fc4b091b` the wire, `97f58cdc` the command line's journal,
  `b5d9dc6c` Auth, `b7117003` the runtime, `00b9e528` the command line
  and the page). `path2/callers` stands at `ca21bf99` since Sid's
  merge of 17 December.
- `C2a`'s own account: `R5/callers-report.md` at `ca21bf99`, the
  section "C2a". Its prompts: `R5/C2a-callers-act-1.md` and
  `R5/C-callers.md`, part C2, on `main`.
- The store it was built against: `path2/module` at `1546126a`. The
  store it will run on: `H4m`, `03a31dad`, where `path2/module` stands
  now. `H4m` added `:ways` to the door's read
  (`src-store/softland/store/module/door_reads.clj`); `C2a` never ran
  against it, only against a stand-in of the same form.
- The review before this one, with its scripts:
  `R5/reviews/rc1b/RC1b-report.md` and `review-scripts/` beside it.
- `proofs/LAWS.md`: laws 24, 25, 30, 31, 54, 59, 60. Road (b) and the
  deploy's stamp: `R5/sitting-3-answers.md`. The door's ceilings:
  `src-store/softland/store/door/ceilings.clj` at `03a31dad`.

## Already known (do not spend time finding these again)

- Everything under "What is not built, and my position", "Owed on
  Sid's machine" and "Found, reported, not mended" in `C2a`'s section:
  pacing, a lend of the right to make lanes for an agent, the
  ownership from birth, `raised`, the cluster proofs that do not load,
  a `BigInteger` read back as a long, the Node command line and `#:`.
- Every row of "After act 1" in `R5/ACT-1-CUT.md`.
- `src-server` does not compile on this branch.

## Setup

Two scratch copies, the callers at `ca21bf99` and the store at
`03a31dad`:

```bash
mkdir -p /mnt/data/projects/research/softland/reviews/rc2a/callers /mnt/data/projects/research/softland/reviews/rc2a/store
git -C /mnt/data/projects/Softland archive ca21bf99 | tar -x -C /mnt/data/projects/research/softland/reviews/rc2a/callers
git -C /mnt/data/projects/Softland archive 03a31dad src-store | tar -x -C /mnt/data/projects/research/softland/reviews/rc2a/store
```

Never load source from `/mnt/data/projects/Softland-path2-callers` or
`/mnt/data/projects/Softland-path2-module`: `C2b` is editing the first
now, and a JVM would load half-written source. Give the store's
`src-store` to the aliases with the `-Sdeps` that `R5/C-callers.md`
shows under "Loading H's store without merging", with
`/mnt/data/projects/research/softland/reviews/rc2a/store/src-store` in
place of the path it names, and run from the callers' copy. First run the
five pure proofs as they are, so that you know your setup is the
builder's: `softland.wire.pure-proof` (70), `softland.runtime.command-pure-proof`
(65), `softland.runtime.pure-proof` (62), `softland.auth.reference-proof 7`
(243), `softland.auth.module-check` (51). On the store of `03a31dad`
the runtime's proof may differ from its count on `1546126a`: a
difference there is your first finding or your first thing ruled out.

## Where to look first

These are leads, not the boundary of the review.

1. **The base's five first acts**
   (`src-runtime/softland/runtime/first_acts.clj`, new) against road
   (b) and the store's own gate in memory.
   - The five in order, each twice; out of order; `setup` stopped after
     each one and run again; `setup` run again with another person or
     other keys after the first owner sits.
   - The base as it stands if `setup` stops for good after the third
     act: can she still act, sign and finish? Hold it against the rule
     that keeps the base's keyed owners at T (`:keep-base-signed-T?`,
     `gate/join.clj`).
   - The deploy's stamp is a lock that closes once. Does any act of the
     five, or any act after them, get `:deploy` when the lock is
     closed, and what does the caller say then?
   - Her private keys: every place the active key's or the spare's
     private half can reach other than the file of `--key-out` and the
     one print (a log line, an exception's data, the journal, an
     argument, a result map). The file's mode when it already exists.
   - Auth is told of her only after all five are taken: a stop between
     the fifth answer and Auth's write.
2. **The sign-in's stamp** (`src-runtime/softland/runtime/seam.clj`):
   `{:who :verifier :at}` made from the door's read.
   - The real `:ways` of `03a31dad` against what the seam expects of
     it: the keys, the order, the word's type, a base with no way.
   - Two live ways of the runtime's word; a way ended between the read
     and the judging; a read of another lane than the act's; a read
     that is behind. What the store's gate answers, and whether the
     caller's answer says so truly.
   - Can a send still be stamped from `who` alone, by any path?
3. **Who `serve` lets in** (`sign-in/way-in`, `way-in-checks`): each of
   the three stops, before Auth is written; a request while the store
   cannot be reached; anyone but her getting in before `setup` ends.
4. **Auth's new write**, `own-lane-refused`
   (`src-auth/softland/auth/`, the reference, the module, `SPEC.md`).
   - Sent twice; two of them at once; with a K that is not the pick she
     holds; by another person; after her lane is made; through a linked
     account.
   - What the runtime takes for "a definite refusal": an answer that is
     not one (a wait, a timeout, a thrown read) that still turns the
     pick, which could leave her with two lanes or none.
   - Can one caller turn another person's pick, or turn one for ever?
5. **The wire takes what its writer makes**
   (`src-wire/softland/wire/frame.clj`).
   - A value the door takes whose written form the scan now refuses.
     Go through every kind the door lets in (`ceilings.clj`), at its
     edges: a double that prints with `##`, a character, a ratio, a
     symbol, a string that holds `#` or `^`, a nested set, a uuid in
     capitals, a keyword with `#` in its name.
   - The proof writes 2,000 random values and reads them back. What
     can its generator not make?
6. **The command line** (`src-command/softland/command/main.clj`).
   - The journal keys an act by law 54's digest of the act as typed.
     Two typed texts that are one act; one text that is two; a file
     that `clojure.edn` reads and the door does not take.
   - `give`: needs `:give` for anyone but the program or its own run;
     with no `--stands-on` it takes the first entry in the store's
     order. An act that stands on the wrong right, or on two.
   - `run end`: a lend is kept in `sign-in.edn` before it is sent. A
     stop between the keeping and the send; a lend that the store
     refused; a lend whose source has ended since. What `run end` then
     sends, whether the session still closes, and whether a lend to a
     run can outlive `run end` with no word.
7. **The proofs.** A check that passes whatever the code does; a "red"
   that was red for another reason than the one it names. The
   runtime's pure proof stands in for the door's read and for Rama's
   two client calls: say what a cluster could show that it cannot.

## Rules and what to give back

- Change nothing in `/mnt/data/projects/Softland` or in a worktree.
  Your report and every script go under
  `/mnt/data/projects/research/softland/reviews/rc2a/`. No commit, no
  push.
- Mark each finding `[run]`, with the command, the script's path and
  what it printed, or `[read]`, with file and line. Keep every script,
  so that a mend can be held by running them again.
- A run that starts a cluster goes behind the one lock:
  `flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock …`
  Two other sessions use it tonight (`C2b`, `D1m`), so a claim about
  time is made only of a run behind it. Never run `bin/store-node`,
  `bin/land` or Rama's `rama` command.
- No `rm`, `rmdir`, `git checkout`, `git restore`, `git reset` or `git
  clean`: this session refuses what Sid's settings would ask about. A
  scratch file is left or written over. Nothing kept goes under `/tmp`.
  The shell is zsh: an unquoted variable is not split into words.
- No law is written and no question of Sid's is answered. Never read
  `src/app/server/env.clj` or a `.env` file.
- Your last reply, and a copy of it at
  `/mnt/data/projects/research/softland/reviews/rc2a/RC2a-report.md`:
  1. the model you are;
  2. the verdict: merge, merge after named changes, or do not merge;
  3. the findings, worst first, each with its mark, the test of the
     cut it meets or "later" with one line of why, file and line, how
     it works and how to see it;
  4. what held;
  5. what you ran, what you read, and what you did not check.
