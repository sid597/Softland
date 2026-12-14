# Clean-Room First-Principles Design Falsification Checklist

Use this checklist in Wave 1 (`cleanroom-critic`), Wave 2 (`redteam-g1`), and
Wave 3 (`cold-implementer-g2`) to break candidate prose axioms, mathematical
structures, Lean models, and derived specs. Contains zero legacy code shapes.

## 1. Defaults, Not Conflations

1. **One ID, Key, Word, or Record Doing Two Jobs:**
   List every identifier, slot, and permission/protocol construct, and every job
   it does (what reads it, to decide what, when, and how often it changes). If
   two jobs differ in **lifecycle** (immutable provenance vs. mutable state) or
   **cardinality** (write ordering unit vs. read grouping vs. access-control
   scope), split them and make "same on day 1" a default value rather than a
   fused structure.
2. **Write-Time Freezing vs. Read-Time Derivation:**
   Is something fixed permanently when an event is written that could be derived
   or chosen when reading? Keep the finest useful grain at write; compose or
   resolve views at read.
3. **Sizes or Points on a Range Built as Separate Kinds:**
   Whenever two mechanisms differ only in a bound or point on a spectrum (e.g.,
   one-time approval vs. $k$-step automated budget vs. standing permission; or
   pinned snapshot dependency vs. live-tracking dependency), represent them as
   one parameterized structure over a value domain (`1`, `k`, `∞`; `pin(v)` vs.
   `track(channel)`) rather than disjoint ad-hoc special cases.
4. **False Binaries:**
   When a tension reaches a choice `A vs. B`, first ask: *What hidden assumption
   do A and B share?* And: *Could two different users or layers in Softland
   legitimately want A in one layer and B in another?* If yes, neither A nor B
   is a Floor law — the Floor supports the spectrum, and one mutable data value
   sets the day-1 default.
5. **Code Outside Softland vs. Mutable Data Inside Softland:**
   For every rule in the Floor, state concretely what breaks under an adversarial
   actor if that rule were moved into mutable layer data inside `:base`. If
   nothing breaks (replay determinism, resource/turn bounds, non-lockout,
   principal & visibility isolation all still hold), move the rule out of the
   Floor and into data!

## 2. Adversarial Trace Walkthroughs (Mandatory Before Passing Any Gate)

Walk the concrete model step-by-step through each hostile case and verify
whether it breaks by **refusing cleanly** or by **leaking / deadlocking**:

- **H-Bootstrap:** First deployment finishes with zero extra redeployments. Can
  a human maintainer add a second maintainer, add a new sign-in way, add a new
  indexed/searchable schema, update layer resource limits, and publish a new
  shared tool?
- **H-Lockout:** A maintainer pushes a buggy sign-in way, revokes a permission,
  or misconfigures `:base`, and their active session expires. Does a guaranteed
  non-brick recovery trace still exist?
- **H-Impersonation:** A `:base` maintainer (who legitimately maintains shared
  converters/tools) attempts to modify sign-in data or shared tools to read or
  act as User $i$ inside User $i$'s private layer.
- **H-ConfusedDeputy:** User $i$ runs community code-as-data authored by User
  $j$ (or `:base`) on User $i$'s private layer. The code attempts to copy facts
  out or sub-delegate User $i$'s private access to User $j$'s agent.
- **H-InboxAbuse:** User $j$ (holding read-only access to `:base` or Group $G$)
  attempts to (a) submit a genuine private bug report/ask that `:base`'s agent
  discovers, vs. (b) overwrite/delete User $i$'s ask, spoof `:base`'s reply, or
  flood `:base` with unbounded state growth.
- **H-TOCTOU & Dangling Promotion:** Contributor proposes promoting draft layer
  work into `:base` (or Group $G$). Either (a) contributor swaps code between
  review and merge, or (b) promoted tool secretly depends on an entity visible
  only in contributor's private layer.
- **H-EvolutionRugPull:** `:base` updates converter/schema $C$ from $v_1 \to
  v_2$, or a draft layer temporarily overrides $C$ and later wants to revert to
  inheriting `:base` live. Verify pinned layers do not silently corrupt, live
  layers receive updates, and un-overriding restores live fall-through.
- **H-ReactiveStorm & Async Skew:** Layer A's agent and Layer B's agent watch
  each other reactively and auto-reply; concurrently, permission grants/revokes
  race with data pushes across independent async layers. Verify finite
  quiescence (zero infinite write loops) and zero pre-grant or post-revocation
  secret exposure.
- **H-FakeEscalation:** `:base` triage agent lazily claims an ask *"requires new
  Clojure deployment"* when it is actually buildable in-land or only blocked on
  an in-land policy/authority grant.
