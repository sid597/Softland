Written on 16 December 2026, and made ready the same day after sitting 3 (`R5/sitting-3-answers.md`); not started. The list of callers is to be held against the tree again on the day C1 starts.

Model opus, effort xhigh. Started by the launcher (`launch C1`, `launch C1b`, then `launch C2 --wait`). C1 waits on builds A to G merged, with A2's two parts, and on `fix/auth-before-first-act` merged. C1b (`R5/C1b-callers-mend.md`) fixes H3-independent RC1 breaks + the complete wire DoS guard on `path2/callers`. C2 waits on `C1b done:` on `path2/callers` AND on both halves of the post-review store mend (`H4b done:` on `path2/module`, after H3 + RH2 + RH3 + H4a + H4b).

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

Of 16 December, sitting 3 (`R5/sitting-3-answers.md`, answer B and
"For brief H and for the callers"; the laws' sixth pass, laws 16, 23,
31, 56):

- **The base's first owner: road (b).** She sends the base's first
  acts herself, at deploy, and `:system` sends nothing: her first key,
  unsigned; then her seat and the base's first owner state, signed with
  that key; then her voice and the act that adds the first sign-in way,
  both signed. Each carries `:signed-in` with `:deploy` as its
  verifier, which the gate takes only from her and only until the
  base's policy has ever held a sign-in way.
- **A session's lines, each his to stop:** `setup` makes her person id
  before any sign-in, and her account links to it at her first sign-in;
  `setup` makes her key and, by default, a spare; the door opens to
  others only after the base has its owner and a sign-in way.
- **Builds A to G and the two fix branches are merged onto
  `path2/store`**, not onto `main`. Your worktree is made from it.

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

