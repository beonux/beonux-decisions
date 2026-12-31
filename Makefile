.PHONY: complexity check docs test release bench coverage fuzz anneal-setup anneal clean

ANNEAL_VERSION := 0.2.0-alpha.19

# How hard each function is to read. Needs rust-code-analysis-cli 0.0.25.
complexity:
	@python3 -I scripts/complexity_check.py

check:
	@python3 scripts/check-diagrams.py
	@python3 scripts/check-readme.py
	@python3 scripts/check-name.py
	@python3 scripts/check_names.py
	@python3 -I scripts/check_links.py
	@python3 -I scripts/check_snippets.py
	@python3 -I scripts/check_form.py
	@python3 -I scripts/check_spelling.py
	@python3 -I scripts/check_versions.py
	@python3 -I scripts/check_inventory.py
	@bash -n scripts/release.sh scripts/try_release.sh
	@python3 scripts/check_unsafe.py
	@cargo fmt --check
	@cargo fmt --manifest-path fuzz/Cargo.toml -- --check
	@cargo clippy --all-targets -- -D warnings
	@cargo clippy --manifest-path fuzz/Cargo.toml --locked -- -D warnings

docs:
	@RUSTDOCFLAGS="-D warnings -D missing-docs" cargo doc --no-deps

test: check docs
	@cargo test

# Everything a release does, up to the last step. It sends nothing. Needs sha256sum.
release:
	@scripts/try_release.sh

bench:
	@cargo bench --quiet --bench decisions

coverage:
	@python3 scripts/coverage.py
	@python3 scripts/coverage_rust.py beonux-decisions

# Random numbers for every decision. Needs cargo-fuzz and nightly Rust. `make test` replays what was found.
fuzz:
	@cargo +nightly fuzz run -a rules -- -max_total_time=20 -max_len=1500

# x86-64 Linux only. Downloads about 900 MB the first time.
anneal-setup:
	@cargo install --locked cargo-anneal@$(ANNEAL_VERSION)
	@cargo anneal setup </dev/null

anneal:
	@mkdir -p target
	@cargo anneal verify --request proofs/anneal/request.json --receipt-out target/anneal-receipt.json </dev/null

clean:
	@cargo clean
