# What both builders need

You are one of two builders of an experiment. The design is settled in
[PROTOCOL.md](../PROTOCOL.md): read it from top to bottom first. You build to
it and run it. Where it cannot be built as written, do not design around it:
write the wall in your notes, with what you tried, and carry on with the next
part. A session orchestrates and judges the results; it wrote these pages.

## The rules, which the root page sets

- Never read `src/app/server/env.clj` or any `.env` file.
- Do not commit, do not push, and write no attribution line anywhere. The
  orchestrator commits.
- Change nothing outside `src/proposal/code-in-softland-2026-12-05/` in the
  repository: no kept tree (`src-store`, `src-auth`, `src-wire`,
  `src-runtime`, `src-command`, their `test-*` trees), no `deps.edn`. Read
  them freely.
- Scratch, large outputs and every tree that is brought out of the store go
  under the scratch folder that your brief names, never into the repository.
- Add no cache, anywhere. If the program wants one, stop that part and write
  it down as a finding: what is read again and again, and what read is
  missing.
- Where the store refuses a thing or cannot say it, that is a result. Record
  the store's own word for it, count it, and go on.
- Keep apart, in everything you write: what a run printed, what you read in
  source, and what you judge.
- The rig, the old server and Inland (`src/proposal/rig-2026-09-25/`,
  `src/app/server/`, `src-inland/`) are examples: take no form, name or call
  shape from them.
- Words: an **act** is what a maker sends; a **lane** is the store's unit of
  order; a **run** is a party `:run.<id>`; a **key** is a fact's key. Do not
  use "layer" for a lane.

## The machine

- A cloud container: 4 cores, 15 GB of memory, Linux, `bash`. Java 21, the
  Clojure CLI, Node 22 and Python 3 are installed. The dependencies of the
  aliases `:store`, `:store-module`, `:runtime` and `:command` are already
  downloaded. Maven Central and Clojars are reachable for more.
- Each JVM prints two lines that begin `Picked up` on stderr: filter them.
- A foreground `sleep` is refused. To wait, run the long thing in the
  background and poll it with a loop, or use
  `python3 -c "import time; time.sleep(5)"`.
- Memory is the tight thing: the runtime takes up to 4 GB, a Rama proof the
  same. Give the experiment's own JVMs `-Xmx2g` or `-Xmx3g`, and do not run
  two Rama proofs at once.
- The repository is at `/home/user/Softland`. `main`'s history since
  6 October is fetched (`origin/main`, 450 commits). The subject commit is
  `26937a0e45e2f46101955666d952ac00f79e4eb6`.

## The store, as this session ran it today

The whole path was run by hand before you: a program signed in as an agent,
made a lane, started a run, lent to the run, wrote a fact as the run, read
it back, and read the lane's acts. The commands that worked:

```sh
# the runtime, on Rama's in-process cluster; it listens after about 32 s
clojure -M:runtime -m softland.runtime.main serve --stand-in-google \
  --first-person-email first@example.com --port 8500

# the first person signs in through the stand-in's form, as a browser would
curl -s --noproxy '*' -D h.txt -o /dev/null -X POST \
  'http://localhost:8500/sign-in/stand-in?next=%2F' \
  -H 'Origin: http://localhost:8500' \
  --data-urlencode 'sub=1001' --data-urlencode 'email=first@example.com' \
  --data-urlencode 'name=First Person'
# -> 303 to /sign-in/name?...; the cookie `softland-sign-in=...` is hers.
#    GET that page with the cookie, take the hidden field `act`, and POST
#    /sign-in/name?next=%2F with `act` and `name`.

# a program asks to be signed in as an agent of hers; it prints a link with a code
SOFTLAND_HOME=<dir> clojure -M:command -m softland.command.main sign-in --agent experimenter

# her yes, at the page, with her cookie
curl -s --noproxy '*' -b "$COOKIE" -X POST 'http://localhost:8500/yes' \
  -H 'Origin: http://localhost:8500' \
  --data-urlencode "code=$CODE" --data-urlencode 'say=yes' \
  --data-urlencode 'as=new-agent' --data-urlencode 'label=experimenter' \
  --data-urlencode 'see=yes' --data-urlencode 'write=yes'

# then, as that program
softland lane new                      # {:made <lane> :permission <uuid>}
softland run new --model <name>        # {:run :run.<id>}
softland give :run.<id> <lane> act     # the agent lends to its run
softland write <e> <k> <v> --lane <lane> --run <id>
softland read <e> <k> --lane <lane> --run <id>
softland acts 0 5 --lane <lane> --run <id>
```

