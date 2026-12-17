# Store — the act, the two gates, the door and the read path

[Parent: namespace root](../README.md) · [Store source entry](../../README.md) ·
[The store as a model](../../MODEL.md).

The store keeps acts for good and gives back what they say, to whoever may see
it. This page says how its parts meet. What the store keeps and promises is in
[MODEL.md](../../MODEL.md). The rules it is built to are the laws,
[proofs/LAWS.md](../../../proofs/LAWS.md).

| Part | What it does | State |
|---|---|---|
| [act.clj](act.clj) | The one form of an act, declared as data, and its check | None |
| [door.clj](door.clj), [door/](door/README.md) | Takes a maker's act into a depot and reads its answer back | None between two calls |
| [module.clj](module.clj), [module/](module/README.md) | What runs in Rama: two depots, two gates, the door's reads, the readers' question | The depots and the tables, durable in the cluster |
| [gate/](gate/README.md) | How an act is judged, and what a reader may see | None. Pure code |
| [record/](record/README.md) | What the gates keep: the tables, their keys, the rows | None of its own |
| [read_path.clj](read_path.clj), [read_path/](read_path/README.md) | Gives facts to a reader, once or kept live | Which reads and pushes are open, in one process's memory |
| [intents.clj](intents.clj) | What an outbox comes to when the gate makes no calls out (law 15) | None. Nothing calls it yet |

`door.clj`, `read_path.clj`, `module.clj`, `module/` and `record/tables.clj`
require Rama. Everything else loads with Clojure alone, which the alias `:store`
proves.

## From a maker to a reader

```text
maker ──▶ door ──▶ depot of the lane ──▶ gate, on the lane's task ──▶ tables
            ▲                                                      │     │
            └── her answer, by act id ─────────────────────────────┘     │
reader ◀── read path ◀── one question to the lane's task ◀───────────────┤
                     ◀── pushes of the rows and of the rights ◀──────────┘
```

1. **The door** makes the act's id from her, the lane and the value she picked. It
   stamps five things beside the act: the id, the time, the rules edition, the
   base point and how she signed in. It does not judge.
2. **The depot** keeps the thing for good, judged or not. A lane is one partition
   of one depot, so its acts have one order. The base has the microbatch depot;
   every other lane the streaming one.
3. **The gate** judges each act once, in that order, in one event on the lane's
   task, and writes all its rows or none. A lanes' gate reads the base's policy
   from the copy on its own task, at the act's base point.
4. **The tables** hold the line of the lane, what stands in it, and the index.
5. **The read path** asks the lane's task whether she may see a part and takes the
   rows in the same turn. A live read is then fed by Rama's push, behind a fence.

How a failure changes any of this is in [module/README.md](module/README.md), and
how the fence works is in [read_path/README.md](read_path/README.md).

## Why one code judges a write and a read

Whether a permission stands is decided in one place,
[gate/stands.clj](gate/stands.clj). The gate asks it for an act, and
[gate/sight.clj](gate/sight.clj) asks it for a reader. So a reader is never shown
what the gate would say she may not see.

The two sides differ in the rules edition. An act is judged by the edition of its
stamp. A read is no act and has no stamp, so the newest edition answers it.

## What the store does not check

- **Who a person is.** Her sign-in is checked before the door, and the door stamps
  its outcome as its caller gives it. The gate holds that the outcome names the
  sender and a sign-in way that is live in the base. It checks a signature on the
  fixed path of the base, on that of a lane that has switched signatures on, and
  on a person's keys (law 32). On any other act it does not look at one.
- **Who asks to read.** `:asker` is what the caller says.
- **Who else can reach Rama.** Whoever can open Rama's ports can read every table
  and append to both depots. Only the network keeps them out (law 58 assumes that
  only a door appends). A gate holds a thing that no door made to the same form
  and the same ceilings.
- **What a tool's values mean.** A value is kept as its text. No stored rule looks
  at it yet.
- **`:based-on`.** Its form is checked, and nothing is held against it (law 39).

## What an edition of this code cannot do yet

These are in the laws and not in the code: rules that are stored as data, the
index folds that tools write, stored reactions and their causes, releases, bytes
beside the line, the email vault, and the taking over of a draft lane. An act that
holds a rule, a release, a hold on bytes or a cause is refused
`:waits-for-a-later-edition`.
