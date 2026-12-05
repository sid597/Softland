# The session's working notes for the report

Written from 20:03 UTC on 5 December, while the builders ran. These are
views and their grounds, kept so that the report can show how each question
was thought through. A view here is a judgment until a run is named beside
it.

## A frame in Sid's own words (vision log, June)

"we can play around with the idea of situating and grouping functions in
different ways and preserving their edit, semantic, relational and ofcourse
buildable as a cog in wheel property as well." Four properties, and what
tonight holds each against:

- **edit:** pass D's three changes; the trial (an agent that changes code
  through the store); two writers.
- **semantic:** the cutter's kinds and names; the sort.
- **relational:** cut C.
- **buildable:** the tree out of the store with git's ids; the proofs run
  in it; the second turn.

His other lines that the runs meet: "the last commit is its base layer
whatever i build on top is in the active layer" (here: what lane `base`
holds, and what lane `work` holds over it; "layer" is his word, and the
store's unit is a lane); "it does come out with 3 identies .... what is the
native one and what is derived" (the three arms); "the path is actually in
itself context of where the function is" (a path is a fact on a file's
thing, and a part points at its file); "in code we can say that the atomic
unit is the function right???" (cut B, and where it is not right: below).

## 1. Three things hide under "Softland code in Softland"

1. The code is **stored** in Softland: the store holds the text, and files
   are made from it. Tonight does this.
