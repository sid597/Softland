/-
  SoftlandWaist.Waist2
  --------------------
  Umbrella module for Side B — Constructive Sufficiency of ALL EIGHT Day-1 Waist-2
  capabilities (`W2.1–W2.8`) expressed as concrete pure data and 15-node tagged-tree
  bundles on top of Waist 1 (`SoftlandWaist.Waist1.*`) with ZERO extra Clojure opcodes:

  - W2.1 (`SelfKnowledge.lean`): Queryable self-knowledge over `core.primitives` +
    `[in-type, out-type, tool-id]` catalog index + local override diff & pin drift +
    read-clearance soundness.
  - W2.2 (`Overlays.lean`): K-deep named-channel (`:head`/`:stable`/custom/digest)
    overlay resolver with `visited` set, hop fuel, `CycleDiagnostic`, and 3-state
    `Value | Hide | Inherit` (`Un-override`).
  - W2.3 (`CompilerAndBundles.lean`): Subset-Clojure -> 15-node tree compiler + O(AST)
    linear gate verification + two-layer salted commitment + mechanical `#softland/voucher`
    stripping + atomic transitive dependency re-anchoring surviving draft privatization.
  - W2.4 (`SignInAndQuorum.lean`): `:base` OIDC/Passkey verifier AST outputting ONLY
    `(verifierDigest, issuer, subject, ephemeralKey)` + personal-lane trust binding +
    `2k > n` majority quorum intersection + instant session kill on verifier revocation.
  - W2.5 (`AsksAndTriage.lean`): K-hop ask forwarding with visited-lane loop cut into
    write-without-see `:inbox` + single-use reply `#softland/voucher` (A5) + 3-bucket
    triage + honest Bucket-3 falsification by pure Waist-2 bundle + Edition-Announcement
    auto-wake.
  - W2.6 (`Watches.lean`): Reactive `"watch this state"` multi-agent pipelines under
    Waist-1 conserved `WakeToken`s, single-fire consumption, wakeup taint propagation,
    human non-taint, and S4 quiescence.
  - W2.7 (`LiveIndexes.lean`): Discourse-graph (`Question`/`Claim`/`Evidence`/`Source`
    & epistemic edges) incremental index fold into `[group-key, entry-key]` buckets +
    guarded `:fresh -> :stale` non-blocking theorem + K-way `Value | Hide | Inherit`
    proxy stream merge theorem.
  - W2.8 (`VouchersAndSeams.lean`): Attenuated `#softland/voucher` inside values (local
    target-line spend/expiry & acyclic A5) + forkable clearance-labeled sealed outside
    observations (deterministic offline draft replay) + Sibling Physical Seam safety.
-/

import SoftlandWaist.Waist2.SelfKnowledge
import SoftlandWaist.Waist2.Overlays
import SoftlandWaist.Waist2.CompilerAndBundles
import SoftlandWaist.Waist2.SignInAndQuorum
import SoftlandWaist.Waist2.AsksAndTriage
import SoftlandWaist.Waist2.Watches
import SoftlandWaist.Waist2.LiveIndexes
import SoftlandWaist.Waist2.VouchersAndSeams

namespace SoftlandWaist.Waist2

open SoftlandWaist.Waist1

/-- **Day-1 Side-B Constructive Sufficiency Witness (`W2.1–W2.8`):**
    All eight Day-1 Waist-2 concrete 15-node tagged-tree AST bundles statically pass
    Waist-1's O(AST) gate verifier `verifyAst` over the fixed 19-primitive `corePrimitives`
    table (zero extra Clojure opcodes required!). -/
theorem all_eight_waist2_ast_bundles_verify_on_waist1_floor :
    verifyAst corePrimitives .view      16 0 none false selfKnowledgeCombinedViewAst = true ∧
    verifyAst corePrimitives .view      16 0 none false overlayChainFoldAst          = true ∧
    verifyAst corePrimitives .tool      16 0 none false promotionSanitizerAst        = true ∧
    verifyAst corePrimitives .tool      16 0 none false oidcPasskeyVerifierAst       = true ∧
    verifyAst corePrimitives .tool      16 0 none false triageClassifyAst            = true ∧
    verifyAst corePrimitives .tool      16 0 none false watchReactionAst             = true ∧
    verifyAst corePrimitives .fold      16 0 none false discourseBatchFoldAst        = true ∧
    verifyAst corePrimitives .validator 16 0 none false replaySealedObsAst           = true := by
  decide

end SoftlandWaist.Waist2
