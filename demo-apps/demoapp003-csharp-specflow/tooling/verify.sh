#!/usr/bin/env bash
set -euo pipefail

cov_dir="$(mktemp -d)"
trap 'rm -rf "$cov_dir"' EXIT

dotnet test tests/component/DemoApp003.ComponentTests.csproj --no-restore \
  --collect:"XPlat Code Coverage" \
  --settings tests/component/coverage.runsettings \
  --results-directory "$cov_dir"

dotnet run tooling/coverage/CheckCoverage.cs -- "$cov_dir" 80 80

dotnet test tests/DemoApp003.Specs.csproj --no-restore