(`softland` there is `clojure -M:command -m softland.command.main`.) The
proofs' driver does the same steps from Clojure:
`test-runtime/softland/runtime/drive.clj` (`sign-in`, `yes`, `program`). It
requires only the wire and the command line's client, so it loads without
Rama.

Use `--noproxy '*'` with curl for localhost: the container routes other
traffic through a proxy.

Where to read, in this order, and no further than you need:

- `src-store/MODEL.md`: what the store keeps, what can be asked, what it
  promises. Read it whole.
- `src-command/softland/command/client.clj`: the library by which a Clojure
  program speaks to the runtime (`ask`, `waited`, `connect`, `hello`, `say`,
  `watch`). One connection is one session. Speak through this library, in
  one long-lived JVM; do not start the command line once for each act.
- `src-command/softland/command/main.clj`: each command is an example of how
  a word is said: `write!`, `give!`, `lane-new!`, `run-new!`, `send-file!`,
  `read!`, `acts!`, `held!`.
- `src-wire/softland/wire/words.clj`: every word of the wire and its bounds
  (`max-frame-bytes`, `max-acts-of-one-word`).
- `src-store/softland/store/read_path/query.clj`: the form of a query
  (`:place`, `:entity`, `:range`, `:points-at`, `:acts`, `:held`) and the
  read path's numbers.
- `src-store/softland/store/door/declaration.clj`: the limits, and the
  declaration's check. `src-store/softland/store/door/text.clj`: the one
  text of a value, which is how the store counts a value's bytes.

The numbers that the design leans on (read in source, not all run): 256
facts in one act; 65,536 bytes for the text of one value under a plain key;
about 18 MiB for one act; ten lanes made for each sign-in in sixty seconds;
32 marked keys for a lane, said when the lane is made (`:make-lane` takes
`:marked-keys` and `:builds-on`; after that only the person may set them); a
read of a range gives at most 20,000 places and waits at most 10 seconds.

## The program

- Clojure, under `src/proposal/code-in-softland-2026-12-05/src/`, namespaces
  under `x1.`. Its classpath is given on the command, never in `deps.edn`:

  ```sh
  clojure -Sdeps '{:aliases {:x1 {:replace-paths ["src-store" "src-wire" "src-command" "test-runtime" "src/proposal/code-in-softland-2026-12-05/src"] :replace-deps {org.clojure/clojure {:mvn/version "1.12.4"} rewrite-clj/rewrite-clj {:mvn/version "1.1.47"}} :jvm-opts ["-Xmx3g"]}}}' -M:x1 -m x1.main <command>
  ```

  Put that in a small script `bin/x1` in the experiment's folder.
- Everything that it reads of the subject comes from git at the subject
  commit (`git show <commit>:<path>`, `git ls-tree -r`, `git cat-file`),
  never from the working tree.
- Ids, order numbers and key names are fixed in the briefs, so that the two
  builders' parts fit. Every id is a UUID.

## What you leave behind

- Your code, under `src/`.
- For each pass, `runs/<pass>/RESULT.md`: what was run, each number with the
  one command that makes it again, what the store refused and its word for
  it, and what was not done. Beside it the numbers as EDN or TSV. Small
  files only: nothing over 2 MB goes into the repository; larger output
  stays in scratch, and the page says where and how to make it again.
- `runs/builder-<n>-notes.md`: your notebook, an entry with the time (UTC)
  for each thing that you ran, each wall, each fork that you took and why,
  and each place where you departed from the procedure.
- Your last message is your report, and you also write it to
  `runs/builder-<n>-report.md`: at most 60 lines. For each pass: done or not,
  the headline numbers, the walls. Then the list of files that you made.

## Time

It is about 20:00 UTC on 5 December. Stop starting new work at 00:15 UTC on
6 December, write up what is done, and report by 00:30 UTC. A part that is
not done is said as not done. An honest half is worth more than a whole that
was not checked.
