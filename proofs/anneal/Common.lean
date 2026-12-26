-- SPDX-License-Identifier: MIT OR Apache-2.0

module
prelude
public import Expected
public import Anneal.MirWp
import Init.Data.BitVec.Bootstrap
import Init.Data.BitVec.Lemmas
import Init.Tactics

/-! Facts about numbers that both proofs use. -/

@[expose] public section

namespace Common

open Trusted.MirAst Trusted.MirSemantics
open Anneal.MirWp Spec

theorem toNat_small {n : Nat} (h : n < 2 ^ 128) :
    (BitVec.ofNat 128 n).toNat = n := by
  rw [BitVec.toNat_ofNat]; exact Nat.mod_eq_of_lt h

theorem u32_ok {n : Nat} (h : n < 4294967296) :
    checkVal (u32Arg n) (.int .i32 false) = true :=
  checkVal_int_iff.mpr ⟨_, rfl, truncateBits_of_toNat_lt (by
    rw [toNat_small (Nat.lt_trans h (by decide))]; exact h)⟩

theorem u128_ok {n : Nat} (h : n < 2 ^ 128) :
    checkVal (u128Num n) (.int .i128 false) = true :=
  checkVal_int_iff.mpr ⟨_, rfl, truncateBits_of_toNat_lt (by
    rw [toNat_small h]; exact h)⟩

end Common

end
