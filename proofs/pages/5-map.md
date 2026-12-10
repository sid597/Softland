# 5 Map — the forms, and the mathematics that exists for them

Provisional, RUN 1, 10 December 2026. A session's reading; nothing here is
agreed. It rests on [4-forms.md](4-forms.md), and it takes the first map
([seeds](seeds-2026-12-10.md), section 9) as done work: what stands there is
not written again.

After each result, how firm its statement is. **Checked**: looked up today on
the web, in the paper's abstract or a source that quotes it. **Memory**: not
looked up today. **Seeds**: looked up that day by the earlier session.
**Lean**: a theorem in `proofs/Softland/`, by name.

## His question, answered straight

He asked what mathematical object he is describing, whether it is one, and
whether it is "a directed graph, reactive, functional programming kind of
problem", perhaps one object of category theory.

**It is one kind of object, and the kind has a name.** The machinery is a
machine with many senders and many lookers: states, acts, one step from a
state and an act to a state; each act has a sender; each party has what it is
shown. The literature calls the bare machine a labelled transition system,
and with senders and lookers a concurrent game structure or an interpreted
system. `Machine.lean` with `Theory.Design` is that object, and every
statement that has a form is a sentence about it, of one of five kinds. A
logic that has the kinds together exists too: alternating-time temporal logic
(ATL), and with knowledge added, ATEL (memory).

**It is one object of category theory only in a thin sense.** A machine is a
coalgebra (a state, and where each act leads), and "these parties can" is one
of the standard logics of coalgebras (memory). That is true and it buys one
thing, the right meaning of "looks the same to her". No answer to a question
of his follows from it.

**Where category theory is the right language.** It names the skeleton
exactly. The record is the free thing on acts (a free monoid; with no order
between layers, a trace), and a state, a table or a read is the one fold out
of it. "Looks the same" is bisimulation, and a deploy that keeps old answers
is a map of machines. A read through a stack, "built from" and "from inside"
are a monoid in which a repeat does nothing, and closures. Names that say
nothing are sets with renaming. The road, asks down and replies up along
resting-on, is what it calls a lens: apt, and no theorem here leans on it.

**Where another field holds the result.** He asked for the loops and the edge
cases: whether a sentence can hold, can be checked, or pulls against another.
Those are theorems of six other fields.

| The question | The field that answers it |
|---|---|
| What a check on each act can hold | temporal logic of programs |
| "Can always", and by whom | branching-time logic, games, control theory |
| Who can come to hold what | access-control theory |
| Who can tell what | information-flow security |
| No order between layers | concurrency, distributed databases |
| What no check can decide | computability |

**His three words.** *Directed graph*: resting-on, and who lent to whom, are
directed graphs, and the sentences about them are fixed points. *Reactive*: a
read is a function of the record, kept up to date, and the step is the
simplest reactive program. *Functional programming*: the step is a pure
function and the state is a fold. All three are right, and they are the half
that needs no new thought. What they do not hold is the *who* (senders and
"may"s) and the two words "can always" and "cannot tell". Those make it a
game and a security problem, and that is where the edge cases are.

## The first map: what stands, and what the statements change

Stands as written: the record as a fold; "never" and "can always" as "not"
and "not not"; the wall as the edge of a closure; a rule that governs its own
change; least fixed points; CALM; renaming; the stack; the live read;
adoption. The statements change these:

- **"Can always" needs its parties.** The statements say who (S3, S44, S50,
  S52). So it is a sentence of the ATL kind, not only of the order of states,
  and `Machine.Can` gives way to `Theory.CanAlone`.
- **Undo.** With F1 no state is reached twice, so `Machine.Undoable` never
  holds of the record, only of what layers say. S47 is an example.
- **An ask as "the weakest thing below that would do".** No statement uses
  it: an ask is a message with three kinds of reply. Parked.
- **Asks as typed protocols.** Stands for one ask and its replies. "Nothing
  is stuck on a tree" is lost, because S36 allows circles of resting-on (X68).
- **Merging; Softland made from Softland.** S41 and S42 are outside this
  machinery. Parked.
