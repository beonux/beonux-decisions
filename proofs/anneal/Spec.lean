-- SPDX-License-Identifier: MIT OR Apache-2.0

module
prelude
public import Trusted.MirSemantics

@[expose] public section

namespace Spec

open Trusted.MirAst Trusted.MirSemantics

/-- A `u32` argument holding `n`. -/
def u32Arg (n : Nat) : Val := .scalar ⟨.i32, false, BitVec.ofNat 128 n⟩

/-- A `u128` argument or result holding `n`. -/
def u128Num (n : Nat) : Val := .scalar ⟨.i128, false, BitVec.ofNat 128 n⟩

/-- A `bool` argument or result. -/
def boolVal (b : Bool) : Val := .bool b

/-- `id` is the number Anneal gave the function called `name`. Anneal writes
`rust-path-v1::` before each name. -/
def Named (program : Program) (name : String) (id : Nat) : Prop :=
  ∃ body, Trusted.MirSemantics.getElem? program.bodies id = some body ∧
    body.identity = name

/-- Given `args`, function `id` returns `result`. -/
def Returns (program : Program) (id : Nat) (args : List Val) (result : Val) : Prop :=
  Behavior (entryProgForBody program id) { args := args }
    (.returned ⟨result, ⟨[]⟩⟩)

/-! ## `version_rank` -/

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

/-- Every version has a rank that fits in a `u128`, and ranks are ordered
exactly as versions are. -/
def keepsOrder (program : Program) : Prop :=
  ∃ id, Named program "rust-path-v1::version_rank" id ∧
  ∃ rank : Version → Nat,
    (∀ v, v.Fits → rank v < Nat.pow 2 128 ∧
      Returns program id
        [u32Arg v.major, u32Arg v.minor, u32Arg v.patch, u32Arg v.build]
        (u128Num (rank v))) ∧
    (∀ a b, a.Fits → b.Fits → (rank a < rank b ↔ Older a b))

/-! ## `is_fallback` -/

/-- One copy of the system: the rank of its version, and whether it is good. -/
structure Copy where
  rank : Nat
  good : Bool

/-- A rollback may start this copy: it is good, and older than the running
system. -/
def Usable (running : Nat) (copy : Copy) : Prop :=
  copy.good = true ∧ copy.rank < running

/-- The answer is yes exactly when the candidate is usable and the other copy
is not a newer usable one. -/
def choosesFallback (program : Program) : Prop :=
  ∃ id, Named program "rust-path-v1::is_fallback" id ∧
  ∀ (running : Nat) (candidate other : Copy),
    running < Nat.pow 2 128 → candidate.rank < Nat.pow 2 128 →
    other.rank < Nat.pow 2 128 →
    ∃ answer : Bool,
      Returns program id
        [u128Num running, u128Num candidate.rank, boolVal candidate.good,
          u128Num other.rank, boolVal other.good]
        (boolVal answer) ∧
      (answer = true ↔ Usable running candidate ∧
        ¬ (Usable running other ∧ candidate.rank < other.rank))

/-! ## `has_passed_trial` -/

/-- What is known about a system that has just started. -/
structure Trial where
  failuresKnown : Bool
  failedServices : Nat
  loginRunning : Bool
  loginSeconds : Nat

/-- Every number fits in a `u32`. -/
def Trial.Fits (t : Trial) : Prop :=
  t.failedServices < 4294967296 ∧ t.loginSeconds < 4294967296

/-- The answer is yes exactly when the failed services are known to be none,
and the login screen has been running for at least 10 seconds. -/
def judgesTrial (program : Program) : Prop :=
  ∃ id, Named program "rust-path-v1::has_passed_trial" id ∧
  ∀ t : Trial, t.Fits →
    ∃ answer : Bool,
      Returns program id
        [boolVal t.failuresKnown, u32Arg t.failedServices,
          boolVal t.loginRunning, u32Arg t.loginSeconds]
        (boolVal answer) ∧
      (answer = true ↔
        t.failuresKnown = true ∧ t.failedServices = 0 ∧
          t.loginRunning = true ∧ 10 ≤ t.loginSeconds)

/-! ## The whole crate -/

/-- What Anneal must establish. Nothing is asked of callers. -/
def specs : Specs :=
  ⟨fun _ _ => True, fun program =>
    keepsOrder program ∧ choosesFallback program ∧ judgesTrial program⟩

end Spec

end
