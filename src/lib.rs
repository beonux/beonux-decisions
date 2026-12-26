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
