# ANNEX: Validation Evidence

[<- Back to Index](../00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md)

**Reviewer:** AI assistant (Antigravity Gemini 4)
**Date:** 2026-12-13T14:51Z
**Repository commit reviewed:** `de4a75a1157f9103241b900ef692247f446d2789` (`main` == `origin/main`)

---

## 1. Local Toolchain Environment

| Tool | Observed Version | Notes |
|---|---|---|
| Node.js / npm | `v24.18.0` / `11.16.0` | Matches `DEMOAPP001` `engines.node` (`>=24 <25`); `node_modules` pre-installed |
| Python | `3.13.1` | Matches `DEMOAPP002` CI runtime (`3.13`); `.venv` present but lacks `coverage` and `pip-audit`, has `pytest 9.0.3` (locked `9.1.1`) |
| .NET SDK | `10.0.405` | Matches `DEMOAPP003` `TargetFramework` (`net10.0`) |
| PowerShell (`pwsh`) | `7.6.11` | Runs all `.batch/*.ps1` parity and audit scripts |
| GitHub CLI (`gh`) | `2.92.0` | Used read-only for PR and workflow-run inspection |

---

## 2. Validation Commands Run (Observed)

| Scope | Working Directory | Command | Exit Code | Key Output Summary |
|---|---|---|---|---|
| Repository parity (8 gates) | Repo root | `pwsh -NoProfile -File .\.batch\run-parity-checks.ps1` | `0` | PASS: RA currency (`v1.16`, `DR-001..DR-052`, `55/309`), `37/37` doc-currency controls, `15/15` audit-policy controls, `21/21` CI-evidence controls, memory-key parity (6 keys), feature parity (`PASS`), step-text parity (`217` lines), puzzles parity (`3/3` SHA-256 + `6/6` negative controls) |
| Parity-page tools | Repo root | `node --test tools/parity-page/tests/*.test.mjs` | `0` | `21/21` tests passed (`0` failed, `0` skipped, `5.15s`) |
| DEMOAPP001 verify | `demo-apps/demoapp001-typescript-cypress` | `npm run verify` | `0` | `tsc` PASS; `eslint` PASS; `prettier --check` PASS; API integration PASS; `redocly lint` valid (`0` warnings/errors); `12/12` OpenAPI contract tests PASS; `115/115` component tests PASS; `55` Cucumber scenarios / `309` steps PASS (`6.538s`) |
| DEMOAPP001 static Pages gate | `demo-apps/demoapp001-typescript-cypress` | `node scripts/check-pages.cjs` | `0` | `check-pages: PASS` (deterministic, schema-valid, self-contained; 5 puzzles) |
| DEMOAPP001 component coverage | `demo-apps/demoapp001-typescript-cypress` | `npm run test:coverage` | `0` | `115/115` component tests PASS; aggregate `80.01%` lines / `92.01%` branches / `80.17%` functions (floors `70/85/75` PASS). Per-file: `PuzzleLoader.ts` `96.58%` lines, `SudokuOrchestrator.ts` `96.63%`, `SudokuSolver.ts` `93.87%`, `validation.ts` `68.01%`, `SudokuApiService.ts` `39.06%` lines / `20.00%` functions |
| DEMOAPP001 governed npm audit | Repo root | `pwsh -NoProfile -File .\.batch\invoke-dependency-audit.ps1 -Stack demoapp001 -EvidenceRoot <temp>` | `0` | `status=pass findings=5 blocking=0 unexcepted=0` (`glob` x3 moderate, `minimatch` x2 moderate; dev-only) |
| DEMOAPP001 prod-only npm audit | `demo-apps/demoapp001-typescript-cypress` | `npm audit --omit=dev --json` | `0` | `total=0` (`0` critical, `0` high, `0` moderate) |
| DEMOAPP002 verify | `demo-apps/demoapp002-python-pytest` | `.\.venv\Scripts\python.exe -m tooling.verify` | `0` | `32/32` component tests PASS; `87/87` full suite (`32` component + `55` BDD) PASS (`2.82s`, 1 `gherkin-official` deprecation warning). **Observed fail-open:** printed `Note: 'coverage' package not installed in active environment; running component tests directly.` and exited `0` |
| DEMOAPP003 tests | `demo-apps/demoapp003-csharp-specflow` | `dotnet test --no-restore` | `0` | `DemoApp003.ComponentTests`: `30/30` passed (`485 ms`); `DemoApp003.Specs`: `55/55` passed (`3 s`); `85/85` total |
| DEMOAPP003 component coverage | `demo-apps/demoapp003-csharp-specflow` | `dotnet test tests/component/DemoApp003.ComponentTests.csproj --no-restore --collect:"XPlat Code Coverage" --settings tests/component/coverage.runsettings --results-directory <temp>` + `Write-CoverageSummary.ps1 -MinimumLinePercent 80 -MinimumBranchPercent 80` | `0` | `30/30` passed; Lines `531/610` (`87.05%`), Branches `271/316` (`85.76%`), floors `>=80%/80%` satisfied |
| DEMOAPP003 governed NuGet audit | Repo root | `pwsh -NoProfile -File .\.batch\invoke-dependency-audit.ps1 -Stack demoapp003 -EvidenceRoot <temp>` | `0` | `status=pass findings=0 blocking=0 unexcepted=0` |
| Secret scan | Repo root | PowerShell regex scan across tracked code/config files (`ghp_`, `gho_`, `github_pat_`, `AKIA...`, `PRIVATE KEY`, `sk-...`) | `0` | `0` secret hits |
| GitHub state (read-only) | Repo root | `gh pr list --state open --limit 20` and `gh run list --limit 10` | `0` | `6` open Dependabot PRs (`#123`, `#124`, `#125`, `#143`, `#145`, `#148`); latest `main` CI run `49120005935` (`2026-12-13T14:13:03Z`, `4m30s`) = `success`; latest `Dependency audit` run `49025077581` (`2026-12-12T20:54:32Z`, `1m4s`) = `success` |

