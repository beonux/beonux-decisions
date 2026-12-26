# Contributing to beonux-decisions

1. Branch from `main` as `feat/v<next-version>` (never commit directly to `main`).
2. Say what the function must do in `proofs/anneal/Spec.lean`, then write the function, then the proof.
3. Run `make test` locally. Run `make anneal` too if you have x86-64 Linux; CI runs it either way.
4. Add no dependencies.
5. Open a pull request against `main`.
