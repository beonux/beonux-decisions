-- SPDX-License-Identifier: MIT OR Apache-2.0

module
prelude
public import Trusted.MirSemantics

@[expose] public section

namespace Spec

open Trusted.MirAst Trusted.MirSemantics

/-- A `u32` argument holding `n`. -/
def u32Arg (n : Nat) : Val := .scalar ⟨.i32, false, BitVec.ofNat 128 n⟩

/-- A `u64` argument holding `n`. -/
def u64Arg (n : Nat) : Val := .scalar ⟨.i64, false, BitVec.ofNat 128 n⟩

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

/-! ## `may_erase` -/

/-- What is known about a disk. -/
structure Disk where
  whole : Bool
  readOnly : Bool
  inUse : Bool
  bytes : Nat

/-- The answer is yes exactly when it is a whole disk that can be written, that
nothing uses, and that is large enough. -/
def protectsDisks (program : Program) : Prop :=
  ∃ id, Named program "rust-path-v1::may_erase" id ∧
  ∀ (d : Disk) (needed : Nat),
    d.bytes < 18446744073709551616 → needed < 18446744073709551616 →
    ∃ answer : Bool,
      Returns program id
        [boolVal d.whole, boolVal d.readOnly, boolVal d.inUse, u64Arg d.bytes,
          u64Arg needed]
        (boolVal answer) ∧
      (answer = true ↔
        d.whole = true ∧ d.readOnly = false ∧ d.inUse = false ∧ needed ≤ d.bytes)

/-! ## `is_signed_image` -/

/-- A SHA-256 checksum: its first and its last 128 bits. -/
structure Checksum where
  first : Nat
  last : Nat

/-- Both halves fit in a `u128`. -/
def Checksum.Fits (c : Checksum) : Prop :=
  c.first < Nat.pow 2 128 ∧ c.last < Nat.pow 2 128

/-- The answer is yes exactly when the signature is good, one image fits, and
the two checksums are equal. -/
def acceptsSignedImage (program : Program) : Prop :=
  ∃ id, Named program "rust-path-v1::is_signed_image" id ∧
  ∀ (signatureGood : Bool) (entries : Nat) (listed found : Checksum),
    entries < 4294967296 → listed.Fits → found.Fits →
    ∃ answer : Bool,
      Returns program id
        [boolVal signatureGood, u32Arg entries, u128Num listed.first,
          u128Num listed.last, u128Num found.first, u128Num found.last]
        (boolVal answer) ∧
      (answer = true ↔ signatureGood = true ∧ entries = 1 ∧ listed = found)

/-! ## `may_read` -/

/-- The answer is yes exactly when the permissions are known, reading is
allowed, the file is inside the chosen folder, and nothing keeps it out. -/
def guardsFiles (program : Program) : Prop :=
  ∃ id, Named program "rust-path-v1::may_read" id ∧
  ∀ policyRead allowed inside leftOut : Bool,
    ∃ answer : Bool,
      Returns program id
        [boolVal policyRead, boolVal allowed, boolVal inside, boolVal leftOut]
        (boolVal answer) ∧
      (answer = true ↔
        policyRead = true ∧ allowed = true ∧ inside = true ∧ leftOut = false)

/-! ## `may_offer` -/

/-- The answer is yes exactly when the candidate is newer than the running
version, and is not a version that is known to have failed. -/
def offersOnce (program : Program) : Prop :=
  ∃ id, Named program "rust-path-v1::may_offer" id ∧
  ∀ (running candidate : Nat) (failureKnown : Bool) (failed : Nat),
    running < Nat.pow 2 128 → candidate < Nat.pow 2 128 →
    failed < Nat.pow 2 128 →
    ∃ answer : Bool,
      Returns program id
        [u128Num running, u128Num candidate, boolVal failureKnown,
          u128Num failed]
        (boolVal answer) ∧
      (answer = true ↔ running < candidate ∧
        ¬ (failureKnown = true ∧ candidate = failed))

/-! ## The whole crate -/

/-- What Anneal must establish. Nothing is asked of callers. -/
def specs : Specs :=
  ⟨fun _ _ => True, fun program =>
    keepsOrder program ∧ choosesFallback program ∧ judgesTrial program ∧
      protectsDisks program ∧ acceptsSignedImage program ∧ guardsFiles program ∧
      offersOnce program⟩

end Spec

end
