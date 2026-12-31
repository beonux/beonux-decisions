<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# ADR 0001: No dependency, and no standard library

- **Status:** Accepted
- **Date:** 2026-12-26
- **Decided by:** The author of the code. The owner confirms it with the signed release

## Context

Whoever asks this library is about to erase a disk or to start another system. Anneal checks the compiled code against its specification, and it does not accept a crate that has a dependency.

## Decision

The library takes no crate, no standard library, no memory of its own, no file, no clock and no process. Facts come in as numbers or as yes and no, and answers go out the same way.

## What follows

- The programs that ask find out the facts. A wrong fact gives a right answer to the wrong question, and [the architecture](../ARCHITECTURE.md) says so.
- A text, such as the name of a file, has to become a number before it can be asked about.
- There is no advisory to follow for the library itself.