- **New rows** that the statements need: what a check can hold; who can come
  to hold what; "cannot tell" when "may"s change; checks that each see one
  line; the most permissive rules; the tight wall. They are in the groups.

## By group of forms

### A. Never, each act

`OnlyWithStanding`, `GivenByAHolder`, `RecordGrows`, `SomeoneInsideMay`.
Field: temporal logic of programs. A "never" is a *safety* property: one that
a finite history breaks.

- Every property of histories is a safety part together with a part that no
  finite history breaks. Alpern and Schneider, 1985. Memory.
- A "never" is broken by one finite history, and proved by an invariant: a
  set of states that every act keeps. Lean: `Machine.never_iff_invariant`.
- A mechanism that watches acts and refuses can hold only safety properties.
  Schneider, "Enforceable security policies", 2000. Checked. And only against
  acts it is able to refuse. Basin and others, 2012. Checked. So a check that
  judges each act by the state before it (F2) can hold the forms of this
  group, by itself none of groups B, D or E, and nothing against a deploy.

### B. Can alone, can always alone

`ThoseWhoMayCan`, `InsideCanAlways`, `NoWallAround`, `CanAlwaysReply`,
`OthersCanEnd`. Field: branching-time logic, games, control theory. Object:
the tree of all histories, and sets of parties.

- "From wherever it has led, it can still be reached" is not a property of
  single histories: watching runs neither shows it nor breaks it. Lamport,
  1980; Emerson and Halpern, 1986. Memory. It is "never never" (Lean:
  `Machine.canAlways_iff_never_never`).
- ATL has sentences of the kind "these parties have a way to reach it
  whatever the others do", checked in polynomial time in a finite world.
  Alur, Henzinger and Kupferman, 2002. Memory. Our "can alone" is weaker: the
  others are still. The gap between the two is a race (X64).
- More acts from inside keep every "can", can only break a "never", and can
  break or make a "can always". Lean: `Machine.can_widen`,
  `never_of_never_widen`, `canAlways_can_break`, `canAlways_can_be_made`.
