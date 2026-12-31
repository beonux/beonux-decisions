#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau and Beonux contributors
# SPDX-License-Identifier: MIT OR Apache-2.0

# Rehearse a release up to its last step, and send nothing anywhere. The files are made twice and
# have to be the same. Then the source is unpacked and tested, without a network and without Git.
set -euo pipefail

name=beonux-decisions
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for turn in first second; do
    for part in source sums notes; do
        DIST="$work/$turn" scripts/release.sh "$name" "$part" > "$work/$turn-$part"
    done
done
diff -r "$work/first" "$work/second"
diff "$work/first-notes" "$work/second-notes"
version=$(python3 -I scripts/check_versions.py --print)
tar -C "$work" -xf "$work/first/$name-$version.tar.gz"
cargo test --quiet --offline --locked --manifest-path "$work/$name-$version/Cargo.toml" --target-dir "$work/target"
cat "$work/first-notes"
echo "release: $name $version was made twice, is the same, and its source passes its tests"
