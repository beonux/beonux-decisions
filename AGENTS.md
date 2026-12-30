# beonux-decisions Agent Instructions

This crate holds the decisions beonux makes about versions, updates and disks. Other repositories do the work; they ask this crate what to do.

Until the owner says that 0.0.1 is ready and merges its pull request to `origin/main`, keep all release work on `feat/v0.0.1`. It has no date. Do not increment the release version or merge that pull request before then.

- **Versioning:** Starts at `0.0.1` and increments by `0.0.1`.
- **Branching:** Work on `feat/v<next-version>`; `main` stays empty until PR merge.
- **Verification:** Always run `make test` after changes, and `make anneal` after a change to `src/` or `proofs/`. `make anneal` needs x86-64 Linux; CI runs it on every push.
- **Specification first:** Write what a function must do in `proofs/anneal/Spec.lean` before writing the function. Never weaken a specification to get a proof through.
- **Every public function is proved.** No `sorry`, no `axiom`, no `unsafe`, and no Anneal flag that marks a receipt as incomplete.
- **Pure code only:** `no_std`, no allocation, no files, no clock, no processes.
- **No dependencies.** Anneal cannot check a crate that has any.
- **No `[profile]`, `[lints]` or `[patch]`** in `Cargo.toml`. Anneal refuses them.

After `make test`, leave `LICENSE*` and `proofs/anneal/request.json` alone unless the task is about them.
