# "In symbols": a first draft, to be checked line by line

This is the page of notation that the merging session wrote on 14 December
2026 (record `«08d13c17»`), copied as it was. It was written before that
session had re-read `MACHINE.md` or `Core.lean` after the Lean build, and
before the third pass of the laws. Lines marked † were not on the machine
page at the time. It is a starting point for `MACHINE.md`'s last section and
nothing more: every line has to be held against the `Core.lean` definition
it mirrors and against `LAWS.md` v3, and corrected or dropped.

```
STATE      σ = (A, S, E, r)     A ⊆ ActId        act ids of the line  †      grows
                                S : list Item    started, in order           grows
                                E ⊆ Id           ended                       grows
                                r : Place → C    reached                     rises
STAMPS     C = BasePt × Edition (× Time on the fixed path)      ⊔ = later of, by coordinate
DOOR       a is appended only if idₐ ∉ A;  then A ← A ∪ {idₐ}  †
JUDGED AT  j(a) = r(pₐ) ⊔ cₐ                   in the base: base point of j(a) = position of a
VERDICT    take(a) ⇔ Live(a) ∧ Backed(a) ∧ Allowed(a)
STEP       take(a):  S ← S ⧺ startsₐ,  E ← E ∪ endsₐ,  r(pₐ) ← j(a)        refused:  σ unchanged

LIVE       live(i) ⇔ i ∈ S ∧ i ∉ E ∧ (hangs(i) ⇒ live(from(i)))
           Live(a) ⇔ startsₐ ∩ ids(S) = ∅  ∧  ∀i ∈ endsₐ ∪ standsₐ. live(i)
                     ∧ (a names i ⇒ i = cur(slotₐ))
SLOT       cur(s) = last item of S in slot s
           owner state: must name it  ·  row: may (:replaces)  ·  setting: never

BACKED     Backed(a) ⇔ who(a) ∧ standsₐ ≠ ∅ †  ∧  every right in standsₐ is held by the sender
                       ∧ covers(standsₐ, a)
           who(a)  ⇔ wayₐ ∈ ways(π(j(a)))   (and her key signs, where the kind asks)
           start right ρ from i:   rights(ρ) ⊆ rights(i),    hangs(i) ⇒ hangs(ρ)
           T-act on s = cur(owner state):
                     { holder(v) : v ∈ voicesₐ, live(v), names(v) = contentₐ } ∈ W(s)

ALLOWED    Allowed(a) ⇔ ⋀ { ρ(a) : ρ a refuser, floor(ρ) ≤ lvl(a) }
           floor:  code 0 · close 1 · limit 2 · rule 3
           lvl:    takes away 0 · control 1 · right 2 · row 3
           limit:  count(root(a), p) < min(λₚ, cap(π(j(a))))

OWNERS     W ⊆ 𝒫(O), up-closed          weighted:  W = { V : w(V) ≥ T },  w ≥ 1
           law 18:    O ∈ W  ∧  (|O| ≥ 2 ⇒ ∀o. {o} ∉ W)
           silence:   W↾R = (W ∩ 𝒫(R)) ∪ {R}         weighted:  T′ = min(T, w(R))
           blockers:  W* = { B : O∖B ∉ W }            weighted:  T* = w(O) − T + 1
           proper:    ∀A, B ∈ W.  A ∩ B ≠ ∅           (the code does not hold this)

CHALLENGE  open(c, o) ⇔ no "I am here" or voice of o taken after c
           out(o)     ⇔ ∃c open.  start(c) + τ ≤ now,      now = time(r(fp)) ⊔ tₐ

ROWS       M = {inherit, hide} ∪ V,    x ▷ y = y if x = inherit, else x
           read(stack) = x₁ ▷ x₂ ▷ … ▷ xₙ
           conflict(cell) = rows since its last replacing write, when more than one

THEOREMS   replay:     run(h, bytes) = run(h, bytes′)
           one view:   h ≈ₓ h′ ⇒ verdict(h·a) = verdict(h′·a)    for a sent by x, a root person
           must take:  a rightful level-0 end, within ceilings, sign-in live ⇒ taken, for all data
           level 0:    refused(X; S, E, j) ⇒ refused(X; S, E ∪ {e}, j)       (four hypotheses)
           linear:     at most one taken owner act names a given owner state

MEASURE    Cert(M) ⊆ Laws × Columns,       M ≻ M′ ⇔ Cert(M) ⊋ Cert(M′)
```

The same text named what each word of math gives for free. These go under
the notation, each only if the line it rests on survives the check:

| Name | What it gives |
|---|---|
| Join-semilattice (C, ⊔) | The clock of a set of taken acts does not depend on their order. |
| Up-set, a monotone game | Silence is one operation for every kind of seat. The dual W* says who can block. |
| Forest with a grow-only E | Live only shrinks as E grows, so nothing ended comes back and nothing is written when a lender ends. |
| Meet of refusers | Adding a refuser never widens. Removed law 10 falls out. |
| Monoid (M, ▷, inherit) | Layers can be regrouped: a stack of stacks is a stack. |
| Fold | Replay, and the bytes cannot matter. |
| Equivalence of views | One theorem behind per-part numbers, call 4, and `:replaces` needing see. |

Known to be out of date in the draft, from run 2's sort:

- `DOOR … appended only if idₐ ∉ A`: by law 54 a repeat is appended and
  answered, not turned away, and another thing under a used id gets a word.
- `refused: σ unchanged`: a refused act's id enters A.
- `SLOT … row: may (:replaces)` and Live's last clause: by law 39 "stale" is
  a rule of the part with a default, so it is a refuser of rows in Allowed.
- `one view … call 4`: call 4's letter was turned by answer 13 (law 13).
- The cause of an act, the door's two distances and law 55's making of a
  lane are not in it.
