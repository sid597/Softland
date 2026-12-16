DRAFT of 16 December, written before sitting 3 and not started. Before it is used: fill each `[SID: …]` from `R5/sitting-3-answers.md`; append `drafts/LAST-SECTION.md`; add `C1` and `C2` to `R5/launch` (the worktree `path2/callers` made by the launcher before C1; C2 with `--wait`); hold the list of callers against the tree again; move it out of `drafts/`.

Model opus, effort xhigh. Two sessions, each fresh, each started by the launcher: `launch C1`, then `launch C2 --wait`. Each is sent `Read and execute src/proposal/waist1-machine-2026-12-15/run-5/C-callers.md, part C<n>`. C1 waits on builds A to G merged, with A2's two parts, and on `fix/auth-before-first-act` merged. C2 waits on run 5's part H2 (a commit on `path2/module` whose message begins `H2 done:`) and on C1.

# C · The runtime, the wire, the command line and Auth on the new act

## The goal

Brief A changed the act's form, its ids and the door's calls. The
code outside the store still writes the form before, and does not
compile against the store now. No brief owns it, and the first kept
act is sent through it: the runtime's sign-in makes the base's first
acts and a person's own lane. Bring every caller to the new form, so
that a first sign-in, a making act and a write go from the command
line to a kept answer.

Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent.

## What Sid decided

- [SID: the base's first owner: road (a) or (b), and the sign-in stamp
  of the base's first acts]
- [SID: where A to G were merged: `main`, or the branch he names]

## What exists

- `R4/builds/A-report.md` (on `path2/act-door`), "The callers outside
  the store": every name that is gone, file by file. It is your list
  to begin from; hold it against the tree on the day you start, and
  against `R5/A2-report.md`.
- `R4/shapes.md`: the act's form, the ids, the sign-in outcome
  (sections 1 to 5). `proofs/LAWS.md`, laws 30 to 33, 54 to 58.
- `R4/review-fix-branches.md`: S-1 (a decimal in a set or a map costs
  about 0.9 s in the wire's reader, before the door); A-4 (Auth's
  `:own-lane` and `:making-uuid` become picks); A-1 to A-3, proposals.
- The trees: `src-runtime/softland/runtime/` (`seam.clj`, `main.clj`,
  `sign_in.clj`), `src-wire/softland/wire/` (`words.clj`, `frame.clj`),
  `src-command/softland/command/`, `src-auth/softland/auth/`, each
  with its README; `test-runtime/`, `test-wire/`.
- The proofs: `clojure -M:runtime -m softland.runtime.pure-proof`,
  `…runtime.proof`, `…runtime.command-proof`; `-M:wire`, `-M:auth`.
  S4 ran the first three green on the two fix branches merged (40, 80
  and 28 checks).

## The work

**C1, what needs brief A only.**
- Every act a caller builds is in the new list of fields: `:pick`,
  `:place`, `:stands-on`, kinds in place of permission facts. No
  caller makes an act id: the door makes it from who, lane and pick.
- The command line's journal holds picks, so that a resend after a
  crash is the same act.
- The wire's words carry no act id on a send, and the lane on an
  answer.
- The wire refuses, as no frame, a decimal token whose digits end in
  more zeros than the door's ceiling lets through, before the reader
  builds a set or a map. Red first: the frame of S-1, timed.
- Auth keeps picks where it kept a lane's and a making act's UUIDs.
- The pure proofs of the runtime, the wire and Auth pass.

**C2, what needs the module.**
- `door/open` is given the function the module's query gives; an
  answer is asked by lane and act id.
- Each send carries its sign-in outcome: who signed in, the id of the
  sign-in way's piece of the policy, and when.
- `setup` sends the base's first acts as Sid's road has them.
- The cluster proofs pass, each behind the one lock.

## What done is

- Commits on `path2/callers`, in its worktree, by concern. Nothing
  merged, nothing pushed.
- Each sentence below printed `PASSED` by a proof, and shown red once:
  1. No caller writes or reads an act id of the form before.
  2. The same act sent again after a crash of the command line gets
     the first answer.
  3. The frame of S-1 is refused in under 10 ms.
  4. No record of Auth holds a lane's id or an act's id that it did
     not make from a pick.
  5. (C2) On the in-process cluster: `setup`, a first sign-in, her
     making act and one write are each taken, and each answer is read
     back by lane and act id.
  6. (C2) Every proof of the runtime, the wire, the command line and
     Auth passes.
- `R5/callers-report.md` on the branch: what was built; every change
  beyond this page from `git diff --stat`; each choice it makes for
  someone who uses Softland and where it lives; what could not be
  built as this page says, with your position.
- Your last reply: done or not, the sentences passed, and that a
  fresh session should review the diff, in at most ten lines.
