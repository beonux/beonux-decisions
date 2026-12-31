<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

<p align="center">
  <img src="https://cloudcdn.pro/beonux-icons/v1/logos/beonux-icons.svg" alt="beonux b logo" width="128" />
</p>

<h1 align="center">beonux-decisions</h1>

<p align="center">
  The decisions Beonux makes about versions, updates and disks, written in Rust and checked against proofs.
</p>

<p align="center">
  <a href="https://github.com/beonux/beonux-decisions/actions"><img src="https://img.shields.io/github/actions/workflow/status/beonux/beonux-decisions/ci.yml?event=pull_request&amp;style=for-the-badge&amp;logo=github" alt="Build" height="28" /></a>
  <a href="https://github.com/beonux/beonux-decisions/tree/main"><img src="https://img.shields.io/badge/source-v0.0.1-fc8d62?style=for-the-badge&amp;logo=github" alt="Source v0.0.1" height="28" /></a>
  <a href="DEVELOPMENT.md"><img src="https://img.shields.io/badge/docs-guide-4349C8?style=for-the-badge&amp;labelColor=555555&amp;logo=readthedocs" alt="Docs" height="28" /></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/beonux/beonux-decisions"><img src="https://img.shields.io/ossf-scorecard/github.com/beonux/beonux-decisions?style=for-the-badge&amp;label=OpenSSF%20Scorecard&amp;logo=openssf" alt="OpenSSF Scorecard" height="28" /></a>
  <a href="https://www.bestpractices.dev/projects/19062"><img src="https://img.shields.io/cii/percentage/19062?style=for-the-badge&amp;label=OpenSSF%20Best%20Practices&amp;logo=openssf" alt="OpenSSF Best Practices" height="28" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue.svg?style=for-the-badge" alt="License: MIT or Apache-2.0" height="28" /></a>
  <a href="#requirements"><img src="https://img.shields.io/badge/Rust-93450a.svg?style=for-the-badge&amp;logo=rust" alt="Rust" height="28" /></a>
</p>

<p align="center">
  <img src="https://cloudcdn.pro/beonux-shell/v1/images/demo-1200-0.0.1.webp" alt="The Beonux desktop: the launcher and the control centre open, then the look changes from dark to light." width="100%" />
</p>

---

## Contents

**Getting started**

