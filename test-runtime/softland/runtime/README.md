# Runtime checks

[Parent: softland](../README.md) · [Runtime source entry](../../../src-runtime/README.md).

A check is explained once, by its sentence in its test file; a run prints that
sentence. This page says, for each file, what it checks, what a pass shows,
what state it changes, and what it does not reach.

| File | What it checks | State that it changes |
|---|---|---|
| [pure_proof.clj](pure_proof.clj) | The check of an ID token against tokens that a stand-in signs. Then it reads the source of the runtime, the wire and the command line for what each tree may hold. Then who may say each word of the wire's table: what the seam answers a visitor, and an agent and a person at a browser, each in a session and in none, and her root on a program's sign-in kept from before, of which the seam makes no caller: it is answered as a sign-in that is ended. Then the hash by which Auth is handed an email, that it needs the runtime's key and which key the program starts with, the ids of what one yes writes, and who may end an agent: whoever's own ending would end it, read from a list in which that is not who made it. Then where a series that the seam sends stops and what each of its acts is told, that a series with an act of another who sends none and asks nothing about that other, and which making act of a lane a person's browser may send, with Rama's two client calls that the door makes stood in for and no cluster. | None. |
| [drive.clj](drive.clj) | Nothing: it drives a runtime as a browser and as a program would, for the two proofs below. | None. |
| [checks.clj](checks.clj) | The runtime as a system outside it meets it, over real requests and over the line with the command line's own client: who may become a person, the name box, a program's sign-in, a yes that names her, which is refused, what a program is lent at her yes, what the page says of it after, and the same agent signed in again, the two carriers, an act and its repeat, nobody acting for another, an act and a query that carry a session, a connection that acts as the run of its session, a series, many watches on one connection, a session and a sign-in that end at another copy, an agent, the words that only she may say, refused to the command line, an invitation, two accounts of one person, who may name whom in an invitation and take one back, an invitation that is over or taken back, one that is over renewed by the same word, her accounts unlinked and her address invited as another person, a secret that is replaced, a session's time, the bounds. Over the line as a program and, for what only she may say there, as her browser. It is handed addresses, and both proofs below run it. | People, lanes and acts in the store and Auth that the copies stand on. |
| [road_proof.clj](road_proof.clj) | The road to act 1 on Rama's in-process cluster against the store's real door and read (`door-read`, `:ways`, `answer-by-act-id`): `serve` before `setup` (no owner) and with no sign-in way (first four acts only) refuses sign-ins and acts; after `setup` (all five acts of road (b)), `setup`, a first sign-in, her making act and a write are each taken and read back by lane and act id (Sentences 5 and 7); `give` to a run selects a `:give` permission and drops definitively refused lends; and `run end` (B8) ends the lend in the store and closes the session. Supports `red-sentence-5` and `red-sentence-7` modes. | A cluster that is thrown away; a temporary folder for the command line's file. |
| [proof.clj](proof.clj) | A store that is not born, the setup, a setup whose invitation is over before she comes and that is run again for her, and once more after she has entered, which writes no invitation, then, read from the records of Auth's depots, that her posts at the pages open no session and that nothing there names her but her account's number; what a runtime with no key and one with another key do; and then `checks.clj`, on Rama's in-process cluster with three copies of the runtime in one JVM. | A cluster that is thrown away at the end. |
| [command_proof.clj](command_proof.clj) | The command line as a program: each command run as a process with the command line's own classpath, against one copy of the runtime on the in-process cluster. | A cluster that is thrown away; a folder for the command line's file, under the JVM's temporary folder. |
| [command_pure_proof.clj](command_pure_proof.clj) | The command line's parts that need no runtime, called through their vars: how each command of its one list is typed, which plain arguments and flags it takes, a flag whose value is left out, one that the command does not take and one given twice, which typed values are text, which are data and which do not read, how a run is named, under which pick an act of a file is sent, that a file sent again after a crash of the command line gets its first answers, which files and which journals are not sent and stay as they were, that the disk holds a kept file before it takes the old one's name, the row that a retract writes, that no caller writes or reads an act id of the form before, what an act stands on with no `--stands-on` and whose act it is with `--run`, and the exit status of each kind of result. Then the library's sign-in against a stand-in that keeps what is posted to it: no body that is posted before her yes holds the secret that becomes the credential. | A loopback port for the stand-in, while that check runs; folders under the JVM's temporary folder, which go when it ends. |
| [command_review_proof.clj](command_review_proof.clj) | What the review of 26 November found in the command line, each command run as a process as `command_proof.clj` runs it: a command with an argument left out, with a flag whose value is left out or a flag that it does not take, with a value that begins as data and does not read, a file that is edited and sent again, or sent again after `new-session`, her no at `sign-in`, a watch that could not be sent, and a home that holds no sign-in. | A cluster that is thrown away; folders for the command line's files, under the JVM's temporary folder. |
| [cluster_proof.clj](cluster_proof.clj) | The setup and `checks.clj` across three processes on a cluster that stays up; then a copy of the runtime killed while an act is on its way, Rama's worker of the store's module killed during a series of acts, Rama's worker of Auth killed while a connection is held, and six thousand roots watched at once. A check of what follows a kill fails when no worker was found to kill. | The cluster's store and Auth, which keep it; the logs of the copies. |
| [worker_kill_proof.clj](worker_kill_proof.clj) | The cluster proof's two kills of Rama's workers alone, through its own steps, on one copy of the runtime. | The cluster's store and Auth; the log of the copy. |
| [two_lines_proof.clj](two_lines_proof.clj) | Where the store's line and the spine meet: a watch held on two copies when its permission is ended in the store, directly, above it, or for a run. On the in-process cluster, or on a cluster that stays up with two processes. | A cluster that is thrown away, or the cluster's store and Auth. |
| [clock_ahead_proof.clj](clock_ahead_proof.clj) | What two copies do after a write under a person's root whose time is ten years on, made through Auth's client as a copy with a wrong clock would make it: the connections of that root are not ended and their words are answered; a sign-in that Auth no longer watches is ended through another copy, and the copy that holds its connection ends it; a new connection and a new session are still opened under a sign-in that Auth no longer watches. Given `without-the-count`, it runs over a client that hands on no count of ends, and the sentence of the end must fail. | A cluster that is thrown away. |
| [review_faults_proof.clj](review_faults_proof.clj) | The five faults of the spine's review of 22 November, each as a sentence that failed before its fix. | A cluster that is thrown away. |
| [open_session_proof.clj](open_session_proof.clj) | The word `:open-session` and what drives a session: the wire's form, the browser's faces, a program's sessions across copies, and the command line's `new-session --model`. | A cluster that is thrown away. |
| [make_lane_proof.clj](make_lane_proof.clj) | **Waiting (after act 1).** Of before 16 December, when the word `:make-lane` was taken out: tests `:make-lane`, 10-lanes/min pacing, agent lane creation, and per-lane `:limits`, all of which `R5/ACT-1-CUT.md` places after act 1. Not moved in C2b; making her own lane is held in `road_proof.clj` and `proof.clj`. | A cluster that is thrown away. |
| [line_review_proof.clj](line_review_proof.clj) | What the review of 26 November found in what the line answers when it does not take a word, read as the frames that the line sends: a second watch under the number of a live one, a watch over the connection's limit, one word more than can wait, and the end that the standing says while the word that brought it is still at work. Then what the library hands on: a watch that the line did not open, the word of a refused opening, and the word of a `:bye`. Then what the command line decides on the word, its commands run inside the proof: a session that is not open, a sign-in that stands for nobody, and a credential that waits. | A cluster that is thrown away; a folder for the command line's files, under the JVM's temporary folder. |
| [attacks/](attacks/README.md) | Seven attacks on the spine, written to fail before their fixes. | A cluster that is thrown away. |

