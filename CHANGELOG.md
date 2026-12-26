# Changelog

**Project:** gb.automation.smoketests.sudoku.poc
All notable changes to this project are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/) conventions.

---

## [Unreleased]

### Fixed
- BACKLOG-107 / SUD-MAINT-02 (WS-1): added incremental peer candidate invalidation (`invalidatePeerCandidates`), `isValidPlacement` guards, immutable pair digit snapshots, and stale-line/pair re-verification to `xWing()` and `nakedPairs()` across DEMOAPP001 (TypeScript), DEMOAPP002 (Python), and DEMOAPP003 (C#). Added two component regressions per Stack (phantom X-Wing and multi-pair `nakedPairs`, proven must-fail before fix), bringing native component suites to 117 TS / 34 Python / 32 C# (12 OpenAPI contract tests unchanged).
- BACKLOG-108 / SUD-MAINT-02 (WS-2): repaired `demo-apps/demoapp003-csharp-specflow/Dockerfile` to copy component `.csproj` and `packages.lock.json` and run `tooling/verify.sh` with zero-dependency .NET 10 `tooling/coverage/CheckCoverage.cs` enforcing DR-038 `80%/80%` floors; added `npm run test:coverage` to DEMOAPP001's `verify` script; hardened `demoapp002/tooling/verify.py` to exit `1` when `coverage` is absent; removed unpinned `pip install --upgrade pip` from `demoapp002/Dockerfile`; hardened `tooling/performance/Dockerfile` with digest-pinned multi-stage Node 24 copy and non-root `USER appuser`; added `compose-verification` job to `.github/workflows/ci.yml`.
- BACKLOG-109 / DR-053 / SUD-MAINT-02 (WS-3): preserved DR-035 validation boundaries and reworded canonical `BasicSudokuSolverLogic.feature` line 343 (`When attempting to load the puzzle via PuzzleLoader`) byte-identically across all four copies (55 scenarios / 309 steps unchanged); retired `SimulateError` across all three Stacks in favour of real temp-file `LoadPuzzleFile` Tasks; bound `no cells should be filled` to `GridCell.allEmpty()` and `only puzzles marked as "{difficulty}"` to exact case-insensitive difficulty match; added `puzzles-difficulty-mismatch` and `empty-grid-no-cells-filled` mutations to `.batch/test-then-assertion-mutations.ps1` (30/30 killed per Stack).
- BACKLOG-103..106, BACKLOG-110 / SUD-MAINT-02 (WS-4): hardened `tools/parity-page/adapters.mjs` (`S-04` truncated C# Cucumber Messages completeness) and `check-parity.mjs` (`expected.executions <= 0`); failed closed on zero memory keys (`BACKLOG-103`) and empty canonical feature sets (`BACKLOG-104`); added missing/empty/malformed exit-code controls across all five evidence gates (`BACKLOG-105`: `test-ci-evidence-contract.ps1` 59/59, `test-dependency-audit-policy.ps1` 21/21, `tools/parity-page` 27/27, `Write-CoverageSummary.ps1` / `CheckCoverage.cs`) and four consistency checks (`BACKLOG-106`); created `.batch/test-p15-verdict-controls.ps1` and wired both `test-documentation-currency.ps1` and `test-p15-verdict-controls.ps1` into `.github/workflows/ci.yml`.

### Security
- BACKLOG-114: cleared GHSA-6746-99mh-37fc and GHSA-26pv-57r2-4g6r with a lockfile-only update in DEMOAPP001 (`axios` 1.20.0 to 1.22.0; Serenity/JS assertions, rest and serenity-bdd 3.48.0 to 3.50.1). `npm audit` reports 0, with no audit exception.
- BACKLOG-111 / SUD-MAINT-02 (WS-5): upgraded DEMOAPP001 dev toolchain to `@cucumber/cucumber@^13.3.0` (built-in `'pretty'` formatter, removing redundant `@cucumber/pretty-formatter`), `eslint@^10.16.0`, `@typescript-eslint/*@^8.75.0`, `minimatch@11.0.19`, and `semver@7.8.6` with zero `glob` installed (`0` total npm, pip-audit, and NuGet vulnerabilities across all severities); updated `.batch/test-then-assertion-mutations.ps1` for Cucumber 13 quoted Windows `--format` targets; applied four verified 40-char Actions SHA pins (`download-artifact` v8.0.2, `setup-dotnet` v6.1.0, `setup-python` v7.1.0, `setup-node` v7.2.0) across `ci.yml` and `dependency-audit.yml`.

### Documentation
- SUD-MAINT-02 (WS-6): refreshed `DOCS/.analysis/2026-10-07-component-execution-inventory.json` with native measurements (`117/12/34/32`), reconciled active documentation (`backlog.md`, `README.md`, `CLAUDE.md`, `sudoku-solver-platform-specification.md`, Stack READMEs/QA strategies, `SudokuOrchestrator.ts` JSDoc), extended `.batch/check-ra-header-currency.ps1` and `.batch/test-documentation-currency.ps1` to guard backlog Summary/sprint-focus agreement and platform-spec currency, and recorded `DOCS/.implementation-logs/2026-12-20_sud-maint-02-tranche-1-maintenance.md`.
- BACKLOG-099 / TRIAGE-29: Documented the "elimination-to-single only, transient candidate state (no persistent candidate grid)" simplification in `DOCS/.algorithm/naked-pairs.md`, `DOCS/.algorithm/x-wing.md`, and `DOCS/.design/sudoku-solver-platform-specification.md` (citing `app_src/SudokuSolver.ts` lines 294–314 and 383–395).

### Changed
- BACKLOG-098 / TRIAGE-28: Untracked agent-local settings (.claude/settings.local.json) from version control and ignored .claude/*.local.json in .gitignore while retaining shared team settings (.claude/settings.json). Added explicit explanatory notes to the root README.md clarifying that Stack directory names (demoapp001-typescript-cypress and demoapp003-csharp-specflow) are stable legacy filesystem identifiers (DEMOAPP001 demonstrates Cucumber.js + Serenity/JS with no Cypress dependency; DEMOAPP003 demonstrates Reqnroll).
- BACKLOG-097 / TRIAGE-27: Compose runs the same verification as CI across all three Stacks. DEMOAPP001 invokes `npm run verify` (build, lint, format check, API integration, OpenAPI contract, coverage floor, and Serenity/JS Cucumber suite); DEMOAPP002 invokes `python -m tooling.verify` (component coverage floor, coverage report, and pytest-bdd suite); DEMOAPP003 invokes `dotnet test --no-restore` (component tests and Reqnroll suite). Dockerfile base images (Node, Python, .NET SDK, and PowerShell) are digest-pinned with non-root users where supported.
- DR-052 / Reference Architecture v1.16: Section 5.6 amended to replace blanket inline literal prohibition with an inline literal policy permitting exact behavioural verification literals in canonical features per BACKLOG-078 and DR-049.
- BACKLOG-088 / TRIAGE-24: `.batch/test-then-assertion-mutations.ps1` runs against an isolated GUID-named temporary copy of the Stack under `%TEMP%` instead of mutating tracked repository files in place. `node_modules` is linked via junction in DEMOAPP001; DEMOAPP003 restores with locked mode; mutations apply only to the temporary copy's feature. A hard-killed run leaves all tracked features byte-identical, and stranded temporary workspaces older than 24 hours are swept automatically at startup.

### Fixed
- BACKLOG-102 / SUD-MAINT-01 updates the TypeScript development lock to cross-spawn 7.1.2 and the Python test constraint to filelock 4.4.2. The full npm report retains nine moderate development-tool entries, listed in the [backlog](DOCS/.planning/backlog.md).
- BACKLOG-101 / TRIAGE-31: DEMOAPP001 `errorHandler` in `app_src/server/app.ts` now maps Express route-parameter `URIError` decode failures carrying a 4xx `.status` (`isRouteDecodeError`) to HTTP `400` (`INVALID_URL_ENCODING`), replacing `500 INTERNAL_SERVER_ERROR` on malformed percent-escapes such as `GET /api/puzzles/%ZZ` and `GET /api/visualise/%ZZ` while preserving `500` for unexpected internal failures. Updated `docs/openapi.yaml` in the same change per DR-035 (`'400': $ref: '#/components/responses/BadRequest'` on `getPuzzleByName` and `getVisualise`, plus `INVALID_URL_ENCODING` in `ErrorResponse.properties.error.enum`), added must-fail API integration and OpenAPI contract assertions (`demoapp001-openapi` re-measured from 11 to 12 tests), and synchronized execution inventory and documentation currency.
- BACKLOG-100 / TRIAGE-30: DEMOAPP001 `tests/screenplay/abilities/LoadPuzzles.ts` and DEMOAPP002 `tests/screenplay/abilities/load_puzzles.py` now rethrow/reraise captured loader errors from every getter (`getAll`/`getByName`/`getByIndex`/`getByDifficulty`/`getCount` and Python equivalents) via `requireLoader()` / `_require_loader()`, instead of silently returning empty results (`undefined`/`None`, `[]`, `0`), while `getError()` / `get_error()` continue returning the captured error without throwing (matching DEMOAPP003's `LoadPuzzles.cs`). Added two focused component controls per Stack (bringing DEMOAPP001 to 115 and DEMOAPP002 to 32 component tests).
- BACKLOG-087 / TRIAGE-19: DEMOAPP001 `GET /api/visualise/:name` no longer decodes its path parameter a second time. A name containing a literal `%` (sent as `%25`) now returns 404 `PUZZLE_NOT_FOUND` instead of 500, and a double-encoded name no longer resolves to a different puzzle, matching `GET /api/puzzles/:name`. Three API integration cases guard it. The documented OpenAPI responses are unchanged.
- BACKLOG-086 / TRIAGE-18: the DEMOAPP003 `PuzzleLoader` treats an explicit path as authoritative (rooted as given, relative from `AppContext.BaseDirectory`) and no longer searches ancestor directories or falls back to another `puzzles.json`. The Reqnroll project copies `puzzles.json` to its output and the actor loads it from there, and `LoadPuzzles` rethrows loader errors instead of returning empty results. An out-of-tree `dotnet test --artifacts-path` run now passes 55/55 (was 38/55). Two component controls bring DEMOAPP003 to 30 component tests. No DR.
- BACKLOG-084 / TRIAGE-16: `.batch/evaluate-dependency-audit.ps1` now classifies findings even when the dependency-audit policy has errors, so an expired or invalid exception shows the high finding it was covering (`blockingFindingCount` and `unexceptedFindingCount` were 0). Only exceptions that pass validation apply, an unreadable threshold counts every finding as blocking, and the verdict is unchanged (`status=fail`). Two new controls bring the policy controls to 15. No DR.

### Added
- BACKLOG-113 / DR-054: a Kanban board (`gb.automation.smoketests.sudoku.poc_implementation-kanban_v1.html`) generated from the backlog by the pinned `portfolio-kanban-generator@1.3.0`, checked by a new `kanban` CI job that the combined gate requires, and published at `/kanban/`.
- BACKLOG-083 / DR-048: `.github/workflows/dependency-audit.yml` runs the DR-039 dependency audit for all three Stacks every Monday at 06:00 UTC, on manual dispatch, and on pull requests that change the workflow. Audit only: read-only permissions and no Pages job, so it cannot deploy Pages. `ci.yml`, the audit scripts and the policy are unchanged.

### Security
- BACKLOG-082: restore green CI under DR-039. The expired braces exception (advisory GHSA-vfj7-8cjw-p6xm, withdrawn 2026-10-23) is removed from `.github/dependency-audit-policy.json`. DEMOAPP001 lock updates body-parser to 2.4.0, follow-redirects to 1.16.2 and fast-uri to 3.1.9 (Dependabot #97, #98, #96). DEMOAPP002 test-tooling lock updates certifi to 2026.10.18, filelock to 4.2.1 and msgpack to 1.2.3. No product, test or workflow change.

### Added
- BACKLOG-075 resolved: the three-stack parity evidence page is live at `/parity/` of the project's Pages site, built by CI from the Stacks' own results (run 36786863220, commit ab92c23). The visualisation at the site root is unchanged.
- BACKLOG-075 slice S4: CI gains a `parity` job (tool tests, results-level gate, parity page build with its negative check) that `Gate (all stacks green)` now waits for. The Pages workflow is merged into `ci.yml` as `pages-build` and `pages-deploy`, so the DEMOAPP001 visualisation (DR-040) and the parity page at `/parity/` publish as one artefact, only from `main`, only after the gate passes, with deploy-only Pages permissions. `.github/workflows/pages.yml` is removed; previously Pages deployed on every push to `main` whether or not CI passed.
- BACKLOG-075 slice S3: `tools/parity-page/build-page.mjs` builds the three-Stack parity evidence page from the Stacks' own results, the feature file and the step-definition sources, running the real gate and four planted-change negative checks; 9 builder tests. Not yet wired into CI.
- BACKLOG-075 slice S1: `tools/parity-page/` holds result adapters (Cucumber JSON and Cucumber Messages) and a results-level parity gate with 12 unit tests. Not yet wired into CI.
- BACKLOG-075 slice S2: CI evidence now includes per-scenario results in Cucumber form for the parity page: DEMOAPP002 writes `test-results/pytest-cucumber.json` (`--cucumberjson`) and DEMOAPP003 writes `test-results/reqnroll.ndjson` (Reqnroll `message` formatter via `tests/reqnroll.json`). `.batch/check-ci-evidence.ps1` requires both, with negative controls (21 mutations).
- DR-047 (Proposed): bounds a three-stack parity evidence page at `/parity/`, separate from the
  DR-040 visualisation. Docs only; no code or behaviour change.

### Fixed
- BACKLOG-081 (TRIAGE-08): reconciled active capability and assurance documentation with
  the five-technique deterministic solver and a native component/OpenAPI execution inventory.
  Dated coverage and mutation observations remain historical. Narrow currency checks detect
  stale active claims and test-collection drift; isolated controls require precise diagnostics.
- BACKLOG-080 (TRIAGE-09): cleared the moderate fast-uri GHSA-hrr3-gc8f-f4qj advisory
  by locking 3.1.8 within all three Ajv parents' existing ranges. The lock changes only
  the version, tarball URL and integrity. The manifest and DR-039 policy remain unchanged;
  the separate approved braces exception still expires 2026-10-12 inclusive.
- BACKLOG-078 (TRIAGE-14): digit and position Then assertions in all three Stacks check
  the Given-owned originally empty target, its stated value and unit, negative-row identity,
  and bound cell counts. Native positive/negative mutation controls run before each CI suite
  and retain their results in the existing Stack artefact. Feature text, solver/API behaviour,
  Question interfaces, dependency policy and coverage floors are unchanged.
- BACKLOG-079 (TRIAGE-13): returning from tutor redraws the visualiser at its preserved
  paused playhead, keeping the grid, current event, technique statistics and step counter
  aligned. Focused real-module regressions cover initial, middle and final playheads,
  no-data/repeated switches and coherent playback resumption.
- Patched the critical proxy-addr GHSA-jqcg-44mw-7w3h advisory by locking version 2.0.8
  within Express's existing dependency range. Under unchanged DR-039, the owner approved
  one exact DEMOAPP001 braces GHSA-vfj7-8cjw-p6xm exception for 2026-10-06 through
  2026-10-12 inclusive while no patched release is available; the high audit threshold,
  fourteen-day maximum and all other findings remain governed normally.
- BACKLOG-077 (TRIAGE-11): the visualiser now exports its intended `pause()` API, allowing
  the native application module graph to load and switching to tutor to stop playback while
  preserving the playhead. New component checks cover real module linking and pause/restart
  behaviour; native browser startup, playback and live tutor hint application were verified.
- BACKLOG-076 (TRIAGE-12): restored the supported-runtime dependency audits with urllib3 2.8.0
  in DEMOAPP002 and a targeted DEMOAPP001 Serenity lock refresh to 3.48.0, which supplies its
  patched Axios 1.20.0 dependency. Existing manifest ranges, Requests, audit policy, CI workflow
  and coverage floors are unchanged. The refreshed Serenity packages require Node 24.15.0+
  on the Node 24 line; validation used Node 24.18.0 and CI selects the latest Node 24.
- BACKLOG-074 (TRIAGE-07, September review R4): tutor requests now own a grid snapshot, revision
  and request sequence; state changes abort pending work and discard stale completions.
  Hint application rechecks the submitted target and original clues. Auto-play guards await
  and timer continuations against pause/restart; puzzle-load start clears tutor state and
  shared loading feedback retains independent hint/puzzle ownership. DR-046 records the policy.
- BACKLOG-073 (TRIAGE-06, September review R2): generation now succeeds only for a deterministically
  solvable candidate matching the requested difficulty. Enforced DR-043's five-attempt maximum,
  added typed exhaustion with HTTP 422 `GENERATOR_EXHAUSTED`, and mapped bounded construction
  failure to HTTP 422 `GENERATOR_TIMEOUT`. Untargeted solvable generation, successful retry seeds
  and uniqueness remain supported; exact-tier, exhaustion and API/OpenAPI boundaries are tested.
- BACKLOG-072 (TRIAGE-05, September review R3): shared the tutor/grader technique vocabulary and
  exhaustively mapped all five techniques to DR-043's accepted tiers. XWing now grades as Expert;
  Hidden Singles grades as Easy and Naked Singles as Medium. Preserved the tutor's `XWing` token
  and generator's `X-Wing` display label; added exact classification seams and a real unique
  24-clue X-Wing completion regression. DR-044 records the compatibility boundary.
- Refreshed the locked `brace-expansion` dependency from 5.0.9 to 5.0.12 within its existing
  override range after the required TRIAGE-05 audit found blocking high-severity advisories.

### Added
- BACKLOG-014 (SUD-34, Future product capability): implemented row- and column-oriented X-Wing
  technique across TypeScript (DEMOAPP001), Python (DEMOAPP002), and C# (DEMOAPP003) Stacks; added
  3 canonical BDD scenarios and no-progress assertion (55 scenarios / 309 steps per Stack, 165 total);
  added focused component and orchestration contract tests (20 TS, 30 Py, 28 C#); updated documentation
  and currency guards; closed BACKLOG-014 as Resolved.
- BACKLOG-014 (SUD-33, Future product capability): implemented row, column, and block Naked Pairs
  technique across TypeScript (DEMOAPP001), Python (DEMOAPP002), and C# (DEMOAPP003) Stacks; added
  4 canonical BDD scenarios and no-progress assertion (52 scenarios / 291 steps per Stack, 156 total);
  added focused component tests (18 TS, 28 Py, 26 C#); updated attempt and audit trail logging.
- BACKLOG-014 (SUD-32, Future product capability): authored advanced solving techniques design
  specification (`DOCS/.design/advanced-solving-techniques.md`) and algorithm references for Naked
  Pairs (`DOCS/.algorithm/naked-pairs.md`) and X-Wing (`DOCS/.algorithm/x-wing.md`); established DR-041
  governing the deterministic 13-attempt solving sequence and audit attribution.
- BACKLOG-070 (SUD-31, review `CODE_REVIEW_CODEX_v1_20260723T2351Z` Risk 5 / Plan E,
  LOW): added blocking supported-runtime npm, `pip-audit` and NuGet checks with common retained
  summaries. DR-039 governs a high/critical plus unknown-severity threshold and exact, reviewable,
  maximum-14-day vulnerability/outage exceptions; 13 controls prove the policy fails closed.
  Remediated GHSA-mh99-v99m-4gvg by locking transitive `brace-expansion` 5.0.8 instead of adding an
  exception.
- BACKLOG-069 (SUD-30, review `CODE_REVIEW_CODEX_v1_20260723T2351Z` Risk 5 / Plan E,
  LOW): added native structured test evidence for every CI Stack (Cucumber JSON/JUnit, pytest
  JUnit, and component/Reqnroll TRX) plus retained LCOV/Cobertura component-coverage evidence.
  A shared evidence contract and 11 controlled missing-file checks prove publication fails closed.
- BACKLOG-068 (SUD-29, review `CODE_REVIEW_CODEX_v1_20260723T2351Z` Risk 3, MEDIUM):
  extended the documentation-currency guard to derive the canonical execution and runtime baseline,
  verify exact manifest claims and require every merged review bundle in both active review indexes.
  Added six isolated stale-mutation controls proving visibility, counts, runtime, REST authority,
  review inventory and dependency-version drift all fail closed.
- BACKLOG-067 (SUD-28, review `CODE_REVIEW_CODEX_v1_20260723T2351Z` Risk 4, MEDIUM):
  added a reproducible Node 24 mutation trial that mutates isolated temporary copies only. All 10
  loader/orchestrator mutants are killed, including removal and reordering of each basic technique
  call. The evidence and threshold rationale are recorded in
  `DOCS/.analysis/coverage-and-mutation-policy-20260728.md` and DR-038.
- BACKLOG-066 (SUD-27, review `CODE_REVIEW_CODEX_v1_20260723T2351Z` Risk 4, MEDIUM):
  added committed Redocly linting and four OpenAPI response-contract tests for representative real
  success, client-error and server-error paths. The focused negative control proves a missing
  required response field is rejected.
- BACKLOG-065 (SUD-26, review `CODE_REVIEW_CODEX_v1_20260723T2351Z` Risk 4, MEDIUM):
  added a separate 24-test DEMOAPP003 NUnit component project for loader boundaries, minimal solver
  techniques, orchestration termination/attempt evidence, and in-process validation mapping. Added
  .NET 10 coverlet collection and a report-only selected-type coverage baseline with explicit
  exclusions and no threshold.
- BACKLOG-064 (SUD-25, review `CODE_REVIEW_CODEX_v1_20260723T2351Z` Risk 4, MEDIUM):
  added a distinct 26-test DEMOAPP002 component lane for loader boundaries, minimal solver
  techniques, orchestration termination/guards, and validation mapping. Added governed
  coverage.py branch collection under Python 3.13 CI and documented its selected-module baseline
  and exclusions.
- BACKLOG-063 (SUD-24, review `CODE_REVIEW_CODEX_v1_20260723T2351Z` Risk 4, MEDIUM):
  added a distinct 16-test DEMOAPP001 component lane for loader boundaries, minimal solver
  techniques, orchestration guards, and API validation/status mapping. Added Node 24 native
  report-only coverage in CI and documented its selected-module baseline and exclusions.
- BACKLOG-062 (SUD-23, review `CODE_REVIEW_CODEX_v1_20260723T2351Z` Risk 2, MEDIUM):
  added a canonical `true` / `false` JSON boolean-cell rejection scenario backed by the real
  PuzzleLoader in all three Stacks, plus focused Python loader boundary tests and DEMOAPP001 API
  integration checks for every grid-accepting POST endpoint.
- BACKLOG-061 (SUD-22, review `CODE_REVIEW_CODEX_v1_20260723T2351Z` Risk 1, HIGH):
  implemented DR-037's optional immutable attempt observer in TypeScript, Python, and C#. Every
  Unit Completion, Hidden Singles digit 1-9, and Naked Singles invocation now produces
  deterministic evidence even when it changes no cells, while the existing audit response stays
  change-only. Added two focused observer-spy component tests per Stack for exact order,
  solve-wide sequence, progress and immutability.
- BACKLOG-060 (SUD-21, review `CODE_REVIEW_CODEX_v1_20260723T2351Z` Risk 1, HIGH): recorded a
  three-stack orchestration characterisation baseline and approved DR-037's language-neutral,
  immutable attempt-event contract for SUD-22 without changing production solve behaviour or the
  existing change-only audit response.
- BACKLOG-059 (TRIAGE-04, review `CODE_REVIEW_CLAUDE_Fable_5_v2_20260718T0609Z` Risk 4, LOW):
  added a Stack-local `.npmrc` with `engine-strict=true`, so npm installs fail fast outside the
  declared Node `>=24 <25` support range instead of continuing after a warning.
- BACKLOG-051 (SUD-20, review `CODE_REVIEW_CLAUDE_Fable_5_v1_20260706T1048Z` Risk 7, LOW): added a
  tracked-order solve path (`solvePuzzleTrackingOrder()` / `solve_puzzle_tracking_order()` /
  `SolvePuzzleTrackingOrder()`) to all three Stacks, wired only into the two orchestration
  When-steps used by "Execute solving techniques in correct order" and "Stop execution when puzzle
  is completely solved". DEMOAPP003's `AuditTrail` record gained a `TotalIterations` field for
  parity with the TS/Python audit trail shapes.
- BACKLOG-055 (SUD-19, review `CODE_REVIEW_CLAUDE_Fable_5_v1_20260706T1048Z` "Next Steps",
  consider-level): added `.batch/check-ra-header-currency.ps1`, asserting that
  `decision-register.md` and `DOCS/.planning/backlog.md` cite the active Reference Architecture
  version declared in `DOCS/reference-architecture.md`. RA-header drift had recurred three times
  (BACKLOG-028, SUD-11, this review's Risk 6) with nothing catching it automatically. Wired into
  `.batch/run-parity-checks.ps1` (first check) and a new CI step in `.github/workflows/ci.yml`.
- BACKLOG-054 (SUD-17, review `CODE_REVIEW_CLAUDE_Fable_5_v1_20260706T1048Z` Risk 4, LOW): recorded
  the backlog closure for the licence decision. The worklist's MIT default (2026-07-07 note) is
  superseded by the portfolio P-04 licence audit's approved-and-delivered D-06 decision (ISC),
  already applied to this repository by PR #30. No licence file or metadata change made here;
  docs-only reconciliation between the worklist and `DOCS/.planning/backlog.md`.
- P-07: added an evidence-backed Sudoku publication-readiness audit covering the current tree,
  complete Git history, GitHub metadata, licence/dependency terms, generated and large artefacts,
  README/CI safety, and clean bootstrap. Repository visibility is unchanged.
- BACKLOG-048: added a Python test constraints file and NuGet lockfiles so all three Stack restore
  inputs are reproducible.
- DR-036: recorded the Reqnroll/.NET 10 migration while retaining the established C# Stack ID/path
  as explicit stable legacy identifiers.
- P-04 / D-06: added canonical ISC terms, repaired the root README licence link, and aligned
  TypeScript, Python, and C# project metadata/documentation without changing dependency terms or
  private repository visibility.
- SUD-06 (review `CODE_REVIEW_GPT_5_3_Codex_v1_20260530T0823Z` Risk 6, Low): documented (rather than code-hardened — the lower-risk of the two offered options) DEMOAPP003's integer-validation mechanism. The DEMOAPP003 C# README gains a "Puzzle Validation" section stating that typed deserialization into `Puzzle.Grid` (`int[][]`) is the integer-type check: `System.Text.Json` rejects non-integer JSON tokens at load time (surfacing as a `JsonException`) before the v1.0 §7.1 range check runs on the typed integers. This is documented as a mechanism difference, not a responsibility difference, from DEMOAPP001 (`Number.isInteger`) and DEMOAPP002 (`isinstance(cell, int)`). `DOCS/.architecture/validation-boundaries.md` §2.1 updated to record this resolution and the deliberate decision not to wrap the exception into the v1.0 wording. Docs-only; no C# code or behaviour change.
- SUD-05 (review `CODE_REVIEW_GPT_5_3_Codex_v1_20260530T0823Z` Risk 5): added an authoritative per-stack capability matrix to platform specification v1.1 §6.1 (and a concise mirror in the root `README.md`) covering core solver, BDD/Screenplay parity, audit trail, CLI/display, REST API, web UI, and performance tooling for DEMOAPP001/002/003. Core-solver and BDD/Screenplay parity are presented as required for every stack; REST API and web UI are presented as staged capability with API/web on the roadmap for DEMOAPP002/003 (user decision 2026-06-12) rather than intentionally util-only. Docs-only; no behaviour change.
- SUD-04 (review `CODE_REVIEW_GPT_5_3_Codex_v1_20260530T0823Z` Risk 4, DR-035): `DOCS/.architecture/validation-boundaries.md` states the validation layer split authoritatively — loaders perform structure validation only (v1.0 §7.1); solvers expose a constraint query without gating solving on it; the DEMOAPP001 REST API re-validates structure on every grid-accepting endpoint and offers constraint validation via `POST /api/validate`. The optional strict duplicate-validation loader mode is explicitly deferred (user decision 2026-06-12), not open.
- SUD-04 (review Refactor 5, DR-035): authored OpenAPI 3.0 contract for the DEMOAPP001 REST API at `demo-apps/demoapp001-typescript-cypress/docs/openapi.yaml` covering all nine endpoints, request/response schemas, and the structured error codes; must be updated in the same change as any endpoint or schema change.

### Changed
- BACKLOG-069: every Stack now uploads a clearly named `*-ci-evidence` artefact under `if: always()`
  with seven-day retention and `if-no-files-found: error`. The existing least-privilege workflow,
  supported runtimes, coverage floors, OpenAPI gate and aggregate fan-in remain unchanged; native
  dependency audits and their exception policy remain scoped to SUD-31.
- BACKLOG-068: reconciled active root, Stack, QA-strategy, backlog and review-index documentation to
  the public repository, Node 24, Python 3.13, Reqnroll/.NET 10, 48 scenarios / 267 steps, current
  manifests and the complete merged review inventory. The REST wrapper design is now explicitly
  historical and redirects readers to the implemented OpenAPI authority governed by DR-035;
  BACKLOG-021's migration history and BACKLOG-058/059 discoverability are preserved.
- BACKLOG-067: the TypeScript, Python and C# component-coverage lanes now block CI below their
  selected-scope floors (70/85/75, 85 combined, and 80/80 respectively). Deliberate 99% negative
  controls prove each enforcement path fails closed; production behaviour is unchanged.
- BACKLOG-066: Node 24 CI now blocks on `npm run verify:openapi` after API integration. The
  implemented contract explicitly records its ISC licence and unauthenticated demo surface;
  endpoints and response behaviour are unchanged under existing DR-035 authority.
- BACKLOG-065: the C# solution and CI now run the 24-test component project independently from the
  48-test Reqnroll project. The first baseline is 86.03% lines / 84.91% branches across
  `PuzzleLoader`, `SudokuSolver` and `SudokuOrchestrator`; SUD-28 still owns mutation review and any
  justified coverage floor.
- BACKLOG-064: the Python 3.13 test lock now includes coverage.py 7.15.2; CI emits a report-only
  component baseline before the full 74-test suite. The first baseline is 87.54% lines / 88.31%
  branches (87.81% combined) across three selected production modules. Coverage remains diagnostic
  with no threshold until SUD-28 reviews exclusions and mutation evidence.
- BACKLOG-063: `npm test` now runs the complete component lane before Cucumber; CI records
  `npm run test:coverage` output in the existing validation artefact. The first baseline is 73.23%
  lines / 87.67% branches / 79.59% functions across five selected production modules. Coverage
  remains diagnostic with no threshold until SUD-28 reviews exclusions and mutation evidence.
- BACKLOG-062: DEMOAPP002 now requires exact `int` puzzle cells instead of accepting Python
  `bool` values through `isinstance(cell, int)`. Valid integer values, public error wording and
  REST status codes remain unchanged; no validation-boundary contract or DR change was required.
- BACKLOG-061: canonical orchestration Gherkin and all three bindings now assert the exact
  eleven-attempt sequence per iteration, more than one iteration, progress in every non-terminal
  pass, and immutable evidence. `Logic Squeeze Grid` now executably proves the approved narrower
  claim: Unit Completion is attempted without a change, while Hidden Singles and Naked Singles
  both change the grid. The BDD baseline remains 46 scenarios and is now 259 TypeScript step
  executions; each Python and C# suite now contains 48 tests including the two component checks.
- BACKLOG-060: narrowed `Logic Squeeze Grid` metadata and documentation to the behaviour the
  current fixture demonstrates. It records Hidden Singles and Naked Singles changes while Unit
  Completion is attempted without a change; the executable Gherkin wording remains the SUD-22
  instrumentation task.
- BACKLOG-058 (TRIAGE-03, review `CODE_REVIEW_CLAUDE_Fable_5_v2_20260718T0609Z` Risk 3, LOW):
  aligned the local Compose parity gate with CI by moving its container from PowerShell 7.4 on
  Ubuntu 22.04 to PowerShell 7.5 on Ubuntu 24.04.
- BACKLOG-057 (TRIAGE-02, review `CODE_REVIEW_CLAUDE_Fable_5_v2_20260718T0609Z` Risk 2, LOW):
  removed CLAUDE.md's stale duplicate accepted-DR range and extended the governance-currency guard
  to validate CLAUDE.md's RA citation and decision range against the decision register.
- BACKLOG-056 (TRIAGE-01, review `CODE_REVIEW_CLAUDE_Fable_5_v2_20260718T0609Z` Risk 1, LOW):
  expanded DEMOAPP001's type-aware ESLint and Prettier gates from `app_src/` to the test and
  tooling TypeScript trees, formatted the 37 newly covered files, and added `format:check` to CI.
- BACKLOG-051 (SUD-20): orchestration `Then`-steps for the two affected scenarios now assert real
  invariants derived from actual audit event data (Unit Completion first when logged, Hidden
  Singles digits strictly ascending 1-9, Naked Singles last when logged, zero iterations/events for
  the already-solved contract) instead of re-checking the overall `SOLVED` status. Canonical
  Gherkin text is unchanged; no DR required.

### Fixed
- P-07 publication verification: DEMOAPP002's `.dockerignore` now uses `**/` patterns so nested
  `__pycache__/`, `*.pyc`, `.pytest_cache/`, and `*.egg-info/` artefacts are excluded from the
  Docker build context. Previously, running the host pytest suite before `docker compose build`
  baked host `.pyc` files into the image and broke pytest-bdd feature-path resolution inside the
  container; CI clean checkouts were unaffected.
- BACKLOG-048: refreshed compatible npm dependencies, clearing the dev-only `form-data` advisory;
  npm, Python, and NuGet vulnerability scans now report zero known findings.
- BACKLOG-050: removed the tracked BDD-generated `.feature.cs`; Reqnroll now generates code-behind
  under ignored `obj/` output so clean builds do not rewrite source control.
- SUD-01 (review `CODE_REVIEW_GPT_5_3_Codex_v1_20260530T0823Z` Risk 2): all three orchestrators (`SudokuOrchestrator.ts`, `sudoku_orchestrator.py`, `SudokuOrchestrator.cs`) now check grid fullness before entering the progress loop, so an already-solved input returns `SOLVED` immediately without executing any algorithms, matching the v1.0 edge case and the shared Gherkin contract. Audit trails for solved inputs now record zero iterations and zero events.

### Changed
- BACKLOG-049: moved the TypeScript Stack, CI, and container tooling from EOL Node 20 to Node 24
  LTS; refreshed checkout/setup/upload actions, made workflow permissions read-only, and disabled
  persisted checkout credentials.
- BACKLOG-050 / DR-036: migrated DEMOAPP003 from discontinued SpecFlow/.NET 8 to Reqnroll 3.3.4,
  NUnit 4, and .NET 10 LTS without changing the 46-scenario canonical contract.
- BACKLOG-052: reconciled the SUD-09..13 history and current README/backlog/decision-register
  metadata, structure, runtime, and restore instructions identified by the 2026-07-06 review.
- SUD-03 (review `CODE_REVIEW_GPT_5_3_Codex_v1_20260530T0823Z` Risk 3): all three solvers now expose the v1.0 `getGrid` snapshot operation returning a deep copy of the working grid — `SudokuSolver.getGrid()` (TypeScript), `SudokuSolver.get_grid()` (Python), `SudokuSolver.GetGrid()` (C#). Read-only call sites (CLI display, REST API grid snapshots, solve-step tracker, Screenplay snapshot helpers) now use it instead of reading the public grid member directly. The public `grid` / `Grid` members are retained for compatibility; direct external mutation is documented as deprecated in each stack README and in platform specification v1.1 §2.2.
- SUD-08 (CI maintenance): bumped GitHub Actions in `.github/workflows/ci.yml` to the major versions that run on the Node 24 runner ahead of GitHub forcing Node 24 on Actions from 2026-06-16 — `actions/checkout@v4→v5`, `actions/setup-node@v4→v5`, `actions/setup-python@v5→v6`, `actions/setup-dotnet@v4→v5`, `actions/upload-artifact@v4→v6`. No workflow logic changed; the app toolchain Node version (`node-version: 20`) is unchanged as it is independent of the action runtime.
- SUD-07 (SUD-02 deferred tail): DR-034 flipped from Proposed to Accepted following the merge of PR #18 (merge commit `9a2e29f`, 2026-06-12) — the v1.1 platform specification is now the authoritative platform specification with v1.0 as the original core solver baseline. Root `README.md` version/status metadata updated to present this authority order (header, Core Specifications table, Canonical Source). The stale `DR-001 through DR-033` accepted-range note in `CLAUDE.md` was corrected to DR-001 through DR-035.
- DR-032: Added `DEMOAPP003_CSHARP_SPECFLOW` as an active C# SpecFlow/NUnit Stack, updated parity contracts and CI, and resolved BACKLOG-021 plus umbrella BACKLOG-013.
- BACKLOG-010 is resolved: Docker Compose files and Dockerfiles cover all active Stacks; the P-07
  environment could validate Compose configuration but not container execution because its Docker
  Linux engine was unavailable.
- BACKLOG-011 resolved with reporting-only benchmark harnesses for TypeScript, Python, and C# plus root aggregation under `.results/performance/`.
- DR-031 / Reference Architecture v1.15: Section 4 directory blueprint updated to match current project layout — dot-prefixed DOCS subdirectories (`.algorithm/`, `.analysis/`, `.architecture/`, `.design/`, `.howto/`, `.implementation-logs/`, `.planning/`, `.review/`, `.templates/`), Stack group pattern (`demo-apps/[stack-dir]/`), `tests/api/` optional folder, and `step_definitions/` placed inside `screenplay/`. All internal RA path references updated to dot-prefixed form. Empty untracked `DOCS/implementation-logs/` directory removed.
- DR-030: analysis and report-style documents now live under `DOCS/.analysis/`; historical report filenames were preserved.
- DR-029 / Reference Architecture v1.14: review outputs now live only under `DOCS/.review/`; the former repository-root `.review/` contents were moved into DOCS and active templates/guidance were updated.
- MIG-13 (DR-016): Filesystem directories renamed to kebab-case:
  - `DEMOAPPS/` → `demo-apps/`
  - `DEMOAPPS/DEMOAPP001_TYPESCRIPT_CYPRESS/` → `demo-apps/demoapp001-typescript-cypress/`
  - `features_shared/` → `features-shared/`
  - All ~50 active documentation files, scripts, and configs updated accordingly
  - Historical review files under `DOCS/.review/` left unchanged (read-only per RA §10.7)
  - Canonical Stack name `DEMOAPP001_TYPESCRIPT_CYPRESS` unchanged (metrics, Memory keys, parity docs)
  - `.gitignore` updated to use generic `node_modules/` and `dist/` patterns (covers all future Stacks)

### Breaking Changes
- Phase 8 — CLI surface hardening for `DEMOAPP001_TYPESCRIPT_CYPRESS`:
  - `npm start` now returns exit code `0` only when all puzzles resolve to `SOLVED`
  - `npm start` now returns non-zero (`1`) when any puzzle is `STUCK_ON_ADVANCED_LOGIC`, timeout is exceeded, or an argument/runtime error occurs
  - Added CLI options: `--help` and `--timeout <ms>` / `--timeout=<ms>`

### Added
- SUD-02 (review `CODE_REVIEW_GPT_5_3_Codex_v1_20260530T0823Z` Risk 1): `DOCS/.design/sudoku-solver-platform-specification.md` v1.1 — platform specification evolving the v1.0 baseline (which it marks as the original core baseline): core solver contract, deliberate extensions (row/column/block Hidden Singles promoted to explicit requirement, audit trail, REST API, web UI, Docker Compose, performance tooling), stack parity rules, and staged-capability surfaces (API/web on the roadmap for DEMOAPP002/003). Recorded as DR-034 (Proposed; accepted on merge of the carrying PR). Root `README.md` version/status metadata is deliberately untouched until acceptance.
- `demo-apps/demoapp003-csharp-specflow/` with C# solver/orchestrator, Screenplay-style actors, abilities, tasks, questions, Memory keys, SpecFlow step definitions, and 46 canonical scenarios.
- Root parity helpers: `.batch/run-parity-checks.ps1`, C#-aware feature parity checks, and C# Memory key parity checks.
- Root benchmark helper `.batch/run-performance-benchmarks.ps1` and per-Stack benchmark runners.
- `docker-compose.yml` plus Stack-local Dockerfiles for TypeScript, Python, and C# local development containers.
- Planning hygiene docs: `todo-csharp-screenplay-stack.md`, `todo-interactive-sudoku-tutor.md`, refreshed todo statuses, and `2026-05-28_backlog-to-todo-plan-implementation.md`.
- BACKLOG-009: DEMOAPP001 Express REST API wrapper:
  - `npm run start:api` starts the API server on `PORT` or 3000
  - Technique endpoints for Unit Completion, Hidden Singles, and Naked Singles
  - `POST /api/solve` returns AuditLogger-backed step/change tracking
  - Puzzle list/get endpoints and grid validation endpoint
  - `npm run test:api` integration checks for all API endpoints
- Phase 2 — Serenity/JS Screenplay Foundation:
  - `@serenity-js/core`, `@serenity-js/cucumber`, `@serenity-js/assertions` v3.43.2 installed
  - `tests/screenplay/` directory structure: `abilities/`, `actors/`, `tasks/`, `questions/`, `support/`, `step_definitions/`
  - `tests/screenplay/support/memory-keys.ts` — 6 Memory key constants (RA §8.1 compliant)
  - `tests/screenplay/abilities/UseSudokuSolver.ts` — wraps SudokuSolver + SudokuOrchestrator
  - `tests/screenplay/abilities/LoadPuzzles.ts` — wraps PuzzleLoader
  - `tests/screenplay/actors/SudokuActors.ts` — Cast equipping UseSudokuSolver + LoadPuzzles
  - `tests/screenplay/support/configure.ts` — registers Cast with Serenity/JS
  - `DR-008` — documents Serenity/JS 3.43.2 API adaptations (`extends Ability`, path corrections)
- `decision-register.md` at repository root with DR-001–DR-005 backfilled (Phase 0 migration)
- `CHANGELOG.md` at repository root (this file)
- Planning backlog at `DOCS/.planning/backlog.md`
- `DOCS/.design/naming-conventions.md` — authoritative naming conventions (RA v1.1: `DOCS/design/`; DR-001 dot-prefix applied; initially created at root then corrected)
- `DOCS/.templates/` directory with project-specific templates:
  - `decision-record.template.md` (adapted from Reference Architecture §10.6)
  - `changelog.template.md`
  - `backlog.template.md`
  - `naming-conventions.template.md`
- `DOCS/.algorithm/` directory with algorithm pseudocode documents (moved from DOCS root)
- `DOCS/.templates/algorithm.template.md` — canonical template for algorithm documentation
- `DOCS/.algorithm/README.md` — algorithm directory guide
- `DOCS/reference-architecture.md` — Screenplay-BDD Reference Architecture (v1.1)
- `DOCS/.analysis/ref-arch-alignment_2026-05-14.md` — alignment report (updated for v1.1)
- `DR-006` in `decision-register.md` — records adoption of RA v1.1 and path corrections
- `DR-007` in `decision-register.md` — records establishment of features-shared/ canonical store
- `features-shared/util-tests/sudoku-solver/BasicSudokuSolverLogic.feature` — canonical feature store (Phase 1 migration)
- `demo-apps/demoapp001-typescript-cypress/tests/features/BasicSudokuSolverLogic.feature` — Stack-local copy with `@util @stack-demoapp001` tags

### Changed
- `cucumber.js` — requireModule now includes `@serenity-js/cucumber`; require path changed to `tests/screenplay/step_definitions/`; worldParameters removed (Cast configured via support/configure.ts)
- `DOCS/reference-architecture.md` updated from v1.0 to v1.1 (DR-006)
- `CLAUDE.md` updated: Stack inventory, risk register, canonical feature update procedure, `decision-register.md` reference, `naming-conventions.md` path corrected to `DOCS/.design/`
- `DOCS/README.md` updated: reflects `.algorithm/`, `templates/` directories, root-level governance documents, `naming-conventions.md` at corrected path
- `DOCS/.algorithm/sudoku-basic-solver.md` and `sudoku-advanced-solver.md` — relative paths updated after move to `.algorithm/`
- `DOCS/.analysis/ref-arch-alignment_2026-05-14.md` — revised against RA v1.1; Phase 0 completion status added; §6, §9, §13, §14, §15 updated

### Removed
- `demo-apps/demoapp001-typescript-cypress/tests/BasicSudokuSolverLogic.feature` — replaced by Stack-local copy at `tests/features/`

---

## [0.4.0] — 2026-05-14

### Added
- Screenplay migration design (`DOCS/.design/screenplay-migration.md`) — complete design for migrating from procedural `SudokuWorld` to Screenplay pattern (Actor, Ability, Task, Question)
- `DOCS/.design/web-ui-solver-visualisation.md` — Web UI solver visualisation design
- `DOCS/.design/naming-conventions-design.md` — naming conventions design (now also promoted to `naming-conventions.md`)
- `DOCS/.planning/todo-hidden-singles-implementation.md`
- `DOCS/.planning/todo-web-ui-solver-visualisation.md`
- `DOCS/.howto/` directory with `debug-sudoku-solver.md` and template
- `DOCS/.planning/prompt-playbook-20260330T1645Z.md` — AI session reproducibility guide
- Code review: `CODE_REVIEW_CLAUDE_Sonnet_4_6__20260513T2217Z` (grade: A-)
- Implementation log: `IMPL_LOG_2026-05-14_Sprint2_Naming_Conventions_And_Testing.md`

### Changed
- Hidden Singles algorithm extended to check rows and columns (previously blocks only)
- Constants centralised in `app_src/constants.ts` (`GRID_SIZE`, `BLOCK_SIZE`, `EMPTY_CELL`, `MAX_DIGIT`)
- Prettier code formatting applied across all TypeScript source files
- DOCS master index (`DOCS/README.md`) created and cross-referenced

---

## [0.3.0] — 2026-03-30

### Added
- Code reviews: `CODE_REVIEW_CLAUDE_Opus_4_6__20260330T1630Z` (grade: B+), `CODE_REVIEW_GPT_5_3_Codex__20260330T0000Z`
- `DOCS/.design/screenplay-migration.md` first draft
- `DOCS/.planning/todo-rest-api-wrapper.md`, `todo-audit-trail-feature.md`

### Changed
- Backlog updated with items from Opus 4.6 and GPT-5.3 Codex reviews

---

## [0.2.0] — 2026-01-30

### Added
- Working Cucumber.js test suite: 43 scenarios, 241 steps, all passing
- `DOCS/.design/audit-trail-feature.md`
- `DOCS/.design/rest-api-wrapper.md`
- `DOCS/.algorithm/sudoku-basic-solver.md` (originally at `DOCS/sudoku-basic-solver.md`)
- `DOCS/.algorithm/sudoku-advanced-solver.md`
- `DOCS/.implementation/IMPL_LOG_2026-01-30_Initial_Project_Creation.md`
- Code review: `CODE_REVIEW_CLAUDE_Sonnet_4_5__20260130T2040Z` (grade: A-)

### Fixed
- Hidden Singles algorithm: previously only checked 3×3 blocks; now checks rows and columns (partial — completed in 0.4.0)

---

## [0.1.0] — 2026-01-30

### Added
- Initial TypeScript Sudoku solver implementation
  - `SudokuSolver.ts` — Unit Completion, Hidden Singles, Naked Singles algorithms
  - `SudokuOrchestrator.ts` — solving loop
  - `SudokuCLI.ts` — terminal display
  - `PuzzleLoader.ts` — JSON puzzle loading and validation
  - `index.ts` — entry point
- `puzzles.json` with 5 test puzzles (Easy Scan Grid, Logic Squeeze Grid, Minimal Clues, Crosshatch Challenge, Empty Grid)
- `DOCS/.design/sudoku-solver-specification.md` — tech-agnostic specification
- `CLAUDE.md` — AI agent instruction file
- `README.md` — project documentation
- `package.json`, `tsconfig.json`, `eslint.config.js`, `.prettierrc`
