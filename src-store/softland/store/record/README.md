# Record — what the gates keep

[Parent: store](../README.md) · [Store source entry](../../../README.md).

| File | What it holds |
|---|---|
| [tables.clj](tables.clj) | The tables as Rama declares them, each with what it is for. The one file here that requires Rama. It declares nothing itself: each gate declares its own six, since in Rama only the topology that owns a table can write it |
| [keys.clj](keys.clj) | Where each read and write lands. The one place that knows both the seam's forms and the tables' keys |
| [rows.clj](rows.clj) | A row of a part as the index holds it, the keys it stands under, and the ends of what a read takes |
| [in_memory.clj](in_memory.clj) | The same tables as maps in one process. The proofs judge and read against it with no cluster |
| [judged.clj](judged.clj) | Build D's record of a line in memory, used by its frame |

Two parts of the record are read by two different sides:

- **The gates** read `ids`, `line`, `entries`, `runs` and the copy of the base.
- **Readers** read `index`, and what it points to. No gate reads the index, so
  one that is wrong or late can change no verdict (law 14).

A fact sits in the index under its lane, its part, its entity and its key
(law 34). Each part has two runs there: the rows that live, with their values,
and every row it ever had, without.
