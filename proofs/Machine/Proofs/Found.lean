import Machine.Pairs

/-!
# Three holes, before and after the mend

Found on 15 December 2026 while items 1 to 8 were proved, and mended the same
day. In each a law that is clear did not hold on `Table.machine`. The histories
are those of `Machine/Pairs.lean`, item 9, run here by the kernel: first on the
table as the core had it, then on the table as it is.
-/

namespace Machine.Proofs
open Machine Machine.Pairs

/-- Laws 7, 17, 32. B's revoked key, on a voice sent to an unused part, was
counted for a close. The voice is now refused in the code's name. -/
theorem aVoiceCouldLeaveTheFixedPath :
    (run old bKey lane3s ([nowHere, atUnusedPart signedVoice] ++ closeWithB)).verdicts =
      [.taken, .taken, .taken, .taken] ∧
    (run .machine bKey lane3s ([nowHere, atUnusedPart signedVoice] ++ closeWithB)).verdicts =
      [.taken, .refused .code, .taken, .refused .live] := by
  decide +kernel

/-- Laws 7, 21. Two challenges sent to an unused part let A remove B and C at
once. They are now refused, and the lane keeps its three owners. -/
theorem aChallengeCouldLeaveTheFixedPath :
    (ownerState (run old b0 lane3t (removeAtOnce atUnusedPart)).state.started).map
      (fun x => x.2.seats.map (·.person)) = some [1] ∧
    (ownerState (run .machine b0 lane3t (removeAtOnce atUnusedPart)).state.started).map
      (fun x => x.2.seats.map (·.person)) = some [1, 2, 3] := by
  decide +kernel

/-- Laws 17, 18. A second owner state in one act set T to 0, and D, who owns
nothing, closed the lane with no voice. The act is now refused. -/
theorem aSecondOwnerStateWasNotChecked :
    (run old b0 lane3 hZero).verdicts = [.taken, .taken, .taken, .taken] ∧
    (run .machine b0 lane3 hZero).verdicts =
      [.taken, .taken, .refused .code, .refused .live] := by
  decide +kernel

end Machine.Proofs
