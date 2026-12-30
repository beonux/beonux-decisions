<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# Threat model (beonux-decisions)

## What is protected

A wrong answer here can erase a disk, start a damaged system, keep one that does not work, or let search read a private file. The library takes only numbers, so nobody can break into it with a file. The danger is a wrong rule, or a right rule that is asked wrongly.

[Figure 1 of the architecture](ARCHITECTURE.md) shows the border between the program that asks and the decision.

## Threats

| # | Threat | What stops it | Shown by |
| :--- | :--- | :--- | :--- |
| T1 | An unknown fact leads to a dangerous yes | Doubt means no: a disk that may be in use, a list that could not be read, permissions that are damaged | `may_erase`, `has_passed_trial` and `may_read` in [Spec.lean](../proofs/anneal/Spec.lean); [safety.rs](../tests/safety.rs), [has_passed_trial.rs](../tests/has_passed_trial.rs) |
| T2 | A rollback starts a newer, a failed or an untried system | Only a good and older copy is started | `is_fallback` in the same specification; [is_fallback.rs](../tests/is_fallback.rs) |
| T3 | An older version passes as a newer one | The rank follows the order of versions exactly | `version_rank` in the same specification; [version_rank.rs](../tests/version_rank.rs) |
| T4 | A changed image is taken for a signed one | The signature is good, one image fits, and all 256 bits are equal | `is_signed_image` in the same specification; [safety.rs](../tests/safety.rs) |
| T5 | A version that failed is offered again and again | It is refused, and the next one is offered | `may_offer` in the same specification; [may_offer.rs](../tests/may_offer.rs) |
| T6 | Strange numbers make a function stop or overflow | Every function always returns | the same specification |
| T7 | Somebody changes a rule without anyone noticing | CI runs the proofs on every push, and they fail when the rule differs | [ci.yml](../.github/workflows/ci.yml) |
| T8 | A package from outside brings something bad | There is none | [Cargo.lock](../Cargo.lock) |

## What is not stopped

- **Wrong facts.** The program that asks reads the disks, the signature and the state of the system. If it is wrong, so is the outcome.
- **A program that does not ask.** Nothing forces a program to use this library.
- **An attacker with the rights of the system.** They need no decision from here.
- **A wrong specification.** A proof cannot say whether the specification asks for the right thing.
- **The tools.** Anneal is an early release, and the last steps of the compiler are not covered.

[How far to trust the proofs](ASSURANCE.md) has the full list.

## Reports

An input for which a function gives a dangerous answer is a vulnerability. [SECURITY.md](../SECURITY.md) says how to report it in private.
