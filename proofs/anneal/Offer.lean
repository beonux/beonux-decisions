-- SPDX-License-Identifier: MIT OR Apache-2.0

module
prelude
public import Expected
import Common
import Anneal.MirWp
import Anneal.MirSymExec
import Init.Data.Nat.Bitwise.Lemmas
import Init.Data.BitVec.Bootstrap
import Init.Data.BitVec.Lemmas
import Init.Omega
import Init.Tactics

namespace Offer

open Trusted.MirAst Trusted.MirSemantics
open Anneal.MirWp Anneal.MirTotal Anneal.MirSymExec Spec Common

noncomputable abbrev compiled : Body := Captured.body_6

/-! ## What the compiled function computes -/

noncomputable def rank (i : Nat) : SymScalar := .var i .i128 false

/-- `(running < candidate) & !(failure_known & (candidate == failed))` -/
noncomputable def answerSym : SymBool :=
  .bin .bitAnd (.cmp .lt (rank 0) (rank 1))
    (.not (.bin .bitAnd (.var 2) (.cmp .eq (rank 1) (rank 3))))

noncomputable def args : List SymVal :=
  [.scalar (rank 0), .scalar (rank 1), .bool (.var 2), .scalar (rank 3)]

theorem run :
    symRunSteps compiled 80 (symEntry compiled args) = .ret (.bool answerSym) := rfl

/-! ## What that expression is worth -/

theorem rank_eval {env : SymEnv} {i n : Nat} (he : env i = u128Num n)
    (h : n < 2 ^ 128) :
    (rank i).eval env = ⟨.i128, false, BitVec.ofNat 128 n⟩ := by
  have := symScalar_var_eval (env := env) (id := i) (w := .i128) (s := false)
    (by rw [he]; exact u128_ok h)
  rw [he] at this
  exact Val.scalar.inj this

theorem less_eval {env : SymEnv} {x y : SymScalar} {m n : Nat}
    (hx : x.eval env = ⟨.i128, false, BitVec.ofNat 128 m⟩)
    (hy : y.eval env = ⟨.i128, false, BitVec.ofNat 128 n⟩)
    (hm : m < 2 ^ 128) (hn : n < 2 ^ 128) :
    (SymBool.cmp .lt x y).eval env = decide (m < n) := by
  have dm : decodeScalar ⟨.i128, false, BitVec.ofNat 128 m⟩ = Int.ofNat m := by
    rw [decodeScalar_unsigned_of_lt (by rw [toNat_small hm]; exact hm), toNat_small hm]
  have dn : decodeScalar ⟨.i128, false, BitVec.ofNat 128 n⟩ = Int.ofNat n := by
    rw [decodeScalar_unsigned_of_lt (by rw [toNat_small hn]; exact hn), toNat_small hn]
  rw [SymBool.eval, hx, hy, evalBinOpComp_eq, (evalBinOp_cmp_eq _ _ _ _).2.2.1, dm, dn]
  exact decide_eq_decide.mpr Int.ofNat_lt

theorem equal_eval {env : SymEnv} {x y : SymScalar} {m n : Nat}
    (hx : x.eval env = ⟨.i128, false, BitVec.ofNat 128 m⟩)
    (hy : y.eval env = ⟨.i128, false, BitVec.ofNat 128 n⟩)
    (hm : m < 2 ^ 128) (hn : n < 2 ^ 128) :
    (SymBool.cmp .eq x y).eval env = decide (m = n) := by
  have dm : decodeScalar ⟨.i128, false, BitVec.ofNat 128 m⟩ = Int.ofNat m := by
    rw [decodeScalar_unsigned_of_lt (by rw [toNat_small hm]; exact hm), toNat_small hm]
  have dn : decodeScalar ⟨.i128, false, BitVec.ofNat 128 n⟩ = Int.ofNat n := by
    rw [decodeScalar_unsigned_of_lt (by rw [toNat_small hn]; exact hn), toNat_small hn]
  rw [SymBool.eval, hx, hy, evalBinOpComp_eq, (evalBinOp_cmp_eq _ _ _ _).1, dm, dn]
  exact decide_eq_decide.mpr Int.ofNat_inj

