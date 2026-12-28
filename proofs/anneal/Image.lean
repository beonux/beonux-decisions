-- SPDX-License-Identifier: MIT OR Apache-2.0

module
prelude
public import Expected
import Common
import Anneal.MirWp
import Anneal.MirSymExec
import Init.Data.BitVec.Bootstrap
import Init.Data.BitVec.Lemmas
import Init.Omega
import Init.Tactics

namespace Image

open Trusted.MirAst Trusted.MirSemantics
open Anneal.MirWp Anneal.MirTotal Anneal.MirSymExec Spec Common

noncomputable abbrev compiled : Body := Captured.body_4

/-! ## What the compiled function computes -/

noncomputable def count (i : Nat) : SymScalar := .var i .i32 false

noncomputable def half (i : Nat) : SymScalar := .var i .i128 false

noncomputable def one : SymScalar := .lit ⟨.i32, false, BitVec.ofNat 128 1⟩

/-- `signature_good & (entries == 1) & (first == first) & (last == last)` -/
noncomputable def answerSym : SymBool :=
  .bin .bitAnd
    (.bin .bitAnd
      (.bin .bitAnd (.var 0) (.cmp .eq (count 1) one))
      (.cmp .eq (half 2) (half 4)))
    (.cmp .eq (half 3) (half 5))

noncomputable def args : List SymVal :=
  [.bool (.var 0), .scalar (count 1), .scalar (half 2), .scalar (half 3),
    .scalar (half 4), .scalar (half 5)]

theorem run :
    symRunSteps compiled 120 (symEntry compiled args) = .ret (.bool answerSym) := rfl

/-! ## What that expression is worth -/

theorem count_eval {env : SymEnv} {i n : Nat} (he : env i = u32Arg n)
    (h : n < 4294967296) :
    (count i).eval env = ⟨.i32, false, BitVec.ofNat 128 n⟩ := by
  have := symScalar_var_eval (env := env) (id := i) (w := .i32) (s := false)
    (by rw [he]; exact u32_ok h)
  rw [he] at this
  exact Val.scalar.inj this

theorem half_eval {env : SymEnv} {i n : Nat} (he : env i = u128Num n)
    (h : n < 2 ^ 128) :
    (half i).eval env = ⟨.i128, false, BitVec.ofNat 128 n⟩ := by
  have := symScalar_var_eval (env := env) (id := i) (w := .i128) (s := false)
    (by rw [he]; exact u128_ok h)
  rw [he] at this
  exact Val.scalar.inj this

theorem decode32 {n : Nat} (h : n < 4294967296) :
    decodeScalar ⟨.i32, false, BitVec.ofNat 128 n⟩ = Int.ofNat n := by
  have small : (BitVec.ofNat 128 n).toNat = n := toNat_small (by omega)
  rw [decodeScalar_unsigned_of_lt (by rw [small]; exact h), small]

theorem decode128 {n : Nat} (h : n < 2 ^ 128) :
    decodeScalar ⟨.i128, false, BitVec.ofNat 128 n⟩ = Int.ofNat n := by
  rw [decodeScalar_unsigned_of_lt (by rw [toNat_small h]; exact h), toNat_small h]

theorem is_one {env : SymEnv} {x : SymScalar} {n : Nat}
    (hx : x.eval env = ⟨.i32, false, BitVec.ofNat 128 n⟩) (h : n < 4294967296) :
    (SymBool.cmp .eq x one).eval env = decide (n = 1) := by
  have hl : one.eval env = ⟨.i32, false, BitVec.ofNat 128 1⟩ := rfl
  rw [SymBool.eval, hx, hl, evalBinOpComp_eq, (evalBinOp_cmp_eq _ _ _ _).1,
    decode32 h, decode32 (by omega)]
  exact decide_eq_decide.mpr Int.ofNat_inj

theorem same {env : SymEnv} {x y : SymScalar} {m n : Nat}
    (hx : x.eval env = ⟨.i128, false, BitVec.ofNat 128 m⟩)
    (hy : y.eval env = ⟨.i128, false, BitVec.ofNat 128 n⟩)
    (hm : m < 2 ^ 128) (hn : n < 2 ^ 128) :
    (SymBool.cmp .eq x y).eval env = decide (m = n) := by
  rw [SymBool.eval, hx, hy, evalBinOpComp_eq, (evalBinOp_cmp_eq _ _ _ _).1,
    decode128 hm, decode128 hn]
  exact decide_eq_decide.mpr Int.ofNat_inj

/-! ## The claims -/

noncomputable def envOf (good : Bool) (entries : Nat) (l f : Checksum) : SymEnv := fun i =>
  match i with
  | 0 => boolVal good
  | 1 => u32Arg entries
  | 2 => u128Num l.first
  | 3 => u128Num l.last
  | 4 => u128Num f.first
  | _ => u128Num f.last

