-- SPDX-License-Identifier: MIT OR Apache-2.0

module
prelude
public import Expected
import Anneal.MirWp
import Anneal.MirSymExec
import Init.Data.Nat.Bitwise.Lemmas
import Init.Data.BitVec.Bootstrap
import Init.Data.BitVec.Lemmas
import Init.Omega
import Init.Tactics

namespace Proof

open Trusted.MirAst Trusted.MirSemantics
open Anneal.MirWp Anneal.MirTotal Anneal.MirSymExec Spec

/-! ## What the compiled function computes -/

/-- `hi << 32 | lo as u128` -/
noncomputable def joinSym (hi lo : SymScalar) : SymScalar :=
  .binOp .bitOr (.shift .shl hi (.lit ⟨.i32, true, BitVec.ofNat 128 32⟩))
    (.cast .i128 false lo)

noncomputable def arg (i : Nat) : SymScalar := .var i .i32 false

noncomputable def args : List SymVal :=
  [.scalar (arg 0), .scalar (arg 1), .scalar (arg 2), .scalar (arg 3)]

noncomputable def rankSym : SymScalar :=
  joinSym (joinSym (joinSym (.cast .i128 false (arg 0)) (arg 1)) (arg 2)) (arg 3)

theorem run :
    symRunSteps Captured.body_0 60 (symEntry Captured.body_0 args) =
      .ret (.scalar rankSym) := rfl

/-! ## What that expression is worth -/

theorem toNat_small {n : Nat} (h : n < 2 ^ 128) :
    (BitVec.ofNat 128 n).toNat = n := by
  rw [BitVec.toNat_ofNat]; exact Nat.mod_eq_of_lt h

theorem cast_eval {env : SymEnv} {x : SymScalar} {n : Nat}
    (hx : x.eval env = ⟨.i32, false, BitVec.ofNat 128 n⟩) (hn : n < 4294967296) :
    (SymScalar.cast .i128 false x).eval env = ⟨.i128, false, BitVec.ofNat 128 n⟩ := by
  dsimp only [SymScalar.eval]
  rw [hx, evalIntToIntCastComp_eq, evalIntToIntCast_unsigned,
    toNat_small (Nat.lt_trans hn (by decide))]
  dsimp only
  have h1 : Nat.mod n (intWidthModulus .i32) = n := Nat.mod_eq_of_lt hn
  have h2 : Nat.mod n (intWidthModulus .i128) = n :=
    Nat.mod_eq_of_lt (Nat.lt_trans hn (by decide))
  rw [h1, h2]

theorem join_eval {env : SymEnv} {hi lo : SymScalar} {h l : Nat}
    (hh : hi.eval env = ⟨.i128, false, BitVec.ofNat 128 h⟩)
    (hl : lo.eval env = ⟨.i32, false, BitVec.ofNat 128 l⟩)
    (hb : h < 2 ^ 96) (lb : l < 4294967296) :
    (joinSym hi lo).eval env =
      ⟨.i128, false, BitVec.ofNat 128 (h * 4294967296 + l)⟩ := by
  have hc := cast_eval hl lb
  have h128 : h < 2 ^ 128 := Nat.lt_trans hb (by decide)
  have hj : h * 4294967296 + l < 2 ^ 128 := by
    have top : (h + 1) * 4294967296 ≤ 2 ^ 96 * 4294967296 := Nat.mul_le_mul_right _ hb
    have e : (2 : Nat) ^ 96 * 4294967296 = 2 ^ 128 := by decide
    rw [e, Nat.succ_mul] at top
    exact Nat.lt_of_lt_of_le (Nat.add_lt_add_left lb _) top
  have hs : h * 4294967296 < 2 ^ 128 := Nat.lt_of_le_of_lt (Nat.le_add_right _ l) hj
  have shifted : (SymScalar.shift .shl hi
      (.lit ⟨.i32, true, BitVec.ofNat 128 32⟩)).eval env =
      ⟨.i128, false, BitVec.ofNat 128 (h * 4294967296)⟩ := by
    have lit : (SymScalar.lit ⟨.i32, true, BitVec.ofNat 128 32⟩).eval env =
        ⟨.i32, true, BitVec.ofNat 128 32⟩ := symScalar_lit_eval rfl
    rw [SymScalar.eval, lit, hh, evalBinOpComp_eq,
      evalBinOp_shl_unsigned_signed_rhs_eq .i128 .i32
        (by rw [toNat_small h128]; exact h128) (by decide),
      toNat_small h128]
    have e : Nat.shiftLeft h
        (Nat.mod (BitVec.ofNat 128 32).toNat IntWidth.i128.bitWidth) =
        h * 4294967296 := Nat.shiftLeft_eq h 32
    rw [e]
    have m : Nat.mod (h * 4294967296) (intWidthModulus .i128) = h * 4294967296 :=
      Nat.mod_eq_of_lt hs
    rw [m]
  have joined : Nat.lor (h * 4294967296) l = h * 4294967296 + l := by
    have := Nat.shiftLeft_add_eq_or_of_lt (i := 32) (b := l) lb h
    rw [Nat.shiftLeft_eq] at this
    exact this.symm
  have l128 : l < 2 ^ 128 := Nat.lt_trans lb (by decide)
  rw [joinSym, SymScalar.eval, shifted, hc, evalBinOpComp_eq,
    evalBinOp_bitOr_eq .i128 false _ _
      (by rw [toNat_small hs]; exact hs) (by rw [toNat_small l128]; exact l128),
    toNat_small hs, toNat_small l128, joined,
    truncateBits_of_toNat_lt (by rw [toNat_small hj]; exact hj)]

