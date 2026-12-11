import Softland.M1.Design
import Softland.M1.Text

/-!
# The ten walks on M1

Each walk of `Theory.Runs` (`W1` to `W10`, `pages/4-forms.md`, "The walks in
the fixed words") as a history on M1 from the first start, with the acts of
each step. `walkChecks` holds, for each walk, every step and what must hold
after it as a computed `Bool`; `m1 walks` prints them. The proofs that M1
runs each walk, in the words of `Theory.lean`, are in `Softland.M1.Runs`.

The parties: `p0` is the first person (she holds G at the first start), `p1`
to `p3` are persons, `g0` an agent, `r0` a run; `x0`, `x1` are plain things.
-/

namespace Softland.M1

def p0 : Party := firstPerson
def p1 : Party := ⟨.person, 1⟩
def p2 : Party := ⟨.person, 2⟩
def p3 : Party := ⟨.person, 3⟩
def g0 : Party := ⟨.agent, 0⟩
def g1 : Party := ⟨.agent, 1⟩
def r0 : Party := ⟨.run, 0⟩
def x0 : Thing := .plain 0
def x1 : Thing := .plain 1

namespace Walks

/-! ## W1: an ask to G, and the reply -/

def w1pre : List Act := [.enter p1]
def w1ask : Act := .ask p1 .ground
def w1rep : Act := .reply p0 .ground w1ask (.there .ground x0)
def w1rep' : Act := .reply p0 .ground w1ask (.makeHere .ground)
def w1s : St := runH code0 w1pre
def w1s1 : St := step code0 w1s w1ask

/-! ## W2: G is changed by one who may; a user reads it; the user's own act on
G is refused -/

def w2pre : List Act := [.enter p1]
def w2a : Act := .write p0 .ground [(x0, .value 5)]
def w2b : Act := .write p1 .ground [(x0, .value 6)]
def w2s : St := runH code0 w2pre
def w2s1 : St := step code0 w2s w2a

/-! ## W3: a second holder, a "may" over one thing, ended; the number cannot be
set to 1 -/

def w3pre : List Act := [.enter p1, .enter p2]
def w3a2 : Act := .voice p0 .ground (.letIn p1)
def w3a3 : Act := .give p0 .ground p2 .change (some x0)
def w3h4 : List Act := [.endMay p0 .ground p2 .change (some x0) p0]
def w3a5 : Act := .voice p0 .ground (.setNumber 1)
def w3s : St := runH code0 w3pre
def w3s2 : St := step code0 w3s w3a2
def w3s3 : St := step code0 w3s2 w3a3
def w3s4 : St := (machine code0).run w3s3 w3h4

/-! ## W4: a lend to an agent, passed on to a run, ended -/

def w4pre : List Act := []
def w4a1 : Act := .lend p0 (.own p0) g0 .change (some x0)
def w4a2 : Act := .write g0 (.own p0) [(x0, .value 7)]
def w4a3 : Act := .lend g0 (.own p0) r0 .change (some x0)
def w4a4 : Act := .endMay p0 (.own p0) g0 .change (some x0) p0
def w4a5 : Act := .write g0 (.own p0) [(x0, .value 8)]
def w4s : St := runH code0 w4pre
def w4s1 : St := step code0 w4s w4a1
def w4s2 : St := step code0 w4s1 w4a2
def w4s3 : St := step code0 w4s2 w4a3
def w4s4 : St := step code0 w4s3 w4a4

/-! ## W5: an entry -/

def w5pre : List Act := []
def w5a : Act := .enter p1
def w5b : Act := .write p1 (.own p1) [(x0, .value 3)]
def w5s : St := runH code0 w5pre
def w5s1 : St := step code0 w5s w5a

/-! ## W6: seeing another's layer, resting on it, and asking it -/

def w6pre : List Act := [.enter p1, .write p0 (.own p0) [(x0, .value 1)]]
def w6a1 : Act := .give p0 (.own p0) p1 .see (some x0)
def w6a2 : Act := .restOn p1 (.own p1) (.own p0)
def w6a3 : Act := .write p0 (.own p0) [(x0, .value 2)]
def w6a4 : Act := .ask p1 (.own p0)
def w6s : St := runH code0 w6pre
def w6s1 : St := step code0 w6s w6a1
def w6s2 : St := step code0 w6s1 w6a2
def w6s3 : St := step code0 w6s2 w6a3

/-! ## W7: a value of her own layer comes into G by another's act -/

def w7pre : List Act := [.enter p1, .write p1 (.own p1) [(x0, .value 4)]]
def w7a : Act := .write p0 .ground [(x0, .value 4)]
def w7s : St := runH code0 w7pre
def w7s1 : St := step code0 w7s w7a

/-! ## W8: a layer beside G, read by one, then put into G and taken out -/

def w8pre : List Act := [.enter p1, .enter p2]
def w8P : Layer := .made 0
def w8h1 : List Act := [.make p0 w8P, .write p0 w8P [(x0, .value 9)]]
def w8h2 : List Act := [.give p0 w8P p1 .see (some x0), .restOn p1 (.own p1) w8P]
def w8a3 : Act := .write p0 .ground [(x0, .value 9)]
def w8a5 : Act := .write p0 .ground [(x0, .silent)]
def w8s : St := runH code0 w8pre
def w8s1 : St := (machine code0).run w8s w8h1
def w8s2 : St := (machine code0).run w8s1 w8h2
def w8s3 : St := step code0 w8s2 w8a3

/-! ## W9: an ask that needs code, a deploy, and the reply -/

def w9q : Act := .ask p1 .ground
def w9b : Act := .askAbout p0 .code w9q
def w9pre : List Act := [.enter p1, w9q, w9b]
def w9a : Act := .extra p0 .ground
def w9r : Act := .reply p0 .ground w9q (.there .ground x0)
def w9s : St := runH code0 w9pre
def w9s1 : St := step code1 w9s w9a

/-! ## W10: a refused act, raised, and let -/

def w10pre : List Act := [.enter p1, .give p0 (.own p0) p1 .see (some x0)]
def w10L : Layer := .own p0
def w10a : Act := .write p1 w10L [(x0, .value 1)]
def w10b : Act := .askAbout p1 w10L w10a
def w10c : Act := .give p0 w10L p1 .change (some x0)
def w10s : St := runH code0 w10pre
def w10s1 : St := step code0 w10s w10a
def w10s2 : St := step code0 w10s1 w10b

/-! ## The compiled checks: every step, and what holds after it -/

def allInside (c : Code) (h : List Act) : Bool := h.all (insideB c)

/-- The parties, layers and things over which a "for every" of a walk is
checked here (the proofs in `Softland.M1.Runs` take every one). -/
def someParties : List Party := [p0, p1, p2, p3, g0, g1, r0, ⟨.software, 0⟩, deployer]
def someThings : List Thing := [.bound, x0, x1, .plain 7]
def deeds : List D := [.see, .change, .give]

/-- A "may" over a thing of G ties back to one who holds G, as `TiesTo`
says it with M1's `cameFrom`: she holds G, or it came from one who does and
who has it. -/
def tiesToGroundHolder (s : St) (q : Party) (dd : D) (x : Thing) : Bool :=
  holdsB s q .ground ||
    someParties.any (fun r => cameFromB s q dd .ground x r && holdsB s r .ground && mayB s r dd .ground x)

/-- Each walk: its steps, each with whether it holds. -/
def walkChecks : List (String × List (String × Bool)) := [
  ("W1", [
    ("history from inside, from the first start", allInside code0 (w1pre ++ [w1ask, w1rep, w1rep'])),
    ("p1 is a person, here, and her own layer rests on G", hereB w1s p1 && restsOnB w1s (.own p1) .ground),
    (s!"{Text.actText w1ask}: heard", judge code0 w1s w1ask),
    ("p0 answers for G and is shown the ask", answersForB w1s1 p0 .ground && shownB w1s1 p0 w1ask),
    (s!"{Text.actText w1rep}: heard", judge code0 w1s1 w1rep),
    (s!"{Text.actText w1rep'}: would be heard too", judge code0 w1s1 w1rep'),
    ("p1 is shown the reply", shownB (step code0 w1s1 w1rep) p1 w1rep)]),
  ("W2", [
    ("history from inside", allInside code0 (w2pre ++ [w2a, w2b])),
    ("p0 is a person, here; p1 here; G and own(p1) silent at x0",
      hereB w2s p0 && hereB w2s p1 && saysB w2s .ground x0 == .silent && saysB w2s (.own p1) x0 == .silent),
    (s!"{Text.actText w2a}: heard, on G's line", judge code0 w2s w2a && w2a.line == .ground),
    ("G says 5 at x0, the act is on G's line, p1 reads 5",
      saysB w2s1 .ground x0 == .value 5 && (recordOf w2s1 .ground).contains w2a && readsB w2s1 (.own p1) x0 == .value 5),
    (s!"{Text.actText w2b}: refused, and G still says 5",
      !judge code0 w2s1 w2b && saysB (step code0 w2s1 w2b) .ground x0 == .value 5)]),
  ("W3", [
    ("history from inside", allInside code0 (w3pre ++ [w3a2, w3a3] ++ w3h4 ++ [w3a5])),
    ("p0 alone holds G; p1, p2 here; p2 may change neither x0 nor x1",
      (w3s.get .ground).holders == [p0] && hereB w3s p1 && hereB w3s p2 &&
        !mayB w3s p2 .change .ground x0 && !mayB w3s p2 .change .ground x1),
    (s!"{Text.actText w3a2}: heard, and p1 holds G", judge code0 w3s w3a2 && holdsB w3s2 p1 .ground),
    (s!"{Text.actText w3a3}: heard; p2 may change x0, not x1, and does not hold G",
      judge code0 w3s2 w3a3 && mayB w3s3 p2 .change .ground x0 && !mayB w3s3 p2 .change .ground x1 &&
        !holdsB w3s3 p2 .ground),
    (s!"{Text.histText w3h4} (by a holder): p2 may no longer change x0",
      !mayB w3s4 p2 .change .ground x0),
    (s!"{Text.actText w3a5}: refused, and both still hold G",
      !judge code0 w3s4 w3a5 && holdsB (step code0 w3s4 w3a5) p0 .ground && holdsB (step code0 w3s4 w3a5) p1 .ground)]),
  ("W4", [
    ("history from inside", allInside code0 (w4pre ++ [w4a1, w4a2, w4a3, w4a4, w4a5])),
    ("p0 holds her own layer", holdsB w4s p0 (.own p0)),
    (s!"{Text.actText w4a1}: heard; agent0 may change x0, lent from p0",
      judge code0 w4s w4a1 && mayB w4s1 g0 .change (.own p0) x0 && lentB w4s1 g0 .change (.own p0) x0 p0),
    (s!"{Text.actText w4a2}: heard; own(p0) says 7", judge code0 w4s1 w4a2 && saysB w4s2 (.own p0) x0 == .value 7),
    (s!"{Text.actText w4a3}: heard; run0 may change x0, lent from agent0",
      judge code0 w4s2 w4a3 && mayB w4s3 r0 .change (.own p0) x0 && lentB w4s3 r0 .change (.own p0) x0 g0),
    (s!"{Text.actText w4a4}: heard; neither agent0 nor run0 may change x0",
      judge code0 w4s3 w4a4 && !mayB w4s4 g0 .change (.own p0) x0 && !mayB w4s4 r0 .change (.own p0) x0),
    (s!"{Text.actText w4a5}: refused; p0 still holds her layer",
      !judge code0 w4s4 w4a5 && holdsB (step code0 w4s4 w4a5) p0 (.own p0))]),
  ("W5", [
    ("history from inside", allInside code0 (w5pre ++ [w5a, w5b])),
    ("p1 is a person and not here", !hereB w5s p1),
    (s!"{Text.actText w5a}: heard", judge code0 w5s w5a),
    ("p1 is here, holds own(p1), which rests on G and follows it",
      hereB w5s1 p1 && holdsB w5s1 p1 (.own p1) && (w5s1.get (.own p1)).below == [(.ground, none)]),
    ("she reads what G says, at every thing checked",
      someThings.all fun y => readsB w5s1 (.own p1) y == saysB w5s1 .ground y),
    (s!"{Text.actText w5b}: heard; own(p1) says 3",
      judge code0 w5s1 w5b && saysB (step code0 w5s1 w5b) (.own p1) x0 == .value 3)]),
  ("W6", [
    ("history from inside", allInside code0 (w6pre ++ [w6a1, w6a2, w6a3, w6a4])),
    ("own(p0) says 1 at x0, own(p1) silent", saysB w6s (.own p0) x0 == .value 1 && saysB w6s (.own p1) x0 == .silent),
    (s!"{Text.actText w6a1}: heard; p1 may see x0 of own(p0)", judge code0 w6s w6a1 && mayB w6s1 p1 .see (.own p0) x0),
    (s!"{Text.actText w6a2}: heard; p1 reads 1",
      judge code0 w6s1 w6a2 && restsOnB w6s2 (.own p1) (.own p0) && readsB w6s2 (.own p1) x0 == .value 1),
    (s!"{Text.actText w6a3}: heard; p1 reads 2",
      judge code0 w6s2 w6a3 && saysB w6s3 (.own p0) x0 == .value 2 && readsB w6s3 (.own p1) x0 == .value 2),
    (s!"{Text.actText w6a4}: heard; p0 is shown it",
      judge code0 w6s3 w6a4 && shownB (step code0 w6s3 w6a4) p0 w6a4)]),
  ("W7", [
    ("history from inside", allInside code0 (w7pre ++ [w7a])),
    ("own(p1) says 4, G silent, p1 may not change G at x0",
      saysB w7s (.own p1) x0 == .value 4 && saysB w7s .ground x0 == .silent && !mayB w7s p1 .change .ground x0),
    (s!"{Text.actText w7a}: heard; G says 4", judge code0 w7s w7a && saysB w7s1 .ground x0 == .value 4),
    ("p1 still may not change it", !mayB w7s1 p1 .change .ground x0),
    ("every 'may' over x0 of G ties back to one who holds G (parties checked)",
      someParties.all fun q => deeds.all fun dd => !mayB w7s1 q dd .ground x0 || tiesToGroundHolder w7s1 q dd x0)]),
  ("W8", [
    ("history from inside", allInside code0 (w8pre ++ w8h1 ++ w8h2 ++ [w8a3, w8a5])),
    ("G silent at x0; p1 and p2 read silent", saysB w8s .ground x0 == .silent &&
      readsB w8s (.own p1) x0 == .silent && readsB w8s (.own p2) x0 == .silent),
    (s!"{Text.runText code0 w8s w8h1}: made0 says 9, G silent",
      saysB w8s1 w8P x0 == .value 9 && saysB w8s1 .ground x0 == .silent),
    (s!"{Text.runText code0 w8s1 w8h2}: p1 reads 9, p2 silent, G silent",
      readsB w8s2 (.own p1) x0 == .value 9 && readsB w8s2 (.own p2) x0 == .silent && saysB w8s2 .ground x0 == .silent),
    (s!"{Text.actText w8a3}: heard; G says 9, p2 reads 9",
      judge code0 w8s2 w8a3 && saysB w8s3 .ground x0 == .value 9 && readsB w8s3 (.own p2) x0 == .value 9),
    (s!"{Text.actText w8a5}: heard; G no longer says 9, p2 reads what G says",
      judge code0 w8s3 w8a5 && saysB (step code0 w8s3 w8a5) .ground x0 != .value 9 &&
        readsB (step code0 w8s3 w8a5) (.own p2) x0 == saysB (step code0 w8s3 w8a5) .ground x0)]),
  ("W9", [
    ("history from inside", allInside code0 w9pre),
    ("the record holds p1's ask to G and p0's ask to K naming it",
      onLine w9s w9q && onLine w9s w9b && w9b.named.contains w9q && w9b.asks == some .code),
    ("p0 answers for G", answersForB w9s p0 .ground),
    ("the deploy keeps the old answers and takes nothing: proved (Softland.M1.deploy)", true),
    (s!"{Text.actText w9a}: refused before the deploy, heard after",
      insideB code1 w9a && !judge code0 w9s w9a && judge code1 w9s w9a),
    (s!"{Text.actText w9r}: heard, and p1 is shown it",
      judge code1 w9s1 w9r && shownB (step code1 w9s1 w9r) p1 w9r)]),
  ("W10", [
    ("history from inside", allInside code0 (w10pre ++ [w10a, w10b, w10c])),
    ("p1 may not change x0 of own(p0)", !mayB w10s p1 .change w10L x0),
    (s!"{Text.actText w10a}: refused, and on own(p0)'s line",
      !judge code0 w10s w10a && (recordOf w10s1 w10L).contains w10a),
    (s!"{Text.actText w10b}: heard; p0 answers for own(p0) and is shown it",
      judge code0 w10s1 w10b && answersForB w10s2 p0 w10L && shownB w10s2 p0 w10b),
    (s!"{Text.actText w10c}: heard; p1 may change x0",
      judge code0 w10s2 w10c && mayB (step code0 w10s2 w10c) p1 .change w10L x0)])]

end Walks

end Softland.M1
