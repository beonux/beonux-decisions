# Contributing to beonux-decisions

1. Branch from `main` as `feat/v<next-version>` (never commit directly to `main`).
2. Say what the function must do in `proofs/anneal/Spec.lean`, then write the function, then the proof.
3. Run `make test` locally. Run `make anneal` too if you have x86-64 Linux; CI runs it either way.
4. Add no dependencies.
5. Sign each commit, and end its message with your own `Signed-off-by:` line: `git commit -S -s`. With that line you say that you may give us the work, as the [Developer Certificate of Origin](https://developercertificate.org/) puts it.
6. Open a pull request against `main`.
