# gb.automation.smoketests.sudoku.poc - Project Review

[<- Back to Index](../00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md) | [Next: Cross-Project Analysis ->](../04_CROSS_PROJECT_ANALYSIS.md)

**Reviewer:** AI assistant (Antigravity Gemini 4)
**Date:** 2026-12-13T14:51Z
**Scope:** Single-repository multi-Stack project (`DEMOAPP001` TypeScript, `DEMOAPP002` Python, `DEMOAPP003` C#, canonical features, `.batch/` governance scripts, `tools/parity-page/`, CI, Docker, and `DOCS/`).

---

## Project Summary Assessment (7 Key Dimensions)

- **Architecture and design patterns:** Specification-driven multi-Stack repository with one canonical Gherkin store (`features-shared/`), byte-identical fixture copies (`DR-050`), Screenplay-layered acceptance tests across three languages, an Express REST API + OpenAPI 3.0.3 contract (`DR-035`), an Interactive Tutor (`DR-042`), a deterministic Mulberry32 Puzzle Generator with an isolated `UniquenessOracle` (`DR-043`), and a static GitHub Pages visualiser + `/parity/` evidence site (`DR-040`, `DR-047`). Primary architectural blemishes are the cross-Stack `xWing()` stale candidate cache bug (Risk 1) and Layer-2 Screenplay thinness regressions (Risk 5).
- **Code quality and maintainability:** Production modules across TypeScript (`app_src/`), Python (`app_src/`), and C# (`app_src/`) are cleanly separated, readable, and consistent in method signatures and audit/attempt models. Weak points are narrow TypeScript ESLint coverage (`eslint.config.js` checks naming only), a broken `DEMOAPP003` Dockerfile, a fail-open Python `verify.py` when `coverage` is absent, and legacy `.batch/` script hygiene (`run_solver_and_capture_output.bat`, `Invoke-Expression` in `run-demoapp001.ps1`).
- **Test coverage and approach:** A measured three-layer pyramid: 177 focused component tests (115 TS + 32 Py + 30 C#), 12 OpenAPI response/request contract tests plus API integration checks in TS, and 165 canonical BDD scenario executions (55 scenarios / 309 steps per Stack), complemented by 21 parity-page unit tests and self-tested governance scripts. All locally runnable suites passed (`0` failures, `0` skips). Gaps are `SimulateError` fabricating errors in 3 BDD scenarios (Risk 4), Codex v3 `S-04` C# Messages truncation acceptance (Risk 3), and open P-15 verdict-script negative controls (`BACKLOG-103..106`, Risk 6).
- **Documentation quality:** Exceptional decision provenance (`DR-001`..`DR-052`), clear algorithm specs (`DOCS/.algorithm/`), and automated drift guards (`check-ra-header-currency.ps1`). However, unguarded sections - including `DOCS/.planning/backlog.md` line 180, `sudoku-solver-platform-specification.md`, `CLAUDE.md`, `DOCS/README.md`, and `demoapp001/README.md` - contain stale counts, outdated `Minimal Clues` expectations, and contradictions against `DR-050` (Risk 9).
- **Per-Stack snapshot:**
  - `DEMOAPP001` (TypeScript 5.x / Node 24 / Cucumber.js 12 / Serenity/JS 3 / Express 5): pioneer Stack carrying the core solver, CLI, REST API, Interactive Tutor, Puzzle Generator, and static Pages build. All local checks green (`npm run verify`, `test:coverage` at 80.01% lines / 92.01% branches / 80.17% functions, `check-pages`, 0 prod vulnerabilities, 5 moderate dev-only advisories).
  - `DEMOAPP002` (Python 3.13 / pytest 9 / pytest-bdd 8): clean zero-runtime-dependency core solver and Screenplay suite (`87/87` tests passing locally). Local `.venv` lacks `coverage` and `pip-audit`, revealing `tooling/verify.py`'s fail-open fallback.
  - `DEMOAPP003` (C# / .NET 10 / Reqnroll 3.3.4 / NUnit 4): clean core solver, anchored `PuzzleLoader` (`BACKLOG-086`), and strong component coverage (`87.05%` lines / `85.76%` branches; `85/85` tests passing; `0` NuGet findings). Its `Dockerfile` is unbuildable and broken under `USER appuser` (Risk 2).
- **Strengths:** Reproducible lock inputs across all three ecosystems; SHA-pinned, least-privilege CI with isolated Pages deployment; weekly scheduled dependency audits (`DR-048`); honest transient-candidate algorithm docs (`BACKLOG-099`); and isolated temporary-copy mutation testing (`BACKLOG-088`).
- **Weaknesses:** `xWing()` soundness bug corrupting uniquely solvable puzzles (Risk 1); broken C# Dockerfile and overstated `BACKLOG-097` Compose parity (Risk 2); unaddressed `S-04` C# Messages truncation gap (Risk 3); fabricated `SimulateError` BDD scenarios (Risk 4); Layer-2 thinness drift (Risk 5); and internal backlog/doc inconsistencies (Risk 9).

---

## Deferred, Quarantined, and Planned-vs-Implemented Coverage Assessment

- **Quarantined / `@pending` BDD scenarios:** Zero. All 55 scenarios (309 steps) in [BasicSudokuSolverLogic.feature](features-shared/util-tests/sudoku-solver/BasicSudokuSolverLogic.feature) carry `@util` and execute green across all three Stacks (0 skipped, 0 pending).
- **Open backlog items vs repo state (`DOCS/.planning/backlog.md`):**
  - `BACKLOG-103..106` (4 Open, unauthorised P-15 verdict-script candidates): confirmed accurately open on `main` (`de4a75a`).
  - `BACKLOG-102` (Resolved 2026-12-12): blocking `cross-spawn` and `filelock` advisories are resolved; the 5 moderate dev-only npm advisories (9 package entries) match live `npm audit` output exactly.
  - `BACKLOG-097` (marked Resolved 2026-11-10): **contradicts the repository** - `demoapp003/Dockerfile` omits `tests/component/*.csproj`, restores as `root` before `USER appuser`, and Compose does not enforce TS/C# coverage floors (Risk 2).
- **Staged roadmap capabilities (`DOCS/.design/sudoku-solver-platform-specification.md` Section 6.1):** REST API, Web UI visualisation, and Interactive Tutor are implemented in `DEMOAPP001` and deliberately marked `Roadmap` (not parity failures) for `DEMOAPP002` and `DEMOAPP003`. Puzzle Generator (`BACKLOG-016` / `DR-043`) is implemented in `DEMOAPP001` but missing from the capability matrix in both the platform spec and root `README.md`.
- **Untracked gaps absent from the backlog:** `xWing()` stale candidate cache (Risk 1), Codex v3 `S-04` C# Messages truncation (Risk 3), `SimulateError` non-exercising BDD scenarios (Risk 4), Layer-2 thinness regressions (Risk 5), and CI omission of `test-documentation-currency.ps1` (Risk 6).

---

## Runtime Lifecycle, Test Isolation, Waits/Synchronisation, and Suite Stability

- **Test isolation:** Strong at the solver/actor level. Each BDD scenario instantiates fresh Actors/Abilities (`UseSudokuSolver` + `LoadPuzzles` + fresh Actor Memory), and `SudokuSolver` deep-copies `origGrid` into `grid` on construction in all three languages. Temporary files created by the boolean-cell scenario and mutation scripts clean up in `try/finally` blocks; `.batch/test-then-assertion-mutations.ps1` operates on a GUID-named temporary workspace copy (`BACKLOG-088`) and sweeps workspaces older than 24 hours.
- **Async waits and browser synchronisation:** The `@util` suites and Supertest API/OpenAPI lanes are deterministic in-process executions with zero sleep-based waits. In the frontend tutor controller (`app_src/server/public/js/tutor.js`), `BACKLOG-074` (`DR-046`) introduced request sequence IDs, `AbortController`, and grid-revision guards verified by 36 controlled component tests. One residual browser race remains in [app.js](demo-apps/demoapp001-typescript-cypress/app_src/server/public/js/app.js) (lines 139-168), where `loadPuzzleData()` lacks an `AbortController` / request sequence check for rapid dropdown switching (Risk 8).
- **Suite stability:** 100% deterministic in local validation (115 TS component + 12 OpenAPI + API integration + 55 TS BDD + 87 Python + 85 C# + 21 parity-page tests all green with zero retries). Note one minor pre-existing Python deprecation warning from `gherkin-official 29.0.0` (`re.split(..., 2)` positional `maxsplit` in `gherkin_line.py:79`).

---

## Data Setup and API / Token / Auth Assumptions

- **Fixture data and path anchoring:** `puzzles.json` (5 puzzles) is replicated byte-identically across all three Stacks (SHA-256 `88410514bf7cbef6d78598c6c0f6d29518857a788cfd98faf60b0f7ff276c009`), enforced by `.batch/check-puzzles-parity.ps1` (`DR-050`). Following `BACKLOG-086` and `BACKLOG-100`, all three Stacks anchor fixture paths deterministically (`__dirname`, `Path(__file__)`, `AppContext.BaseDirectory` with `CopyToOutputDirectory="PreserveNewest"`) and rethrow captured loader errors from every `LoadPuzzles` getter.
- **API / auth / token assumptions:** `DEMOAPP001`'s Express REST API is explicitly declared unauthenticated (`security: []` in [openapi.yaml](demo-apps/demoapp001-typescript-cypress/docs/openapi.yaml), line 42) and local-only (bound via `PORT` / default `3000`, `express.json({ limit: '100kb' })`). No tokens, secrets, or external network APIs are used by any solver, test suite, or static Pages build. CORS headers in [app.ts](demo-apps/demoapp001-typescript-cypress/app_src/server/app.ts) (line 125) set `Access-Control-Allow-Origin: *`, which is acceptable for an unauthenticated local demo server.

---

## CI/CD Assessment

- **Workflow correctness and gating ([ci.yml](.github/workflows/ci.yml)):** Seven-job pipeline (`demoapp001`, `demoapp002`, `demoapp003` -> `parity` -> `gate` -> `pages-build` -> `pages-deploy`). Top-level PR-scoped concurrency cancels superseded PR runs while running `main` to completion; all jobs carry explicit `timeout-minutes` (`5` to `15`). Recent `main` run `49120005935` (2026-12-13, 4m30s) passed all jobs. Gap: `ci.yml` omits `.batch/test-documentation-currency.ps1` (Risk 6).
- **Supply chain and permissions:** All 25 `uses:` steps across `ci.yml` and `dependency-audit.yml` are pinned to 40-character commit SHAs with version comments; `persist-credentials: false` is set on every checkout; top-level permissions are `contents: read`, with `pages: write` / `id-token: write` scoped exclusively to `pages-deploy` on `refs/heads/main`.
- **Caching and image strategy:** CI uses built-in npm and pip caching keyed to committed lockfiles (`package-lock.json`, `pyproject.toml` + `requirements-test.lock`). Container base images are digest-pinned, but `demoapp003/Dockerfile` is broken for local builds (Risk 2) and CI does not build Docker images.
- **Secrets and published artefacts:** Zero secrets required. Each Stack uploads a 7-day `*-ci-evidence` artefact under `if: always()` with `if-no-files-found: error`, gated by `.batch/check-ci-evidence.ps1` (19 required files across 3 Stacks). GitHub Pages deploys one combined artefact (root visualiser + `/parity/`) only after `gate` passes on `main`.
- **Local reproducibility:** Native Stack commands reproduce CI cleanly on Node 24 / Python 3.13 / .NET 10 + PowerShell 7+, except that local Compose parity is overstated (Risk 2) and local `.venv` drift can silently bypass Python's coverage floor via `tooling/verify.py`.

---

## Dependency, Security, and Licence Summary

- **Lockfiles:** All three Stacks commit lock/constraint inputs (`package-lock.json`, `requirements-test.lock`, four `packages.lock.json` files) and restore with strict flags (`npm ci`, `pip install -c requirements-test.lock`, `dotnet restore --locked-mode`).
- **Audits:** **Observed** locally: `DEMOAPP001` governed audit `PASS` (`0` blocking, `5` moderate dev-only findings in `glob@13.0.6` and `minimatch@10.2.6`; `npm audit --omit=dev` = `0`); `DEMOAPP003` governed NuGet audit `PASS` (`0` findings). `DEMOAPP002` `pip-audit` was **not run locally** because local `.venv` lacks `pip-audit` (CI `Dependency audit` run `49025077581` passed all three Stacks on 2026-12-12; next weekly run scheduled 2026-12-14 06:00 UTC).
- **Secrets and unsafe inputs:** Secret scan across tracked source/config files found **0** matches. Express parses JSON with `100kb` limit and validates grids strictly; static Pages uses `scriptSafe()` escaping for `</script>` and relative fetches verified by `check-pages.cjs`. Residual hygiene surfaces: `Invoke-Expression` with `$Tags` in `.batch/run-demoapp001.ps1` (Risk 8) and `curl | bash` in `tooling/performance/Dockerfile` (Risk 2).
- **Licence:** Root [LICENSE](LICENSE) declares **ISC** (Copyright 2026 Gary Brooks), aligned across `package.json` (`"license": "ISC"`), `pyproject.toml` (`license = "ISC"`), all four `.csproj` files (`<PackageLicenseExpression>ISC</PackageLicenseExpression>`), `docs/openapi.yaml` (`name: ISC`), and root/Stack READMEs.

---

[<- Previous: Risks and Issues](../02_RISKS_AND_ISSUES.md) | [Back to Index](../00_CODE_REVIEW_Antigravity_Gemini_4_v1_20261213T1451Z.md) | [Next: Cross-Project Analysis ->](../04_CROSS_PROJECT_ANALYSIS.md)
