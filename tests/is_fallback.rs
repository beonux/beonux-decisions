//! Which copy a rollback starts, and where that differs from beonux-upgrade today.

#![forbid(unsafe_code)]
#![warn(missing_docs)]

use beonux_decisions::{is_fallback, version_rank};

type Copy = (u128, bool);

/// The rank of the finished release 0.0.`patch`.
fn release(patch: u32) -> u128 {
    version_rank(0, 0, patch, u32::MAX)
}

/// The version a rollback starts, asking about each copy in turn.
fn rollback(running: u128, a: Copy, b: Copy) -> Option<u128> {
    if is_fallback(running, a.0, a.1, b.0, b.1) {
        Some(a.0)
    } else if is_fallback(running, b.0, b.1, a.0, a.1) {
        Some(b.0)
    } else {
        None
    }
}

#[test]
fn goes_back_to_the_good_older_copy() {
    let (old, new) = (release(1), release(2));
    assert_eq!(rollback(new, (old, true), (new, true)), Some(old));
    assert_eq!(rollback(new, (new, true), (old, true)), Some(old));
}

#[test]
fn refuses_a_copy_that_is_on_trial_or_failed() {
    let (old, new) = (release(1), release(2));
    assert_eq!(rollback(new, (old, false), (new, true)), None);
}

/// `select_rollback_slot` in beonux-upgrade answers `new` here: it takes any
/// other good copy, so a second rollback undoes the first.
#[test]
fn never_moves_forward() {
    let (old, new) = (release(1), release(2));
    assert_eq!(rollback(old, (old, true), (new, true)), None);
}

#[test]
fn agrees_with_a_plain_search_on_every_small_case() {
    for case in 0..256 {
        let rank = |n: u32| u128::from(case / n % 4);
        let copies = [(rank(4), case / 64 % 2 == 1), (rank(16), case / 128 == 1)];
        let older = copies.iter().filter(|c| c.1 && c.0 < rank(1));
        let expected = older.map(|c| c.0).max();
        assert_eq!(
            rollback(rank(1), copies[0], copies[1]),
            expected,
            "case {case}"
        );
    }
}
