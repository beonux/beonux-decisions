//! The answers `compare_versions` in beonux-upgrade gives today, kept by `version_rank`.

#![forbid(unsafe_code)]
#![warn(missing_docs)]

use beonux_decisions::version_rank;
use std::cmp::Ordering::{self, Equal, Greater, Less};

const RELEASE: u32 = u32::MAX;
type Version = (u32, u32, u32, u32);

fn compare(a: Version, b: Version) -> Ordering {
    let rank = |v: Version| version_rank(v.0, v.1, v.2, v.3);
    rank(a).cmp(&rank(b))
}

#[test]
fn keeps_the_answers_of_beonux_upgrade() {
    let cases = [
        ((0, 0, 1, RELEASE), (0, 0, 2, RELEASE), Less),
        ((0, 0, 999, RELEASE), (0, 1, 0, RELEASE), Less),
        ((0, 1, 0, RELEASE), (0, 0, 999, RELEASE), Greater),
        ((0, 1, 0, RELEASE), (0, 1, 0, RELEASE), Equal),
        ((0, 0, 1, 1), (0, 0, 1, 2), Less),
        ((0, 0, 1, 2), (0, 0, 1, RELEASE), Less),
        ((0, 0, 1, RELEASE), (0, 0, 1, 2), Greater),
    ];
    for (a, b, expected) in cases {
        assert_eq!(compare(a, b), expected, "{a:?} and {b:?}");
    }
}

#[test]
fn agrees_with_part_by_part_order_at_the_edges() {
    let edges = [0, 1, 0x7fff_ffff, 0x8000_0000, u32::MAX - 1, u32::MAX];
    let pick = |n: usize| {
        (
            edges[n % 6],
            edges[n / 6 % 6],
            edges[n / 36 % 6],
            edges[n / 216 % 6],
        )
    };
    for a in 0..1296 {
        for b in 0..1296 {
            assert_eq!(
                compare(pick(a), pick(b)),
                pick(a).cmp(&pick(b)),
                "{a} and {b}"
            );
        }
    }
}