def answer (good : Bool) (entries : Nat) (l f : Checksum) : Bool :=
  ((good && decide (entries = 1)) && decide (l.first = f.first)) &&
    decide (l.last = f.last)

theorem answer_eval (good : Bool) (entries : Nat) (l f : Checksum)
    (he : entries < 4294967296) (hl : l.Fits) (hf : f.Fits) :
    answerSym.eval (envOf good entries l f) = answer good entries l f := by
  have e1 := count_eval (env := envOf good entries l f) (i := 1) (n := entries) rfl he
  have e2 := half_eval (env := envOf good entries l f) (i := 2) (n := l.first) rfl hl.1
  have e3 := half_eval (env := envOf good entries l f) (i := 3) (n := l.last) rfl hl.2
  have e4 := half_eval (env := envOf good entries l f) (i := 4) (n := f.first) rfl hf.1
  have e5 := half_eval (env := envOf good entries l f) (i := 5) (n := f.last) rfl hf.2
  have g0 : (SymBool.var 0).eval (envOf good entries l f) = good := rfl
  rw [answerSym, and_eval, and_eval, and_eval, g0, is_one e1 he,
    same e2 e4 hl.1 hf.1, same e3 e5 hl.2 hf.2]
  rfl

theorem args_eval (good : Bool) (entries : Nat) (l f : Checksum)
    (he : entries < 4294967296) (hl : l.Fits) (hf : f.Fits) :
    args.map (SymVal.eval (envOf good entries l f)) =
      [boolVal good, u32Arg entries, u128Num l.first, u128Num l.last,
        u128Num f.first, u128Num f.last] := by
  dsimp only [args, List.map, SymVal.eval]
  rw [count_eval (env := envOf good entries l f) (i := 1) (n := entries) rfl he,
    half_eval (env := envOf good entries l f) (i := 2) (n := l.first) rfl hl.1,
    half_eval (env := envOf good entries l f) (i := 3) (n := l.last) rfl hl.2,
    half_eval (env := envOf good entries l f) (i := 4) (n := f.first) rfl hf.1,
    half_eval (env := envOf good entries l f) (i := 5) (n := f.last) rfl hf.2]
  rfl

public theorem accepts_signed_image : acceptsSignedImage Captured.program := by
  refine ⟨4, ⟨compiled, rfl, by decide⟩, fun good entries l f he hl hf =>
    ⟨answer good entries l f, ?_, ?_⟩⟩
  · have e := args_eval good entries l f he hl hf
    have ok : ValidEntryArgs compiled
        (args.map (SymVal.eval (envOf good entries l f))) := by
      rw [e]
      exact checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u32_ok he,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u128_ok hl.1,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u128_ok hl.2,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u128_ok hf.1,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u128_ok hf.2,
        rfl⟩⟩⟩⟩⟩⟩
    have r := (symRunSteps_entry_behavior (p := Captured.program) (defId := 4)
      rfl rfl (envOf good entries l f) ok run).2.2.1
    rw [e] at r
    have o : (SymVal.bool answerSym).eval (envOf good entries l f) = boolVal (answer good entries l f) :=
      congrArg Val.bool (answer_eval good entries l f he hl hf)
    rw [o] at r
    exact r
  · obtain ⟨a, b⟩ := l
    obtain ⟨c, d⟩ := f
    unfold answer
    cases good <;> simp [and_assoc]

/-- No input makes the function panic, overflow or run for ever. -/
public theorem always_safe :
    BodyVerified Captured.program 4 Captured.body_4 (fun _ => True) := by
  refine symRun_bodyVerified rfl rfl (symRunSteps_ret_symRun run) ?_
  intro xs valid _
  obtain ⟨a, _, rfl, ha, r⟩ := checkArgsMatch_cons_iff.mp valid
  obtain ⟨b, _, rfl, hb, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨c, _, rfl, hc, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨d, _, rfl, hd, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨e, _, rfl, he, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨f, _, rfl, hf, r⟩ := checkArgsMatch_cons_iff.mp r
  cases checkArgsMatch_nil_iff.mp r
  obtain ⟨a, rfl⟩ := checkVal_bool_iff.mp ha
  let env : SymEnv := fun i =>
    match i with
    | 0 => .bool a | 1 => b | 2 => c | 3 => d | 4 => e | _ => f
  refine ⟨env, ?_⟩
  dsimp only [args, List.map, SymVal.eval, num, count, half]
  rw [symScalar_var_eval (env := env) (id := 1) hb,
    symScalar_var_eval (env := env) (id := 2) hc,
    symScalar_var_eval (env := env) (id := 3) hd,
    symScalar_var_eval (env := env) (id := 4) he,
    symScalar_var_eval (env := env) (id := 5) hf]
  rfl

end Image
