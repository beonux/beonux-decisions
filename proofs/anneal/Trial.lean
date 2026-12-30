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

namespace Trial

open Trusted.MirAst Trusted.MirSemantics
open Anneal.MirWp Anneal.MirTotal Anneal.MirSymExec Spec Common

noncomputable abbrev compiled : Body := Captured.body_2

/-! ## What the compiled function computes -/

noncomputable def num (i : Nat) : SymScalar := .var i .i32 false

noncomputable def lit (n : Nat) : SymScalar := .lit ⟨.i32, false, BitVec.ofNat 128 n⟩

noncomputable def answerSym : SymBool :=
  .bin .bitAnd
    (.bin .bitAnd (.var 0) (.cmp .eq (num 1) (lit 0)))
    (.bin .bitAnd (.var 2) (.cmp .ge (num 3) (lit 10)))

noncomputable def args : List SymVal :=
  [.bool (.var 0), .scalar (num 1), .bool (.var 2), .scalar (num 3)]

theorem run :
    symRunSteps compiled 80 (symEntry compiled args) = .ret (.bool answerSym) := rfl

/-! ## What that expression is worth -/

theorem num_eval {env : SymEnv} {i n : Nat} (he : env i = u32Arg n)
    (h : n < 4294967296) :
    (num i).eval env = ⟨.i32, false, BitVec.ofNat 128 n⟩ := by
  have := symScalar_var_eval (env := env) (id := i) (w := .i32) (s := false)
    (by rw [he]; exact u32_ok h)
  rw [he] at this
  exact Val.scalar.inj this

theorem decode {n : Nat} (h : n < 4294967296) :
    decodeScalar ⟨.i32, false, BitVec.ofNat 128 n⟩ = Int.ofNat n := by
  have small : (BitVec.ofNat 128 n).toNat = n := toNat_small (by omega)
  rw [decodeScalar_unsigned_of_lt (by rw [small]; exact h), small]

theorem is_zero {env : SymEnv} {x : SymScalar} {n : Nat}
    (hx : x.eval env = ⟨.i32, false, BitVec.ofNat 128 n⟩) (h : n < 4294967296) :
    (SymBool.cmp .eq x (lit 0)).eval env = decide (n = 0) := by
  have hl : (lit 0).eval env = ⟨.i32, false, BitVec.ofNat 128 0⟩ := rfl
  rw [SymBool.eval, hx, hl, evalBinOpComp_eq, (evalBinOp_cmp_eq _ _ _ _).1,
    decode h, decode (by omega)]
  exact decide_eq_decide.mpr Int.ofNat_inj

theorem at_least_ten {env : SymEnv} {x : SymScalar} {n : Nat}
    (hx : x.eval env = ⟨.i32, false, BitVec.ofNat 128 n⟩) (h : n < 4294967296) :
    (SymBool.cmp .ge x (lit 10)).eval env = decide (10 ≤ n) := by
  have hl : (lit 10).eval env = ⟨.i32, false, BitVec.ofNat 128 10⟩ := rfl
  rw [SymBool.eval, hx, hl, evalBinOpComp_eq, (evalBinOp_cmp_eq _ _ _ _).2.2.2.2.2,
    decode h, decode (by omega)]
  exact decide_eq_decide.mpr Int.ofNat_le

/-! ## The claims -/

noncomputable def envOf (t : Spec.Trial) : SymEnv := fun i =>
  match i with
  | 0 => boolVal t.failuresKnown
  | 1 => u32Arg t.failedServices
  | 2 => boolVal t.loginRunning
  | _ => u32Arg t.loginSeconds

def answer (t : Spec.Trial) : Bool :=
  (t.failuresKnown && decide (t.failedServices = 0)) &&
    (t.loginRunning && decide (10 ≤ t.loginSeconds))

theorem answer_eval (t : Spec.Trial) (h : t.Fits) :
    answerSym.eval (envOf t) = answer t := by
  have e1 := num_eval (env := envOf t) (i := 1) (n := t.failedServices) rfl h.1
  have e3 := num_eval (env := envOf t) (i := 3) (n := t.loginSeconds) rfl h.2
  have g0 : (SymBool.var 0).eval (envOf t) = t.failuresKnown := rfl
  have g2 : (SymBool.var 2).eval (envOf t) = t.loginRunning := rfl
  rw [answerSym, and_eval, and_eval, and_eval, g0, g2, is_zero e1 h.1,
    at_least_ten e3 h.2]
  rfl

theorem args_eval (t : Spec.Trial) (h : t.Fits) :
    args.map (SymVal.eval (envOf t)) =
      [boolVal t.failuresKnown, u32Arg t.failedServices, boolVal t.loginRunning,
        u32Arg t.loginSeconds] := by
  dsimp only [args, List.map, SymVal.eval]
  rw [num_eval (env := envOf t) (i := 1) (n := t.failedServices) rfl h.1,
    num_eval (env := envOf t) (i := 3) (n := t.loginSeconds) rfl h.2]
  rfl

public theorem judges_trial : judgesTrial Captured.program := by
  refine ⟨2, ⟨compiled, rfl, by decide⟩, fun t h => ⟨answer t, ?_, ?_⟩⟩
  · have e := args_eval t h
    have ok : ValidEntryArgs compiled (args.map (SymVal.eval (envOf t))) := by
      rw [e]
      exact checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u32_ok h.1,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u32_ok h.2, rfl⟩⟩⟩⟩
    have r := (symRunSteps_entry_behavior (p := Captured.program) (defId := 2)
      rfl rfl (envOf t) ok run).2.2.1
    rw [e] at r
    have o : (SymVal.bool answerSym).eval (envOf t) = boolVal (answer t) :=
      congrArg Val.bool (answer_eval t h)
    rw [o] at r
    exact r
  · unfold answer
    cases t.failuresKnown <;> cases t.loginRunning <;> simp

/-- No input makes the function panic, overflow or run for ever. -/
public theorem always_safe :
    BodyVerified Captured.program 2 Captured.body_2 (fun _ => True) := by
  refine symRun_bodyVerified rfl rfl (symRunSteps_ret_symRun run) ?_
  intro xs valid _
  obtain ⟨a, _, rfl, ha, r⟩ := checkArgsMatch_cons_iff.mp valid
  obtain ⟨b, _, rfl, hb, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨c, _, rfl, hc, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨d, _, rfl, hd, r⟩ := checkArgsMatch_cons_iff.mp r
  cases checkArgsMatch_nil_iff.mp r
  obtain ⟨a, rfl⟩ := checkVal_bool_iff.mp ha
  obtain ⟨c, rfl⟩ := checkVal_bool_iff.mp hc
  let env : SymEnv := fun i =>
    match i with | 0 => .bool a | 1 => b | 2 => .bool c | _ => d
  refine ⟨env, ?_⟩
  dsimp only [args, List.map, SymVal.eval, num]
  rw [symScalar_var_eval (env := env) (id := 1) hb,
    symScalar_var_eval (env := env) (id := 3) hd]
  rfl

end Trial