2. The code is **understood** by Softland: one can ask it who uses a
   thing, what changed, who wrote it and on what grounds. Tonight does this
   only as far as two outside tools understand Clojure (a parser's cut,
   clj-kondo's uses), with their answers written into the store as facts.
3. Softland is **built from** inside Softland: a change in the medium
   becomes a change in the running system. Tonight closes this loop from
   outside: a program brings the tree out, and the usual tools build it.

How much the medium knows is a scale, and each step up needs something that
knows the language: bytes, text, named parts, relations, a declared model
with code made from it, code that the medium itself can run.

## 2. What a file does, taken apart

A file does seven jobs at once: it is a name (the path), an order (forms in
sequence; in Clojure the order has meaning, a use must come after its def or
a declare), a unit of loading (a namespace), a unit of saving and of
conflict (git merges by lines within a file), a unit of permission, a unit
of reading (what one opens), and a unit of history. In the store they come
apart: an id, a name fact, an order fact, a points-at-its-file fact, a place
as the unit of conflict, a lane as the unit of permission, acts as history,
a query as the unit of reading. Which jobs must stay together is the
language's to say: in Clojure the namespace stays a real thing.

## 3. Identity: which is native depends on where the truth lives

- **N, the id is made from the name.** Any two imports of one tree make the
  same ids, on any machine, with no memory. A rename is a death and a
  birth. This is the only rule that survives a trip through files with
  nothing kept on the side.
- **K, an id of its own.** A rename is one fact. But while files are the
  truth, something has to judge that the new `foo2` is the old `foo`: a
  matcher, and a matcher guesses. Once the writers write in the store, no
  matcher is needed: the writer says which thing it writes to. So K's cost
  comes from files being the truth, and it goes away when they are not.
- **H, the id is the content.** Nothing ever changes; "the same function
  over time" is not a notion. What lasts is a name that points at one text
  after another. Any past tree can be read; equal texts are one thing; a
  move costs nothing. But the store's means work on places, and under H the
  only place is the head. Every writer meets every other writer there, as
  on a git branch. A mix is possible: slots with ids of their own (K) that
  hold content ids (H).
- The one thing that only H gives, a past tree by reads alone, would be
  given to K by **a read as of a stamp**. The store's log has the stamps.

So Sid's question "what is the native one and what is derived" has no one
answer for all time. While git is the truth: the name is native. When the
store is the truth: the thing's own id is native, and name and content are
facts on it.

## 4. Conflict: what "no merge deadlock" asks of the store

Git stops two writers when their lines overlap, at the time of the merge,
and nothing goes on until someone resolves it. The store never stops
anyone. Whether that is better depends on whether the conflict is **seen**.
Today: within one lane, a writer who names what it replaces is refused when
the place moved on (and a writer who names nothing is not). Across lanes
there is no conflict: the nearer lane wins a read. The log keeps both
texts, so nothing is destroyed; what is lost is the knowledge that two
writers disagreed. The read that would keep it: "the places that two lanes
both hold", or "this place holds a fact whose writer had not seen the fact
before it". The store's own page calls conflict at read not built.

A rename against a new call is beyond any store of text: the caller holds
the old name as text. It can only be seen by building, or by relations that
are made again at each write.

## 5. CRUD against code as text

Two ways for a fact to take effect, and they are different products:

- **at build:** a maker writes code text from facts; the tree is brought
  out and built. The fact changes the next version.
- **at run:** the running system reads the fact. Nothing is built.

And three zones in Softland's own code, by who may change a thing and when
it takes effect:

1. **What the floor declares:** the act's shape, the rules, the limits, the
   words. Already written as data in the code (`act/shapes` says of itself
   "Plain data", and a generic `conform` reads it; `reasons` and
   `act-parts` are derived from it by code). It cannot be read from the
   store at run: the store must know what a fact is before it reads one. So
   it can be CRUD only at build. A change here is a decision of weight.
2. **Defaults:** numbers that those who use Softland may want different.
   The root page says they belong in the store as data. CRUD at run.
3. **Computation:** not CRUD. It is text in the store.

Builder 4's result puts numbers on the zones: the declared tables are a
hundredth of the definitions and the most-changed code (three to five times
the rate of computation, and 75 to 89% of their changes are code); the plain
numbers changed once, in their docstrings.

The known way this goes wrong: the more is moved into data, the more the
data needs conditions and references to functions, until it is a second
programming language, worse than the first (the inner-platform effect). A
table row that keeps Clojure text in a fact is code as text again, at a
smaller grain. To make such a row plain data is to design a vocabulary for
it. That is design work for each table, not extraction.

## 6. A third of the code is explanation

Docstrings are 35% of the bytes of kept source (two tools agree), and more
than half of all changes to parts were changes of prose alone. The
namespace docstrings are the most-changed parts of all. Under cut B a
docstring is inside the function's one text: a change of a sentence writes
the whole function again, and cannot be told from a change of code. The
explanation and the mechanism have different writers and different rhythms.
But the explanation depends on the mechanism: to store them apart does not
take that away, it makes it a relation that could be seen (this prose was
written against that code, and the code has changed since).

## 7. Things that are derived, and the stop on caching

Three times tonight a derived thing is written into the store by a client:
the relations (clj-kondo's edges), code made from model facts, and (if one
wrote it) a proof's result for a tree. Each is true of what it was derived
from at one moment, and goes stale at the next write. A fact written by a
client that copies what could be computed is a cache. The root page says to
stop there and ask whether the design should change. The stack's own answer
to derived state is a topology that makes it from the log (a PState), which
is never stale against its stamp. Model-driven work reached the same rule
from the other side: made code that people also edit by hand drifts, and
the practice that lasts is made code that nobody edits. So the session's
position, for Sid to turn: relations and made code belong on the derived
side (made by a topology, or made at read), and the store's facts are what
was said. Tonight's cut C and makers are client-side copies, and the runs
should show where they go stale.

## 8. A change is bigger than an act

An act holds at most 256 facts and is the unit that is taken whole. A
rename through the tree, or a median commit of this history (99 KB of files
touched), is more. So a change of code is not atomic in one lane. The
store's answer is already there in another form: write in a lane of one's
own, and let "released" be which lanes a reader reads through. Then the
unit of release is the list of lanes, not the act. What that asks of the
store over years: a way to fold a lane into its base, and more than 64
lanes in a list or a rule for when to fold.

## 9. What carries over to things that are not code

Any import answers six questions: the cut, identity over time, order,
references, the way back out, and where the truth lives. Code is the easy
subject for two of them (a parser gives an exact cut; the way back can be
checked by building) and the hard one for another (its tools demand files,
so the way back is not optional).

## 10. What tonight cannot show

Whether working this way is better for Sid or for agents (one repository,
no one working in it for weeks). Anything about speed on a real cluster.
Whether the key names are right. How often each two-writer case happens in
real work. Whether an agent trained on files does well in a store with
tools made over years instead of in an hour.
