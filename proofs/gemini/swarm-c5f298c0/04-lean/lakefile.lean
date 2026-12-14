import Lake
open Lake DSL

package «SoftlandWaist» where
  leanOptions := #[
    ⟨`autoImplicit, false⟩,
    ⟨`relaxedAutoImplicit, false⟩
  ]

@[default_target]
lean_lib «Waist1»

@[default_target]
lean_lib «Waist2»

@[default_target]
lean_lib «RedTeam»
