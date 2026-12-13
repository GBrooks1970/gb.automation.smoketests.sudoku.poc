# Risks and Issues

[<- Back to Index](00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md) | [Next: Project Reviews ->](03_PROJECT_REVIEWS/PROJECT_001_gb.automation.smoketests.sudoku.poc.md)

**Reviewer:** AI assistant (Antigravity Gemini 4)
**Date:** 2026-12-13T14:51Z

Risks are numbered from highest to lowest priority. **Observed** indicates behaviour proven by commands recorded in [ANNEX/VALIDATION_EVIDENCE.md](ANNEX/VALIDATION_EVIDENCE.md). **Inference** indicates static code analysis not executed directly in this review.

| # | Severity | Title | Backlog Status |
|---|---|---|---|
| 1 | High | `SudokuSolver.xWing()` uses a stale candidate cache and corrupts a uniquely solvable Sudoku | Untracked (new finding) |
| 2 | High | `DEMOAPP003` Dockerfile is unbuildable and Compose verification drifts from CI | Contradicts `BACKLOG-097` (Resolved) |
| 3 | Medium | C# Cucumber Messages parity adapter accepts truncated step-result evidence | Untracked (prior Codex v3 `S-04`) |
| 4 | Medium | Three canonical BDD scenarios fabricate errors via `SimulateError` alongside weak `Then` bindings | Untracked (new finding) |
| 5 | Medium | Screenplay Layer-2 thinness regression across step definitions | Contradicts `DR-015` / `CLAUDE.md` |
| 6 | Medium | Open P-15 verdict-script negative-control gaps and CI omission of `test-documentation-currency.ps1` | Partially tracked (`BACKLOG-103..106`) |
| 7 | Low | Residual moderate dev-dependency advisories, open Dependabot PR backlog, and local `.venv` drift | Tracked (`BACKLOG-102` residual) |
| 8 | Low | Narrow TypeScript ESLint rules, unguarded puzzle-load fetch race, and `.batch/` script hygiene | Untracked (new finding) |
| 9 | Low | Internal `DOCS/.planning/backlog.md` contradictions and unguarded specification/README drift | Untracked (contradicts backlog) |
| 10 | Low | Selected-scope DEMOAPP001 coverage masks 39.06% `SudokuApiService.ts` and excludes newer modules | Untracked (new finding) |

---

## Risk 1 - `SudokuSolver.xWing()` uses a stale candidate cache and corrupts a uniquely solvable Sudoku (High)

**Risk Description/Explanation**
Across all three Stacks, `xWing()` / `x_wing()` / `XWing()` computes `cellCandidates` once before looping `digit = 1..9`. When an X-Wing for an earlier digit eliminates that digit from a cell and leaves one remaining candidate `val`, `eliminateAndPlace` writes `val` directly into `grid[r][c]` without removing `val` from the cached `cellCandidates` of peer cells in row `r`, column `c`, or block `(br, bc)`. When the loop reaches `digit = val`, the newly placed cell is skipped because `grid[r][c] !== 0`, while its peers in the same row/column retain stale `val` entries in `cellCandidates`. If two such peers remain empty in that row (or column), `xWing()` treats a unit that ALREADY contains `val` as a valid 2-candidate X-Wing base line, pairs it with another line, eliminates the true solution digit `val` from a valid cell, and places a mathematically wrong digit. A related intra-unit stale-candidate pattern exists in `nakedPairs()` when multiple pairs act on the same unit.

