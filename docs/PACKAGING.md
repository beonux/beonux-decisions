<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# Packaging beonux-decisions

**There is nothing to install.** This is a library for Rust, and each program builds it into itself. So there is no `make install` and no recipe. A distribution meets this code inside the packages of [beonux-upgrade](https://github.com/beonux/beonux-upgrade) and of the installer in [beonux-core](https://github.com/beonux/beonux-core).

This page is for those who want to look at it, or build it alone. Nothing is released yet; the names below are those that a release will have.

## What a release has

| File | What it is |
| :--- | :--- |
| `beonux-decisions-VERSION.tar.gz` | The source with its proofs, as Git has it at the tag |
| `beonux-decisions-VERSION.spdx.json` | The list of parts. The library is the only one |
| `beonux-decisions-VERSION.cdx.json` | The same list in the second usual form, CycloneDX, for programs that read only that one |
| `SHA256SUMS` | The checksums of the files above |

[Check who signed it](VERIFYING.md) says how to compare the files with the tag and the signature.

## Licence and needs

`MIT OR Apache-2.0`, both in `LICENSES/`. The oldest Rust is 1.85, that of Debian Stable. CI tests with it on every push, and it goes up only when a release says so in the changelog. No other crate is needed, and no system library.

## Build and test without a network

```sh
tar xf beonux-decisions-0.0.1.tar.gz
cd beonux-decisions-0.0.1
cargo test --offline --locked
```

`make release` does the same before each release, from an archive that it made twice and compared. The proofs are not checked this way: that needs Anneal, on x86-64 Linux.
