# Development (beonux-decisions)

| Command | What it does | Needs |
| :--- | :--- | :--- |
| `make test` | Format, lint, documentation, README and tests | Rust, Python 3 |
| `make anneal-setup` | Installs the Anneal version this repository uses | x86-64 Linux, about 5 GB of disk |
| `make anneal` | Checks the compiled code against the proofs | `make anneal-setup` first |

On a Mac, let CI run `make anneal`. A container does not help on Apple silicon: Anneal refuses to run under Rosetta.

See [docs/ASSURANCE.md](docs/ASSURANCE.md) for how to read the result, and `AGENTS.md` for repository rules.
