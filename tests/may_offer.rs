//! Which version a person is offered after one has failed.

#![forbid(unsafe_code)]
#![warn(missing_docs)]

use beonux_decisions::{may_offer, version_rank};

#[test]
fn a_failed_version_is_not_offered_and_the_next_one_is() {
    let release = |patch| version_rank(0, 0, patch, u32::MAX);
    assert!(may_offer(release(1), release(2), false, release(2)));
    assert!(!may_offer(release(1), release(2), true, release(2)));
    assert!(may_offer(release(1), release(3), true, release(2)));
}

#[test]
fn an_offer_agrees_with_a_plain_rule_on_every_small_case() {
    let edge = [0, 1, 2, u128::MAX - 1, u128::MAX];
    for running in edge {
        for candidate in edge {
            for failed in [None, Some(0), Some(1), Some(2), Some(u128::MAX)] {
                assert_eq!(
                    may_offer(
                        running,
                        candidate,
                        failed.is_some(),
                        failed.unwrap_or(candidate)
                    ),
                    candidate > running && failed != Some(candidate),
                    "{running} {candidate} {failed:?}"
                );
            }
        }
    }
}
