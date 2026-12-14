# Cross-Project Analysis

[<- Back to Index](00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md) | [Next: Recommendations ->](05_RECOMMENDATIONS.md)

**Reviewer:** AI assistant (Antigravity Gemini 4)
**Date:** 2026-12-13T14:51Z
**Scope:** Cross-cutting analysis across the three technology Stacks (`DEMOAPP001` TypeScript, `DEMOAPP002` Python, `DEMOAPP003` C#), CI workflows, Docker infrastructure, `.batch/` governance scripts, `tools/parity-page/`, and documentation.

---

## Tool-Agnostic Tests

- All 55 canonical BDD scenarios (309 steps) execute cleanly across three completely different runners: Cucumber.js 12 + Serenity/JS 3 (TypeScript), pytest-bdd 8 + pytest 9 (Python), and Reqnroll 3.3.4 + NUnit 4 (C#), proving the Gherkin specification is genuinely runner-independent.
- Results-level verification (`tools/parity-page/adapters.mjs` and `check-parity.mjs`) normalises three runner output formats (Cucumber JSON, pytest-bdd Cucumber JSON, and Reqnroll Cucumber Messages NDJSON) into one canonical feature-ordered comparison.
- Tool-agnosticism leaks in `loadMessages()` ([adapters.mjs](tools/parity-page/adapters.mjs), lines 52-77): while Cucumber JSON embeds a `result` per step, the Messages adapter derives visible steps from `pickle.steps` and checks status only across present `testStepFinished` entries, allowing truncated C# output to pass where truncated JSON would fail (Risk 3).
- Runner-specific caveats are handled pragmatically: `adapters.mjs` orders C# executions by `pickle` order to counter NUnit's alphabetical execution order, while `demoapp002` carries one non-blocking `gherkin-official 29.0.0` Python 3.13 `DeprecationWarning`.

---

## Code-Agnostic Tests

- Canonical step phrasing in [BasicSudokuSolverLogic.feature](features-shared/util-tests/sudoku-solver/BasicSudokuSolverLogic.feature) describes Sudoku domain rules, coordinates, candidate sets, and expected outcomes (`SOLVED`, `STUCK_ON_ADVANCED_LOGIC`) without exposing TypeScript, Python, or C# language idioms.
- Exception-type independence is demonstrated well in the JSON boolean-cell scenario (feature lines 248-256), where all three Stacks execute the real `PuzzleLoader` and assert that a validation error is thrown without pinning language-specific exception class names (`Error` vs `ValueError` vs `JsonException`).
- By contrast, three other error scenarios (`Validate puzzle grid dimensions on load`, `Validate puzzle grid values on load`, and `Handle grid with invalid dimensions`) bypass production code completely via `SimulateError` in all three languages (Risk 4), and feature line 232 embeds a TypeScript-relative path string (`"../puzzles.json"`) that TypeScript ignores, C# only checks non-empty, and Python actively passes to `LoadPuzzles.from_path`.
- The `xWing()` stale candidate cache bug (Risk 1) was replicated identically across TypeScript, Python, and C#, showing that line-by-line cross-language porting propagates subtle algorithmic defects as faithfully as valid logic.

---

## Single Source of Truth

- `features-shared/util-tests/sudoku-solver/BasicSudokuSolverLogic.feature` is the authoritative feature source, replicated byte-identically to all three Stack directories (`DR-050`) and gated by `.batch/generate-feature-parity-report.ps1`, `.batch/check-step-text-parity.ps1` (217 step lines), and `tools/parity-page/check-parity.mjs` (55 executions / 309 steps).
- `puzzles.json` (5 puzzles) is now byte-identical across all three Stacks (SHA-256 `88410514bf7cbef6d78598c6c0f6d29518857a788cfd98faf60b0f7ff276c009`), gated with 6/6 negative controls by `.batch/check-puzzles-parity.ps1` (`BACKLOG-094` / `DR-050`).
- Two fail-open edge cases remain in the single-source parity scripts: `.batch/check-memory-key-parity.ps1` exits `0` when all three files yield zero keys (`BACKLOG-103`), and `.batch/generate-feature-parity-report.ps1` exits `0` (`PASS`) if `features-shared/` contains zero `.feature` files (`BACKLOG-104`).
- The static GitHub Pages visualiser (`scripts/build-pages.cjs`, `scripts/check-pages.cjs`) reuses `app_src/server/public/js/grid.js`, `player.js`, and `styles.css` verbatim and precomputes JSON payloads directly from compiled `SolveStepTracker`, avoiding duplicated solver logic.

---

## API Contract Compliance

- `DEMOAPP001` maintains an authored OpenAPI 3.0.3 contract at [openapi.yaml](demo-apps/demoapp001-typescript-cypress/docs/openapi.yaml) (`DR-035`) validated in CI by `redocly lint` (`0` errors, `0` warnings) and 12 live Supertest + `openapi-backend` contract tests ([openapi.contract.test.ts](demo-apps/demoapp001-typescript-cypress/tests/api/openapi.contract.test.ts)).
- Recent fixes (`BACKLOG-087`, `BACKLOG-091`, `BACKLOG-101`) aligned generator seed `oneOf` (`string | integer`), generator 400/422 error codes, single-decode `/api/visualise/:name`, and `400 INVALID_URL_ENCODING` on malformed percent-escapes (`%ZZ`), with must-fail contract coverage.
- Two minor contract hygiene gaps remain: `validateRequest(_operationId, body)` in [openapi.contract.test.ts](demo-apps/demoapp001-typescript-cypress/tests/api/openapi.contract.test.ts) (lines 248-256) ignores `_operationId` and hardcodes `/api/generator/generate`, and `docs/openapi.yaml` (lines 25-40, 273) uses `tags: [generator]` without declaring `generator` in the top-level `tags:` block (Risk 10).
- `DEMOAPP002` and `DEMOAPP003` do not expose HTTP surfaces (`Roadmap` per `sudoku-solver-platform-specification.md` Section 6.1), so cross-Stack API parity is N/A today.

---

## Screenplay Parity

- All six canonical Memory key constants (`SOLVE_RESULT`, `ALGORITHM_PROGRESS`, `LAST_ERROR`, `TARGET_CELL`, `GRID_SNAPSHOT`, `VALIDATION_RESULT`) match identically across `memory-keys.ts`, `memory_keys.py`, and `MemoryKeys.cs`, verified mechanically by `.batch/check-memory-key-parity.ps1`.
- All three Stacks mirror the same Ability pair (`UseSudokuSolver`, `LoadPuzzles`), candidate-observation API (`GridCell.candidatesAt` / `candidates_at` / `CandidatesAt`, `DR-049`), and fail-loud `LoadPuzzles` error surfacing (`BACKLOG-086`, `BACKLOG-100`).
- Layer-2 thinness (`DR-015` / `MIG-05`) has regressed symmetrically across all three Stacks: step definitions directly invoke Ability methods (`UseSudokuSolver`, `LoadPuzzles`), mutate Actor Memory (`notes().set` / `actor.remember`), and in DEMOAPP001 construct `new SudokuSolver('snapshot', snapshot)` directly inside [nakedPairs.steps.ts](demo-apps/demoapp001-typescript-cypress/tests/screenplay/step_definitions/nakedPairs.steps.ts) (Risk 5).
- Step-definition modularity differs by Stack: DEMOAPP001 splits bindings cleanly across 13 domain-focused files (`tests/screenplay/step_definitions/*.steps.ts`), whereas DEMOAPP002 (`1,129` lines) and DEMOAPP003 (`1,120` lines) keep all bindings in single monolithic files.

---

## Batch File Design

- The `.batch/` directory provides strong, self-tested governance scripts (`run-parity-checks.ps1`, `check-ra-header-currency.ps1`, `test-documentation-currency.ps1`, `test-dependency-audit-policy.ps1`, `test-ci-evidence-contract.ps1`, `check-puzzles-parity.ps1`, `test-then-assertion-mutations.ps1`), with clean PowerShell strict error handling (`$ErrorActionPreference = 'Stop'`) and isolated temporary-copy mutation safety (`BACKLOG-088`).
- CI and local parity orchestration have drifted slightly: `.batch/run-parity-checks.ps1` executes 8 checks including `test-documentation-currency.ps1`, whereas `.github/workflows/ci.yml` executes 7 checks and omits `test-documentation-currency.ps1` (Risk 6).
- Legacy script drift persists: [.batch/run_solver_and_capture_output.bat](.batch/run_solver_and_capture_output.bat) (line 14) still targets deleted `DEMOAPPS\DEMOAPP001_TYPESCRIPT_CYPRESS`, failing immediately on Windows (Risk 8).
- [.batch/run-demoapp001.ps1](.batch/run-demoapp001.ps1) (lines 65-69) invokes `$Tags` via `Invoke-Expression` instead of safe argument passing (`& npm ...`), and has no `run-demoapp002.ps1` / `run-demoapp003.ps1` counterparts (Risk 8).

---

## Documentation Alignment

- Automated governance checks (`.batch/check-ra-header-currency.ps1`) reliably enforce Reference Architecture version headers (`v1.16`), accepted DR range (`DR-001` through `DR-052`), canonical scenario/step totals (`55` / `309`), manifest dependency pins, execution-inventory hashes, and review-index membership.
- Unguarded sections have drifted substantially: [backlog.md](DOCS/.planning/backlog.md) line 180 contradicts its own lines 9 and 28-33 (`123 Resolved / 124 Total` vs `4 Open / 125 Resolved / 129 Total`), `## Resolved Items` stops at `BACKLOG-087`, and `Next Review Date` is `2026-10-14` (Risk 9).
- [sudoku-solver-platform-specification.md](DOCS/.design/sudoku-solver-platform-specification.md) cites `v1.15`, lists 3 core techniques in Section 3 and 46 scenarios in Section 5.1 while Section 6.1 lists 5 techniques and 55 scenarios, and omits the Puzzle Generator from the capability matrix (repeated in root `README.md`).
- [CLAUDE.md](CLAUDE.md) contradicts `DR-050` on stack-local tags (lines 259, 261, 273 vs line 222), [demoapp001/README.md](demo-apps/demoapp001-typescript-cypress/README.md) lists 4 puzzles and claims `Minimal Clues` is `STUCK`, and [DOCS/README.md](DOCS/README.md) has not been updated for recent implementation plans, logs, or analysis docs (Risk 9).

---

## Logging Alignment

- All three Stacks implement consistent change-only `AuditLogger` trails (`UnitCompletion`, `HiddenSingles` with target digit, `NakedSingles`, `NakedPairs`, `XWing`, iteration counters, and per-algorithm statistics) alongside immutable `DR-037` orchestration attempt events (`iteration`, `sequence`, `technique`, optional `parameter`, `changed`, `changes`).
- Structured CI evidence is aligned across all three Stacks via `.batch/check-ci-evidence.ps1` (19 required files total: 6 TS, 6 Python, 7 C#) and normalised dependency-audit summaries (`dependency-audit-summary.json`, `schemaVersion: 1`) produced by `.batch/evaluate-dependency-audit.ps1`.
- Audit reporting accuracy was hardened under `BACKLOG-084`: policy errors no longer mask real `blockingFindingCount` and `unexceptedFindingCount` figures in `dependency-audit-summary.json`.
- Minor log/message wording drift remains in DEMOAPP001: [SudokuApiService.ts](demo-apps/demoapp001-typescript-cypress/app_src/server/SudokuApiService.ts) (line 93) still logs/returns `"Basic techniques insufficient. Advanced techniques required."` for `STUCK_ON_ADVANCED_LOGIC`, even when all five techniques ran (Risk 8).

---

## Test Coverage Metrics

- **DEMOAPP001 (Observed, Node 24.18.0):** `115` component tests + `12` OpenAPI contract tests + API integration + `55` Cucumber scenarios (`309` steps) all PASS. Selected-scope component coverage: **80.01% lines / 92.01% branches / 80.17% functions** against `70% / 85% / 75%` CI floors (PASS). Per-file breakdown reveals `SudokuApiService.ts` at `39.06%` lines / `20.00%` functions and excludes `generator/*`, `SudokuTutorService.ts`, `SolveStepTracker.ts`, and `app.ts` from floor enforcement (Risk 10).
- **DEMOAPP002 (Observed, Python 3.13.1 local `.venv`):** `32` component tests + `55` pytest-bdd scenarios (`87` total) PASS. Component coverage floor (`85%` combined branch+line) was **not measured locally** because `.venv` lacks `coverage`, and `tooling/verify.py` silently skipped it and exited `0` (Risk 2); CI run `49120005935` enforced it cleanly on `main`.
- **DEMOAPP003 (Observed, .NET SDK 10.0.405):** `30` component tests + `55` Reqnroll tests (`85` total) PASS. Selected-type component coverage: **87.05% lines (531/610) / 85.76% branches (271/316)** against `80% / 80%` CI floors (PASS).
- **Repository governance and parity tests (Observed):** `21/21` `tools/parity-page/` unit tests, `37/37` documentation currency negative controls, `15/15` dependency-audit policy controls, `21/21` CI evidence negative controls, and `6/6` puzzle-parity negative controls all PASS.

---

[<- Previous: Project Reviews](03_PROJECT_REVIEWS/PROJECT_001_gb.automation.smoketests.sudoku.poc.md) | [Back to Index](00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md) | [Next: Recommendations ->](05_RECOMMENDATIONS.md)
