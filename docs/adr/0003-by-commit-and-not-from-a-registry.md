<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# ADR 0003: Programs name an exact commit

- **Status:** Accepted
- **Date:** 2026-12-31
- **Decided by:** The author of the code. The owner confirms it with the signed release

## Context

The programs that ask this library are few, and all of them are ours. A registry would add an account that somebody else could take over, between the proof and the program.

## Decision

A program names this repository and the full commit. The crate has `publish = false`, and no workflow publishes it. It goes to crates.io only when the owner says so.

## What follows

- The commit that is built is the commit whose receipt CI made.
- A repair reaches a program only after somebody raises the commit there.
- A release is still made: its tag, its source and its list of parts are for people who want to look.
