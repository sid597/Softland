import Lake
open Lake DSL

package «waist-overnight» where
  leanOptions := #[
    ⟨`autoImplicit, false⟩
  ]

@[default_target]
lean_lib WaistOvernight where
  globs := #[.andSubmodules `WaistOvernight]
