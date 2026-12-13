# Deploy readiness: one node, signed in as Sid, first real act

Written 13 December 2026 against `main` at `48d33ebc`. It answers one
question: what is the least glue still missing to boot Softland on one node,
sign in as Sid, and send a first real act.

## The answer

A one-node Softland that keeps nothing runs today. For a node that keeps its
data, three pieces of glue were missing and are now on the branch
`fix/auth-and-deploy-readiness`: a jar of `Store` and `Auth` that Rama can
deploy, a deploy step for the two, and a one-node launcher. They are checked
as far as they can be without a cluster of their own; the launch on a real
cluster has not been run. Signing in as Sid for real still needs a Google
client id and an https origin. No signed-in surface has to be built for the
first act: the name page and the command line both send one.

## What runs today (run, 13 December 2026)

Run on this branch, port 8517, on Rama's in-process cluster:

| Step | How | Result |
|---|---|---|
| Boot | `clojure -M:runtime -m softland.runtime.main serve --stand-in-google --first-person-email first@example.com --port 8517` | `/health` gave 200; the setup ran by itself and invited the first person |
| Sign in | POST `/sign-in/stand-in` with `sub`, `email`, `name` and the header `Origin: http://localhost:8517` | 303 to `/sign-in/name`, cookie `softland-sign-in` set; `/` then said "You are signed in. Your id is `:person.…`" |
| First act | POST `/sign-in/name` with the form's hidden `act` id and `name` | 303 to `/`: the act was taken |

Two things the run showed that the pages do not say:

- The post is refused (400) unless `Origin` is the runtime's own origin. That
  origin is `http://localhost:<port>` by default, so `http://127.0.0.1:<port>`
  is refused until `--origin` names it.
- The name post is refused (400) without the hidden `act` id of the form.

Not run here: the command line's road (`clojure -M:command -m
softland.command.main sign-in`, her yes at `/yes?code=…`, then `write
:chair-7 :colour :green`). It is read from `src-command/README.md:34-38` and
is held by the proofs under `test-runtime/`.

Everything this run wrote was lost when the program ended: `in-process-cluster`
(`src-runtime/softland/runtime/main.clj:130-137`) is `com.rpl.rama.test`'s.

## The glue for a node that keeps its data

In the order in which they block. Pieces 1 to 3 are built on the branch.

1. **A jar that holds `Store` and `Auth`: built.**
   `clojure -X:build softland-modules-jar` (`src-build/build.clj`) packs the
   source of `src-store` and `src-auth` and no library into
   `target/softland-modules.jar`. Checked: with Clojure and Rama alone beside
   the jar, both module namespaces load from it and give the names
   `softland.store.module/Store` and `softland.auth.module/Auth`.
   `build/module-jar` still packs `src` alone, for the earlier app.
2. **A step that deploys the two modules: built, not run on a cluster.**
   `bin/land deploy` now launches `Store` and `Auth` from that jar with
   `--tasks 4 --threads 2 --workers 1`, the numbers that the in-process
   cluster and the proof cluster of
   `src/proposal/runtime-2026-11-21/spine/BUILD.md` ran them with. The number
   of tasks is fixed when a module is launched, so it is a number to choose
   before the first real launch. A module that runs already is left as it
   is. `bin/land deploy app` launches the earlier app's five modules as
   before. Checked with `LAND_DRY_RUN=1`, which prints each launch and
   touches no cluster; a Rama cluster of another piece of work was running on
   this machine, so nothing was launched.
3. **A launcher: built, its kept modes not run.** `bin/softland-node`:
   `try` (nothing kept: in-process cluster, stand-in for Google), `setup`
   (once: cluster up, jar, deploy, invite the first person) and `serve`
   (every start: cluster up, runtime against the conductor). Checked: `try`
   booted and `/health` gave 200. `setup` and `serve` need the cluster and
   were not run. Nothing keeps the runtime up after it ends: no systemd unit
   and no image. The `Dockerfile` and `fly.toml` build the old `src` uberjar
   (`src-build/build.clj:16`).
4. **`setup` once, before `serve`.** On a conductor's cluster `serve` refuses
   a store that is not born (`main.clj:219-222`). Run
   `… main setup --conductor <host> --first-person-email <Sid's address>`
   once, then `serve`. This exists; it only has to be in the launch order.
   The address is the whole proof of who the first person is: whoever signs
   in with it within seven days is her.

## What is missing to sign in as Sid for real

5. **A Google client id.** `SOFTLAND_GOOGLE_CLIENT_ID` or
   `--google-client-id` (`main.clj:164`); there is no default. The client's
   authorised origin at Google must be the runtime's `--origin`.
6. **An https origin.** The cookie is `Secure` only when the origin is https
   (`src-runtime/softland/runtime/http.clj:254`), and the runtime serves
   plain HTTP on `127.0.0.1`. Needed: a proxy that ends TLS in front of it,
   with `--origin https://…`, `--host` and `--trusted-proxy` set.
7. **Or the stand-in, said as thrown away.** `--stand-in-google` signs
   anybody in as any invited account. On a conductor's cluster it starts only
   with `--thrown-away` (`main.clj:167-170`). It fits a first trial on a
   machine that only Sid reaches, and nothing else.

## The signed-in surface

Nothing is missing for a first act. Two surfaces send one today:

- The name page, `/sign-in/name`: her first own act, under her own id, in her
  own lane (`src-runtime/softland/runtime/sign_in.clj:193-208`).
- The command line, as her agent, after her yes at `/yes`.

What is not there, and is not needed for the first act: a page that speaks
`/line`. The signed-in home page shows her id and a sign-out button
(`http.clj:298-299`). So a person can say none of the words that are a
person's alone (`:invite`, `:take-back-invite`, `:accounts`,
`:unlink-account`, `:under`, `:end-sign-in`) except through a client made by
hand. The browser's client is piece 7 of the runtime's page and MCP is
piece 6; both are listed under "Not built" in
`src-runtime/softland/runtime/README.md`.

## Small things found on the way

- `deps.edn:101` gives the command without `serve`; run as written it ends
  with "Say what to do: serve, or setup."
- `main.clj:55` requires `com.rpl.rama.test` at load, so the runtime that
  speaks to a conductor carries Rama's test namespace too.
- `ration` gives nil (`src-runtime/softland/runtime/seam.clj:619-623`):
  nothing paces acts or reads by person.

## Before a second person is invited

Three findings about sign-in are open in `src/proposal/OPEN-FOR-SID.md`
(B1, B2, B3b). None of them is reachable in the first boot above: each needs
a word that only a person says (`:invite` with `:herself`, or
`:unlink-account`), and no page says those words yet. They become reachable
with the browser's client, or with a second person.

- **B1.** With `:herself` and an email claim, a mistyped address gives her
  person to whoever proves that address
  (`src-runtime/softland/runtime/seam.clj:853-875`).
- **B2.** An enter that Rama runs again after its account was unlinked can
  link the account to another person whose older invitation waits; and
  `$$invite-ops` keeps one record for each invite, which nothing sweeps.
- **B3b.** A person who unlinked every account is invited anew by the same
  word, which today is also the owner's way back in through `setup`.

Auth's reference proof passes as it stands (238 checks, run 13 December
2026), and it holds B2's replay and B3b in place as the contract
(`test-auth/softland/auth/reference_proof.clj:611` and `:498`;
`test-auth/softland/auth/QUESTIONS.md`, 35, 41 and 42). Each is written
there as a session's reading for Sid to turn, so none was changed on this
branch.
