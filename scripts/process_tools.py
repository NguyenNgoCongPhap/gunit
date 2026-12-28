# SPDX-FileCopyrightText: Cong Phap
# SPDX-License-Identifier: LicenseRef-Proprietary
"""Load the reviewed process owner for gate-only commands."""

import importlib
import os
import sys
from pathlib import Path
from types import ModuleType

ROOT = Path(__file__).resolve().parents[1]


class GateToolError(Exception):
    """A missing reviewed tool owner, or a real command refusal."""


def process_owner() -> ModuleType:
    """Resolve the explicit reviewed owner; never assume a sibling checkout or fetch tools."""
    source = Path(os.environ.get("REPO_SEED", ""))
    if not source.is_absolute() or not (source / "coordinator/process.py").is_file():
        raise GateToolError("REPO_SEED must point to an absolute reviewed repo-seed checkout")
    sys.path.insert(0, str(source))
    return importlib.import_module("coordinator.process")


def run(command: list[str], *, root: Path = ROOT) -> str:
    """Run isolated argv through the owner's local capture; preserve its output bytes."""
    owner = process_owner()
    boundary = importlib.import_module("tiered_gate")
    try:
        return boundary.capture(root, command)
    except (owner.CoordinatorError, boundary.GateError) as error:
        raise GateToolError(f"REFUSED: {error}") from error


def display(output: str) -> None:
    """Print diagnostics through the same process owner's redactor."""
    process_owner()
    print(importlib.import_module("tiered_gate").redact(output), end="")
