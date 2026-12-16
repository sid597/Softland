# T_NonEscalation after neon (run 5, stage 4)

Frozen core `28c5f962`. Neon's checked break in T: W11 on `nonEscalation`
(`proofs/.lake/scratch/neon-4/WeakTD.lean`, `mutant1_passes`,
`mutant2_passes`).

## After neon

- `nonEscalation` (W11) — **3, the statement is weak**, both holes taken.
  Neither is on the map nor in `next-edition.md` (line 13 puts a non-owner's
  give to everyone in `R5/later.md`, a field of a permission; it does not
  speak of a lend to everyone, nor of a self-give from a lend).
  - (a) Part 4 asked the right to give only of a start to someone other than
    the sender, and nothing of whether a give's source hangs: person 4 gave
    herself, `hangs = false`, from a lend with no right to give, and the give
    outlived the lend. Laws 24 ("Nobody raises her own standing") and 25
    ("What a borrower passes on is lent from her borrow"). Mended: a new
    conjunct of part 4, `st.kind = .given → it.hangs = false ∧ q.give = true`.
    The core asks both of every give to a person, herself among them
    (`startBacked`, `Core.lean` 1960-1962), and of a give to everyone an
    ownership and `s.give`.
  - (b) The guard on everyone was asked only of a give; a lend to everyone
    from a permission is the right to give reaching everyone (law 24, as
    `onlyAnOwnerGivesToEveryone` reads it after the breaker of run 5). The
    remend left it, it was by hand; neon checked it in Lean. Mended: the
    guard reads `st.holder = .everyone → it.kind = .ownership ∧ it.holder =
    a.sender.who` for a give or a lend of a right. The core refuses every
    lend to everyone (`startBacked`, `.everyone => false`), so it holds. The
    comment's line "A lend to everyone is not said" is taken back in the
    comment.

Worked-by-hand breaks: none of T's.

## Pairs

`LawsPairs/T_NonEscalation.lean`, namespace `T8N` (lane 5 after `firstActs`):
the new clauses as a `Bool` (`newClauses`) are false of neon's two acts
(`p4SelfGiveFromLend`, `p4LendEveryone`), which the core refuses `.backed`; and
true of two gives the core takes (owner 1's to person 4, and person 4's to
person 6 from a give that carries the right to give).

## The judge

`timeout 900 lake build Machine.Laws.T_NonEscalation Machine.LawsPairs.T_NonEscalation …`
(with E, H, U): "Build completed successfully (31 jobs)", exit 0.

## Recorded (rule 7)

Of neon's checked breaks in T (1): settled 0, core wrong 0, weak 1, neon wrong
0.

Changed: `nonEscalation` (part 4). It is on LawsCheck's stuck list; its Ed4
files `T_NonEscalation_Proofs`, `2` read the old words. To prove false: none.