**Evidence Outline**
- [SudokuSolver.ts](demo-apps/demoapp001-typescript-cypress/app_src/SudokuSolver.ts) (lines 369-395, 400-410): builds `cellCandidates` once at lines 369-376, sets `this.grid[r][c] = val` at line 392 without updating peer entries in `cellCandidates`, and scans `cellCandidates` across `digit = 1..9` at lines 397-489.
- [sudoku_solver.py](demo-apps/demoapp002-python-pytest/app_src/sudoku_solver.py) (lines 261-357): identical single-snapshot `cell_candidates` dictionary mutated only for the eliminated digit at line 273 while `self.grid[r][c] = val` is placed at line 282.
- [SudokuSolver.cs](demo-apps/demoapp003-csharp-specflow/app_src/SudokuSolver.cs) (lines 345-475): identical single-snapshot `cellCandidates` dictionary (Inference for C# runtime; exact code parity with TS and Python).
- Related intra-unit pattern: [SudokuSolver.ts](demo-apps/demoapp001-typescript-cypress/app_src/SudokuSolver.ts) (lines 253-316), [sudoku_solver.py](demo-apps/demoapp002-python-pytest/app_src/sudoku_solver.py) (lines 188-227), [SudokuSolver.cs](demo-apps/demoapp003-csharp-specflow/app_src/SudokuSolver.cs) (lines 237-302).
- **Observed** (reproduced in both Python and TypeScript; full grid and script in [ANNEX/VALIDATION_EVIDENCE.md](ANNEX/VALIDATION_EVIDENCE.md)): on a valid, conflict-free 9x9 Sudoku grid verified to have exactly **1 unique solution** (`UniquenessOracle.countSolutions(g, 2) === 1`), calling `xWing()` placed `5` at `(0, 0)` during `digit = 1`, then triggered a phantom X-Wing for `digit = 5` on rows `0` and `5` / columns `3` and `7`, placing wrong digit `9` at `(6, 3)` (unique solution is `5`). After `xWing()`, `UniquenessOracle.countSolutions(s.getGrid(), 2)` dropped to **0** (unsolvable corrupted puzzle) in both TypeScript and Python.

```typescript
// demo-apps/demoapp001-typescript-cypress/app_src/SudokuSolver.ts (lines 383-395)
      cands.delete(digit);
      if (cands.size === 1 && this.grid[r][c] === EMPTY_CELL) {
        const val = Array.from(cands)[0];
        ...
        this.grid[r][c] = val;
        changed = true;
        // Peer entries in cellCandidates still retain `val`, causing phantom X-Wings
        // when the outer loop reaches `digit = val`.
      }
```

**Impact Analysis**
- Violates core mathematical soundness of a deterministic Sudoku solver (`DOCS/.design/sudoku-solver-platform-specification.md` Section 3): a valid, uniquely solvable puzzle can be silently corrupted into an unsolvable state (`solutions: 1 -> 0`) without raising an error or even triggering immediate `noConstraintViolations()` failure.
- Affects DEMOAPP001 `POST /api/solve`, `SudokuTutorService.tryXWing()`, and `difficulty-grader.ts` (which delegates to `SudokuTutorService`), as well as all three parity Stacks.
- Not tracked anywhere in `DOCS/.planning/backlog.md`.

**Refactor Recommendation and Strategy**
- Whenever `eliminateAndPlace` writes `val` to `grid[r][c]`, remove `val` from `cellCandidates` for every peer cell in row `r`, column `c`, and the containing 3x3 block (and delete `(r, c)` from `cellCandidates`), or recompute `cellCandidates` per `digit` pass and skip any row/column that already contains `digit` (`isInRow`/`isInCol`).
- Apply the same peer-candidate invalidation when `nakedPairs()` places a digit inside `processUnit`, and re-verify `isValidPlacement(r, c, val)` before committing any placement.
- Add the minimal uniquely solvable regression grid from [ANNEX/VALIDATION_EVIDENCE.md](ANNEX/VALIDATION_EVIDENCE.md) as a focused component test in all three Stacks (TS, Python, C#), asserting that `xWing()` never places a digit contradicting the unique solution and preserves `countSolutions === 1`.

---

## Risk 2 - `DEMOAPP003` Dockerfile is unbuildable and Compose verification drifts from CI (High)

**Risk Description/Explanation**
`BACKLOG-097` (`TRIAGE-27`) was marked `Resolved` in `DOCS/.planning/backlog.md` (lines 2024-2041) and `CHANGELOG.md` (line 16) with the claim that Docker Compose runs the exact same verification suite as CI across all three Stacks (including coverage floors) using digest-pinned images and non-root users. Inspection of the committed Dockerfiles, `docker-compose.yml`, `package.json`, and `tooling/verify.py` shows multiple breakages and parity gaps:
1. `demo-apps/demoapp003-csharp-specflow/Dockerfile` copies `DemoApp003.CSharp.SpecFlow.sln` and three project directories, then runs `dotnet restore --locked-mode`, but omits `tests/component/*.csproj` and `tests/component/packages.lock.json` even though `DemoApp003.CSharp.SpecFlow.sln` (line 12) explicitly references `DemoApp003.ComponentTests.csproj`.
2. In the same `Dockerfile`, `RUN dotnet restore --locked-mode` executes as `root` (populating `/root/.nuget/packages` and writing `/root/.nuget/packages` paths into `obj/project.assets.json`), after which the image switches to `USER appuser` (UID 1000) before `CMD ["dotnet", "test", "--no-restore"]`. Under `appuser`, `/root/.nuget/packages` is unreadable (Inference; Docker build was not run per review scope).
3. `DEMOAPP001` `npm run verify` (`package.json` line 33) omits `npm run test:coverage` (the DR-038 coverage floor), directly contradicting `CHANGELOG.md` line 16 ("DEMOAPP001 invokes `npm run verify` (... coverage floor ...)").
4. `DEMOAPP003` Compose (`docker-compose.yml` line 28) runs `dotnet test --no-restore`, omitting `--collect:"XPlat Code Coverage"` and `Write-CoverageSummary.ps1` (80%/80% floors).
5. `DEMOAPP002` `tooling/verify.py` (lines 20-32) fails open: if `coverage` is not installed, it prints an informational note and exits 0 without enforcing the 85% floor (**Observed** live in this review: `PY_VERIFY_EXIT=0` with `coverage` absent).
6. `demoapp002/Dockerfile` (line 10) executes an unpinned `pip install --upgrade pip`, and `tooling/performance/Dockerfile` (lines 1-17) runs as `root` and pipes a remote NodeSource script into `bash` (`curl -fsSL https://deb.nodesource.com/setup_24.x | bash -`).

**Evidence Outline**
- [Dockerfile](demo-apps/demoapp003-csharp-specflow/Dockerfile) (lines 5-21) vs [DemoApp003.CSharp.SpecFlow.sln](demo-apps/demoapp003-csharp-specflow/DemoApp003.CSharp.SpecFlow.sln) (line 12): missing `tests/component/` `COPY` before `dotnet restore --locked-mode`; `USER appuser` declared at line 19 after root restore at line 14.
- [package.json](demo-apps/demoapp001-typescript-cypress/package.json) (line 33): `"verify": "npm run build && npm run lint && npm run format:check && npm run test:api && npm run verify:openapi && npm test"` (no `test:coverage`).
- [docker-compose.yml](docker-compose.yml) (lines 4-28): `demoapp001-tests` calls `npm run verify`; `demoapp003-tests` calls `dotnet test --no-restore`.
- [verify.py](demo-apps/demoapp002-python-pytest/tooling/verify.py) (lines 20-32): `except ImportError: has_coverage = False` falls back to `pytest tests/component` and exits 0. **Observed:** running `.venv\Scripts\python.exe -m tooling.verify` printed `Note: 'coverage' package not installed in active environment; running component tests directly.` and returned `PY_VERIFY_EXIT=0`.
- [Dockerfile](demo-apps/demoapp002-python-pytest/Dockerfile) (lines 5, 10): `useradd -m -u 1000 appuser` (note: `backlog.md` line 2039 states UID/GID 10001) and `python -m pip install --upgrade pip`.
- [Dockerfile](tooling/performance/Dockerfile) (lines 5-6, 14): `curl -fsSL https://deb.nodesource.com/setup_24.x | bash -` as `root`; `--break-system-packages` against Debian base `python3`.
- Contradicted records: [backlog.md](DOCS/.planning/backlog.md) (lines 2034-2040, validated only with `docker compose config`) and [CHANGELOG.md](CHANGELOG.md) (line 16).

**Impact Analysis**
- A contributor or reviewer running the root `README.md` command `docker compose run --rm demoapp003-tests` hits an immediate container build failure (Inference from missing `.csproj` in build context layer) and, once copied, a NuGet cache permission failure under `appuser`.
- Running `demoapp001-tests`, `demoapp002-tests` (in a partial local venv), or `demoapp003-tests` reports green even when DR-038 coverage floors are breached or unmeasured, breaking the advertised Compose-to-CI verification parity.

**Refactor Recommendation and Strategy**
- In `demo-apps/demoapp003-csharp-specflow/Dockerfile`: add `COPY tests/component/*.csproj tests/component/` and `COPY tests/component/packages.lock.json tests/component/`; set `ENV NUGET_PACKAGES=/workspace/.nuget/packages` (or switch to `USER appuser` before `dotnet restore --locked-mode` with owned cache/workspace dirs) so `--no-restore` succeeds as non-root.
- Add `npm run test:coverage` to DEMOAPP001's `verify` script; add a C# verify script/command in DEMOAPP003 that runs `Write-CoverageSummary.ps1` with 80/80 floors (or install `pwsh`/use a lightweight C# threshold check inside the container); and make `demoapp002/tooling/verify.py` fail closed (`sys.exit(1)`) when `coverage` is missing.
- Remove unpinned `pip install --upgrade pip` from `demoapp002/Dockerfile` and pin/verify the Node binary (or use a multi-stage copy from the pinned `node:24` image) with a non-root user in `tooling/performance/Dockerfile`.
- Verify every container target with real `docker compose build` and `docker compose run --rm` executions rather than `docker compose config` alone.

---

## Risk 3 - C# Cucumber Messages parity adapter accepts truncated step-result evidence (Medium)

**Risk Description/Explanation**
`tools/parity-page/adapters.mjs` (`loadMessages`) constructs each C# scenario's visible steps from the static `pickle.steps` definition, but determines execution status solely by calling `worst()` over whichever `testStepFinished` records happen to exist for the latest `testCaseStartedId`. It never checks whether every `testCase.testSteps` entry (or every `pickle.steps` ID) produced a terminal `testStepFinished`, nor whether `testCaseFinished` was emitted. As a result, a truncated, interrupted, or hook-only `reqnroll.ndjson` file passes `check-parity.mjs` as `PARITY PASS` with full scenario and step counts.

**Evidence Outline**
- [adapters.mjs](tools/parity-page/adapters.mjs) (lines 52-77): `steps: pickle.steps.map(...)` (line 72) and `status: worst(results.map((r) => r.testStepResult.status))` (line 73), with no check that `results` matches `testCase.testSteps` or that `testCaseFinished` exists.
- [check-parity.test.mjs](tools/parity-page/tests/check-parity.test.mjs) (lines 67-86, 151-158): tests failed steps and missing `meta`, but does not test missing `testStepFinished` or missing `testCaseFinished` records.
- **Observed** (reproduced against `main` `de4a75a` on a temporary copy of `tools/parity-page/tests/fixtures`): removing 72 of 85 `testStepFinished` records (leaving only 1 per execution) and removing all `testCaseFinished` records yielded `ok: true`, `verdict: "PARITY PASS"` for `13 executions, 72 steps each`.
- Previously reported as `S-04` in [02_RISKS_AND_ISSUES.md](DOCS/.review/CODE_REVIEW_CODEX_v3_20261105T0858Z/02_RISKS_AND_ISSUES.md) (lines 33-39), yet never transferred to `DOCS/.planning/backlog.md` (not covered by `BACKLOG-103..106`).

**Impact Analysis**
- The `/parity/` public evidence page and the `parity` CI job claim to verify what each Stack actually executed (`DR-047`). Accepting incomplete Cucumber Messages weakens that claim for C#: a crashed or truncated Reqnroll run that passed its first hook or step could pass the results-level gate.
- Does not indicate that current CI `.NET` runs are failing; it is a gate-integrity vulnerability.

**Refactor Recommendation and Strategy**
- In `loadMessages()`, verify for each `pickle` that: (a) a `testCase` and `testCaseStarted` exist; (b) a matching `testCaseFinished` exists for the selected `startedId`; and (c) every `testStep` in `testCase.testSteps` (mapped via `testStepId`, preserving retry semantics on the final attempt) has exactly one terminal `testStepFinished` record with a valid `testStepResult.status` (treating missing records as `UNKNOWN` -> fail).
- Add negative unit tests in `tools/parity-page/tests/check-parity.test.mjs` covering: (1) one missing final `testStepFinished`, (2) hook-only `testStepFinished` with zero pickle-step results, and (3) missing `testCaseFinished`.
- Track alongside `BACKLOG-105` in `DOCS/.planning/backlog.md`.

---

## Risk 4 - Three canonical BDD scenarios fabricate errors via `SimulateError` alongside weak `Then` bindings (Medium)

**Risk Description/Explanation**
Despite `BACKLOG-078`, `BACKLOG-089`, and `BACKLOG-090` strengthening most `Then` and candidate `Given` bindings, three canonical BDD scenarios in `BasicSudokuSolverLogic.feature` still do not execute any production code (`PuzzleLoader` or `SudokuSolver`). Instead, their `Given` steps call `SimulateError.forInvalidRowCount()` or `SimulateError.forInvalidCellValue()`, which construct hardcoded `Error` / `ValueError` / `InvalidDataException` instances in test code, and their `Then` steps assert against those fabricated strings. In addition, two `Then` bindings remain overly weak across all three Stacks, and one `When` binding behaves asymmetrically across Stacks.

**Evidence Outline**
- Hardcoded error fabrication across all three Stacks:
  - [SimulateError.ts](demo-apps/demoapp001-typescript-cypress/tests/screenplay/tasks/SimulateError.ts) (lines 13-26): `new Error('Puzzle "test" (index 0) must have exactly 9 rows')` and `new Error('Puzzle "Bad" has invalid value at [0][0]: ' + value)` without calling `PuzzleLoader` or `SudokuSolver`.
  - [tasks/\_\_init\_\_.py](demo-apps/demoapp002-python-pytest/tests/screenplay/tasks/__init__.py) (lines 532-548): identical hardcoded `ValueError` fabrication.
  - [Tasks.cs](demo-apps/demoapp003-csharp-specflow/tests/screenplay/tasks/Tasks.cs) (lines 460-476): identical hardcoded `InvalidDataException` fabrication.
  - Affected scenarios in [BasicSudokuSolverLogic.feature](features-shared/util-tests/sudoku-solver/BasicSudokuSolverLogic.feature): lines 236-240 (`Validate puzzle grid dimensions on load`), lines 242-246 (`Validate puzzle grid values on load`), and lines 341-345 (`Handle grid with invalid dimensions` - note `SudokuSolver` constructor itself performs no dimension check per `DR-035`; validation lives in `PuzzleLoader`).
  - Contrast: lines 248-256 (`Reject JSON boolean puzzle cell values on load`) writes a real temporary `puzzles.json` and invokes the real `LoadPuzzles` / `PuzzleLoader` in all three Stacks.
- Weak `Then` assertions across all three Stacks:
  - `Then "no cells should be filled"` ([BasicSudokuSolverLogic.feature](features-shared/util-tests/sudoku-solver/BasicSudokuSolverLogic.feature), line 334): [integration.steps.ts](demo-apps/demoapp001-typescript-cypress/tests/screenplay/step_definitions/integration.steps.ts) (lines 70-73) asserts `assert.ok(!filled)` where `filled = GridCell.allFilled()`; [test_basic_sudoku_solver_logic.py](demo-apps/demoapp002-python-pytest/tests/screenplay/step_definitions/test_basic_sudoku_solver_logic.py) (lines 790-792) asserts `GridCell.has_empty_cells()`; [BasicSudokuSolverLogicSteps.cs](demo-apps/demoapp003-csharp-specflow/tests/screenplay/step_definitions/BasicSudokuSolverLogicSteps.cs) (lines 679-681) asserts `GridCell.HasEmptyCells()`. All three pass if 80 of 81 cells are filled.
  - `Then 'only puzzles marked as "{difficulty}" should be returned'` (feature line 267): [puzzleLoader.steps.ts](demo-apps/demoapp001-typescript-cypress/tests/screenplay/step_definitions/puzzleLoader.steps.ts) (lines 155-158), Python (lines 676-679), and C# (lines 586-591) assert only `MultipleSolvers.count() > 0` without checking any puzzle's `difficulty` attribute.
- Asymmetric `When` binding: `When 'the PuzzleLoader is initialized with "{file_path}"'` (feature line 232) instantiates `LoadPuzzles.from_path(file_path)` in Python (lines 605-607), is an empty comment in TypeScript ([puzzleLoader.steps.ts](demo-apps/demoapp001-typescript-cypress/tests/screenplay/step_definitions/puzzleLoader.steps.ts), lines 83-85), and asserts only non-empty `filePath` in C# (lines 521-523).

**Impact Analysis**
- Removing dimension or range checks from `PuzzleLoader` would not fail the two canonical `PuzzleLoader` BDD validation scenarios (the focused component suites would still catch it, but the BDD living documentation gives false assurance).
- A solver regression that placed arbitrary digits on an empty grid while leaving one cell empty would pass `Handle empty grid appropriately`.
- A `getPuzzlesByDifficulty` filter bug returning wrong-difficulty puzzles would pass `Get puzzles by difficulty` as long as 1 puzzle was returned.

**Refactor Recommendation and Strategy**
- Replace `SimulateError.forInvalidRowCount` and `forInvalidCellValue` in the `PuzzleLoader` scenarios with real temporary-file loads through `LoadPuzzles` (matching the pattern already established in the boolean-cell scenario, encapsulated in a Task). For the `Handle grid with invalid dimensions` scenario (lines 341-345), either validate grid dimensions in `SudokuSolver` constructor or reword the canonical feature via a DR to reflect `DR-035`'s boundary (loader validates structure).
- Add a `GridCell.allEmpty()` / `filledCount() === 0` Question for `Then "no cells should be filled"`, and assert every returned puzzle's `difficulty` equals the requested difficulty (case-insensitively) in `only puzzles marked as "{difficulty}" should be returned`.
- Add planted mutation controls for these assertions in `.batch/test-then-assertion-mutations.ps1`.

---

## Risk 5 - Screenplay Layer-2 thinness regression across step definitions (Medium)

**Risk Description/Explanation**
`DR-015` (`MIG-05`) and `CLAUDE.md` (line 249) establish as a core Screenplay contract that Layer-2 step definitions never import Abilities (`UseSudokuSolver`, `LoadPuzzles`) or Subject Application classes directly, delegating all actions through `actor.attemptsTo(...)` and all observations through `actor.answer(...)`. During recent feature and remediation additions (`BACKLOG-061`, `BACKLOG-062`, `BACKLOG-089`, `BACKLOG-090`), direct Ability lookups, direct Actor Memory mutations, and even direct production `SudokuSolver` instantiation crept back into step definitions across all three Stacks.

**Evidence Outline**
- Declared rule: [decision-register.md](decision-register.md) (lines 718, 732: "Step definition files no longer import `UseSudokuSolver` or `LoadPuzzles`; Layer 2 is consistently thin") and [CLAUDE.md](CLAUDE.md) (line 249).
- DEMOAPP001 violations (5 of 13 step files):
  - [nakedPairs.steps.ts](demo-apps/demoapp001-typescript-cypress/tests/screenplay/step_definitions/nakedPairs.steps.ts) (lines 10-11, 58-59, 102-103, 156-157, 178, 200, 222): imports `UseSudokuSolver` AND `SudokuSolver`, calls `UseSudokuSolver.as(actor).setTargetCell(...)` + `notes().set(TARGET_CELL, ...)` directly, and constructs `new SudokuSolver('snapshot', snapshot)` inline in three `Then` steps.
  - [xWing.steps.ts](demo-apps/demoapp001-typescript-cypress/tests/screenplay/step_definitions/xWing.steps.ts) (lines 7, 70-71): calls `UseSudokuSolver.as(actor).setTargetCell(row, col)` + `notes().set(...)` instead of `SetTargetCell.at(row, col)`.
  - [edgeCases.steps.ts](demo-apps/demoapp001-typescript-cypress/tests/screenplay/step_definitions/edgeCases.steps.ts) (lines 15, 125-139): calls `ability.reinitialiseFromSnapshot()`, `ability.solvePuzzle()`, and reads `ability.lastAttemptEvents` / `ability.result` directly.
  - [orchestration.steps.ts](demo-apps/demoapp001-typescript-cypress/tests/screenplay/step_definitions/orchestration.steps.ts) (lines 10, 19, 197, 238): reads `UseSudokuSolver.as(actor).lastAttemptEvents` and `.lastAttemptIterations` directly instead of via a Question.
  - [puzzleLoader.steps.ts](demo-apps/demoapp001-typescript-cypress/tests/screenplay/step_definitions/puzzleLoader.steps.ts) (lines 18, 61-65, 76, 108): creates `LoadPuzzles.from(...)`, mutates actor abilities with `.whoCan(...)`, writes `LAST_ERROR` memory directly, and reads `LoadPuzzles.as(actor).getError()`.
- Mirror violations in DEMOAPP002 ([test_basic_sudoku_solver_logic.py](demo-apps/demoapp002-python-pytest/tests/screenplay/step_definitions/test_basic_sudoku_solver_logic.py), lines 590-592, 602, 607, 633, 917-918, 942-943, 977-978) and DEMOAPP003 ([BasicSudokuSolverLogicSteps.cs](demo-apps/demoapp003-csharp-specflow/tests/screenplay/step_definitions/BasicSudokuSolverLogicSteps.cs), lines 502-504, 519, 547, 657, 667, 808-809, 841-842, 883-884).

**Impact Analysis**
- Undermines the portfolio's primary architectural selling point (textbook Screenplay separation across three languages) and contradicts `DR-015` and `CLAUDE.md`.
- Duplicates snapshot-candidate calculation and target-cell memory updates in glue code rather than reusable Tasks (`SetTargetCell`, `LoadMalformedPuzzleFile`) and Questions (`AttemptEvents`, `GridSnapshot.candidatesAt`).

**Refactor Recommendation and Strategy**
- Introduce Questions for `AttemptEvents.recorded()` / `AttemptEvents.iterationCount()` and `GridSnapshot.candidatesAt(row, col)`, reuse existing `SetTargetCell.at(row, col)` in Naked Pairs and X-Wing Givens, and wrap temp-file / missing-file loader setup in a Task (`LoadPuzzleFile.fromTemporaryJson(...)` / `LoadPuzzleFile.missing()`).
- Add a lightweight Layer-2 import guard (ESLint `no-restricted-imports` in DEMOAPP001 or a `.batch/` regex check across all three Stacks) forbidding `abilities/` and `app_src/SudokuSolver` imports inside `step_definitions/`.

---

## Risk 6 - Open P-15 verdict-script negative-control gaps and CI omission of `test-documentation-currency.ps1` (Medium)

**Risk Description/Explanation**
Four `Open` (unauthorised) P-15 survey candidates in `DOCS/.planning/backlog.md` (`BACKLOG-103..106`) identify real fail-open or untested empty/missing/malformed input paths across the project's governance scripts. Direct inspection confirms those gaps remain live on `main` (`de4a75a`), and additionally reveals a CI execution gap: `.batch/run-parity-checks.ps1` runs `.batch/test-documentation-currency.ps1` (37 mutation controls), whereas `.github/workflows/ci.yml` never runs `test-documentation-currency.ps1` at all.

**Evidence Outline**
- [check-memory-key-parity.ps1](.batch/check-memory-key-parity.ps1) (lines 70-72): `if ($keys.Count -eq 0) { Write-Host "  WARNING: ..." }` does not set `$overallPass = $false`; three files yielding zero keys compare equal and exit `0` (`BACKLOG-103`).
- [generate-feature-parity-report.ps1](.batch/generate-feature-parity-report.ps1) (lines 31, 93-103, 150): if `features-shared/` contains zero `.feature` files, `$results` is empty, `$missing = 0`, `$drift = 0`, and `$overallResult = 'PASS'` with exit `0` (`BACKLOG-104`).
- Untested empty/missing/malformed input paths (`BACKLOG-105`, `BACKLOG-106`): [check-ci-evidence.ps1](.batch/check-ci-evidence.ps1), [evaluate-dependency-audit.ps1](.batch/evaluate-dependency-audit.ps1), [check-parity.mjs](tools/parity-page/check-parity.mjs) (also passes if `expected.executions === 0` and all stacks return 0 rows), [build-page.mjs](tools/parity-page/build-page.mjs), [Write-CoverageSummary.ps1](demo-apps/demoapp003-csharp-specflow/tooling/coverage/Write-CoverageSummary.ps1), [check-ra-header-currency.ps1](.batch/check-ra-header-currency.ps1), [check-step-text-parity.ps1](.batch/check-step-text-parity.ps1), [check-puzzles-parity.ps1](.batch/check-puzzles-parity.ps1), and [check-pages.cjs](demo-apps/demoapp001-typescript-cypress/scripts/check-pages.cjs).
- Unrecorded CI omission: [run-parity-checks.ps1](.batch/run-parity-checks.ps1) (line 11) invokes `.\.batch\test-documentation-currency.ps1`, while [ci.yml](.github/workflows/ci.yml) (lines 78-105) runs `check-ra-header-currency.ps1`, `test-ci-evidence-contract.ps1`, and `test-dependency-audit-policy.ps1`, omitting `test-documentation-currency.ps1`.

**Impact Analysis**
- A broken regex in `check-memory-key-parity.ps1` or an accidental move of `features-shared/` could produce a false `PASS`.
- A regression that breaks any of the 37 documentation-currency negative controls in `test-documentation-currency.ps1` would go undetected in GitHub Actions CI unless a developer remembers to run `.batch/run-parity-checks.ps1` locally.

**Refactor Recommendation and Strategy**
- Obtain owner authorisation for `BACKLOG-103` through `BACKLOG-106` (fail closed on zero keys / empty canonical features / zero expected executions, and add empty/missing/malformed input controls tested via script exit codes).
- Add a `Documentation currency controls` step invoking `./.batch/test-documentation-currency.ps1` to the `demoapp001-typescript-cypress` job in `.github/workflows/ci.yml` (takes ~35 s locally; completes parity with `.batch/run-parity-checks.ps1`).

---

## Risk 7 - Residual moderate dev-dependency advisories, open Dependabot PR backlog, and local `.venv` drift (Low)

**Risk Description/Explanation**
Following `BACKLOG-102` (`SUD-MAINT-01`, merged 2026-12-12), all blocking (`high`/`critical`/`unknown`) dependency findings are cleared and `npm audit --omit=dev` plus NuGet audits report zero findings. However, five moderate dev-only npm advisories remain in `demoapp001`, six Dependabot PRs are open (including two npm PRs despite `.github/dependabot.yml` excluding npm), and the local DEMOAPP002 `.venv` is out of sync with `requirements-test.lock`.

**Evidence Outline**
- **Observed** (`invoke-dependency-audit.ps1 -Stack demoapp001`): `status=pass findings=5 blocking=0 unexcepted=0`:
  - `glob` (`13.0.6`): `GHSA-3g3m-2fjr-6pw4`, `GHSA-qxr8-q827-836c`, `GHSA-c6wh-w8c3-cv3g` (all `moderate`, dev-only).
  - `minimatch` (`10.2.6`): `GHSA-g3hv-75wg-m249`, `GHSA-c859-jr93-m5j4` (all `moderate`, dev-only).
  - **Observed** (`npm audit --omit=dev --json`): `total=0` (0 high, 0 critical, 0 moderate).
- **Observed** (`invoke-dependency-audit.ps1 -Stack demoapp003`): `status=pass findings=0 blocking=0 unexcepted=0`.
- **Observed** (`gh pr list --state open`): 6 open Dependabot PRs: `#148` (`glob 13.0.6 -> 13.0.7`), `#145` (`minimatch`/`@cucumber/cucumber`/`eslint` multi-bump), `#143` (`actions/setup-node 7.1.0 -> 7.2.0`), `#125` (`actions/setup-python 6.3.0 -> 7.1.0`), `#124` (`actions/setup-dotnet 5.4.0 -> 6.1.0`), `#123` (`actions/download-artifact 7.0.0 -> 8.0.2`). Compare [.github/dependabot.yml](.github/dependabot.yml) (lines 3-16), which declares only `github-actions`; npm PRs `#145`/`#148` originate from GitHub's repository-level Dependabot security updates (Inference).
- **Observed** (local DEMOAPP002 `.venv` `pip list`): lacks `coverage` and `pip-audit`, has `pytest 9.0.3` (locked `9.1.1`), and editable install points to former checkout `D:\__GB_DEV\_GitHub\gb.automation.smoketests.sudoku.poc\demo-apps\demoapp002-python-pytest`. Local `pip-audit` could not be executed; latest CI `Dependency audit` run `49025077581` (2026-12-12) passed all three Stacks.

**Impact Analysis**
- Zero runtime/production exposure in Express or the static GitHub Pages site (`npm audit --omit=dev` = 0).
- Leaving 6 open Dependabot PRs (some open since 2026-11-09) creates maintenance noise, and an unrefreshed local `.venv` prevents offline reproduction of Python coverage and `pip-audit` gates.

**Refactor Recommendation and Strategy**
- Decide as owner whether to evaluate and close/merge PR `#148` (`glob`) and PR `#145` (`minimatch`/ESLint) under a planned tooling repair (`BACKLOG-102` follow-up) and process the four SHA-pinned GitHub Actions PRs (`#123..125`, `#143`).
- Document clearly in `.github/dependabot.yml` that GitHub security-update PRs for npm remain enabled at repository settings level alongside `github-actions` version updates, or disable repository-level npm security PRs if all lock repairs are strictly manual under `DR-039`.
- Rebuild local DEMOAPP002 `.venv` from `python -m pip install -c requirements-test.lock -e ".[test]"` when next working on Python.

---

## Risk 8 - Narrow TypeScript ESLint rules, unguarded puzzle-load fetch race, and `.batch/` script hygiene (Low)

**Risk Description/Explanation**
Four small but concrete code-quality and tooling-hygiene issues exist across DEMOAPP001 and `.batch/`:
1. `eslint.config.js` enables only `@typescript-eslint/naming-convention` with no JavaScript or TypeScript recommended correctness rules (`@eslint/js` recommended, `@typescript-eslint/recommended`).
2. `app_src/server/public/js/app.js` `loadPuzzleData()` has no request-sequence or `AbortController` guard (unlike `tutor.js`, which `BACKLOG-074` hardened), so fast consecutive dropdown selections can resolve out of order.
3. `.batch/run_solver_and_capture_output.bat` hardcodes the deleted pre-MIG-13 directory `DEMOAPPS\DEMOAPP001_TYPESCRIPT_CYPRESS`.
4. `.batch/run-demoapp001.ps1` interpolates `$Tags` into `Invoke-Expression`, introducing a PowerShell command-injection surface if invoked with untrusted input, and has no DEMOAPP002/DEMOAPP003 peers.
Additionally, `SudokuTutorService.ts` returns `eliminations: []` for Naked Pairs and X-Wing hints (while `demoapp001/README.md` line 257 claims candidate-elimination and secondary pair/fish highlighting), `SudokuApiService.ts` line 93 and `app.js` line 203 still emit `"basic techniques"` wording for `STUCK_ON_ADVANCED_LOGIC`, and `app.ts` line 125 sets `Access-Control-Allow-Origin: *` globally (acceptable for a local-only demo server, noted for security completeness).

**Evidence Outline**
- [eslint.config.js](demo-apps/demoapp001-typescript-cypress/eslint.config.js) (lines 18-55): single rule `@typescript-eslint/naming-convention`.
- [app.js](demo-apps/demoapp001-typescript-cypress/app_src/server/public/js/app.js) (lines 139-168, 203): unguarded `await fetch('/api/visualise/...')`; line 203 `"unsolvable with basic techniques"`.
- [SudokuTutorService.ts](demo-apps/demoapp001-typescript-cypress/app_src/server/SudokuTutorService.ts) (lines 245, 278): `eliminations: []` and single-cell `highlightCells` vs [README.md](demo-apps/demoapp001-typescript-cypress/README.md) (line 257).
- [SudokuApiService.ts](demo-apps/demoapp001-typescript-cypress/app_src/server/SudokuApiService.ts) (line 93): `'Basic techniques insufficient. Advanced techniques required.'`.
- [run_solver_and_capture_output.bat](.batch/run_solver_and_capture_output.bat) (line 14): `set "APP_DIR=%REPO_ROOT%\DEMOAPPS\DEMOAPP001_TYPESCRIPT_CYPRESS"`.
- [run-demoapp001.ps1](.batch/run-demoapp001.ps1) (lines 65-69): `Invoke-Expression "$testCommand 2>&1"`.
- [app.ts](demo-apps/demoapp001-typescript-cypress/app_src/server/app.ts) (line 125): `Access-Control-Allow-Origin: *`.

**Impact Analysis**
- `npm run lint` gives false confidence that unused imports, unreachable code, or floating promises are checked.
- Running `.batch/run_solver_and_capture_output.bat` fails immediately on Windows.
- `Invoke-Expression` in a tracked PowerShell runner is an unnecessary script-security anti-pattern.

**Refactor Recommendation and Strategy**
- Extend `eslint.config.js` with recommended TypeScript rules (phased as warnings then errors if needed).
- Add a monotonic `puzzleLoadSequence` + `AbortController` to `loadPuzzleData()` in `app.js` matching `tutor.js`.
- Fix or retire `.batch/run_solver_and_capture_output.bat`, and replace `Invoke-Expression` in `.batch/run-demoapp001.ps1` with direct invocation (`& npm test -- --tags $Tags 2>&1`).
- Either populate `eliminations` / secondary pair/fish cells in `SudokuTutorService.ts` or narrow `demoapp001/README.md` line 257 to match the implemented response.

---

## Risk 9 - Internal `DOCS/.planning/backlog.md` contradictions and unguarded specification/README drift (Low)

**Risk Description/Explanation**
Although `.batch/check-ra-header-currency.ps1` keeps targeted numeric counts and version strings synchronised, several prominent unguarded sections - including `DOCS/.planning/backlog.md` itself, the authoritative v1.1 platform specification, `CLAUDE.md`, and stack READMEs - have drifted and now contradict current implementation and canonical state.

**Evidence Outline**
- **Self-contradictions inside [backlog.md](DOCS/.planning/backlog.md):**
  - Line 180 (`Current sprint focus`): states `BACKLOG-100 / TRIAGE-30 is Resolved ... 1 Open item remains mirrored from the root worklist (BACKLOG-101 / TRIAGE-31 is next), 0 In Progress, 123 Resolved, 124 Total` - directly contradicting line 9 and lines 28-33 (`4 Open, 0 In Progress, 125 Resolved, 129 Total`).
  - Lines 2419-2517 (`## Resolved Items` table): stops at `BACKLOG-087`, omitting `BACKLOG-088..102`; `BACKLOG-102` (lines 39-49) appears only in prose with no row in any status table.
  - Line 2540 (Maintenance Rule 6): calls `DOCS/.planning/backlog.md` "a bridge only unless DR-013 is superseded" (`DR-013` was superseded by `DR-019` on 2026-05-16); line 2544 lists `**Next Review Date:** 2026-10-14` (overdue by two months).
- **[sudoku-solver-platform-specification.md](DOCS/.design/sudoku-solver-platform-specification.md):**
  - Cites `reference-architecture.md` `v1.15` (lines 47, 113, 117, 185) instead of active `v1.16`.
  - Section 3 (lines 87-88) lists only 3 core techniques and Section 5.1 (line 120) cites `currently 46 scenarios`, contradicting Section 6.1 (lines 150-151: 5 techniques, 55 scenarios).
  - Section 6.1 capability matrix (lines 148-157) - and its root mirror in [README.md](README.md) (lines 175-186) - omits the implemented **Puzzle Generator** (`BACKLOG-016` / `DR-043`).
- **[README.md](README.md):** lines 97 and 315 describe Audit Trail as `Design complete` / `(design available)` even though it is implemented across all three Stacks; line 339 names only three parity scripts, omitting `check-puzzles-parity.ps1` and `check-ra-header-currency.ps1`.
- **[CLAUDE.md](CLAUDE.md):** lines 259, 261, and 273 still claim Stack feature copies carry stack-local tags (contradicting line 222 and `DR-050`); lines 274-275 still describe `MIG-04` and `MIG-05` as open debt (contradicting line 249); lines 128-129 claim lint/format cover only "app source" (they cover `app_src`, `tests`, and `tooling`); lines 290 and 292 duplicate `DOCS/.architecture/orchestration-design.md`.
- **[README.md](demo-apps/demoapp001-typescript-cypress/README.md):** lines 72-73 and 330-336 list 4 puzzles (omitting `Crosshatch Challenge`) and claim `Minimal Clues` is `STUCK` (canonical feature line 316 proves `SOLVED`); line 275 references the deleted `Pages` workflow (`pages.yml`); lines 339-355 (`Adding New Puzzles`) instruct editing only DEMOAPP001's `puzzles.json`; lines 462-495 omit Tutor, Generator, and Static Pages from `Implemented Extensions`.
- **[README.md](demo-apps/demoapp003-csharp-specflow/README.md):** line 42 states `only stack-local tags belong in tests/features/` (contradicts `DR-050`), and line 47 cites "four test/coverage files" (actual is 5 test/coverage + 2 audit = 7).
- **[README.md](DOCS/README.md):** `Last Updated: 2026-07-28` (line 3); omits `DOCS/.implementation-plans/`, 30+ implementation logs since May 2026, recent `.analysis/` files, and 6 `.howto/` guides.
- **[SudokuOrchestrator.ts](demo-apps/demoapp001-typescript-cypress/app_src/SudokuOrchestrator.ts)** (lines 16-24): class JSDoc still cites deleted `ALGORITHM_Sudoku_Basic_Solver.txt` and "three fundamental techniques".
- External portfolio note (out of repo scope): `portfolio-prompts/registry.yml` (lines 134-139) stops at `BACKLOG-082`/`083` and omits `BACKLOG-084..106`.

**Impact Analysis**
- A cold-starting agent or hiring manager reading `backlog.md` line 180, `demoapp001/README.md`, or `sudoku-solver-platform-specification.md` receives conflicting statements about open work, solver capabilities, and parity rules.

**Refactor Recommendation and Strategy**
- Run a focused documentation-reconciliation pass across `backlog.md`, `sudoku-solver-platform-specification.md`, root/Stack READMEs, `CLAUDE.md`, `DOCS/README.md`, and `SudokuOrchestrator.ts` JSDoc.
- Extend `check-ra-header-currency.ps1` to validate that `backlog.md`'s Summary table totals agree with its `Current sprint focus` row and that `sudoku-solver-platform-specification.md` cites the active RA version and 55 scenarios.
- Flag `portfolio-prompts/registry.yml` refresh to the portfolio-root maintainer.

---

## Risk 10 - Selected-scope DEMOAPP001 coverage masks 39.06% `SudokuApiService.ts` and excludes newer modules (Low)

**Risk Description/Explanation**
DEMOAPP001's DR-038 coverage gate measures only five selected files (`PuzzleLoader.ts`, `SudokuSolver.ts`, `SudokuOrchestrator.ts`, `SudokuApiService.ts`, `validation.ts`) in aggregate (`70%` lines / `85%` branches / `75%` functions). Aggregate coverage passes comfortably (`80.01%` / `92.01%` / `80.17%`), but per-file breakdown shows `SudokuApiService.ts` at only `39.06%` lines and `20.00%` functions (since `test:api` and `test:openapi` run outside `test:coverage`), while `app_src/generator/*`, `SudokuTutorService.ts`, `SolveStepTracker.ts`, and `app.ts` are excluded from coverage enforcement altogether. Two minor OpenAPI hygiene gaps also exist: `tests/api/openapi.contract.test.ts` `validateRequest(_operationId, body)` discards `_operationId` and hardcodes `/api/generator/generate`, and `docs/openapi.yaml` uses tag `generator` without declaring it in top-level `tags:`.

**Evidence Outline**
- [package.json](demo-apps/demoapp001-typescript-cypress/package.json) (lines 25-26): five `--test-coverage-include` flags; omits `generator/`, `SudokuTutorService.ts`, `SolveStepTracker.ts`, `app.ts`.
- **Observed** (`npm run test:coverage` on Node 24.18.0): `SudokuApiService.ts` = `39.06%` lines / `70.00%` branches / `20.00%` functions; `validation.ts` = `68.01%` lines; aggregate = `80.01%` lines / `92.01%` branches / `80.17%` functions (`TS_COV_EXIT=0`).
- [openapi.contract.test.ts](demo-apps/demoapp001-typescript-cypress/tests/api/openapi.contract.test.ts) (lines 248-256): `validateRequest(_operationId: string, body: unknown)` ignores `_operationId` and hardcodes `path: '/api/generator/generate'`.
- [openapi.yaml](demo-apps/demoapp001-typescript-cypress/docs/openapi.yaml) (lines 25-40, 273): `tags: [generator]` is not declared in the top-level `tags:` array.

**Impact Analysis**
- Regressions in `app_src/generator/`, `SudokuTutorService.ts`, or `SudokuApiService.ts` branch handling could drop coverage silently without breaching the aggregate floor (though 115 component tests and 12 OpenAPI tests currently exercise them well).
- Calling `validateRequest('postSolve', ...)` in a future OpenAPI test would silently validate against `/api/generator/generate` unless fixed.

**Refactor Recommendation and Strategy**
- Periodically review `DR-038` coverage scope to include `app_src/generator/*.ts` and `app_src/server/SudokuTutorService.ts` (which already have extensive component suites) and expand `tests/component/api-service.contract.test.ts` for `SudokuApiService.ts`.
- Refactor `validateRequest(path, method, body)` in `openapi.contract.test.ts` to use its arguments instead of hardcoding `/api/generator/generate`, and declare the `generator` tag in `docs/openapi.yaml`.

---

[<- Previous: Executive Summary](01_EXECUTIVE_SUMMARY.md) | [Back to Index](00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md) | [Next: Project Reviews ->](03_PROJECT_REVIEWS/PROJECT_001_gb.automation.smoketests.sudoku.poc.md)
