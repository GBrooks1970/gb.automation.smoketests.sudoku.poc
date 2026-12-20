"""Unified verification entry point for DEMOAPP002 (Python Pytest).

Runs component coverage floor enforcement (fail_under = 85) followed by the
complete test suite (component tests + 55 Gherkin scenarios). Fails closed if
the coverage package is missing.
"""

from __future__ import annotations

import importlib.util
import subprocess
import sys


def run_command(args: list[str]) -> None:
    result = subprocess.run(args)
    if result.returncode != 0:
        sys.exit(result.returncode)


def main() -> None:
    if importlib.util.find_spec("coverage") is None:
        print(
            "Error: 'coverage' package is required to enforce the DR-038 coverage floor "
            "(fail_under = 85) in DEMOAPP002. Install dependencies with: "
            "python -m pip install -c requirements-test.lock -e \".[test]\"",
            file=sys.stderr,
        )
        sys.exit(1)

    # 1. Measure and enforce component test coverage floor
    run_command([sys.executable, "-m", "coverage", "run", "-m", "pytest", "tests/component"])
    run_command([sys.executable, "-m", "coverage", "report"])

    # 2. Run full test suite (component tests + 55 Gherkin scenarios)
    run_command([sys.executable, "-m", "pytest"])


if __name__ == "__main__":
    main()
