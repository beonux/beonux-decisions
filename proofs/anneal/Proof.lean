-- SPDX-License-Identifier: MIT OR Apache-2.0

module
prelude
public import Expected
import Fallback
import VersionRank

namespace Proof

public theorem verify : Expected.claim := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, ?_,
    VersionRank.keeps_order, Fallback.chooses_fallback⟩
  intro id body found
  -- Anneal numbers functions in the order they appear in the source.
  match id with
  | 0 =>
    have same : Captured.body_0 = body := Option.some.inj found
    subst body
    exact VersionRank.always_safe
  | 1 =>
    have same : Captured.body_1 = body := Option.some.inj found
    subst body
    exact Fallback.always_safe
  | _ + 2 => cases found

end Proof