- Given every act that could happen, what must never be, and the goals that
  must stay reachable: the largest set of acts that may be allowed exists and
  is unique, though it may allow nothing (the "supremal controllable
  sublanguage"). Ramadge and Wonham, 1987. Checked. That it is computed for a
  finite world: memory. This answers the seeds' fourth question: there is a
  largest such set of acts, not a least.

### C. Who may, and where a "may" comes from

`GivenByAHolder`, `TiesBackToAPerson`, `LentIsCapped`, `CanGive`,
`NothingByName`. Field: access-control theory, order theory. Object: a graph
of who gave what to whom; least fixed points.

- "Can this party ever come to hold this right" has no algorithm for rules
  written freely, and has one for rules of one operation each. Harrison,
  Ruzzo and Ullman, 1976. Checked, through sources that quote it. For "take"
  and "grant" rules it is decided in linear time, at the price that giving
  cannot be restricted. Lipton and Snyder, 1977. Checked.
- For rules of delegation in which some parties are held to their rules and
  the rest may do anything: "can she ever", "does she always", "is someone
  always left" are decided, most in polynomial time; "does every holder of
  this also hold that" is the hard one. Li, Mitchell and Winsborough, "Beyond
  proof-of-compliance", 2003 and 2005. Checked: decidable, most polynomial,
  containment hardest. The list of questions and the years: memory. It is the
  nearest existing theory to S24, S28, S44 and S50.
- "Only one who holds it can give it" is the rule of capability systems.
  Dennis and Van Horn, 1966; Miller, 2006. Memory. With "changed only by one
  who may" it keeps the others out. Lean: `Theory.outsiders_alone_never`.
- A set defined through itself by rules that only add has a least such set,
  and a circle gives nothing. Knaster and Tarski. Memory. Lean:
  `Standing.circle_stands_nowhere`, `Theory.TiesTo`.
- A program that uses its own "may" on another's request is the "confused
  deputy". Hardy, 1988. Memory. It is what S48 and S55 forbid.
- A function that comes out the same under renaming depends on finitely many
  names, and they can be listed. Gabbay and Pitts, 2002. Memory. Not in Lean.

### D. Cannot tell

`CannotTell`, `ShownOnlyIfHers`. Field: information-flow security. Object:
pairs of histories, and for each party, which states look alike.

- "Noninterference": what one group does makes no difference to what another
  sees. Goguen and Meseguer, 1982. It is proved one act at a time by three
  local checks ("unwinding"). Rushby, 1992, has the proof checked by machine,
  and shows that a check of "may see" and "may change" on every act gives it,
  under named assumptions. Checked: the report, the theorem, the assumptions.
  The wording of the three checks: memory.
- It is not a property of single histories. Where the step is a function, it
  is broken by two finite histories. Clarkson and Schneider,
  "Hyperproperties", 2010. Checked.
- When "may"s change over time there are at least two meanings, and an open
  point besides: what a party may know of the "may"s themselves. Eggert and
  van der Meyden, 2017, who also carry Rushby's result over to a capability
  system. Checked. So "then or now" (X73) is a choice that the literature
  does not make for us.

### E. The same in any order

`SameInAnyOrder`, `ActsChangeOnlyTheirLayer`, `NamesOnlyEarlier`. Field:
concurrency, distributed databases. Object: a history up to swapping acts
that do not depend on each other (a *trace*; Mazurkiewicz, 1977; memory).

- Acts of two layers give the same state in either order when each check
  reads its own layer. Lean: `Lanes.lanes_commute`; the failing case is
  `Lanes.reading_another_lane_breaks_order`.
- A question is answered the same without agreeing on an order exactly when
  its answer only grows as more arrives (CALM). Ameloot, Neven and Van den
  Bussche, 2013. Seeds.
- Checks that each see only a part can always hold a "never" by refusing
  more than is needed. Whether they can hold it and still allow what must
  stay possible has no algorithm in general. Pnueli and Rosner, 1990.
  Checked: undecidable already for two that do not see each other. For checks
  of this kind: Tripakis, 2004. Memory.

### F. Reads, the road, a deploy, a choice

- A read through a stack: order matters, a repeat does not (a *left-regular
  band*). Lean: `Overlay.read_repeat`. The live read (DBSP): seeds.
- Asks and replies as typed protocols: on a tree of who asks whom nothing is
  ever stuck, and on a circle it can be. Caires and Pfenning, 2010; Wadler,
  2012. Memory.
- Whether a program has a given property of what it does has no algorithm.
  Rice, 1953. Memory. So "can this need be met from inside" has no general
  test once tools are programs (X72).
- One machine doing what another did is a *refinement*, shown by a map
  between their states. Abadi and Lamport, 1991. Memory. Lean:
  `Theory.old_record_runs_the_same`.
- A rule that governs its own change is no paradox here: the act is judged
  by the state before it, so the step is an ordinary function (seeds). A
  choice: "if these, then that" sentences have one smallest default, and a
  real "or" has none and marks a choice (seeds; `TheirsToSet`).

## The edge cases that mathematics already knows

| A statement or a finding | What is known |
|---|---|
| S44, S50, X7, X64: ending one another | a race; a guard only with k of n |
| S25, S49, S59, X5, X66: one moment across layers | without an order, only what never changes can be read |
| S34 across time, X73 | more than one meaning once "may"s change, and no agreed one |
| S16, S18, S52, X72: sorting an ask | no general test; a reply is a claim |
| S50 after S11 | more acts from inside can break a "can always" |
| S53, X68: passing down | nothing stuck on a tree; on a circle it can be |
| a "never" that speaks of two layers | checks that each see one line hold it only by refusing more; no algorithm says whether they can and still allow what must stay possible |
| "can she ever hold this" (seeds, section 11) | no algorithm for free rules; polynomial for rules of delegation |
| "a set of acts that has both, and a least one" (seeds, section 11) | a largest exists; no least |
| "it can be proved" (S31, S34) | a "never" by an invariant; "cannot tell" by three local checks; "can always" by a way and an invariant |

## What is ours

Not in the literature as such, as far as this session knows:

1. **The tight wall** (S35's form): each act kept outside is tied to the
   "never" that needs it there. Nearest: least privilege; group B's largest.
2. **The three places a value goes** (what a party is shown, what a run
   sends, a verdict), set against the five kinds of party. Nearest: secrecy,
   integrity and rules that change themselves, each studied apart.
3. **The road joined to the "may"s**: replies that name and do not carry,
   sorting in three, asking that gives nothing, a chain that never comes back.
4. **"Theirs to set"** as a sentence: a setting that the software decides by,
   with its range, its default, and the ones who set it.
5. **The whole as one theory with a model**: must-hold sentences of all five
   kinds, and one design that holds them at once.

## What the map says that bears on a design

Each with the theorem that holds it, or "not in Lean". "Seeds n" marks a
sentence of the first map that stands.

1. Goals that stay once reached combine; a lockout needs a step with no way
   back (seeds 1). `Machine.canAlways_and`, `Machine.lost_only_one_way`.
2. More acts from inside can only break a "never", and can break or make a
   "can always" (seeds 2). So a deploy that opens an act to the inside opens
   every "can always" again, S50 among them. `Machine.canAlways_can_break`.
3. A check on each act holds "never" and "each act" sentences, against acts
   it can refuse. "Can always" is proved of the rules. "Cannot tell" is held
   by a stricter "each act" rule on reads. Not in Lean.
4. A broken "never" or "each act" comes back as one history; "the same" and
   "cannot tell" as two; "can always" as a history and a "never" from its
   end. `Machine.canAlways_iff_never_never`.
5. "Changed only by one who may" does not keep the others out. With "given
   only by one who holds it", it does. `Theory.outsiders_alone_never`.
6. If the only party that may change a thing cannot send from inside, the
   thing never changes: the wall is one lemma for any design.
   `Theory.behind_the_wall`.
7. Keep the rules for giving, lending and ending within the decided kind:
   each grant by a holder, one condition for each rule. Not in Lean.
8. With no order between layers, a verdict reads from another layer only what
   never changes. A default that judges, the end of a lend, "does she still
   answer for it": each is named by its version, or is an act on the reader's
   own line (seeds 3, X66). `Lanes.reading_another_lane_breaks_order`.
9. Word each must-hold "never" so that it is said within one line: then that
   line's check holds it and refuses no more than is needed. Not in Lean.
10. For a finite world there is a most permissive set of rules that holds
    every "never" and every "can always": "our code keeps the smallest
    default" has an exact meaning. Not in Lean.
11. Whether a need can be met from inside has no general test. A reply's kind
    is a claim with a reason, and "needs code" has an invariant as its reason
    (seeds 6). `Machine.never_iff_invariant`.
12. A circle of lends ties to nothing, and a circle of resting-on has one
    reading (seeds 4), but an ask can go round it (X68).
    `Standing.circle_stands_nowhere`, `Overlay.read_repeat`.
13. Adoption never widens what can be built (seeds 5). It changes who may
    change the thing, and which "may"s over it still tie back.
    `Building.adoption`.
14. With two parties that can each end the other, whoever acts first holds
    the layer alone. Not in Lean.
15. An old record runs the same after a deploy that leaves the step alone for
    old acts. `Theory.old_record_runs_the_same`.
16. The floor can be counted: it is the parties named in `NothingByName`
    (seeds 7). The smallest default is the least model of the "if these, then
    that" sentences, and a real "or" marks a choice (seeds 8). Not in Lean.
17. A design proves "cannot tell" one act at a time, by three local facts,
    not by a search over pairs of histories. Not in Lean.

## What was looked up today

Looked up on the web on 10 December 2026, each for its statement only, in an
abstract or a source that quotes the paper: Schneider 2000; Basin and others
2012; Clarkson and Schneider 2010; Ramadge and Wonham 1987; Harrison, Ruzzo
and Ullman 1976; Lipton and Snyder 1977; Li, Mitchell and Winsborough; Rushby
1992; Eggert and van der Meyden 2017; Pnueli and Rosner 1990. No paper was
read in full. What is marked "memory" was not looked up: a design or a proof
that comes to lean on one of those should look it up first.