- [Install](#install)
- [Requirements](#requirements)
- [Quick Start](#quick-start)

**The beonux-decisions ecosystem**

- [The beonux-decisions ecosystem](#the-beonux-decisions-ecosystem)

**Library reference**

- [Capabilities at a glance](#capabilities-at-a-glance)
- [Ecosystem comparison](#ecosystem-comparison)
- [Benchmarks](#benchmarks)
- [Features](#features)
- [Configuration](#configuration)
- [Examples](#examples)

**Operational**

- [When not to use beonux-decisions](#when-not-to-use-beonux-decisions)
- [Development](#development)
- [Security](#security)
- [Documentation](#documentation)
- [Stability guarantees](#stability-guarantees)
- [License](#license)

---

## Install

This is a Rust library for the other Beonux repositories. It is not on crates.io. Depend on an exact commit:

```toml
[dependencies]
beonux-decisions = { git = "https://github.com/beonux/beonux-decisions", rev = "<commit>" }
```

---

## Requirements

Rust 1.85 or later, which is that of Debian Stable. CI tests with it, and it goes up only when a release says so in the changelog. The library has no dependencies and does not use the standard library. Running the tests also needs Make and Python 3. Checking the proofs needs x86-64 Linux; see [Development](#development).

---

## Quick Start

Ask whether a disk may be erased. A disk that something still uses is refused:

```rust
use beonux_decisions::may_erase;

let (whole, read_only, in_use) = (true, false, true);
assert!(!may_erase(whole, read_only, in_use, 64_000_000_000, 32_212_254_720));
```

[Using the decisions](docs/USER-MANUAL.md) shows each one in the same way. `make test` runs every example of both pages.

---

## The beonux-decisions ecosystem

Start with the [Beonux website](https://beonux.com/) for a tour of the desktop, or read the [USB guide](https://github.com/beonux/beonux-core/blob/main/docs/LIVE-ISO.md) to try it on your computer.

| Component | Purpose | Use case |
| :--- | :--- | :--- |
| [beonux.github.io](https://github.com/beonux/beonux.github.io) | The website, beonux.com. | Discover |
| [beonux-wiki](https://github.com/beonux/beonux-wiki) | The handbook, from the first start to troubleshooting. | Discover |
| [beonux-typography](https://github.com/beonux/beonux-typography) | How Beonux uses type, as a website in English and French. | Discover |
| [beonux-core](https://github.com/beonux/beonux-core) | The system image, its installer and its image tests. | Install |
| [beonux-mac](https://github.com/beonux/beonux-mac) | A Mac app that puts Beonux beside macOS. In preparation. | Install |
| [beonux-iso](https://github.com/beonux/beonux-iso) | The earlier builder of a live USB key. Archived: beonux-core does this now. | Install |
| [beonux-calamares](https://github.com/beonux/beonux-calamares) | The earlier graphical installer. Archived: beonux-core does this now. | Install |
| [beonux-shell](https://github.com/beonux/beonux-shell) | The top bar, dock, launcher, control centre and lock screen. | Desktop |
| [beonux-makiniri](https://github.com/beonux/beonux-makiniri) | The window manager of Beonux, and a Mac app with the same layout. | Desktop |
| [beonux-settings](https://github.com/beonux/beonux-settings) | System Settings, one app for every setting. | Desktop |
| [beonux-ai](https://github.com/beonux/beonux-ai) | The offline assistant, off until you turn it on. | Desktop |
| [beonux-fonts](https://github.com/beonux/beonux-fonts) | Beonux Sans, its terminal cut, and fonts for other languages. | Desktop |
| [beonux-icons](https://github.com/beonux/beonux-icons) | The icons, for light and dark. | Desktop |
| [beonux-wallpapers](https://github.com/beonux/beonux-wallpapers) | The wallpapers, each for light and dark. | Desktop |
| [beonux-plymouth](https://github.com/beonux/beonux-plymouth) | The picture while the computer starts. | Desktop |
| [beonux-common](https://github.com/beonux/beonux-common) | The code that the Beonux apps share. In preparation. | Apps |
| [beonux-preview](https://github.com/beonux/beonux-preview) | Pictures and PDF files. In preparation. | Apps |
| [beonux-video](https://github.com/beonux/beonux-video) | Video Player. In preparation. | Apps |
| [beonux-music](https://github.com/beonux/beonux-music) | Audio Player. In preparation. | Apps |
| [beonux-terminal](https://github.com/beonux/beonux-terminal) | Terminal, for people who type commands. In preparation. | Apps |
| [beonux-calculator](https://github.com/beonux/beonux-calculator) | Calculator, with exact fractions, units and a list of sums. In preparation. | Apps |
| [beonux-calendar](https://github.com/beonux/beonux-calendar) | Calendar, kept in one file on the computer. In preparation. | Apps |
| [beonux-clock](https://github.com/beonux/beonux-clock) | Clock: world times, alarms, a stopwatch and timers. In preparation. | Apps |
| [beonux-qr](https://github.com/beonux/beonux-qr) | QR codes, as a Rust library. | System |
| [beonux-passkey](https://github.com/beonux/beonux-passkey) | Passkeys kept on the computer. In preparation. | System |
| [beonux-inventory](https://github.com/beonux/beonux-inventory) | Search everything that Beonux is made of. | System |
| [beonux-decisions](https://github.com/beonux/beonux-decisions) | The rules for updates and for going back, with their proofs. | System |
| [beonux-upgrade](https://github.com/beonux/beonux-upgrade) | Updates: look for one, try it, keep it or go back. | Maintenance |
| [beonux-recovery](https://github.com/beonux/beonux-recovery) | Tools that repair a computer that does not start. | Maintenance |
| [beonux-press](https://github.com/beonux/beonux-press) | Pictures, artwork and facts for reviewers. | Project |
| [beonux-i18n](https://github.com/beonux/beonux-i18n) | The words of every translation, their style rules and one check. | Project |
| [.github](https://github.com/beonux/.github) | The page of the organisation and the rules of the community. | Project |

---

## Capabilities at a glance

| Decision | Function | Status |
| :--- | :--- | :--- |
| Which of two versions is newer | `version_rank` | Proved |
| Which system a rollback starts | `is_fallback` | Proved |
| Whether an image is the one that its maker signed | `is_signed_image` | Proved |
| Whether a new system has passed its trial | `has_passed_trial` | Proved |
| Whether a disk may be erased | `may_erase` | Proved |
| Whether search may read a file | `may_read` | Proved |
| Whether a version is offered after one has failed | `may_offer` | Proved |

---

## Ecosystem comparison

| Repository | What it does | Checked by |
| :--- | :--- | :--- |
| beonux-decisions | Decides | Tests, and proofs about the compiled code |
| [beonux-upgrade](https://github.com/beonux/beonux-upgrade) | Reads the system and carries out updates | Tests, and proofs about a separate model |

---

## Benchmarks

`make bench` measures every decision a million times, and prints the fastest of five rounds. On a MacBook Air with an M1 chip each took between 1 and 5 billionths of a second. Each is a few operations on numbers, without a loop and without memory of its own.

---

## Features

### The proof is about the code that ships

It is easy to prove something about a description of a program and then ship a program that does something else. Here, [Anneal](https://github.com/google/anneal) takes the Rust compiler's own output for this crate and checks the proof against that. If someone changes the code so that it no longer does what the specification says, CI fails.

### A rollback only goes back

After a rollback from 0.0.2 to 0.0.1, the newer system is still on the disk and still marked good. `is_fallback` will not choose it, so a second rollback cannot undo the first by surprise.

### Small enough to read

Each function takes plain numbers and returns an answer. It cannot open a file, start a program or run out of memory. [Spec.lean](proofs/anneal/Spec.lean) says what each one must do.

---

## Configuration

None. The caller passes everything a function needs.

---

## Examples

```rust
use beonux_decisions::version_rank;

let dev = version_rank(0, 0, 1, 51); // 0.0.1-dev.51
let release = version_rank(0, 0, 1, u32::MAX); // 0.0.1
let next = version_rank(0, 0, 2, 1); // 0.0.2-dev.1
assert!(dev < release && release < next);
```

---

## When not to use beonux-decisions

This is not the operating system. It is a small library that says yes or no. The desktop image is built in [beonux-core](https://github.com/beonux/beonux-core), and the live USB in [beonux-iso](https://github.com/beonux/beonux-iso).

Do not use it to read version text: it takes numbers that have already been read. It is written for Beonux, so other projects are better served by a general version library.

---

## Development

```sh
make test
make anneal-setup
make anneal
```

The last two need x86-64 Linux. CI runs them on every push. See [DEVELOPMENT.md](DEVELOPMENT.md).

---

## Security

A proof covers what its specification says and nothing more. Anneal is an early release, and its authors say it is not yet a trustworthy judge of whether a program is correct. [How far to trust the proofs](docs/ASSURANCE.md) lists what is and is not covered.

Fuzzers compare every decision with a second, slower way to reach it, on random numbers. They run for each pull request, and every night from the first release on. `make test` replays the numbers that were kept.

Report vulnerabilities through the [beonux-decisions security policy](SECURITY.md), not in public issues.

---

## Documentation

- [Using the decisions](docs/USER-MANUAL.md)
- [The library](src/lib.rs)
- [What each function must do](proofs/anneal/Spec.lean)
- [How far to trust the proofs](docs/ASSURANCE.md)
- [How it is built](docs/ARCHITECTURE.md), and [why it is so](docs/adr/README.md)
- [What it takes from others](docs/DEPENDENCIES.md)
- [For packagers](docs/PACKAGING.md)
- [Check who signed it](docs/VERIFYING.md)
- [The Beonux plan](https://github.com/beonux/beonux-core/blob/main/docs/IMPLEMENTATION-PLAN.md)

---

## Stability guarantees

None before 0.1.0. Pin an exact commit.

---

## License

Dual-licensed under [MIT](LICENSES/MIT.txt) or [Apache 2.0](LICENSES/Apache-2.0.txt), at your option. The [Beonux icons licence](https://github.com/beonux/beonux-icons/blob/main/LICENSE) sets separate terms for artwork.
