//! How long each decision takes. `make bench` prints it.

#![forbid(unsafe_code)]
#![warn(missing_docs)]

use beonux_decisions as rules;
use std::hint::black_box as any;
use std::time::Instant;

const TIMES: u32 = 1_000_000;

/// The fastest of five rounds, in billionths of a second: other work on the computer only adds to it.
fn time<T>(name: &str, decide: impl Fn() -> T) {
    let round = || {
        let start = Instant::now();
        for _ in 0..TIMES {
            any(decide());
        }
        start.elapsed().as_secs_f64() * 1e9 / f64::from(TIMES)
    };
    let best = (0..5).map(|_| round()).fold(f64::INFINITY, f64::min);
    println!("  {name:<18} {best:6.2} ns");
}

fn main() {
    println!("One decision takes:");
    time("version_rank", || {
        rules::version_rank(any(0), any(0), any(1), any(51))
    });
    time("is_fallback", || {
        rules::is_fallback(any(9), any(5), any(true), any(9), any(true))
    });
    time("has_passed_trial", || {
        rules::has_passed_trial(any(true), any(0), any(true), any(10))
    });
    time("may_erase", || {
        rules::may_erase(any(true), any(false), any(false), any(64), any(32))
    });
    time("is_signed_image", || {
        rules::is_signed_image(any(true), any(1), any(7), any(9), any(7), any(9))
    });
    time("may_read", || {
        rules::may_read(any(true), any(true), any(true), any(false))
    });
    time("may_offer", || {
        rules::may_offer(any(5), any(9), any(true), any(9))
    });
}
