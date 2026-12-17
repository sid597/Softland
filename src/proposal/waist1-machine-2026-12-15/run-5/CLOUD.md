Written on 17 December 2026. For a session that runs one of run 5's briefs in a cloud clone of the repository, while Sid's machine is off. Read this page first, then the brief. Where the two differ, this page stands.

# Running a brief of run 5 in a cloud clone

## What is different here

The briefs were written for Sid's machine. You are in a fresh clone on
a small machine that is thrown away when you stop. Three things follow:
the paths are other paths, what you leave in a scratch folder is lost,
and nothing that needs a cluster or a stopwatch can be trusted here.

`R5` is `src/proposal/waist1-machine-2026-12-15/run-5`, from the
clone's root.

## The paths

| The brief says | Here |
|---|---|
| `/mnt/data/projects/Softland` | the clone's root |
| a worktree, `/mnt/data/projects/Softland-path2-<name>` | one you make: `git fetch origin path2/<name>`, then `git worktree add ../wt-<name> <the commit the brief names>` |
| `git -C /mnt/data/projects/Softland archive <commit>` | the same from the clone's root, after the fetch |
| others' reports and scripts, `/mnt/data/projects/research/softland/reviews/<name>/` | `R5/reviews/<name>/`, to read |
| `H4a`'s kept output, `…/research/softland/path2-module/h4a/` | `R5/reviews/h4a/` |
| the rehearsal's logs, `…/research/softland/deploy-rehearsal/logs/` | `R5/reviews/d1-logs/` |
| your own scratch copy, `…/research/softland/reviews/<yours>/` | `../scratch/<yours>/`, beside the clone |
| the Lean's program, `…/proofs/.lake/build/bin/machine` | build it: in `proofs/` of a worktree at the commit under review, `lake build machine` |

A branch that the fetch cannot find, or a file this table sends you to
that is not there: say so in your report and go on with what you have.

## Step 0, before the brief

Say in three lines what you have: the commit of the clone, whether
`java` and `clojure` run, and whether `lake` runs.

- No `clojure`: install it under your home, from
  `https://github.com/clojure/brew-install/releases/latest/download/linux-install.sh`
  with `--prefix "$HOME/.local"`.
- No `lake`, and the brief uses the harness against the Lean: install
  `elan` and build the program. If the network refuses it, the harness
  is "not run" in your report, with the host that was refused.
- The store's pure proofs and attack scripts need only
  `clojure -M:store`, which takes Clojure from Maven Central.

Do not spend more than a few minutes on tools. A review that reads and
runs the pure scripts is worth having without the rest.

## What not to run here

- Nothing that starts a cluster, in process or real. This machine is
  about a sixth of the one the proofs were run on. Mark it "not run:
  cloud".
- No claim about time. A sentence with a limit in milliseconds or
  seconds can be read here, not measured.
- A command that runs longer than a few minutes goes in the
  background, with its output in a file.

## A build

A brief that mends or builds, and does not review, works like this
here:

- Make a branch of your own from the commit the brief names:
  `git fetch origin <its branch>`, then
  `git worktree add -b cloud/<the brief's name, in small letters> ../wt-build <that commit>`,
  and work in that worktree. Edit the files the brief gives you there.
- Push that one branch, at each commit that leaves the proofs passing,
  so that a stop of this machine loses little.
- Run every proof that needs Clojure alone. What needs a cluster or a
  stopwatch is not run here: name each such proof in your report as
  "owed on Sid's machine". The brief's last commit says so in its
  message.
- A second branch you only read (the store, for the callers) is a
  second worktree at the commit the brief names. Change nothing there.
- The three rules below on pushing, on attribution and on stopping
  hold for a build as for a review.

## Handing a review back

The brief says "no push" and "change nothing in the repository". Here
that reads:

- Change no file that exists. Add your report and every script you
  wrote under `R5/reviews/<the brief's name, in small letters>/`.
- Commit them on the branch this session was given; if you are on
  `main`, make `cloud/<the brief's name>` first. Push that one branch.
  Push nothing to `main` or to a `path2/` branch, open no pull request
  unless you were asked, merge nothing. No attribution line of any
  kind in a commit.
- The first line of your report names the model you are. A review is
  for a model other than the one that built the change (`opus`).
- If you are stopped by something you cannot work past, write what
  stopped you in the report, push, and end.

## What still holds

Everything else in the brief and in `CLAUDE.md`: one session, no
subagent; break the change, do not confirm it; mark each finding
`[run]` or `[read]`; no law is written and no question of Sid's is
answered; never read `src/app/server/env.clj` or a `.env` file.
