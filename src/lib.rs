//! The decisions beonux makes, kept apart from the code that carries them out.
//!
//! Nothing here reads a file, runs a program or allocates memory. Each function
//! has a specification in `proofs/anneal/Spec.lean`, and Anneal checks the
//! compiled function against it. See `docs/ASSURANCE.md` for what that covers.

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
/// use beonux_core::version_rank;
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
/// use beonux_core::{is_fallback, version_rank};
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
