Written on 17 December 2026, after `C2a done, cluster proofs owed:` (`ca21bf99`) and `H4m done, cluster proofs owed:` (`03a31dad`). It is what `C2a` could not do in a cloud clone: the callers on a cluster, against the mended store. With it part C2 of `R5/C-callers.md` is done.

Started by `launch C2b`, which opens it in pi on Sid's word of 17 December (it was written for opus at effort xhigh, and `LAUNCH_AGENT=claude launch C2b` starts it so), on Sid's machine, once Sid has brought `C2a` onto `path2/callers` and `H4m` onto `path2/module` (two fast-forward merges; the launcher waits on both). It works in `/mnt/data/projects/Softland-path2-callers` and reads `/mnt/data/projects/Softland-path2-module`. It can run beside `D1m` and `RC2a`.

# Run 5 · C2b: the callers on a cluster

## The goal

`setup`, a first sign-in, her making act, a write and a read have each
been judged by the store's own gate in memory, with a stand-in for the
door's read. Nothing of the callers has run on a cluster since the
act's form changed, and the proofs that did so no longer load. Run the
road to act 1 on the in-process cluster against the store as `H4m`
left it, with no stand-in, and bring the callers' cluster proofs back.

`R5/C-callers.md`, part C2, is your brief, with `R5/C2a-callers-act-1.md`
and the section "C2a" of `R5/callers-report.md` for what is built. This
page says only what is left and what differs.

Paths are from `/mnt/data/projects/Softland-path2-callers`; `R5` is
`src/proposal/waist1-machine-2026-12-15/run-5`.

Work in this one session. Start no subagent. Load the `rama` and
`rama-pitfalls` skills before any Rama is read or written.

## What exists

- **The callers**, on this branch at `C2a`'s last commit. Its five
  pure proofs pass (wire 70, command line 65, runtime 62, Auth's
  reference 243, module check 51).
- **The store**, `/mnt/data/projects/Softland-path2-module` at `H4m`'s
  last commit: read it, edit nothing there. Its door's read now gives
  `:ways` (`src-store/softland/store/module/door_reads.clj`). Give its
  `src-store` to the aliases with the `-Sdeps` that part C2 shows.
  `H4m`'s proofs, pure and on a cluster, were run again on this
  machine on 17 December and passed (`R5/ACT-1-CUT.md`, the last
  section).
- **What does not load.** `test-runtime/softland/runtime/permissions.clj`
  requires `softland.store.gate.first-act`, which the store no longer
  has, and ten proofs stand on it and on permission forms of before
  brief A (`:allows`, `declaration/owner-allows`): `checks`, `proof`,
  `cluster-proof`, `two-lines-proof`, `make-lane-proof`,
  `command-proof`, `command-review-proof`, `line-review-proof`,
  `review-faults-proof`, `worker-kill-proof`. About 3,000 lines.
  `drive`, `open-session-proof`, `clock-ahead-proof` and the attacks
  load.
- **The cut**: `R5/ACT-1-CUT.md` on `main`. A thing in its list "After
  act 1" is not built here.

## The work

1. **The road, first.** On the in-process cluster, against the store's
   real door and its real read: `setup` and the base's five first
   acts; `serve` before `setup` and after it; a first sign-in; her
   making act; one write; each answer read back by lane and act id.
   These are part C2's sentences 5 and 7. Move the shared helper to
   the store's forms as far as these two need, and no further yet.
2. **What the cluster shows wrong, mended.** A difference between the
   stand-in and the real `:ways`, or between the gate in memory and
   the gate on a task, is the callers' to mend here, red first. A
   change that the store needs is a line of your report, not an edit
   of the store.
3. **Auth on a cluster**: its cluster proofs (`module_harness`) with
   the new write `own-lane-refused` and the changed enter.
4. **`run end` on a cluster**: a lend to a run, and its end taken by
   the store.
5. **The ten proofs.** For each, say in one line what it holds. Move
   to the store's forms each one that holds something on the road to
   act 1 or a row of "Before act 1" in the cut (a resend after a
   crash, an answer after a worker is killed, the making of her lane
   are of that kind). One that holds only what the cut puts after
   act 1 is not moved: its name, what it holds and the row it belongs
   to go in your report. Do not weaken a check to make it load: a
   check that no longer has a meaning under the new forms is named as
   such and left out.

Part C2's sentence 6 ("every proof of the runtime, the wire, the
command line and Auth passes") reads here: every proof passes, or is
named in your report under item 5 as waiting. That reading is this
page's, made from the cut, and Sid's to turn.

## Not here

Pacing; a lend of the right to make lanes for an agent's `lane new`;
`seam/ownership-of`; `raised`; the Node command line. Each is a row of
"After act 1". What `RC2a` finds is not yours unless Sid hands it to
you.

## What done is

- Commits on `path2/callers`, in its worktree, by concern. The last
  one's message begins `C2 done:`. Nothing merged, nothing pushed.
- Sentences 5 and 7 printed `PASSED` by a proof on the in-process
  cluster, each shown red once; sentence 6 as read above; sentences 1
  to 4 still pass.
- Each cluster run behind the one lock:
  `flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock …`
- A section "C2b" in `R5/callers-report.md`: what ran; what the
  cluster showed that the pure proofs did not; each of the ten proofs,
  moved or waiting, with its line; every change beyond this page; each
  choice made for someone who uses Softland; what `D2` needs to know
  to run `setup` and `serve` on a real node.
- Your last reply, in at most ten lines: the sentences, the proofs
  moved and waiting, what comes to Sid. By the cut this part gets no
  review of its own: `RC2a` reads the callers' build, and the attack
  on the outer boundary comes after.

## What comes to Sid

Whatever part C2 says comes to him. Beside it: anything you found that
meets a test of the cut and is not in your brief is reported with its
test, not mended.

## What not to touch

- Everything under "What not to touch" in `R5/C-callers.md` holds: the
  store's files; `proofs/LAWS.md`, `proofs/PASS-3.md`, any "Decisions
  of …" section; other sessions' files, branches and worktrees; no
  `rm`, no `git checkout`, `restore`, `reset` or `clean`; nothing kept
  under `/tmp`; zsh; edit no source while a sequence of proofs still
  has one to start.
- `D1m` runs a real node on this machine while you work. Take no port
  that something holds, and never run `bin/store-node`, `bin/land` or
  Rama's `rama` command.
- Commit only on `path2/callers`, your own paths by name: `git add --
  <path> && git commit -m "…" -- <path>`. No push, no merge, no
  attribution line of any kind.
- Never read `src/app/server/env.clj` or a `.env` file; name an
  environment symbol, never its value.
