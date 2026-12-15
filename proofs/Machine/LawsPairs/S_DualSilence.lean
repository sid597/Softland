import Machine.LawsDefs
import Machine.Pairs
import Machine.LawsPairs.Fixtures

namespace Machine.LawsPairs

open Machine.Pairs

/-! ## The dual game and silence -/

/-- Weights 3, 1, 1 with T = 4: owner 1 is in every winning set. -/
def F311 : Family := Family.weighted [(1, 3), (2, 1), (3, 1)] 4

-- whoCanBlock: a set blocks exactly when it meets every winning set, for the
-- lane of three and for weights 3, 1, 1
#guard [F3, F311].all (fun F => (subsets F.owners).all (fun B =>
  F.blockers.wins B ==
    (subsets F.owners).all (fun S => !F.wins S || S.any B.contains)))
#guard F311.blockers.wins [1] && F311.blockers.wins [2, 3] && !F311.blockers.wins [2]
#guard !F3.blockers.wins [1] && F3.blockers.wins [1, 2]

-- theBlockersOfWeightsAreANumber: T* = w(O) − T + 1
#guard blockersT [(1, 3), (2, 1), (3, 1)] 4 == 2 && blockersT [(1, 1), (2, 1), (3, 1)] 2 == 2
#guard (subsets [1, 2, 3]).all (fun B =>
  F311.blockers.wins B == decide (blockersT [(1, 3), (2, 1), (3, 1)] 4 ≤
    weightOf [(1, 3), (2, 1), (3, 1)] B))
-- where the owners cannot reach T, the number says less than the family: the
-- empty set blocks
#guard (Family.weighted [(1, 1), (2, 1)] 5).blockers.wins [] &&
  !decide (blockersT [(1, 1), (2, 1)] 5 ≤ weightOf [(1, 1), (2, 1)] [])

-- theBlockersOfTheBlockersAreTheWinners
#guard [F3, F311].all (fun F => (subsets F.owners).all (fun S =>
  F.blockers.blockers.wins S == F.wins S))
#guard (subsets [1, 2, 3]).any (fun S => F3.blockers.wins S != F3.wins S) == false
#guard (subsets [1, 2, 3]).any (fun S => F311.blockers.wins S != F311.wins S)

-- vetoesAreKeptByARemoval: owner 1 blocks alone, and still does after owner 3
-- is removed; once owner 1 herself is removed, she blocks nothing
#guard (F311.silence [3]).blockers.wins [1]
#guard (subsets [1, 2, 3]).all (fun B =>
  !(F311.blockers.wins B && B.any (fun o => o != 3)) || (F311.silence [3]).blockers.wins B)
#guard !(F311.silence [1]).blockers.wins [1]

/-- Weights 2, 2, 2, 1 with T = 6. -/
def F2221 : Family := Family.weighted [(1, 2), (2, 2), (3, 2), (4, 1)] 6

-- removingTwoSetsIsRemovingTheirUnion: in either order, and at once
#guard (subsets [1, 2, 3, 4]).all (fun S =>
  ((F2221.silence [3]).silence [4]).wins S == (F2221.silence [3, 4]).wins S &&
  ((F2221.silence [4]).silence [3]).wins S == (F2221.silence [3, 4]).wins S)
#guard ((F2221.silence [3]).silence [4]).owners == (F2221.silence [3, 4]).owners
-- removing owner 3 alone is not removing 3 and 4
#guard (subsets [1, 2, 3, 4]).any (fun S =>
  (F2221.silence [3]).wins S != (F2221.silence [3, 4]).wins S)

end Machine.LawsPairs
