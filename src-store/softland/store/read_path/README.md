# Read path — how a fact comes back out

[Parent: store](../README.md) · [Store source entry](../../../README.md).

[read_path.clj](../read_path.clj), one folder up, holds the calls; it requires
Rama's client. Everything here is pure code and loads with Clojure alone. The
module's part, one query on a lane's task, is
[module/lane_reads.clj](../module/lane_reads.clj).

| File | What it holds |
|---|---|
| [query.clj](query.clj) | A query as data, its check, and the read path's numbers |
| [lanes.clj](lanes.clj) | What a lane's task answers: who may see, and the rows. The same code runs on the task and against the record in memory |
| [answer.clj](answer.clj) | The layers put together, in the words a caller reads |
| [live.clj](live.clj) | A live read as a value: its fence, and what each step tells her |
| [words.clj](words.clj) | What the read path says when it could not answer |
| [cover.clj](cover.clj) | Reads through layers as algebra (laws 35 to 40), used by `answer`, `lanes` and `live` |
| [fence.clj](fence.clj) | The fence as algebra. No code calls it; the pure proof of the read path holds `live.clj` to the same outcome |

## The calls

```clojure
(def rp (read-path/open cluster module-name))      ; or a word under :could-not

(read-path/read-once rp {:asks [:entity chair-7] :asker :person.7
                         :through [[her-lane her-part] [base base-part]]})

(read-path/read-live rp query f)                   ; {:now answer :leave-with handle}
(read-path/leave rp handle)                        ; :left, or :not-open
```

| `:asks` | Asked of | Gives |
|---|---|---|
| `[:place e k]`, `[:entity e]`, `[:range from to]` | `:through`, layers `[lane part]` or `[lane part at]`, the topmost first | the facts shown there, with where each came from |
| `[:said part]` | `:lane` | every row the part ever had, replaced ones too |
| `[:held holder]` | `:lane` | what a party holds there, as far as the asker may see it |
| `[:act id]` | `:lane` | what came of an act |
| `[:refused]`, `[:refused party]` | `:lane` | the refused acts that the asker may read |
| `[:lane]` | `:lane` | whether it is made and closed, and its owners |

Only the first row can be kept live. An answer that is not all has `:next`: the
same query with `:asks` set to it goes on from there.

## What a reader is told, and what not

- A part that she may not see gives no row, no number and no sign of whether it
  is there: `:not-shown` is the word for both.
- A read through layers **stops** at a layer she may not see, and says where. The
  layers beneath it are named `:beneath-one-not-shown`. With
  `:past-what-is-not-shown true` it goes past.
- Where two rows of one place live side by side the newest is shown, and the
  others stand under `:conflict`.
- A position in the lane's line, a lane-wide count and a rights point are in no
  answer. `:at` is the part's own number: how many acts with rows it had taken.
- `:not-whole` names a part whose index misses rows, because the fold that writes
  the index threw on an act (law 14). The acts are in the lane's line all the same.

## The fence of a live read

Rama gives no order between two pushes. So a row that was written after her
right ended can arrive before the news that it ended. What holds it back:

1. Each part keeps its **rights point**: the position of the last act that
   changed who may see it. Every row carries the rights point it was written
   under.
2. A check asks the lane's task, in one turn, whether she may see now and at
   which rights point that is true.
3. A pushed row is given only if she may see and the row's rights point is not
   later than the one of her last check. Else it waits for a new check.
4. When a push says that the rights moved, she is checked again. If she may not
   see any more, all that she had of the part is taken back.

A check that fails or comes late ends the read with a word: a read that cannot
be told of the end of her right does not stay open.

Two pushes tell when rights moved, one for the part and one for the lane's
owners, since an owner sees every part. All who look at one part share them.

## Limits

The numbers stand in `default-numbers` of [query.clj](query.clj); an opener can
give others.

- A layer with more than 4,096 live rows, or 16 million characters, is not kept
  live. It is read by pages, or in smaller ranges.
- A value of more than 65,536 characters never travels in a push, and in a page
  only while the answer has room for it. Else the place-answer says `:apart` and
  its length, and a read of its place alone gives it.
- One cell keeps the 16 newest of the rows that live side by side.
  `:live-rows` says how many there are; `[:said part]` gives them all.
- A reader who holds more than 256 permissions on one part, none of them good,
  gets `:too-many-permissions`, and not a false "no".
- All parts of the base are read on one task, the base's. Copies of its rows on
  every task are not built.

## Not here

Nothing follows a lane's `:builds-on`: a query names its layers. No fact is found
by its value. The act as it was sent, its `:based-on` with it, is kept and no
question gives it. No question lists all who may see a part.

## Words that a session made, Sid's to change

`:through`, `:said`, `:held`, `:past-what-is-not-shown`, `:not-shown`,
`:beneath-one-not-shown`, `:not-whole`, `:apart`, `:live-rows`, `:most`,
`:next`; and every word in [words.clj](words.clj). "Layer" is Sid's word for a
group of acts at any size. These files use it for one part of one lane as a read
meets it, which is narrower.
