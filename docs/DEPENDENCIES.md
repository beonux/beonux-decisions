<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# What beonux-decisions takes from others, and why

**The library takes nothing.** No crate, not even the standard library of Rust. It cannot change without [a new decision](adr/0001-no-dependency.md): Anneal does not check a crate that has a dependency.

`make check` compares the tables with a version with the files of the repository: a new dependency without a reason fails, and so does a line about one that is gone. A new one also needs the owner's yes, by name.

## For tests

| Name | Version | Why |
| :--- | :--- | :--- |
| `libfuzzer-sys` | 0.4 | Gives random numbers to every decision |
| `gcr.io/oss-fuzz-base/base-builder-rust` | by digest | Builds the fuzz target for ClusterFuzzLite |
| `google/clusterfuzzlite` | by commit | Runs the fuzz target on each pull request, and each night from the first release on |
| `rust-code-analysis-cli` | 0.0.25 | Measures how hard a function is to read |
| `cargo-deny` | 0.20.2 | Refuses a crate with a known fault or another licence |
| `ubuntu` | 26.04, by digest | The development container |

Anneal 0.2.0-alpha.19 checks the compiled code against the proofs. `make anneal-setup` installs it. `ruff`, in `.github/ruff.txt` with its checksum, checks our Python in CI. `reuse` 6.3.0, with `chardet` 7.8.0, checks that every file names its licence. Both run on GitHub only. GNU Make, Python 3 and the LLVM tools of Rust come with the system or with Rust.

## For CI and releases

| Name | Version | Why |
| :--- | :--- | :--- |
| `actions/checkout` | by commit | Fetches the source |
| `actions/upload-artifact` | by commit | Keeps the files of a release with the run |
| `actions/download-artifact` | by commit | Hands them to the next job |
| `actions/attest-build-provenance` | by commit | Signs who built the files of a release |
| `dtolnay/rust-toolchain` | by commit | Installs the current stable Rust |
| `github/codeql-action` | by commit | Looks for weaknesses, and takes the reports of the other scanners |
| `ossf/scorecard-action` | by commit | Measures how this repository is kept |

## Known faults in these

The library takes nothing, so no fault of another crate can reach it. `fuzz/Cargo.lock` holds the only crates of others, and Dependabot reports a known fault in one of them. `cargo deny check` looks for them too, on every push.
