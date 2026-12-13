# Recommendations

[<- Back to Index](00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md) | [Next: Architecture Assessment ->](06_ARCHITECTURE_ASSESSMENT.md)

**Reviewer:** AI assistant (Antigravity Gemini 4)
**Date:** 2026-12-13T14:51Z

---

## Recommended Refactors

- **Fix stale peer-candidate invalidation in `SudokuSolver.xWing()` and `nakedPairs()` across all three Stacks (Risk 1, High; untracked):** Whenever a placement occurs inside `xWing()` or `nakedPairs()`, remove the placed digit from cached candidates of all peer cells in the same row, column, and 3x3 block (or rebuild per-digit candidates and skip units already containing `digit`). Add the uniquely solvable 16-empty-cell regression fixture from [ANNEX/VALIDATION_EVIDENCE.md](ANNEX/VALIDATION_EVIDENCE.md) to all three component suites to prevent future soundness regressions.
- **Repair `DEMOAPP003` Dockerfile and align Compose with CI verification floors (Risk 2, High; contradicts `BACKLOG-097`):** Add `COPY tests/component/*.csproj` and `packages.lock.json` before `dotnet restore --locked-mode` in `demoapp003/Dockerfile`, configure a `non-root`-accessible `NUGET_PACKAGES` path before restoring, make `demoapp002/tooling/verify.py` fail closed (`sys.exit(1)`) when `coverage` is absent, include `npm run test:coverage` in `demoapp001` `npm run verify`, and add C# coverage-floor execution to `demoapp003` Compose.
- **Harden `loadMessages()` in `tools/parity-page/adapters.mjs` against truncated C# Cucumber Messages (Risk 3, Medium; prior Codex v3 `S-04`, untracked):** Require every `testCase.testSteps` entry on the final attempt to have a matching terminal `testStepFinished` plus a `testCaseFinished` record, treating missing results as `UNKNOWN` (`FAIL`), and add negative tests to `tools/parity-page/tests/check-parity.test.mjs`.
- **Replace `SimulateError` error fabrication and strengthen remaining weak BDD bindings + Layer-2 thinness (Risks 4 & 5, Medium; untracked):** Execute real temporary-file `PuzzleLoader` calls in the dimension/value BDD scenarios, assert `allEmpty()` for `"no cells should be filled"` and exact difficulty matching for `"only puzzles marked as ..."`, and move direct Ability / `SudokuSolver` / `notes()` calls out of step definitions into Tasks and Questions (`DR-015` / `MIG-05`), enforced by a Layer-2 import guard.
- **Complete P-15 verdict-script negative controls and wire `test-documentation-currency.ps1` into CI (Risk 6, Medium; `BACKLOG-103..106`):** Fail closed on zero extracted memory keys, empty canonical feature folders, and zero expected parity executions; add script-exit-code bad-input tests; and add `./.batch/test-documentation-currency.ps1` to `.github/workflows/ci.yml`.

---

## Next Steps

