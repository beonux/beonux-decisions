# How far to trust the proofs

## What is checked

`make anneal` does three things:

1. It compiles `src/lib.rs` with the Rust compiler and takes the compiler's own intermediate form of every function.
2. It turns that form into Lean definitions.
3. It asks Lean to check that the proofs in `proofs/anneal/` establish `proofs/anneal/Spec.lean` for those definitions.

If any step fails, CI fails. The result is a receipt in `target/anneal-receipt.json`.

## What the specification says

For `version_rank`, given any four 32-bit numbers:

- the function always returns, without a panic or an overflow;
- the version `a` gets a lower rank than `b` exactly when `a` is older than `b`, comparing major, then minor, then patch, then build.

It follows that two versions share a rank only when all four numbers are equal.

For `is_fallback`, given the rank of the running version and two copies of the system:

- the function always returns, without a panic;
- the answer is yes exactly when the candidate is good and older than the running version, and the other copy is not a good, older copy newer than the candidate.

It follows that a rollback never moves to a newer version, never starts a copy that is on trial or has failed, and finds a copy whenever one can be used. If both copies hold the same version, the answer may be yes for both, and either will do.

For `has_passed_trial`, given what is known about a system that has just started:

- the function always returns, without a panic;
- the answer is yes exactly when the list of failed services was read and is empty, and the login screen is running and has been for at least 10 seconds.

It follows that a system is never kept because something could not be read.

The specification finds each function by its name, so a new function cannot take its place unnoticed.

## What is not covered

- **Reading version text.** The caller turns `0.0.1-dev.51` into numbers. A mistake there gives a correct answer to the wrong question.
- **Whether a copy is good.** The caller reads that from the name of the boot entry. A wrong reading gives a wrong answer.
- **How the system is measured.** The caller counts the failed services and times the login screen. If it measures the wrong thing, the answer is right about the wrong thing.
- **The specification itself.** A proof cannot tell you that the specification asks for the right thing. Read `Spec.lean`; it is short on purpose.
- **The last steps of compilation.** The proof covers the compiler's intermediate form, not the machine code made from it.
- **Other platforms.** Anneal runs the check on x86-64 Linux.
- **Anneal.** Version 0.2.0-alpha.19 is an early release. Its [own documentation](https://github.com/google/anneal/blob/main/docs/alpha.md) says it is not yet a trustworthy oracle for program correctness.

That is why `tests/` also compares each function with a plain version of the same rule: `version_rank` at the edges of the 32-bit range, `is_fallback` on every combination of four versions, and `has_passed_trial` on both sides of each limit.