**C2, what needs the module (and the H3-dependent catches from `R5/callers-report.md`, `RC1`, and `H3`'s section of `R4/builds/H-report.md`).**
*(Note: Wire DoS, `write e k nil`, `send-file!` journal, `send-her-making`, `send-all-now`, and Auth `module_harness.clj` arity are owned by `C1b` — do not duplicate; verify they remain green.)*
- **Loading H's store without merging:** `/mnt/data/projects/Softland-path2-module` is among your read directories (read-only; do NOT edit it). Because `path2/callers` branched from `path2/store` before H1–H4, run `:runtime` (and `:wire`/`:command` when needed) with `-Sdeps` replacing `"src-store"` with `"/mnt/data/projects/Softland-path2-module/src-store"` so H4's real store module and read path replace the stale `src-store` on this branch without merging:
  `clojure -Sdeps '{:aliases {:runtime {:replace-paths ["/mnt/data/projects/Softland-path2-module/src-store" "src-auth" "src-wire" "src-runtime" "src-command" "test-wire" "test-runtime"] :replace-deps {org.clojure/clojure {:mvn/version "1.12.4"} com.rpl/rama {:mvn/version "1.6.0"} missionary/missionary {:mvn/version "b.46"} ring/ring-core {:mvn/version "1.11.0"} ring/ring-jetty-adapter {:mvn/version "1.11.0"} org.clojure/data.json {:mvn/version "2.4.0"}} :jvm-opts ["-Xss16m" "-Xmx4g"]}}}' -M:runtime …`
- `door/open` is given the function `door-reads/base-point-reader` gives (or `door-read` directly); an answer is asked by lane and act id.
- **H3 read path migration & CLI catches (`RC1` + `H3` report "For C2"):**
  - Migrate all runtime/CLI queries to H3's form (`{:through [[lane part]]}` — part always named; `{:asks [:lane] :lane ids/base-lane}` in `sign-in/born?`; `{:asks [:held who] :lane l :asker …}`; remove stale `:stores-own-facts`, `:with`, `:from-lane`, `:points-at`, and `first-act` requires).
  - Read `:held` in H3's actual form (`{:id :kind :holder :part :see :write :give :exact :weight}`) in `http.clj` (`rights-of`) and `command/main.clj` (`allowing`, `stands-on-for`), removing C1's temporary dual reading, fixing `(contains? allows right)` false positives on `false`, and filtering `stands-on-for` by `--part` (`:part` / ownership covers all parts).
  - Fix `give!` (`command/main.clj:688-715`) to require `:give` in `needs` when passing to another person or another person's agent (Laws 24, 60) and to return `:permission (ids/item-id act-id 0)` (needed for scripts and B8 `run end`).
  - Fix `based-on-of` (`raised`, `command/main.clj:618-627`) for R2 opaque UUID row IDs (and update `command_pure_proof.clj`'s mock away from old `[[lane uuid] 0]`; align with H4b's `:act` / `:based-on` readback).
  - Thread `--part` into read commands (`read`, `entity`, `raised`, `watch`) and `sign-in/name-of` (Law 34), and make `seam/ownership-of` read live ownership instead of hardcoding birth ownership (`item-id 1`) if a person's ownership was replaced.
- **Auth `:own-lane-pick` unbricking (Sid locked, 17 December):** Today `RootEntered` freezes `:own-lane-pick` forever on first `enter`, so if `her-making` is refused once (Law 54), the account is permanently bricked. Keep the same pick while `:own-lane-made?` is `false` on crash, timeout, or `:waits` (preserving idempotent retries), **but allow Auth to rotate `:own-lane-pick` while `:own-lane-made?` is still `false` when `her-making` returns a definitive gate `:refused`**, and freeze it permanently once `own-lane-made` succeeds. Prove red then green.
- **`:signed-in` verifier context (Laws 30–31, `RC1` #5.3):** Pass verifier/caller context (not bare `who`) into `:signed-in`, so multi-verifier provenance is preserved and `send-her-making` / `send-now` cannot forge outcomes from `who` alone. Do not silently swallow `Throwable` in `outcome-of`. Each send carries its sign-in outcome: who signed in, the id of the sign-in way's piece of the policy, and when.
- **Wire pacing & Law 60 / Law 55 (`RC1` #9.1):** Wire pacing callers (`door/pacing/room-under`) against the base's policy (`door-read`), update **both** `seam/make-agent-now` AND `sign-in/answer!` (`/yes` new-agent flow, `sign_in.clj:236`) to derive agent IDs via `ids/agent-id (person-party root) pick` keeping the UUID `pick` for `:softland.store/whose-agent` (Law 60), and wire `whose-agent` + base `:softland.store/right-to-make-lanes` lend for an agent's `lane new` (or document any remaining Auth/UI call for Sid if blocked).
- `setup` makes the first owner's person id and her keys (active + spare), and sends the base's first acts as road (b) has them, each with the `:deploy` stamp (registering both the active key and the spare public key so Sid starts with a live backup key alongside the store's key-lockout guard). Sent again after a crash, each is the same act (the same pick). **Owner key handling (Sid locked, 17 December):** write the active private key only to an explicit path (`--key-out`, e.g. a `root`-owned `chmod 600` path or offline USB, never a default path readable by `sid`-user AI agents, never in git, never in Softland, never in logs or CLI arguments), and output the spare private key once for offline paper/USB storage.
- **B8 (`run end`, Sid locked, 17 December):** `run end` also sends an end-permission act in the store for what was lent to that run (so Law 25 ends anything the run sub-lent) alongside closing the session in Auth. Keep minimal local tracking of run lend IDs in the command's local state (or note any gap in `callers-report.md`).
- `serve` gives nobody but her a way in while the base has no owner (`{:asks [:lane] :lane ids/base-lane}`) or no live sign-in way (read from `door-read`'s `:ways`, added in H4b).
- `runtime/pure-proof` passes directly against H4b's real `src-store` (no scratch stand-ins), and the cluster proofs pass, each behind the one lock.

## What done is

- Commits on `path2/callers`, in its worktree, by concern. Nothing
  merged, nothing pushed. Each part ends with a commit whose message
  begins `C1 done:` or `C2 done:`; the launcher starts C2 on the
  first.
- Each sentence below printed `PASSED` by a proof, and shown red once:
  1. No caller writes or reads an act id of the form before.
  2. The same act sent again after a crash of the command line gets
     the first answer.
  3. The frame of S-1 (and C1b's oversized numeric, `#_`, and ratio frames) is
     refused in under 10 ms.
  4. No record of Auth holds a lane's id or an act's id that it did
     not make from a pick.
  5. (C2) On the in-process cluster: `setup`, a first sign-in, her
     making act and one write are each taken, and each answer is read
     back by lane and act id.
  6. (C2) Every proof of the runtime, the wire, the command line and
     Auth passes.
  7. (C2) On a base with no owner, or with no sign-in way, `serve`
     takes no act and no sign-in from anyone else; after `setup` it
     does.
- `R5/callers-report.md` on the branch: what was built; every change
  beyond this page from `git diff --stat`; each choice it makes for
  someone who uses Softland and where it lives; what could not be
  built as this page says, with your position.
- Your last reply: done or not, the sentences passed, and that a
  fresh session should review the diff, in at most ten lines.

## What not to touch

- The store's files under `src-store/` and `test-store/`: brief A's
  and brief H's. `path2/act-door` and `path2/module`. A change the
  store needs is a line of your report.
- `proofs/LAWS.md` and `proofs/PASS-3.md`: no session writes a law or
  answers a question. No "Decisions of …" section of
  `src-store/README.md`.
- The files, branches and worktrees of every other session. A change
  that another session's file needs is reported, not made.
- Other sessions commit on `main` while you work. Before a commit
  there read `git log --oneline -3` and `git status --short`, and put
  your path in the commit itself: `git add -- <path> && git commit -m
  "…" -- <path>`. No push, no merge, no attribution line of any kind.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git
  reset`, `git clean`, `git branch -d` or `-D`, `git stash drop` or
  `clear`. Sid's settings ask about each, and this session refuses what
  they would ask, so such a command stops your step. A scratch file is
  left or written over. Nothing you want kept goes under `/tmp`.
- The shell is zsh: an unquoted variable is not split into words. A
  proof that needs a cluster runs behind the one lock, with `flock`:
  `src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
  Edit no source while a sequence of proofs still has one to start.
  Never open a file under a `runs/` folder whose name begins `raw-`.
  Never read `src/app/server/env.clj` or a `.env` file; name an
  environment symbol, never its value.
