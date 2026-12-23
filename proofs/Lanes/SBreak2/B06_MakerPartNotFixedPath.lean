import Lanes

/-!
# Break B06: Placing `right to make lanes` on `Place.part 1000002` (`makerPart`) instead of `Place.fixed` breaks Laws 32, 19, and 21 against the page

`proposal/LANES-UNDER-LANES.md` (line 39) explicitly specifies:
`| right to make lanes | an item on the parent's fixed path |`

`proofs/Lanes/Model.lean` (line 490) instead models a right to make lanes as a
permission on `Place.part makerPart` (`1000002`). That breaks three laws:

1. **Law 32 bypassed (signatures on the fixed path):** In a lane `P` that opted
   in to `signatures = true`, an unsigned act on `Place.fixed` is rightly
   refused (`.refused .backed`), whereas an **unsigned** act (`signature = none`)
   giving a right to make lanes in `P` (`Place.part makerPart`) is **`.taken`**.
2. **Law 19 violated (caps do not apply to the fixed path):** When the cap in
   force is `some 0`, an act on `Place.fixed` is exempt and `.taken`, whereas
   giving a right to make lanes in `P` is **`.refused .limit`**.
3. **Law 21 violated (any taken act of hers on the fixed path stops a silence
   challenge):** When owner Alice is challenged in `P` (`timer = some 10`) at
   `doorTime = 5` and takes an act giving a right to make lanes at `doorTime = 8`,
   `State.take` does not record it in `s.sent` (`a.place != .fixed`), so Bob's
   removal of Alice by silence at `doorTime = 20` is **`.taken`** (whereas an
   act on `Place.fixed` at `doorTime = 8` stops the clock and causes Bob's
   removal at `doorTime = 20` to be `.refused .backed`).
-/

namespace Lanes.SBreak2.B06

open Machine Lanes

def P : LaneId := 1

def aliceSign : SignedIn := { who := .person 1, verifier := 1, person := 1 }
def bobSign : SignedIn := { who := .person 2, verifier := 1, person := 2 }

/-! ## 1. Law 32 bypassed: unsigned right-to-make-lanes taken when `signatures = true` -/

def polSigned : PolicyReading :=
  { pos := 1, values := { ways := [1], signedIn := [1, 2], keys := [(1, 77)] } }

def makeSignedId : ActId := .picked (.person 1) P 0
def ownSignedId : Id := ⟨makeSignedId, 0⟩

def recMakeSigned : LRecord :=
  { job := 0, op := .make [], signature := some 77
    stamps := { actId := makeSignedId, signedIn := aliceSign }
    reading := { epoch := 0, policy := polSigned }
    act := {
      id := makeSignedId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      starts := [
        { id := ownSignedId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := ⟨makeSignedId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownSignedId, person := 1, weight := 1 }],
                                      T := 1, signatures := true }) },
        { id := ⟨makeSignedId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def llSigned : LLine := (LLine.empty P).step Table.v5 recMakeSigned

def unsignedHereId : ActId := .picked (.person 1) P 1
def recUnsignedHere : LRecord :=
  { job := 1, op := .none, signature := none
    stamps := { actId := unsignedHereId, signedIn := aliceSign }
    reading := { epoch := 0, policy := polSigned }
    act := {
      id := unsignedHereId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownSignedId]
      starts := [{ id := ⟨unsignedHereId, 0⟩, kind := .here, holder := .person 1, payload := .body .none }]
    } }

def unsignedGiveMakerId : ActId := .picked (.person 1) P 2
def recUnsignedGiveMaker : LRecord :=
  { job := 2, op := .none, signature := none
    stamps := { actId := unsignedGiveMakerId, signedIn := aliceSign }
    reading := { epoch := 0, policy := polSigned }
    act := {
      id := unsignedGiveMakerId, sender := { who := .person 1, verifier := 1 },
      place := .part makerPart
      standsOn := [ownSignedId]
      starts := [{
        id := ⟨unsignedGiveMakerId, 0⟩, kind := .given, holder := .person 2,
        src := some ownSignedId,
        payload := .body (.right { covers := .part makerPart, see := true, write := true })
      }]
    } }

theorem law32_unsigned_maker_grant_taken_in_signed_lane :
    llSigned.facts.made = true ∧
    llSigned.answer Table.v5 recUnsignedHere = .core (.judged (.refused .backed)) ∧
    llSigned.answer Table.v5 recUnsignedGiveMaker = .core (.judged .taken) := by
  decide

/-! ## 2. Law 19 violated: `cap = some 0` refuses giving a right to make lanes -/

def polCap0 : PolicyReading :=
  { pos := 1, values := { ways := [1], signedIn := [1, 2], cap := some 0 } }

def makeCapId : ActId := .picked (.person 1) P 10
def ownCapId : Id := ⟨makeCapId, 0⟩

