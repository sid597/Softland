Written on 17 December 2026, after `H4a done:` (`1546126a` on `path2/module`) and the cut for act 1 (`R5/ACT-1-CUT.md`). It takes the place of the two mends that were planned as `H4b` and `H4c`: of what the reviews found in the store, only what the cut puts before act 1 is mended here.

Model opus, effort xhigh. Written to run in a cloud clone while Sid's machine is off: read `R5/CLOUD.md` first, "A build" above all. On his machine it runs the same way, in a worktree of its own.

# Run 5 · H4m: the store's mend before act 1

## The goal

Five things in the store stand between it and the first kept act. Mend
those five, each shown red first, and nothing else. The reviews found
some thirty more; `R5/ACT-1-CUT.md` says why each of them waits, and
none is to be touched here.

Paths are from the repository's root; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent. Load the `rama` and
`rama-pitfalls` skills before any Rama is read or written.

## What Sid decided

- The cut (17 December, `R5/ACT-1-CUT.md`): before act 1 a finding is
  mended only if it meets one of the five tests there.
- The door's read gives the base's live sign-in ways, each with its
  word (17 December, `R5/H-design-note.md`, "H3 read-path calls").
- Not decided: the number of the keyword's ceiling. See item 1.

## What exists

- The store at `1546126a`: `src-store/softland/store/`, with `H4a`'s
  section of `R4/builds/H-report.md`.
- The two reviews, with their scripts:
  `R5/reviews/rh2-b19682b1/RH2-report.md` (`rh2_pure_attack.clj`,
  `rh2_cluster_attack.clj`) and `R5/reviews/rh3/RH3-report.md`
  (`rh3_attack_pure.clj`, `rh3_attack_ipc.clj`). They were run on
  `b19682b1`; hold each against `1546126a` before you trust a line
  number.
- The proofs. With Clojure alone: `clojure -M:store -m
  softland.store.<name>` for `act-proof`, `allowed-proof`,
  `cover-fence-proof`, `door-proof`, `editions-proof`, `intents-proof`,
  `pins-proof`, `read-path-pure-proof`, `seam-proof`, `stands-proof`,
  `voices-proof`; and `step-conform`, which also needs the Lean's
  program. With a cluster: `gates-proof`, `second-run-proof`,
  `weight-proof`, `read-path-proof`.

## The work

Each item: run the review's own case and keep the red; mend; run it
again; add a sentence to a proof that holds it.

1. **A keyword the store cannot write** (RH2 4;
   `door/ceilings.clj`). The door lets in a keyword of up to 65,536
   characters; Rama's writer throws at 32,768 UTF-8 bytes, so a thing
   the door approved ends its append in an error. The ceiling counts
   the UTF-8 bytes of the keyword's whole text, namespace and name.
   Build its number as one named number set to **1,024**: Sid has been
   shown that number and has not typed it, so it comes first under
   "What comes to Sid". Then look at every other kind of value the door
   lets in and say, for each, whether Rama's writer has a bound that
   the door does not hold.
2. **The index must not change a verdict** (RH2 1, RH3 P0-1;
   `gate/seam.clj`, `next-fold`). The reads that only the index needs
   are counted with the judge's against the act's ceilings, so a lawful
   act at the ceiling is refused. A taken act stays taken whatever the
   index costs.
3. **Nothing is thrown past the seam** (RH2 10; `gate/seam.clj`,
   `record/keys.clj`). The seam's page says that an edition or a fold
   that throws refuses the act. Two places do not keep it: an edition's
   copy step, and a read whose number is nil. Make the page true, and
   look for a third.
4. **The live sign-in ways in the door's read**
   (`module/door_reads.clj`, and what feeds it). `door-read` gives one
   more key, `:ways`: the base's live sign-in ways at the base point it
   gives, in the order they were added, each `{:id <the way's id>
   :word <the value its piece of the policy was given>}`. The callers
   are being built against exactly this form
   (`R5/C2a-callers-act-1.md`); if you must leave it, say so first in
   your report.
5. **The order of the index** (RH3 P1-2; `record/rows.clj`). A key
   that ends where another goes on sorts after it, so a read of a range
   gives wrong rows. The index is made again from the depots, so its
   keys may change; say what a store that already holds rows must do.

## What done is

- Commits by concern on your own branch (`R5/CLOUD.md`), made from
  `1546126a`. Nothing merged, nothing pushed but that branch.
- Each of the five shown red, then green, with the review's case and a
  sentence of a proof.
- Every proof that needs Clojure alone passes, and `step-conform` at 0
  differences on the machine's inputs if the Lean's program can be
  built. If the pinned fixture (`editions/edition_1.edn`) moves, say
  what moved it.
- **Owed on Sid's machine**, named in your report as not run: the four
  cluster proofs, sentence 20's times, and one act at each of the
  door's ceilings sent through a cluster.
- A section "H4m" in `R4/builds/H-report.md` on your branch: what was
  built, the reds, every change beyond this page, what is owed, and
  what comes to Sid.
- The last commit's message begins `H4m done, cluster proofs owed:`.
- Your last reply, in at most ten lines. A session does not judge its
  own build, and your reply says so.

## What comes to Sid

The keyword's number. Any bound of Rama's writer that the door does
not hold. Anything you found that meets a test of the cut and is not
among the five: report it, do not mend it.

## What not to touch

- Every finding in "After act 1" of `R5/ACT-1-CUT.md`, however near
  your hands are to it. A mend of one is not thanks to be had: it is
  new code that nobody will review before act 1.
- The read path beyond `record/rows.clj` and what must follow its
  order. The word "layer" stays for now.
- `path2/module`, `path2/callers`, `path2/deploy`, `main`: read them,
  push to none. `proofs/LAWS.md`, `proofs/PASS-3.md`, `proofs/Machine`,
  any "Decisions of …" section of `src-store/README.md`.
- No attribution line of any kind in a commit. Never read
  `src/app/server/env.clj` or a `.env` file.
