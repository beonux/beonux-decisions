// SPDX-License-Identifier: MIT OR Apache-2.0
//! Each decision, against a second and slower way to reach it.
//!
//! The crate reads no text: a caller hands it numbers. So the bytes are taken for numbers, and mostly for small
//! ones, because the rules turn on two numbers being the same.

use beonux_decisions::{
    has_passed_trial, is_fallback, is_signed_image, may_erase, may_offer, may_read, version_rank,
};

/// Numbers and answers, taken from the bytes one after another. When none are left, all is zero.
struct Bytes<'a>(&'a [u8]);

impl Bytes<'_> {
    fn next(&mut self) -> u8 {
        let Some((first, rest)) = self.0.split_first() else {
            return 0;
        };
        self.0 = rest;
        *first
    }

    fn yes(&mut self) -> bool {
        self.next() % 2 == 1
    }

    /// Small, or close to the largest one that there is.
    fn number(&mut self) -> u32 {
        match self.next() {
            byte @ 0..=99 => u32::from(byte % 4),
            byte @ 100..=199 => u32::MAX - u32::from(byte % 4),
            _ => u32::from_be_bytes([self.next(), self.next(), self.next(), self.next()]),
        }
    }

    fn version(&mut self) -> [u32; 4] {
        [self.number(), self.number(), self.number(), self.number()]
    }

    fn sum(&mut self) -> u128 {
        u128::from(self.number()) << 96 | u128::from(self.number())
    }
}

fn rank([major, minor, patch, build]: [u32; 4]) -> u128 {
    version_rank(major, minor, patch, build)
}

/// A version, and whether it is good.
type Copy = ([u32; 4], bool);

/// Of two copies, at most one is started: the newest good one that is older.
fn way_back(running: [u32; 4], one: Copy, two: Copy) {
    let newest_older = [one, two]
        .into_iter()
        .filter(|(version, good)| *good && *version < running)
        .map(|(version, _)| version)
        .max();
    for ((this, good), (other, other_good)) in [(one, two), (two, one)] {
        assert_eq!(
            is_fallback(rank(running), rank(this), good, rank(other), other_good),
            good && newest_older == Some(this)
        );
    }
}

/// Of three versions: their order, the one to go back to, and the one to offer.
fn versions(bytes: &mut Bytes) {
    let (running, one, two) = (bytes.version(), bytes.version(), bytes.version());
    assert_eq!(rank(one).cmp(&rank(two)), one.cmp(&two));
    way_back(running, (one, bytes.yes()), (two, bytes.yes()));

    let known = bytes.yes();
    let failed = known.then_some(two);
    let offered = one > running && failed != Some(one);
    assert_eq!(
        may_offer(rank(running), rank(one), known, rank(two)),
        offered
    );
}

/// One reason against it is enough for a no.
fn no_when_in_doubt(bytes: &mut Bytes) {
    let (known, failures, login, seconds) =
        (bytes.yes(), bytes.number(), bytes.yes(), bytes.number());
    let against = [!known, failures > 0, !login, seconds < 10];
    assert_eq!(
        has_passed_trial(known, failures, login, seconds),
        !against.contains(&true)
    );

    let (whole, locked, used) = (bytes.yes(), bytes.yes(), bytes.yes());
    let (size, needed) = (u64::from(bytes.number()), u64::from(bytes.number()));
    let against = [!whole, locked, used, size < needed];
    assert_eq!(
        may_erase(whole, locked, used, size, needed),
        !against.contains(&true)
    );

    let (signed, entries) = (bytes.yes(), bytes.number());
    let (listed, found) = ([bytes.sum(), bytes.sum()], [bytes.sum(), bytes.sum()]);
    let against = [!signed, entries != 1, listed != found];
    let answer = is_signed_image(signed, entries, listed[0], listed[1], found[0], found[1]);
    assert_eq!(answer, !against.contains(&true));

    let (read, allowed, inside, out) = (bytes.yes(), bytes.yes(), bytes.yes(), bytes.yes());
    let against = [!read, !allowed, !inside, out];
    assert_eq!(
        may_read(read, allowed, inside, out),
        !against.contains(&true)
    );
}

/// The check itself. It panics when something is wrong.
pub fn check(bytes: &[u8]) {
    versions(&mut Bytes(bytes));
    no_when_in_doubt(&mut Bytes(bytes));
}
