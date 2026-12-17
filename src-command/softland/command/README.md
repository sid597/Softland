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
  and `run end` closes, and which writes nothing into `sign-in.edn`; with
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
  run, with `--run`), and the act stands on the oldest permission there
  that allows it. Rows go into the tools' default part, the one whose id
  is the lane's, unless `--part` names another.
  When none does, nothing is sent: the command ends with 1 and the command
  line's own word, `:find-a-permission`. The program makes no permission's
  id, so an agent of hers signed in again from a new file finds the
  permission of its first yes, and one that `agent new` made finds what was
  given it. `held` prints that read. `send` asks nothing: an act in a file
  names what it stands on.
- **`give` lends when the giver or the holder is an agent or a run,** so
  that the right falls with what it was lent from (law 26); to a person it
  gives, which needs `:give`, and what her yes lends holds none.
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
- **`raised` reads each lane alone, one read after another on one line:**
  for n lanes, n reads of the place and at most n − 1 reads of one act. The
  first lane's own act is not read, since nothing is held against it. Its
  `:stale?` reads `:based-on`, a label that no gate checks, so an act whose
  maker wrote none reads as stale.
- **The JVM stops at its first compiler** (`-XX:TieredStopAtLevel=1`, on the
  alias): a command is a short run.
