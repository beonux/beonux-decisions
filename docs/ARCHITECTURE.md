<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# Architecture (beonux-decisions)

One small Rust library. Other programs find out facts, ask this library what follows from them, and act. The library itself reads no file, starts nothing and uses no memory of its own ([lib.rs](../src/lib.rs)).

```mermaid
%%{init: {"flowchart": {"nodeSpacing": 48, "rankSpacing": 76}}}%%
flowchart TB
    CALL["<b>Program that asks</b><br/>Reads the facts, then acts"]:::ingress
    LIB["<b>Decision</b><br/>src/lib.rs"]:::control
    SPEC["<b>Specification</b><br/>proofs/anneal/Spec.lean"]:::security
    TEST["<b>Tests</b><br/>tests/, a plain second version"]:::security
    CI["<b>Receipt</b><br/>make anneal, in CI"]:::storage
    CALL -->|"facts as numbers"| LIB
    LIB -->|"yes, no or a rank"| CALL
    LIB -->|"its compiled form"| SPEC
    LIB --> TEST
    SPEC --> CI
    classDef ingress fill:#E8F0FE,stroke:#1D4ED8,stroke-width:2px,color:#0F172A
    classDef control fill:#FEF3E2,stroke:#9A4A00,stroke-width:2px,color:#0F172A
    classDef security fill:#E7F6EC,stroke:#166534,stroke-width:2px,color:#0F172A
    classDef storage fill:#EEF2F6,stroke:#334155,stroke-width:2px,color:#0F172A
```

Figure 1. A decision and what checks it. The program that asks is outside of the proof: a wrong fact gives a right answer to the wrong question.

**Legend:** blue is outside of this library, amber decides, green checks, grey is the result. An arrow shows what goes where.

**Terms & units:** Rank: one number for a version, so that two versions can be compared. Lean 4: a language in which a proof is checked by a program. Anneal: the program that compares compiled Rust with a Lean specification. CI: the checks that GitHub runs. SHA-256: a fingerprint of 256 bits.

## The data

Every fact is a number or a yes or no, and every answer too. Nothing is stored between two questions. A version becomes one 128-bit number, its rank, with major, minor, patch and build next to each other. So callers compare ranks and never the parts.

## The decisions

| Function | Question | When in doubt |
| :--- | :--- | :--- |
| `version_rank` | Which version is newer? | every version has a rank |
| `is_fallback` | Does a rollback start this copy? | no, unless the copy is known to be good |
| `has_passed_trial` | May a new system stay? | no |
| `may_erase` | May the installer erase this disk? | no |
| `is_signed_image` | Is this the image that its maker signed? | no |
| `may_read` | May search read this file? | no |
| `may_offer` | Is this version offered? | no for one that is known to have failed |

[beonux-upgrade](https://github.com/beonux/beonux-upgrade) names this library in its `Cargo.toml` at an exact commit.

## The rules of the code

- **No package.** Anneal cannot check a crate that has any ([Cargo.toml](../Cargo.toml)).
- **No unsafe code**, and no standard library: `#![forbid(unsafe_code)]` and `#![no_std]` in [lib.rs](../src/lib.rs).
- **The specification comes first.** What a function must do is written in [Spec.lean](../proofs/anneal/Spec.lean) before the function.

## What checks it

| Check | What it covers | Where |
| :--- | :--- | :--- |
| Anneal | Each compiled function does what the specification says, and always returns | [proofs/anneal](../proofs/anneal), [ci.yml](../.github/workflows/ci.yml) |
| Tests | Each function against a plain version of the same rule | [tests](../tests) |
| Benchmark | How long a decision takes | [decisions.rs](../benches/decisions.rs) |

[How far to trust the proofs](ASSURANCE.md) says what they do not cover.
