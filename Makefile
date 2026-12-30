.PHONY: check docs test bench coverage anneal-setup anneal clean

ANNEAL_VERSION := 0.2.0-alpha.19

check:
	@python3 scripts/check-diagrams.py
	@python3 scripts/check-readme.py
	@python3 scripts/check-name.py
	@python3 scripts/check_names.py
	@cargo fmt --check
	@cargo clippy --all-targets -- -D warnings

docs:
	@RUSTDOCFLAGS="-D warnings -D missing-docs" cargo doc --no-deps

test: check docs
	@cargo test

bench:
	@cargo bench --quiet --bench decisions

coverage:
	@python3 scripts/coverage.py

# x86-64 Linux only. Downloads about 900 MB the first time.
anneal-setup:
	@cargo install --locked cargo-anneal@$(ANNEAL_VERSION)
	@cargo anneal setup </dev/null

anneal:
	@mkdir -p target
	@cargo anneal verify --request proofs/anneal/request.json --receipt-out target/anneal-receipt.json </dev/null

clean:
	@cargo clean
