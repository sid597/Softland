# Addition of 20:40 UTC: keep the night's acts as files

Sid decided on 2 December that an experiment's log is kept for good: "the
whole value of experiments is the log of experiments so it can be
evaluated in future as well its a study in of itself"
(`src-store/README.md`, decisions of 2 December, entry 1). Tonight's store
ends with this container, by his yes of tonight. So what can be kept of
the log is kept as files, before any runtime is stopped.

**For each lane that your runs made or wrote in,** read the lane's acts as
the store holds them (the read of a lane's acts, in pages, in the order of
the stamps, refusals among them) and write them under
`runs/log/<your builder number>/`:

- **A lane that holds a bulk import** (a scope of the repository brought in
  from git, or the uses): one line for each act, not the facts: the stamp,
  the act-id, the answer whole (accepted or refused, with the reason
  word), the count of its facts, and the SHA-256 of the facts' one text if
  your program has it. File: `<lane's name>.acts-index.edn.gz`. These
  facts can be made again from the commit; their order and answers cannot.
- **Every other lane** (a lane that a run changed code in, a lane of a
  case, a model lane, a writer's lane, a task's lane of the trial): the
  acts whole, as the read gives them, one EDN map a line. File:
  `<lane's name>.acts.edn.gz`.

And one small file, `runs/log/<your builder number>/LANES.md`: for each
lane its name in your runs, its id, the port of its runtime, what it builds
on, what it marks, who wrote in it (which sign-in, which runs), how many
acts and how many of them refused, and which file holds it. Say which
lanes could not be read back and the word that the read gave.

Rules:

- No file over 2 MB; cut a larger one into numbered files.
- A stand-in's name (`first@example.com`) may stand; write no real
  person's name or address, and no credential or token: look before you
  write, and leave out any part of an act's envelope that holds a secret,
  saying that you did.
- Do this after your other work and before you stop a runtime. Do not
  stop a runtime that another builder uses (port 8900 is shared).
- If the read of a lane's acts gives a word in place of acts, write the
  word down and go on; a lane that cannot be read back is a finding.
