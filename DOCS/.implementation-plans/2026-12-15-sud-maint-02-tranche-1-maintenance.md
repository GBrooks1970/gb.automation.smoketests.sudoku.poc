---
version: 1
created: 2026-12-15T20:24Z
updated: 2026-12-21T16:33Z
project: gb.automation.smoketests.sudoku.poc
type: implementation-plan
item: SUD-MAINT-02
status: implemented
approved: "2026-12-16"
approved-by: Gary Brooks
merge-authority: owner
delivered: "2026-12-21"
delivered-by: Antigravity under Gary Brooks authority
pull-request: https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/pull/153
merge-commit: 9a37126936213b4ce7f67030f9a5db0e4adc220d
language: en-GB
---

# Implementation plan: SUD-MAINT-02 - Tranche 1 Consolidated Maintenance, Soundness, Container Parity, P-15 Controls and Toolchain Refresh

**Goal.** Deliver the consolidated Tranche 1 maintenance release for `gb.automation.smoketests.sudoku.poc` under approved portfolio umbrella plan `XPS-01 v1` and the 2026-12-14 owner interview (A5): resolve the High-severity cross-Stack `xWing()` and `nakedPairs()` soundness bug, repair the broken `DEMOAPP003` Dockerfile and Compose/CI coverage parity, replace `SimulateError` error fabrication and weak BDD assertions while preserving `DR-035`, close the C# Cucumber Messages truncation hole (`S-04`) together with open P-15 verdict-script candidates (`BACKLOG-103` to `BACKLOG-106`) and CI documentation-currency wiring, clear all five residual moderate dev-only npm advisories while superseding all six open Dependabot PRs (`#123`, `#124`, `#125`, `#143`, `#145`, `#148`) with verified 40-character SHA pins, and reconcile all identified documentation and backlog drift.

  - **In scope:**
    - **WS-1 (Risk 1, High, `BACKLOG-107`):** Fix `xWing()` and `nakedPairs()` stale peer-candidate invalidation across `DEMOAPP001` (TypeScript), `DEMOAPP002` (Python), and `DEMOAPP003` (C#) using incremental peer invalidation and defensive placement guards, plus cross-Stack component regression tests using the uniquely solvable 16-empty-cell phantom X-Wing grid.
    - **WS-2 (Risk 2, High, `BACKLOG-108`):** Repair `demo-apps/demoapp003-csharp-specflow/Dockerfile` (copy `tests/component/*.csproj` and `tests/component/packages.lock.json`, restore as non-root `appuser` with owned `NUGET_PACKAGES`), enforce `DR-038` coverage floors inside Compose containers (`demoapp001-tests` via `npm run verify`, `demoapp003-tests` via a zero-dependency .NET 10 coverage verifier), make `demoapp002/tooling/verify.py` fail closed when `coverage` is absent, remove unpinned `pip install --upgrade pip` from `demoapp002/Dockerfile`, and harden `tooling/performance/Dockerfile` (digest-pinned multi-stage Node copy and non-root user).
    - **WS-3 (Risk 4, Medium, `BACKLOG-109`, `DR-053`):** Preserve `DR-035` (`PuzzleLoader` owns structural validation), adopt `DR-053` to reword `BasicSudokuSolverLogic.feature` line 343 (`Handle grid with invalid dimensions`) across all four byte-identical copies, retire `SimulateError` error fabrication across all three Stacks in favour of a real temporary-file `PuzzleLoader` Screenplay Task, strengthen `no cells should be filled` (`GridCell.allEmpty()`), strengthen `only puzzles marked as "{difficulty}" should be returned` (exact case-insensitive difficulty match on returned puzzles), align `When the PuzzleLoader is initialized with "{file_path}"` symmetrically across all three Stacks, and add planted mutation controls to `.batch/test-then-assertion-mutations.ps1`.
    - **WS-4 (Risks 3 and 6, Medium, `BACKLOG-103` to `BACKLOG-106`, `BACKLOG-110`):** Harden `tools/parity-page/adapters.mjs` (`loadMessages()`) to require `testCaseFinished` and complete terminal `testStepFinished` records per `testCase.testSteps` entry (`S-04`), fail closed on zero expected executions in `tools/parity-page/check-parity.mjs`, implement `BACKLOG-103` (fail `check-memory-key-parity.ps1` on zero keys), `BACKLOG-104` (fail `generate-feature-parity-report.ps1` on empty canonical feature set), `BACKLOG-105` (missing/empty/malformed input controls for all five evidence gates), `BACKLOG-106` (empty/missing input script-exit-code controls for all four consistency checks), and wire `.batch/test-documentation-currency.ps1` into `.github/workflows/ci.yml`.
    - **WS-5 (Risk 7, Low, `BACKLOG-111`):** Resolve all five moderate dev-only npm advisories (`glob` x3, `minimatch` x2) by adopting the PR `#145` toolchain upgrade (`@cucumber/cucumber@^13.3.0`, `@typescript-eslint/eslint-plugin@^8.75.0`, `@typescript-eslint/parser@^8.75.0`, `eslint@^10.16.0`, `minimatch@11.0.12`, eliminating `glob` entirely and superseding both PR `#145` and PR `#148`), migrate `tooling/cucumber.js` from incompatible external `@cucumber/pretty-formatter@^3.3.0` to Cucumber 13's built-in `'pretty'` formatter, apply the four verified 40-character SHA action pins from PRs `#123`, `#124`, `#125`, and `#143` across `.github/workflows/ci.yml` and `.github/workflows/dependency-audit.yml`, document repository-level npm security-update behaviour in `.github/dependabot.yml`, and rebuild local `demoapp002/.venv` against `requirements-test.lock`.
    - **WS-6 (Risk 9, Low, governance currency):** Reconcile `DOCS/.planning/backlog.md` (line 180 sprint status, missing `BACKLOG-088` to `BACKLOG-102` rows in `## Resolved Items`, obsolete Maintenance Rule 6, overdue Next Review Date, allocate `BACKLOG-107` to `BACKLOG-112`), `demo-apps/demoapp001-typescript-cypress/README.md` (`Minimal Clues` solved state, tutor highlighting wording, `@cucumber/cucumber` manifest table, retired `pages.yml` note, three-Stack `puzzles.json` rule, Implemented Extensions), `DOCS/.design/sudoku-solver-platform-specification.md` (`v1.16`, five techniques, 55 scenarios, Puzzle Generator), root `README.md` (Audit Trail status, parity scripts list, Puzzle Generator row, standalone `## Development Workflow` section per portfolio contract), `CLAUDE.md` (`DR-001 through DR-053`, remove stale stack-tag/MIG debt claims, fix lint/format scope and duplicate pointer), `demo-apps/demoapp003-csharp-specflow/README.md`, `DOCS/README.md`, `SudokuOrchestrator.ts` JSDoc, `CHANGELOG.md` `[Unreleased]`, and refresh `DOCS/.analysis/2026-10-07-component-execution-inventory.json` and all currency-guarded counts after component test additions and `package.json` updates.
  - **Explicitly excluded (bounded follow-ups):**
    - **Risk 5 (Medium, Screenplay Layer-2 thinness / `DR-015` / `MIG-05`):** Refactoring pre-existing direct Ability, Actor Memory, and inline `SudokuSolver` calls in `nakedPairs.steps.ts`, `xWing.steps.ts`, `edgeCases.steps.ts` (line 125), `orchestration.steps.ts`, and Python/C# mirrors plus adding an automated Layer-2 import guard is explicitly bounded as follow-up **`SUD-MAINT-03` (`BACKLOG-112`)** so this Tranche 1 PR stays cohesive and reviewable. All new/edited loader-error steps in WS-3 will themselves be thin and delegate through Screenplay Tasks so WS-3 reduces rather than increases Layer-2 coupling.
    - **Risk 8 (Low, DEMOAPP001 ESLint rule expansion, `app.js` fetch `AbortController`, `.batch/run_solver_and_capture_output.bat` and `run-demoapp001.ps1` `Invoke-Expression`)** and **Risk 10 (Low, `DR-038` coverage scope expansion for `SudokuApiService.ts` / `generator/` / `SudokuTutorService.ts`, `openapi.contract.test.ts` `validateRequest` refactor, `openapi.yaml` `generator` tag):** Recorded as parked `Open` candidates in `DOCS/.planning/backlog.md` for a separate low-risk hygiene pass unless promoted in Decision SD-3.
    - **No autonomous merging, no premature closure of Dependabot PRs, and no edits to immutable historical artefacts** (`DOCS/.review/`, prior `DOCS/.implementation-logs/`, prior approved plans).
  - **Observable acceptance criteria:**
    - All three Stacks pass their full native suites (component, BDD 55 scenarios / 309 steps, API/OpenAPI in DEMOAPP001), including the new phantom X-Wing and multi-pair `nakedPairs()` soundness regressions (failing on baseline, passing after fix).
    - `docker compose config`, `docker compose build`, and `docker compose run --rm` succeed for `demoapp001-tests`, `demoapp002-tests`, `demoapp003-tests`, and `parity-checks`, with `DR-038` coverage floors actively enforced inside all three Stack containers.
    - Zero `SimulateError` fabrication remains in any Stack; all three bad-input BDD scenarios execute real `PuzzleLoader` validation; `GridCell.allEmpty()` and exact difficulty assertions pass and kill planted mutations in `.batch/test-then-assertion-mutations.ps1`.
    - `tools/parity-page/` tests pass including three new truncated-NDJSON and empty-input negative tests; `BACKLOG-103` to `BACKLOG-106` bad-input controls all fail closed on empty, missing, and malformed inputs; `.batch/run-parity-checks.ps1` and CI `test-documentation-currency.ps1` pass cleanly.
    - Governed dependency audits report `0` total findings across all three Stacks (`npm audit --json` = `0` total, `npm audit --omit=dev --json` = `0`, `pip-audit` = `0`, NuGet audit = `0`) with `.github/dependency-audit-policy.json` remaining exception-free under `DR-039`.
    - All CI jobs in `.github/workflows/ci.yml` and `.github/workflows/dependency-audit.yml` pass on the PR, and after owner-authorised merge, `main` CI, live Pages (`/`, `/parity/`), and `dependency-audit.yml` pass.

## Evidence gathered before planning

All evidence below was gathered read-only on 2026-12-15 at repository `main` commit `76dd5c4a1a3d4b9ee946117f4805cc9dcdeef736` (clean working tree; PR `#151` merged the Antigravity Gemini 4 v1 review recorded at `de4a75a1157f9103241b900ef692247f446d2789`). No code, lockfiles, containers, or Git refs were mutated during evidence gathering.

| Finding | Consequence for the plan |
|---|---|
| `git status --short` is clean on `main` (`76dd5c4`); `DOCS/.implementation-plans/_index.md` has 50 Git commits and uses hyphen-separated kebab-case names (`YYYY-MM-DD-<item>-<slug>.md` per `DR-020`). Highest backlog ID is `BACKLOG-106`; latest DR is `DR-052` (`Next ID: DR-053`). | Name this plan `2026-12-15-sud-maint-02-tranche-1-maintenance.md`, increment `_index.md` to `version: 51`, allocate `BACKLOG-107` to `BACKLOG-112`, and assign `DR-053` for the `BasicSudokuSolverLogic.feature` line 343 rewording. |
| `SudokuSolver.ts` (lines 253-316, 365-495), `sudoku_solver.py` (lines 178-360), and `SudokuSolver.cs` (lines 225-483) compute `cellCandidates` once before placing digits without invalidating peer candidates. Review Probe A reproduced `solutions: 1 -> 0` corruption at `(6, 3)` (`9` placed where unique solution is `5`). `SudokuTutorService.ts` (lines 221-285) delegates directly to `SudokuSolver.nakedPairs()` and `SudokuSolver.xWing()`. | Incremental peer invalidation plus `isValidPlacement` guards and stale-line rechecks inside `xWing()` and `nakedPairs()` across all three Stacks automatically protects the core solvers, REST `/api/solve`, `SudokuTutorService`, and `difficulty-grader.ts`. |
| `demo-apps/demoapp003-csharp-specflow/Dockerfile` (lines 7-21) omits `COPY tests/component/*.csproj` and `packages.lock.json` even though `DemoApp003.CSharp.SpecFlow.sln` line 12 references `DemoApp003.ComponentTests.csproj`, and runs `dotnet restore --locked-mode` as `root` before `USER appuser`. `demoapp001/package.json` line 33 (`verify`) omits `test:coverage`; `docker-compose.yml` line 28 runs `dotnet test --no-restore` with no coverage check; `demoapp002/tooling/verify.py` lines 20-32 silently exit `0` when `coverage` is missing; `demoapp002/Dockerfile` line 10 runs unpinned `pip install --upgrade pip`; `tooling/performance/Dockerfile` runs as `root` with a remote curl-to-bash NodeSource setup. | Fix `demoapp003/Dockerfile` build layers and non-root NuGet cache ownership; add `npm run test:coverage` to `demoapp001` `verify`; add a zero-dependency .NET 10 coverage floor verifier invoked by `demoapp003-tests` Compose command; make `verify.py` exit `1` on missing `coverage`; remove unpinned `pip --upgrade`; harden `tooling/performance/Dockerfile` with a digest-pinned multi-stage Node binary and non-root user. |
| `tools/parity-page/adapters.mjs` (`loadMessages()`, lines 52-77) checks only existing `testStepFinished` rows and never checks `testCaseFinished` or completeness against `testCase.testSteps`. Review Probe B confirmed `PARITY PASS` after stripping 72 of 85 `testStepFinished` rows and all `testCaseFinished` rows (prior Codex v3 `S-04`). `check-parity.mjs` also passes if `expected.executions === 0` and every Stack has 0 rows. | Harden `loadMessages()` to require `testCaseFinished` and one terminal `testStepFinished` per `testCase.testSteps` entry on the final attempt (marking missing entries `UNKNOWN`), reject `expected.executions <= 0` in `check-parity.mjs`, and add dedicated unit tests in `tools/parity-page/tests/check-parity.test.mjs`. |
| `SimulateError` is used in all three Stacks for `Validate puzzle grid dimensions on load`, `Validate puzzle grid values on load`, `Handle grid with invalid dimensions` (feature lines 236-246, 341-345), and `Handle missing puzzle file gracefully` (fallback string). `Then no cells should be filled` asserts `!allFilled()` (TS) or `hasEmptyCells()` (Py/C#); `Then only puzzles marked as "{difficulty}" should be returned` asserts only `MultipleSolvers.count() > 0` because `LoadPuzzlesByDifficulty` discards `Puzzle.difficulty`. `When the PuzzleLoader is initialized with "{file_path}"` is a no-op in TS, non-empty check in C#, and active load in Python. | Retire `SimulateError` across all three Stacks with a real temporary-JSON `LoadPuzzleFile` Task; reword feature line 343 under `DR-053` to preserve `DR-035`; add `GridCell.allEmpty()` / `all_empty()` / `AllEmpty()`; retain matched `Puzzle` metadata on `LoadPuzzlesByDifficulty` for exact case-insensitive difficulty verification; make `When the PuzzleLoader is initialized with "{file_path}"` execute a real load in all three Stacks; add planted mutation controls to `.batch/test-then-assertion-mutations.ps1`. |
| `.batch/check-memory-key-parity.ps1` lines 70-72 warn without failing on zero keys (`BACKLOG-103`); `.batch/generate-feature-parity-report.ps1` exits `0` on an empty canonical feature folder (`BACKLOG-104`); the five evidence gates (`BACKLOG-105`) and four consistency checks (`BACKLOG-106`) lack full missing/empty/malformed exit-code controls; `.github/workflows/ci.yml` omits `.batch/test-documentation-currency.ps1` even though `.batch/run-parity-checks.ps1` runs it. | Fail closed in `check-memory-key-parity.ps1` and `generate-feature-parity-report.ps1`, add comprehensive isolated temp-fixture negative controls for `BACKLOG-103` to `BACKLOG-106`, and wire `./.batch/test-documentation-currency.ps1` into `ci.yml` right after `RA header currency`. |
| Live `gh pr list` shows 6 open Dependabot PRs: `#123` (`actions/download-artifact` `v8.0.2`, `CLEAN`), `#124` (`actions/setup-dotnet` `v6.1.0`, `CLEAN`), `#125` (`actions/setup-python` `v7.1.0`, `CLEAN`), `#143` (`actions/setup-node` `v7.2.0`, `UNSTABLE` solely from pre-PR-`#146` `cross-spawn`/`filelock`), `#148` (`glob` `13.0.6 -> 13.0.7`, `CLEAN`, upstream marks `glob@13.0.7` deprecated), and `#145` (`minimatch@11.0.12`, `@cucumber/cucumber@^13.3.0`, `@typescript-eslint/*@^8.75.0`, `eslint@^10.16.0`, `UNSTABLE`). GitHub API verified all four Actions SHAs match their exact latest release tags. Inspecting PR `#145` CI artifact `positive-controls.log` (run `48822206481`) proved two critical facts: (a) PR `#145` removes `node_modules/glob` entirely, clearing all 5 moderate advisories (`glob` x3 + `minimatch` x2) and superseding PR `#148`; (b) `Then assertion mutation controls` failed in PR `#145` because `tooling/cucumber.js` loads external `@cucumber/pretty-formatter@^3.3.0` (`Error: @cucumber/pretty-formatter does not export a function/class`), whereas `@cucumber/cucumber@13.3.0` already bundles `@cucumber/pretty-formatter@4.1.0` as its built-in `'pretty'` formatter and `@serenity-js/cucumber@3.44.1` already declares peer support for `@cucumber/cucumber@^13.0.0`. | Consolidate all four verified 40-char Action SHA pins plus the PR `#145` npm dependency refresh into WS-5; switch `tooling/cucumber.js` from `'@cucumber/pretty-formatter'` to built-in `'pretty'` and drop the redundant `@cucumber/pretty-formatter` devDependency; verify `npm audit --json` drops to `0` total findings and Cucumber 13 + Serenity/JS + mutation controls pass cleanly. |
| `.batch/check-ra-header-currency.ps1` validates exact `demoapp001/README.md` rows against `package.json` (including `@cucumber/cucumber`) and verifies SHA-256 fingerprints of `package.json` plus every TS/Py/C# component test file against `DOCS/.analysis/2026-10-07-component-execution-inventory.json`. `DOCS/.planning/backlog.md`, `demoapp001/README.md`, `sudoku-solver-platform-specification.md`, `README.md`, `CLAUDE.md`, `demoapp003/README.md`, `DOCS/README.md`, and `SudokuOrchestrator.ts` contain documented drift (Risk 9). Root `README.md` also lacks the standalone `## Development Workflow` section expected by `project-layout.md`. | Re-measure native component and OpenAPI suites after WS-1 and WS-5 edits, refresh `DOCS/.analysis/2026-10-07-component-execution-inventory.json` and all currency-guarded count/version tables, and reconcile all Risk 9 documentation drift plus root `README.md` `## Development Workflow` in WS-6. |

## Proposed design

### WS-1: Incremental peer invalidation in `xWing()` and `nakedPairs()` (Risk 1, `BACKLOG-107`)

  - **Current behaviour:** `xWing()` builds `cellCandidates` once for the whole grid and loops `digit = 1..9`. When `eliminateAndPlace` writes `val` into `grid[r][c]`, it never deletes `(r, c)` or removes `val` from peer cells in row `r`, column `c`, or block `(br, bc)`. When the loop reaches `digit = val`, stale peers create a phantom X-Wing and place an incorrect digit. `nakedPairs()` has an analogous intra-unit stale-candidate risk when two pairs act in the same unit, and stores live set references in `foundPairs`.
  - **Proposed change (identical semantics in `SudokuSolver.ts`, `sudoku_solver.py`, `SudokuSolver.cs`):**
    - Add a private helper `invalidatePeerCandidates(cellCandidates, row, col, placedValue)` (and Python/C# equivalents) that deletes `(row, col)` from `cellCandidates` and removes `placedValue` from every remaining empty peer in row `row`, column `col`, and the containing 3x3 block.
    - In `xWing()`:
      - When building `rowCandidates` (or `colCandidates`) for `digit`, skip any row (or column) that already contains `digit` on the working grid.
      - Before eliminating from a matched rectangle `(r1, r2, c1, c2)`, re-verify that all four corners are still `EMPTY_CELL` and still hold `digit` in `cellCandidates`, so an earlier placement within the same `digit` pass cannot leave a half-filled rectangle active.
      - Inside `eliminateAndPlace(r, c, digit, patternDesc)`, before committing `val` when `cands.size === 1`, verify `isValidPlacement(r, c, val)`; write `grid[r][c] = val`, record `CellChange`, set `changed = true`, and call `invalidatePeerCandidates(cellCandidates, r, c, val)`.
    - In `nakedPairs()` (`processUnit`):
      - Snapshot each discovered pair's two digits as an immutable tuple `[d1, d2]` (not a live reference to `cellCandidates.get(c1)`).
      - Before applying a pair `[c1, c2, d1, d2]`, re-verify `c1` and `c2` are still empty and still hold exactly `{d1, d2}` in `cellCandidates`.
      - When elimination reduces a peer cell to one candidate `val`, verify `isValidPlacement(row, col, val)`, write `grid[row][col] = val`, delete the placed cell from `cellCandidates`, and remove `val` from all remaining entries in `cellCandidates` for that unit.
    - Add two focused component regression tests to each Stack's solver technique test file:
      1. The uniquely solvable 16-empty-cell phantom X-Wing grid from Review Annex Probe A, asserting `xWing()` places `5` at `(0, 0)`, does **not** corrupt `(6, 3)` to `9`, preserves `noConstraintViolations() === true`, and (in TS, where `UniquenessOracle` lives) preserves `countSolutions === 1` and matches the unique solution on every filled cell.
      2. A multi-pair same-unit `nakedPairs()` grid proving a placement from pair 1 invalidates that placed digit from remaining peers before pair 2 runs.
  - **Alternatives considered:**
    - *Return after first placement / recompute full grid per digit:* Simpler, but discards valid multi-placement work in a single `xWing()` pass and diverges from the owner's A5 selection.
    - *Persistent candidate grid across techniques:* Explicitly out of scope under `BACKLOG-099` (`DR-041` transient candidate model).

### WS-2: `DEMOAPP003` Dockerfile repair and Compose/CI coverage parity (Risk 2, `BACKLOG-108`)

  - **`demo-apps/demoapp003-csharp-specflow/Dockerfile`:**
    - Add `COPY tests/component/*.csproj tests/component/` and `COPY tests/component/packages.lock.json tests/component/` before restore.
    - Set `ENV NUGET_PACKAGES=/workspace/.nuget/packages`, create `/workspace/.nuget/packages`, `chown -R appuser:appuser /workspace`, and switch to `USER appuser` **before** `RUN dotnet restore --locked-mode` so restore and `--no-restore` tests run entirely as non-root with consistent asset paths.
    - Update `CMD` (and `docker-compose.yml` `demoapp003-tests` command) to invoke a unified cross-platform verification script `tooling/verify.sh` (using `bash` inside the Debian-based .NET 10 SDK image) that runs:
      1. `dotnet test tests/component/DemoApp003.ComponentTests.csproj --no-restore --collect:"XPlat Code Coverage" --settings tests/component/coverage.runsettings --results-directory /tmp/demoapp003-coverage`
      2. `dotnet run tooling/coverage/CheckCoverage.cs -- /tmp/demoapp003-coverage 80 80` (a zero-dependency .NET 10 file-based C# verifier using `System.Xml.Linq.XDocument` that parses `coverage.cobertura.xml`, fails closed on missing/empty/malformed XML, prints line and branch percentages, and exits non-zero below `80%` lines or `80%` branches -- no extra apt/pwsh install and no extra `.csproj` lockfile needed; if .NET 10 file-based execution hits any container restriction during build verification, fall back to a locked `tooling/coverage/DemoApp003.CoverageCheck.csproj` project with zero external NuGet dependencies).
      3. `dotnet test tests/DemoApp003.Specs.csproj --no-restore` (all 55 Reqnroll scenarios).
    - Keep `tooling/coverage/Write-CoverageSummary.ps1` intact for CI and Windows host runs (and tested under `BACKLOG-105`).
  - **`demo-apps/demoapp001-typescript-cypress/package.json`:**
    - Update `"verify"` to include `npm run test:coverage`:
      `"verify": "npm run build && npm run lint && npm run format:check && npm run test:api && npm run verify:openapi && npm run test:coverage && npm test"`
      so both local `npm run verify` and `docker compose run --rm demoapp001-tests` enforce `DR-038` floors (`70%` lines / `85%` branches / `75%` functions).
  - **`demo-apps/demoapp002-python-pytest/tooling/verify.py` and `Dockerfile`:**
    - Remove the silent `except ImportError` fallback in `verify.py`: print an explicit error to `stderr` and `sys.exit(1)` when `coverage` is not importable, ensuring `python -m tooling.verify` never passes without enforcing the 85% floor.
    - Remove unpinned `python -m pip install --upgrade pip &&` from `demoapp002/Dockerfile` line 10 so builds rely strictly on the digest-pinned `python:3.13-slim` base `pip` and `requirements-test.lock`.
  - **`tooling/performance/Dockerfile`:**
    - Replace `curl -fsSL https://deb.nodesource.com/setup_24.x | bash -` with a multi-stage copy from a digest-pinned Debian-compatible `node:24-bookworm-slim@sha256:<verified-digest>` image (verified against `docker buildx imagetools inspect` or registry manifest during implementation, matching the Debian glibc of `mcr.microsoft.com/dotnet/sdk:10.0`), create non-root `USER appuser`, and run installs/benchmarks under `appuser` with owned NuGet/npm caches.

### WS-3: Real `PuzzleLoader` BDD validation, `DR-053`, and stronger assertions (Risk 4, `BACKLOG-109`)

  - **Preserve `DR-035` via new `DR-053`:**
    - Record `DR-053` in `decision-register.md` (and update footer to `Next ID: DR-054`, plus `CLAUDE.md` accepted range `DR-001 through DR-053`).
    - Reword `features-shared/util-tests/sudoku-solver/BasicSudokuSolverLogic.feature` line 343 in `Scenario: Handle grid with invalid dimensions` from:
      `When attempting to create a SudokuSolver`
      to:
      `When attempting to load the puzzle via PuzzleLoader`
    - Copy the exact updated feature file byte-identically to all three Stack `tests/features/BasicSudokuSolverLogic.feature` paths (`DR-050`). Scenario count (`55`) and step count (`309`) remain unchanged.
  - **Retire `SimulateError` across all three Stacks:**
    - Replace `SimulateError` (`SimulateError.ts`, Python `SimulateError`, C# `SimulateError`) with a new Screenplay Task `LoadPuzzleFile` (`LoadPuzzleFile.ts`, Python `LoadPuzzleFile`, C# `LoadPuzzleFile`) offering:
      - `withInvalidRowCount(rows)` -- writes a temporary `puzzles.json` with a `rows x 9` grid, invokes real `LoadPuzzles.from(tempFile)` (cleaning up the temp directory in `finally`), equips the actor with the loader, records `loader.getError()` into `UseSudokuSolver.setSolverError(error)` and Actor Memory `LAST_ERROR` (with **no** hardcoded fallback string).
      - `withInvalidCellValue(value)` -- writes a temporary `puzzles.json` containing a 9x9 grid with `grid[0][0] = value`, invokes real `LoadPuzzles`, and stores the real captured error in `LAST_ERROR`.
      - `withBooleanCellValue(booleanValue)` -- migrates the existing boolean-cell temp-file logic cleanly out of step definitions into the Task across all three Stacks (improving Layer-2 thinness in the files we touch).
      - `fromMissingPath(filePath)` -- invokes real `LoadPuzzles` against `filePath` and captures the real missing-file error in `LAST_ERROR` with **no** fabricated fallback error.
      - `fromPath(filePath)` -- invokes real `LoadPuzzles` against `filePath` so `When the PuzzleLoader is initialized with "{file_path}"` executes the real loader symmetrically in TypeScript, Python, and C# (resolving the `../puzzles.json` relative path consistently against each Stack's fixture path or loader default where needed so all 3 Stacks load the real 5-puzzle fixture).
    - Update `ErrorThrown.ts` comment (currently citing `SimulateError`) and remove the obsolete `SimulateError` Task definitions across all three Stacks.
  - **Strengthen weak `Then` bindings across all three Stacks:**
    - Add `GridCell.allEmpty()` (TS), `GridCell.all_empty()` (Python), and `GridCell.AllEmpty()` (C#) returning `true` iff every cell `(r, c)` in the 9x9 grid equals `EMPTY_CELL` (`0`). Bind `Then no cells should be filled` to `allEmpty()` across all three Stacks.
    - Update `LoadPuzzlesByDifficulty` and `UseSudokuSolver` (TS/Python/C#) to store the returned `Puzzle[]` metadata (e.g. `filteredPuzzles` / `setFilteredPuzzles`) alongside `multipleSolvers`, and expose `MultipleSolvers.difficulties()` (or `LoadedPuzzles.filteredDifficulties()`). Bind `Then only puzzles marked as "{difficulty}" should be returned` to assert BOTH `count > 0` AND every returned puzzle's `difficulty` matches `{difficulty}` case-insensitively.
    - Add two new planted mutation controls to `.batch/test-then-assertion-mutations.ps1` (bringing the total from 28 to 30 per Stack):
      1. `puzzles-difficulty-mismatch`: mutates `Then only puzzles marked as "easy" should be returned` to `"hard"` (survived before fix, killed after fix).
      2. `empty-grid-no-cells-filled`: mutates `Handle empty grid appropriately`'s `Given an empty 9x9 grid with all zeros` to `Given a grid where row 0 contains two 5's` (still returns `STUCK_ON_ADVANCED_LOGIC` with 2 filled / 79 empty cells; survived under old `!allFilled()` / `hasEmptyCells()`, killed under `allEmpty()`).

### WS-4: C# Messages completeness (`S-04`), P-15 verdict-script controls (`BACKLOG-103` to `BACKLOG-106`), and CI currency-controls wiring (Risks 3 and 6, `BACKLOG-110`)

  - **C# Cucumber Messages completeness (`tools/parity-page/adapters.mjs`, Risk 3 / `S-04`):**
    - Track `testCaseFinished` messages keyed by `testCaseStartedId`.
    - For each `pickle`:
      - Require a matching `testCase`, a matching final `testCaseStartedId`, AND a matching `testCaseFinished` for `startedId` (with `!willBeRetried`, or present for the final attempt). If any is missing, set row status to `'UNKNOWN'` (never `'PASSED'`).
      - Map `testStepFinished` events for `startedId` by `testStepId`. Require every `step` in `testCase.testSteps` to have a matching `testStepFinished` record with a recognised `testStepResult.status`; if any `testStepId` is missing, include `'UNKNOWN'` in `worst(statuses)` so the execution fails.
    - In `tools/parity-page/check-parity.mjs`: fail closed (`FAIL feature expanded to 0 executions`) if `expected.executions <= 0` or `expected.steps <= 0`.
    - Add unit tests in `tools/parity-page/tests/check-parity.test.mjs` and `build-page.test.mjs` covering:
      1. Truncated C# NDJSON missing one `testStepFinished` record -> fails gate.
      2. Hook-only C# NDJSON with zero pickle-step `testStepFinished` records -> fails gate.
      3. C# NDJSON missing `testCaseFinished` -> fails gate.
      4. Empty (`0`-byte), missing, and malformed JSON/NDJSON result files for `check-parity.mjs` and `build-page.mjs`, plus empty feature (`0` executions) -> all fail closed (`BACKLOG-105`).
  - **P-15 fail-closed parity and evidence controls (`BACKLOG-103` to `BACKLOG-106`):**
    - `BACKLOG-103`: Update `.batch/check-memory-key-parity.ps1` to accept an optional `-StacksConfig` / `-RepositoryRoot` override (defaulting to current repo paths) and set `$overallPass = $false` (logging `FAIL EMPTY_KEY_SET`) whenever any Stack yields `$keys.Count -eq 0`.
    - `BACKLOG-104`: Update `.batch/generate-feature-parity-report.ps1` to accept `-RepositoryRoot` / `-OutputDirectory` overrides and fail closed (`$overallResult = 'MISSING'`, `$overallPass = $false`, exit `1`) whenever `$canonicalFeatures.Count -eq 0` (or `$canonical` does not exist).
    - `BACKLOG-105`: Extend `.batch/test-ci-evidence-contract.ps1` to test empty (`0`-byte) and malformed JSON, XML, LCOV, text, and audit-summary inputs across all three Stacks; extend `.batch/test-dependency-audit-policy.ps1` to test missing native report, empty (`0`-byte) native report, malformed native report, and missing policy file; add a dedicated PowerShell control script `.batch/test-coverage-summary-controls.ps1` (or fold into a P-15 bad-input control suite) exercising `demo-apps/demoapp003-csharp-specflow/tooling/coverage/Write-CoverageSummary.ps1` (and `CheckCoverage.cs`) against missing directory, missing `coverage.cobertura.xml`, empty/malformed XML, and below-floor (`< 80%`) Cobertura inputs at script exit-code level.
    - `BACKLOG-106`: Extend `.batch/test-documentation-currency.ps1` with empty-file and missing-file negative cases for `check-ra-header-currency.ps1`; update `.batch/check-puzzles-parity.ps1` to accept `-PuzzlesPaths` / `-RepositoryRoot` so negative controls exercise the script's real process exit code (not only the inner helper) including empty (`0`-byte) and missing files; add exit-code negative tests (empty canonical folder, missing canonical folder, empty/missing stack file) for `.batch/check-memory-key-parity.ps1`, `.batch/generate-feature-parity-report.ps1`, `.batch/check-step-text-parity.ps1`, and `demo-apps/demoapp001-typescript-cypress/scripts/check-pages.cjs` (adding a `--app-dir` / env override if needed so temp-fixture bad-input tests run cleanly without touching tracked files).
    - Wire new negative-control suite script(s) into `.batch/run-parity-checks.ps1` AND add both `Documentation currency controls` (`./.batch/test-documentation-currency.ps1`) and the new P-15 bad-input controls step into `.github/workflows/ci.yml` (`demoapp001-typescript-cypress` job) so CI and `.batch/run-parity-checks.ps1` execute the exact same gate set.

### WS-5: Moderate dev-advisory remediation and Dependabot PR consolidation (Risk 7, `BACKLOG-111`)

  - **TypeScript dev-toolchain repair (supersedes Dependabot PRs `#145` and `#148`):**
    - In `demo-apps/demoapp001-typescript-cypress/package.json`:
      - Update `"@cucumber/cucumber": "^13.3.0"` (was `^12.8.3`).
      - Remove `"@cucumber/pretty-formatter": "^3.3.0"` (bundled as `@cucumber/pretty-formatter@4.1.0` inside `@cucumber/cucumber@13.3.0` and exposed as the built-in `'pretty'` formatter).
      - Update `"@typescript-eslint/eslint-plugin": "^8.75.0"` and `"@typescript-eslint/parser": "^8.75.0"` (were `^8.59.3`).
      - Update `"eslint": "^10.16.0"` (was `^10.3.0`).
      - Preserve `express`, `@redocly/cli`, `openapi-backend`, `@serenity-js/*`, `typescript`, `ts-node`, `prettier`, and existing `overrides` (re-check whether `overrides` remain necessary and clean under `npm audit --json`).
    - In `demo-apps/demoapp001-typescript-cypress/tooling/cucumber.js`:
      - Change `format: ['@serenity-js/cucumber:.results/serenity-listener.ndjson', '@cucumber/pretty-formatter']` to `format: ['@serenity-js/cucumber:.results/serenity-listener.ndjson', 'pretty']`.
    - Regenerate `demo-apps/demoapp001-typescript-cypress/package-lock.json` cleanly under Node 24 (`npm install --package-lock-only` followed by `npm ci`), verifying:
      - `node_modules/glob` is completely removed (eliminating `GHSA-3g3m-2fjr-6pw4`, `GHSA-qxr8-q827-836c`, `GHSA-c6wh-w8c3-cv3g`).
      - `minimatch` resolves to `>= 11.0.12` (eliminating `GHSA-g3hv-75wg-m249`, `GHSA-c859-jr93-m5j4`).
      - `cross-spawn` remains `>= 7.1.2` (preserving `BACKLOG-102` / `SUD-MAINT-01`).
      - `npm audit --json` returns **0 total vulnerabilities** (0 critical, 0 high, 0 moderate, 0 low) and `npm audit --omit=dev --json` returns `0`.
      - `@serenity-js/cucumber` emits valid Serenity NDJSON and `cucumber.json` / `cucumber-junit.xml` pass `check-ci-evidence.ps1`, `tools/parity-page/`, and `.batch/test-then-assertion-mutations.ps1`.
  - **GitHub Actions verified 40-character SHA pins (supersedes Dependabot PRs `#123`, `#124`, `#125`, `#143`):**
    - Apply the four verified pins across `.github/workflows/ci.yml` and `.github/workflows/dependency-audit.yml`:
      - `actions/download-artifact@9000827ccba6bdab643e8b6fd33ac0654aef8333 # v8.0.2` (4 references in `ci.yml`, supersedes `#123`).
      - `actions/setup-dotnet@0f4a354dd5547a28c70b7853dbd95d5b67886e73 # v6.1.0` (1 in `ci.yml`, 1 in `dependency-audit.yml`, supersedes `#124`).
      - `actions/setup-python@6d4fd22b20465ccc0f7354476588e8df7c9ca0e0 # v7.1.0` (1 in `ci.yml`, 1 in `dependency-audit.yml`, supersedes `#125`).
      - `actions/setup-node@8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce # v7.2.0` (3 in `ci.yml`, 1 in `dependency-audit.yml`, supersedes `#143`).
    - Update comment header in `.github/dependabot.yml` to note that GitHub repository-level Dependabot security updates for npm may still open advisory PRs even though `dependabot.yml` configures version updates for `github-actions` only, and that lock changes remain governed by `DR-039`.
  - **Local Python `.venv` hygiene:**
    - Rebuild local `demo-apps/demoapp002-python-pytest/.venv` from scratch with `python -m pip install -c requirements-test.lock -e ".[test]"` (untracked local environment; `requirements-test.lock` unchanged unless `pip-audit` reports a new live advisory) so local `coverage`, `pytest 9.1.1`, and `pip-audit` execute offline.

### WS-6: Documentation reconciliation and native execution inventory refresh (Risk 9)

  - Re-measure the four native suites in `DOCS/.analysis/2026-10-07-component-execution-inventory.json` (retaining `recordedOn: "2026-10-07"` per prior convention and appending a dated note for `SUD-MAINT-02`), updating exact test counts, output SHA-256 hashes, and portable LF-normalised source SHA-256 hashes (because WS-1 adds component tests to TS, Python, and C#, and WS-5 modifies `package.json`).
  - Reconcile every Risk 9 drift item and currency-guarded count:
    - `DOCS/.planning/backlog.md`: fix line 180 (`Current sprint focus`), backfill `BACKLOG-088` to `BACKLOG-102` in `## Resolved Items`, fix Maintenance Rule 6 (`DR-019` supersedes `DR-013`), refresh `Next Review Date`, record `BACKLOG-103` to `BACKLOG-111` status transitions and open follow-up `BACKLOG-112` (Risk 5) plus parked Low candidates for Risks 8 and 10, and align Summary table counts.
    - `demo-apps/demoapp001-typescript-cypress/README.md`: update `Minimal Clues` expected result from `STUCK` to `SOLVED` and add `Crosshatch Challenge` (5 puzzles total); narrow line 257 tutor highlight wording to accurately describe implemented `highlightCells`/`highlightUnits` without claiming populated `eliminations` array; update `@cucumber/cucumber` table row to `^13.3.0`; update line 275 retired `Pages` workflow reference to `ci.yml` (`pages-build`/`pages-deploy`); update `Adding New Puzzles` (lines 339-355) to instruct updating all three `puzzles.json` copies (`DR-050`); add Tutor, Generator, and Static Pages to `Implemented Extensions`; update measured component counts.
    - `DOCS/.design/sudoku-solver-platform-specification.md`: update `v1.15` citations to `v1.16`, update Section 3 to five techniques and Section 5.1 to 55 scenarios, and add Puzzle Generator (`BACKLOG-016` / `DR-043`) to Section 6.1 capability matrix.
    - `README.md`: update Audit Trail status (lines 97, 315) from design-only to implemented across all three Stacks; add Puzzle Generator to capability matrix; list all parity scripts (including `check-puzzles-parity.ps1` and `check-ra-header-currency.ps1`); add a standalone `## Development Workflow` section documenting backlog path, plan folder, approval rule, local verification commands, implementation logs, and owner merge authority per `project-layout.md`; update measured component counts.
    - `CLAUDE.md`: update accepted DR range to `DR-001 through DR-053`, remove contradictory stack-tag claims (lines 259, 261, 273) and stale `MIG-04`/`MIG-05` open-debt notes (lines 274-275), correct lint/format scope (`app_src`, `tests`, `tooling`), deduplicate `orchestration-design.md` pointer (lines 290/292), and update measured component counts.
    - `demo-apps/demoapp003-csharp-specflow/README.md`, `demo-apps/demoapp001-typescript-cypress/docs/{README.md,qa-strategy.md}`, `demo-apps/demoapp003-csharp-specflow/docs/{README.md,qa-strategy.md}`, `DOCS/README.md`, `demo-apps/demoapp001-typescript-cypress/app_src/SudokuOrchestrator.ts` (JSDoc lines 16-24), and `CHANGELOG.md` (`[Unreleased]`).
  - Extend `.batch/check-ra-header-currency.ps1` to assert that `DOCS/.planning/backlog.md` Summary totals do not contradict `Current sprint focus` and that `DOCS/.design/sudoku-solver-platform-specification.md` cites active RA `v1.16` and derived scenario count (`55`).

### Risks and mitigations

  - **Cucumber 13 runtime compatibility with `@serenity-js/cucumber` and `ts-node`:** Even though `@serenity-js/cucumber@3.44.1` declares peer support for `@cucumber/cucumber@^13.0.0`, Cucumber 13 changes formatter internals and drops legacy `Cli` exports. *Mitigation:* Isolate WS-5 in its own commit, run `npm run test:ci`, `test-then-assertion-mutations.ps1`, `check-ci-evidence.ps1`, and `tools/parity-page/check-parity.mjs` locally before pushing; if `@serenity-js/cucumber` exhibits a runtime incompatibility, pause and present a revised plan (e.g. upgrading `@serenity-js/*` within `^3.x` or pinning a clean path) rather than shipping broken Serenity output.
  - **Docker disk capacity on Windows host:** Building multi-SDK container images (`.NET 10`, `Node 24`, `Python 3.13`, `performance`) consumes several GB. *Mitigation:* Follow workspace Docker Storage rule (`$env:COMPUTERNAME` check -- `D:\_DockerData` on `DESKTOP-5DD0NB0`, verify free capacity before `docker compose build`).
  - **Currency-guard breakage from new component tests or `package.json` edits:** `check-ra-header-currency.ps1` hashes `package.json` and all component test files. *Mitigation:* Re-measure and refresh `2026-10-07-component-execution-inventory.json` and all guarded READMEs/QA docs in WS-6 and run `test-documentation-currency.ps1` before finishing.
  - **Feature edit drift across the four copies:** Rewording line 343 in `BasicSudokuSolverLogic.feature` must stay byte-identical across `features-shared/` and all three Stacks. *Mitigation:* Copy mechanically from `features-shared/` and gate with `generate-feature-parity-report.ps1` and `check-step-text-parity.ps1`.

## Steps

Execute strictly in order after explicit owner approval of this plan version:

1. **Governance baseline and approval commit:**
   - Re-verify `git fetch origin`, `main` HEAD (`76dd5c4`), open PRs, and owner approval wording.
   - Create topic branch `maint/sud-maint-02-tranche-1` from reconciled `main`.
   - Record the owner's verbatim approval in this plan (`status: approved`, `approved: "<UTC date>"`, `approved-by`, `merge-authority: owner`), update `DOCS/.implementation-plans/_index.md`, and commit the approved plan and index as Commit 1 before any code edit.
   - Set `status: in-progress` and `delivered: in-progress` when implementation begins.
2. **Specification and decision record (`DR-053`, Commit 2):**
   - Append `DR-053` to `decision-register.md` governing the rewording of `BasicSudokuSolverLogic.feature` line 343 to align with `DR-035`, updating footer to `Next ID: DR-054`.
   - Update `CLAUDE.md` accepted DR range to `DR-001 through DR-053`.
   - Allocate `BACKLOG-107` to `BACKLOG-112` (and parked Low follow-ups for Risks 8 and 10) in `DOCS/.planning/backlog.md`.
   - Update `features-shared/util-tests/sudoku-solver/BasicSudokuSolverLogic.feature` line 343 (`When attempting to load the puzzle via PuzzleLoader`) and copy byte-identically to:
     - `demo-apps/demoapp001-typescript-cypress/tests/features/BasicSudokuSolverLogic.feature`
     - `demo-apps/demoapp002-python-pytest/tests/features/BasicSudokuSolverLogic.feature`
     - `demo-apps/demoapp003-csharp-specflow/tests/features/BasicSudokuSolverLogic.feature`
3. **WS-1: Solver soundness across all three Stacks (`BACKLOG-107`, Commit 3):**
   - Capture the must-fail baseline by adding the phantom X-Wing regression test first in TS, Python, and C# and proving all three fail on the unpatched solvers (corrupting `(6, 3)` to `9` / `solutions: 0`).
   - Implement incremental peer candidate invalidation, `isValidPlacement` guards, and stale-line/pair re-verification in:
     - `demo-apps/demoapp001-typescript-cypress/app_src/SudokuSolver.ts`
     - `demo-apps/demoapp002-python-pytest/app_src/sudoku_solver.py`
     - `demo-apps/demoapp003-csharp-specflow/app_src/SudokuSolver.cs`
   - Complete both regression tests (phantom X-Wing and multi-pair `nakedPairs`) in:
     - `demo-apps/demoapp001-typescript-cypress/tests/component/solver-techniques.contract.test.ts`
     - `demo-apps/demoapp002-python-pytest/tests/component/test_solver_techniques.py`
     - `demo-apps/demoapp003-csharp-specflow/tests/component/SolverTechniqueContractTests.cs`
   - Verify all three Stacks' component and BDD suites pass.
4. **WS-2: `DEMOAPP003` Dockerfile and Compose/CI coverage parity (`BACKLOG-108`, Commit 4):**
   - Check Windows host Docker drive capacity (`$env:COMPUTERNAME` -> `D:\_DockerData` on `DESKTOP-5DD0NB0`).
   - Record must-fail baselines: confirm `demoapp002/tooling/verify.py` fails open before fix (already observed), and confirm unpatched `demoapp003/Dockerfile` fails build due to missing `tests/component/*.csproj`.
   - Edit:
     - `demo-apps/demoapp003-csharp-specflow/Dockerfile` (copy component `.csproj` + `packages.lock.json`, non-root `USER appuser` before `dotnet restore --locked-mode`, `NUGET_PACKAGES=/workspace/.nuget/packages`, invoke `tooling/verify.sh`).
     - Create `demo-apps/demoapp003-csharp-specflow/tooling/coverage/CheckCoverage.cs` and `demo-apps/demoapp003-csharp-specflow/tooling/verify.sh`.
     - `demo-apps/demoapp001-typescript-cypress/package.json` (add `npm run test:coverage` to `verify`).
     - `demo-apps/demoapp002-python-pytest/tooling/verify.py` (fail closed with exit `1` when `coverage` is missing).
     - `demo-apps/demoapp002-python-pytest/Dockerfile` (remove unpinned `pip install --upgrade pip`).
     - `tooling/performance/Dockerfile` (digest-pinned multi-stage Node 24 copy and non-root `USER appuser`).
     - `docker-compose.yml` (update `demoapp003-tests` command to `bash ./tooling/verify.sh`).
   - Prove with real `docker compose config`, `docker compose build`, and `docker compose run --rm` for `demoapp001-tests`, `demoapp002-tests`, `demoapp003-tests`, and `parity-checks` (plus negative test proving below-floor coverage fails inside container).
5. **WS-3: Real `PuzzleLoader` BDD validation and stronger `Then` bindings (`BACKLOG-109`, Commit 5):**
   - Replace `SimulateError` across all three Stacks with real temporary-file `LoadPuzzleFile` Tasks and update step definitions, Questions, and `UseSudokuSolver` filtered-puzzle storage:
     - TS: delete `tests/screenplay/tasks/SimulateError.ts`; add `tests/screenplay/tasks/LoadPuzzleFile.ts`; update `tests/screenplay/tasks/LoadPuzzlesByDifficulty.ts`, `tests/screenplay/abilities/UseSudokuSolver.ts`, `tests/screenplay/questions/GridCell.ts` (`allEmpty()`), `tests/screenplay/questions/MultipleSolvers.ts` (`difficulties()`), `tests/screenplay/questions/ErrorThrown.ts`, `tests/screenplay/step_definitions/puzzleLoader.steps.ts`, `tests/screenplay/step_definitions/integration.steps.ts`, `tests/screenplay/step_definitions/edgeCases.steps.ts`.
     - Python: update `tests/screenplay/tasks/__init__.py` (replace `SimulateError` with `LoadPuzzleFile`, store filtered puzzles in `LoadPuzzlesByDifficulty`), `tests/screenplay/abilities/use_sudoku_solver.py`, `tests/screenplay/questions/__init__.py` (`all_empty()`, `difficulties()`), `tests/screenplay/step_definitions/test_basic_sudoku_solver_logic.py`.
     - C#: update `tests/screenplay/tasks/Tasks.cs` (replace `SimulateError` with `LoadPuzzleFile`, store filtered puzzles in `LoadPuzzlesByDifficulty`), `tests/screenplay/abilities/UseSudokuSolver.cs`, `tests/screenplay/questions/Questions.cs` (`AllEmpty()`, `Difficulties()`), `tests/screenplay/step_definitions/BasicSudokuSolverLogicSteps.cs`.
   - Add `puzzles-difficulty-mismatch` and `empty-grid-no-cells-filled` mutations to `.batch/test-then-assertion-mutations.ps1` (prove both fail on baseline before fix, then killed across all three Stacks after fix).
6. **WS-4: C# Messages completeness (`S-04`), P-15 controls (`BACKLOG-103` to `BACKLOG-106`), and CI wiring (`BACKLOG-110`, Commit 6):**
   - Harden `tools/parity-page/adapters.mjs` (`loadMessages()`) and `tools/parity-page/check-parity.mjs` (`expected.executions <= 0`).
   - Add truncated-NDJSON and empty/missing/malformed input tests to `tools/parity-page/tests/check-parity.test.mjs` and `tools/parity-page/tests/build-page.test.mjs`.
   - Harden `.batch/check-memory-key-parity.ps1` (`BACKLOG-103`), `.batch/generate-feature-parity-report.ps1` (`BACKLOG-104`), `.batch/check-puzzles-parity.ps1` (exit-code negative controls + empty file), and `demo-apps/demoapp001-typescript-cypress/scripts/check-pages.cjs` (configurable `--app-dir` / env support for isolated bad-input testing).
   - Expand `.batch/test-ci-evidence-contract.ps1`, `.batch/test-dependency-audit-policy.ps1`, `.batch/test-documentation-currency.ps1`, and add `.batch/test-p15-verdict-controls.ps1` covering `BACKLOG-103`, `BACKLOG-104`, `Write-CoverageSummary.ps1` / `CheckCoverage.cs`, `check-step-text-parity.ps1`, `check-puzzles-parity.ps1`, and `check-pages.cjs` exit-code negative controls.
   - Wire `.batch/test-p15-verdict-controls.ps1` into `.batch/run-parity-checks.ps1`, and wire both `./.batch/test-documentation-currency.ps1` and `./.batch/test-p15-verdict-controls.ps1` into `.github/workflows/ci.yml`.
7. **WS-5: Moderate dev-advisory remediation and Dependabot consolidation (`BACKLOG-111`, Commit 7):**
   - Capture pre-fix `npm audit --json` baseline (5 moderate advisories: `glob@13.0.6` x3, `minimatch@10.2.6` x2).
   - Update `demo-apps/demoapp001-typescript-cypress/package.json`, `demo-apps/demoapp001-typescript-cypress/tooling/cucumber.js`, and regenerate `demo-apps/demoapp001-typescript-cypress/package-lock.json` under Node 24 (`@cucumber/cucumber@^13.3.0`, built-in `'pretty'`, `@typescript-eslint/*@^8.75.0`, `eslint@^10.16.0`, `minimatch >= 11.0.12`, zero `glob`).
   - Apply the four verified 40-character SHA pins (`#123`, `#124`, `#125`, `#143`) across `.github/workflows/ci.yml` and `.github/workflows/dependency-audit.yml` and update `.github/dependabot.yml` comments.
   - Rebuild local untracked `demo-apps/demoapp002-python-pytest/.venv` from `requirements-test.lock` and verify `pip-audit` reports `0` findings.
8. **WS-6: Documentation reconciliation, execution inventory refresh, and delivery records (Commit 8):**
   - Re-measure all four native suites and update `DOCS/.analysis/2026-10-07-component-execution-inventory.json`.
   - Reconcile `DOCS/.planning/backlog.md`, `demo-apps/demoapp001-typescript-cypress/README.md`, `DOCS/.design/sudoku-solver-platform-specification.md`, `README.md` (including `## Development Workflow`), `CLAUDE.md`, `demo-apps/demoapp003-csharp-specflow/README.md`, `demo-apps/demoapp001-typescript-cypress/docs/{README.md,qa-strategy.md}`, `demo-apps/demoapp003-csharp-specflow/docs/{README.md,qa-strategy.md}`, `DOCS/README.md`, `demo-apps/demoapp001-typescript-cypress/app_src/SudokuOrchestrator.ts` JSDoc, and `CHANGELOG.md`.
   - Extend `.batch/check-ra-header-currency.ps1` and `.batch/test-documentation-currency.ps1` for backlog Summary vs sprint-focus consistency and platform-spec currency.
   - Author dated implementation log in `DOCS/.implementation-logs/2026-12-XX_sud-maint-02-tranche-1-maintenance.md` (no YAML stamp, matching local template).

## Verification

### Positive verification checks

Run Stack commands inside each Stack directory and root checks from the repository root:

  - **DEMOAPP001 (Node 24):** `npm ci`, `npm run verify` (now including `test:coverage`), `npm run test:ci`, `npm run test:coverage:ci`, `npm run check:pages`, `npm audit --json` (`0` total findings), `npm audit --omit=dev --json` (`0` findings).
  - **DEMOAPP002 (Python 3.13, fresh `.venv`):** `python -m pip install -c requirements-test.lock -e ".[test]"`, `python -m pip check`, `python -m tooling.verify` (enforcing 85% coverage floor + full suite), `python -m pytest --junitxml=../../.results/demoapp002/test-results/pytest-junit.xml --cucumberjson=../../.results/demoapp002/test-results/pytest-cucumber.json`, `python -m pip_audit --local --skip-editable --format=json` (`0` findings).
  - **DEMOAPP003 (.NET 10):** `dotnet restore --locked-mode`, `dotnet test --no-restore`, Cobertura coverage + `Write-CoverageSummary.ps1 -MinimumLinePercent 80 -MinimumBranchPercent 80` + `CheckCoverage.cs`, `dotnet package list --vulnerable --include-transitive --format json --no-restore` (`0` findings).
  - **Docker Compose (real builds and runs):** `docker compose config`, `docker compose build demoapp001-tests demoapp002-tests demoapp003-tests`, `docker compose run --rm demoapp001-tests`, `docker compose run --rm demoapp002-tests`, `docker compose run --rm demoapp003-tests`, `docker compose run --rm parity-checks`, plus `docker compose --profile benchmark build performance-benchmarks`.
  - **Parity, mutation, audit, and evidence gates:**
    - `.batch/run-parity-checks.ps1` (all gates including `test-documentation-currency.ps1` and `test-p15-verdict-controls.ps1`).
    - `.batch/test-then-assertion-mutations.ps1` for `demoapp001`, `demoapp002`, and `demoapp003` (30/30 mutations killed per Stack, `TrackedFeaturesUnchanged = true`).
    - `.batch/invoke-dependency-audit.ps1` and `.batch/check-ci-evidence.ps1` for all three Stacks (`status=pass blocking=0 findings=0`).
    - `node --test tools/parity-page/tests/*.test.mjs`, `node tools/parity-page/check-parity.mjs`, `node tools/parity-page/build-page.mjs --out <temp>`.
  - **Hosted CI:** All jobs green on the PR in `.github/workflows/ci.yml` and `.github/workflows/dependency-audit.yml` (triggered automatically because `dependency-audit.yml` changes).

### Mandatory failing negative controls

Every workstream must record empirical proof of at least one control that **fails** under the defect or planted bad input:

  - **WS-1 (must-fail before fix):** Run the phantom X-Wing component regression test against the unpatched TS, Python, and C# solvers -> **must fail** (`grid[6][3] === 9`, `solutions === 0`), then pass after incremental peer invalidation.
  - **WS-2 (must-fail controls):**
    - Run `python -m tooling.verify` in a Python environment without `coverage` -> **must exit 1** (previously exited `0`).
    - Run `CheckCoverage.cs` / `Write-CoverageSummary.ps1` on a synthetic Cobertura report with `75%` line coverage (`< 80%`) -> **must exit non-zero**.
  - **WS-3 (must-fail controls):**
    - Run `puzzles-difficulty-mismatch` and `empty-grid-no-cells-filled` mutations in `.batch/test-then-assertion-mutations.ps1` -> **must fail (be killed)** across all three Stacks (both passed falsely before WS-3).
    - Verify `git grep SimulateError` across `demo-apps/` returns zero hits.
  - **WS-4 (must-fail controls):**
    - Feed truncated `reqnroll.ndjson` (missing `testStepFinished` or `testCaseFinished`) to `tools/parity-page/check-parity.mjs` -> **must exit 1** (`PARITY FAIL`).
    - Feed three empty memory-key files to `check-memory-key-parity.ps1` (`BACKLOG-103`), an empty canonical folder to `generate-feature-parity-report.ps1` (`BACKLOG-104`), empty/missing/malformed inputs to all five `BACKLOG-105` evidence gates and all four `BACKLOG-106` consistency checks -> **every single control must exit non-zero**.
  - **WS-5 (must-fail control):** Evaluate the saved pre-fix `npm audit --json` report against the post-fix assertion (`0` findings) -> pre-fix records `5` moderate advisories (`glob` x3, `minimatch` x2), post-fix records `0`.
  - **WS-6 (must-fail control):** Plant a mismatch between `DOCS/.planning/backlog.md` Summary Open count and `Current sprint focus`, or stale `v1.15` in `sudoku-solver-platform-specification.md`, in a temporary copy -> `check-ra-header-currency.ps1` **must exit 1**.

## Delivery

  - **Repository:** `gb.automation.smoketests.sudoku.poc` only for implementation; branch `maint/sud-maint-02-tranche-1` off reconciled `main` (`76dd5c4`).
  - **PR boundary:** One consolidated maintenance PR with clean per-workstream commits (`Commit 1` approved plan + index, then `DR-053` + WS-1 through WS-6) so each workstream is reviewable and independently revertable.
  - **Merge authority:** The project owner retains exclusive merge authority for the PR. No autonomous merging.
  - **Post-merge verification and Dependabot closure:** After owner-authorised merge, verify all seven `main` CI jobs, live GitHub Pages (`/` and `/parity/`), and `dependency-audit.yml` on `main`. Then close the six superseded Dependabot PRs (`#123`, `#124`, `#125`, `#143`, `#145`, `#148`) referencing the merged `SUD-MAINT-02` PR, append the verified `Outcome` section to this plan, and update `_index.md`.
  - **Follow-up in support repositories (separate PRs under `XPS-01` D2):** Refresh paired handover `gb.automation.smoketests.sudoku.poc_session-notes_v10_*.{md,html}` + `session-notes/manifest.json` in `test-automation-portfolio`, and refresh the `gb.automation.smoketests.sudoku.poc` row in `portfolio-prompts/registry.yml` + `README.md`.

## Rollback

  - **Before merge:** Withdraw or revise the draft/open PR on `maint/sud-maint-02-tranche-1`; because each workstream sits in its own commit, WS-5 (Cucumber 13 / npm toolchain) or WS-2 (Dockerfiles) can be dropped cleanly without losing WS-1 (solver soundness) or WS-4 (P-15 controls).
  - **After merge:** Revert the merge commit via a reviewed revert PR (`git revert -m 1 <merge-sha>`) or revert an individual workstream commit (`git revert <commit-sha>`), re-run all Stack suites, parity gates, and CI, reopen affected backlog items, and preserve historical records. Never weaken `DR-038` floors or `DR-039` audit thresholds to force a green build.

## Decisions put to the owner

The five core A5 scope decisions from the 2026-12-14 owner interview under `XPS-01 v1` are recorded first for traceability, followed by four residual sign-off points specific to this child plan (`SD-1` to `SD-4`):

| Decision | Options | Recommended | Owner's answer |
|---|---|---|---|
| **A5-1 (`xWing` / `nakedPairs` soundness)** | (a) Incremental peer invalidation across all 3 Stacks + regression tests; (b) Return after first placement / recompute per digit. | (a) Incremental peer invalidation across all 3 Stacks. | (a) Settled in 2026-12-14 owner interview A5 (Gary Brooks). |
| **A5-2 (`DEMOAPP003` Dockerfile and Compose coverage parity)** | (a) Repair Dockerfile and enforce `DR-038` coverage floors inside Compose containers (`demoapp001-tests` and `demoapp003-tests`); (b) Narrow `BACKLOG-097` / `CHANGELOG.md` to CI-only coverage. | (a) Repair Dockerfile and enforce `DR-038` floors inside Compose containers. | (a) Settled in 2026-12-14 owner interview A5 (Gary Brooks). |
| **A5-3 (`Handle grid with invalid dimensions` and `SimulateError`)** | (a) Preserve `DR-035`, reword feature line 343 via `DR-053`, replace `SimulateError` with real temp-file `PuzzleLoader` calls, and strengthen `allEmpty()` / difficulty assertions; (b) Add dimension checks to `SudokuSolver` constructors. | (a) Preserve `DR-035`, reword via `DR-053`, and retire `SimulateError`. | (a) Settled in 2026-12-14 owner interview A5 (Gary Brooks). |
| **A5-4 (Moderate npm advisories and 6 open Dependabot PRs)** | (a) Clear all 5 moderate dev-only npm advisories and consolidate/supersede PRs `#123`, `#124`, `#125`, `#143`, `#145`, `#148` with verified 40-char SHA pins; (b) Keep moderate advisories under `blockAtOrAbove: high`. | (a) Clear all 5 advisories and consolidate all 6 Dependabot PRs cleanly. | (a) Settled in 2026-12-14 owner interview A5 (Gary Brooks). |
| **A5-5 (Open P-15 candidates `BACKLOG-103` to `BACKLOG-106`, CI doc-currency wiring, and doc reconciliation)** | (a) Implement `BACKLOG-103` to `BACKLOG-106` plus `S-04` truncation fix, wire `test-documentation-currency.ps1` into CI, and reconcile doc/backlog drift; (b) Defer P-15 candidates. | (a) Implement all P-15 controls, `S-04`, CI wiring, and doc reconciliation. | (a) Settled in 2026-12-14 owner interview A5 (Gary Brooks). |
| **SD-1 (Child plan approval, `DR-053` wording, and Cucumber 13 built-in `pretty` formatter)** | (a) Approve `SUD-MAINT-02 v1` in full, including `DR-053` (`When attempting to load the puzzle via PuzzleLoader`), switching `tooling/cucumber.js` to Cucumber 13's built-in `'pretty'` formatter (removing redundant `@cucumber/pretty-formatter@^3.3.0`), and allocating `BACKLOG-107` to `BACKLOG-112`; (b) Request revisions before implementation. | (a) Approve `SUD-MAINT-02 v1` in full. | (a) Approved in full by Gary Brooks on 2026-12-16 (`> Approve REVIEWS-INDEX-RULE v1 and all 7 Tranche 1 child plans`). |
| **SD-2 (Risk 5 Layer-2 Screenplay thinness boundary)** | (a) Keep pre-existing Layer-2 refactors (`nakedPairs`, `xWing`, `edgeCases`, `orchestration` steps + automated import guard) bounded as follow-up `SUD-MAINT-03` (`BACKLOG-112`), while keeping all WS-3 edited loader steps thin via `LoadPuzzleFile`; (b) Expand `SUD-MAINT-02` to include all Risk 5 refactors in this PR. | (a) Bound Risk 5 as follow-up `SUD-MAINT-03` (`BACKLOG-112`) so Tranche 1 stays cohesive and reviewable. | (a) Approved by Gary Brooks on 2026-12-16; Risk 5 bounded as follow-up `SUD-MAINT-03` (`BACKLOG-112`). |
| **SD-3 (Low Risks 8 and 10 disposition)** | (a) Log Low Risks 8 (expanded ESLint, `app.js` fetch abort, `.batch/` `.bat`/`Invoke-Expression`) and 10 (DEMOAPP001 coverage scope, `openapi.contract.test.ts` `validateRequest`, `openapi.yaml` `generator` tag) as parked `Open` backlog candidates for a later polish PR; (b) Promote selected items into `SUD-MAINT-02`. | (a) Log as parked `Open` follow-up candidates. | (a) Approved by Gary Brooks on 2026-12-16; logged as parked candidates in `DOCS/.planning/backlog.md`. |
| **SD-4 (Disposition of superseded Dependabot PRs `#123`, `#124`, `#125`, `#143`, `#145`, `#148`)** | (a) Close all 6 superseded Dependabot PRs with cross-reference comments only after `SUD-MAINT-02` merges and `main` CI is green; (b) Close them earlier or leave Dependabot to autoclose. | (a) Close explicitly with cross-reference only after verified `main` integration. | (a) Approved by Gary Brooks on 2026-12-16; none closed before verified `main` integration. |

## Owner authorisation

Umbrella direction (`XPS-01 v1` + 2026-12-14 owner interview A5, Gary Brooks) authorised preparing this consolidated child plan and stopping for explicit review before any coding, installation, or Git mutation.

- **Approved by:** Gary Brooks
- **Date:** `2026-12-16`
- **Merge authority:** `owner` (open PR; never merge autonomously)
- **Verbatim owner decision:**
  > Approve REVIEWS-INDEX-RULE v1 and all 7 Tranche 1 child plans
- **Baseline reconciliation note:** Between read-only planning (`76dd5c4`, 2026-12-15) and implementation start (`2026-12-20`), `origin/main` advanced to `972a4cb` via PR `#152` (`LIFECYCLE-P7-B3`). Branch `maint/sud-maint-02-tranche-1` is cut from `972a4cb`, preserving PR `#152`'s additions (`DOCS/.implementation-plans/2026-12-15-lifecycle-p7-b3-workflow.md`, `_index.md` row, `DOCS/.templates/implementation-plan.template.md`, `README.md` `## Development Workflow`, and `CLAUDE.md` additions).

## Outcome

Approved on 2026-12-16 (`status: approved`, `approved-by: Gary Brooks`, `merge-authority: owner`). Approval record and backlog allocation committed first (`5b11168`), followed by `DR-053` (`653f2cd`) and isolated per-workstream commits for WS-1 (`27fe9b9`), WS-2 (`b42f35a`), WS-3 (`03317e7`), WS-4 (`380d9e0`), WS-5 (`ee276eb`), and WS-6 (`2026-12-20`). Native measurements refreshed (`117` TS / `12` OpenAPI / `34` Python / `32` C#), `0` advisories across npm/pip/NuGet, and delivery evidence recorded in [`2026-12-20_sud-maint-02-tranche-1-maintenance.md`](../.implementation-logs/2026-12-20_sud-maint-02-tranche-1-maintenance.md).

### Post-merge verification (2026-12-21)

  - **Merged PR:** [PR #153](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/pull/153) merged to `main` by owner Gary Brooks at `9a37126936213b4ce7f67030f9a5db0e4adc220d` (`9a37126`).
  - **Exact-merge `main` CI and Pages:** `CI` run [`50838171000`](https://github.com/GBrooks1970/gb.automation.smoketests.sudoku.poc/actions/runs/50838171000) passed (`success`); live `/parity/` evidence page `https://gbrooks1970.github.io/gb.automation.smoketests.sudoku.poc/parity/` returned HTTP `200`.
  - **Dependabot closure (`SD-4`):** Closed superseded Dependabot PRs `#123`, `#124`, `#125`, `#145`, and `#148` (`#143` was already closed prior to merge). A newly opened Dependabot PR `#155` (`actions/upload-pages-artifact` `5.0.0 -> 5.0.1`) remains open untouched for separate owner review.
  - **Remaining backlog state:** `BACKLOG-112` (`SUD-MAINT-03`, Risk 5 Layer-2 Screenplay thinness refactor) remains the sole `Open` backlog item (`1 Open`, `0 In Progress`, `134 Resolved`, `135 Total`). Paired portfolio handover `v10` written in `test-automation-portfolio/session-notes/`.
