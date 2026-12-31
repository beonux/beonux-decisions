//! The decisions beonux makes, kept apart from the code that carries them out.
//!
//! Nothing here reads a file, runs a program or allocates memory. Each function
//! has a specification in `proofs/anneal/Spec.lean`, and Anneal checks the
//! compiled function against it. See `docs/ASSURANCE.md` for what that covers.

#![warn(missing_docs)]
#![no_std]
#![forbid(unsafe_code)]

/// Give a version its place in the order of all versions.
///
/// A version is `major.minor.patch`, with a build number for development
/// builds. Of two versions, the newer one always has the higher rank, and only
/// equal versions share a rank. So callers compare ranks, never the parts.
///
/// A finished release has no build number. Pass [`u32::MAX`] for it, which
/// places it after every development build of the same version. The caller that
/// reads the text must refuse a development build with that number.
///
/// ```
/// use beonux_decisions::version_rank;
///
/// let dev = version_rank(0, 0, 1, 51);
/// let release = version_rank(0, 0, 1, u32::MAX);
/// let next = version_rank(0, 0, 2, 1);
/// assert!(dev < release && release < next);
/// ```
pub fn version_rank(major: u32, minor: u32, patch: u32, build: u32) -> u128 {
    let rank = (major as u128) << 32 | minor as u128;
    let rank = rank << 32 | patch as u128;
    rank << 32 | build as u128
}

/// Whether a rollback should start `candidate`.
///
/// A computer holds two copies of the system. Ask this about each copy, giving
/// the rank of the running version first (see [`version_rank`]). It does not
/// matter which copy is the running one.
///
/// A copy is good when it is the same kind of image as the running system and
/// has passed its health check. One still on trial, or one that failed to
/// start, is not good.
///
/// The answer is yes for a good copy older than the running system, unless the
/// other copy is also good and older, and newer than this one. If the answer
/// is no for both, there is nothing to go back to. A rollback never moves to a
/// newer version.
///
/// ```
/// use beonux_decisions::{is_fallback, version_rank};
///
/// let old = version_rank(0, 0, 1, u32::MAX);
/// let new = version_rank(0, 0, 2, u32::MAX);
/// assert!(is_fallback(new, old, true, new, true));
/// assert!(!is_fallback(old, new, true, old, true));
/// ```
pub fn is_fallback(
    running: u128,
    candidate: u128,
    candidate_good: bool,
    other: u128,
    other_good: bool,
) -> bool {
    let candidate_fits = candidate_good & (candidate < running);
    let other_fits = other_good & (other < running);
    candidate_fits & !(other_fits & (candidate < other))
}

/// Whether a new system has passed its trial and may be kept.
///
/// A new system gets a few attempts to start. If it never passes, the computer
/// goes back to the previous one by itself, so when in doubt the answer is no.
///
/// `failures_known` says whether the list of failed services could be read, and
/// `failed_services` is its length. `login_seconds` is how long the login
/// screen has been running without a restart, in whole seconds.
///
/// The answer is yes when the list was read and is empty, and the login screen
/// is running and has been for at least 10 seconds. A login screen that starts
/// and stops again never gets that far.
///
/// ```
/// use beonux_decisions::has_passed_trial;
///
/// assert!(has_passed_trial(true, 0, true, 10));
/// assert!(!has_passed_trial(true, 0, true, 3));
/// assert!(!has_passed_trial(false, 0, true, 10));
/// ```
pub fn has_passed_trial(
    failures_known: bool,
    failed_services: u32,
    login_running: bool,
    login_seconds: u32,
) -> bool {
    let services_fine = failures_known & (failed_services == 0);
    let login_fine = login_running & (login_seconds >= 10);
    services_fine & login_fine
}

/// Whether the installer may erase a disk.
///
/// Everything on the disk is lost, so when in doubt the answer is no. Pass
/// `in_use` as true when it is not known.
///
/// The answer is yes for a whole disk, not a part of one, that can be written,
/// that nothing uses, and that has at least the `needed` bytes. A disk is in
/// use when any part of it is mounted, also through an encrypted volume.
///
/// ```
/// use beonux_decisions::may_erase;
///
/// let (big, small, needed) = (64_000_000_000, 8_000_000_000, 32_212_254_720);
/// assert!(may_erase(true, false, false, big, needed));
/// assert!(!may_erase(true, false, true, big, needed));
/// assert!(!may_erase(true, false, false, small, needed));
/// ```
pub fn may_erase(whole: bool, read_only: bool, in_use: bool, bytes: u64, needed: u64) -> bool {
    whole & !read_only & !in_use & (bytes >= needed)
}

/// Whether an image is the one that its maker signed.
///
/// `signature_good` says whether the signature of the list was checked and is
/// from a key we trust, and `entries` how many images of the list fit this
/// computer. `listed` and `found` are SHA-256 checksums, each as its first and
/// last 128 bits: the one in the list, and the one of the file itself.
///
/// The answer is yes when the signature is good, exactly one image fits, and
/// both checksums are the same in all 256 bits.
///
/// ```
/// use beonux_decisions::is_signed_image;
///
/// assert!(is_signed_image(true, 1, 7, 9, 7, 9));
/// assert!(!is_signed_image(true, 1, 7, 9, 7, 8));
/// assert!(!is_signed_image(true, 2, 7, 9, 7, 9));
/// ```
pub fn is_signed_image(
    signature_good: bool,
    entries: u32,
    listed_first: u128,
    listed_last: u128,
    found_first: u128,
    found_last: u128,
) -> bool {
    signature_good & (entries == 1) & (listed_first == found_first) & (listed_last == found_last)
}

/// Whether search may read a file.
///
/// `policy_read` says whether the file with the permissions could be read
/// whole, and `allowed` whether a person switched the reading of files on.
/// `inside` says whether the file lies in the folder they chose, after every
/// link was followed, and `left_out` whether a rule keeps it out.
///
/// The answer is yes only when the permissions are known, reading is allowed,
/// the file is inside, and nothing keeps it out. So a damaged file of
/// permissions stops search.
///
/// ```
/// use beonux_decisions::may_read;
///
/// assert!(may_read(true, true, true, false));
/// assert!(!may_read(false, true, true, false));
/// assert!(!may_read(true, true, true, true));
/// ```
pub fn may_read(policy_read: bool, allowed: bool, inside: bool, left_out: bool) -> bool {
    policy_read & allowed & inside & !left_out
}

/// Whether a person is offered a version that can be downloaded.
///
/// Give the ranks of the running version, of the offered one and of the one
/// that failed its trial on this computer (see [`version_rank`]).
/// `failure_known` says whether one has failed; if not, `failed` can be any
/// number.
///
/// The answer is yes for a version newer than the running one, unless it is
/// the one that failed. So a version that did not start well is not offered
/// again, and the version that repairs it is.
///
/// ```
/// use beonux_decisions::{may_offer, version_rank};
///
/// let release = |patch| version_rank(0, 0, patch, u32::MAX);
/// assert!(may_offer(release(1), release(2), false, 0));
/// assert!(!may_offer(release(1), release(2), true, release(2)));
/// assert!(may_offer(release(1), release(3), true, release(2)));
/// ```
pub fn may_offer(running: u128, candidate: u128, failure_known: bool, failed: u128) -> bool {
    (running < candidate) & !(failure_known & (candidate == failed))
}

/// The examples of the pages, run by `cargo test`. Nobody else sees this.
#[cfg(doctest)]
#[doc = include_str!("../README.md")]
#[doc = include_str!("../docs/USER-MANUAL.md")]
struct Pages;