def recMakeCap0 : LRecord :=
  { job := 0, op := .make []
    stamps := { actId := makeCapId, signedIn := aliceSign }
    reading := { epoch := 0, policy := polCap0 }
    act := {
      id := makeCapId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      starts := [
        { id := ownCapId, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := ⟨makeCapId, 1⟩, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := ownCapId, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨makeCapId, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def llCap0 : LLine := (LLine.empty P).step Table.v5 recMakeCap0

def capHereId : ActId := .picked (.person 1) P 11
def recCap0Here : LRecord :=
  { job := 1, op := .none
    stamps := { actId := capHereId, signedIn := aliceSign }
    reading := { epoch := 0, policy := polCap0 }
    act := {
      id := capHereId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [ownCapId]
      starts := [{ id := ⟨capHereId, 0⟩, kind := .here, holder := .person 1, payload := .body .none }]
    } }

def capGiveMakerId : ActId := .picked (.person 1) P 12
def recCap0GiveMaker : LRecord :=
  { job := 2, op := .none
    stamps := { actId := capGiveMakerId, signedIn := aliceSign }
    reading := { epoch := 0, policy := polCap0 }
    act := {
      id := capGiveMakerId, sender := { who := .person 1, verifier := 1 },
      place := .part makerPart
      standsOn := [ownCapId]
      starts := [{
        id := ⟨capGiveMakerId, 0⟩, kind := .given, holder := .person 2,
        src := some ownCapId,
        payload := .body (.right { covers := .part makerPart, see := true, write := true })
      }]
    } }

theorem law19_cap0_blocks_maker_grant :
    llCap0.answer Table.v5 recCap0Here = .core (.judged .taken) ∧
    llCap0.answer Table.v5 recCap0GiveMaker = .core (.judged (.refused .limit)) := by
  decide

/-! ## 3. Law 21 violated: giving a right to make lanes fails to stop silence timer -/

def polThree : PolicyReading :=
  { pos := 1, values := { ways := [1], signedIn := [1, 2, 3] } }

-- Reach a 2-owner lane (Alice & Bob, weight 1 each, T = 2, timer = some 10) from `LLine.empty P`:
def mk2Id : ActId := .picked (.person 1) P 20
def aliceOwn : Id := ⟨mk2Id, 0⟩
def os1Id : Id := ⟨mk2Id, 1⟩

def recMk2 : LRecord :=
  { job := 0, op := .make []
    stamps := { actId := mk2Id, signedIn := aliceSign }
    reading := { epoch := 0, policy := polThree }
    act := {
      id := mk2Id, sender := { who := .person 1, verifier := 1 }, place := .fixed
      starts := [
        { id := aliceOwn, kind := .ownership, holder := .person 1, payload := .body .none },
        { id := os1Id, kind := .ownerState, holder := .person 1, slot := some (0, 0),
          payload := .body (.owners { seats := [{ id := aliceOwn, person := 1, weight := 1 }],
                                      T := 1, signatures := false }) },
        { id := ⟨mk2Id, 2⟩, kind := .lane, holder := .person 1, payload := .body .none }
      ]
    } }

def addBobActId : ActId := .picked (.person 1) P 22
def bobOwn : Id := ⟨addBobActId, 0⟩
def os2Id : Id := ⟨addBobActId, 1⟩

def os2Val : OwnerState :=
  { seats := [{ id := aliceOwn, person := 1, weight := 1 },
              { id := bobOwn, person := 2, weight := 1 }],
    T := 2, timer := some 10, signatures := false }

def addBobCoreAct : Act :=
  { id := addBobActId, sender := { who := .person 1, verifier := 1 }, place := .fixed
    stamp := { base := 1 }
    standsOn := [os1Id]
    starts := [
      { id := bobOwn, kind := .ownership, holder := .person 2, payload := .body .none },
      { id := os2Id, kind := .ownerState, holder := .person 1, slot := some (0, 0),
        replaces := some os1Id, payload := .body (.owners os2Val) }
    ] }

def voiceAddBobId : ActId := .picked (.person 1) P 21
def recVoiceAddBob : LRecord :=
  { job := 1, op := .none
    stamps := { actId := voiceAddBobId, signedIn := aliceSign }
    reading := { epoch := 0, policy := polThree }
    act := {
      id := voiceAddBobId, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [aliceOwn]
      starts := [{
        id := ⟨voiceAddBobId, 0⟩, kind := .voice, holder := .person 1,
        hangs := true, src := some aliceOwn,
        payload := .names (contentOf (Table.v5.idsOf addBobCoreAct)) (some os1Id)
      }]
    } }

def recAddBob : LRecord :=
  { job := 2, op := .none
    stamps := { actId := addBobActId, signedIn := aliceSign }
    reading := { epoch := 0, policy := polThree }
    act := { addBobCoreAct with standsOn := [os1Id, ⟨voiceAddBobId, 0⟩] } }

-- At doorTime = 5, Bob challenges Alice:
def chalActId : ActId := .picked (.person 2) P 23
def recChalAlice : LRecord :=
  { job := 3, op := .none
    stamps := { actId := chalActId, doorTime := 5, signedIn := bobSign }
    reading := { epoch := 0, policy := polThree }
    act := {
      id := chalActId, sender := { who := .person 2, verifier := 1 }, place := .fixed
      standsOn := [bobOwn]
      starts := [{ id := ⟨chalActId, 0⟩, kind := .challenge, holder := .person 2,
                   payload := .body (.person 1) }]
    } }

def llChallenged : LLine :=
  (LLine.empty P).run Table.v5 [recMk2, recVoiceAddBob, recAddBob, recChalAlice]

-- At doorTime = 8 (before 5 + 10 = 15), Alice gives Carol (.person 3) a right to make lanes:
def giveMaker8Id : ActId := .picked (.person 1) P 24
def recAliceGiveMakerAt8 : LRecord :=
  { job := 4, op := .none
    stamps := { actId := giveMaker8Id, doorTime := 8, signedIn := aliceSign }
    reading := { epoch := 0, policy := polThree }
    act := {
      id := giveMaker8Id, sender := { who := .person 1, verifier := 1 },
      place := .part makerPart
      standsOn := [aliceOwn]
      starts := [{
        id := ⟨giveMaker8Id, 0⟩, kind := .given, holder := .person 3,
        src := some aliceOwn,
        payload := .body (.right { covers := .part makerPart, see := true, write := true })
      }]
    } }

-- Contrast: at doorTime = 8, Alice instead takes a fixed-path `.here` act:
def recAliceHereAt8 : LRecord :=
  { job := 4, op := .none
    stamps := { actId := giveMaker8Id, doorTime := 8, signedIn := aliceSign }
    reading := { epoch := 0, policy := polThree }
    act := {
      id := giveMaker8Id, sender := { who := .person 1, verifier := 1 }, place := .fixed
      standsOn := [aliceOwn]
      starts := [{ id := ⟨giveMaker8Id, 0⟩, kind := .here, holder := .person 1,
                   payload := .body .none }]
    } }

-- At doorTime = 20, Bob voices and submits removal of Alice by silence:
def remAliceActId : ActId := .picked (.person 2) P 26
def osAfterRem : OwnerState :=
  { os2Val with seats := [{ id := bobOwn, person := 2, weight := 1 }], T := 1 }

def remAliceCore : Act :=
  { id := remAliceActId, sender := { who := .person 2, verifier := 1 }, place := .fixed
    stamp := { base := 1, time := 20 }
    standsOn := [os2Id]
    ends := [aliceOwn]
    starts := [{
      id := ⟨remAliceActId, 0⟩, kind := .ownerState, holder := .person 2,
      slot := some (0, 0), replaces := some os2Id,
      payload := .body (.owners osAfterRem)
    }] }

def voiceRemId : ActId := .picked (.person 2) P 25
def recBobVoiceRem : LRecord :=
  { job := 5, op := .none
    stamps := { actId := voiceRemId, doorTime := 19, signedIn := bobSign }
    reading := { epoch := 0, policy := polThree }
    act := {
      id := voiceRemId, sender := { who := .person 2, verifier := 1 }, place := .fixed
      standsOn := [bobOwn]
      starts := [{
        id := ⟨voiceRemId, 0⟩, kind := .voice, holder := .person 2,
        hangs := true, src := some bobOwn,
        payload := .names (contentOf (Table.v5.idsOf remAliceCore)) (some os2Id)
      }]
    } }

def recBobRemoveAliceAt20 : LRecord :=
  { job := 6, op := .none
    stamps := { actId := remAliceActId, doorTime := 20, signedIn := bobSign }
    reading := { epoch := 0, policy := polThree }
    act := { remAliceCore with standsOn := [os2Id, ⟨voiceRemId, 0⟩] } }

theorem law21_maker_grant_fails_to_stop_silence_clock :
    -- Alice's maker-grant act at t = 8 IS taken:
    llChallenged.answer Table.v5 recAliceGiveMakerAt8 = .core (.judged .taken) ∧
    -- Yet Bob's removal of Alice by silence at t = 20 is ALSO taken!
    ((llChallenged.run Table.v5 [recAliceGiveMakerAt8, recBobVoiceRem]).answer
      Table.v5 recBobRemoveAliceAt20) = .core (.judged .taken) ∧
    -- By contrast, if Alice's act at t = 8 sits on `Place.fixed`, Bob's removal is refused:
    ((llChallenged.run Table.v5 [recAliceHereAt8, recBobVoiceRem]).answer
      Table.v5 recBobRemoveAliceAt20) = .core (.judged (.refused .backed)) := by
  decide

end Lanes.SBreak2.B06
