# Command — the library and the program

[Parent: softland](../README.md) · [Command line source entry](../../README.md).

| File | Responsibility | State and lifetime |
|---|---|---|
| [client.clj](client.clj) | The library: a program's sign-in, the line, a word and its result, a watch. It requires the JDK's HTTP client and the wire's forms. | A connection, in the memory of the process: the socket, the results that are waited for, the watches. |
| [main.clj](main.clj) | The program: the commands, the one file that it keeps, and its exit status. | The file `sign-in.edn`; for `send`, a file of the acts that were sent and their picks, beside the file that is sent. |

`main.clj` requires `client.clj`. Neither requires Rama, the runtime or Auth.

## Engineering choices

Each is a session's, kept and not decided.

- **One sitting is one session.** The commands of one sign-in share a session
  until `new-session`. **A run is a session beside it,** which `run new` opens
  and `run end` closes, and which writes nothing into `sign-in.edn` but what
  this program lent to it (`:lent-to-runs`), which `run end` ends in the
  store before it closes the session (B8); with
  `--run id` a command connects in the run's session and acts and asks as the
  run, `:run.<id>`, under what was given to the run.
- **It keeps the credential and the session's id, and nothing else.** Who it is
  and where the person's own lane is come from the runtime's hello each time.
  Beside the file it keeps an empty `sign-in.edn.lock`, which a command holds
  while it changes the file, so that two commands at once change it one after
  the other.
- **A refusal ends with status 3,** a gate's of an act or her no to a
  sign-in, so that a script can tell it from a command that could not be
  done, which ends with 1.
- **Every act is built by the wire's `acts.clj`, in the store's list of
  fields, with a pick and no act id:** the door makes the act's id from
  who, lane and pick. A command makes a new pick each time it is run.
- **With no `--stands-on`, `write` and `give` ask what this program holds,**
  the store's read of `:held` in the act's lane, asked as itself (as its
  run, with `--run`), and the act stands on the first entry of it, in the
  store's order (her ownerships, then her permissions that stand, the
  latest first), that backs it on its part: an ownership, or a permission
  on that part whose every right it needs is true and that covers no one
  exact act. Rows go into the tools' default part, the one whose id is the
  lane's, unless `--part` names another; reads name their part the same
  way (law 34).
  When none does, nothing is sent: the command ends with 1 and the command
  line's own word, `:find-a-permission`. The program makes no permission's
  id, so an agent of hers signed in again from a new file finds the
  permission of its first yes, and one that `agent new` made finds what was
  given it. `held` prints that read. `send` asks nothing: an act in a file
  names what it stands on.
- **`give` lends when the giver or the holder is an agent or a run,** so
  that the right falls with what it was lent from (law 26); to a person it
  gives. What it stands on must hold `:give` too unless the holder is this
  program or its own run (laws 24, 60): whose agent another agent is, is
  not read, so an agent of hers is held to need it too. It prints the
  permission's id, the item at index 0 of its act. A lend to a run is kept
  in `sign-in.edn` before it is sent, so that `run end` ends it.
- **`run end` ends in the store what this program lent to the run,** each
  by an act of the lender's that stands on what it was lent from (law 59)
  and ends that one permission, under a pick made from its id, so a run end
  said again sends the same acts; then it closes the session. A lend that a
  run made to another run is ended only if its lender is this program or
  the run being ended: the session that `run end` connects in acts as no
  one else. A lend made outside this program is not tracked.
- **`lane new` sends the lane's making act itself,** as this program or
  its run, with her as the lane's one owner (law 55); it stands on what
  `--stands-on` names, a lend of a right to make lanes, which the gate
  judges. No flow writes such a lend yet (`run-5/callers-report.md`).
- **`send` keeps the picks of a file's acts before it sends any,** so that
  a run that was cut off, by a crash of the command line too, is sent again
  as the same acts and gets their first answers. The journal is on the disk
  before the first act goes. A file that is no list of acts (one that no
  frame could carry, an empty one, a thing in it that is no map, a `:pick`
  that is no UUID) is not sent and leaves the journal as it was; a journal
  that does not read as one, whole, is not written over, and the command
  ends with 1.
- **`write e k nil` is a retract:** the row says `:is :hide` and holds no
  value (law 38). `:is :inherit` is said by an act in a file that `send`
  takes.
- **An act that the store answers `:not-mine` ends the command with 1,**
  one of `send` too: the store took it from no sending of this one. A file
  sent again after `new-session` gets its first answers, since an act names
  no session.
- **`raised` is not built:** reading an act back comes after act 1
  (`run-5/ACT-1-CUT.md`), so it says so, asks nothing and ends with 1.
  `points-at` and `acts` are gone: the read path of act 1 answers
  neither.
- **The JVM stops at its first compiler** (`-XX:TieredStopAtLevel=1`, on the
  alias): a command is a short run.
