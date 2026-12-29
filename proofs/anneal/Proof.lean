-- SPDX-License-Identifier: MIT OR Apache-2.0

module
prelude
public import Expected
import Erase
import Fallback
import Image
import Offer
import Read
import Trial
import VersionRank

namespace Proof

public theorem verify : Expected.claim := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, ?_,
    VersionRank.keeps_order, Fallback.chooses_fallback, Trial.judges_trial,
    Erase.protects_disks, Image.accepts_signed_image, Read.guards_files,
    Offer.offers_once⟩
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
  | 2 =>
    have same : Captured.body_2 = body := Option.some.inj found
    subst body
    exact Trial.always_safe
  | 3 =>
    have same : Captured.body_3 = body := Option.some.inj found
    subst body
    exact Erase.always_safe
  | 4 =>
    have same : Captured.body_4 = body := Option.some.inj found
    subst body
    exact Image.always_safe
  | 5 =>
    have same : Captured.body_5 = body := Option.some.inj found
    subst body
    exact Read.always_safe
  | 6 =>
    have same : Captured.body_6 = body := Option.some.inj found
    subst body
    exact Offer.always_safe
  | _ + 7 => cases found

end Proof