---

## 3. Checks Deliberately Skipped (with Justification)

- **Docker image builds and Docker Compose runtime (`docker compose build` / `run`):** Skipped per review scope ("do not start Docker stacks"). `DEMOAPP003` Dockerfile defects (Risk 2) are reported as source-verified **Inferences** citing exact `Dockerfile` and `.sln` lines.
- **Live browser E2E / `npm run check:web` / Express server startup:** Skipped per review scope ("do not start heavyweight infrastructure or long browser E2E runs").
- **Local Python `pip-audit` and `coverage.py` floor:** Skipped because local `demo-apps/demoapp002-python-pytest/.venv` does not have `pip-audit` or `coverage` installed (and installing packages would mutate the local environment). CI runs `49120005935` (`ci.yml`) and `49025077581` (`dependency-audit.yml`) are cited for remote Python coverage and `pip-audit` results.
- **`.batch/test-then-assertion-mutations.ps1` and `npm run test:mutation-trial`:** Skipped as multi-minute heavyweight mutation runs; script isolation logic (`BACKLOG-088`) was inspected directly in source.
- **Root `npm` / `tsc` commands:** Deliberately not executed (multi-Stack repository has no root `package.json` or `tsconfig.json`).

---

## 4. Empirical Defect Reproductions (Read-Only In-Memory / Temp Probes)

### Probe A - `SudokuSolver.xWing()` Soundness Defect (Risk 1)

Input 9x9 grid (masked from a valid completed Sudoku solution; verified conflict-free and uniquely solvable with `countSolutions === 1`):

```json
[
  [0, 3, 4, 0, 7, 8, 9, 0, 2],
  [6, 7, 2, 1, 9, 0, 3, 4, 8],
  [0, 9, 8, 3, 4, 2, 0, 6, 0],
  [8, 5, 9, 7, 6, 1, 4, 2, 3],
  [0, 2, 6, 8, 0, 3, 7, 9, 0],
  [7, 0, 3, 0, 2, 4, 8, 0, 6],
  [0, 6, 1, 0, 3, 7, 2, 8, 4],
  [2, 8, 7, 4, 1, 0, 6, 3, 5],
  [3, 4, 5, 2, 8, 6, 1, 7, 9]
]
```

- **Python (`app_src.sudoku_solver.SudokuSolver.x_wing()`):**
  - Before: `no_constraint_violations: True`, `solutions: 1`, `cands(0,0) = {1, 5}`, `cands(0,3) = {5, 6}`, `cands(0,7) = {1, 5}`, `cands(5,3) = {5, 9}`, `cands(5,7) = {1, 5}`, `cands(6,3) = {5, 9}`.
  - After: `changed: True`, `grid[0][0] = 5`, **`grid[6][3] = 9` (true unique solution is `5`)**, `solutions: 0`.
- **TypeScript (`dist/SudokuSolver.js` + `dist/generator/uniqueness-oracle.js`):**
  - `beforeSolutions: 1`, `changed: true`, `placed_0_0: 5`, **`placed_6_3: 9` (`expected_6_3: 5`)**, `afterSolutions: 0`, `noConstraintViolations: true`.
- **C# (`app_src/SudokuSolver.cs`, lines 345-475):** Identical algorithm by source inspection (Inference).

### Probe B - C# Cucumber Messages Truncation Acceptance (Risk 3, Codex v3 `S-04`)

Executed a read-only Node probe against a temporary copy of `tools/parity-page/tests/fixtures`:
- Stripped all `testCaseFinished` records and 72 of 85 `testStepFinished` records from `demoapp003/test-results/reqnroll.ndjson` (leaving 1 `testStepFinished` per execution across 13 executions).
- Invoked `loadAll(dir)` and `gate(loaded, expected, problems)` from `tools/parity-page/check-parity.mjs`.
- **Observed output:** `totalBefore: 85`, `totalAfter: 13`, `ok: true`, `verdict: "PARITY PASS"` (`expected from feature: 13 executions, 72 steps each`).

---

## 5. Dependency, Security, and Licence Matrix

| Stack | Lockfile(s) | Audit Tool / Result | Production Findings | Licence Declaration |
|---|---|---|---|---|
| Root | N/A | Secret scan: `0` hits | N/A | `LICENSE`: ISC (Copyright 2026 Gary Brooks) |
| DEMOAPP001 (TS) | `package-lock.json` | Governed `npm audit`: `PASS` (`0` blocking, `5` moderate dev-only: `glob@13.0.6` x3, `minimatch@10.2.6` x2) | `npm audit --omit=dev`: `0` | `package.json`: `"ISC"`; `docs/openapi.yaml`: `ISC` |
| DEMOAPP002 (Py) | `requirements-test.lock` | Not run locally (`.venv` lacks `pip-audit`); CI run `49025077581`: `success` | Zero runtime dependencies (`dependencies = []`) | `pyproject.toml`: `license = "ISC"` |
| DEMOAPP003 (C#) | 4x `packages.lock.json` | Governed `dotnet package list --vulnerable`: `PASS` (`0` findings) | `0` | All 4 `.csproj`: `<PackageLicenseExpression>ISC</PackageLicenseExpression>` |

---

[<- Previous: Migration Plans](../07_MIGRATION_PLANS.md) | [Back to Index](../00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md)
