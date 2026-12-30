# Changelog

All notable changes to this project will be documented in this file.

## [0.0.1] - Unreleased

- The crate says what crates.io shows: its page, its words and its place. Nothing is published yet.
- Add `version_rank`, which puts versions in order, with a proof checked by Anneal.
- Add `has_passed_trial`, which says whether a new system may be kept, with a proof checked by Anneal.
- Add `is_fallback`, which chooses the system a rollback starts, with a proof checked by Anneal.
- Add `may_erase`, `is_signed_image` and `may_read`, which say whether a disk may be erased, whether an image is the signed one, and whether search may read a file, each with a proof checked by Anneal.
- Add `may_offer`, which keeps a version that failed its trial from being offered again, with a proof checked by Anneal.
- Follow standards v0.0.27. Diagrams say what they show, in light and dark, and a check keeps them so.
- Time every decision with `make bench`.
- Measure every Python script, also the ones that a test starts, and cover each of their lines with a test.
