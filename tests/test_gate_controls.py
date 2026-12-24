# SPDX-FileCopyrightText: Cong Phap
# SPDX-License-Identifier: LicenseRef-Proprietary
"""Catalog refusals, isolated gate processes and the compiled JavaScript boundary of information_size."""

import contextlib
import io
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from typing import Any
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import verify_catalog as catalog
from process_tools import GateToolError, process_owner, run

ROOT = Path(__file__).resolve().parents[1]


class ProcessControls(unittest.TestCase):
    def setUp(self) -> None:
        scratch = ROOT / "_scratch/tests"
        scratch.mkdir(parents=True, exist_ok=True)
        self.directory = tempfile.TemporaryDirectory(dir=scratch)
        self.addCleanup(self.directory.cleanup)
        self.root = Path(self.directory.name)
        self.producer = self.root / "producer"
        self.producer.mkdir()
        (self.producer / "input").write_text("process control\n", encoding="utf-8")
        run(["git", "init", "--quiet"], root=self.producer)
        run(["git", "add", "."], root=self.producer)
        run(
            [
                "git",
                "-c",
                "commit.gpgsign=false",
                "-c",
                "user.name=Cong Phap",
                "-c",
                "user.email=phapnnc@daidung.vn",
                "commit",
                "--quiet",
                "-m",
                "Process control",
            ],
            root=self.producer,
        )
        self.head = run(["git", "rev-parse", "HEAD"], root=self.producer).strip()

    def test_child_git_context_is_isolated(self) -> None:
        before = (self.producer / ".git/config").read_bytes()
        child = self.root / "child"
        child.mkdir()
        with patch.dict(
            os.environ,
            {"GIT_DIR": str(self.producer / ".git"), "GIT_WORK_TREE": str(self.producer)},
        ):
            run(["git", "init", "--bare", "--quiet"], root=child)
        self.assertEqual((self.producer / ".git/config").read_bytes(), before)
        self.assertTrue((child / "HEAD").is_file())

    def test_missing_reviewed_owner_refuses_before_child(self) -> None:
        marker = self.root / "marker"
        command = [
            sys.executable,
            "-c",
            "from pathlib import Path; Path('marker').write_text('observed')",
        ]
        run(command, root=self.root)
        self.assertEqual(marker.read_text(), "observed")
        with patch.dict(os.environ, {"REPO_SEED": ""}), self.assertRaises(GateToolError):
            run(
                [sys.executable, "-c", "from pathlib import Path; Path('refused').touch()"],
                root=self.root,
            )
        self.assertFalse((self.root / "refused").exists())

    def test_transient_transport_retries_then_reads_real_remote(self) -> None:
        owner = process_owner()
        original = owner.subprocess.run
        attempts = 0

        def child(command: list[str], **arguments: Any) -> subprocess.CompletedProcess[str]:
            nonlocal attempts
            attempts += 1
            if attempts == 1:
                raise subprocess.CalledProcessError(
                    1, command, output="", stderr="Could not resolve host"
                )
            return original(command, **arguments)

        with (
            patch.object(owner.subprocess, "run", side_effect=child),
            patch.object(owner.time, "sleep") as sleep,
        ):
            result = run(
                ["git", "ls-remote", str(self.producer), "HEAD"], root=self.root, network=True
            )
        self.assertIn(self.head, result)
        self.assertEqual(attempts, 2)
        sleep.assert_called_once_with(1)

    def test_real_refusal_does_not_retry(self) -> None:
        owner = process_owner()
        with patch.object(owner.time, "sleep") as sleep, self.assertRaises(GateToolError):
            run(
                ["git", "ls-remote", str(self.root / "absent"), "HEAD"],
                root=self.root,
                network=True,
            )
        sleep.assert_not_called()


class CatalogControls(unittest.TestCase):
    def test_unlabelled_ghost_factor_and_test_citation_refusals(self) -> None:
        scratch = ROOT / "_scratch/tests"
        scratch.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=scratch) as directory:
            root = Path(directory)
            for name in ["src", "test", "docs/features"]:
                shutil.copytree(ROOT / name, root / name)
            entry = root / "docs/features/feat.units.information_size.v1.toml"
            original = entry.read_text(encoding="utf-8")
            with patch.object(catalog, "REPO", root):
                with contextlib.redirect_stdout(io.StringIO()):
                    self.assertEqual(catalog.main(), 0)
                for value, expected in [
                    (
                        original.replace("schema_version = 1", "schema_version = true"),
                        "schema_version",
                    ),
                    (original.replace('brands = ["Bytes"]', 'brands = ["Ghost"]'), "brand Ghost"),
                    (
                        original.replace("1024.0 byte-base", "1023.0 byte-base"),
                        "claim does not state",
                    ),
                    (
                        original.replace("information_size_byte_base_test", "absent_golden_test"),
                        "cited test does not exist",
                    ),
                    (
                        original.replace("feat.units.information_size.v1", "feat.units.ghost.v1"),
                        "does not match filename",
                    ),
                ]:
                    entry.write_text(value, encoding="utf-8")
                    output = io.StringIO()
                    with contextlib.redirect_stdout(output):
                        self.assertEqual(catalog.main(), 1)
                    self.assertIn(expected, output.getvalue())
                entry.write_text(original, encoding="utf-8")
                unlabelled = root / "src/gunit/uncatalogued.gleam"
                unlabelled.write_text(
                    "pub opaque type Uncatalogued { Uncatalogued(value: Float) }\n",
                    encoding="utf-8",
                )
                output = io.StringIO()
                with contextlib.redirect_stdout(output):
                    self.assertEqual(catalog.main(), 1)
                self.assertIn("modules have no catalog entry", output.getvalue())

    def test_an_edited_generated_module_refuses(self) -> None:
        scratch = ROOT / "_scratch/tests"
        scratch.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=scratch) as directory:
            root = Path(directory)
            for name in ["src", "test", "docs/features"]:
                shutil.copytree(ROOT / name, root / name)
            module = root / "src/gunit/information_size.gleam"
            module.write_bytes(module.read_bytes() + b"// edited by hand\n")
            output = io.StringIO()
            with patch.object(catalog, "REPO", root), contextlib.redirect_stdout(output):
                self.assertEqual(catalog.main(), 1)
            self.assertIn("differs from its recorded Rust output", output.getvalue())


class CompiledConsumerControls(unittest.TestCase):
    def test_public_javascript_boundary_checks_nonfinite_inputs_and_decoder(self) -> None:
        run(["gleam", "build", "--target", "javascript"])
        base = ROOT / "build/dev/javascript"
        quantity = (base / "gunit/gunit/information_size.mjs").as_uri()
        decoder = (base / "gleam_stdlib/gleam/dynamic/decode.mjs").as_uri()
        program = (
            "import assert from 'node:assert/strict';"
            f"import*as quantity from {json.dumps(quantity)};"
            f"import*as decoder from {json.dumps(decoder)};"
            "const positive=quantity.bytes(512);assert.equal(positive.isOk(),true);"
            "assert.equal(quantity.to_bytes(positive[0]),512);"
            "for(const input of [NaN,Infinity,-Infinity]){"
            "const result=quantity.bytes(input);assert.equal(result.isOk(),false);"
            "assert.ok(result[0] instanceof quantity.NonFinite);"
            "assert.equal(decoder.run(input,quantity.decoder()).isOk(),false);}"
            "console.log('compiled quantity and decoder refusals observed');"
        )
        self.assertIn("refusals observed", run(["node", "--input-type=module", "-e", program]))
