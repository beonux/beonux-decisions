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

namespace Erase

open Trusted.MirAst Trusted.MirSemantics
open Anneal.MirWp Anneal.MirTotal Anneal.MirSymExec Spec Common

noncomputable abbrev compiled : Body := Captured.body_3

/-! ## What the compiled function computes -/

noncomputable def num (i : Nat) : SymScalar := .var i .i64 false

/-- `whole & !read_only & !in_use & (bytes >= needed)` -/
noncomputable def answerSym : SymBool :=
  .bin .bitAnd
    (.bin .bitAnd (.bin .bitAnd (.var 0) (.not (.var 1))) (.not (.var 2)))
    (.cmp .ge (num 3) (num 4))

noncomputable def args : List SymVal :=
  [.bool (.var 0), .bool (.var 1), .bool (.var 2), .scalar (num 3), .scalar (num 4)]

theorem run :
    symRunSteps compiled 80 (symEntry compiled args) = .ret (.bool answerSym) := rfl

/-! ## What that expression is worth -/

theorem num_eval {env : SymEnv} {i n : Nat} (he : env i = u64Arg n)
    (h : n < 18446744073709551616) :
    (num i).eval env = ⟨.i64, false, BitVec.ofNat 128 n⟩ := by
  have := symScalar_var_eval (env := env) (id := i) (w := .i64) (s := false)
    (by rw [he]; exact u64_ok h)
  rw [he] at this
  exact Val.scalar.inj this

theorem decode {n : Nat} (h : n < 18446744073709551616) :
    decodeScalar ⟨.i64, false, BitVec.ofNat 128 n⟩ = Int.ofNat n := by
  have small : (BitVec.ofNat 128 n).toNat = n := toNat_small (by omega)
  rw [decodeScalar_unsigned_of_lt (by rw [small]; exact h), small]

theorem enough {env : SymEnv} {x y : SymScalar} {m n : Nat}
    (hx : x.eval env = ⟨.i64, false, BitVec.ofNat 128 m⟩)
    (hy : y.eval env = ⟨.i64, false, BitVec.ofNat 128 n⟩)
    (hm : m < 18446744073709551616) (hn : n < 18446744073709551616) :
    (SymBool.cmp .ge x y).eval env = decide (n ≤ m) := by
  rw [SymBool.eval, hx, hy, evalBinOpComp_eq, (evalBinOp_cmp_eq _ _ _ _).2.2.2.2.2,
    decode hm, decode hn]
  exact decide_eq_decide.mpr Int.ofNat_le

/-! ## The claims -/

noncomputable def envOf (d : Disk) (needed : Nat) : SymEnv := fun i =>
  match i with
  | 0 => boolVal d.whole
  | 1 => boolVal d.readOnly
  | 2 => boolVal d.inUse
  | 3 => u64Arg d.bytes
  | _ => u64Arg needed

def answer (d : Disk) (needed : Nat) : Bool :=
  ((d.whole && !d.readOnly) && !d.inUse) && decide (needed ≤ d.bytes)

theorem answer_eval (d : Disk) (needed : Nat) (hb : d.bytes < 18446744073709551616)
    (hn : needed < 18446744073709551616) :
    answerSym.eval (envOf d needed) = answer d needed := by
  have e3 := num_eval (env := envOf d needed) (i := 3) (n := d.bytes) rfl hb
  have e4 := num_eval (env := envOf d needed) (i := 4) (n := needed) rfl hn
  have g0 : (SymBool.var 0).eval (envOf d needed) = d.whole := rfl
  have g1 : (SymBool.var 1).eval (envOf d needed) = d.readOnly := rfl
  have g2 : (SymBool.var 2).eval (envOf d needed) = d.inUse := rfl
  rw [answerSym, and_eval, and_eval, and_eval, not_eval, not_eval, g0, g1, g2,
    enough e3 e4 hb hn]
  rfl

theorem args_eval (d : Disk) (needed : Nat) (hb : d.bytes < 18446744073709551616)
    (hn : needed < 18446744073709551616) :
    args.map (SymVal.eval (envOf d needed)) =
      [boolVal d.whole, boolVal d.readOnly, boolVal d.inUse, u64Arg d.bytes,
        u64Arg needed] := by
  dsimp only [args, List.map, SymVal.eval]
  rw [num_eval (env := envOf d needed) (i := 3) (n := d.bytes) rfl hb,
    num_eval (env := envOf d needed) (i := 4) (n := needed) rfl hn]
  rfl

public theorem protects_disks : protectsDisks Captured.program := by
  refine ⟨3, ⟨compiled, rfl, by decide⟩, fun d needed hb hn =>
    ⟨answer d needed, ?_, ?_⟩⟩
  · have e := args_eval d needed hb hn
    have ok : ValidEntryArgs compiled (args.map (SymVal.eval (envOf d needed))) := by
      rw [e]
      exact checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u64_ok hb,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, u64_ok hn,
        rfl⟩⟩⟩⟩⟩
    have r := (symRunSteps_entry_behavior (p := Captured.program) (defId := 3)
      rfl rfl (envOf d needed) ok run).2.2.1
    rw [e] at r
    have o : (SymVal.bool answerSym).eval (envOf d needed) = boolVal (answer d needed) :=
      congrArg Val.bool (answer_eval d needed hb hn)
    rw [o] at r
    exact r
  · unfold answer
    cases d.whole <;> cases d.readOnly <;> cases d.inUse <;> simp

/-- No input makes the function panic, overflow or run for ever. -/
public theorem always_safe :
    BodyVerified Captured.program 3 Captured.body_3 (fun _ => True) := by
  refine symRun_bodyVerified rfl rfl (symRunSteps_ret_symRun run) ?_
  intro xs valid _
  obtain ⟨a, _, rfl, ha, r⟩ := checkArgsMatch_cons_iff.mp valid
  obtain ⟨b, _, rfl, hb, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨c, _, rfl, hc, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨d, _, rfl, hd, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨e, _, rfl, he, r⟩ := checkArgsMatch_cons_iff.mp r
  cases checkArgsMatch_nil_iff.mp r
  obtain ⟨a, rfl⟩ := checkVal_bool_iff.mp ha
  obtain ⟨b, rfl⟩ := checkVal_bool_iff.mp hb
  obtain ⟨c, rfl⟩ := checkVal_bool_iff.mp hc
  let env : SymEnv := fun i =>
    match i with
    | 0 => .bool a | 1 => .bool b | 2 => .bool c | 3 => d | _ => e
  refine ⟨env, ?_⟩
  dsimp only [args, List.map, SymVal.eval, num]
  rw [symScalar_var_eval (env := env) (id := 3) hd,
    symScalar_var_eval (env := env) (id := 4) he]
  rfl

end Erase