- **Step 1 (Triage and backlog hygiene):** Open new `Open` backlog entries in `DOCS/.planning/backlog.md` for Risks 1, 2, 3, 4, and 5; reconcile the stale `Current sprint focus` line (line 180) and missing `BACKLOG-088..102` rows in `## Resolved Items`; and refresh `portfolio-prompts/registry.yml` in the support repo.
- **Step 2 (Fix High-severity soundness and container defects):** Author owner-approved implementation plans for Risk 1 (`xWing` soundness across TS/Py/C#) and Risk 2 (`demoapp003/Dockerfile` + fail-closed `verify.py` + real `docker compose build && docker compose run --rm` proof).
- **Step 3 (Close evidence-integrity and P-15 gaps):** Author owner-approved plans for Risk 3 (`adapters.mjs` complete-step validation) together with `BACKLOG-103..106` and wiring `test-documentation-currency.ps1` into `ci.yml`.
- **Step 4 (Eliminate remaining BDD and Layer-2 debt):** Author a cross-Stack plan for Risks 4 & 5 (replacing `SimulateError` for `PuzzleLoader` scenarios, fixing `no cells should be filled` and difficulty-filter assertions, and restoring thin Layer-2 step definitions).
- **Step 5 (Maintenance and polish):** Decide disposition of the 6 open Dependabot PRs (`#123..125`, `#143`, `#145`, `#148`, Risk 7), fix or remove `.batch/run_solver_and_capture_output.bat` and `Invoke-Expression` in `run-demoapp001.ps1` (Risk 8), and reconcile drifted READMEs / `sudoku-solver-platform-specification.md` / `CLAUDE.md` (Risk 9).

---

## Future Project Ideas

- **Persistent candidate-grid model (optional v2 solver extension):** Introduce an explicit mutable pencil-mark candidate matrix across techniques so Naked Pairs and X-Wing eliminations compound cleanly into subsequent Hidden/Naked Singles passes (currently documented as a deliberate transient-candidate simplification under `BACKLOG-099`).
- **Automated Docker verification lane in CI:** Add a lightweight scheduled or path-filtered CI job that builds the three Stack Dockerfiles (`docker build`) and runs `demoapp001-tests`, `demoapp002-tests`, and `demoapp003-tests` so Dockerfile regressions like Risk 2 cannot merge silently.
- **Staged API parity prototype for DEMOAPP002 (FastAPI) or DEMOAPP003 (ASP.NET Core Minimal API):** Implement the existing `docs/openapi.yaml` contract in Python or C# and run the same `openapi.contract.test.ts` suite against all backend Stacks, turning the roadmap rows in `sudoku-solver-platform-specification.md` Section 6.1 into live cross-Stack API parity.
- **Richer ESLint + multi-Stack static analysis (`ruff` / `mypy`, Roslyn analysers):** Upgrade `eslint.config.js` beyond naming rules, add `ruff` / `mypy` to DEMOAPP002, and enable `<AnalysisMode>Recommended</AnalysisMode>` / `TreatWarningsAsErrors` in DEMOAPP003 to equalise static quality gates across all three Stacks.

---

## Recorded Questions (Unattended Review)

Because this review ran unattended, the following owner decisions are recorded here rather than waiting interactively:

- **Q1 (Risk 1 - `xWing()` soundness):** Should the fix invalidate peer candidates incrementally inside `xWing()` / `nakedPairs()` (preserving multi-placement per pass while staying sound) or return after the first placement / recompute per digit? Both eliminate the phantom X-Wing bug; incremental peer invalidation keeps maximum throughput with minimal diff.
- **Q2 (Risk 2 - Compose vs CI coverage floors):** Should `docker compose run --rm demoapp001-tests` and `demoapp003-tests` enforce DR-038 coverage floors inside the container (requiring `test:coverage` in `npm run verify` and a coverage-threshold check in `demoapp003/Dockerfile`), or should `BACKLOG-097` / `CHANGELOG.md` be narrowed to state that coverage floors run in CI only?
- **Q3 (Risk 4 - `Handle grid with invalid dimensions` scenario):** Because `DR-035` deliberately places structure validation in `PuzzleLoader` rather than `SudokuSolver`, should `BasicSudokuSolverLogic.feature` lines 341-345 be reworded via a new DR to test `PuzzleLoader`, or should `SudokuSolver` constructors validate 9x9 dimensions directly?
- **Q4 (Risk 7 - Residual moderate npm advisories & Dependabot PRs):** Does the owner want to authorise a tooling repair for the 5 moderate dev-only advisories (`glob` PR `#148` and `minimatch`/ESLint PR `#145`) and merge the 4 SHA-pinned GitHub Actions PRs (`#123..125`, `#143`), or keep the moderate findings documented under `blockAtOrAbove: high`?
- **Q5 (Risk 6 - Open P-15 candidates):** Are `BACKLOG-103` through `BACKLOG-106` (plus Codex v3 `S-04` and CI wiring of `test-documentation-currency.ps1`) approved to proceed to implementation plans?

---

[<- Previous: Cross-Project Analysis](04_CROSS_PROJECT_ANALYSIS.md) | [Back to Index](00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md) | [Next: Architecture Assessment ->](06_ARCHITECTURE_ASSESSMENT.md)
