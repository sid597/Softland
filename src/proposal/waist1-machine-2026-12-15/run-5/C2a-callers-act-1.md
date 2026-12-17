Written on 17 December 2026, after `C1b done:` (`216d9454` on `path2/callers`), its review (`RC1b`) and the cut for act 1 (`R5/ACT-1-CUT.md`). It is the callers' second part (`R5/C-callers.md`, part C2) as far as it can be built without a cluster. The cluster proofs follow on Sid's machine.

Model opus, effort xhigh. Written to run in a cloud clone while Sid's machine is off: read `R5/CLOUD.md` first, "A build" above all. It can run beside `H4m`.

# Run 5 · C2a: the callers on the store, as far as Clojure alone goes

## The goal

`R5/C-callers.md`, part C2, is your brief: `setup`, `serve`, the
sign-in, a making act, a write and a read, from the command line to a
kept answer. Build all of it that needs no cluster to write, hold it
with the pure proofs, and leave the three sentences that need a
cluster named as owed. This page says only what differs from that
brief.

Paths are from the repository's root; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent.

## What differs from part C2

- **The store you build against** is `path2/module` at `1546126a`, in
  a worktree you make beside the clone (`R5/CLOUD.md`). Give its
  `src-store` to the aliases with the `-Sdeps` that part C2 shows, with
  your worktree's path in place of the one it names.
- **The door's read gives the live sign-in ways**, in a form that the
  store's mend is building beside you (`R5/H4m-store-mend-act-1.md`,
  item 4) and that `1546126a` does not have yet: one more key,
  `:ways`, the base's live sign-in ways at the base point the read
  gives, in the order they were added, each `{:id <the way's id>
  :word <the value its piece of the policy was given>}`. Build `serve`
  and the sign-in's stamp against exactly that; in the pure proofs a
  stand-in gives it.
- **Reading back an act is after act 1** (`R5/ACT-1-CUT.md`). Where
  part C2 says to align `based-on-of` with the store's readback:
  `raised` answers that it is not built yet, and does not throw.
- **Three things from the review of C1b** (`R5/reviews/rc1b/RC1b-report.md`,
  with its scripts under `review-scripts/`), each shown red first:
  1. *The wire takes only what its own writer makes* (break 1). The
     scan has been mended three times, one quirk of the reader at a
     time. Turn it round: a frame is a text that `frame/write` could
     have written. Read off `frame/write` which forms beginning with
     `#` it makes, let the scan pass those, and refuse every other:
     `#:`, `#_`, `##`, any tag it does not write. Hold it both ways in
     the proof: everything the writer makes of a value the door takes
     passes, and no other form beginning with `#` does. A file of acts
     typed by hand is not a frame: the command line may read it more
     freely, and then writes it as the wire would before it is held
     against the wire's rules.
  2. *The journal keeps the act as typed* (break 2). What is written
     to the journal, read back, is equal to what was read from the
     file, or nothing is written and nothing is sent.
  3. *The journal tells acts apart as the store does* (break 4): by
     the text the door digests, not by Clojure's equality, so that `1`
     and `1N` are two acts and a resend after a crash is the same one.
- **Not here**: breaks 3, 5, 6 and 7 of that review, and the reader's
  cost for a set whose members share one hash. They are after act 1.

## What done is

- Commits by concern on your own branch (`R5/CLOUD.md`), made from
  `216d9454`. Nothing merged, nothing pushed but that branch.
- The pure proofs pass: `softland.wire.pure-proof`,
  `softland.runtime.command-pure-proof`, `softland.runtime.pure-proof`
  against the store of your worktree and no stand-in for the store,
  `softland.auth.reference-proof 7`, `softland.auth.module-check`.
- Of part C2's sentences: 1 to 4 pass and stay shown red once; 6 for
  the proofs that need no cluster.
- **Owed on Sid's machine**, named in your report as not run:
  sentence 5 (`setup`, a first sign-in, her making act and one write
  on a cluster), sentence 7 (`serve` before and after `setup`), the
  cluster proofs of the runtime and of Auth, and `serve` against the
  real `:ways` once the store's mend is in.
- A section "C2a" in `R5/callers-report.md` on your branch: what was
  built; every change beyond this page and part C2; each choice it
  makes for someone who uses Softland; what is owed; what comes to
  Sid.
- The last commit's message begins `C2a done, cluster proofs owed:`.
- Your last reply, in at most ten lines. A session does not judge its
  own build, and your reply says so.

## What comes to Sid

Whatever part C2 says comes to him. Beside it: anything you found that
meets a test of the cut and is not in your brief is reported, not
mended.

## What not to touch

- What part C2 says not to touch: the store's files, `proofs/LAWS.md`,
  `proofs/PASS-3.md`, any "Decisions of …" section.
- Every finding in "After act 1" of `R5/ACT-1-CUT.md`.
- `path2/callers`, `path2/module`, `path2/deploy`, `main`: read them,
  push to none.
- No attribution line of any kind in a commit. Never read
  `src/app/server/env.clj` or a `.env` file.
