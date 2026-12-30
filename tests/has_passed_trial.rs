//! When a new system may be kept, and when it must not be.

#![forbid(unsafe_code)]
#![warn(missing_docs)]

use beonux_decisions::has_passed_trial;

#[test]
fn keeps_a_system_that_starts_cleanly() {
    assert!(has_passed_trial(true, 0, true, 10));
    assert!(has_passed_trial(true, 0, true, u32::MAX));
}

/// The boot check in beonux-core today asks only whether the login screen is
/// running, so it keeps a system whose login screen has just started and is
/// about to stop.
#[test]
fn waits_until_the_login_screen_has_stayed_up() {
    assert!(!has_passed_trial(true, 0, true, 0));
    assert!(!has_passed_trial(true, 0, true, 9));
}

#[test]
fn does_not_treat_unknown_as_healthy() {
    assert!(!has_passed_trial(false, 0, true, 60));
}

#[test]
fn needs_every_condition_at_once() {
    for failed in [0, 1, u32::MAX] {
        for seconds in [0, 9, 10, 11, u32::MAX] {
            for case in 0..4 {
                let (known, running) = (case & 1 == 1, case & 2 == 2);
                let faults = [!known, failed > 0, !running, seconds < 10];
                assert_eq!(
                    has_passed_trial(known, failed, running, seconds),
                    !faults.contains(&true),
                    "{known} {failed} {running} {seconds}"
                );
            }
        }
    }
}
