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

namespace Read

open Trusted.MirAst Trusted.MirSemantics
open Anneal.MirWp Anneal.MirTotal Anneal.MirSymExec Spec Common

noncomputable abbrev compiled : Body := Captured.body_5

/-! ## What the compiled function computes -/

/-- `policy_read & allowed & inside & !left_out` -/
noncomputable def answerSym : SymBool :=
  .bin .bitAnd (.bin .bitAnd (.bin .bitAnd (.var 0) (.var 1)) (.var 2)) (.not (.var 3))

noncomputable def args : List SymVal :=
  [.bool (.var 0), .bool (.var 1), .bool (.var 2), .bool (.var 3)]

theorem run :
    symRunSteps compiled 80 (symEntry compiled args) = .ret (.bool answerSym) := rfl

/-! ## The claims -/

noncomputable def envOf (known allowed inside leftOut : Bool) : SymEnv := fun i =>
  match i with
  | 0 => boolVal known
  | 1 => boolVal allowed
  | 2 => boolVal inside
  | _ => boolVal leftOut

def answer (known allowed inside leftOut : Bool) : Bool :=
  ((known && allowed) && inside) && !leftOut

theorem answer_eval (a b c d : Bool) :
    answerSym.eval (envOf a b c d) = answer a b c d := by
  rw [answerSym, and_eval, and_eval, and_eval, not_eval]
  rfl

theorem args_eval (a b c d : Bool) :
    args.map (SymVal.eval (envOf a b c d)) =
      [boolVal a, boolVal b, boolVal c, boolVal d] := rfl

public theorem guards_files : guardsFiles Captured.program := by
  refine ⟨5, ⟨compiled, rfl, by decide⟩, fun a b c d => ⟨answer a b c d, ?_, ?_⟩⟩
  · have e := args_eval a b c d
    have ok : ValidEntryArgs compiled (args.map (SymVal.eval (envOf a b c d))) := by
      rw [e]
      exact checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        checkArgsMatch_cons_iff.mpr ⟨_, _, rfl, rfl,
        rfl⟩⟩⟩⟩
    have r := (symRunSteps_entry_behavior (p := Captured.program) (defId := 5)
      rfl rfl (envOf a b c d) ok run).2.2.1
    rw [e] at r
    have o : (SymVal.bool answerSym).eval (envOf a b c d) = boolVal (answer a b c d) :=
      congrArg Val.bool (answer_eval a b c d)
    rw [o] at r
    exact r
  · unfold answer
    cases a <;> cases b <;> cases c <;> cases d <;> simp

/-- No input makes the function panic, overflow or run for ever. -/
public theorem always_safe :
    BodyVerified Captured.program 5 Captured.body_5 (fun _ => True) := by
  refine symRun_bodyVerified rfl rfl (symRunSteps_ret_symRun run) ?_
  intro xs valid _
  obtain ⟨a, _, rfl, ha, r⟩ := checkArgsMatch_cons_iff.mp valid
  obtain ⟨b, _, rfl, hb, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨c, _, rfl, hc, r⟩ := checkArgsMatch_cons_iff.mp r
  obtain ⟨d, _, rfl, hd, r⟩ := checkArgsMatch_cons_iff.mp r
  cases checkArgsMatch_nil_iff.mp r
  obtain ⟨a, rfl⟩ := checkVal_bool_iff.mp ha
  obtain ⟨b, rfl⟩ := checkVal_bool_iff.mp hb
  obtain ⟨c, rfl⟩ := checkVal_bool_iff.mp hc
  obtain ⟨d, rfl⟩ := checkVal_bool_iff.mp hd
  let env : SymEnv := fun i =>
    match i with
    | 0 => .bool a | 1 => .bool b | 2 => .bool c | _ => .bool d
  refine ⟨env, ?_⟩
  rfl

end Read
