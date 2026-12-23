# Lanes under lanes: the shapes

Status: a proposal for Sid to check, written 21 December 2026. It changes no
law, contract or code. It is the input of three briefs in
`target/scratch/lane-tree/` (A: the Lean theory, B: a skeleton on Rama, E: Auth).

## Decided, by date

- Lanes stand under lanes, and this is proved in Lean before it is deployed
  (20 and 21 Dec). The proof should hold for boundaries "however arbitrary set"
  (20 Dec, line 0701e858).
- A parent governs permissions and caps beneath it. What a lane builds on, for
  reads, is a separate fact (21 Dec).
- The parent is a fact on the lane and never part of its id. A person's lane
  has an id made from her person id alone (21 Dec).
- Agents are checked by hash, at any depth, with no record in the base (21 Dec).
- Each agent task gets a lane of its own. A draft is never taken over: work
  enters the main lane by an act there that refers to the draft's act (2 Dec).
- Two speeds, chosen per lane as data, default streaming, changeable after the
  lane is made (7 Oct, 28 Nov).
- Signing keys only for the base's owners (18 Nov, 13 Dec, 21 Dec).
- The store never erases; Auth can forget a person (11 Oct, 2 Dec, the spec).
- A read gets the lane's builds-on list when the view names none (10-12 Oct).
- No real act is kept under today's code (21 Dec).

## The shapes that are kept for good

**Ids.** The five formulas stay as they are (`src-store/softland/store/door/ids.clj:78`):
act, lane (maker, pick), agent (person, pick), run, item. One is added: a
person's lane, under its own word `person-lane`, made from the person alone.

**Facts on a lane's fixed path.**

| Fact | Shape | Rule |
|---|---|---|
| `:parents` | list of lane ids | Named in the making act. Later an owner act may remove one. None is added in edition 1. |
| `:level` | whole number | Written by the judge at making: 1 with no parents, else one more than the highest level among its parents. It never changes. |
| `:parents-epoch` | whole number | How many times `:parents` has changed. |
| `:made-on` | list of lane ids | The parents named in the making act. It never changes. |
| cap beneath | an item on the lane's fixed path | The cap it sets on each lane beneath it. |
| `:builds-on`, `:depot` | as today (`src-store/softland/store/act.clj:471`) | Both are now followed: by reads, and by the door. |
| right to make lanes | an item on the parent's fixed path | Today it sits at a person's place in the base. |
| dropped child | an item on the parent's fixed path naming one lane | The parent keeps no list of its children. |

A permission gets one new cover, `[:beneath]`: every part of every lane under
the lane it sits in.

**The door's stamps.** Four: `:act-id`, `:door-time`, `:rules-edition`,
`:signed-in`. The base point goes. `:signed-in` becomes
`{:who :verifier :person :pick}`: it adds the person, and the pick when the
sender is an agent or a run, and it drops `:at`.

**The lane-log record.** The act as sent, the four stamps, her signature where
one rides, and what stage 1 read:

```
:reading {:epoch     n                      ; the lane's parents-epoch when stage 1 began
          :policy    {:at n :values {...}}  ; the root policy, read on the lane's own task
          :ancestors [{:lane id :at n       ; the ancestor's position when it was read
                       :made? :closed? :dropped [id ...] ; the children it has dropped, among the lanes of this walk
                       :level n :parents [id ...]
                       :cap limit-or-nil
                       :items [...]}]}      ; the standing items that live there: those the act names, and those that what it names hangs on
```

It holds both the position and the values. The values let a lane be run again
from its own log; the position lets a second run check the values against the
ancestor's log.

**The policy copy.** The latest deployment policy and its version, on every task.

**One more table for each lane.** For each place, the policy reading it has
reached. It is made from the lane's own log.

## The rules, one line each

1. **Making.** A lane names its parents in its making act, and its maker holds
   a right to make lanes in each of them. It is one act; nothing is written in
   the parent.
2. **No loop.** Every parent has a lower level and levels never change, so no
   loop can form at any timing.
3. **Stage 1.** It visits each ancestor once, then reads the root policy on the
   lane's own task, and appends the record.
