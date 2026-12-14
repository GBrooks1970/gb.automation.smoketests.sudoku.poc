# Migration Plans

[<- Back to Index](00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md) | [Next: ANNEX - Validation Evidence ->](ANNEX/VALIDATION_EVIDENCE.md)

**Reviewer:** AI assistant (Antigravity Gemini 4)
**Date:** 2026-12-13T14:51Z

---

## Plan 1 - Single Source of Truth for Features and Parity Assurance

- **Current state:** `features-shared/util-tests/sudoku-solver/BasicSudokuSolverLogic.feature` is replicated byte-identically across all three Stacks (`DR-050`), gated by file-level parity scripts (`.batch/`) and results-level comparison (`tools/parity-page/`). However, `adapters.mjs` accepts truncated C# Cucumber Messages (Risk 3), `check-memory-key-parity.ps1` and `generate-feature-parity-report.ps1` pass on empty inputs (`BACKLOG-103`, `BACKLOG-104`), and three BDD scenarios mock validation errors via `SimulateError` (Risk 4).
- **Step 1 - Harden C# Cucumber Messages verification (Risk 3, effort: S):** Update `loadMessages()` in `tools/parity-page/adapters.mjs` to map `testCase.testSteps` to terminal `testStepFinished` records on the final attempt and require `testCaseFinished`; add three negative unit tests in `tools/parity-page/tests/check-parity.test.mjs`.
- **Step 2 - Fail closed on empty inputs in parity scripts (`BACKLOG-103`, `BACKLOG-104`, `BACKLOG-105`, `BACKLOG-106`, effort: M):** Make `check-memory-key-parity.ps1` fail when any Stack yields zero keys, `generate-feature-parity-report.ps1` fail when canonical features are empty, and `check-parity.mjs` fail when `expected.executions === 0`. Add isolated script-exit-code negative controls for empty, missing, and malformed inputs.
- **Step 3 - Retire `SimulateError` fabrication in `PuzzleLoader` scenarios (Risk 4, effort: M):** Replace `forInvalidRowCount` and `forInvalidCellValue` with a real temporary-JSON Task (`LoadPuzzleFile.fromTemporaryJson`) across TS, Python, and C#, matching the boolean-cell scenario. Decide via a DR whether `Handle grid with invalid dimensions` tests `PuzzleLoader` or adds constructor validation to `SudokuSolver`.
- **Step 4 - Strengthen weak `Then` bindings and restore Layer-2 thinness (Risks 4 & 5, effort: M):** Replace `!allFilled()` / `hasEmptyCells()` with `allEmpty()` for `"no cells should be filled"`, assert returned puzzle `difficulty` values in `"only puzzles marked as ..."`, move direct Ability/`SudokuSolver`/`notes()` calls out of step definitions into Tasks/Questions, and add a Layer-2 import guard.
- **Step 5 - Add cross-Stack soundness regression coverage (Risk 1, effort: S):** Fix `xWing()` (and `nakedPairs()`) peer-candidate invalidation across TS, Python, and C#, and add the uniquely solvable multi-digit regression test to all three component suites.
- **Verification & risk:** Low risk of feature disruption because canonical Gherkin text stays unchanged (unless Q3 rewords line 343 via a DR); validate with all 3 Stack suites, `run-parity-checks.ps1`, `node --test tools/parity-page/tests/*.test.mjs`, and `.batch/test-then-assertion-mutations.ps1`.

---

## Plan 2 - Docker Compose for Local Development and CI Parity

