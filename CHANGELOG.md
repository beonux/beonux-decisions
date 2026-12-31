# Changelog

All notable changes to this project will be documented in this file.

## [0.0.1] - Unreleased

### Highlights

* **Proved where a mistake would hurt**: which disk may be erased and which system starts are small functions, and their compiled code is checked against proofs.
* **In doubt, no**: every decision refuses when a fact is missing.
* **Nothing from outside**: the library takes no other crate, not even the standard library of Rust.

### Changes

- `make check` refuses a page that shows a command which the Makefile does not know.
- A page shows how to use each decision, and the tests run every example of it and of the README.
- `make check` looks at the form and the spelling of the pages.
- No function is over a limit any more.
- A release brings its list of parts in both usual forms, SPDX and CycloneDX.
- `make release` rehearses a release: it makes the files twice, compares them, and tests the source by itself. A signed tag makes a draft, and the owner publishes it.
- `KEYS.asc` has the owner's keys, and `docs/VERIFYING.md` says how to check a commit, a tag and a file with them.
- `docs/DEPENDENCIES.md` gives the reason for each tool from elsewhere, and `make check` fails when one has none.
- Four decision records in `docs/adr/`, a page for packagers, and a container that has everything `make test` needs. CI builds the container and uses it.
- A security report gets an answer within 14 days.
- A check for functions that are hard to read (`make complexity`), of every Rust and Python file. The one that is over a limit may not get worse.
- Compare each decision with a second, slower way to reach it, on random numbers. ClusterFuzzLite does it for every pull request and each night, and `make test` replays the inputs that were kept.
- Fail when a region of the Rust code never runs in a test. All 39 do.
- The crate says what crates.io shows: its page, its words and its place. Nothing is published yet.
- Add `version_rank`, which puts versions in order, with a proof checked by Anneal.
- Add `has_passed_trial`, which says whether a new system may be kept, with a proof checked by Anneal.
- Add `is_fallback`, which chooses the system a rollback starts, with a proof checked by Anneal.
- Add `may_erase`, `is_signed_image` and `may_read`, which say whether a disk may be erased, whether an image is the signed one, and whether search may read a file, each with a proof checked by Anneal.
- Add `may_offer`, which keeps a version that failed its trial from being offered again, with a proof checked by Anneal.
- Every push looks for crates with a known fault, for files without a licence, and for scripts that are not laid out as ruff does.
- Follow standards v0.0.36. Diagrams say what they show, in light and dark, and a check keeps them so.
- Time every decision with `make bench`.
- Measure every Python script, also the ones that a test starts, and cover each of their lines with a test.
