-- SPDX-License-Identifier: MIT OR Apache-2.0

module
prelude
public import Trusted.MirSemantics

@[expose] public section

namespace Spec

open Trusted.MirAst Trusted.MirSemantics

/-- A `u32` argument holding `n`. -/
def u32Arg (n : Nat) : Val := .scalar ⟨.i32, false, BitVec.ofNat 128 n⟩

/-- A `u128` result holding `n`. -/
def u128Result (n : Nat) : Val := .scalar ⟨.i128, false, BitVec.ofNat 128 n⟩

/-- The four numbers of a version. -/
structure Version where
  major : Nat
  minor : Nat
  patch : Nat
  build : Nat

/-- Every number fits in a `u32`. -/
def Version.Fits (v : Version) : Prop :=
  v.major < 4294967296 ∧ v.minor < 4294967296 ∧
    v.patch < 4294967296 ∧ v.build < 4294967296

/-- `a` is older than `b`: the first number that differs decides. -/
def Older (a b : Version) : Prop :=
  a.major < b.major ∨ (a.major = b.major ∧
    (a.minor < b.minor ∨ (a.minor = b.minor ∧
      (a.patch < b.patch ∨ (a.patch = b.patch ∧ a.build < b.build)))))

/-- `version_rank` returns `n` for `v`. -/
def Ranks (program : Program) (v : Version) (n : Nat) : Prop :=
  Behavior (entryProgForBody program 0)
    { args := [u32Arg v.major, u32Arg v.minor, u32Arg v.patch, u32Arg v.build] }
    (.returned ⟨u128Result n, ⟨[]⟩⟩)

/-- Every version has a rank that fits in a `u128`, and ranks are ordered
exactly as versions are. -/
def keepsOrder (program : Program) : Prop :=
  ∃ rank : Version → Nat,
    (∀ v, v.Fits → rank v < Nat.pow 2 128 ∧ Ranks program v (rank v)) ∧
    (∀ a b, a.Fits → b.Fits → (rank a < rank b ↔ Older a b))

/-- What Anneal must establish. Nothing is asked of callers. -/
def specs : Specs := ⟨fun _ _ => True, keepsOrder⟩

end Spec

end
