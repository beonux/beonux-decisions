# SPDX-FileCopyrightText: 2026 Sebastien Rousseau and Beonux contributors
# SPDX-License-Identifier: MIT OR Apache-2.0
"""The files of a release: their checksums, their notes and their list of parts."""

import contextlib
import io
import json
import os
import runpy
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
NAME = "beonux-decisions"


def told(script: str) -> tuple[object, str]:
    """How a script ends that is started by itself, and what it prints."""
    out = io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(io.StringIO()):
        try:
            runpy.run_path(str(ROOT / "scripts" / script), run_name="__main__")
        except SystemExit as end:
            return end.code, out.getvalue()
    raise AssertionError("a script ends with a status")


class TestReleaseFiles(unittest.TestCase):
    """What the program of a release writes on this computer."""

    def setUp(self) -> None:
        """A folder for the files, with the source of this commit in it."""
        self.dist = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.assertEqual(self.make("source").returncode, 0)

    def make(self, part: str) -> subprocess.CompletedProcess[str]:
        """Write one part of the release."""
        call = ["bash", str(ROOT / "scripts/release.sh"), NAME, part]
        return subprocess.run(call, capture_output=True, text=True, env=os.environ | {"DIST": str(self.dist)}, check=False)

    def test_the_checksums_name_the_source_and_the_list_of_parts(self) -> None:
        """Two files, because the library takes no crate of anybody."""
        said = self.make("sums")
        self.assertEqual(said.returncode, 0, said.stderr)
        named = [line.split()[1] for line in (self.dist / "SHA256SUMS").read_text(encoding="utf-8").splitlines()]
        self.assertEqual(named, [f"{NAME}-0.0.1.cdx.json", f"{NAME}-0.0.1.spdx.json", f"{NAME}-0.0.1.tar.gz"])

    def test_the_notes_carry_the_highlights_of_the_changelog(self) -> None:
        """They stand beside the checksums. A part that is not there is an error."""
        self.make("sums")
        said = self.make("notes").stdout
        self.assertIn("## Highlights", said)
        self.assertIn(f"  {NAME}-0.0.1.tar.gz\n", said)
        self.assertEqual(self.make("nothing").returncode, 2)


class TestPartsOfRelease(unittest.TestCase):
    """What a release says is in it."""

    def test_the_library_is_the_only_part_of_its_release(self) -> None:
        """The same bytes twice, and no crate of anybody else."""
        with mock.patch.dict(os.environ, {"SOURCE_DATE_EPOCH": "0"}):
            status, said = told("sbom.py")
            self.assertEqual((status, said), told("sbom.py"))
        self.assertEqual(status, 0)
        listed = json.loads(said)
        self.assertEqual([part["name"] for part in listed["packages"]], [NAME])
        self.assertEqual(listed["creationInfo"]["created"], "1970-01-01T00:00:00Z")

    def test_a_crate_of_somebody_else_would_show_its_checksum(self) -> None:
        """There is none today. Two that need the same one name it once, and what only a test needs is left out."""
        parts = runpy.run_path(str(ROOT / "scripts/sbom.py"))
        needs = [{"pkg": "c", "dep_kinds": [{"kind": None}]}, {"pkg": "d", "dep_kinds": [{"kind": "dev"}]}]
        nodes = [{"id": "a", "deps": needs}, {"id": "b", "deps": needs}, {"id": "c", "deps": []}]
        seen, links = parts["needed_by"]({"workspace_members": ["a", "b"], "resolve": {"nodes": nodes}})
        self.assertEqual((seen, links), (["a", "b", "c"], [("a", "c", "normal"), ("b", "c", "normal")]))
        crate = {"name": "c", "version": "1.0.0", "license": "MIT/Apache-2.0", "source": "registry+x"}
        entry = parts["describe"](crate, "SPDXRef-c", "", {("c", "1.0.0"): "0" * 64})
        self.assertEqual(entry["downloadLocation"], "https://crates.io/api/v1/crates/c/1.0.0/download")
        self.assertEqual(entry["checksums"][0]["checksumValue"], "0" * 64)
        from_git = parts["source_of"]({"source": "git+https://a.example/c?rev=1#abc"}, "")
        self.assertEqual(from_git, "git+https://a.example/c@abc")


class TestInventory(unittest.TestCase):
    """Every direct dependency has its reason."""

    def setUp(self) -> None:
        """The check as a table of its names."""
        self.check = runpy.run_path(str(ROOT / "scripts/check_inventory.py"))

    def test_each_kind_of_dependency_is_found(self) -> None:
        """Crates of others, actions, programs and images; not our own crates, and no option."""
        used = self.check["used_by"](
            {
                "Cargo.toml": '[dependencies]\ngtk = { package = "gtk4" }\nours = { path = "x" }\n'
                '[target.x.dev-dependencies]\nlibc = "1"\n',
                ".github/workflows/ci.yml": "- uses: actions/checkout@1\n- run: cargo install --locked one --version =1\n"
                "- run: docker run debian:trixie@sha256:0\n",
                ".devcontainer/Dockerfile": "FROM ubuntu:26.04@sha256:0\nRUN cargo install --git https://a.b/c two \\\n  --rev abc\n",
                "other.yml": "uses: nobody/nothing@1",
            }
        )
        self.assertEqual(used, {"gtk4", "libc", "actions/checkout", "one", "debian", "ubuntu", "two"})

    def test_each_difference_with_the_page_is_named(self) -> None:
        """One without a line, one that is gone and one without a reason."""
        page = "| `a` | 1 | It draws the window |\n| `b` | 1 | needed |\n"
        self.assertEqual(
            self.check["faults_in"](page, {"a", "c"}),
            [
                "c has no line in docs/DEPENDENCIES.md",
                "b is in docs/DEPENDENCIES.md, and nothing uses it",
                "b has no reason",
            ],
        )

    def test_the_page_of_dependencies_names_every_one(self) -> None:
        """The check passes when it is started by itself."""
        status, said = told("check_inventory.py")
        self.assertEqual(status, 0, said)


if __name__ == "__main__":
    unittest.main()