4. **The judge.** Pure. It reads the lane's own record and the reading. For the
   policy it judges at the later of the act's own reading and what the act's
   place has reached (law 7). When the lane's epoch has moved, the act is not
   judged and its id is not used, so the same act can be sent again.
5. **Limits and grants.** A limit from every ancestor applies: the lowest cap,
   and a closed ancestor refuses every act beneath but one that only takes away
   (laws 19, 20, 58). A grant from any one ancestor counts. Along
   any path rights only narrow.
6. **A cut.** It holds for every act whose reading of that parent was taken
   after the cut was kept there.
7. **Leaving.** The lane's owners remove a parent by an act on its own fixed
   path, judged without asking any parent. A parent drops a child by naming it.
8. **The maker's standing.** An agent's see and write in a lane it made come
   from the right it made the lane on, read on every act at a parent in
   `:made-on` that is still its parent. When none is left it has no such
   standing, and nothing of the root's stands in for it. This is the general
   case of today's draft standing
   (`src-store/softland/store/gate/join.clj:584`).
9. **Agents.** The sender is the hash of the stamp's person and pick. A lend
   between two agents of one person is not a passing on.
10. **Speeds.** `:depot` picks the door. One judge and one set of six tables.
    A record does not depend on the door it came by.

## Calls made on this page, for Sid to turn

- a. **Several parents.** The shape is a list, after the 20 Dec line. Day 1 uses one.
- b. **No parent is added to an existing lane in edition 1.** Two lanes that
  each take the other as parent at one moment would make a loop that neither
  check sees. A later edition can allow it when the new parent's level is lower.
- c. **The record holds the position and the values**, not one of the two.
- d. **A closed ancestor refuses every act beneath, but one that only takes
  away,** until the lane leaves it.
- e. **Leaving frees a lane from that parent's limits** as well as its grants.
  An agent cannot leave: a lane it made is owned by its person.
- f. **The stamp names the person behind an agent.** This turns F3 of
  `R4/shapes.md`, whose reason was not looked up.

## Rulings whose letter changes

1. The store takes the policy reading, not the door, and tables are made again
   from the lane log (13 Dec, option 1).
2. A third depot, the internal lane log (13 Oct: two).
3. Ancestors other than the root are read on each act, not copied (7 Oct).
4. Whose agent an agent is: set by her or by an agent under her, through Auth (law 60).
5. The right to make a lane is held in its parent (law 55).
6. One judge; the microbatch topology becomes the slow door's first stage
   (7 Oct, 13 Oct, 28 Nov: two gates).

## What the theory assumes of the machine

Brief B checks these on Rama. Brief A may add to the list.

- M1. A read at stage 1 sees only what was kept at that lane.
- M2. Every reading is taken after the act was appended at the door.
- M3. Every appended act lands in the lane log at least once, and an act id is answered once.
- M4. On the fast door the sender's ack returns after the judge has answered.
- M5. With no failure, one sender's acts in one lane land in the order sent.
- M6. The policy copy read on a task never goes backwards.
- M7. A kill between the stages loses no act and leaves no half record.
- M8. The lane log can be put back into a fresh module on another number of
  tasks and gives the same tables.
- M9. The policy copy at version n is the root's policy at n.

## Numbers, all provisional

Parents of one lane: at most 4. Level: at most 8. Ancestors of one lane: at
most 16. Each is data under a ceiling in the code; the ceilings are set after B
has measured.

## Amended after A1, for Sid to turn

Brief A1 found seven places where the page could not be stated as written
(`target/scratch/lane-tree/A-report.md` has the smallest case for each). The
text above now holds its fixes: the list of dropped children; the items that
what an act names hangs on; the policy reading each place has reached; an act that is
not judged when the epoch moved; acts that only take away through a closed
ancestor; `:made-on`; the cap beneath; and M9. One thing is still open: rule
9's lend between two agents of one person changes today's core, is not in the
model, and has no theorem yet.

## Not on this page

Auth's shapes (brief E brings a page), the number of tasks (Sid picks after B),
and the wording of any law.
