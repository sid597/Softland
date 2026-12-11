import Softland.Theory
import Softland.M1.Basic

/-!
# M1 as a `Theory.Design`

Each question of `Softland.Theory.Design` answered on M1's states, for each
code (`code0` before a deploy, `code1` after). The answers, one line each:

* **State, Act**: `St`, `Act` of `Softland.M1.Basic`. **Party**: a kind and a
  number; **Layer**: G, K, each party's own, and the made layers; **Thing**: the
  bound and plain things; **Val**: a number.
* **who, line, names**: read off the act. An act names the acts it carries.
* **heard**: `judge`. **record**: the acts of the layer's line, heard or
  refused, in order.
* **says, saidAt**: the layer's word now; what the heard acts of the first `n`
  of its line made it say. **below, staysAt**: what it rests on, in order, and
  the point where it stays (`none`: it follows; also `none` for a layer it does
  not rest on). **reads**: `readsB`.
* **ground, code, own**: G, K, `own p` for every party.
* **here**: every agent and run, and the persons on the list of who is here. **may, cameFrom, lent**: `mayB`,
  `cameFromB`, `lentB`. **answersFor**: `answersForB`.
* **asks, replies, closes, voice**: read off the act.
* **shown**: read off the lines and who answers now (d4): the act is on its
  line, and she sent it, or it is a heard ask put to a layer she answers for
  now, or it was heard and names an ask of hers (`shownB`).
* **decidesBy**: G at the bound, at every state (the page: "In M1 there is one:
  the bound").
* **holds, number**: the layer's holders and number.
* **judgedAt**: for an act on G's line, where G's line now ends (it is judged
  by G now); for any other, the layer's point.

None of these is filled so as to make a sentence true; where the page leaves a
question open, `Basic.lean` marks the answer **Filled in**.
-/

namespace Softland.M1

open Softland.Theory

def kindOf (p : Party) : Kind :=
  match p.kind with
  | .person => .person
  | .agent => .agent
  | .run => .run
  | .software => .software
  | .deployer => .deployer

def deedOf : Deed → D
  | .see => .see
  | .change => .change
  | .give => .give

def saysOf : S → Overlay.Says Nat
  | .silent => .silent
  | .value v => .value v
  | .retract => .retract

def replyOf : RK → Reply Layer Thing
  | .there l x => .there l x
  | .makeHere l => .makeHere l
  | .needsCode => .needsCode

def voiceOfVc : Vc → Voice Party
  | .endHolding p => .endHolding p
  | .letIn p => .letIn p
  | .setNumber n => .setNumber n

/-- The sorts of M1. -/
abbrev sorts : Sorts where
  State := St
  Act := Act
  Party := Party
  Layer := Layer
  Thing := Thing
  Val := Nat

/-- The record of a layer: the acts of its line. -/
def recordOf (s : St) (L : Layer) : List Act := (s.get L).line.map (·.act)

def judgedAtB (s : St) (a : Act) : Nat :=
  if a.line == .ground then (s.get .ground).line.length else (s.get a.line).point

/-- **M1 as a design**, for a code. -/
@[reducible] def design (c : Code) : Design sorts where
  m := machine c
  who := Act.who
  kind := kindOf
  line := Act.line
  names := fun a b => b ∈ a.named
  heard := fun s a => judge c s a = true
  record := recordOf
  says := fun s L x => saysOf (saysB s L x)
  below := fun s L => (s.get L).below.map (·.1)
  reads := fun s L x => saysOf (readsB s L x)
  ground := .ground
  code := .code
  own := Layer.own
  here := fun s p => hereB s p = true
  may := fun s p dd L x => mayB s p (deedOf dd) L x = true
  cameFrom := fun s p dd L x q => cameFromB s p (deedOf dd) L x q = true
  lent := fun s p dd L x q => lentB s p (deedOf dd) L x q = true
  answersFor := fun s p L => answersForB s p L = true
  asks := Act.asks
  replies := fun a => (a.replies).map (fun e => (e.1, replyOf e.2))
  shown := fun s p a => shownB s p a = true
  decidesBy := fun _ L x => L = .ground ∧ x = .bound
  holds := fun s p L => holdsB s p L = true
  number := fun s L => (s.get L).number
  closes := Act.closes
  staysAt := fun s L B => stayOf (s.get L) B
  saidAt := fun s L n x => saysOf (saidAtB s L n x)
  judgedAt := judgedAtB
  voice := fun a => a.voiceOf.map voiceOfVc

/-- M1 before a deploy, and after. -/
abbrev d0 : Design sorts := design code0
abbrev d1 : Design sorts := design code1

/-- The parties the code knows by name: the first person and whoever deploys
(it answers for K). -/
def named (p : Party) : Prop := p = firstPerson ∨ p = deployer

/-! ## A deploy, proved

The code is read by the verdict only for the one more kind of act, which is not
from inside before the deploy. So the deploy keeps every old answer and takes
nothing from the inside. -/

theorem judgeRule_same (s : St) (a : Act) (h : insideB code0 a = true) :
    judgeRule code1 s a = judgeRule code0 s a := by
  cases a <;> simp_all [judgeRule, insideB, code0]

theorem judge_same (s : St) (a : Act) (h : insideB code0 a = true) :
    judge code1 s a = judge code0 s a := by
  simp only [judge, judgeRule_same s a h]

theorem step_same (s : St) (a : Act) (h : insideB code0 a = true) :
    step code1 s a = step code0 s a := by
  unfold step
  rw [judge_same s a h]

/-- **The deploy keeps the old answers** (`KeepsOldAnswers`). -/
theorem keepsOldAnswers : d0.KeepsOldAnswers d1 := by
  refine ⟨rfl, ?_⟩
  intro s _ a ha
  have ha' : insideB code0 a = true := ha
  refine ⟨step_same s a ha', ?_⟩
  show judge code1 s a = true ↔ judge code0 s a = true
  rw [judge_same s a ha']

/-- **The deploy takes nothing from the inside** (`TakesNothingFromInside`). -/
theorem takesNothingFromInside : d0.TakesNothingFromInside d1 := by
  intro a ha
  have ha' : insideB code0 a = true := ha
  show insideB code1 a = true
  cases a <;> simp_all [insideB, code0]

/-- **The deploy that the statements allow** (`Deploy`). -/
theorem deploy : Deploy d0 d1 := ⟨keepsOldAnswers, takesNothingFromInside⟩

/-! ## Each own layer is one's own -/

/-- **Each party's own layer is hers alone** (`OwnIsOnesOwn`): it holds by the
shape of the layers, for every code. -/
theorem ownIsOnesOwn (c : Code) : (design c).OwnIsOnesOwn := by
  refine ⟨?_, ?_⟩
  · intro p q h
    cases h
    rfl
  · intro p
    exact ⟨fun h => (by cases h), fun h => (by cases h)⟩

end Softland.M1
