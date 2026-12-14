# Code Review: gb.automation.smoketests.sudoku.poc

**Reviewer:** AI assistant (Antigravity Gemini 4)
**Date:** 2026-12-13T14:51Z
**Scope:** Full repository code review of the three-Stack Sudoku solver parity POC (`DEMOAPP001` TypeScript / Cucumber.js / Serenity/JS, `DEMOAPP002` Python / pytest-bdd, `DEMOAPP003` C# / Reqnroll / NUnit), canonical Gherkin store, `.batch/` governance scripts, `tools/parity-page/`, CI workflows, Dockerfiles / Docker Compose, REST API / OpenAPI contract, static Pages site, and documentation, evaluated against `DOCS/.planning/backlog.md`.
**Grade:** B+
**Repository state reviewed:** `main` at `de4a75a1157f9103241b900ef692247f446d2789` (2026-12-13, PR #150), equal to `origin/main` with a clean working tree prior to review authoring.
**Version rationale:** `v1` because no prior `CODE_REVIEW_Antigravity_Gemini_4_v*` directory exists under `DOCS/.review/`.
**Review location:** `DOCS/.review/` per the project registry deviation (`portfolio-prompts/registry.yml`, lines 120-125) and `DR-029`.

---

## Table of Contents

1. [Executive Summary](01_EXECUTIVE_SUMMARY.md) - overall grade, dimension breakdown, design and code quality, highlights, pedagogical value, key risks, and immediate actions.
2. [Risks and Issues](02_RISKS_AND_ISSUES.md) - 10 numbered findings ordered High to Low, each with risk explanation, repository-relative evidence, impact analysis, and practical remediation.
3. [Project Reviews](03_PROJECT_REVIEWS/PROJECT_001_gb.automation.smoketests.sudoku.poc.md) - single-repository deep dive covering all three Stacks, planned/deferred coverage vs backlog, runtime lifecycle and isolation, data/API assumptions, CI/CD, and dependency/security/licence posture.
4. [Cross-Project Analysis](04_CROSS_PROJECT_ANALYSIS.md) - cross-cutting analysis across all 9 template dimensions within the multi-Stack repository.
5. [Recommendations](05_RECOMMENDATIONS.md) - prioritised recommended refactors, immediate next steps, future project ideas, and recorded unattended owner questions.
6. [Architecture Assessment](06_ARCHITECTURE_ASSESSMENT.md) - evaluation against Test Pyramid, SOLID, KISS, YAGNI, REST + OpenAPI, ISTQB test design techniques, and pedagogical comments.
7. [Migration Plans](07_MIGRATION_PLANS.md) - structured plans for Single Source of Truth for Features, Docker Compose for Local Development, and GitHub Actions/Workflow.
8. [ANNEX: Validation Evidence](ANNEX/VALIDATION_EVIDENCE.md) - exact commands executed, results, skipped checks with justification, dependency/security/licence inventory, and empirical defect reproductions.

---

## Structure Summary

This review follows `templates/code-review.template.md` (with its single-repository customisation notes) alongside `DOCS/.templates/code-review.template.md` (grade and dimension table). `03_PROJECT_REVIEWS/` contains a single project review (`PROJECT_001_gb.automation.smoketests.sudoku.poc.md`) covering all three technology Stacks and repository tooling, and `04_CROSS_PROJECT_ANALYSIS.md` evaluates cross-cutting concerns across the three Stacks, CI, Docker, scripts, and documentation. All file references use repository-relative paths in `[filename.ext](path/to/filename.ext) (line XX)` format. Claims verified by direct command execution are marked **Observed**; claims derived from static code inspection are marked **Inference**.

---

## Key Findings

1. **Algorithmic soundness defect in `SudokuSolver.xWing()` across all three Stacks (High, Risk 1).** All three Stacks compute `cellCandidates` once before looping `digit = 1..9` and never invalidate peer candidates when an X-Wing places a digit. Empirically proven in both TypeScript (`dist/SudokuSolver.js` + `UniquenessOracle`) and Python (`app_src/sudoku_solver.py`): on a conflict-free, uniquely solvable Sudoku (`beforeSolutions: 1`), `xWing()` triggers a phantom X-Wing on a later digit and places a mathematically wrong digit (`9` instead of `5` at `(6, 3)`), collapsing the grid to `afterSolutions: 0`. C# (`SudokuSolver.cs`) carries the identical algorithm. Not tracked in `DOCS/.planning/backlog.md`.
2. **DEMOAPP003 Dockerfile is unbuildable and broken under `USER appuser`, contradicting `BACKLOG-097` Compose/CI parity (High, Risk 2).** `demo-apps/demoapp003-csharp-specflow/Dockerfile` omits `COPY tests/component/*.csproj` and `packages.lock.json` before `RUN dotnet restore --locked-mode` even though `DemoApp003.CSharp.SpecFlow.sln` references `DemoApp003.ComponentTests.csproj`, and restores as `root` before switching to `USER appuser` for `dotnet test --no-restore`. Furthermore, `demoapp001` `npm run verify` and `demoapp003` Compose both omit coverage floors despite `CHANGELOG.md` and `BACKLOG-097` claiming full CI parity, and `demoapp002/tooling/verify.py` fails open (exiting 0 without enforcing the 85% floor when `coverage` is absent - observed live).
3. **C# Cucumber Messages parity adapter still accepts truncated step-result evidence (Medium, Risk 3).** Previously raised as Codex v3 `S-04`, still unfixed and absent from `DOCS/.planning/backlog.md`. Stripping 72 of 85 `testStepFinished` records and all `testCaseFinished` records from the committed C# fixture still produces `PARITY PASS` in `tools/parity-page/check-parity.mjs` (observed live).
4. **Three canonical BDD scenarios fabricate hardcoded errors via `SimulateError` instead of testing `PuzzleLoader`/`SudokuSolver`, plus weak remaining `Then` bindings (Medium, Risk 4).** Across all three Stacks, `SimulateError` creates hardcoded exceptions for invalid row count and invalid cell value without executing any production code. `Then "no cells should be filled"` asserts only `!allFilled()` / `hasEmptyCells()` (would pass with 80 filled cells), and `Then 'only puzzles marked as "{difficulty}" should be returned'` checks only `count > 0`.
5. **Screenplay Layer-2 thinness regression (`DR-015` / `MIG-05`) and documentation/backlog drift (Medium/Low, Risks 5, 6, 9).** Five DEMOAPP001 step files (plus Python and C# mirrors) directly import and invoke Abilities, write Actor Memory, or instantiate `SudokuSolver` in Layer 2 despite `CLAUDE.md` claiming full `DR-015` compliance. `ci.yml` omits `test-documentation-currency.ps1` (run only in `.batch/run-parity-checks.ps1`). `DOCS/.planning/backlog.md` contradicts itself on sprint status (line 180 vs lines 9, 28-33), and `BACKLOG-103..106` remain Open, unauthorised P-15 candidates.
6. **Strong operational baseline.** Default-branch CI (`main` run `49120005935`) is green, and all locally runnable gates passed: 115 TS component tests (80.01% lines / 92.01% branches / 80.17% functions), 12 OpenAPI contract tests, API integration, 55/309 Cucumber scenarios/steps, `check-pages`, 87 Python tests, 30 C# component tests (87.05% lines / 85.76% branches), 55 Reqnroll tests, 21 parity-page unit tests, all 8 parity checks in `.batch/run-parity-checks.ps1`, and 0 blocking findings in TS and C# dependency audits (5 moderate dev-only npm findings retained under `BACKLOG-102`).

---

## Navigation Guide

- **Hiring managers / leads short on time:** Read Key Findings above, then [01_EXECUTIVE_SUMMARY.md](01_EXECUTIVE_SUMMARY.md).
- **Engineers planning remediation:** Start at [02_RISKS_AND_ISSUES.md](02_RISKS_AND_ISSUES.md) (Risks 1-4 first), then follow the ordered action list and recorded owner questions in [05_RECOMMENDATIONS.md](05_RECOMMENDATIONS.md).
- **Test architects reviewing multi-Stack parity:** Read [03_PROJECT_REVIEWS/PROJECT_001_gb.automation.smoketests.sudoku.poc.md](03_PROJECT_REVIEWS/PROJECT_001_gb.automation.smoketests.sudoku.poc.md), [04_CROSS_PROJECT_ANALYSIS.md](04_CROSS_PROJECT_ANALYSIS.md), and [06_ARCHITECTURE_ASSESSMENT.md](06_ARCHITECTURE_ASSESSMENT.md).
- **Verification and reproducibility:** Every command run, exact output, skipped check, and empirical proof script is recorded in [ANNEX/VALIDATION_EVIDENCE.md](ANNEX/VALIDATION_EVIDENCE.md).
- **Cross-references:** Risk 1 <-> [06_ARCHITECTURE_ASSESSMENT.md](06_ARCHITECTURE_ASSESSMENT.md) (ISTQB); Risk 2 <-> [07_MIGRATION_PLANS.md](07_MIGRATION_PLANS.md) (Docker Compose); Risks 3 & 6 <-> [07_MIGRATION_PLANS.md](07_MIGRATION_PLANS.md) (GitHub Actions); Risks 4 & 5 <-> [04_CROSS_PROJECT_ANALYSIS.md](04_CROSS_PROJECT_ANALYSIS.md) (Screenplay Parity); Risk 9 <-> [04_CROSS_PROJECT_ANALYSIS.md](04_CROSS_PROJECT_ANALYSIS.md) (Documentation Alignment).

---

[Next: Executive Summary ->](01_EXECUTIVE_SUMMARY.md)
