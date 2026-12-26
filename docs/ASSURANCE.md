# How far to trust the proofs

## What is checked

`make anneal` does three things:

1. It compiles `src/lib.rs` with the Rust compiler and takes the compiler's own intermediate form of every function.
2. It turns that form into Lean definitions.
3. It asks Lean to check that the proof in `proofs/anneal/Proof.lean` establishes `proofs/anneal/Spec.lean` for those definitions.

If any step fails, CI fails. The result is a receipt in `target/anneal-receipt.json`.

## What the specification says

For `version_rank`, given any four 32-bit numbers:

- the function always returns, without a panic or an overflow;
- the version `a` gets a lower rank than `b` exactly when `a` is older than `b`, comparing major, then minor, then patch, then build.

It follows that two versions share a rank only when all four numbers are equal.

## What is not covered

- **Reading version text.** The caller turns `0.0.1-dev.51` into numbers. A mistake there gives a correct answer to the wrong question.
- **The specification itself.** A proof cannot tell you that the specification asks for the right thing. Read `Spec.lean`; it is short on purpose.
- **The last steps of compilation.** The proof covers the compiler's intermediate form, not the machine code made from it.
- **Other platforms.** Anneal runs the check on x86-64 Linux.
- **Anneal.** Version 0.2.0-alpha.19 is an early release. Its [own documentation](https://github.com/google/anneal/blob/main/docs/alpha.md) says it is not yet a trustworthy oracle for program correctness.

That is why `tests/` also compares the function with a plain part-by-part comparison at the edges of the 32-bit range.
