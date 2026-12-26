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

namespace Fallback

open Trusted.MirAst Trusted.MirSemantics
open Anneal.MirWp Anneal.MirTotal Anneal.MirSymExec Spec Common

noncomputable abbrev compiled : Body := Captured.body_1

/-! ## What the compiled function computes -/

noncomputable def num (i : Nat) : SymScalar := .var i .i128 false

/-- `good & (rank < running)` -/
noncomputable def usableSym (rank good : Nat) : SymBool :=
  .bin .bitAnd (.var good) (.cmp .lt (num rank) (num 0))

noncomputable def answerSym : SymBool :=
  .bin .bitAnd (usableSym 1 2)
    (.not (.bin .bitAnd (usableSym 3 4) (.cmp .lt (num 1) (num 3))))

noncomputable def args : List SymVal :=
  [.scalar (num 0), .scalar (num 1), .bool (.var 2), .scalar (num 3), .bool (.var 4)]

theorem run :
    symRunSteps compiled 80 (symEntry compiled args) = .ret (.bool answerSym) := rfl

/-! ## What that expression is worth -/

theorem num_eval {env : SymEnv} {i n : Nat} (he : env i = u128Num n)
    (h : n < 2 ^ 128) :
    (num i).eval env = ⟨.i128, false, BitVec.ofNat 128 n⟩ := by
  have := symScalar_var_eval (env := env) (id := i) (w := .i128) (s := false)
    (by rw [he]; exact u128_ok h)
  rw [he] at this
  exact Val.scalar.inj this

theorem and_eval (env : SymEnv) (a b : SymBool) :
    (SymBool.bin .bitAnd a b).eval env = (a.eval env && b.eval env) := by
  rw [SymBool.eval]
  cases a.eval env <;> cases b.eval env <;> rfl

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

/-! ## The claims -/

noncomputable def envOf (running : Nat) (a b : Copy) : SymEnv := fun i =>
  match i with
  | 0 => u128Num running
  | 1 => u128Num a.rank
  | 2 => boolVal a.good
  | 3 => u128Num b.rank
  | _ => boolVal b.good

def answer (running : Nat) (a b : Copy) : Bool :=
  (a.good && decide (a.rank < running)) &&
    !((b.good && decide (b.rank < running)) && decide (a.rank < b.rank))

theorem answer_eval {running : Nat} {a b : Copy} (hr : running < 2 ^ 128)
    (ha : a.rank < 2 ^ 128) (hb : b.rank < 2 ^ 128) :
    answerSym.eval (envOf running a b) = answer running a b := by
  have e0 := num_eval (env := envOf running a b) (i := 0) (n := running) rfl hr
  have e1 := num_eval (env := envOf running a b) (i := 1) (n := a.rank) rfl ha
  have e3 := num_eval (env := envOf running a b) (i := 3) (n := b.rank) rfl hb
  have g2 : (SymBool.var 2).eval (envOf running a b) = a.good := rfl
  have g4 : (SymBool.var 4).eval (envOf running a b) = b.good := rfl
  have flip (x : SymBool) : (SymBool.not x).eval (envOf running a b) =
      !(x.eval (envOf running a b)) := rfl
  rw [answerSym, usableSym, usableSym, and_eval, and_eval, flip, and_eval, and_eval,
    g2, g4, less_eval e1 e0 ha hr, less_eval e3 e0 hb hr, less_eval e1 e3 ha hb]
  rfl

theorem args_eval {running : Nat} {a b : Copy} (hr : running < 2 ^ 128)
    (ha : a.rank < 2 ^ 128) (hb : b.rank < 2 ^ 128) :
    args.map (SymVal.eval (envOf running a b)) =
      [u128Num running, u128Num a.rank, boolVal a.good, u128Num b.rank,
        boolVal b.good] := by
  dsimp only [args, List.map, SymVal.eval]
  rw [num_eval (env := envOf running a b) (i := 0) (n := running) rfl hr,
    num_eval (env := envOf running a b) (i := 1) (n := a.rank) rfl ha,
    num_eval (env := envOf running a b) (i := 3) (n := b.rank) rfl hb]
  rfl

public theorem chooses_fallback : choosesFallback Captured.program := by
  refine ⟨1, ⟨compiled, rfl, by decide⟩, fun running a b hr ha hb =>
    ⟨answer running a b, ?_, ?_⟩⟩
  · have e := args_eval hr ha hb
    have ok : ValidEntryArgs compiled (args.map (SymVal.eval (envOf running a b))) := by
      rw [e]
      exact checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u128_ok hr,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u128_ok ha,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u128_ok hb,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl, rfl⟩⟩⟩⟩⟩
    have r := (symRunSteps_entry_behavior (p := Captured.program) (defId := 1)
      rfl rfl (envOf running a b) ok run).2.2.1
    rw [e] at r
    have o : (SymVal.bool answerSym).eval (envOf running a b) =
        boolVal (answer running a b) := congrArg Val.bool (answer_eval hr ha hb)
    rw [o] at r
    exact r
  · unfold answer Usable
    cases a.good <;> cases b.good <;> simp <;> omega

/-- No input makes the function panic, overflow or run for ever. -/
public theorem always_safe :
    BodyVerified Captured.program 1 Captured.body_1 (fun _ => True) := by
  refine symRun_bodyVerified rfl rfl (symRunSteps_ret_symRun run) ?_
  intro xs valid _
  obtain ⟨a, _, rfl, ha, r⟩ := checkArgsMatch_cons_iff.mp valid
  obtain ⟨b, _, rfl, hb, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨c, _, rfl, hc, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨d, _, rfl, hd, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨e, _, rfl, he, r⟩ := checkArgsMatch_cons_iff.mp r
  cases checkArgsMatch_nil_iff.mp r
  obtain ⟨c, rfl⟩ := checkVal_bool_iff.mp hc
  obtain ⟨e, rfl⟩ := checkVal_bool_iff.mp he
  let env : SymEnv := fun i =>
    match i with | 0 => a | 1 => b | 2 => .bool c | 3 => d | _ => .bool e
  refine ⟨env, ?_⟩
  dsimp only [args, List.map, SymVal.eval, num]
  rw [symScalar_var_eval (env := env) (id := 0) ha,
    symScalar_var_eval (env := env) (id := 1) hb,
    symScalar_var_eval (env := env) (id := 3) hd]
  rfl

end Fallback
