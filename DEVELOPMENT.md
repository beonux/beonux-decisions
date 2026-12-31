# Development (beonux-decisions)

| Command | What it does | Needs |
| :--- | :--- | :--- |
| `make test` | Format, lint, documentation, README and tests | Rust, Python 3 |
| `make coverage` | Fails when a line of a Python program, or a region of the Rust code, never runs in a test | Python 3.12, the llvm-tools of Rust |
| `make complexity` | Fails when a function is harder to read than the limits allow | rust-code-analysis-cli 0.0.25 |
| `make fuzz` | Compares each decision with a slower way to reach it, on random numbers | cargo-fuzz, nightly Rust |
| `make release` | Rehearses a release: the files twice, compared, and the source tested by itself. Sends nothing | Rust, Python 3, Git |
| `make bench` | How long each decision takes | Rust |
| `ruff check .` and `ruff format --check .` | Lints the scripts and looks at their layout | ruff 0.17.8 |
| `shellcheck scripts/*.sh` | Lints the shell scripts | shellcheck |
| `reuse lint` | Fails when a file does not name its licence | reuse 6.3.0 |
| `cargo +1.85.1 test --locked` | The tests with the oldest Rust that is supported | Rust 1.85.1 |
| `cargo deny check` | Fails on a crate with a known fault or another licence | cargo-deny 0.20.2 |
| `cargo deny --manifest-path fuzz/Cargo.toml --config deny.toml check advisories sources` | The same for the known faults of the fuzz target | cargo-deny 0.20.2 |
| `make anneal-setup` | Installs the Anneal version this repository uses | x86-64 Linux, about 5 GB of disk |
| `make anneal` | Checks the compiled code against the proofs | `make anneal-setup` first |

CI runs all of these, with two differences: random numbers come from ClusterFuzzLite there, and the release is rehearsed when one of its files changes. On a Mac, let CI run `make anneal`. A container does not help on Apple silicon: Anneal refuses to run under Rosetta.

An editor that knows containers opens `.devcontainer`, which has what `make test`, `make coverage`, `make complexity` and `make release` need. CI builds it and runs `make test` in it.

## A release

1. `feat/v<next>` holds everything for the release. All checks of its commit have passed.
2. The changelog has two to four highlights below the version. `make release` shows the text that will stand beside the files.
3. The owner signs the tag and pushes it. `release.yml` checks the signature, makes the files and a draft on GitHub.
4. The owner reads the draft and publishes it. Nothing goes to crates.io: [the decision](docs/adr/0003-by-commit-and-not-from-a-registry.md).

See [docs/ASSURANCE.md](docs/ASSURANCE.md) for how to read the result, and `AGENTS.md` for repository rules.