/-! ## The claims -/

noncomputable def envOf (running candidate : Nat) (known : Bool) (failed : Nat) :
    SymEnv := fun i =>
  match i with
  | 0 => u128Num running
  | 1 => u128Num candidate
  | 2 => boolVal known
  | _ => u128Num failed

def answer (running candidate : Nat) (known : Bool) (failed : Nat) : Bool :=
  decide (running < candidate) && !(known && decide (candidate = failed))

theorem answer_eval {r c f : Nat} (k : Bool) (hr : r < 2 ^ 128) (hc : c < 2 ^ 128)
    (hf : f < 2 ^ 128) :
    answerSym.eval (envOf r c k f) = answer r c k f := by
  have e0 := rank_eval (env := envOf r c k f) (i := 0) (n := r) rfl hr
  have e1 := rank_eval (env := envOf r c k f) (i := 1) (n := c) rfl hc
  have e3 := rank_eval (env := envOf r c k f) (i := 3) (n := f) rfl hf
  have g2 : (SymBool.var 2).eval (envOf r c k f) = k := rfl
  rw [answerSym, and_eval, not_eval, and_eval, g2, less_eval e0 e1 hr hc,
    equal_eval e1 e3 hc hf]
  rfl

theorem args_eval {r c f : Nat} (k : Bool) (hr : r < 2 ^ 128) (hc : c < 2 ^ 128)
    (hf : f < 2 ^ 128) :
    args.map (SymVal.eval (envOf r c k f)) =
      [u128Num r, u128Num c, boolVal k, u128Num f] := by
  dsimp only [args, List.map, SymVal.eval]
  rw [rank_eval (env := envOf r c k f) (i := 0) (n := r) rfl hr,
    rank_eval (env := envOf r c k f) (i := 1) (n := c) rfl hc,
    rank_eval (env := envOf r c k f) (i := 3) (n := f) rfl hf]
  rfl

public theorem offers_once : offersOnce Captured.program := by
  refine ⟨6, ⟨compiled, rfl, by decide⟩, fun r c k f hr hc hf =>
    ⟨answer r c k f, ?_, ?_⟩⟩
  · have e := args_eval k hr hc hf
    have ok : ValidEntryArgs compiled (args.map (SymVal.eval (envOf r c k f))) := by
      rw [e]
      exact checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u128_ok hr,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u128_ok hc,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u128_ok hf, rfl⟩⟩⟩⟩
    have t := (symRunSteps_entry_behavior (p := Captured.program) (defId := 6)
      rfl rfl (envOf r c k f) ok run).2.2.1
    rw [e] at t
    have o : (SymVal.bool answerSym).eval (envOf r c k f) =
        boolVal (answer r c k f) := congrArg Val.bool (answer_eval k hr hc hf)
    rw [o] at t
    exact t
  · unfold answer
    cases k <;> simp

/-- No input makes the function panic, overflow or run for ever. -/
public theorem always_safe :
    BodyVerified Captured.program 6 Captured.body_6 (fun _ => True) := by
  refine symRun_bodyVerified rfl rfl (symRunSteps_ret_symRun run) ?_
  intro xs valid _
  obtain ⟨a, _, rfl, ha, r⟩ := checkArgsMatch_cons_iff.mp valid
  obtain ⟨b, _, rfl, hb, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨c, _, rfl, hc, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨d, _, rfl, hd, r⟩ := checkArgsMatch_cons_iff.mp r
  cases checkArgsMatch_nil_iff.mp r
  obtain ⟨c, rfl⟩ := checkVal_bool_iff.mp hc
  let env : SymEnv := fun i =>
    match i with | 0 => a | 1 => b | 2 => .bool c | _ => d
  refine ⟨env, ?_⟩
  dsimp only [args, List.map, SymVal.eval, rank]
  rw [symScalar_var_eval (env := env) (id := 0) ha,
    symScalar_var_eval (env := env) (id := 1) hb,
    symScalar_var_eval (env := env) (id := 3) hd]
  rfl

end Offer
