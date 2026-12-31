# Development (beonux-decisions)

| Command | What it does | Needs |
| :--- | :--- | :--- |
| `make test` | Format, lint, documentation, README and tests | Rust, Python 3 |
| `make coverage` | Fails when a line of a Python program, or a region of the Rust code, never runs in a test | Python 3.12, the llvm-tools of Rust |
| `make complexity` | Fails when a function is harder to read than the limits allow | rust-code-analysis-cli 0.0.25 |
| `make fuzz` | Compares each decision with a slower way to reach it, on random numbers | cargo-fuzz, nightly Rust |
| `make bench` | How long each decision takes | Rust |
| `make anneal-setup` | Installs the Anneal version this repository uses | x86-64 Linux, about 5 GB of disk |
| `make anneal` | Checks the compiled code against the proofs | `make anneal-setup` first |

On a Mac, let CI run `make anneal`. A container does not help on Apple silicon: Anneal refuses to run under Rosetta.

See [docs/ASSURANCE.md](docs/ASSURANCE.md) for how to read the result, and `AGENTS.md` for repository rules.
