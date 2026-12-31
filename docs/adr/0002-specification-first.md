<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# ADR 0002: The specification comes before the function

- **Status:** Accepted
- **Date:** 2026-12-26
- **Decided by:** The author of the code. The owner confirms it with the signed release

## Context

A proof is worth as much as the sentence that it proves. A specification written after the code tends to repeat the code.

## Decision

`proofs/anneal/Spec.lean` says what a function must do before the function is written. A specification is never weakened to get a proof through. No `sorry`, no `axiom` and no `unsafe`.

## What follows

- A new decision takes longer to write.
- Tests and random numbers still compare each decision with a second, slower version: they would find a wrong specification.
- [How far to trust the proofs](../ASSURANCE.md) lists what they do not cover, the tool among it.
