// SPDX-License-Identifier: MIT OR Apache-2.0
//! Random bytes for the check of the same name in `checks`.
#![no_main]
#![forbid(unsafe_code)]
#![warn(missing_docs)]

#[path = "../checks/rules.rs"]
mod rules;

libfuzzer_sys::fuzz_target!(|bytes: &[u8]| rules::check(bytes));