- **Current state:** `docker-compose.yml` defines `demoapp001-tests`, `demoapp002-tests`, `demoapp003-tests`, `parity-checks`, plus optional `api` and `benchmark` profiles with digest-pinned base images (`BACKLOG-097`). However, `demoapp003/Dockerfile` omits `tests/component/*.csproj` before `dotnet restore --locked-mode` and restores as `root` before `USER appuser`; `demoapp001` and `demoapp003` Compose services omit DR-038 coverage floors; and `demoapp002/tooling/verify.py` fails open when `coverage` is missing (Risk 2).
- **Step 1 - Fix `demo-apps/demoapp003-csharp-specflow/Dockerfile` build and non-root cache (effort: S):** Copy `tests/component/*.csproj` and `tests/component/packages.lock.json` before `RUN dotnet restore --locked-mode`; set `ENV NUGET_PACKAGES=/workspace/.nuget/packages` (or run `dotnet restore` as `appuser` after `chown`) so `CMD ["dotnet", "test", "--no-restore"]` succeeds under `USER appuser`.
- **Step 2 - Enforce fail-closed verification in `demoapp002/tooling/verify.py` (effort: S):** Remove the silent `except ImportError` fallback so missing `coverage` prints a clear error and exits `1`, ensuring local and container verification never silently skips the 85% floor.
- **Step 3 - Align Compose coverage floors with CI (effort: S-M):** Add `npm run test:coverage` to `demoapp001` `package.json` `verify` script (or chain it in `docker-compose.yml`), and add a C# verification entry point in `demoapp003` that runs `--collect:"XPlat Code Coverage"` plus the 80%/80% floor check (either with `pwsh` or a small dotnet check).
- **Step 4 - Eliminate unpinned supply-chain pulls in Dockerfiles (effort: S):** Remove `python -m pip install --upgrade pip` from `demoapp002/Dockerfile` (rely on the pinned `python:3.13-slim` base `pip`), and replace `curl -fsSL https://deb.nodesource.com/setup_24.x | bash -` in `tooling/performance/Dockerfile` with a multi-stage `COPY --from=node:24-alpine@sha256:...` (or Debian-matching digest-pinned Node image) and a non-root `USER`.
- **Step 5 - Prove real container builds and runs on Linux Docker engine (effort: S):** Run `docker compose config`, `docker compose build demoapp001-tests demoapp002-tests demoapp003-tests`, and `docker compose run --rm` for all four default services (`demoapp001-tests`, `demoapp002-tests`, `demoapp003-tests`, `parity-checks`), verifying image footprints against `E:\_DockerData` locally.
- **Verification & risk:** Medium operational effort due to container image rebuilds (~5-10 min); eliminates a completely broken C# container build and restores truth to `BACKLOG-097` and `README.md`.

---

## Plan 3 - GitHub Actions / CI Workflow Hardening

- **Current state:** `.github/workflows/ci.yml` (7 jobs: 3 Stacks -> `parity` -> `gate` -> `pages-build` -> `pages-deploy`) and `.github/workflows/dependency-audit.yml` (weekly Monday 06:00 UTC DR-039 audit) are SHA-pinned, least-privilege, timeout-bounded, and green on `main` (`49120005935`). Remaining gaps: `test-documentation-currency.ps1` runs locally in `.batch/run-parity-checks.ps1` but not in `ci.yml` (Risk 6); Dockerfiles are never built in CI (Risk 2); 6 Dependabot PRs are open (Risk 7); and `eslint.config.js` checks only naming rules (Risk 8).
- **Step 1 - Wire `test-documentation-currency.ps1` into `ci.yml` (effort: S):** Add a `Documentation currency controls` step invoking `./.batch/test-documentation-currency.ps1` to the `demoapp001-typescript-cypress` job right after `RA header currency` so CI executes the exact same 8 parity checks as `.batch/run-parity-checks.ps1`.
- **Step 2 - Add a path-filtered Docker build/verify job (effort: M):** Add an optional or path-filtered (`**/Dockerfile`, `docker-compose.yml`, lockfiles) CI job that validates `docker compose config` and builds/runs `demoapp001-tests`, `demoapp002-tests`, and `demoapp003-tests`, preventing future Dockerfile drift without slowing unrelated docs PRs.
- **Step 3 - Process open Dependabot PRs and clarify ecosystem policy (effort: S-M):** Review and test the four SHA-pinned GitHub Actions PRs (`#123`, `#124`, `#125`, `#143`) and decide on the two npm security PRs (`#148` `glob`, `#145` `minimatch`/ESLint) under a planned tooling repair; clarify repository-level Dependabot security-update behaviour in `.github/dependabot.yml`.
- **Step 4 - Strengthen static analysis in CI across Stacks (effort: M):** Expand DEMOAPP001 `eslint.config.js` beyond `@typescript-eslint/naming-convention` to include recommended TypeScript correctness rules, and evaluate adding `ruff` (Python) and Roslyn analyser warnings-as-errors (C#) in their respective CI jobs.
- **Step 5 - Extend `check-ra-header-currency.ps1` for backlog and platform-spec consistency (effort: S):** Add checks asserting that `DOCS/.planning/backlog.md` Summary counts do not contradict its `Current sprint focus` row and that `DOCS/.design/sudoku-solver-platform-specification.md` cites the active RA version and canonical scenario count.
- **Verification & risk:** Low risk when rolled out incrementally per PR; every workflow edit is validated by PR CI (`ci.yml`) and, for audit-workflow changes, by `dependency-audit.yml`'s path-filtered `pull_request` trigger.

---

[<- Previous: Architecture Assessment](06_ARCHITECTURE_ASSESSMENT.md) | [Back to Index](00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md) | [Next: ANNEX - Validation Evidence ->](ANNEX/VALIDATION_EVIDENCE.md)
