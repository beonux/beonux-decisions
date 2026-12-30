//! When a disk may be erased, an image installed and a file read, and when not.

#![forbid(unsafe_code)]
#![warn(missing_docs)]

use beonux_decisions::{is_signed_image, may_erase, may_read};

#[test]
fn erases_only_a_free_whole_disk_that_is_large_enough() {
    for needed in [0, 1, 30 << 30, u64::MAX] {
        for bytes in [0, 1, (30 << 30) - 1, 30 << 30, u64::MAX] {
            for case in 0..8 {
                let (whole, read_only, in_use) = (case & 1 == 1, case & 2 == 2, case & 4 == 4);
                let faults = [!whole, read_only, in_use, bytes < needed];
                assert_eq!(
                    may_erase(whole, read_only, in_use, bytes, needed),
                    !faults.contains(&true),
                    "{whole} {read_only} {in_use} {bytes} {needed}"
                );
            }
        }
    }
}

#[test]
fn accepts_only_the_one_image_of_a_signed_list() {
    let sum = (u128::MAX - 5, 1 << 127);
    let same = |good, entries| is_signed_image(good, entries, sum.0, sum.1, sum.0, sum.1);
    assert!(same(true, 1));
    for entries in [0, 2, u32::MAX] {
        assert!(!same(true, entries), "{entries}");
    }
    assert!(!same(false, 1));
}

#[test]
fn refuses_an_image_that_differs_in_one_bit() {
    let (first, last) = (0x1234_u128 << 100, 77);
    for bit in 0..128 {
        let flip = 1_u128 << bit;
        assert!(
            !is_signed_image(true, 1, first, last, first ^ flip, last),
            "{bit}"
        );
        assert!(
            !is_signed_image(true, 1, first, last, first, last ^ flip),
            "{bit}"
        );
    }
}

#[test]
fn reads_a_file_only_when_every_condition_holds() {
    for case in 0..16 {
        let bit = |n: u32| case >> n & 1 == 1;
        assert_eq!(
            may_read(bit(0), bit(1), bit(2), bit(3)),
            case == 7,
            "{case}"
        );
    }
}
