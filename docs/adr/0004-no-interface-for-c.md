<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# ADR 0004: No interface for C

- **Status:** Accepted
- **Date:** 2026-12-31
- **Decided by:** The author of the code. The owner confirms it with the signed release

## Context

The standard asks whether a library could serve as a system library, with a header for C.

## Decision

It could: every function takes and gives plain numbers. We do not offer it, because nobody asks for it. Every program that calls the library is written in Rust.

## What follows

- There is no `cdylib` and no header, so there is no second interface to prove and to keep.
- Whoever needs one opens an issue and says which program it is for. It would be its own package beside this one.