## What a pass shows

- **The pure proof:** the check of a token holds for the cases written, and the
  source holds what the trees' pages say under "Boundaries".
- **The proof on the in-process cluster:** each sentence of `checks.clj` holds
  across copies of the runtime that share nothing but Rama, in one JVM.
- **The cluster proof:** the same sentences hold across three processes; and
  the sentences of the kills hold for the one run that was made, on one
  machine, with one worker for each module and no second copy of its data.

## What no check reaches

Each is where a next check comes from.

- **Google itself.** Every sign-in ran on a stand-in's tokens. A real sign-in
  needs the client id, which Sid makes. No browser has sent Google's post.
- **A real browser.** The pages are asked for by an HTTP client that writes the
  `Origin` it is told to.
- **More than one machine, and a module with more than one copy of its data.**
  A killed worker here takes the module away until the supervisor has started
  it again; with copies on other machines Rama moves the work, and that was
  not run.
- **A kill at a chosen instant.** A process is killed while acts are on their
  way; which step each act had reached is not chosen, and a run does not
  repeat the instant of another.
- **Load:** many connections, many watches, a slow reader over the line. What
  waits for a slow reader is merged by place (the wire's pure proof); no check
  holds it through a socket.
- **A watch that ends when its permission ends.** The two-lines proof holds
  what the store's read path does: the watch is told anew that the lane is
  left out, and stays open. The runtime's page wrote "a watch closes when its
  permission ends"; which of the two is meant is open.
- **What a frame costs to read over the line.** The wire's pure proof times
  the reader alone.
- **A session that is moved on for longer than a few seconds,** and a secret
  that lasts a week: both ran with short numbers.