/-! ## The claims -/

/-- The position of a version among all versions. -/
def rank (v : Version) : Nat :=
  ((v.major * 4294967296 + v.minor) * 4294967296 + v.patch) * 4294967296 + v.build

noncomputable def envOf (v : Version) : SymEnv := fun i =>
  match i with
  | 0 => u32Arg v.major
  | 1 => u32Arg v.minor
  | 2 => u32Arg v.patch
  | _ => u32Arg v.build

theorem u32_ok {n : Nat} (h : n < 4294967296) :
    checkVal (u32Arg n) (.int .i32 false) = true :=
  checkVal_int_iff.mpr ⟨_, rfl, truncateBits_of_toNat_lt (by
    rw [toNat_small (Nat.lt_trans h (by decide))]; exact h)⟩

theorem arg_eval {env : SymEnv} {i n : Nat} (he : env i = u32Arg n)
    (h : n < 4294967296) :
    (arg i).eval env = ⟨.i32, false, BitVec.ofNat 128 n⟩ := by
  have := symScalar_var_eval (env := env) (id := i) (w := .i32) (s := false)
    (by rw [he]; exact u32_ok h)
  rw [he] at this
  exact Val.scalar.inj this

theorem rank_eval (v : Version) (h : v.Fits) :
    rankSym.eval (envOf v) = ⟨.i128, false, BitVec.ofNat 128 (rank v)⟩ := by
  obtain ⟨h0, h1, h2, h3⟩ := h
  have a0 := cast_eval (arg_eval (env := envOf v) (i := 0) rfl h0) h0
  have a1 := join_eval a0 (arg_eval (i := 1) rfl h1) (by omega) h1
  have a2 := join_eval a1 (arg_eval (i := 2) rfl h2) (by omega) h2
  exact join_eval a2 (arg_eval (i := 3) rfl h3) (by omega) h3

theorem args_eval (v : Version) (h : v.Fits) :
    args.map (SymVal.eval (envOf v)) =
      [u32Arg v.major, u32Arg v.minor, u32Arg v.patch, u32Arg v.build] := by
  obtain ⟨h0, h1, h2, h3⟩ := h
  dsimp only [args, List.map, SymVal.eval]
  rw [arg_eval (env := envOf v) (i := 0) (n := v.major) rfl h0,
    arg_eval (env := envOf v) (i := 1) (n := v.minor) rfl h1,
    arg_eval (env := envOf v) (i := 2) (n := v.patch) rfl h2,
    arg_eval (env := envOf v) (i := 3) (n := v.build) rfl h3]
  rfl

theorem returns_rank (v : Version) (h : v.Fits) : Ranks Captured.program v (rank v) := by
  have e := args_eval v h
  have ok : ValidEntryArgs Captured.body_0 (args.map (SymVal.eval (envOf v))) := by
    rw [e]
    exact checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u32_ok h.1,
      checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u32_ok h.2.1,
      checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u32_ok h.2.2.1,
      checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u32_ok h.2.2.2, rfl⟩⟩⟩⟩
  have b := (symRunSteps_entry_behavior (p := Captured.program) (defId := 0)
    rfl rfl (envOf v) ok run).2.2.1
  rw [e] at b
  have o : (SymVal.scalar rankSym).eval (envOf v) = u128Result (rank v) :=
    congrArg Val.scalar (rank_eval v h)
  rw [o] at b
  exact b

theorem keeps_order : keepsOrder Captured.program := by
  refine ⟨rank, fun v h => ⟨?_, returns_rank v h⟩, fun a b ha hb => ?_⟩
  · obtain ⟨h0, h1, h2, h3⟩ := h
    have : Nat.pow 2 128 = 340282366920938463463374607431768211456 := by decide
    rw [this]; unfold rank; omega
  · obtain ⟨a0, a1, a2, a3⟩ := ha
    obtain ⟨b0, b1, b2, b3⟩ := hb
    unfold rank Older; omega

/-- No input makes the function panic, overflow or run for ever. -/
theorem always_safe :
    BodyVerified Captured.program 0 Captured.body_0 (fun _ => True) := by
  refine symRun_bodyVerified rfl rfl (symRunSteps_ret_symRun run) ?_
  intro xs valid _
  obtain ⟨a, _, rfl, ha, r⟩ := checkArgsMatch_cons_iff.mp valid
  obtain ⟨b, _, rfl, hb, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨c, _, rfl, hc, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨d, _, rfl, hd, r⟩ := checkArgsMatch_cons_iff.mp r
  cases checkArgsMatch_nil_iff.mp r
  let env : SymEnv := fun i => match i with | 0 => a | 1 => b | 2 => c | _ => d
  refine ⟨env, ?_⟩
  dsimp only [args, List.map, SymVal.eval, arg]
  rw [symScalar_var_eval (env := env) (id := 0) ha,
    symScalar_var_eval (env := env) (id := 1) hb,
    symScalar_var_eval (env := env) (id := 2) hc,
    symScalar_var_eval (env := env) (id := 3) hd]
  rfl

public theorem verify : Expected.claim := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, ?_, keeps_order⟩
  intro id body found
  cases id with
  | zero =>
    have same : Captured.body_0 = body := Option.some.inj found
    subst body
    exact always_safe
  | succ id => cases found

end Proof
